/// 字节序辅助：大端/小端 u16/u32 读写 + 字节交换。全部走 INV-C3 边界检查
/// （越界 → `EBounds(offset, needed)`），读截断 → `EBounds`（读取需要整段）。

///|
fn check(
  buf : FixedArray[Byte],
  offset : Int32,
  needed : Int32,
) -> Result[Unit, CodecError] {
  if offset < 0 || offset + needed > buf.length() {
    Err(EBounds(offset, needed))
  } else {
    Ok(())
  }
}

///|
/// 大端 u16 写入 buf[offset..]（2 字节），返回写入数。
pub fn write_u16_be(
  buf : FixedArray[Byte],
  offset : Int32,
  v : Int32,
) -> Result[Int32, CodecError] {
  match check(buf, offset, 2) {
    Ok(_) => {
      buf[offset] = ((v >> 8) & 0xFF).to_byte()
      buf[offset + 1] = (v & 0xFF).to_byte()
      Ok(2)
    }
    Err(e) => Err(e)
  }
}

///|
/// 小端 u16 写入 buf[offset..]（2 字节），返回写入数。
pub fn write_u16_le(
  buf : FixedArray[Byte],
  offset : Int32,
  v : Int32,
) -> Result[Int32, CodecError] {
  match check(buf, offset, 2) {
    Ok(_) => {
      buf[offset] = (v & 0xFF).to_byte()
      buf[offset + 1] = ((v >> 8) & 0xFF).to_byte()
      Ok(2)
    }
    Err(e) => Err(e)
  }
}

///|
/// 大端 u16 读取 buf[offset..]。
pub fn read_u16_be(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[Int32, CodecError] {
  match check(buf, offset, 2) {
    Ok(_) =>
      Ok(
        ((buf[offset].to_int() << 8) & 0xFF00) |
        (buf[offset + 1].to_int() & 0xFF),
      )
    Err(e) => Err(e)
  }
}

///|
/// 小端 u16 读取 buf[offset..]。
pub fn read_u16_le(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[Int32, CodecError] {
  match check(buf, offset, 2) {
    Ok(_) =>
      Ok(
        (buf[offset].to_int() & 0xFF) |
        ((buf[offset + 1].to_int() << 8) & 0xFF00),
      )
    Err(e) => Err(e)
  }
}

///|
/// 大端 u32 写入 buf[offset..]（4 字节），返回写入数。
pub fn write_u32_be(
  buf : FixedArray[Byte],
  offset : Int32,
  v : UInt32,
) -> Result[Int32, CodecError] {
  match check(buf, offset, 4) {
    Ok(_) => {
      buf[offset] = ((v >> 24) & 0xFFU).to_byte()
      buf[offset + 1] = ((v >> 16) & 0xFFU).to_byte()
      buf[offset + 2] = ((v >> 8) & 0xFFU).to_byte()
      buf[offset + 3] = (v & 0xFFU).to_byte()
      Ok(4)
    }
    Err(e) => Err(e)
  }
}

///|
/// 小端 u32 写入 buf[offset..]（4 字节），返回写入数。
pub fn write_u32_le(
  buf : FixedArray[Byte],
  offset : Int32,
  v : UInt32,
) -> Result[Int32, CodecError] {
  match check(buf, offset, 4) {
    Ok(_) => {
      buf[offset] = (v & 0xFFU).to_byte()
      buf[offset + 1] = ((v >> 8) & 0xFFU).to_byte()
      buf[offset + 2] = ((v >> 16) & 0xFFU).to_byte()
      buf[offset + 3] = ((v >> 24) & 0xFFU).to_byte()
      Ok(4)
    }
    Err(e) => Err(e)
  }
}

///|
/// 大端 u32 读取 buf[offset..]。
pub fn read_u32_be(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[UInt32, CodecError] {
  match check(buf, offset, 4) {
    Ok(_) => {
      let b0 = buf[offset].to_uint()
      let b1 = buf[offset + 1].to_uint()
      let b2 = buf[offset + 2].to_uint()
      let b3 = buf[offset + 3].to_uint()
      Ok((b0 << 24) | (b1 << 16) | (b2 << 8) | b3)
    }
    Err(e) => Err(e)
  }
}

///|
/// 小端 u32 读取 buf[offset..]。
pub fn read_u32_le(
  buf : FixedArray[Byte],
  offset : Int32,
) -> Result[UInt32, CodecError] {
  match check(buf, offset, 4) {
    Ok(_) => {
      let b0 = buf[offset].to_uint()
      let b1 = buf[offset + 1].to_uint()
      let b2 = buf[offset + 2].to_uint()
      let b3 = buf[offset + 3].to_uint()
      Ok((b3 << 24) | (b2 << 16) | (b1 << 8) | b0)
    }
    Err(e) => Err(e)
  }
}

///|
/// u16 字节交换（低 16 位内高低字节互换）。
pub fn byte_swap_u16(v : Int32) -> Int32 {
  (((v & 0xFF) << 8) | ((v >> 8) & 0xFF)) & 0xFFFF
}

///|
/// u32 字节交换（四字节反序）。
pub fn byte_swap_u32(v : UInt32) -> UInt32 {
  ((v & 0xFFU) << 24) |
  ((v & 0xFF00U) << 8) |
  ((v >> 8) & 0xFF00U) |
  ((v >> 24) & 0xFFU)
}
