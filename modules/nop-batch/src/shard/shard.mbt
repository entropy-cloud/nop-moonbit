/// INV-S1 分片切分纯逻辑（上游只读探针锚，path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-batch/nop-batch-core/src/main/java/io/nop/batch/core/utils/
///     RangeSplitUtils.java（224 行；文件头自证 Alibaba DataX 衍生）：
///     :33-45 doAsciiStringSplit——radix=128；result[0]=left / result[last]=
///       right **端点串原样保留**（首串 basic 歧义不回转），内部边界由
///       bigIntegerToString 还原（radix-128 数字位 → code 0..127 字符）
///     :47-55 doLongSplit——doBigIntegerSplit 后逐位 longValue
///     :57-101 doBigIntegerSplit（核心语义，闭裁决 (a)）：
///       n<1 抛 IllegalArgumentException（EBadCount）
///       left==right → 退化返回 [left,right]（:69-71，非错误）
///       逆序自动交换保证 left<right（:73-78）
///       step=gap/n、remainder=gap%n（:82-84）
///       step==0 → n 收缩为 remainder（:83-85）
///       :86-95 边界序分配——result[0]=left、result[n]=right，i=1..n-1：
///         upper += step；remainder>=i 再 +1（**余数 +1 分给前 remainder
///         个边界**，确定性均匀切分）
///     :132-167 stringToBigInteger——char>=128 抛错（仅 ASCII；ENonAscii），
///       低位在后的 radix-128 位权展开
///     :172-199 bigIntegerToString——radix-128 除余还原，零值单数字位
///   无 list-shard 切分类（ListBatchLoader 是列表数据源 loader，闭裁决 (a)）。
/// INV-S1 shard 包测试：long 切分向量（余数 +1 边界分布精确、自动交换、
/// 退化 [left,right]、step==0→n=remainder、Int64 端极大/极小值经 BigInt
/// 无溢出）、ascii 切分向量（端点串原样保留、内部位还原、位权展开）、
/// 错误路径（EBadCount/ENonAscii）。

///|
pub(all) suberror ShardError {
  /// n<1（RangeSplitUtils.java:58-60 IllegalArgumentException）
  EBadCount(String)
  /// 上游「端点为 null」错误类（:62-65）的 MoonBit 保留位——端点类型化
  /// 非空（Int64/String），该路径在 MoonBit 侧不可达；退化切分（left==
  /// right）**不是错误**，按上游原样返回 [left,right]。
  EDegenerate(String)
  /// ascii 端点含非 ASCII 字符（char>=128，:146-149）
  ENonAscii(String)
}

///|
/// doBigIntegerSplit（RangeSplitUtils.java:57-101）语义投影。
/// 经 moonbitlang/core/bigint 承载上游 BigInteger：Int64 全域（含
/// Long.MIN/MAX 端点）与 ascii 位权展开均无溢出偏差。
fn big_int_split(
  l : @bigint.BigInt,
  r : @bigint.BigInt,
  n : Int32,
) -> Array[@bigint.BigInt] {
  if l.equal(r) {
    // 退化（:69-71）
    return [l, r]
  }
  // 逆序自动交换（:73-78）
  let (left, right) = if l.compare(r) > 0 { (r, l) } else { (l, r) }
  let gap = right.sub(left)
  let n_big = @bigint.BigInt::from_int(n)
  let step = gap.div(n_big)
  let remainder = gap.mod(n_big)
  // step==0 → n 收缩为 remainder（:83-85）
  let count = if step.is_zero() { remainder.to_int() } else { n }
  let result = [left]
  let mut upper = left
  for i in 1..<count {
    upper = upper.add(step)
    // 余数 +1 分给前 remainder 个边界（:86-95）
    if remainder.compare_int(i) >= 0 {
      upper = upper.add(@bigint.BigInt::from_int(1))
    }
    result.push(upper)
  }
  result.push(right)
  result
}

