# transfer/

下载断点续传协议语义与原子落盘决策（`entropy-cloud/nop-http/transfer`）。

- 注入端口：`Fs`（read/write/append/delete/rename/exists/size）、`HttpSend`（sidecar 文本
  探测，IHttpClient 统一 trait 面投影）、`Hasher`（sha256/sha1 hex 摘要——哈希=宿主 FFI）。
- 决策表纯函数：`resolve_offset`（.part→长度 / initialOffset）、`on_response`（416 首次
  RetryFromScratch / 二次 416 CompleteNonOk / 非 ok CompleteNonOk / 2xx Proceed）、
  `plan_begin`（206 Content-Range start==offset 硬校验 / 200 整体重传 / 直写 C6-013）、
  `resolve_expected_checksum` 五层链 + `normalize_hex`（len-44 base64→hex）+
  `parse_content_range` + sidecar 跳过规则。
- `DownloadSink` 状态机：begin / write / finish（总数对账 raise）/ verify_and_rename
  （校验失败删 .part；expected==null 仍 rename，C3-005；直写零回滚 C6-013）/ finalize
  （requireChecksum→ENoChecksum + sidecar 探测顺序 .sha256→.sha1）。
- `HttpError` suberror：ENoChecksum / EChecksumMismatch / EContentRangeInvalid /
  ESizeMismatch / EUploadInputFile。

INV：见 `transfer.mbt` 头注（INV-T1 注入零直接 IO / INV-T2 摘要=宿主 / INV-T3 决策表逐
分支 / INV-T4 五层链 / INV-T5 rename 无条件强制）。
