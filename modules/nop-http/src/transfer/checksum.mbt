/// checksum.mbt：五层校验优先级链 + hex 归一 + Content-Range 解析 + sidecar URL。
/// 上游锚：FileTransferHelper（resolveExpectedChecksum / normalizeHex / parseContentRange /
/// sidecarUrl / partFileOf / getHeaderIgnoreCase）。

///|
/// BASE64 解码标准字母表（x-amz base64→hex 归一用）。
const BASE64_ALPHABET : String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

///|
/// .part 后缀（FileTransferHelper.PART_SUFFIX 逐字）。
pub const PART_SUFFIX : String = ".part"

///|
/// SHA-256 算法名（FileTransferHelper.SHA256 逐字）。
pub const SHA256 : String = "SHA-256"

///|
/// SHA-1 算法名（FileTransferHelper.SHA1 逐字）。
pub const SHA1 : String = "SHA-1"

///|
/// .part 续传文件名（FileTransferHelper.partFileOf 投影）。
pub fn part_file_of(target : String) -> String {
  target + PART_SUFFIX
}

///|
/// sidecar 校验文件 URL：{url}.sha256 / {url}.sha1（FileTransferHelper.sidecarUrl 投影）。
pub fn sidecar_url(url : String, algorithm : String) -> String {
  if algorithm == SHA256 {
    url + ".sha256"
  } else {
    url + ".sha1"
  }
}

///|
/// 期望校验值（FileTransferHelper.ExpectedChecksum 投影：algorithm + hex）。
#derive(Eq, @debug.Debug)
pub(all) struct ExpectedChecksum {
  algorithm : String
  hex : String
}

///|
/// Content-Range: "bytes 100-199/1234" 解析 → (start, total)；非该格式 / total 为 `*`
/// → None（FileTransferHelper.parseContentRange 语义投影）。
pub fn parse_content_range(content_range : String?) -> (Int64, Int64)? {
  let raw = match content_range {
    Some(s) => s
    None => return None
  }
  let v = raw.trim().to_owned()
  if !(v.has_prefix("bytes ") || v.has_prefix("bytes=")) {
    return None
  }
  let slash = match v.rev_find("/") {
    Some(i) => i
    None => return None
  }
  let space = match v.find(" ") {
    Some(i) => i + 1
    None => 7
  }
  let range_part = v[space:slash].trim().to_owned()
  let total_part = v[slash + 1:v.length()].trim().to_owned()
  if total_part == "*" {
    return None
  }
  let dash = match range_part.find("-") {
    Some(i) => i
    None => return None
  }
  match (parse_i64(range_part[:dash].to_owned()), parse_i64(total_part)) {
    (Some(start), Some(total)) => Some((start, total))
    _ => None
  }
}

///|
fn parse_i64(s : String) -> Int64? {
  if s == "" {
    return None
  }
  let v = s
  let mut acc : Int64 = 0L
  for ch in v {
    let c = ch.to_int()
    if c < 0x30 || c > 0x39 {
      return None
    }
    acc = acc * 10L + (c - 0x30).to_int64()
  }
  Some(acc)
}

///|
fn is_hex_digit(c : Int32) -> Bool {
  (c >= 0x30 && c <= 0x39) ||
  (c >= 0x61 && c <= 0x66) ||
  (c >= 0x41 && c <= 0x46)
}

///|
fn is_hex(s : String) -> Bool {
  for ch in s {
    let c = ch.to_int()
    let ok = is_hex_digit(c)
    if !ok {
      return false
    }
  }
  true
}

///|
fn is_blank(s : String?) -> Bool {
  match s {
    None => true
    Some(v) => v.trim().to_owned() == ""
  }
}

///|
/// base64 文本 → 字节组（供 x-amz base64→hex 归一使用；非法字符 → None）。
fn base64_decode(s : String) -> FixedArray[Byte]? {
  let arr : Array[Byte] = []
  let mut buf = 0
  let mut bits = 0
  for ch in s {
    if ch.to_int() == 0x3D {
      continue
    }
    let mut idx = -1
    for k in 0..<64 {
      if BASE64_ALPHABET[k].unsafe_to_char() == ch {
        idx = k
        break
      }
    }
    if idx < 0 {
      return None
    }
    buf = (buf << 6) | idx
    bits = bits + 6
    if bits >= 8 {
      bits = bits - 8
      arr.push(((buf >> bits) & 0xFF).to_byte())
    }
  }
  let out = FixedArray::make(arr.length(), b'\x00')
  for i in 0..<arr.length() {
    out[i] = arr[i]
  }
  Some(out)
}

