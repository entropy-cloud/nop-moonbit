/// porting_verify/protocol_parsing — 07-porting-difficulties/nop-app-iot/01-protocol-parsing.md §5
/// [V] 验证包：Modbus RTU 帧构造/解析纯函数 + CRC16 + 遥测事件投影（最小实现）。

///|
/// 错误分类（INV-4 有限枚举）
#derive(Eq, Debug)
pub(all) enum FrameError {
  CrcError(Int32, Int32)
  LengthError(Int32, Int32)
  FuncCodeError(Int32)
  Timeout
}

///|
/// CRC16/Modbus：多项式 0xA001（0x8005 反射），初值 0xFFFF，低位在前（INV-2）
pub fn crc16_modbus(
  data : FixedArray[Byte],
  start : Int32,
  len : Int32,
) -> Int32 {
  let mut crc = 0xFFFF
  for i in start..<(start + len) {
    crc = crc ^ (data[i].to_int() & 0xFF)
    let mut bit = 0
    while bit < 8 {
      if (crc & 1) == 1 {
        crc = (crc >> 1) ^ 0xA001
      } else {
        crc = crc >> 1
      }
      bit += 1
    }
  }
  crc
}

///|
fn push_u16_be(buf : FixedArray[Byte], idx : Int32, v : Int32) -> Unit {
  buf[idx] = ((v >> 8) & 0xFF).to_byte()
  buf[idx + 1] = (v & 0xFF).to_byte()
}

///|
fn push_crc_le(buf : FixedArray[Byte], body_len : Int32) -> Unit {
  let crc = crc16_modbus(buf, 0, body_len)
  buf[body_len] = (crc & 0xFF).to_byte()
  buf[body_len + 1] = ((crc >> 8) & 0xFF).to_byte()
}

///|
/// 请求帧：slave + func(0x03) + start(2B 大端) + quantity(2B 大端) + CRC16(2B 小端)
pub fn build_read_request(
  slave : Int32,
  start_addr : Int32,
  quantity : Int32,
) -> FixedArray[Byte] {
  let buf : FixedArray[Byte] = FixedArray::make(8, b'\x00')
  buf[0] = slave.to_byte()
  buf[1] = b'\x03'
  push_u16_be(buf, 2, start_addr)
  push_u16_be(buf, 4, quantity)
  push_crc_le(buf, 6)
  buf
}

///|
/// 响应帧：slave + func(0x03) + byte_count + registers(2B 大端 each) + CRC16(2B 小端)
pub fn build_read_response(
  slave : Int32,
  registers : FixedArray[Int32],
) -> FixedArray[Byte] {
  let n = registers.length()
  let buf : FixedArray[Byte] = FixedArray::make(5 + 2 * n, b'\x00')
  buf[0] = slave.to_byte()
  buf[1] = b'\x03'
  buf[2] = (2 * n).to_byte()
  for i in 0..<n {
    push_u16_be(buf, 3 + 2 * i, registers[i])
  }
  push_crc_le(buf, 3 + 2 * n)
  buf
}

///|
fn check_crc(
  buf : FixedArray[Byte],
  frame_len : Int32,
) -> Result[Unit, FrameError] {
  let expected = crc16_modbus(buf, 0, frame_len - 2)
  let got_lo = buf[frame_len - 2].to_int() & 0xFF
  let got_hi = buf[frame_len - 1].to_int() & 0xFF
  let got = got_lo | (got_hi << 8)
  if got == expected {
    Ok(())
  } else {
    Err(FrameError::CrcError(expected, got))
  }
}

