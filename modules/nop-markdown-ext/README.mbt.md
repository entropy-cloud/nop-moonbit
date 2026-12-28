# entropy-cloud/nop-markdown-ext

Markdown 扩展纯逻辑有界子集（nop-engines-formats WI29；单包 `src/markdown`）。

## Derivation

上游只读探针锚（path@commit，ISS-0045 形，本执行亲验 pin 祖先性）：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-markdown-ext/`
@`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（对上游 HEAD
`7baf095f252b…` `git merge-base --is-ancestor` 通过；6 main java，实测 429 行）。

**关键发现（源实态，评审亲验后钉定）**：上游宿主库是 **commonmark
（`org.commonmark`）而非 flexmark**，且**无 XXmlNode 引用**——计划原猜两项均不成立，
已在 Draft Review 更正（Closed Adjudication）。可移植面因此是
math-fence/normalize/serialize 三族纯语义。

## Per-file probe pins

| 上游文件（path@commit） | 行锚 | 落地面 |
| --- | --- | --- |
| `…/ext/math/MathBlockParser.java` | L68-83 | `math_fence.mbt`：`checkOpener`/`tryClosing`（`count==2 && trim=="$$"`）→ `is_math_fence_open`/`is_math_fence_close`；Factory `tryStart` 的 `indent >= Parsing.CODE_BLOCK_INDENT` 守卫 → `try_start`（CODE_BLOCK_INDENT=4） |
| `…/ext/MarkdownNormalizer.java`（NormalizeVisitor） | L152-165 | `normalize.mbt`：`max_backtick_run_length`（连续反引号 run 扫描） |
| 同上 | L146-149 | fence 长度 = `max(3, run+1)`（防内容含 ``` 的代码块重解析提前闭合）→ `math_fence_length` |
| 同上 | L210-222 | `collect_until_unescaped_dollar`（反斜杠转义感知 `$` 扫描，转义序列双字符原样保留、尾随 `\` 只增 1） |
| 同上 | L167-207 | `normalize_math_node` 配对循环 → `Segment`（Text/Math）序列；未配对 `$` 原样保留不吞（上游修复注释 L180/L188 镜像）；`visit(Text)` 守卫 `pos>=0 && len>pos+2 && indexOf('$',pos+1)>0` → `should_normalize_math` |
| 同上 | L117-138 | `HeadingNormalizer` 标题层级栈归一（首标题→1、h1→2、levels 栈相对再层级） |
| `…/ext/math/MathNodeRenderer.java` | L26-37 | `serialize.mbt`：`Emit`（Raw/Line/Block）发射序镜像 `writer.raw/line/block`；`render_math_block_emission`/`render_math_node_emission` + 文本投影 `render_emission_text` |
| `…/ext/math/MathNode.java`、`MathBlock.java` | 全文 | `serialize.mbt`：`MathNodeLit`/`MathBlockLit` literal 载体 struct（`mut literal`，get/set 语义） |

## 保真 / 降级表

| 面 | 处置 |
| --- | --- |
| commonmark `Parser`/`MarkdownRenderer` 主管线 + Tables/Math 扩展装配（MarkdownNormalizer L14-66） | 宿主（commonmark 域） |
| nop-core `IResource`/`ResourceHelper`/`FileResource` 资源/目录遍历 IO（L68-90） | 宿主 |
| `NormalizeVisitor extends AbstractVisitor` AST 遍历载体 | 宿主（算法按闭裁决 (a) 提取转写，载体零转写） |
| `MathBlockParser` 框架面（`AbstractBlockParser`/`Factory`/`BlockContinue`/`tryContinue`/`addLine`/`closeBlock`） | 宿主（commonmark block-parser SPI；纯谓词已提取） |
| `MathExtension`（38 行）`ParserExtension`/`MarkdownRendererExtension` SPI 装配 | 宿主 |
| `MathNodeRenderer` 载体面（`NodeRenderer`/`MarkdownNodeRendererContext`/`MarkdownWriter`） | 宿主载体；发射规则已提取为 `Emit` 序 |
| `writer.line()`/`writer.block()` 具体输出 | 降级声明：`Line`→`"\n"`、`Block`→`"\n\n"` 为载体投影约定（writer=宿主，不在可移植面内） |
| `MarkdownError` 面 | 降级声明：上游可移植面无失败路径（未配对 `$` 是保留语义非错误）；`EFenceOverIndent` 为 Factory `indent>=4 → BlockStart.none()` 的类型化拒绝投影 |
| deps | moon.mod 按 owner 行声明 `nop-core`（module map §6.6），包级实测零 import——WI11「声明未消费」口径登记（先例 WI12/13/14/15/16/25/26/27/28） |

## 状态

**已交付** `modules/nop-markdown-ext`（src/markdown 单包 11 测试，四后端绿）；nop-engines-formats WI29。
