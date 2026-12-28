/// ports.mbt：注入端口面（INV-T1/T2）——fs/http/Hasher 三 trait，真实落盘与传输归宿主。

///|
/// 文件系统注入端口（测试 stub；真实落盘 = 宿主）。rename = 原子 REPLACE_EXISTING 语义。
pub(open) trait Fs {
  fn exists(Self, String) -> Bool
  fn size(Self, String) -> Int64
  fn read(Self, String) -> FixedArray[Byte]
  fn write(Self, String, FixedArray[Byte]) -> Unit
  fn append(Self, String, FixedArray[Byte]) -> Unit
  fn delete(Self, String) -> Unit
  fn rename(Self, String, String) -> Unit
}

///|
/// HTTP 发送注入端口（IHttpClient 统一 trait 面投影；本协议面仅消费 sidecar 文本探测）。
pub(open) trait HttpSend {
  /// 探测 URL 文本（200 且有 body → Some；否则 None）。
  fn fetch_text(Self, String) -> String?
}

///|
/// 摘要注入端口（INV-T2：哈希 = 密码原语 = 宿主 FFI，本包零内置摘要实现）。
pub(open) trait Hasher {
  fn sha256_hex(Self, FixedArray[Byte]) -> String
  fn sha1_hex(Self, FixedArray[Byte]) -> String
}
