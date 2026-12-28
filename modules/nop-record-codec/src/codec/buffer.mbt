/// INV-C1 缓冲投影：ByteBuf = 宿主（闭裁决 (c)）——上游唯一 ByteBuf 触点为
/// nop-record/…/record/netty/ByteBufBinaryDataReader|Writer；本包以可增长字节数组
/// 承载 write/read-index 语义（IBinaryDataWriter writeS1/U1/S2be/S2le/U2be/U2le/
/// S4be/S4le/S8be/S8le/F8be/F8le 家族投影）。无 IO（INV 纯函数）。

///|
/// 字节序（EndianKind.little/big 投影——ModelBasedPacketCodec lengthEndian 缺省
/// 取 codecModel defaultEndian）。
#derive(Eq, Debug)
pub(all) enum Endian {
  Big
  Little
}

///|
/// 可增长写缓冲（ByteBuf writerIndex 语义投影）。
pub struct ByteWriter {
  priv mut buf : FixedArray[Byte]
  priv mut len : Int32
}

///|
pub fn ByteWriter::new(cap~ : Int32 = 16) -> ByteWriter {
  let n = if cap < 16 { 16 } else { cap }
  { buf: FixedArray::make(n, b'\x00'), len: 0, }
}

///|
fn ByteWriter::ensure(self : ByteWriter, n : Int32) -> Unit {
  if self.len + n > self.buf.length() {
    let mut cap = self.buf.length() * 2
    while cap < self.len + n {
      cap = cap * 2
    }
    let nb : FixedArray[Byte] = FixedArray::make(cap, b'\x00')
    for i in 0..<self.len {
      nb[i] = self.buf[i]
    }
    self.buf = nb
  }
}

///|
pub fn ByteWriter::length(self : ByteWriter) -> Int32 {
  self.len
}

///|
/// 定宽单字节写（低 8 位截断，同 Netty writeByte）。
pub fn ByteWriter::write_u8(self : ByteWriter, v : Int32) -> Unit {
  self.ensure(1)
  self.buf[self.len] = (v & 0xFF).to_byte()
  self.len = self.len + 1
}

///|
pub fn ByteWriter::write_u16be(self : ByteWriter, v : Int32) -> Unit {
  self.ensure(2)
  self.buf[self.len] = ((v >> 8) & 0xFF).to_byte()
  self.buf[self.len + 1] = (v & 0xFF).to_byte()
  self.len = self.len + 2
}

///|
pub fn ByteWriter::write_u16le(self : ByteWriter, v : Int32) -> Unit {
  self.ensure(2)
  self.buf[self.len] = (v & 0xFF).to_byte()
  self.buf[self.len + 1] = ((v >> 8) & 0xFF).to_byte()
  self.len = self.len + 2
}

///|
/// 3 字节 medium（getUnsignedMedium/writeMedium 面）。
pub fn ByteWriter::write_u24be(self : ByteWriter, v : Int32) -> Unit {
  self.ensure(3)
  self.buf[self.len] = ((v >> 16) & 0xFF).to_byte()
  self.buf[self.len + 1] = ((v >> 8) & 0xFF).to_byte()
  self.buf[self.len + 2] = (v & 0xFF).to_byte()
  self.len = self.len + 3
}

///|
pub fn ByteWriter::write_u24le(self : ByteWriter, v : Int32) -> Unit {
  self.ensure(3)
  self.buf[self.len] = (v & 0xFF).to_byte()
  self.buf[self.len + 1] = ((v >> 8) & 0xFF).to_byte()
  self.buf[self.len + 2] = ((v >> 16) & 0xFF).to_byte()
  self.len = self.len + 3
}

///|
pub fn ByteWriter::write_u32be(self : ByteWriter, v : UInt32) -> Unit {
  self.ensure(4)
  let u = v.reinterpret_as_int()
  self.buf[self.len] = ((u >> 24) & 0xFF).to_byte()
  self.buf[self.len + 1] = ((u >> 16) & 0xFF).to_byte()
  self.buf[self.len + 2] = ((u >> 8) & 0xFF).to_byte()
  self.buf[self.len + 3] = (u & 0xFF).to_byte()
  self.len = self.len + 4
}

///|
pub fn ByteWriter::write_u32le(self : ByteWriter, v : UInt32) -> Unit {
  self.ensure(4)
  let u = v.reinterpret_as_int()
  self.buf[self.len] = (u & 0xFF).to_byte()
  self.buf[self.len + 1] = ((u >> 8) & 0xFF).to_byte()
  self.buf[self.len + 2] = ((u >> 16) & 0xFF).to_byte()
  self.buf[self.len + 3] = ((u >> 24) & 0xFF).to_byte()
  self.len = self.len + 4
}

///|
/// 8 字节（writeLong/getLong 面——上游 8 字节长度字段按有符号 long 读）。
pub fn ByteWriter::write_u64be(self : ByteWriter, v : Int64) -> Unit {
  self.ensure(8)
  for k in 0..<8 {
    let shift = (7 - k) * 8
    self.buf[self.len + k] = ((v >> shift) & 0xFFL).to_byte()
  }
  self.len = self.len + 8
}

