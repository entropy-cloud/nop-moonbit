# checks/ — dsl:xt#xt-mapping-inherits-validate

无 codeChecks。

## 语义说明（首批 xt 语料逐项代表性审核）

- **输入**：`input/io/nop/xlang/xt/mapping-inherits.xt.xml` 为上游真实语料（逐字节复制）。
- **代表性审核（采纳）**：`mapping` 定义 + `inherits` 继承 + `xt:apply-mapping` + xpath 选择——覆盖 xt 的映射继承机制（base 映射在**同文件内**定义，无需同批 import 依赖，单文件可复现）。
- **断言**：`[OK]`、exit 0。
