# checks/ — dsl:xdef#error-unknown-schema

无 codeChecks。

## 语义说明

- **输入**：`input/_vfs/test/unknown-base.xdef` 为**合成的** `x:schema="/nop/schema/not-exists.xdef"` 输入（XML 良构但 base 元模型缺失），钉住"缺 base"错误形态（计划 Goals 点名）。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`、summary 计数。
