// ast

XPL 模板 AST 包（本 module 重建模——语义对齐上游 XplCompiler 标签/槽位/
属性面，非 XplModelParser 产物形态；探针 worktree HEAD
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）。

- INV-A1（`ast.mbt`）：XplModel 节点四面（`NText` / `NInterp` `${expr}`
  插值输出 / `NTag` 内置标签任务树 / `NVerbatim` `xpl:ignoreTag` 原样
  输出 + 属性模板段 `AttrSeg`）+ 任务树（c:unit/c:for/c:if/c:choose·
  when·otherwise/c:var/c:out/c:print/c:break/c:continue + `TSlotDecl`
  xpl:slot 声明 + `TDynamic` xpl:is 动态标签，原始 XNode 保留供 exec
  重派发）+ `parse_tag_name`（XplTagName.parse 投影）+
  `is_builtin_tag`（Draft Review 约束③内置面钉定；c:foreach 上游
  不存在）。
- 表达式 = `nop-xlang::Expr` 直承（using 别名），本包不定义第二套
  表达式 AST。

测试（`ast_test.mbt`）：内置面钉定矩阵 / XplTagName 拆分 / 四面构造 /
c:for 六属性任务树。
