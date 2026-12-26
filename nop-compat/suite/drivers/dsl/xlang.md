# drivers/dsl/xlang.md — XLang 表达式/求值面契约（当前无可用通道）

## §a 职责与外部边界

本 driver 预留 Nop XLang 表达式与脚本**求值**面（`xlang.evaluate`：给定表达式/脚本 + 输入变量，钉住求值结果与错误码）。**WI10 实测结论（Nop HEAD `7154bbd9516a`）：该面当前无可用外部通道，本契约不定义任何可执行 action，套件中也没有 xlang feature 的 active case。** 这是如实登记的能力缺口，不是遗漏；在通道出现前禁止编造求值 case（owner §6：expected 只能来自 Nop 参考 record，不能伪造）。

## §b 实测证据（2026-12-27，只读探针）

- `nop-kernel-cli`（WI4–WI9 冻结的 oracle jar）只有 `gen` / `convert` / `validate` 三个子命令（`KernelMainCommand.java` 注册表），无表达式求值命令。
- quarkus 版 `nop-runner/nop-cli` 有 `run <file.xrun> [-i JSON] [-P k=v]`（`CliRunCommand`），可执行 XLang `.xrun` 脚本——**但文本输出通道不可观测**：实测 `xpl:outputMode="text"` 的脚本求值成功（exit 0）而 stdout 无任何求值结果输出，`-o` 仅注入 `outputDir` 变量，表达式结果无法以确定性外部产物落 expected。错误形态可观测（如缺变量 → `nop.err.xlang.exec.scope-var-is-undefined`），但仅错误形态不足以构成求值面 case 族。
- 服务端面（WI9 已勘察的 `/r/`、`/p/`、`/graphql`、`/jsonrpc`）只暴露业务模型操作，无通用表达式求值/模板求值端点；WI10 未 boot server（无 http 通道 case）。
- 模板内嵌表达式求值已由 `xpl.render` 通道覆盖（见 xpl.md：模板内 `${...}` 插值在 render 产物中钉住求值语义，如 `b='${2+3}'` → `b="5"`）。

## §c 未来 caliber（通道出现后按此扩充，当前不生效）

- `xlang.evaluate`：`input.entry` 为表达式/脚本文件（原格式），`input.params.input` 为 JSON 输入变量；`expected` 为结构化结果 `{exitCode, value, errorCodes}`（comparator `json-normalized`），表达式值经确定性序列化（json 或 text）落产物。断言词汇沿用 `json-pointer-equals` / `error-code`；无 code check。
- 落 case 的前提：Nop 参考 checkout 出现确定性的表达式求值外部通道（cli 命令输出求值结果、或公开求值端点），并经 record + 语义审核。

## §d requires/not-run 口径

无 active case；runner 对 xlang feature 无能力实现，未来 case 落位后 MoonBit 侧为 `not-run(missing-capability)`，直至 XLang 求值能力在后续 roadmap 落地。
