/// INV-A1 agg 包——**MoonBit 侧扩展，非上游保真**（Draft Review 裁决①④）：
/// 上游 65 文件 grep 零聚合/排序契约（上游实态 = 流式 JDBC ResultSet 包装
/// IRecordInput 族），本包算子为本地设计决策，README 声明、永不上游保真
/// 标签。探针出处仅限契约形态参照：IDataRow（值域）/ nop-core Value 算子
/// （promote/to_dec/dec_div/value_eq/value_compare，value.mbt 实测）。
///
/// 钉定语义（裁决④）：
/// - **sum**：混合 Int/Dec 经 `promote`/`to_dec` 升 Dec（VInt+VDec → VDec；
///   全 Int → VInt）；VNull 跳过；空集 None；非数值非空值显式
///   `NonNumericAggregate`（不静默跳过——本地裁决，防静默数据丢失）。
/// - **min/max**：VNull 跳过；同型比较（value_compare）；空组 None；
///   跨型 raise `IncomparableColumns`（裁决④排序同规则）。
/// - **avg**：分母 = 非空计数（VNull 不计）；恒 `dec_div` 固定 scale
///   （AVG_SCALE=4，本地钉定常量；Int 列同样走 to_dec 升 Dec 后除）；
///   空组 None。
/// - **count**：非空计数（SQL COUNT(col) 语义面；`count_all` = 行数）。
/// - **group_by**：键相等走 `value_eq`（数值感知、scale 不敏感——VInt(1)
///   与 VDec(1.0) 同组，跨型数值归组注记在案）；组序 = 首现序（线性扫描
///   分组，本地裁决：组数规模小，O(n·g) 可接受，避免宿主 hash 序）。
/// - **sort_rows**：同型可比（Int/Int、Dec/Dec、Str/Str）；跨型（含
///   Int vs Dec）显式 `IncomparableColumnsError`（DataSetError::
///   IncomparableColumns，裁决④）；VNull 排序位 = asc 首位/desc 末位
///   （本地裁决：nulls-first-asc）；多列逐键比较，先决键胜。

///|
/// avg 固定 scale（本地钉定；dec_div HALF_UP，nop-core value.mbt 语义面）
pub const AVG_SCALE : Int32 = 4

///|
/// 聚合规格：列下标 + 方向（多列排序用）
#derive(Eq, Debug)
pub(all) struct SortSpec {
  index : Int32
  asc : Bool
}

///|
/// 升序规格
pub fn asc(index : Int32) -> SortSpec {
  SortSpec::{ index, asc: true, }
}

///|
/// 降序规格
pub fn desc(index : Int32) -> SortSpec {
  SortSpec::{ index, asc: false, }
}

///|
/// 非空计数（SQL COUNT(col) 语义面）
pub fn count(rows : Array[&@row.Row], index : Int32) -> Int32 {
  let mut n = 0
  for r in rows {
    match @row.Row::get_index(r, index) {
      @value.VNull => ()
      _ => n += 1
    }
  }
  n
}

///|
/// 求和（裁决④）：VNull 跳过；全 Int → VInt；任一 Dec → VDec
/// （promote/to_dec 升档）；空集/全空 None；非数值非空值
/// raise NonNumericAggregate。
pub fn sum(
  rows : Array[&@row.Row],
  index : Int32,
) -> @value.Value? raise @meta.DataSetError {
  let mut acc : @value.Value? = None
  for r in rows {
    match @row.Row::get_index(r, index) {
      @value.VNull => ()
      v =>
        match acc {
          None => acc = Some(v)
          Some(prev) =>
            match @value.promote(prev, v) {
              Some(@value.KInt) =>
                match (prev, v) {
                  (@value.VInt(x), @value.VInt(y)) =>
                    acc = Some(@value.VInt(x + y))
                  _ => raise non_numeric(index)
                }
              Some(@value.KDec) =>
                match (@value.to_dec(prev), @value.to_dec(v)) {
                  (Some(x), Some(y)) =>
                    acc = Some(@value.VDec(@value.dec_add(x, y)))
                  _ => raise non_numeric(index)
                }
              None => raise non_numeric(index)
            }
        }
    }
  }
  acc
}

///|
fn non_numeric(index : Int32) -> @meta.DataSetError {
  @meta.DataSetError::NonNumericAggregate(
    "non-numeric value in aggregate at column \{index}",
  )
}

///|
/// 极值公共骨架：VNull 跳过；同型 value_compare；空集 None；
/// 跨型 raise IncomparableColumns；`keep` 决定取较小（min）或较大（max）。
fn extreme(
  rows : Array[&@row.Row],
  index : Int32,
  keep : (Int32, Int32) -> Bool,
) -> @value.Value? raise @meta.DataSetError {
  let mut best : @value.Value? = None
  for r in rows {
    match @row.Row::get_index(r, index) {
      @value.VNull => ()
      v =>
        match best {
          None => best = Some(v)
          Some(b) => {
            let c = compare_values(b, v, index)
            if keep(c, 0) {
              ()
            } else {
              best = Some(v)
            }
          }
        }
    }
  }
  best
}

