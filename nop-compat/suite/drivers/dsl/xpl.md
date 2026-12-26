# drivers/dsl/xpl.md — XPL 模板渲染契约（cli gen 通道）

## §a 职责与外部边界

本 driver 覆盖 Nop XPL 模板文件的外部可见**渲染**行为：把真实上游模板交给固定 Nop 参考实现的 `nop-kernel-cli gen` 渲染链（`KernelCliGenCommand.renderTemplate` → XCodeGenerator）实际执行，钉住渲染产物字节与错误形态。不做的事：不触及 XNode/AST 方法集；不比较模板内部编译结构；不调用 XLib 标签的运行时业务语义（如 `biz:Validator` 需要服务调用上下文 svcCtx，超出外部边界）。

**通道实测（WI10，Nop HEAD `7154bbd9516a`）**：
- `gen <model-file> -t <name>=<tpl-dir> [-i JSON] [-P k=v] [-o dir] [-F]`：模板参数必须是**模板目录**（VFS 绝对路径形态 `/...`，不允许 `_tmp/...` 相对盘路径）；目录内 `.xgen`/`.xrun` 文件作为 XPL 执行并把产物写到输出目录（产物名 = 去掉 `.xgen` 后缀的相对路径），`.xpl` 等非模板文件被**逐字节复制**到输出目录；空产物文件被自动删除；`@` 前缀文件/目录被忽略。模板经 `-Dnop.core.resource.dir-override-vfs=<workRoot>` 挂载为 VFS 覆盖目录（driver 在 gitignored `_tmp/nop-compat-record/<safe-case-id>/` 工作区内完成，不写 Nop 仓受控路径）。
- 模型文件参数：已注册模型类型（xdef/xmeta/xlib）被加载并注入 `codeGenModel`；未注册类型仅 warn 不阻断——`gen` 是模板渲染通道，不校验模型（校验走 validate）。
- **XLib / XGen 表示说明**：XLib 的 `impl_*.xpl` 实现模板（如 dingflow-gen.xlib 的 impl_Gen*）以 xlib 标签机制被调用，其渲染依赖对应业务模型类型在 classpath 注册——`.xwf`（workflow）模型类型在本 cli 通道未注册（见 xdsl.md §a），故 **XLib impl 模板经 gen 的渲染在本通道不可达**（如实登记，不落 case）。本面 case 的模板走 **XGen 表示**（`.xgen` = text 输出模式的 XPL），其标签经 Nop 核心 XLib（`c:` 标准库，`xpl:lib` 机制解析）执行——`c:for`/`c:include`/`${...}` 插值均由核心 XLib 标签编译器承载，渲染产物钉住模板求值语义。

## §b action 词汇与 step input/expected 形态

- `xpl.render`：渲染一个模板目录。
  - `input.entry`：模型文件（case 相对路径；gen 第一参数，已注册类型被加载为 `codeGenModel`）。
  - `input.params.files`：随 case 复制到工作区的全部输入文件（模型 + 模板目录树，保留原相对布局）；`input.params.template`：`<name>=/<workRoot 内模板目录绝对 VFS 路径>`（对应 gen `-t`）；`input.params.input`：可选 JSON 对象（对应 gen `-i`，注入 scope 局部变量）；`input.params.pairs`：可选字符串键值对象（对应 gen `-P`）；driver 恒加 `-F`（forceOverride）。
  - 执行通道：`java -Dnop.core.resource.dir-override-vfs=<absWorkRoot> -jar nop-kernel-cli-*.jar gen <work-rel-model> -t <template> [-i JSON] [-P k=v...] -o <absWorkRoot>/output -F`；运行后清理工作区。
  - `expected` 文件：结构化结果 JSON `{exitCode, errorCodes:[...], outputs:[{file, sha256, text}...]}`，comparator `json-normalized`。`outputs` 按输出目录内相对路径排序自动捕获（含被逐字节复制的非模板文件）；`text` 为产物 UTF-8 文本（二进制产物只带 sha256，`text` 为 null）；`sha256` 为产物字节哈希（bytes-exact 钉子）。`errorCodes` 为从命令输出中按 `errorCode=<token>` 确定性提取的去重错误码列表（渲染失败形态；成功形态为空数组）。

## §c 断言/codeChecks 适用面

`json-pointer-equals`（如 `/exitCode`=0、`/outputs/0/text` 等于渲染产物全文）、`array-length`（产物数）、`exists`/`absent`、`error-code`（失败形态钉 `nop.err.*` 码）。`http-status`、`numeric-close`、`unordered-set-equals` 不适用。无本面 code check ID。

## §d requires/not-run 口径

前提同 xdef.md §d（固定 checkout + nop-kernel-cli jar + java），另加：渲染需要 `-D` 覆盖 VFS 目录挂载（driver 内建）；缺一 → `not-run(host-unavailable)`；MoonBit 无 XPL 渲染器 → `not-run(missing-capability)`。渲染失败（非零 exit + errorCodes）是正常快照对照判定。