///|
/// 校验值 hex 归一（FileTransferHelper.normalizeHex 语义投影）：len-64 且 hex → 小写；
/// len-44 → base64 解码 32 字节 → hex（hex 编码复用 nop-codec/prims，评审裁决 ⑤）；
/// 其余按小写原值处理。
pub fn normalize_hex(value : String) -> String {
  let v = value.trim().to_owned()
  if v.length() == 64 && is_hex(v) {
    return v.to_lower()
  }
  if v.length() == 44 {
    match base64_decode(v) {
      Some(bytes) => if bytes.length() == 32 { return @prims.hex_encode(bytes) }
      None => ()
    }
  }
  v.to_lower()
}

///|
/// 期望校验来源五层链（FileTransferHelper.resolveExpectedChecksum 逐层投影）：
/// options.expectedSha256 > 响应头 x-content-sha256 > 响应头 x-amz-checksum-sha256
/// (base64 兼容) > options.expectedSha1 > sidecar 文本（首 token：len64=SHA-256 /
/// len40=SHA-1）。None = 无校验来源。
pub fn resolve_expected_checksum(
  options : DownloadOptions,
  headers : Array[(String, String)],
  sidecar_text : String?,
) -> ExpectedChecksum? {
  if !is_blank(options.expected_sha256) {
    return Some({
      algorithm: SHA256,
      hex: normalize_hex(options.expected_sha256.unwrap()),
    })
  }
  match @model.get_header_ignore_case(headers, @model.HEADER_X_CONTENT_SHA256) {
    Some(v) =>
      if !is_blank(Some(v)) {
        return Some({ algorithm: SHA256, hex: normalize_hex(v), })
      }
    None => ()
  }
  match
    @model.get_header_ignore_case(headers, @model.HEADER_X_AMZ_CHECKSUM_SHA256) {
    Some(v) =>
      if !is_blank(Some(v)) {
        return Some({ algorithm: SHA256, hex: normalize_hex(v), })
      }
    None => ()
  }
  if !is_blank(options.expected_sha1) {
    return Some({
      algorithm: SHA1,
      hex: normalize_hex(options.expected_sha1.unwrap()),
    })
  }
  match sidecar_text {
    Some(text) => {
      let token = first_token(text.trim().to_owned())
      if token.length() == 64 {
        return Some({ algorithm: SHA256, hex: normalize_hex(token), })
      }
      if token.length() == 40 {
        return Some({ algorithm: SHA1, hex: normalize_hex(token), })
      }
      None
    }
    None => None
  }
}

///|
fn first_token(s : String) -> String {
  let sb = StringBuilder()
  for ch in s {
    let c = ch.to_int()
    if c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D {
      return sb.to_string()
    } else {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
/// 是否已有显式/header 校验来源（ApacheHttpClient#hasHeaderOrExplicitChecksum 投影）——
/// 有则跳过 sidecar 探测。
pub fn has_header_or_explicit_checksum(
  options : DownloadOptions,
  headers : Array[(String, String)],
) -> Bool {
  if !is_blank(options.expected_sha256) || !is_blank(options.expected_sha1) {
    return true
  }
  @model.get_header_ignore_case(headers, @model.HEADER_X_CONTENT_SHA256)
  is Some(_) ||
  @model.get_header_ignore_case(headers, @model.HEADER_X_AMZ_CHECKSUM_SHA256)
  is Some(_)
}

///|
/// sidecar 探测跳过规则：fetchSidecarChecksum 默认 true；显式/header 校验存在 → 跳过。
pub fn should_fetch_sidecar(
  options : DownloadOptions,
  headers : Array[(String, String)],
) -> Bool {
  options.fetch_sidecar_checksum &&
  !has_header_or_explicit_checksum(options, headers)
}
