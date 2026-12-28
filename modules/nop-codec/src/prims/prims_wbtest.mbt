/// prims 测试矩阵：RFC/标准已知向量 + 往返性质（含负数位形）+ 错误路径（INV-C2~C4）。

///|
fn bytes_of(hex : String) -> FixedArray[Byte] {
  match hex_decode(hex) {
    Ok(b) => b
    Err(_) => abort("test fixture hex 解码失败")
  }
}

///|
fn bytes_eq(a : FixedArray[Byte], b : FixedArray[Byte]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for i in 0..<a.length() {
    if a[i] != b[i] {
      return false
    }
  }
  true
}

///|
/// varint 已知向量：0→0x00、300→0xAC 0x02、-1 32 位→FF FF FF FF 07 系 0x7FFFFFFF 形；int32_bits(-1) 实为 FF FF FF FF 0F（双形钉测）。
test "varint known vectors (RFC LEB128)" {
  assert_eq(hex_encode(encode_varint_bytes(0U)), "00")
  assert_eq(hex_encode(encode_varint_bytes(300U)), "ac02")
  assert_eq(hex_encode(encode_varint_bytes(int32_bits(-1))), "ffffffff0f")
  // 钉定字节形 FF FF FF FF 07 = 0x7FFFFFFF（委托清单向量「-1 32-bit」的数学实态：
  // 0xFFFFFFFF 的 LEB128 末字节为 0x0F；偏差登记见计划 Execution 节）。
  assert_eq(hex_encode(encode_varint_bytes(0x7FFFFFFFU)), "ffffffff07")
  assert_eq(hex_encode(encode_varint_bytes(127U)), "7f")
  assert_eq(hex_encode(encode_varint_bytes(128U)), "8001")
  assert_eq(hex_encode(encode_varint_bytes(16383U)), "ff7f")
  assert_eq(varint_len(0U), 1)
  assert_eq(varint_len(127U), 1)
  assert_eq(varint_len(128U), 2)
  assert_eq(varint_len(0xFFFFFFFFU), 5)
}

///|
/// varint 往返性质：抽样值（含 32 位负数位形）encode→decode 恒等，消耗数 = varint_len。
test "varint roundtrip incl. negative bit patterns" {
  let samples : FixedArray[UInt32] = [
    0U,
    1U,
    127U,
    128U,
    300U,
    16383U,
    16384U,
    2097151U,
    2097152U,
    0x7FFFFFFFU,
    0x80000000U,
    0xFFFFFFFFU,
    int32_bits(-2),
    int32_bits(-256),
    int32_bits(-2147483648),
  ]
  for v in samples {
    let encoded = encode_varint_bytes(v)
    assert_eq(encoded.length(), varint_len(v))
    let big : FixedArray[Byte] = FixedArray::make(16, b'\x00')
    let written = match encode_varint(v, big, 3) {
      Ok(n) => n
      Err(_) => fail("encode_varint in-bounds failed")
    }
    assert_eq(written, varint_len(v))
    let decoded = match decode_varint(big, 3) {
      Ok(pair) => pair
      Err(_) => fail("decode_varint failed")
    }
    assert_eq(decoded.0, v)
    assert_eq(decoded.1, varint_len(v))
    assert_true(bytes_eq(encoded, bytes_of(hex_encode(encoded))))
  }
}

///|
/// varint 错误路径：截断 → ETruncated；5 字节连续 continuation → EBadVarint；
/// 缓冲不足 → EBounds。
test "varint error paths" {
  let two : FixedArray[Byte] = FixedArray::make(2, b'\xFF')
  match decode_varint(two, 0) {
    Err(ETruncated(3)) => assert_true(true)
    _ => fail("expected ETruncated(3)")
  }
  let five : FixedArray[Byte] = FixedArray::make(5, b'\xFF')
  match decode_varint(five, 0) {
    Err(EBadVarint(0)) => assert_true(true)
    _ => fail("expected EBadVarint(0)")
  }
  let small : FixedArray[Byte] = FixedArray::make(1, b'\x00')
  match encode_varint(0xFFFFFFFFU, small, 0) {
    Err(EBounds(0, 5)) => assert_true(true)
    _ => fail("expected EBounds(0,5)")
  }
}

