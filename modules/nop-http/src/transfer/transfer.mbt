/// transfer/：下载断点续传协议语义——纯决策表函数 + DownloadSink 落盘状态机。
/// 上游锚（path@pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045）：
///   nop-network/nop-http/nop-http-api/src/main/java/io/nop/http/api/utils/FileTransferHelper.java
///   nop-network/nop-http/nop-http-api/src/main/java/io/nop/http/api/utils/FileDownloadSink.java
///   nop-network/nop-http/nop-http-api/src/main/java/io/nop/http/api/client/DownloadOptions.java
///   nop-network/nop-http/nop-http-client-apache/src/main/java/io/nop/http/apache/ApacheHttpClient.java
///     (:264-273 offset/Range 组装、:309-380 handleDownloadResult)
/// INV-T1：本包零网络/文件系统直接 IO——Fs/HttpSend/Hasher 全注入（测试 stub；真实落盘=宿主）。
/// INV-T2：SHA256/SHA1 = 注入 Hasher 契约（WI8/WI23 教义：哈希=密码原语=宿主 FFI），
///   本包零内置摘要实现；hex 归一复用 nop-codec/prims（评审裁决 ⑤）。
/// INV-T3：续传决策表逐分支对齐上游：.part→Range bytes=N-；206 Content-Range start==offset
///   否则硬错；200→整体重传；416→删 .part + from-scratch 重试一次，二次 416 非 ok 完成不抛；
///   非 fileMode/未启用续传→直写零回滚（C6-013）；finish 总数不符抛。
/// INV-T4：校验优先级五层链：expectedSha256 > x-content-sha256 > x-amz-checksum-sha256
///   (base64→hex len-44 归一) > expectedSha1 > sidecar（首 token len64=SHA256 / len40=SHA1）；
///   fetchSidecarChecksum 默认 true，显式/header 校验存在时跳过。
/// INV-T5：原子 rename 无条件强制（expected==null 仅豁免校验不豁免落盘，C3-005）；
///   校验失败删 .part；同步异常 = MoonBit raise 显式投影（future 终结契约归宿主）。

///|
/// 下载选项（DownloadOptions 投影，默认值逐字：resume=true、fetchSidecarChecksum=true、
/// requireChecksum=false、initialOffset=0）。
#derive(Eq, @debug.Debug)
pub(all) struct DownloadOptions {
  initial_offset : Int64
  resume_enabled : Bool
  expected_sha256 : String?
  expected_sha1 : String?
  fetch_sidecar_checksum : Bool
  require_checksum : Bool
}

///|
/// DownloadOptions 默认面（上游字段初始化逐字）。
pub fn default_download_options() -> DownloadOptions {
  {
    initial_offset: 0L,
    resume_enabled: true,
    expected_sha256: None,
    expected_sha1: None,
    fetch_sidecar_checksum: true,
    require_checksum: false,
  }
}

///|
/// HttpError suberror（上游 HttpApiErrors 下载链错误码族投影）。
#derive(Eq, @debug.Debug)
pub suberror HttpError {
  /// ERR_HTTP_DOWNLOAD_NO_CHECKSUM：requireChecksum=true 且无校验来源
  ENoChecksum
  /// ERR_HTTP_DOWNLOAD_CHECKSUM_MISMATCH：摘要比对不符
  EChecksumMismatch(algorithm~ : String, expected~ : String, actual~ : String)
  /// 206 续传：Content-Range 缺失/不可解析或 start != 本地 offset（硬错，不写盘）
  EContentRangeInvalid(header~ : String, offset~ : Int64)
  /// finish 总字节数对账不符
  ESizeMismatch(expected_total~ : Int64, received~ : Int64)
  /// 上传输入面：BINARY 模式要求文件形输入；sink 未 begin 即写
  EUploadInputFile(msg~ : String)
}