///|
/// 同型比较（Int/Int、Dec/Dec、Str/Str）；跨型（含 Int vs Dec）与
/// 非可比对 raise IncomparableColumns（裁决④）。
fn compare_values(
  a : @value.Value,
  b : @value.Value,
  index : Int32,
) -> Int32 raise @meta.DataSetError {
  let incomparable = () => {
    @meta.DataSetError::IncomparableColumns(
      "incomparable column types at column \{index} for sort/agg",
    )
  }
  match @value.value_compare(a, b) {
    Some(c) =>
      // 数值跨型（Int vs Dec）虽 value_compare 可算，仍按裁决④显式拒绝
      match (a, b) {
        (@value.VInt(_), @value.VInt(_)) => c
        (@value.VDec(_), @value.VDec(_)) => c
        (@value.VStr(_), @value.VStr(_)) => c
        _ => raise incomparable()
      }
    None => raise incomparable()
  }
}

///|
/// 最小值（VNull 跳过；空集 None）
pub fn min(
  rows : Array[&@row.Row],
  index : Int32,
) -> @value.Value? raise @meta.DataSetError {
  extreme(rows, index, fn(c, _zero) { c <= 0 })
}

///|
/// 最大值（VNull 跳过；空集 None）
pub fn max(
  rows : Array[&@row.Row],
  index : Int32,
) -> @value.Value? raise @meta.DataSetError {
  extreme(rows, index, fn(c, _zero) { c >= 0 })
}

///|
/// 平均值（裁决④）：分母 = 非空计数；和经 to_dec 升 Dec；
/// 恒 dec_div 固定 AVG_SCALE（HALF_UP）；空组 None；
/// 非数值非空值 raise NonNumericAggregate。
pub fn avg(
  rows : Array[&@row.Row],
  index : Int32,
) -> @value.Dec? raise @meta.DataSetError {
  let mut total : @value.Dec? = None
  let mut n = 0
  for r in rows {
    match @row.Row::get_index(r, index) {
      @value.VNull => ()
      v =>
        match @value.to_dec(v) {
          Some(d) => {
            n += 1
            total = match total {
              None => Some(d)
              Some(t) => Some(@value.dec_add(t, d))
            }
          }
          None => raise non_numeric(index)
        }
    }
  }
  match total {
    None => None
    Some(t) =>
      Some(
        @value.dec_div(
          t,
          @value.Dec::{ unscaled: n.to_int64(), scale: 0, },
          scale=AVG_SCALE,
        ),
      )
  }
}

///|
/// 分组（裁决④ groupBy）：键相等走 value_eq（跨型数值归组——VInt(1) 与
/// VDec(1.0) 同组）；组序 = 首现序。
pub(all) struct Group {
  key : Array[@value.Value]
  rows : Array[&@row.Row]
}

///|
pub fn group_by(
  rows : Array[&@row.Row],
  key_indexes : Array[Int32],
) -> Array[Group] {
  let groups : Array[Group] = []
  for r in rows {
    let key : Array[@value.Value] = []
    for i in key_indexes {
      key.push(@row.Row::get_index(r, i))
    }
    let mut hit : Group? = None
    for g in groups {
      if key_eq(g.key, key) {
        hit = Some(g)
        break
      }
    }
    match hit {
      Some(g) => g.rows.push(r)
      None => groups.push(Group::{ key, rows: [r], })
    }
  }
  groups
}

///|
/// 键相等：逐位 value_eq（数值感知）
fn key_eq(a : Array[@value.Value], b : Array[@value.Value]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for i in 0..<a.length() {
    if !@value.value_eq(a[i], b[i]) {
      return false
    }
  }
  true
}

///|
/// 多列排序（裁决④）：逐键比较，先决键胜；asc/desc 经比较取反；
/// 同型可比（Int/Dec/Str），跨型 raise IncomparableColumns；
/// VNull 位序 = asc 首位 / desc 末位（nulls-first-asc，本地裁决）。
/// 就地排序参数数组（返回新数组，源序不变）。
pub fn sort_rows(
  rows : Array[&@row.Row],
  specs : Array[SortSpec],
) -> Array[&@row.Row] raise @meta.DataSetError {
  let out : Array[&@row.Row] = []
  for r in rows {
    out.push(r)
  }
  // 稳定排序：为元素附原下标（本地裁决：同键保持输入序）
  let indexed : Array[(&@row.Row, Int32)] = []
  for i in 0..<out.length() {
    indexed.push((out[i], i))
  }
  let cmp = fn(
    a : (&@row.Row, Int32),
    b : (&@row.Row, Int32),
  ) -> Int32 raise @meta.DataSetError {
    for sp in specs {
      let va = @row.Row::get_index(a.0, sp.index)
      let vb = @row.Row::get_index(b.0, sp.index)
      let c = match (va, vb) {
        (@value.VNull, @value.VNull) => 0
        (@value.VNull, _) => if sp.asc { -1 } else { 1 }
        (_, @value.VNull) => if sp.asc { 1 } else { -1 }
        _ => {
          let raw = compare_values(va, vb, sp.index)
          if sp.asc {
            raw
          } else {
            -raw
          }
        }
      }
      if c != 0 {
        return c
      }
    }
    // 全键相等：原序稳定
    if a.1 < b.1 {
      -1
    } else {
      1
    }
  }
  // 插入排序（n 小规模；稳定性显式承载）
  for i in 1..<indexed.length() {
    let mut j = i
    while j > 0 && cmp(indexed[j], indexed[j - 1]) < 0 {
      let tmp = indexed[j]
      indexed[j] = indexed[j - 1]
      indexed[j - 1] = tmp
      j -= 1
    }
  }
  let sorted : Array[&@row.Row] = []
  for pair in indexed {
    sorted.push(pair.0)
  }
  sorted
}
