# checks/ — dsl:xt#xt-template-apply-validate

无 codeChecks。

## 语义说明（首批 xt 语料逐项代表性审核）

- **输入**：`input/io/nop/xlang/xt/template.xt.xml` 为上游真实语料（逐字节复制）。
- **代表性审核（采纳）**：`template` 定义 + `xt:apply-template` 调用机制的最小组合，覆盖 xt 的模板复用顶层机制。
- **断言**：`[OK]`、exit 0。
