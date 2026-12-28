/// model/：HTTP 线上协议模型（HttpRequest/HttpResponse + x-file-* 契约常量 + 上传
/// 双模式 header/body 组装纯函数）。
/// 上游锚（path@pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045）：
///   nop-network/nop-http/nop-http-api/src/main/java/io/nop/http/api/HttpApiConstants.java:58-80
///   nop-network/nop-http/nop-http-api/src/main/java/io/nop/http/api/client/UploadOptions.java:18-42
///   nop-network/nop-http/nop-http-client-apache/src/main/java/io/nop/http/apache/ApacheHttpClient.java:497-542
/// INV-M1：本包纯函数零 IO、零宿主依赖（四后端可用）。
/// INV-M2：上传 header 组装 = 上传客户端协议语义的纯决策投影；网络发送本体归宿主 FFI。
/// INV-M3：常量面 = HttpApiConstants 文件传输段线形逐字（小写），禁止重排大小写。

///|
/// BINARY 上传：URL 编码后的原始文件名（HttpApiConstants.HEADER_X_FILE_NAME 逐字）。
pub const HEADER_X_FILE_NAME : String = "x-file-name"

///|
/// BINARY 上传：文件总长度（HttpApiConstants.HEADER_X_FILE_LENGTH 逐字）。
pub const HEADER_X_FILE_LENGTH : String = "x-file-length"

///|
/// BINARY 上传：全文件 SHA-256（hex 小写；HttpApiConstants.HEADER_X_FILE_SHA256 逐字）。
pub const HEADER_X_FILE_SHA256 : String = "x-file-sha256"

///|
/// BINARY 上传：传输模式标记（HttpApiConstants.HEADER_X_FILE_MODE 逐字）。
pub const HEADER_X_FILE_MODE : String = "x-file-mode"

///|
/// 下载：响应携带的内容 SHA-256（hex）。
pub const HEADER_X_CONTENT_SHA256 : String = "x-content-sha256"

///|
/// 下载：S3 风格校验头（hex 或 base64），兼容来源。
pub const HEADER_X_AMZ_CHECKSUM_SHA256 : String = "x-amz-checksum-sha256"

///|
/// application/octet-stream（HttpApiConstants.CONTENT_TYPE_OCTET_STREAM 逐字）。
pub const CONTENT_TYPE_OCTET_STREAM : String = "application/octet-stream"

///|
/// multipart/form-data（HttpApiConstants.CONTENT_TYPE_FORM_MULTIPART 逐字）。
pub const CONTENT_TYPE_FORM_MULTIPART : String = "multipart/form-data"

///|
/// x-file-mode 的 BINARY 模式线形值（ApacheHttpClient:499 `"binary"` 逐字）。
pub const FILE_MODE_BINARY : String = "binary"

///|
/// BINARY 上传默认方法（UploadOptions.httpMethod 默认 `"PUT"` 逐字）。
pub const DEFAULT_UPLOAD_METHOD : String = "PUT"

///|
/// HTTP 请求协议模型（Evidence §4 表 `{method, url, headers, body}` 投影）。
/// headers 有序（组装面写入顺序保真）；body 为文本载体——BINARY 文件流式 body 归宿主
/// FFI（本面 body=""，见 module README 降级表）。
#derive(Eq, @debug.Debug)
pub(all) struct HttpRequest {
  http_method : String
  url : String
  headers : Array[(String, String)]
  body : String
}

///|
/// HTTP 响应协议模型（status line + headers + 文本 body 载体）。
#derive(Eq, @debug.Debug)
pub(all) struct HttpResponse {
  status : Int32
  headers : Array[(String, String)]
  body : String
}

///|
/// header 名大小写不敏感查找（FileTransferHelper.getHeaderIgnoreCase 投影）。
pub fn HttpRequest::get_header(self : HttpRequest, name : String) -> String? {
  get_header_ignore_case(self.headers, name)
}

///|
/// header 名大小写不敏感查找（FileTransferHelper.getHeaderIgnoreCase 投影）。
pub fn get_header_ignore_case(
  headers : Array[(String, String)],
  name : String,
) -> String? {
  for entry in headers {
    let (k, v) = entry
    if k == name {
      return Some(v)
    }
  }
  for entry in headers {
    let (k, v) = entry
    if k.to_lower() == name.to_lower() {
      return Some(v)
    }
  }
  None
}

///|
/// 大小写不敏感 setHeader 语义（存在即替换，否则追加）。
pub fn HttpRequest::set_header(
  self : HttpRequest,
  name : String,
  value : String,
) -> Unit {
  for i in 0..<self.headers.length() {
    let (k, _) = self.headers[i]
    if k == name || k.to_lower() == name.to_lower() {
      self.headers[i] = (name, value)
      return
    }
  }
  self.headers.push((name, value))
}
