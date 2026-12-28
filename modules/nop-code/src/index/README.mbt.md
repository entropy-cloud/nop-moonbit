# index — A2 封闭索引模型 + A1 XLang 表达式适配器（INV-I1~I3）

`entropy-cloud/nop-code/index` 消费 nop-xpl 解析面产出的 `@nop-xlang.Expr`（13 构造子封闭集，表达式级），投影为 WI5 裁决的封闭索引模型。上游 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca…/nop-code/{api,core}/`（`CodeUnresolvedRef` 形状 / `CodeSymbolKind` 最小投影思想）= 仅结构参照，零 Java 转写。

## 职责

- **INV-I1 索引投影（`index.mbt`）**：`IndexBuilder::add_expr/add_unit_text` 每表达式文本登记一个 `CodeUnit{unit_id}`（A2 `Unit{unit_id}`；Expr 无位置 → 无 span，显式降级）+ `SymbolKind::Unit` 符号；walk 按源码序：`EVar(name)` → `Symbol{Variable}` + `Ref{resolved:true}`（自由变量面）；`EMember` → `Symbol{Member}` + `Ref{resolved:false}`（无类型信息恒未解析 ≈ 上游 `CodeUnresolvedRef` 面）；`ECall(callee, args)` → `Symbol{CallTarget}` + `CallEdge{caller_unit, callee_name, resolved}`（finish 期统一重解：callee_name 命中已登记单元 id）；`EUn/EBin/ELog/ECoalesce/ETernary` 递归；字面量（ENum/EStr/EBool/ENull/EUndefLit）零符号。`finish()` 产出 `CodeIndex{units,symbols,refs,call_edges}`。
- **INV-I2 调用层回退适配器（`calladapt.mbt`，偏差面）**：nop-xpl 表达式文法无调用产生式 → 调用点（标识符链 + 平衡参数表，引用串内不误切）改写为保留前缀占位符 `__nopcode_call_N` → 改写文本整体委托 `@xpl.parse_expr_text` → 结构回填占位 `EVar` 为 `ECall`（参数递归适配；成员链调用 callee_name = 完整点链，单元匹配按全名；`f(x)(y)` 链式调用不在封闭集，nop-xpl PSyntax fail-loud）。无调用点文本纯委托 nop-xpl。
- **INV-I3 错误面**：`CodeError::EDuplicateUnit`（重复单元 id）/ `EUnknownUnit`（占位回填越界防御 + analysis 入口集校验）。

## 保真 / 降级（索引面）

| 面 | 上游形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 未解析引用 | `CodeUnresolvedRef` | `Ref{resolved:false}`（Member 恒未解析、未命中 callee） | ✅ 形状对齐 |
| 符号 kind 19+ | CLASS/METHOD/FIELD… | CallTarget/Variable/Member/Unit 封闭枚举 | ⬇ 最小投影（降级声明，module README） |
| 变量作用域/遮蔽 | 持久 scope 表 | 即建即弃；Expr 无绑定构造 → 遮蔽不可行使，全 EVar 自由引用 | ⬇ 降级声明 |
| span/位置 | 源码行列 | 无 | ⬇ 降级声明 |

测试见 `index_test.mbt`（多单元链精确集 / 成员链 / 构造子零符号矩阵 / 适配器向量 / 错误路径）。
