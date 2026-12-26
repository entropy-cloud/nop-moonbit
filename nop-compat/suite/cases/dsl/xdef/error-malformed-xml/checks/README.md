# checks/ — dsl:xdef#error-malformed-xml

无 codeChecks。

## 语义说明

- **输入**：`input/_vfs/test/broken-format.xdef` 为**合成的**格式错误输入（非 XML 词法），用于钉住加载链对格式错的拒绝形态——上游无"坏文件"语料，合成输入是 error-form 口径（计划 Goals：不同错误形态），非上游行为伪造。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`、summary 计数 `1 of 1 file(s) failed.`。异常类名/堆栈走日志不入快照（driver 契约 §b 全口径）。