///|
/// 解析请求：长度 → CRC → 功能码三级校验，输出 (slave, start, quantity, crc)
pub fn parse_request(
  buf : FixedArray[Byte],
) -> Result[(Int32, Int32, Int32, Int32), FrameError] {
  if buf.length() != 8 {
    return Err(FrameError::LengthError(8, buf.length()))
  }
  match check_crc(buf, 8) {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  if (buf[1].to_int() & 0xFF) != 0x03 {
    return Err(FrameError::FuncCodeError(buf[1].to_int() & 0xFF))
  }
  let start = ((buf[2].to_int() & 0xFF) << 8) | (buf[3].to_int() & 0xFF)
  let quantity = ((buf[4].to_int() & 0xFF) << 8) | (buf[5].to_int() & 0xFF)
  Ok((buf[0].to_int() & 0xFF, start, quantity, 0))
}

///|
/// 解析响应：长度 → CRC → 功能码三级校验，输出寄存器数组
pub fn parse_response(
  buf : FixedArray[Byte],
) -> Result[FixedArray[Int32], FrameError] {
  let n = buf.length()
  if n < 5 || n != 5 + (buf[2].to_int() & 0xFF) {
    return Err(FrameError::LengthError(5, n))
  }
  match check_crc(buf, n) {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let func = buf[1].to_int() & 0xFF
  if func != 0x03 {
    return Err(FrameError::FuncCodeError(func)) // 异常响应 0x83 = 0x03|0x80
  }
  let regs : FixedArray[Int32] = FixedArray::make((n - 5) / 2, 0)
  for i in 0..<regs.length() {
    regs[i] = ((buf[3 + 2 * i].to_int() & 0xFF) << 8) |
      (buf[4 + 2 * i].to_int() & 0xFF)
  }
  Ok(regs)
}

///|
/// Value 最小投影（WI8）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VInt(Int64)
  VStr(String)
}

///|
/// 统一遥测事件
#derive(Eq, Debug)
pub(all) struct TelemetryEvent {
  device_key : String
  metric : String
  value : Value
  ts : Int64
  quality : Int32
}

///|
/// 帧错误 → 质量位负值（错误分类可判定 → 统一出口）
pub fn error_quality(e : FrameError) -> Int32 {
  match e {
    CrcError(_, _) => -1
    LengthError(_, _) => -2
    FuncCodeError(_) => -3
    Timeout => -4
  }
}

///|
/// 解码产物 → 遥测事件（metric 命名约定 metric_{addr}，raw u16 → VInt）
pub fn registers_to_telemetry(
  slave : Int32,
  start_addr : Int32,
  regs : FixedArray[Int32],
  ts : Int64,
) -> Array[TelemetryEvent] {
  let out : Array[TelemetryEvent] = []
  for i in 0..<regs.length() {
    out.push({
      device_key: "modbus:\{slave}",
      metric: "metric_\{start_addr + i}",
      value: VInt(regs[i].to_int64()),
      ts,
      quality: 0,
    })
  }
  out
}

///|
test "请求/响应往返恒等（重编码逐字节相等）" {
  let req = build_read_request(1, 0x0000, 2)
  let parsed = parse_request(req)
  let (slave, start, quantity, _) = match parsed {
    Ok(t) => t
    Err(_) => (0, 0, 0, 0)
  }
  assert_eq(slave, 1)
  assert_eq(start, 0)
  assert_eq(quantity, 2)
  let rebuilt = build_read_request(slave, start, quantity)
  for i in 0..<8 {
    assert_eq(rebuilt[i], req[i])
  }
  let resp = build_read_response(1, FixedArray::from_array([100, 200]))
  let regs : FixedArray[Int32] = match parse_response(resp) {
    Ok(r) => r
    Err(_) => FixedArray::make(0, 0)
  }
  assert_eq(regs.length(), 2)
  assert_eq(regs[0], 100)
  assert_eq(regs[1], 200)
}

///|
test "CRC 破坏检出（数据区翻转一字节）" {
  let resp = build_read_response(1, FixedArray::from_array([7]))
  let tampered : FixedArray[Byte] = FixedArray::make(resp.length(), b'\x00')
  for i in 0..<resp.length() {
    tampered[i] = resp[i]
  }
  tampered[3] = (tampered[3].to_int() ^ 0x01).to_byte()
  let outcome = parse_response(tampered)
  match outcome {
    Err(FrameError::CrcError(_, _)) => ()
    _ => fail("expected CrcError")
  }
}

///|
test "长度错与异常功能码分类" {
  let truncated : FixedArray[Byte] = FixedArray::make(6, b'\x00')
  let short = parse_request(truncated)
  match short {
    Err(FrameError::LengthError(_, _)) => ()
    _ => fail("expected LengthError")
  }
  // 异常响应：func = 0x03|0x80 = 0x83
  let bad_func : FixedArray[Byte] = FixedArray::make(7, b'\x00')
  bad_func[0] = b'\x01'
  bad_func[1] = b'\x83'
  bad_func[2] = b'\x02'
  // 重算 CRC 使其通过，专测功能码分类
  let crc = crc16_modbus(bad_func, 0, 5)
  bad_func[5] = (crc & 0xFF).to_byte()
  bad_func[6] = ((crc >> 8) & 0xFF).to_byte()
  match parse_response(bad_func) {
    Err(FrameError::FuncCodeError(code)) => assert_eq(code, 0x83)
    _ => fail("expected FuncCodeError(0x83)")
  }
}

///|
test "解码产物 → 遥测事件 + 错误质量位出口" {
  let events = registers_to_telemetry(
    1,
    100,
    FixedArray::from_array([5, 6]),
    1700000000000L,
  )
  assert_eq(events.length(), 2)
  assert_eq(events[0].metric, "metric_100")
  assert_eq(events[1].metric, "metric_101")
  assert_eq(events[1].value, VInt(6L))
  assert_eq(events[1].quality, 0)
  assert_eq(error_quality(FrameError::CrcError(1, 2)), -1)
  assert_eq(error_quality(FrameError::Timeout), -4)
}
