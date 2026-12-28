// MoonBit module manifest for nop-record-codec (WI24 nop-engines-formats).
name = "entropy-cloud/nop-record-codec"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Binary record codec for the nop platform port (WI24 nop-engines-formats; ISS-0022 rename of roadmap name nop-record-netty): the length-field packet framing face projected from nop-format/nop-record codec/impl/ModelBasedPacketCodec.java (maxFrameLength / lengthFieldOffset / lengthFieldLength / lengthAdjustment / initialBytesToStrip=0 hard limit / lengthEndian; determinePacketLength + decodeFromBuf:167 + encodeToBuf:216 semantics incl. ERR_RECORD_FIELD_LENGTH_IS_TOO_LARGE/TOO_SMALL/NEGATIVE and ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH), the record encode/decode pure face (ModelBasedBinaryRecordSerializer + ModelBasedBinaryRecordDeserializer over a closed FieldSchema/FieldValue projection — upstream drives field order/types from RecordObjectMeta; the IEvalFunction decode/encodeTypeDecider is an injected closure, adjudication (e)), the scalar/LV/fixed-length-ascii field binary codec subset (codec/impl/ LVFieldBinaryCodec + AbstractFixedLengthAsciiCodec family), and the ByteBuf buffer projection (upstream ByteBuf touchpoints are nop-record/record/netty/ByteBufBinaryDataReader|Writer only — host — adjudication (c): injected growable-array ByteWriter/ByteReader with read/write-index semantics). Netty ChannelHandler/EventLoop, transport (ModelBasedTcpServer/Client) and sticky/split packet accumulation (PacketCodecHandler) = host; upstream nop-record-netty 9 main java are ALL Netty transport (no byte-codec face — KEY adjudication, ISS-0022 rename to nop-record-codec). The declared nop-core and nop-record deps are consumed by no package (record face is a local closed struct projection; the type decider is an injected closure) — WI11 declared-unconsumed registration (Closed Adjudication (e))."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-record@0.1.0",
}
