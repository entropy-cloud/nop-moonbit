# checks/ — dsl:xmeta#file-record-delta

无 codeChecks。

## 语义说明

- **输入**：`input/_vfs/nop/file/model/NopFileRecord/_NopFileRecord.xmeta` 为 Nop 上游真实 delta 基文件（HEAD 7154bbd9516a，逐字节复制），单独可加载（自身就是完整 xmeta）。
- **断言**：`/exitCode=0`、`/files/0/status="OK"`。
