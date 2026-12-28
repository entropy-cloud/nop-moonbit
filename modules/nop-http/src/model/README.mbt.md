# model/

HTTP 线上协议模型与上传双模式组装（`entropy-cloud/nop-http/model`）。

- `HttpRequest`/`HttpResponse` 协议 struct（Evidence §4：`{method, url, headers, body}`）；
  headers 有序数组 + 大小写不敏感 get/set。
- `HttpApiConstants` 文件传输段常量投影（x-file-* / x-content-sha256 / x-amz-checksum-sha256 /
  octet-stream / multipart 线形逐字，上游 `HttpApiConstants.java`:58-80 @pin 5b0e96ca…）。
- 上传组装：`assemble_upload` → `assemble_binary_upload`（PUT 默认 + octet-stream +
  x-file-name URL 编码 + length + mode=binary + sha256 条件，ApacheHttpClient:497-501）/
  `assemble_base64_form_upload`（filename + file 文本字段 multipart，:519-542）。
- base64 编码器 = 本包私有纯 fn（评审裁决 ⑥）；`encode_url` = URLEncoder 语义纯投影。

INV：见 `model.mbt` 头注（INV-M1 纯函数零 IO / INV-M2 发送归宿主 / INV-M3 常量逐字）。
