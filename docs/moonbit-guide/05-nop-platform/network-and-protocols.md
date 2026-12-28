# 网络与协议（Netty / Vert.x / HTTP / MQTT / RPC / Codec）

> 何时读我：要理解 Nop 的网络层、实现文件上传下载与断点续传、接入 MQTT 设备、或判断哪些协议逻辑能移植到 MoonBit 时。
> 证据：`~/app/nop-entropy/nop-network/` 源码结构、`~/app/nop-entropy/docs-for-ai/03-modules/nop-network.md`。`[S]` 源码/官方文档。
> 已交付实现：本文上游研究面中 HTTP 协议模型/断点续传语义与字节级 codec 已落 `modules/nop-{http,codec}`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.7）。

## 1. 模块地图

| 子模块 | 职责 | MoonBit 相关性 |
| --- | --- | --- |
| `nop-http` | HTTP 客户端/服务端抽象、请求响应模型 | 中（协议模型可移植） |
| `nop-vertx` | Vert.x 集成（HTTP、MQTT server 等） | 否（宿主） |
| `nop-netty` | Netty 传输层 | 否（宿主） |
| `nop-socket` | Socket 封装 | 否（宿主） |
| `nop-rpc` / `nop-rpc-api` | RPC 框架与契约 | 中（编解码/协议可移植） |
| `nop-codec` | 编解码工具 | **高**（字节级纯计算） |

Netty/Vert.x 是传输层，MoonBit 不应重写；HTTP 协议语义、编解码、文件传输算法才是可移植部分。

## 2. HTTP 文件传输协议（owner doc 的真实契约）

`nop-network.md` 记录的是**线上协议契约**，这部分与语言无关，完全可以移植 `[S]`。

### 上传（`uploadAsync`）

两种模式：

| 模式 | 线上协议 | 元数据 |
| --- | --- | --- |
| `BINARY`（默认） | `PUT`（可配 POST）+ `application/octet-stream` 原始字节流 | `x-file-name`（URL 编码）、`x-file-length`、`x-file-mode: binary`、`x-file-sha256`（默认本地预计算） |
| `BASE64_FORM` | `multipart/form-data`，文件整体 base64 作为普通文本字段 | 字段名默认 `file`/`filename`，可配置 |

其他要点：

- BINARY 要求 `IHttpInputFile.toFile() != null`（文件背书流式发送）；进度经 listener 回调。
- BASE64_FORM 的内存约为文件的 1.33 倍，只适合中小文件；读文件流必须 try-with-resources（`readBytes` 不关闭输入流）。
- 服务端按 header 还原文件名/长度并校验 sha256。

### 下载（`downloadAsync`）

- **断点续传**（默认开）：写入 `{name}.part`；中断后带 `Range: bytes=N-` 续传（206 追加）；服务端不支持 Range（200）则整体重传；`416` 删除 `.part` 重下。
- **原子 rename 无条件强制**：校验失败才删除 `.part`，否则必须改名到目标文件。
- **future 终结契约**：`onResponse` 回调里的同步异常必须 `completeExceptionally`，不能依赖上层超时。
- **完整性校验优先级**：显式 `expectedSha256` > 响应头 `x-content-sha256`（兼容 `x-amz-checksum-sha256` base64）> sidecar。

这三条（续传、原子落盘、future 终结）是“错误以成功交付族”的典型，移植时必须保留。

## 3. MQTT 与 RPC

- MQTT server：`nop-vertx-mqtt-server`（宿主），IoT 项目直接复用。
- RPC：`nop-rpc`/`nop-rpc-api` 定义契约与编解码，传输靠宿主。

## 4. MoonBit 映射

| Nop/Java | MoonBit |
| --- | --- |
| `IHttpClient`（Apache/JDK/OkHttp 三实现） | 宿主 FFI 的外部类型 + 统一 trait |
| HTTP 请求/响应模型 | `struct HttpRequest { method; url; headers : Map[String,String]; body : Bytes }` |
| 上传 header 生成 | 纯函数 `fn upload_headers(meta : FileMeta) -> Map[String, String]` |
| Range 解析/续传决策 | 纯函数 `fn resume_plan(part_size : Int64, total : Int64?) -> ResumePlan` |
| sha256 校验 | `moonbitlang/core/crypto`（先 `moon ide doc "@crypto"` 确认 API） |
| `.part` 原子改名 | 宿主文件系统 API |
| MQTT 报文编解码 | 纯字节解析（`Bytes`/`FixedArray[Byte]`） |
| Netty/Vert.x/Socket | 不可移植，宿主 |

设计草图：

```moonbit
///|
pub(all) enum ResumePlan {
  Fresh
  Resume(offset~ : Int64)
  Restart
}

///|
pub fn resume_plan(part_size : Int64, total : Int64?) -> ResumePlan {
  match total {
    Some(total) if part_size == total => Fresh
    Some(total) if part_size > total => Restart
    _ if part_size > 0 => Resume(offset=part_size)
    _ => Fresh
  }
}
```

这段逻辑（续传/重传/删除）可以在 MoonBit 里完整单测，不需要真实网络。

## 5. 移植结论

| 部分 | 结论 |
| --- | --- |
| HTTP 文件传输协议（header、Range、校验、原子落盘） | ✅ 移植（纯逻辑） |
| `nop-codec` 编解码 | ✅ 移植 |
| MQTT/RPC 报文编解码 | ✅ 可移植 |
| HTTP/TCP/TLS 栈、Netty、Vert.x、Socket | ❌ 宿主 FFI |
| MQTT Broker、服务发现、集群 RPC | ❌ 宿主 |

## 6. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 MoonBit 里实现 TCP/HTTP 栈 | 宿主 FFI |
| 忽略断点续传的 206/416/200 三种响应 | 明确状态机 |
| 校验失败后仍保留 `.part` 以外的半成品 | 原子 rename |
| 用超时兜底 future | 回调内异常必须终结 |
| 用字符串拼 header | 结构化 header 模型 |
| 假设 `readBytes` 会关闭流 | 显式关闭 |

## 7. 证据

- `~/app/nop-entropy/nop-network/`（codec/http/netty/rpc/rpc-api/socket/vertx）
- `~/app/nop-entropy/docs-for-ai/03-modules/nop-network.md`
- 宿主与运行时：`hosts-and-runtime.md`
- FFI 规则：`../03-engineering/ffi-and-backends.md`