///|
/// long range 切分（doLongSplit，RangeSplitUtils.java:47-55）。
/// 返回 n+1 个边界（step==0 收缩后为 remainder+1 个）；left==right 时
/// 退化返回 [left,right]；left>right 自动交换。
pub fn long_range_split(
  left : Int64,
  right : Int64,
  n : Int32,
) -> Array[Int64] raise ShardError {
  if n < 1 {
    raise EBadCount(
      "slice count must be >= 1, got \{n} (RangeSplitUtils doBigIntegerSplit)",
    )
  }
  big_int_split(
    @bigint.BigInt::from_int64(left),
    @bigint.BigInt::from_int64(right),
    n,
  ).map(fn(x) { x.to_int64() })
}

///|
/// stringToBigInteger（RangeSplitUtils.java:132-167）：radix-128 低位在后
/// 位权展开；char>=128 → ENonAscii（仅 ASCII）。
fn string_to_big_int(
  s : String,
  radix : Int32,
) -> @bigint.BigInt raise ShardError {
  let radix_b = @bigint.BigInt::from_int(radix)
  let chars : Array[Char] = []
  for ch in s {
    chars.push(ch)
  }
  let mut result = @bigint.BigInt::from_int(0)
  let mut weight = @bigint.BigInt::from_int(1)
  let mut i = chars.length() - 1
  while i >= 0 {
    let code = chars[i].to_int()
    if code >= 128 {
      raise ENonAscii(
        "only ASCII strings are splittable, got codepoint \{code} (RangeSplitUtils stringToBigInteger)",
      )
    }
    result = result.add(@bigint.BigInt::from_int(code).mul(weight))
    weight = weight.mul(radix_b)
    i -= 1
  }
  result
}

///|
/// bigIntegerToString（RangeSplitUtils.java:172-199）：radix-128 除余还原；
/// 零值 → 单个 code-0 数字位。
fn big_int_to_string(b : @bigint.BigInt, radix : Int32) -> String {
  let radix_b = @bigint.BigInt::from_int(radix)
  let digits : Array[Int32] = []
  let mut cur = b
  if cur.is_zero() {
    digits.push(0)
  } else {
    while !cur.is_zero() {
      digits.push(cur.mod(radix_b).to_int())
      cur = cur.div(radix_b)
    }
  }
  let ordered = digits.rev()
  let buf = StringBuilder()
  for d in ordered {
    buf.write_char(d.unsafe_to_char())
  }
  buf.to_string()
}

///|
/// ascii 字符串 range 切分（doAsciiStringSplit，RangeSplitUtils.java:33-45，
/// radix=128）：首尾端点串**原样保留**，内部边界经 bigIntegerToString 还原。
pub fn ascii_range_split(
  left : String,
  right : String,
  n : Int32,
) -> Array[String] raise ShardError {
  if n < 1 {
    raise EBadCount(
      "slice count must be >= 1, got \{n} (RangeSplitUtils doBigIntegerSplit)",
    )
  }
  let l = string_to_big_int(left, 128)
  let r = string_to_big_int(right, 128)
  let parts = big_int_split(l, r, n)
  let len = parts.length()
  let result = [left]
  for i in 1..<(len - 1) {
    result.push(big_int_to_string(parts[i], 128))
  }
  result.push(right)
  result
}

///|
/// getMinAndMaxCharacter（RangeSplitUtils.java:207-220）投影：非空 ASCII 串
/// 的最小/最大字符 code。空串或含 char>=127 字符 → ENonAscii（上游
/// isPureAscii :222-228 对 char>=127 判非 ASCII）。
pub fn min_max_char_code(s : String) -> (Int32, Int32) raise ShardError {
  let mut min = 127
  let mut max = 0
  let mut len = 0
  for ch in s {
    let code = ch.to_int()
    if code >= 127 {
      raise ENonAscii(
        "only ASCII strings are splittable, got codepoint \{code} (RangeSplitUtils getMinAndMaxCharacter)",
      )
    }
    if code < min {
      min = code
    }
    if code > max {
      max = code
    }
    len += 1
  }
  if len == 0 {
    raise ENonAscii(
      "empty string has no min/max character (getMinAndMaxCharacter requires non-empty)",
    )
  }
  (min, max)
}
