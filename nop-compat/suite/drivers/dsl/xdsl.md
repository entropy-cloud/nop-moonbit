# drivers/dsl/xdsl.md — XDSL 家族 DSL 校验契约

## §a 职责与外部边界

本 driver 覆盖 Nop XDSL 家族文件（凡以 `x:schema` 声明元模型的业务 DSL，如 `.xlib`、`.xwf`、`.xbiz` 等）的外部可见**加载/校验**行为：把文件交给固定 Nop 参考实现的模型加载链（ResourceComponentManager / 已注册 xdsl-loader）实际解析，钉住其接受/拒绝结果。不做的事：不触及 XNode/AST 方法集；不比较解析后的内部模型结构；不执行 DSL 运行时语义（workflow 引擎、xlib 标签调用属 render 面，见 xpl.md）。孵化期执行通道为 `nop-compat/recorder/nop/` 的 cli driver（`nop-kernel-cli validate`）；迁移后归 `nop-compat-nop`。

**通道边界实测（WI10，Nop HEAD `7154bbd9516a`）**：`xlib` 模型类型在 nop-kernel-cli 内已注册，validate 可加载；`.xwf`（workflow）模型类型仅在 nop-wf 模块 classpath 注册，kernel-cli 与 quarkus 版 `nop-runner/nop-cli` 的 validate 均报 `nop.err.core.component.unknown-model-file-type` —— xwf 的**成功加载**形态在本通道不可达（需要完整应用 boot；全量 xwf 加载/执行语料由后续 server 面工作项承接）。当前 case 仅允许冻结两类外部事实：已注册 xdsl 类型（如 xlib）的 `[OK]` 形态，与未注册类型（如 xwf）的 `[FAIL]` + `unknown-model-file-type` 边界形态（显式标注 channel-gap，不伪装成 DSL 语义错误）。

## §b action 词汇与 step input/expected 形态

- `xdsl.validate`：校验一个 xdsl 文件。形态与 `xdef.validate` 完全一致（同一 cli validate 通道，仅 feature 不同）：
  - `input.entry`：主输入文件（case 相对路径；保留原 `_vfs/` 上游相对布局，保证 xlib 的 `c:include` 相对引用等语义可复现）。
  - `input.params.files`：传给校验命令的 case 相对输入文件清单（默认 `[input.entry]`）；`input.params.verbose`：是否附加 `-v`（默认 false）。
  - 执行通道：driver 把输入逐字节复制进 Nop checkout 的 gitignored 工作区（`_tmp/nop-compat-record/<safe-case-id>/`，运行后清理），执行 `java -jar nop-kernel-cli-*.jar validate <work-rel-paths> [-v]`。
  - `expected` 文件：结构化结果 JSON `{exitCode, files:[{file,status}...], summary}`，comparator 用 `json-normalized`；`file` 归一为 case 相对路径，`status` 为 `[OK]`/`[FAIL]`/`[ERROR]`，`summary` 为 `Validation completed:` 汇总行；日志时间戳不入 expected。

## §c 断言/codeChecks 适用面

`json-pointer-equals`、`array-length`、`exists`、`absent`、`error-code`（对结构化结果 JSON 求值）。`http-status`、`numeric-close`、`unordered-set-equals` 不适用。无本面 code check ID。

## §d requires/not-run 口径

前提与 xdef.md §d 相同（固定 checkout + 已构建 nop-kernel-cli jar + java；缺 → `not-run(host-unavailable)`；MoonBit 无 xdsl 加载器 → `not-run(missing-capability)`）。channel-gap case（如 xwf `[FAIL]`）是正常快照对照下的 pass/fail 判定，不是 not-run；若未来 Nop cli 注册了 xwf 模型类型，该 case 会如实 fail 并触发 expected 重审。
