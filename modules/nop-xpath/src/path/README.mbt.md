// path

XPath 子集求值包（上游对齐面：`xlang/xpath/` 41 文件族——adapter/
evaluator/operator/parse/selector 子目录；只读探针 worktree
`nop-entropy-master` HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，
ISS-0045 钉）。

- INV-P1（`path.mbt`）：子集 AST（`Step` 步进 = SRoot/SCurrent/SParent/
  SCascade/SChild(name, preds)；`Pred` 谓词 = PIndex/PAttrExists/PAttrEq/
  PExpr；`Op` 终端算子 = OAttr/OText/OValue/OTag；`XPathPath`/`Selector`/
  `XSelector` 并集）+ 链式求值器 `select_chains`/`select_value`/`select`
  （当前节点链 `chain[0]`=根承载 RootSelector、链弹出承载 ParentSelector、
  先序自+后代承载 CascadeSelector；谓词按序过滤，PIndex 0 起下标 =
  CollectionHelper.getByIndex 语义；PExpr 节点绑定环境 node/tag/text →
  nop-xlang::eval）+ XT 模式匹配面 `matches_tag_chain`（纯命名步的
  绝对前缀/相对后缀匹配，`*` 通配）。
- INV-P2（`parse.mbt`）：子集文本解析器（上游 XPathSelectorParser +
  XPathExprParser 投影）——`/` 根、命名子步、`*`、`.`、`..`、`//` 级联、
  `[i]`、`[@attr]` 存在、`[@attr='v']` 相等、`[expr]`（表示委托
  nop-xlang::Expr；本包 `parse_expr_text` 文本子集 = 字面量/变量/一元
  比较/括号，完整 xlang 文法 = xlang 编译器面 Deferred）、`|` 并集、
  终端算子 `@attr`/`text()`/`value()`/`tag()`；`$name` 命名算子与其余
  算子（html/innerXml/outerXml 等）= 显式 `POpUnknown`，`axis::name`
  轴语法 = 显式 `PUnsupported`，语法违例 = `PSyntax`，谓词/求值失败 =
  `PEval`（根上 `..` 同样 `PEval`，上游
  ERR_XPATH_ROOT_NOT_ALLOW_PARENT_SELECTOR 同形 fail-loud）。

边界声明（Draft Review 约束③）：上游谓词面为任意 xlang 表达式（更宽
——本包 `[expr]` 文本形仅投影子集）；Evidence §6 草图遗漏 Parent/
Current/Union 且 Descendant=`//`——本实现以实测上游 selector 族为准。
全轴（ancestor/following 等）与函数库 = Deferred。

测试（`path_test.mbt`）：每步进/谓词/终端算子/并集正例 + 边界负例
（不支持轴/未知算子/根上父步/语法违例/谓词求值失败）+ xt 模式匹配面。
