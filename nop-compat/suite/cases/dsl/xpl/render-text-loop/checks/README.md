# checks/ — dsl:xpl#render-text-loop

无 codeChecks。

## 语义说明

- **输入**：`input/tpl/tpl-text.xpl` 为 Nop 上游真实模板（HEAD 7154bbd9516a `nop-kernel/nop-xlang/src/test/resources/xlang-compare/static-b/tpl-text.xpl`，逐字节复制）；`input/tpl/render.xgen` 为**case 自有渲染 harness**（单行 `<c:include src="tpl-text.xpl"/>`）——gen 通道只执行 `.xgen`/`.xrun`（`.xpl` 被逐字节复制），harness 保持上游文件原字节原名不动（drivers/dsl/xpl.md §a XGen 表示说明）；`input/model/prompts.xdef` 为上游真实模型文件（gen 加载为 codeGenModel）。
- **通道**：`xpl.render` 经 `nop-kernel-cli gen -Dnop.core.resource.dir-override-vfs=<workRoot> -t out=/tpl -o <workRoot>/output -F` 渲染；XLib 表示：模板标签经 Nop 核心 XLib（`c:` 标准库，`xpl:lib` 机制）编译执行。
- **断言**：`/exitCode=0`、`/outputs/0/text="a1a2"`（c:for 循环 + `${...}` 插值的确定性文本产物）、`/outputs` 含被复制的 tpl-text.xpl（sha256 钉字节）。
