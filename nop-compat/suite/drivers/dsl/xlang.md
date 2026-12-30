# drivers/dsl/xlang.md — XLang 表达式/求值面契约（当前无可用通道）

## §a 职责与外部边界

本 driver 预留 Nop XLang 表达式与脚本**求值**面（`xlang.evaluate`：给定表达式/脚本 + 输入变量，钉住求值结果与错误码）。**WI10 实测结论（Nop HEAD `7154bbd9516a`）：该面当前无可用外部通道，本契约不定义任何可执行 action，套件中也没有 xlang feature 的 active case。** 这是如实登记的能力缺口，不是遗漏；在通道出现前禁止编造求值 case（owner §6：expected 只能来自 Nop 参考 record，不能伪造）。

**WI4 通道裁决（2026-12-30，Phase 2 已冻结）**：本 WI 重测后仍维持「无可用求值通道」结论（§b 实测证据），采纳 **channel-gap 冻结 case 形态**为本面首批（且当前唯一）case 族：错误形态 case（`[FAIL]` + 确定性 `nop.err.*` 错误码，沿 xdsl#wf-conditional-branch-cli-gap 先例显式标注 channel-gap）落 active case（`dsl:xlang#xrun-unknown-root-tag-cli-gap`、`dsl:xlang#xrun-unknown-tag-attr-cli-gap`，`.xrun` 输入经 xpl 装载通道——kernel-cli validate，fileType `xrun` 已注册——的 reject 形态）；**禁止编造求值成功 case**（求值成功形态无确定性外部产物通道，显式 channel-gap 登记）。`xlang.evaluate` 可执行 action 词汇与求值通道新增（quarkus `nop-cli` 结构化输出/产物通道）为 **Nop 参考实现代码变更，需人类显式批准**——已登记 issue（本仓 `docs/issues/ISS-0054-nop-reference-channel-extensions-human-approval.md`）与 WI4 计划人类批准占位点；未获批准前本契约 §c 不生效、不落求值 case。

## §b 实测证据（2026-12-27，只读探针）

- `nop-kernel-cli`（WI4–WI9 冻结的 oracle jar）只有 `gen` / `convert` / `validate` 三个子命令（`KernelMainCommand.java` 注册表），无表达式求值命令。
- 2026-12-30 复测（oracle jar `nop-kernel-cli-2.0.0-SNAPSHOT.jar`，只读探针）：无参运行实测子命令表仅 `gen` / `convert` / `validate`，与 WI10 结论一致。
- quarkus 版 `nop-runner/nop-cli` 有 `run <file.xrun> [-i JSON] [-P k=v]`（`CliRunCommand`），可执行 XLang `.xrun` 脚本——**但文本输出通道不可观测**：实测 `xpl:outputMode="text"` 的脚本求值成功（exit 0）而 stdout 无任何求值结果输出，`-o` 仅注入 `outputDir` 变量，表达式结果无法以确定性外部产物落 expected。错误形态可观测（如缺变量 → `nop.err.xlang.exec.scope-var-is-undefined`），但仅错误形态不足以构成求值面 case 族。
- 2026-12-30 复测（quarkus `nop-cli-2.0.0-BETA.1.jar`，只读探针）：canonical 形态 `.xrun`（`<c:script>` 根，沿上游 `nop-runner/nop-cli/demo/scripts/render-pages.xrun`）脚本 `return 2+3` 求值成功 → **exit 0、stdout 0 字节**；追加 `-o outdir` → exit 0、stdout 仍 0 字节、`outdir` 目录**未创建**（`-o` 仅注入 `outputDir` scope 变量，无产物落盘）；脚本引用未定义函数（`unknownFnXyz(1)`）→ 错误码 `nop.err.xlang.exec.scope-var-is-undefined` 可观测（经 ErrorMessageManager 打到 stdout 的 `nop.build-error-message` 行，含时间戳——时间戳非确定性，不入 expected）。结论与 WI10 一致：求值成功形态无确定性外部产物通道，仅错误形态可观测。
- 服务端面（WI9 已勘察的 `/r/`、`/p/`、`/graphql`、`/jsonrpc`）只暴露业务模型操作，无通用表达式求值/模板求值端点；WI10 未 boot server（无 http 通道 case）。
- 模板内嵌表达式求值已由 `xpl.render` 通道覆盖（见 xpl.md：模板内 `${...}` 插值在 render 产物中钉住求值语义，如 `b='${2+3}'` → `b="5"`）。

## §c 未来 caliber（通道出现后按此扩充，当前不生效）

- `xlang.evaluate`：`input.entry` 为表达式/脚本文件（原格式），`input.params.input` 为 JSON 输入变量；`expected` 为结构化结果 `{exitCode, value, errorCodes}`（comparator `json-normalized`），表达式值经确定性序列化（json 或 text）落产物。断言词汇沿用 `json-pointer-equals` / `error-code`；无 code check。
- 落 case 的前提：Nop 参考 checkout 出现确定性的表达式求值外部通道（cli 命令输出求值结果、或公开求值端点），并经 record + 语义审核。

## §d requires/not-run 口径

当前 active case 仅为 channel-gap 冻结错误形态（`.xrun` 经 xpl 装载通道的 reject 形态）：执行前提同 xdef.md §d（固定 checkout + 已构建 nop-kernel-cli jar + java；缺 → `not-run(host-unavailable)`）；`[FAIL]`/`[ERROR]` 是正常快照对照下的 pass/fail 判定，不是 not-run。MoonBit 端尚无 XLang/xrun 装载与求值能力 → `not-run(missing-capability)`（owner §7：not-run 不计通过）。若未来出现确定性求值通道并落求值 case，MoonBit 侧仍 `not-run(missing-capability)` 直至求值能力落地。
