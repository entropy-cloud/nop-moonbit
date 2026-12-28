/// 十六进制辅助：字节组 ↔ hex 文本（小写输出，解码大小写均收）；
/// 非法字符 → `EUnknown`（INV-C2 兜底面），奇数长度 → `EUnknown`。

///|
const HEX_DIGITS : String = "0123456789abcdef"

///|
/// 字节组编码为小写 hex 文本。
pub fn hex_encode(data : FixedArray[Byte]) -> String {
  let sb = StringBuilder()
  for i in 0..<data.length() {
    let v = data[i].to_int() & 0xFF
    sb.write_char(HEX_DIGITS[(v >> 4) & 0xF].unsafe_to_char())
    sb.write_char(HEX_DIGITS[v & 0xF].unsafe_to_char())
  }
  sb.to_string()
}

///|
fn hex_val(code : Int32) -> Result[Int32, CodecError] {
  if code >= 0x30 && code <= 0x39 {
    Ok(code - 0x30)
  } else if code >= 0x61 && code <= 0x66 {
    Ok(code - 0x61 + 10)
  } else if code >= 0x41 && code <= 0x46 {
    Ok(code - 0x41 + 10)
  } else {
    Err(EUnknown("invalid hex digit code \{code}"))
  }
}

///|
/// hex 文本解码为字节组（奇数长度 → `EUnknown`；非法字符 → `EUnknown`）。
pub fn hex_decode(s : String) -> Result[FixedArray[Byte], CodecError] {
  if s.length() % 2 != 0 {
    return Err(EUnknown("hex length must be even: \{s.length()}"))
  }
  let out : FixedArray[Byte] = FixedArray::make(s.length() / 2, b'\x00')
  for i in 0..<(s.length() / 2) {
    let hi = match hex_val(s[i * 2].to_int()) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let lo = match hex_val(s[i * 2 + 1].to_int()) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    out[i] = ((hi << 4) | lo).to_byte()
  }
  Ok(out)
}
