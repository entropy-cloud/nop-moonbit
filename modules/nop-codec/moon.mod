// MoonBit module manifest for nop-codec.
name = "entropy-cloud/nop-codec"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop", "codec" ]

description = "Generic byte-level codec toolkit for the nop platform port: LEB128 varint, u16/u32 length-prefix framing, CRC32/Adler-32 checksums, hex and byte-order helpers, plus the IPacketCodec/IBinaryCodec frame-contract projection."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
