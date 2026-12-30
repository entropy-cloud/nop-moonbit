# checks/ — dsl:xdsl#xlib-minimal-load

无 codeChecks。

## 语义说明

- **输入**：`input/xlib/minimal.xlib` 为**合成的**最小合法 xlib（`lib` 根 + `x:schema="/nop/schema/xlib.xdef"`，无 tags）。
- **通道边界**：xlib 模型类型在 nop-kernel-cli 已注册（`xlib.register-model.xml`），validate 可加载——XLib impl 注册通道裁决分支 (1) 的 `[OK]` 接受面。
- **断言**：`/exitCode=0`、`/files/0/status="OK"`。