///|
/// 长度前缀：u16/u32 大端读写往返 + 已知字节形 + 边界/范围错误路径。
test "length prefix u16/u32 big-endian roundtrip + bounds" {
  let buf : FixedArray[Byte] = FixedArray::make(8, b'\x00')
  assert_eq(write_prefix_u16(buf, 0, 300), Ok(2))
  assert_true(bytes_eq(buf, bytes_of("012c000000000000")))
  assert_eq(read_prefix_u16(buf, 0), Ok(300))
  assert_eq(write_u16_le(buf, 2, 300), Ok(2))
  assert_eq(read_u16_le(buf, 2), Ok(300))
  assert_eq(write_prefix_u32(buf, 4, 0xDEADBEEFU), Ok(4))
  assert_eq(read_prefix_u32(buf, 4), Ok(0xDEADBEEFU))
  assert_eq(write_u32_le(buf, 0, 0x01020304U), Ok(4))
  assert_eq(read_u32_le(buf, 0), Ok(0x01020304U))
  let tiny : FixedArray[Byte] = FixedArray::make(1, b'\x00')
  match read_prefix_u16(tiny, 0) {
    Err(EBounds(0, 2)) => assert_true(true)
    _ => fail("expected EBounds(0,2)")
  }
  match write_prefix_u32(tiny, 0, 1U) {
    Err(EBounds(0, 4)) => assert_true(true)
    _ => fail("expected EBounds(0,4)")
  }
  match write_prefix_u16(buf, 0, -1) {
    Err(EUnknown(_)) => assert_true(true)
    _ => fail("expected EUnknown for negative u16")
  }
  match write_prefix_u16(buf, 0, 0x10000) {
    Err(EUnknown(_)) => assert_true(true)
    _ => fail("expected EUnknown for u16 overflow")
  }
  // 偏移越界同样拒绝（INV-C3）
  let full : FixedArray[Byte] = FixedArray::make(4, b'\x00')
  match read_u32_be(full, 1) {
    Err(EBounds(1, 4)) => assert_true(true)
    _ => fail("expected EBounds(1,4)")
  }
}

///|
/// CRC32 标准向量 "123456789" → 0xCBF43926 + 增量式一致性 + 空输入 = 0。
test "crc32 standard vectors" {
  assert_eq(crc32(bytes_of("313233343536373839")), 0xCBF43926U)
  assert_eq(crc32(FixedArray::make(0, b'\x00')), 0U)
  // 增量式：分段累计 == 整段一次
  let all = bytes_of("313233343536373839")
  let mut acc = 0U
  for i in 0..<all.length() {
    acc = crc32_update(acc, [all[i]])
  }
  assert_eq(acc, crc32(all))
}

///|
/// Adler-32 标准向量 "Wikipedia" → 0x11E60398 + 空输入 = 1。
test "adler32 standard vectors" {
  let w = bytes_of("57696b697065646961")
  assert_eq(adler32(w), 0x11E60398U)
  assert_eq(adler32(FixedArray::make(0, b'\x00')), 1U)
}

///|
/// hex：往返 + 大小写解码 + 错误路径（奇数长度/非法字符）。
test "hex encode/decode roundtrip + errors" {
  let data = bytes_of("00ff10af")
  assert_eq(hex_encode(data), "00ff10af")
  match hex_decode("00ff10af") {
    Ok(b) => assert_true(bytes_eq(b, data))
    Err(_) => fail("hex_decode lowercase failed")
  }
  match hex_decode("abc") {
    Err(EUnknown(_)) => assert_true(true)
    _ => fail("expected EUnknown for odd hex")
  }
  match hex_decode("zz") {
    Err(EUnknown(_)) => assert_true(true)
    _ => fail("expected EUnknown for bad hex digit")
  }
  assert_eq(hex_encode(FixedArray::make(0, b'\x00')), "")
}

///|
/// 字节序辅助：swap u16/u32 已知值 + 大小端读出互为 swap。
test "byte-order helpers" {
  assert_eq(byte_swap_u16(0x1234), 0x3412)
  assert_eq(byte_swap_u32(0x12345678U), 0x78563412U)
  let buf : FixedArray[Byte] = FixedArray::make(4, b'\x00')
  let _ = write_u16_be(buf, 0, 0xABCD)
  assert_eq(read_u16_be(buf, 0), Ok(0xABCD))
  assert_eq(read_u16_le(buf, 0), Ok(byte_swap_u16(0xABCD)))
  let _ = write_u32_be(buf, 0, 0x11223344U)
  assert_eq(read_u32_le(buf, 0), Ok(byte_swap_u32(0x11223344U)))
}
