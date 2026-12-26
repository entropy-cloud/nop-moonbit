# checks/ — dsl:xdef#coder-record-file

无 codeChecks（外部输出文件 + 声明式断言已完整表达本 case 语义，owner §5）。

## 语义说明

- **输入**：`input/_vfs/nop/ai/schema/coder/record-file.xdef` 为 Nop 上游真实语料（HEAD 7154bbd9516a `nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/record-file.xdef`，逐字节复制，保留 `_vfs/` 相对布局）。
- **动作**：`xdef.validate` 经 `nop-kernel-cli validate` 实际加载（classpath VFS 解析内置 base schema，不随 case 携带副本）。
- **断言**：`/exitCode=0`、`/files/0/status="OK"`、`/files/0/file` 钉住规范相对路径。
