# checks/ — dsl:xt#xt-simple-value-validate

无 codeChecks。

## 语义说明（首批 xt 语料逐项代表性审核）

- **输入**：`input/io/nop/xlang/xt/simple-value.xt.xml` 为 Nop 上游真实语料（`nop-kernel/nop-xlang/src/test/resources/io/nop/xlang/xt/`，逐字节复制，保留原相对布局）。
- **代表性审核（采纳）**：最小合法形态——`transform` 根 + `main` 内直接输出节点，无 template/mapping。钉住 xt.xdef 的最小接受面（根标签/必选结构）。
- **断言**：`[OK]`、exit 0、summary 全过。
