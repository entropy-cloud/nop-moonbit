// exec

求值/渲染引擎 + 渲染契约换装包（探针 worktree HEAD
`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）。

- INV-E1（`exec.mbt`）：注入 `ExprEvaluator` 契约（缺省
  `XlangEvaluator` = `nop-xlang::eval` 直通）+ 父链 `Scope`（c:for
  循环变量/index 子作用域遮蔽）+ c: 族任务执行（列表/闭区间步进双
  形态、c:break/c:continue 控制流信号、c:var、c:out escape xml/none、
  c:print 原样直出、c:choose·when·otherwise）+ 命名 slot 机制
  （`SlotImpl` 注入 + slotScope 绑定，缺失 → `PSlot` fail-loud）+
  xpl:is 重派发（求值标签名替换 tag 后重入 parse，`xpl:is` 自身剥除
  防环）+ xpl:ignoreTag 原样输出（属性模板逐段求值）+ truthiness
  （falsy = VNull/空串/空列表/0/false；VMap 恒真，MinimalRenderer
  同族语义）。
- INV-E2（`renderer.mbt`）：**孤儿 impl**
  `impl @render.TemplateRenderer for XplRenderer`（Draft Review 约束④
  a 案：本 module import nop-codegen 无环；codegen `generate` 渲染
  参数传入 `XplRenderer` 即换装 XPL 执行面，WI14 `MinimalRenderer`
  降级缺省可替换）。模板文本 = 良构 XML 形 XPL；`XplError` →
  `RenderError` 归一（语法面 → RSyntax，其余 → RUnsupported）。

测试（`exec_test.mbt`）：模板→渲染文本矩阵（插值/循环 items+range/
index/作用域遮蔽/条件/choose/c:var/转义/break/continue/嵌套）+ slot
正负例 + xpl:is 正负例 + xpl:ignoreTag 属性模板 + 渲染契约换装
（trait 对象直调 + 错误映射）。