///|
pub fn ByteWriter::write_u64le(self : ByteWriter, v : Int64) -> Unit {
  self.ensure(8)
  for k in 0..<8 {
    let shift = k * 8
    self.buf[self.len + k] = ((v >> shift) & 0xFFL).to_byte()
  }
  self.len = self.len + 8
}

///|
/// F8be/F8le（Double 位投影，IBinaryDataWriter writeF8be/writeF8le 面）。
pub fn ByteWriter::write_f64be(self : ByteWriter, v : Double) -> Unit {
  self.write_u64be(v.reinterpret_as_uint64().reinterpret_as_int64())
}

///|
pub fn ByteWriter::write_f64le(self : ByteWriter, v : Double) -> Unit {
  self.write_u64le(v.reinterpret_as_uint64().reinterpret_as_int64())
}

///|
pub fn ByteWriter::write_bytes(
  self : ByteWriter,
  bs : FixedArray[Byte],
) -> Unit {
  self.ensure(bs.length())
  for i in 0..<bs.length() {
    self.buf[self.len + i] = bs[i]
  }
  self.len = self.len + bs.length()
}

///|
/// 丢弃 writerIndex 之后内容并回退写指针（encodeToBuf 回填长度字段用）。
pub fn ByteWriter::truncate(self : ByteWriter, new_len : Int32) -> Unit {
  self.len = new_len
}

///|
pub fn ByteWriter::to_bytes(self : ByteWriter) -> FixedArray[Byte] {
  let out : FixedArray[Byte] = FixedArray::make(self.len, b'\x00')
  for i in 0..<self.len {
    out[i] = self.buf[i]
  }
  out
}

///|
/// 只读读缓冲（ByteBuf readerIndex 语义投影；ByteBufBinaryDataReader 面）。
pub struct ByteReader {
  priv bytes : FixedArray[Byte]
  priv mut pos : Int32
}

///|
pub fn ByteReader::new(bytes : FixedArray[Byte]) -> ByteReader {
  { bytes, pos: 0, }
}

///|
pub fn ByteReader::remaining(self : ByteReader) -> Int32 {
  self.bytes.length() - self.pos
}

///|
pub fn ByteReader::pos(self : ByteReader) -> Int32 {
  self.pos
}

///|
pub fn ByteReader::skip(self : ByteReader, n : Int32) -> Unit {
  self.pos = self.pos + n
}

///|
fn ByteReader::need(self : ByteReader, n : Int32) -> Unit raise CodecError {
  if self.remaining() < n {
    raise CodecError::NoEnoughData(n, self.remaining())
  }
}

///|
pub fn ByteReader::read_u8(self : ByteReader) -> Int32 raise CodecError {
  self.need(1)
  let v = self.bytes[self.pos].to_int() & 0xFF
  self.pos = self.pos + 1
  v
}

///|
pub fn ByteReader::read_u16be(self : ByteReader) -> Int32 raise CodecError {
  self.need(2)
  let hi = self.read_u8()
  let lo = self.read_u8()
  (hi << 8) | lo
}

///|
pub fn ByteReader::read_u16le(self : ByteReader) -> Int32 raise CodecError {
  self.need(2)
  let lo = self.read_u8()
  let hi = self.read_u8()
  (hi << 8) | lo
}

///|
pub fn ByteReader::read_u24be(self : ByteReader) -> Int32 raise CodecError {
  self.need(3)
  let b0 = self.read_u8()
  let b1 = self.read_u8()
  let b2 = self.read_u8()
  (b0 << 16) | (b1 << 8) | b2
}

///|
pub fn ByteReader::read_u24le(self : ByteReader) -> Int32 raise CodecError {
  self.need(3)
  let b0 = self.read_u8()
  let b1 = self.read_u8()
  let b2 = self.read_u8()
  (b2 << 16) | (b1 << 8) | b0
}

///|
/// 无符号 32 位读（getUnsignedInt 面）——以 Int64 承载全值域。
pub fn ByteReader::read_u32(
  self : ByteReader,
  endian~ : Endian = Big,
) -> Int64 raise CodecError {
  self.need(4)
  let mut v : Int64 = 0L
  for k in 0..<4 {
    let b = self.read_u8().to_int64()
    v = if endian is Big { (v << 8) | b } else { v | (b << (k * 8)) }
  }
  v
}

///|
/// 有符号 64 位读（getLong 面——上游 8 字节长度字段按有符号 long）。
pub fn ByteReader::read_i64(
  self : ByteReader,
  endian~ : Endian = Big,
) -> Int64 raise CodecError {
  self.need(8)
  let mut v : Int64 = 0L
  for k in 0..<8 {
    let b = self.read_u8().to_int64()
    v = if endian is Big { (v << 8) | b } else { v | (b << (k * 8)) }
  }
  v
}

///|
/// F8be/F8le 读（Double 位投影）。
pub fn ByteReader::read_f64(
  self : ByteReader,
  endian~ : Endian = Big,
) -> Double raise CodecError {
  self.read_i64(endian~).reinterpret_as_uint64().reinterpret_as_double()
}

///|
pub fn ByteReader::read_bytes(
  self : ByteReader,
  n : Int32,
) -> FixedArray[Byte] raise CodecError {
  self.need(n)
  let out : FixedArray[Byte] = FixedArray::make(n, b'\x00')
  for i in 0..<n {
    out[i] = self.bytes[self.pos + i]
  }
  self.pos = self.pos + n
  out
}
