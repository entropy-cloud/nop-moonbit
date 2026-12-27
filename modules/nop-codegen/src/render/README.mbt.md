// render

渲染器契约 + 内置最小字符串模板渲染器包（上游 XPL 模板执行面的注入契约
承载；探针 HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉；
XPL 引擎本体属 WI15，到来前由 `MinimalRenderer` 降级缺省，WI15 换装）。

- `TemplateRenderer`（INV-R1，`pub(open)`）：`render(tpl, scope)` 注入
  契约——scope = nop-core `Value` 动态值域；换装点（stub renderer →
  输出形随实现变化的测试在案）。
- `MinimalRenderer`（INV-R2）：语义钉定（Draft Review 约束②）——
  - `{{var}}` 无转义直出（标量文本化：VStr/VInt/VDec/VBool/VNull；非
    标量直出 RUnsupported）。
  - `{{#each x}}...{{/each}}` 可嵌套；循环变量在内层作用域遮蔽外层同名
    变量；元素为 VMap 时键值并入内层作用域（`{{name}}`/`{{type}}` 命中
    元素字段）；VList 逐元素、VNull 零次迭代（宽松）、其余标量
    RUnsupported。
  - `{{#if x}}A{{else}}B{{/if}}`：falsy = None/空串/空列表/0（整数零 +
    小数零）/false；VMap 恒 truthy；else 可省。
  - 未知变量 = 空串宽松缺省；`strict` 开关显式 raise RUnknownVar
    （known VNull 亦属已知 → 空串）。
  - `\{{` 转义输出字面 `{{`（反斜杠被消费）。
  - 语法面 fail-loud：未闭合标签/缺失闭块/孤立 else·闭标签 → RSyntax
    （不在宽松豁免族）。
- `RenderError` 域 suberror 三分类（RSyntax/RUnknownVar/RUnsupported）
  + `render_error_text` 归一面。

- **换装点行使状态（WI19 审核 F-1）**：TemplateRenderer 注入面的 XPL 渲染器实现（nop-xpl 侧孤儿 impl）尚未被本 module generate 全链路测试行使（unused_package 门禁限制 test-only import）；显式披露为 Deferred，接线 WI 落全链路验证。
