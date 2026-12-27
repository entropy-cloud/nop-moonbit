// xt

XT Transform 规则引擎包（上游对齐面：`xlang/xt/` 62 文件族——
IXTransformRule/IXTransformContext + rules/ 14 文件 = 1 抽象
AbstractSelectorRule + 13 具体规则类；只读探针 worktree
`nop-entropy-master` HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，
ISS-0045 钉）。

- INV-X1（`rule.mbt`）：规则表 `XTransform.entries = Array[RuleEntry]`
  （pattern 经 path 包解析，`matches_tag_chain` 匹配，首个命中生效）
  + `rewrite` 递归重写（命中节点 children = 规则产出——递归经规则
  显式驱动；未命中 passthrough 且 children 逐个递归重写；文本恒
  passthrough）+ `Output` 输出盒（IXTransformContext.getOutput().
  setValue 面；可变状态单格 Array 承载——struct mut 字段工具链约束，
  WI5/WI7 先例）+ 深拷贝 `clone_node`（上游 XNode.cloneInstance 投影）
  + truthiness 同族语义。
- 落地 8 指令（Draft Review 约束②）：`RIf`（IfRule 条件真 → then）/
  `RChoose`（ChooseRule 首个真 when + otherwise）/ `REach`（EachRule
  selectNodes 逐节点体规则）/ `RValue`/`RValueOutput`（两规则类同落
  output.setValue 面，独立构造对齐类名）/ `RCopyNode`/`RCopyBody`
  （选中节点/其 children 深拷贝追加）/ `RScript`（可选选点 + 脚本
  求值经 nop-xlang::eval 直通——WI15 缺省 evaluator 复用先例；上游
  output 注入 XPL 联动面 = Deferred）。
- Deferred 5 指令显式不落：ApplyMapping / ApplyTemplate / CustomTag /
  Gen / Composite（条目内 `Array[Rule]` 顺序序列承载条目级组合）。

测试（`xt_test.mbt`）：变换矩阵——空表 passthrough / 非命中递归透传 /
CopyBody / CopyNode / 深拷贝隔离 / Each / If 真假两路 / Choose
when·when·otherwise / Value / ValueOutput 后写胜 / Script / 规则表
first-match-wins / 相对模式后缀命中 / XEval·XSelect 错误归一。
