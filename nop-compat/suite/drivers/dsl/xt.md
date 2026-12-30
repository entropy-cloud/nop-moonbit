# drivers/dsl/xt.md — XT 转换 DSL 校验契约（WI4 Phase 1 裁决，Phase 2 冻结）

## §a 职责与外部边界

本 driver 覆盖 Nop XT 转换模型文件（`*.xt.xml`，`x:schema=/nop/schema/xt.xdef`，import/template/apply-template 机制）的外部可见**加载/校验**行为：把 xt 文件交给固定 Nop 参考实现的模型加载链实际解析，钉住接受/拒绝结果。不做的事：不执行 XT 转换运行时语义（`xt:apply-template` 调用求值属 XLang 求值面，见 xlang.md 通道裁决——当前无可用求值通道）；不比较转换后的内部结构。

**通道裁决（2026-12-30 只读探针，Phase 2 已冻结）**：XT 模型类型在 kernel-cli classpath **已注册**（`nop-xlang/src/main/resources/_vfs/nop/core/registry/xt.register-model.xml`：`xdsl-loader fileType="xt.xml" schemaPath="/nop/schema/xt.xdef"`）。实测 `nop-kernel-cli validate` 对上游真实 `*.xt.xml` 文件（`nop-kernel/nop-xlang/src/test/resources/io/nop/xlang/xt/` 两例：mapping-inherits、import-a）→ 全 `[OK]`（`Validation completed: All 2 file(s) passed.`）。**采纳裁决：XT 校验面落 `dsl:xt` 新契约**（本文件），执行通道与词汇沿 `xdsl.validate`（xdsl.md §b 同一 cli validate 通道，仅 fileType 为 `xt.xml`）；**XPath 不另立契约**——XPath 表达式求值无独立外部通道（kernel-cli 无 xpath 子命令，服务端无 xpath 端点），其可观测语义仅经 `xpl.render` 通道的模板产物字节间接钉住（xpl.md 既有覆盖），显式登记为既有通道覆盖、非静默遗漏。**首批 case（Phase 2 已落地，逐项代表性审核见各 case checks/README.md）**：`dsl:xt#xt-simple-value-validate`（main-only 最小形态）、`dsl:xt#xt-template-apply-validate`（template + apply-template）、`dsl:xt#xt-mapping-inherits-validate`（mapping + inherits + apply-mapping/xpath）、`dsl:xt#xt-complex-example-validate`（template + each + copy-node + copy-body + 自定义标签），均为上游真实语料逐字节复制（`nop-kernel/nop-xlang/src/test/resources/io/nop/xlang/xt/`，保留原相对布局 `io/nop/xlang/xt/`）。import 依赖族（import-a / import-conflict / import-noprefix-conflict 等需同批多文件的形态）本批不落——单文件批次已覆盖 xt 四类顶层机制，import 批次语义属后续扩容项（登记于此，非静默遗漏）；XT 运行时求值（apply-template 实际渲染产物）不经本契约钉住（校验面只钉装载/校验，运行时语义无独立确定性外部通道，见 §a 边界）。

## §b action 词汇与 step input/expected 形态

- `xt.validate`：校验 xt.xml 文件（一个或多个；import 依赖须同批列入 `input.params.files` 保持原相对布局）。形态与 `xdef.validate` 完全一致（drivers/dsl/xdef.md §b：工作区复制 + `java -jar nop-kernel-cli-*.jar validate <work-rel-paths>` + 结构化 `{exitCode, files:[{file,status}...], summary}`，comparator `json-normalized`，时间戳不入 expected）。

## §c 断言/codeChecks 适用面

同 xdef.md §c（`json-pointer-equals`、`array-length`、`exists`、`absent`、`error-code`）。无本面 code check ID。

## §d requires/not-run 口径

同 xdef.md §d：缺固定 checkout / nop-kernel-cli jar / java → `not-run(host-unavailable)`；MoonBit 无 XT 加载器 → `not-run(missing-capability)`。校验失败（`[FAIL]`/非零 exit）是正常快照对照判定。
