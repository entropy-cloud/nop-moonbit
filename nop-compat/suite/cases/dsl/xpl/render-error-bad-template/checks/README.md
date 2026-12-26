# checks/ — dsl:xpl#render-error-bad-template

无 codeChecks。

## 语义说明

- **输入**：`input/tpl/render.xgen` 为**合成的**未知标签模板（`<c:this-tag-does-not-exist/>`，XML 良构），钉住渲染失败形态；model/prompts.xdef 同上。
- **断言**：`/exitCode=1`、`/outputs` 空（无产物落盘）、`/errorCodes=["nop.err.xlang.xpl.not-allow-unknown-tag"]`（命令输出中确定性提取的错误码）。
