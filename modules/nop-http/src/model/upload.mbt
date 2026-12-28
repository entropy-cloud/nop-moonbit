/// upload.mbt：上传双模式（BINARY / BASE64_FORM）协议组装纯函数。
/// 上游锚：ApacheHttpClient#uploadByBinary（:497-501 header 组装段）与
/// #uploadByBase64Form（:519-542 multipart 文本字段段）、UploadOptions 默认值（:18-42）。
/// INV-U1：组装为总函数（纯决策），无 IO；sha256 摘要值经参数注入（摘要本体归宿主）。
/// INV-U2：BASE64_FORM base64 编码器 = 本包私有纯 fn（评审裁决 ⑥），非宿主库。

///|
/// URLEncoder %XX 大写 hex 数字表。
const HEX_DIGITS_UPPER : String = "0123456789ABCDEF"

///|
/// BASE64_FORM base64 标准字母表（评审裁决 ⑥ 编码器 + 解码往返面共用）。
const BASE64_ALPHABET : String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

///|
/// 上传模式（UploadMode 投影：BINARY 默认 / BASE64_FORM）。
#derive(Eq, @debug.Debug)
pub enum UploadMode {
  BinaryMode
  Base64FormMode
}

///|
/// 上传选项（UploadOptions 投影，默认值逐字：mode=BINARY、httpMethod="PUT"、
/// computeSha256=true、fieldName="file"、fileNameField="filename"）。
#derive(Eq, @debug.Debug)
pub(all) struct UploadOptions {
  mode : UploadMode
  http_method : String
  compute_sha256 : Bool
  field_name : String
  file_name_field : String
}

///|
/// UploadOptions 默认面（上游字段初始化逐字）。
pub fn default_upload_options() -> UploadOptions {
  {
    mode: BinaryMode,
    http_method: "PUT",
    compute_sha256: true,
    field_name: "file",
    file_name_field: "filename",
  }
}

///|
/// BASE64_FORM 预设选项面（上游 options.setMode(UploadMode.BASE64_FORM) 消费形）。
pub fn base64_form_upload_options() -> UploadOptions {
  {
    mode: Base64FormMode,
    http_method: "POST",
    compute_sha256: true,
    field_name: "file",
    file_name_field: "filename",
  }
}

///|
/// 上传组装入口（ApacheHttpClient#upload 分派投影：BASE64_FORM → multipart 文本，
/// 其余 → BINARY）。`sha256_hex` 仅在 compute_sha256 时写入 x-file-sha256。
pub fn assemble_upload(
  options : UploadOptions,
  file_name : String,
  file_length : Int64,
  content : FixedArray[Byte],
  sha256_hex : String,
  method_override~ : String = "",
) -> HttpRequest {
  match options.mode {
    Base64FormMode =>
      assemble_base64_form_upload(options, file_name, content, method_override~)
    BinaryMode =>
      assemble_binary_upload(options, file_name, file_length, sha256_hex)
  }
}

///|
/// BINARY 模式组装（ApacheHttpClient:492-501 投影）：默认 PUT + application/octet-stream
/// + x-file-name(URL 编码) + x-file-length + x-file-mode=binary + x-file-sha256 条件携带。
/// body="" —— 文件流式发送归宿主 FFI（module README 降级表）。
pub fn assemble_binary_upload(
  options : UploadOptions,
  file_name : String,
  file_length : Int64,
  sha256_hex : String,
) -> HttpRequest {
  let verb = if options.http_method == "" {
    DEFAULT_UPLOAD_METHOD
  } else {
    options.http_method
  }
  let req : HttpRequest = { http_method: verb, url: "", headers: [], body: "", }
  req.set_header("Content-Type", CONTENT_TYPE_OCTET_STREAM)
  req.set_header(HEADER_X_FILE_NAME, encode_url(file_name))
  req.set_header(HEADER_X_FILE_LENGTH, file_length.to_string())
  req.set_header(HEADER_X_FILE_MODE, FILE_MODE_BINARY)
  if options.compute_sha256 {
    req.set_header(HEADER_X_FILE_SHA256, sha256_hex)
  }
  req
}

///|
/// BASE64_FORM 模式组装（ApacheHttpClient:519-542 投影）：multipart 两个文本字段
/// （filename=原始文件名 / file=base64 内容）+ multipart/form-data content-type。
pub fn assemble_base64_form_upload(
  options : UploadOptions,
  file_name : String,
  content : FixedArray[Byte],
  method_override~ : String = "",
) -> HttpRequest {
  let verb = if method_override == "" { "POST" } else { method_override }
  let boundary = "nop-http-form-boundary"
  let base64 = base64_encode(content)
  let body = "--" +
    boundary +
    "\r\n" +
    "Content-Disposition: form-data; name=\"" +
    options.file_name_field +
    "\"\r\n\r\n" +
    file_name +
    "\r\n" +
    "--" +
    boundary +
    "\r\n" +
    "Content-Disposition: form-data; name=\"" +
    options.field_name +
    "\"\r\n\r\n" +
    base64 +
    "\r\n--" +
    boundary +
    "--\r\n"
  let req : HttpRequest = { http_method: verb, url: "", headers: [], body, }
  req.set_header(
    "Content-Type",
    CONTENT_TYPE_FORM_MULTIPART + "; boundary=" + boundary,
  )
  req
}

