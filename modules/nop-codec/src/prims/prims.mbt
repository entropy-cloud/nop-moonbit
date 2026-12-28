/// prims/：字节级纯计算原语（roadmap M1-WI1 综合通用工具面，非上游逐类投影——
/// 上游 nop-codec 6 文件 grep 零 varint/长度前缀/校验和；见 module README derivation 声明）。
/// INV-C1：本包全部纯函数无 IO、无宿主依赖（四后端可用）。
/// INV-C2：错误面为有限枚举 `CodecError`（可判定分类），禁止字符串分类。
/// INV-C3：所有带偏移读写先做边界检查，越界一律 `EBounds(offset, needed)`，不 panic。
/// INV-C4：varint = LEB128 无符号 32 位（UInt 载体，至多 5 字节）；
///   超长 continuation → `EBadVarint`，数据不全 → `ETruncated(needed)`。

///|
/// 错误分类（INV-C2 有限枚举）：边界越界 / 截断 / 非法 varint / 未知（未归类输入，如非法 hex）。
#derive(Eq, @debug.Debug)
pub(all) enum CodecError {
  /// 越界：需要 `needed` 字节可用，实际不足（携带发生偏移）
  EBounds(Int32, Int32)
  /// 字节流提前截断（仍需字节数）
  ETruncated(Int32)
  /// varint 非法：continuation 超过 5 字节上限（32 位无符号）
  EBadVarint(Int32)
  /// 未归类输入错误（携带说明文本；INV-C2 下仅作兜底，可判分类优先用上三项）
  EUnknown(String)
}

///|
/// LEB128 varint 编码长度（1–5 字节；32 位无符号上限 0xFFFFFFFF 恰 5 字节）。
pub fn varint_len(value : UInt32) -> Int32 {
  let mut v = value
  let mut n = 0
  while v > 0U {
    v = v >> 7
    n = n + 1
  }
  if n == 0 {
    1
  } else {
    n
  }
}

///|
/// varint（LEB128 无符号 32 位）编码写入 buf[offset..]，返回写入字节数。
/// INV-C3：目标区间不足 → `EBounds(offset, varint_len)`。
pub fn encode_varint(
  value : UInt32,
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[Int32, CodecError] {
  let n = varint_len(value)
  if offset < 0 || offset + n > buf.length() {
    return Err(EBounds(offset, n))
  }
  let mut v = value
  let mut i = 0
  while v >= 0x80U {
    buf[offset + i] = ((v & 0x7FU) | 0x80U).to_byte()
    v = v >> 7
    i = i + 1
  }
  buf[offset + i] = v.to_byte()
  Ok(n)
}

///|
/// varint 解码：返回 (值, 消耗字节数)。显式展开 5 级（32 位上限）。
/// 连续 5 字节仍带 continuation 位 → `EBadVarint(offset)`（INV-C4）。
pub fn decode_varint(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[(UInt32, Int32), CodecError] {
  let mut value = 0U
  let mut shift = 0
  for k in 0..<5 {
    if offset + k >= buf.length() {
      return Err(ETruncated(offset + k + 1))
    }
    let byte = buf[offset + k].to_uint()
    value = value | ((byte & 0x7FU) << shift)
    if byte < 0x80U {
      return Ok((value, k + 1))
    }
    shift = shift + 7
  }
  Err(EBadVarint(offset))
}

///|
/// Int32 按 32 位补码位形重解释为无符号 varint 输入（-1 → 0xFFFFFFFF，
/// 与 RFC 已知向量「-1 32-bit → FF FF FF FF 07 系 0x7FFFFFFF 形；int32_bits(-1) 实为 FF FF FF FF 0F（双形钉测）」对齐）。
pub fn int32_bits(v : Int32) -> UInt32 {
  (v.to_int64() & 0xFFFFFFFFL).to_uint()
}

///|
/// varint 编码到独立缓冲（便捷出口）：返回恰好 `varint_len` 长的字节数组。
pub fn encode_varint_bytes(value : UInt32) -> FixedArray[Byte] {
  let n = varint_len(value)
  let buf : FixedArray[Byte] = FixedArray::make(n, b'\x00')
  match encode_varint(value, buf, 0) {
    Ok(written) => {
      if written != n {
        abort(
          "varint_len 与 encode_varint 写入数不一致（INV-C4 不变式被破坏）",
        )
      }
      buf
    }
    Err(_) =>
      abort(
        "varint_len 长度的缓冲编码失败（INV-C3 不变式被破坏）",
      )
  }
}
