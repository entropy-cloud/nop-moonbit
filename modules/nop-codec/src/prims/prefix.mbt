/// 长度前缀原语：大端 u16/u32 前缀读写（roadmap WI1「长度前缀帧（u16/u32 前缀读写）」
/// 综合面；字节序与边界语义复用 byteorder.mbt 原语，INV-C3 适用）。

///|
/// 大端 u16 长度前缀读取（帧头语义别名）。
pub fn read_prefix_u16(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[Int32, CodecError] {
  read_u16_be(buf, offset)
}

///|
/// 大端 u32 长度前缀读取（帧头语义别名）。
pub fn read_prefix_u32(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[UInt32, CodecError] {
  read_u32_be(buf, offset)
}

///|
/// 大端 u16 长度前缀写入。
pub fn write_prefix_u16(
  buf : FixedArray[Byte],
  offset : Int32,
  v : Int32,
) -> Result[Int32, CodecError] {
  if v < 0 || v > 0xFFFF {
    return Err(EUnknown("u16 prefix out of range: \{v}"))
  }
  write_u16_be(buf, offset, v)
}

///|
/// 大端 u32 长度前缀写入（UInt 全域合法，仅转发边界检查）。
pub fn write_prefix_u32(
  buf : FixedArray[Byte],
  offset : Int32,
  v : UInt32,
) -> Result[Int32, CodecError] {
  write_u32_be(buf, offset, v)
}
