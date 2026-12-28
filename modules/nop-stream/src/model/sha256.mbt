/// Hand-written SHA-256 (FIPS 180-4) for the GraphIR fingerprint digest.
/// Closed Adjudication (f): the hash is handwritten over canonical JSON —
/// the module consumes no crypto dependency. Pure; digest is lowercase hex,
/// byte-stable (upstream MessageDigest contract).

///|
let k_constants : Array[UInt32] = [
  0x428a2f98U, 0x71374491U, 0xb5c0fbcfU, 0xe9b5dba5U, 0x3956c25bU, 0x59f111f1U, 0x923f82a4U,
  0xab1c5ed5U, 0xd807aa98U, 0x12835b01U, 0x243185beU, 0x550c7dc3U, 0x72be5d74U, 0x80deb1feU,
  0x9bdc06a7U, 0xc19bf174U, 0xe49b69c1U, 0xefbe4786U, 0x0fc19dc6U, 0x240ca1ccU, 0x2de92c6fU,
  0x4a7484aaU, 0x5cb0a9dcU, 0x76f988daU, 0x983e5152U, 0xa831c66dU, 0xb00327c8U, 0xbf597fc7U,
  0xc6e00bf3U, 0xd5a79147U, 0x06ca6351U, 0x14292967U, 0x27b70a85U, 0x2e1b2138U, 0x4d2c6dfcU,
  0x53380d13U, 0x650a7354U, 0x766a0abbU, 0x81c2c92eU, 0x92722c85U, 0xa2bfe8a1U, 0xa81a664bU,
  0xc24b8b70U, 0xc76c51a3U, 0xd192e819U, 0xd6990624U, 0xf40e3585U, 0x106aa070U, 0x19a4c116U,
  0x1e376c08U, 0x2748774cU, 0x34b0bcb5U, 0x391c0cb3U, 0x4ed8aa4aU, 0x5b9cca4fU, 0x682e6ff3U,
  0x748f82eeU, 0x78a5636fU, 0x84c87814U, 0x8cc70208U, 0x90befffaU, 0xa4506cebU, 0xbef9a3f7U,
  0xc67178f2U,
]

///|
fn code_at(s : String, i : Int32) -> Int32 {
  match s.get_char(i) {
    Some(c) => c.to_int()
    None => 0
  }
}

///|
fn rotr(x : UInt32, n : Int32) -> UInt32 {
  (x >> n) | (x << (32 - n))
}

///|
/// SHA-256 of a UTF-8 encoded string, lowercase hex output.
pub fn sha256_hex(input : String) -> String {
  let bytes : Array[Int32] = []
  for i in 0..<input.char_length() {
    let code = code_at(input, i)
    if code < 0x80 {
      bytes.push(code)
    } else if code < 0x800 {
      bytes.push(0xC0 | (code >> 6))
      bytes.push(0x80 | (code & 0x3F))
    } else if code >= 0xD800 && code < 0xE000 {
      // surrogate code unit (should not arise when iteration yields scalar
      // values): encode U+FFFD replacement byte form to stay byte-stable
      bytes.push(0xEF)
      bytes.push(0xBF)
      bytes.push(0xBD)
    } else if code < 0x10000 {
      bytes.push(0xE0 | (code >> 12))
      bytes.push(0x80 | ((code >> 6) & 0x3F))
      bytes.push(0x80 | (code & 0x3F))
    } else {
      bytes.push(0xF0 | (code >> 18))
      bytes.push(0x80 | ((code >> 12) & 0x3F))
      bytes.push(0x80 | ((code >> 6) & 0x3F))
      bytes.push(0x80 | (code & 0x3F))
    }
  }
  sha256_bytes(bytes)
}

///|
pub fn sha256_bytes(bytes : Array[Int32]) -> String {
  let h : Array[UInt32] = [
    0x6a09e667U, 0xbb67ae85U, 0x3c6ef372U, 0xa54ff53aU, 0x510e527fU, 0x9b05688cU,
    0x1f83d9abU, 0x5be0cd19U,
  ]
  let bit_len = bytes.length() * 8
  let msg : Array[Int32] = []
  for b in bytes {
    msg.push(b)
  }
  msg.push(0x80)
  while msg.length() % 64 != 56 {
    msg.push(0)
  }
  for i in 0..<8 {
    let shift = 56 - i * 8
    let byte = if shift >= 32 { 0 } else { (bit_len >> shift) & 0xFF }
    msg.push(byte)
  }
  let w : Array[UInt32] = Array::make(64, 0U)
  let mut block = 0
  while block * 64 < msg.length() {
    let base = block * 64
    for t in 0..<16 {
      let v = (msg[base + t * 4] << 24) |
        (msg[base + t * 4 + 1] << 16) |
        (msg[base + t * 4 + 2] << 8) |
        msg[base + t * 4 + 3]
      w[t] = v.reinterpret_as_uint()
    }
    for t in 16..<64 {
      let s0 = rotr(w[t - 15], 7) ^ rotr(w[t - 15], 18) ^ (w[t - 15] >> 3)
      let s1 = rotr(w[t - 2], 17) ^ rotr(w[t - 2], 19) ^ (w[t - 2] >> 10)
      w[t] = w[t - 16] + s0 + w[t - 7] + s1
    }
    let mut a = h[0]
    let mut b = h[1]
    let mut c = h[2]
    let mut d = h[3]
    let mut e = h[4]
    let mut f = h[5]
    let mut g = h[6]
    let mut hh = h[7]
    for t in 0..<64 {
      let s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)
      let ch = (e & f) ^ ((e ^ 0xFFFFFFFFU) & g)
      let temp1 = hh + s1 + ch + k_constants[t] + w[t]
      let s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)
      let maj = (a & b) ^ (a & c) ^ (b & c)
      let temp2 = s0 + maj
      hh = g
      g = f
      f = e
      e = d + temp1
      d = c
      c = b
      b = a
      a = temp1 + temp2
    }
    h[0] = h[0] + a
    h[1] = h[1] + b
    h[2] = h[2] + c
    h[3] = h[3] + d
    h[4] = h[4] + e
    h[5] = h[5] + f
    h[6] = h[6] + g
    h[7] = h[7] + hh
    block += 1
  }
  let buf = StringBuilder()
  let hex = "0123456789abcdef"
  for x in h {
    for shift in [24, 16, 8, 0] {
      let byte2 = ((x >> shift) & 0xFFU).reinterpret_as_int()
      buf.write_char(hex.get_char((byte2 >> 4) & 0xF).unwrap())
      buf.write_char(hex.get_char(byte2 & 0xF).unwrap())
    }
  }
  buf.to_string()
}
