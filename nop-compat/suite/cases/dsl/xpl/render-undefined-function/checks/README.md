# checks/ — dsl:xpl#render-undefined-function

无 codeChecks。

## 语义说明

- **输入**：`input/tpl/render.xgen` 为**合成的** XML 良构模板（`<out>total=${unknownFnXyz(1)}</out>`，引用未定义函数）；model/prompts.xdef 沿 xpl 面既有 case 的 gen 通道 model 输入。
- **通道边界**：XLib impl 注册通道裁决分支 (2)——未注册函数的确定性拒绝经 xpl.render gen 通道钉住：exit 1、无产物落盘、`/errorCodes=["nop.err.xlang.exec.scope-var-is-undefined"]`。boot 后运行时投影（分支 3）归 WI5/WI7，不在本契约。
- **断言**：`/exitCode=1`、`/outputs` 空、`/errorCodes` 精确单元素。