///|
/// URLEncoder safe 集判定：A-Za-z0-9 `.` `-` `*` `_`。
fn is_safe_url_char(c : Char, v : Int32) -> Bool {
  (v >= 0x41 && v <= 0x5A) ||
  (v >= 0x61 && v <= 0x7A) ||
  (v >= 0x30 && v <= 0x39) ||
  c == '.' ||
  c == '-' ||
  c == '*' ||
  c == '_'
}

///|
/// URLEncoder 语义投影（ApiStringHelper.encodeURL → java.net.URLEncoder）：
/// safe = A-Za-z0-9 `.` `-` `*` `_`，space → `+`，其余字节 %XX（大写 hex，UTF-8）。
fn encode_url(s : String) -> String {
  let bytes = utf8_bytes(s)
  let sb = StringBuilder()
  for i in 0..<bytes.length() {
    let v = bytes[i].to_int() & 0xFF
    let c = bytes[i].to_int().unsafe_to_char()
    if is_safe_url_char(c, v) {
      sb.write_char(c)
    } else if v == 0x20 {
      sb.write_char('+')
    } else {
      sb.write_string("%")
      sb.write_char(hex_digit_upper((v >> 4) & 0xF))
      sb.write_char(hex_digit_upper(v & 0xF))
    }
  }
  sb.to_string()
}

///|
fn hex_digit_upper(v : Int32) -> Char {
  HEX_DIGITS_UPPER[v].unsafe_to_char()
}

///|
/// 字符串 → UTF-8 字节组（编码基准）。
fn utf8_bytes(s : String) -> FixedArray[Byte] {
  let arr : Array[Byte] = []
  for ch in s {
    let cp = ch.to_int()
    if cp < 0x80 {
      arr.push(cp.to_byte())
    } else if cp < 0x800 {
      arr.push(((cp >> 6) | 0xC0).to_byte())
      arr.push(((cp & 0x3F) | 0x80).to_byte())
    } else if cp < 0x10000 {
      arr.push(((cp >> 12) | 0xE0).to_byte())
      arr.push((((cp >> 6) & 0x3F) | 0x80).to_byte())
      arr.push(((cp & 0x3F) | 0x80).to_byte())
    } else {
      arr.push(((cp >> 18) | 0xF0).to_byte())
      arr.push((((cp >> 12) & 0x3F) | 0x80).to_byte())
      arr.push((((cp >> 6) & 0x3F) | 0x80).to_byte())
      arr.push(((cp & 0x3F) | 0x80).to_byte())
    }
  }
  array_to_fixed(arr)
}

///|
fn array_to_fixed(arr : Array[Byte]) -> FixedArray[Byte] {
  let out = FixedArray::make(arr.length(), b'\x00')
  for i in 0..<arr.length() {
    out[i] = arr[i]
  }
  out
}

///|
/// BASE64_FORM base64 编码器 = 本包私有纯 fn（评审裁决 ⑥）：标准字母表 + '=' 填充。
fn base64_encode(data : FixedArray[Byte]) -> String {
  let sb = StringBuilder()
  let n = data.length()
  let mut i = 0
  while i + 3 <= n {
    let v = ((data[i].to_int() & 0xFF) << 16) |
      ((data[i + 1].to_int() & 0xFF) << 8) |
      (data[i + 2].to_int() & 0xFF)
    sb.write_char(BASE64_ALPHABET[(v >> 18) & 0x3F].unsafe_to_char())
    sb.write_char(BASE64_ALPHABET[(v >> 12) & 0x3F].unsafe_to_char())
    sb.write_char(BASE64_ALPHABET[(v >> 6) & 0x3F].unsafe_to_char())
    sb.write_char(BASE64_ALPHABET[v & 0x3F].unsafe_to_char())
    i = i + 3
  }
  let rest = n - i
  if rest == 1 {
    let v = (data[i].to_int() & 0xFF) << 4
    sb.write_char(BASE64_ALPHABET[(v >> 6) & 0x3F].unsafe_to_char())
    sb.write_char(BASE64_ALPHABET[v & 0x3F].unsafe_to_char())
    sb.write_char('=')
    sb.write_char('=')
  } else if rest == 2 {
    let v = ((data[i].to_int() & 0xFF) << 10) |
      ((data[i + 1].to_int() & 0xFF) << 2)
    sb.write_char(BASE64_ALPHABET[(v >> 12) & 0x3F].unsafe_to_char())
    sb.write_char(BASE64_ALPHABET[(v >> 6) & 0x3F].unsafe_to_char())
    sb.write_char(BASE64_ALPHABET[v & 0x3F].unsafe_to_char())
    sb.write_char('=')
  }
  sb.to_string()
}
