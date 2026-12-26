# checks/ — dsl:xdsl#wf-dingflow-xlib-load

无 codeChecks。

## 语义说明

- **输入**：`input/_vfs/nop/wf/xlib/dingflow-gen.xlib` 为 Nop 上游真实 XLib 文件（HEAD 7154bbd9516a，逐字节复制；`x:schema="/nop/schema/xlib.xdef"` 的 xdsl 家族文件，标签 source 经 `c:include` 引用 impl_Gen*.xpl）。
- **通道边界**：`xlib` 模型类型在 nop-kernel-cli 已注册，validate 可加载——xdsl 面已注册类型的 `[OK]` 形态（`drivers/dsl/xdsl.md` §a）。
- **断言**：`/exitCode=0`、`/files/0/status="OK"`。
