// parse

XNode→AST 解析 + 错误面 + xlib 声明面包（探针 worktree HEAD
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）。

- INV-P1（`parse.mbt`）：`parse_model_text`/`parse_model`（根元素按
  c:unit 体展开或单标签派发）+ 文本插值扫描（`${...}`；字面 `${` 用
  上游决策表形 `${'$'}{` 表达）+ 逐内置标签属性校验（checkArgNames /
  items 与 begin/end 互斥 = ForTagCompiler 面 / c:out value+children
  互斥 = ERR_XPL_OUT_TAG_NOT_ALLOW_CHILD 面）+ xpl:slot/xpl:slotScope
  + xpl:is + xpl:ignoreTag 原样输出 + 未知标签显式
  `PUnsupportedTag`。
- INV-P2（`error.mbt`）：`XplError` suberror（PSyntax/PUnsupportedTag/
  PEval/PSlot，域 suberror 非上游 NopException 直移）+ 文本归一面。
- INV-P3（`expr.mbt`）：表达式文本子集解析器 `parse_expr_text` →
  `nop-xlang::Expr`（字面量/标识符/成员链/一元/四则/比较/逻辑/`??`/
  `?:`/括号）——**解析属本包，求值属 nop-xlang**（不另造迷你求值器）。
- INV-P4（`xlib.mbt`）：xlib 声明面解析（IXplTagLib/IXplTagAttribute/
  IXplTagSlot 最小投影；实现本体 = 注入注册，本期仅内置 c: 族）。

测试（`parse_test.mbt`）：逐内置标签正面 + 未知标签/c:foreach 负例 +
插值扫描（含 `${'$'}` 转义决策表）+ 属性模板 + xlib 声明 + 表达式
优先级/成员链/负例。
