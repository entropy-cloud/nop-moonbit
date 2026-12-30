# checks/ — dsl:xt#xt-complex-example-validate

无 codeChecks。

## 语义说明（首批 xt 语料逐项代表性审核）

- **输入**：`input/io/nop/xlang/xt/complex-example.xt.xml` 为上游真实语料（逐字节复制）。
- **代表性审核（采纳）**：组合形态——template + `xt:each` 循环 + `xt:copy-node`/`xt:copy-body` + 自定义标签输出，覆盖 xt 剩余顶层机制的最大组合面。
- **断言**：`[OK]`、exit 0。

## 未采纳语料登记（非静默遗漏）

- import 依赖族（import-a / import-conflict-a / import-noprefix-conflict / relative-path 等）需同批多文件 batch 保持相对布局，本批不落（单文件批次已覆盖四类顶层机制，登记于 drivers/dsl/xt.md §a）。
- template-not-found / template-circular / template-mandatory：运行时/装载期错误形态候选，本批以 `[OK]` 接受面为首批范围，reject 形态留后续扩容。
- choose-rule / each-rule / if-each / if-xpath / value-expr / simple-copy / params / custom-tag 等：与已采纳 case 机制重叠度高（main-only 或已有机制组合），按代表性去重不落。
