# checks/ — dsl:xdsl#xlib-invalid-attr

无 codeChecks。

## 语义说明

- **输入**：`input/xlib/badattr.xlib` 为**合成的** xlib（合法 `lib` 根 + 未注册属性 `bogusAttr`）。
- **通道边界**：XLib 注册通道裁决分支 (1) 的 reject 形态：确定性错误码 `nop.err.xlang.xdsl.attr-not-allowed`（allowedNames=[displayName, interfaces, namespace]，日志面观察值）。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`。
