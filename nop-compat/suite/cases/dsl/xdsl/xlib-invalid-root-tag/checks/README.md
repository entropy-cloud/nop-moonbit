# checks/ — dsl:xdsl#xlib-invalid-root-tag

无 codeChecks。

## 语义说明

- **输入**：`input/xlib/badtag.xlib` 为**合成的** XML 良构 xlib（根标签 `notalib`）。
- **通道边界**：XLib 注册通道裁决分支 (1) 的 reject 形态：确定性错误码 `nop.err.xlang.xdsl.node-unexpected-tag-name`（expected=lib；错误详情不入 expected）。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`。
