# drivers/dsl/xmeta.md — XMeta 数据元模型校验契约

## §a 职责与外部边界

本 driver 覆盖 Nop XMeta 数据元模型文件（`.xmeta`，含 `x:extends` 基类继承与 `_` 前缀 delta 基文件）的外部可见**加载/校验**行为：把 xmeta 文件交给固定 Nop 参考实现的模型加载链（XMeta loader + meta-gen extends 链）实际解析，钉住其接受/拒绝结果。不做的事：不触及 XNode/AST 方法集；不比较解析后的实体模型内部结构；不做 ORM/DDL 语义（storage 面，后续工作项）。孵化期执行通道为 `nop-compat/recorder/nop/` 的 cli driver（`nop-kernel-cli validate`，xmeta 模型类型已注册）；迁移后归 `nop-compat-nop`。

## §b action 词汇与 step input/expected 形态

- `xmeta.validate`：校验一个或多个 xmeta 文件。形态与 `xdef.validate` 完全一致（同一 cli validate 通道）：
  - `input.entry`：主输入文件（case 相对路径；**必须保留原 `_vfs/` 上游相对布局**——`x:extends="_NopFileRecord.xmeta"` 按同目录相对路径解析，base/delta 文件随 case 一起逐字节复制到工作区同目录）。
  - `input.params.files`：传给校验命令的 case 相对输入文件清单（默认 `[input.entry]`；extends 场景须同时列出 delta base 文件以保证布局）；`input.params.verbose`：默认 false。
  - 执行通道：`java -jar nop-kernel-cli-*.jar validate <work-rel-paths>`；jar 内置 classpath VFS 提供 `/nop/schema/xmeta.xdef` 与 meta-gen xlib，case 输入不遮蔽内置 VFS。
  - `expected` 文件：结构化结果 JSON `{exitCode, files:[{file,status}...], summary}`，comparator `json-normalized`；时间戳不入 expected。

## §c 断言/codeChecks 适用面

`json-pointer-equals`、`array-length`、`exists`、`absent`、`error-code`。`http-status`、`numeric-close`、`unordered-set-equals` 不适用。无本面 code check ID。

## §d requires/not-run 口径

同 xdef.md §d：缺 checkout/jar/java → `not-run(host-unavailable)`；MoonBit 无 XMeta 加载器 → `not-run(missing-capability)`。校验失败（`[FAIL]`/非零 exit）是正常快照对照判定。
