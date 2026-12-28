# nop-http

`entropy-cloud/nop-http` 是 nop 平台 MoonBit 移植的 HTTP 线上协议契约 module：
`HttpRequest`/`HttpResponse` 协议模型、文件传输 x-file-* header 契约常量、上传 BINARY /
BASE64_FORM 双模式 header/body 组装纯函数、下载断点续传决策表（.part + Range + 206 追加 /
200 整体重传 / 416 删 .part 重试一次）、五层校验优先级链与原子 rename 落盘语义。

移植结论（Evidence `docs/moonbit-guide/05-nop-platform/network-and-protocols.md` §2/§4）：
**文件传输协议 = 纯逻辑 ✅ 可移植；HTTP/TCP/TLS 传输栈 = 宿主 ❌ 不移植**。

## 包布局（`source = "src"`）

无根包；两个子包（包 id `entropy-cloud/nop-http/<pkg>`）：

- `src/model/`：协议模型 struct（`HttpRequest`/`HttpResponse`，Evidence §4 表
  `{method, url, headers, body}`）+ `HttpApiConstants` 文件传输段常量投影（逐字小写线形）+
  上传双模式组装纯函数（BINARY：PUT + application/octet-stream + x-file-name URL 编码 +
  x-file-length + x-file-mode=binary + x-file-sha256 条件携带；BASE64_FORM：multipart
  `filename`/`file` 文本字段 + base64 body——base64 编码器 = 本包私有纯函数）。
- `src/transfer/`：下载断点续传状态机——纯决策表函数（offset 解析 / on_response 分支 /
  Content-Range 解析 / 五层校验链 / sidecar 探测跳过规则）+ `DownloadSink` 落盘状态机
  （begin/write/finish/verify_and_rename）+ 原子 rename 语义 + `HttpError` suberror。
  I/O 全注入：`Fs`（read/write/append/delete/rename/exists/size）、`HttpSend`（sidecar
  文本探测）、`Hasher`（sha256/sha1 hex 摘要）三 trait。

依赖：`moon.mod` 声明 `entropy-cloud/nop-core@0.1.0` + `entropy-cloud/nop-codec@0.1.0`
（评审裁决 ⑤：hex 复用 nop-codec/prims——`normalize_hex` 的 base64→hex 落地走
`hex_encode` + 包内 base64 纯解码）。**与 owner doc 行偏差登记**：owner
`docs/architecture/nop-moonbit-module-map.md` §6.7 nop-http 行声明依赖
`nop-core`+`nop-serialization`；实际裁决为 `nop-core`+`nop-codec`（本协议面无序列化需求、
有 hex 需求；nop-core 声明为错误模型对齐预留，当前两包零 nop-core import）。

## 契约来源与保真/降级表

