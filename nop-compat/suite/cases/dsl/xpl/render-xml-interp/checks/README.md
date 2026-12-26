# checks/ — dsl:xpl#render-xml-interp

无 codeChecks。

## 语义说明

- **输入**：`input/tpl/tpl-xml.xpl` 为 Nop 上游真实模板（HEAD 7154bbd9516a，逐字节复制）；render.xgen 为 case 自有 harness（`<c:include src="tpl-xml.xpl"/>`）；model/prompts.xdef 同上。
- **通道**：`xpl.render` 经 `nop-kernel-cli gen` 渲染（xml 输出模式）。
- **断言**：`/outputs/0/text` = `<?xml version="1.0" encoding="UTF-8" ?>\n<div a="1" b="5">x</div>`——钉住属性插值 `${2+3}` 的求值语义与 xml 序列化形态；`/outputs` 含复制的 tpl-xml.xpl。
