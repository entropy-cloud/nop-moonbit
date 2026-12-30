# src/markdown — Markdown 扩展纯逻辑闭面（math fence / normalize / serialize）

上游只读探针锚：`nop-format/nop-markdown-ext/src/main/java/io/nop/markdown/ext/`
@`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（6 main java，429 行；宿主库
commonmark 非 flexmark、无 XXmlNode——Closed Adjudication 源实态）。

- INV-MD1 `math_fence.mbt`：`$$` 围栏开/闭谓词
  `is_math_fence_open`/`is_math_fence_close`（MathBlockParser.java L68-83，
  `count==2 && trim=="$$"`，count=`skip('$')`）；`CODE_BLOCK_INDENT=4` +
  `try_start`（Factory.tryStart L60-73；indent>=4 → Err(EFenceOverIndent)
  类型化拒绝投影，其余 → Ok(checkOpener(line,nextNonSpace))）。
- INV-MD2 `normalize.mbt`：`max_backtick_run_length`（L152-165）+ fence
  长度 = `max(3, run+1)`（L146-149 防内容含 ``` 的代码块重解析提前闭合）。
- INV-MD3 `collect_until_unescaped_dollar`（L210-222）：反斜杠转义感知
  `$` 扫描——转义序列双字符原样保留、尾随 `\` 单字符、停在首个未转义
  `$`（返回下标）或串尾（返回 n）。
- INV-MD4 `normalize_math_node`（L167-207）→ `Segment`（Text/Math）序列；
  `should_normalize_math` = visit(Text) 守卫 L192-198（`pos>=0 && len>pos+2
  && indexOf('$',pos+1)>0`）；**未配对 `$` 原样保留不吞**（上游修复注释
  L180/L188 镜像——修复前起始 `$` 被消费后丢弃）；对间文本经复用 buf 于
  下轮冲刷（appendText 空内容跳过，L208-209）。
- INV-MD5 `HeadingNormalizer`（L117-138）：首标题→1（原始层级入栈）、
  他处 h1→2、levels 栈相对再层级（size>1 且 level<=size 时 pop，push 后
  新层级=栈深）。
- INV-MD6 `serialize.mbt`：MathNodeRenderer render L26-37 发射规则 →
  `Emit`（Raw/Line/Block）序——block: `$$`/line/literal/`$$`/block，
  node: `$`/literal/`$`；`MathNodeLit`/`MathBlockLit` literal 载体
  （MathNode/MathBlock 字段语义，`mut literal`）；`render_emission_text`
  文本投影 Line→"\n"、Block→"\n\n"（MarkdownWriter 载体=宿主，降级声明）。
- INV-MD7 `errors.mbt`：`MarkdownError::EFenceOverIndent`——上游可移植面
  无失败路径（未配对 `$` 是保留语义非错误）；此为 fence-indent 守卫的
  类型化拒绝投影。
- 零 import：moon.mod 按 owner 行声明 nop-core（module map §6.6），包级
  实测零消费——WI11「声明未消费」口径登记（先例
  WI12/13/14/15/16/25/26/27/28）。AST 遍历载体、commonmark 管线/SPI、
  资源 IO=宿主（Closed Adjudication (b)/(d)）。

## Contract fixture roster (WI15)

`markdown_contract_fixtures_wbtest.mbt` named groups（每向量带上行锚 + `[V]/[S]/[U]` 等级，WI8/WI16 按名引用）：

- `markdown-fence`：`$$` 开/闭谓词闭集向量（count==2 && trim=="$$"，`MathBlockParser.java` L68-83）+ indent<4 守卫 typed 拒绝（`EFenceOverIndent`，Factory.tryStart L60-73）[V]。
- `markdown-normalize`：maxBacktickRunLength + fence max(3, run+1) 反早闭（`MarkdownNormalizer.java` L146-165）[V]；collectUntilUnescapedDollar 反斜杠感知扫描四向量（转义对/尾随 `\`/停于未转义 `$`）（L210-222）[V]；normalizeMathNode 配对 + 未配对 `$` 原样保留（L167-207，修复注释 L180/L188）+ should_normalize_math 守卫（L192-198）[V]。
- `markdown-serialize`：发射规则投影（block: `$$`/line/literal/`$$`/block；node: `$`/literal/`$`；Line→"\n"、Block→"\n\n" 载体投影 D-25；`MathNodeRenderer.java` L26-37）+ literal mut 载体 set/get 面 [V]。
- `markdown-host-boundary`：宿主面 fail-loud 声明形（commonmark 管线/SPI/IResource IO = 宿主，零转写）[S]。