上游探针钉（path@commit，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为
worktree HEAD `ba7f7075ab…` 的祖先——`git merge-base --is-ancestor` 实测通过，
ISS-0045；六子模块 `nop-http-{api,client-apache,client-jdk,client-oauth,client-okhttp,
server-filters}`，只读探针根
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-network/nop-http/`）：

| 上游锚（path@pin） | 本 module 面 | 保真/降级 |
| --- | --- | --- |
| `nop-http-api/src/main/java/io/nop/http/api/HttpApiConstants.java`:58-80 | `model/` 常量投影：`x-file-name`/`x-file-length`/`x-file-sha256`/`x-file-mode`/`x-content-sha256`/`x-amz-checksum-sha256`/`application/octet-stream`/`multipart/form-data`，小写线形逐字 | 保真（线形常量逐字） |
| `nop-http-api/.../api/client/UploadOptions.java`:18-42 | `UploadOptions` struct（mode 默认 BINARY、httpMethod 默认 PUT、computeSha256 默认 true、fieldName 默认 `file`、fileNameField 默认 `filename`） | 保真（默认值逐字） |
| `nop-http-client-apache/src/main/java/io/nop/http/apache/ApacheHttpClient.java`:497-501（`uploadByBinary` 组装段） | `model/` `assemble_binary_upload`：PUT 默认 + octet-stream + x-file-name(encodeURL) + x-file-length + x-file-mode=binary + x-file-sha256 条件（computeSha256） | 保真（header 组装决策）；**宿主降级**：文件流式发送 body（`ProgressFileEntityProducer`）不落，`body=""` 声明为流宿主 |
| `ApacheHttpClient.java`:519-542（`uploadByBase64Form`） | `model/` `assemble_base64_form_upload`：`filename` 文本字段 + `file` base64 文本字段 + multipart content-type | 投影（multipart 组装面，multipart 完整解析器=后续 Non-Goal）；base64 编码器 = 本包私有纯 fn（评审裁决 ⑥），非 `java.util.Base64` |
| `ApiStringHelper.encodeURL`（nop-kernel/nop-api-core） | `model/` 私有 `encode_url`：URLEncoder 语义（safe=`A-Za-z0-9._-*`、space→`+`、其余 %XX 大写、UTF-8） | 投影（纯函数落地） |
| `nop-http-api/.../api/utils/FileTransferHelper.java` | `transfer/` `resolve_expected_checksum` 五层链 / `normalize_hex`（len-44 base64→hex，hex 编码复用 nop-codec/prims）/ `parse_content_range` / `sidecar_url` / `part_file_of`（`.part`）/ header 大小写不敏感查找 | 保真（优先级链逐层：expectedSha256 > x-content-sha256 > x-amz(base64) > expectedSha1 > sidecar 首 token len64=SHA256 / len40=SHA1） |
| `nop-http-api/.../api/utils/FileDownloadSink.java` | `transfer/` `DownloadSink`：begin(206 偏移校验硬错 / 200 整体重传 / 直写 C6-013 零回滚)、write、finish(总数对账抛)、verify_and_rename(校验失败删 .part；expected==null 仍 rename REPLACE_EXISTING C3-005) | 保真（决策表逐分支）；**降级**：流式 `BufferedOutputStream`/`DigestOutputStream` 管线 → 纯字节累积 + Hasher 注入（摘要=密码原语=宿主 FFI 教义，WI8/WI23） |
| `ApacheHttpClient.java`:264-273 + 309-380（offset/Range 组装 + `handleDownloadResult`） | `transfer/` `resolve_offset` / `on_response`（416 删 .part 重试一次 → 二次 416 非 ok 完成不抛）+ `finalize`（sidecar 探测跳过规则 + requireChecksum→NO_CHECKSUM） | 保真（416/200/206/非 ok 四分支 + requireChecksum 面） |
| `IHttpClient` / Apache/OkHttp 客户端 / Netty / Vert.x | 未落地 | **宿主降级**：传输栈 = 宿主 FFI，`IHttpClient` 以注入 `HttpSend` trait（统一 trait 面）投影 |
| `future` 终结契约（onResponse 同步异常必须 completeExceptionally） | 未落地（无 future 类型） | **显式声明**：同步异常 = MoonBit `raise` 投影（`Unit raise HttpError`），终结契约由宿主 async 运行时承接 |
| `HttpApiErrors.ERR_HTTP_DOWNLOAD_NO_CHECKSUM` / `ERR_HTTP_DOWNLOAD_CHECKSUM_MISMATCH` | `HttpError` suberror：`ENoChecksum` / `EChecksumMismatch(algorithm, expected, actual)` + `EContentRangeInvalid` / `ESizeMismatch` / `EUploadInputFile` | 投影（错误码字符串面 → 有限 suberror 枚举） |
| 上传三常量组 / `expected == null` rename / sidecar 默认 true | 保真落地面（UploadOptions 默认、C3-005、`fetch_sidecar_checksum=true`） | 保真 |

SHA256 = 注入 `Hasher` 契约（本包零内置摘要实现）；OS 摘要本体归宿主。
偏移/长度载体 = MoonBit `Int64`（对应上游 `long`）。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树四后端
cd modules/nop-http && moon test --target all         # 成员级四后端
```

INV 注释见两包主文件头（`model.mbt` INV-M1~M3、`transfer.mbt` INV-T1~T5）；
`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
