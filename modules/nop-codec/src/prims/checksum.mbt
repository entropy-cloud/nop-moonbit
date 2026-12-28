/// 校验和：CRC32（IEEE 802.3，反射输入/输出，poly 0xEDB88320）与 Adler-32（RFC 1950）。
/// 纯查表法（表每调用内构造，保持 INV-C1 纯函数无全局可变态）；非密码学校验和，
/// 不属哈希红线。标准向量钉定：CRC32("123456789")=0xCBF43926、
/// Adler32("Wikipedia")=0x11E60398。

///|
/// CRC32（IEEE，查表法）：返回 32 位无符号校验值。
pub fn crc32(data : FixedArray[Byte]) -> UInt32 {
  crc32_update(0U, data)
}

///|
/// CRC32 增量式：从 `init`（前段累计值或 0）继续累计。表驱动，反射算法
///（poly 0xEDB88320），初值/终值处理与标准 zlib `crc32` 一致。
pub fn crc32_update(init : UInt32, data : FixedArray[Byte]) -> UInt32 {
  let table : FixedArray[UInt32] = FixedArray::make(256, 0U)
  for i in 0..<256 {
    let mut c = i.reinterpret_as_uint()
    for _k in 0..<8 {
      if (c & 1U) == 1U {
        c = (c >> 1) ^ 0xEDB88320U
      } else {
        c = c >> 1
      }
    }
    table[i] = c
  }
  let mut c = init ^ 0xFFFFFFFFU
  for i in 0..<data.length() {
    let idx = ((c ^ data[i].to_uint()) & 0xFFU).reinterpret_as_int()
    c = (c >> 8) ^ table[idx]
  }
  c ^ 0xFFFFFFFFU
}

///|
/// Adler-32（RFC 1950）：s1=1+len 模 65521 累加、s2=+s1 模 65521 累加，
/// 返回 (s2<<16)|s1。标准向量 "Wikipedia" → 0x11E60398。
pub fn adler32(data : FixedArray[Byte]) -> UInt32 {
  let mod_adler : Int64 = 65521L
  let mut s1 : Int64 = 1L
  let mut s2 : Int64 = 0L
  for i in 0..<data.length() {
    s1 = (s1 + data[i].to_int().to_int64()) % mod_adler
    s2 = (s2 + s1) % mod_adler
  }
  ((s2 << 16) | s1).to_uint()
}
