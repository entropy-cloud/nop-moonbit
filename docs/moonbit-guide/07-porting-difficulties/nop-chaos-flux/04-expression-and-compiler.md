# 表达式/公式编译器移植与差分测试（flux-formula 全管线）

> 源项目：flux · 影响面：`packages/flux-formula`（lexer/parser/bind/compile/evaluate/evaluator/builtins，33 源文件 + 16 测试）+ `flux-compiler` 消费面 · 证据：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证）
> 状态：方案（样例已验证）
> 对应 WI：M3-WI16 · 对应盘点：[00-inventory.md](00-inventory.md) D4（严重度=高，≈P0） · 前端选型承袭：[../nop-platform/06-language-frontend.md](../nop-platform/06-language-frontend.md)（WI11：手写 RD + enum AST + 树遍历解释） · Value 建模衔接：[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8）、[03-ts-types.md](03-ts-types.md)（WI15 INV-T5） · 错误显式化：[../nop-platform/01-error-model.md](../nop-platform/01-error-model.md)（WI6）

## 1. 问题

`flux-formula` 是自研表达式语言的全管线：词法（`tokenizeFormula`，`lexer.ts` 第 132 行）→ 语法（`parseFormula`，`parser.ts` 第 592 行，类 ESTree 的 12 变体 AST，`ast.ts` 第 96–108 行）→ 绑定与诊断（`bind-ast.ts`、`symbol-diagnostics.ts`）→ 编译层（`compile.ts` + `compile/`：`formula-compiler.ts`、`static-eval.ts`、`pipe-syntax.ts`、`dependency-projection.ts`、`compile-node.ts`，另有 `expression-compiler.ts` 门面）→ 两个求值入口：AST 直解释的 `evaluator.ts`（`evaluateAst`，第 496 行）与编译产物图求值的 `evaluate.ts`（`evaluateNode`，第 56 行，经 `node.compiled.exec`，第 97 行）。内置函数面在 `builtins.ts` 的 `installBuiltins`（第 56 行；`evaluator.ts` 第 3 行引入）登记：33 个函数（`grep -c "registerFunction("` 实测）+ 3 个命名空间 `$Math/$JSON/$Date`（第 60/61/67 行）[V]。表达式求值渗透全部 renderer 的 props/event/reaction，语义偏差即渲染错误，因此盘点 D4 定为高（≈P0）。

MoonBit 不能照搬的机制有三类：① JS 的动态值语义——`evaluateAst` 全程 `unknown` 流转，`+` 的「任一操作数为 string 则拼接」、比较的「string-pair 字典序否则 `Number` 强转」、`null + 1 = 1` 与 `undefined + 1 = NaN` 这类隐式提升规则没有类型系统兜底，必须显式建模进 `Value`（WI8/WI15）；② JS 的异常通道——`UnpopulatedScopeAccessError`（`evaluator.ts` 第 68–73 行，消息是跨包公共契约「must stay verbatim」）与 `reportError` 通知通道（返回 `undefined` 继续算）双轨并存，MoonBit 侧要换成 checked error + 显式偏差登记；③ TS 侧的闭包/WeakMap 缓存机制（`astEvaluators`/`closureBuildCounts`，`evaluator.ts` 第 245/269 行；`formula-compiler.ts` 的 LRU 编译缓存，第 153–228 行）——MoonBit 无 WeakMap，缓存键与生命周期要显式化。

要回答四个子问题：(a) 前端移植——`tokenizeFormula` 的 token 集与 `parseFormula` 的 12 层优先级/结合性结构如何落成 MoonBit 手写 RD + enum AST（承袭 WI11 选型）；(b) 求值语义——`evaluateAst` 的短路/提升/null/相等/内置函数/作用域解析规则如何映射为 MoonBit 求值器，语义差异清单是什么；(c) 编译层映射——TS 侧已存在的编译层（静态求值折叠、编译缓存、依赖投影、管道语法重写）在 MoonBit 侧对应什么，AST 直解释 vs 预编译形态如何裁决；(d) 差分测试——以 flux 既有 16 个 formula 测试文件 + 新增向量为双向基线，「同一输入 → 同一输出」如何机械对照（向量格式、执行方式、三类偏差裁决）。

## 2. 约束与不变量

1. **INV-F1 求值确定性**：同一表达式 + 同一作用域 → 同一结果值与同一依赖记录（`scope.ts` `recordPath` 语义）。可验证：§6 A-1 差分向量。
2. **INV-F2 提升规则逐条对齐**：`+` 串拼接优先（`evaluator.ts` 第 116–118 行）、`- * / %` 走 `Number()` 强转（第 127–136 行）、比较 string-pair 字典序否则数值（第 137–200 行）、`Number(null)=0`、`Number(undefined)=NaN`、`1/0=Infinity`（JS 除零不报错）——每条规则至少 1 条差分向量钉住。可验证：§6 A-2。
3. **INV-F3 短路语义**：`&&`/`||` 返回操作数值而非布尔化（`evaluator.ts` 第 292–301 行）、`??` 仅穿透 null/undefined（第 303–306 行）、三元只求值被选分支（第 307–310 行）、lazy 内置（`IF`/`SWITCH`，`builtins.ts` 第 69–90 行 `invoke: 'lazy'`）不求值未选分支。可验证：§6 A-3。
4. **INV-F4 null/undefined 双轨**：`customEquals` 下 null 与 undefined 互等（`builtins.ts` 第 18–40 行）、`??` 下双空同穿、数值化时双轨分叉（0 vs NaN）；非 optional 链对 null/undefined base 的成员访问抛 `UnpopulatedScopeAccessError`（消息逐字保留）。可验证：§6 A-4。
5. **INV-F5 错误路径可区分**：解析失败 / 未定义变量 / null 成员访问 / 非函数调用 / 非法操作数（对象参与算术，`isLegalOperand` 第 79–85 行）五类错误在 MoonBit 侧为可匹配的不同错误构造（WI6 显式化契约）。可验证：§6 A-5。
6. **INV-F6 作用域解析次序**：lambda frame → registry namespaces → registry functions → `context.resolve`（`evaluator.ts` 第 359–395 行次序不得打乱；未解析且 `!context.has` 触发 `onUndefinedVariable`）。
7. **INV-F7 安全拦截**：`DANGEROUS_MEMBER_KEYS`（`__proto__`/`constructor`/`prototype` 等 12 键，`evaluator.ts` 第 10–16 行）在成员访问与对象字面量键两处拦截。可验证：§6 A-7。
8. **INV-F8 差分基线只读**：flux 语料仓库只读取证，向量抽取为静态取证；TS 侧样例执行不在本 WI 范围（review 备案）。

## 3. 候选方案（含否决理由）

### (a) 前端：tokenizeFormula/parseFormula → MoonBit RD + enum AST

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| A1 moonyacc/LR 文法直译 | 12 层优先级写成 LR 产生式 | **否决**：承袭 WI11 结论——flux parser 无谓词是 moonyacc 的唯一利好，但 `isArrowParameterList`（`parser.ts` 第 160–193 行）需要对 `(id, id) =>` 做任意距离前瞻，LR 状态机要拆分产生式模拟；且 moonyacc 无错误恢复（parser-generators 第 100 行），放弃 INV-F5 的解析错误定位。[S] |
| A2 手写 RD + 双字符长优先 lexer（**采纳**） | 词法手写单遍（三/双/单字符运算符长优先，与 `lexer.ts` 第 144–194 行顺序一致）；语法按 `parser.ts` 第 216–330 行的层序逐层下降，二元链循环左折叠（= `parseBinaryChain` 第 568–589 行），`**` 保留右递归（第 302–316 行） | 1:1 对应源结构，优先级矩阵可逐格差分；样例已验证（§5 [V]）。代价：手写量大（全文法约 15 个下降函数），靠优先级矩阵向量兜底。[V] |
| A3 先转 Pratt 解析器再映射 | 重构为运算符优先级表驱动的 Pratt | **否决**：重构后的优先级/结合性表与 `parser.ts` 的显式层序不再是机械对应关系，差分时「哪一层错了」难以归因；Pratt 收益（紧凑）在 12 层固定文法下不明显。[U] |

### (b) 求值：evaluateAst 规则 → MoonBit 求值器

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| B1 保留 `unknown` + 逐点 `typeof` 分支 | 用 `Value` 收窄函数在每运算点判断 | **否决**：等于把 WI15 INV-T1 的「无逃逸口」规则在运算符实现里全部击穿；每运算点 2–3 次 `as_*` 样板。[S] |
| B2 `Value` enum 叶子 + 集中 `apply_bin`（**采纳**） | 求值树产生 `Value`（对齐 WI8 变体集 + `VUndef`）；二元/一元运算收口到 `apply_bin`/单点函数，JS 提升规则写成显式 `to_num`/`to_disp` 投影 | 提升规则单点可审计、逐条可差分；`null/undefined` 双空显式双变体。样例已验证（§5 [V]）。[V] |
| B3 双轨原生类型（数字走 Double、其余走泛型） | 求值器返回多态类型 | **否决**：MoonBit 无 union 返回类型，多态求值器要把整个运算面写成 typeclass 分发，复杂度爆炸且 `+` 的「串拼接 vs 数值加」分支仍要运行期判断。[U] |

### (c) 编译层：compile/ 已存在 → MoonBit 对应

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| C1 纯 AST 直解释（无编译层） | MoonBit 只落 parse + `evaluateAst` 等价物 | **否决**：丢掉 TS 侧已实证的编译期面——`static-eval.ts` 的编译期折叠（`evaluateStaticAst` 第 14 行，`IMPURE_NAMESPACE_MEMBERS` 第 12 行排除 `$Date.now` 等不纯成员）与 `dependency-projection.ts` 的静态依赖投影都是渲染性能与订阅正确性的承重件，不能不映射。[S] |
| C2 AST 直解释 + 编译期折叠/投影/缓存壳层（**采纳**） | `CompiledExpr` 结构体 = `{ ast, static_value : Value?, deps : Array[String] }`；`exec` 即树遍历解释；折叠判定复刻 `static-eval.ts`（字面量/常量折叠，不纯命名空间成员排除）；编译缓存用显式 `Map[String, CompiledExpr]` + 注册表 epoch（复刻 `formula-compiler.ts` 第 153–228 行的 LRU+epoch，MoonBit 无 WeakMap 故键显式化） | 与 TS 侧编译层逐件对应，差分面完整：折叠结果、依赖根集、缓存命中行为都可对拍。预编译操作码推迟（见 C3）。[V]（样例覆盖折叠最小面） |
| C3 编译到操作码 VM | `compile(ast) -> Array[Op]` 栈机 | **推迟（非本 WI）**：WI11 C2 已裁决「操作码化收益在重复执行场景，归 WI28 原型」；flux 的 `CompiledExpression.exec` 本质是闭包包裹的 AST 解释（`formula-compiler.ts` 第 302–328 行 exec 内调 `evaluateAst` 第 310 行），并非指令流——TS 侧现状就是「编译期分析 + 运行期直解释」，MoonBit 侧 C2 已是忠实映射，操作码属过度设计。[S] |

### (d) 差分测试：双向基线

| 候选 | 思路 | 裁决 |
| --- | --- | --- |
| D1 双实现并跑（TS evaluator 与 MoonBit evaluator 同进程对拍） | 每向量两侧行执行比输出 | **否决（本 WI）**：TS 侧样例执行保持 scope 外（review 备案），且 MoonBit/TS 同进程互操作依赖 WI13 ABI 定型，前置过重。[S] |
| D2 静态向量抽取 + 双侧快照比对（**采纳**） | ① 从 16 个 `*.test.ts` 机械抽取向量（源串 + 期望值/期望错误）为 JSON/表格式基线；② 新增向量按 §4 求值规则映射表逐规则补齐（每规则 ≥1 例）；③ MoonBit 侧以 §5 的向量执行体（`diff_vectors_ok`/`diff_vectors_err` + 表驱动测试）跑全部向量；④ TS 侧期望值取自既有测试断言的静态取证（不执行 TS） | 机械化、双向（TS 断言 = 基线，MoonBit 输出 = 被测）；执行方式唯一（`moon test`）。样例已验证（§5 [V]）。[V] |
| D3 golden 快照（MoonBit 输出落盘为 golden 文件） | 首跑生成 golden，后续 diff | **否决（本 WI，WI17 衔接）**：golden 文件是「MoonBit 输出的自我快照」，不锚定 TS 侧语义——TS 期望必须来自 flux 既有断言（D2 的①），golden 机制留给 WI17 测试迁移整体裁决，避免本 WI 抢跑 WI17 的归置决策。[S] |

## 4. 推荐方案（可行性 / 优雅 / 效率）

**组合结论**：(a) 手写 RD + 双字符长优先 lexer + enum AST（WI11 承袭）；(b) `Value` enum 叶子 + 单点 `apply_bin` 提升投影；(c) AST 直解释 + 编译期折叠/依赖投影/显式缓存壳层（操作码推迟归 WI28）；(d) 静态向量抽取 + 表驱动双向差分（golden 归 WI17）。

### 4.1 求值规则映射表（TS 规则 → MoonBit 行为 + 差异标注）

| # | TS 规则（锚点） | MoonBit 行为（§5 实测） | 差异标注 |
| --- | --- | --- | --- |
| R1 | `+`：任一操作数 string → `String(l)+String(r)`（`evaluator.ts`:116–118） | `apply_bin` 的 `(VStr,_)\|(_,VStr)` 分支 → `to_disp(l)+to_disp(r)` | 无（`to_disp` 是 `String()` 的样例投影，见 R11） |
| R2 | `+` 数值分支：null→0、bigint 单独、其余 `Number(l)+Number(r)`（:105–126） | `to_num`：`VNull→0.0`、`VUndef→NaN`、`VBool→1/0`、`VStr→trim 后 parse 否则 NaN`；无 bigint 变体 | **差异**：bigint（`isLegalOperand` 认可、混用抛错 :119–124）在样例 `Value` 无对应变体——JS `bigint` 归 WI8 `Value` 扩型时裁决（`VDec` 或 `VBigInt`），本样例不覆盖 |
| R3 | `- * / %`：`Number(l) op Number(r)`（:127–136）；`1/0=Infinity` 不报错 | 同一 `to_num` 投影后 Double 运算；除零得 inf | 无（Double 与 JS number 同为 IEEE754 double） |
| R4 | 比较：string-pair 字典序，否则数值比较（:137–200） | `apply_bin` 的 `(VStr,VStr)` 分支走字符串序，其余走 `to_num` 序；NaN 参与为 false | 无 |
| R5 | `== ===` 同义 → `customEquals`；`!= !==` 取反（:215–220；`builtins.ts`:18–40） | `value_eq`：双空互等 / VBool / VNum / VStr 类型内比较，其余 false | 无（TS 侧 `==` 与 `===` 在该实现中本已合并） |
| R6 | 位运算 `\| ^ & << >> >>>`：`Number` 强转 32 位（:201–212） | 样例未覆盖（`Value` 无位运算投影）；正式移植按 `Int32` 强转语义落（`to_int32 = truncate 后取模 2^32`） | **未决**：`>>>` 无符号移位在 MoonBit 需手写 `Int32` 逻辑移位（原生 `>>` 是算术移位），见 §7 R-2 |
| R7 | 短路：`&&` 左假返回左值、`\|\|` 左真返回左值（:292–301）；truthiness = JS falsy 集合 | `eval` 的 `ELog` 分支 + `truthy`（false/0/""/null/undefined/NaN 为假，容器恒真） | 无 |
| R8 | `??` 仅穿透 null/undefined（:303–306） | `ECoalesce` 分支匹配 `VNull \| VUndef` | 无（双空显式双变体使穿透面比 TS 更直白） |
| R9 | 三元只求值被选分支（:307–310）；`IF`/`SWITCH` lazy（`builtins.ts`:69–90） | `ETernary` 分支短路；`BIf` 分支短路（§5 lazy 测试实测未选分支不求值） | 无 |
| R10 | 作用域解析次序：frame → namespaces → functions → `context.resolve` → `onUndefinedVariable`（:359–395） | `EVar` 分支走 `Env.vars.get`，缺失 `raise EUndefinedVar(name)` | **差异（登记）**：样例只建作用域面，未建 registry namespace/function 解析层与 `collector.recordPath` 依赖记录——正式移植按 C2 壳层补齐（`deps` 字段承载） |
| R11 | 成员访问：null/undefined base 非 optional 抛 `UnpopulatedScopeAccessError('Cannot access member of null or undefined')`（:68–73/:410）；optional → undefined（:407–409）；`DANGEROUS_MEMBER_KEYS` 拦截（:429–431） | `EMember` 分支：`VNull\|VUndef` + optional → `VUndef`，否则 `raise EUnpopulatedAccess`；VObj 缺属性 → `VUndef` | **差异（登记）**：危险键拦截在样例 `VObj`（pair list）无原型链可污染，语义上不适用；正式移植若以 `Map` 承载对象仍无原型链，拦截规则降级为「保留键名黑名单校验以对齐诊断消息」 |
| R12 | 非法操作数：对象/数组参与算术 → `reportError` 通知 + 返回 `undefined` 继续算（:87–96/:106–113） | 样例 `raise EBadOperand` | **差异（登记，错误分类类）**：TS 是「通知 + 容错继续」，MoonBit 样例是「显式抛错」。裁决：正式移植对齐 TS 容错语义（`apply_bin` 返回 `VUndef` + 偏差记录回调），样例从简抛错；差分时该向量归「错误分类」偏差类 |
| R13 | `instanceof` 直接抛错禁用（:213–214） | 样例未含；正式移植同构为显式 raise | 无 |
| R14 | 一元 `! ~ - +`（:226–239） | `EUn` 分支（样例 `! - +`） | `~` 归 R6 位运算未决面 |
| R15 | 深度限制 MAX_EVAL_DEPTH=256 / MAX_PARSER_DEPTH=256（`evaluator.ts`:9、`parser.ts`:22） | MoonBit 栈溢出为 abort；正式移植在 eval 入口带 `depth : Int` 计数参数显式抛错（WI11 样例同法） | 实现位置不同、阈值对齐 |

### 4.2 差分方法定稿

- **向量格式**：单条向量 = `{ src, expected }`（正向）或 `{ src, err }`（错误路径），`expected` 为 WI8 `Value` 字面量、`err` 为 §2 INV-F5 五类错误构造之一；向量以表驱动数组落盘（§5 `diff_vectors_ok`/`diff_vectors_err` 即该格式的可运行形态；WI17 批量迁移时改由脚本从 `*.test.ts` 断言抽取生成同格式表）。
- **对照流程**：① 向量集 = flux 既有断言静态取证（16 个 `*.test.ts`，`evaluator-characterisation.test.ts` 优先）∪ 逐规则补齐向量（R1–R15 每条 ≥1 例，含错误路径）；② MoonBit 侧唯一执行体 `moon test`（表驱动循环逐向量 `eval_source(src, env)` 比对）；③ 期望值侧不执行 TS（INV-F8）。
- **偏差裁决规则（三类）**：
  1. **数值表示类**：NaN/Infinity/-0/浮点尾差/位运算 32 位截断——MoonBit Double 与 JS number 同为 IEEE754，理论无差；向量比对禁用 NaN 直等（NaN ≠ NaN），以 `!=` 恒真式或谓词断言（§5 `undefined + 1 == 1 → false` 向量即示范）；浮点串化差异（`num_to_string` 投影 vs JS `String()`）登记为展示层偏差，比较层走数值。
  2. **字符串语义类**：`String(undefined)="undefined"` 类投影差异、JS UTF-16 码元 vs MoonBit String 索引（`length()` 对增补平面字符的计数差异）、`FORMATNUMBER` 的 `toLocaleString`（`builtins.ts`:207）locale 依赖——向量只取 ASCII 与 BMP 字符锚定，增补平面行为单列观察项。
  3. **错误分类类**：TS 的 `reportError` 通知通道（非法操作数容错返回 undefined）vs MoonBit checked error（R12）；`onUndefinedVariable` 回调 vs `EUndefinedVar`；`UnpopulatedScopeAccessError` 消息逐字保留为匹配面。裁决原则：能对齐的对齐（错误构造 1:1），不能对齐的在向量登记 `err_class` 偏差并写明归属（不静默吞）。

- **可行性**：全部构造为 guide 记载能力（enum/suberror/`match` 穷尽/`raise`/`Map`/`Option`/test 块）；§5 scratch 四后端全绿。[V]
- **优雅**：TS 的 12 层显式下降 ↔ MoonBit 12 个下降函数；`customEquals` ↔ `value_eq`；`NullCoalesceExpression` ↔ `ECoalesce` 变体——概念一一对应，R 表即移植 checklist。
- **效率**：树遍历解释分派为 match 跳转；编译缓存/折叠是纯增益（C2）。代价：`Value` 装箱使数值热路径多一层变体解构（WI8 既有取舍，不另评）。
- **取舍**：放弃 WeakMap 缓存键 → 显式 `Map` + epoch（C2）；`reportError` 容错通道在样例中简化为抛错（R12 登记项，正式移植对齐）。

## 5. MoonBit 代码（`[V]`，样例已验证）

最小样例：`examples/prototypes/porting_verify/expression_compiler/`（2026-12-26 已迁移入库）（独立 moon 包，gitignore，不并入根 workspace；`moon.mod` + MoonML `moon.pkg`（`pkgtype(kind: "library")`）+ 单文件 `expression_compiler.mbt`）。覆盖子集文法端到端：**lexer（双字符长优先/字符串转义/小数）→ RD parser（9 层优先级 + 左结合二元链 + 右结合三元）→ enum AST（13 变体）→ 求值器（短路/提升/双空/内置函数小表/作用域变量/成员访问）→ 差分向量（26 正向 + 4 错误，每条求值规则 ≥1 例）**。

**验证命令与输出摘要**（2026-12-23 实跑，moon 0.1.20261207）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/expression_compiler
moon check --deny-warn   # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test --target all   # → Total tests: 11, passed: 11, failed: 0.
                         #   [wasm] [wasm-gc] [js] [native] 四后端全绿
```

四后端全部 11/11 通过，无任何后端失败。[V]

核心代码（与 scratch 实跑版本一致，节选主干；完整代码含 11 个内联测试见 scratch 文件）：

```moonbit
// token 类型（= lexer.ts 第 1-9 行 TokenType 投影子集）
#derive(Eq, Debug)
pub(all) enum TokKind { TNum; TStr; TIdent; TKw; TOp; TPunc; TEof }

// 手写单遍 lexer：双字符运算符长优先（?. ?? && || == != <= >= ** =>），
// 与 lexer.ts 第 144-194 行 顺序一致；未闭合字符串/非法字符显式 raise
pub fn lex(src : String) -> Array[Tok] raise LexError { /* 见 scratch */ }

// enum AST（= ast.ts FormulaAstNode 12 变体 → 样例 13 变体投影，WI11 B2 承袭）
#derive(Eq, Debug)
pub(all) enum Expr {
  ENum(Double); EStr(String); EBool(Bool); ENull; EUndefLit; EVar(String)
  EUn(String, Expr); EBin(String, Expr, Expr); ELog(String, Expr, Expr)
  ECoalesce(Expr, Expr); ETernary(Expr, Expr, Expr)
  EMember(Expr, String, Bool); ECall(String, Array[Expr])
}

// RD parser：优先级自低到高逐层下降（parser.ts 第 216-330 行 投影），
// 二元链循环左折叠（= parseBinaryChain），** 右递归，and/or 归一为 &&/||
// ternary > ?? > || > && > == != > < <= > >= > + - > * / % > unary > postfix > primary
pub fn parse(src : String) -> Expr raise { /* 见 scratch；raise 注解不支持 error union，宽化为 raise Error */ }

// Value 叶子（对齐 WI8/WI15 变体集；null 与 undefined 显式双变体）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull; VUndef; VBool(Bool); VNum(Double); VStr(String)
  VList(Array[Value]); VObj(Array[(String, Value)])
}

// 求值错误族（INV-F5 五类可区分错误）
#derive(Eq, Debug)
pub(all) suberror EvalError {
  EUndefinedVar(String); EUnpopulatedAccess(String)
  EBadCallTarget(String); EBadOperand(String)
}

// 树遍历求值（= evaluator.ts evaluateNode 的样例投影）
pub fn eval(e : Expr, env : Env) -> Value raise EvalError {
  match e {
    EBin(op, l, r) => { let lv = eval(l, env); let rv = eval(r, env); apply_bin(op, lv, rv) }
    ELog(op, l, r) => {
      // 短路（evaluator.ts 第 292-301 行）：&& 左假返回左值，|| 左真返回左值
      let lv = eval(l, env)
      if op == "&&" { if truthy(lv) { eval(r, env) } else { lv } }
      else { if truthy(lv) { lv } else { eval(r, env) } }
    }
    ECoalesce(l, r) => match eval(l, env) { VNull | VUndef => eval(r, env); v => v }
    ETernary(t, c, a) => if truthy(eval(t, env)) { eval(c, env) } else { eval(a, env) }
    EMember(obj, prop, optional) =>
      match eval(obj, env) {
        VNull | VUndef => if optional { VUndef } else { raise EUnpopulatedAccess(prop) }
        VObj(entries) => { /* 缺属性 → VUndef */ }
        _ => VUndef
      }
    /* 字面量/变量/一元/调用分支见 scratch */
  }
}

// JS 提升规则单点投影（R1-R5）
fn to_num(v : Value) -> Double   // null→0、undefined→NaN、bool→1/0、串 trim 后 parse
fn value_eq(l : Value, r : Value) -> Bool  // customEquals：双空互等，类型内比较
fn apply_bin(op, l, r) -> Value raise EvalError  // 串拼接优先/字典序比较/相等合并

// 内置函数小表（builtins.ts 投影：IF lazy + SUM + LEN）
pub(all) enum Builtin { BIf; BSum; BLen }
// lazy IF：未选分支不求值（IF(false, ghost, "lazy-ok") → "lazy-ok"，ghost 未定义不报错）

// 差分向量（表驱动，同输入→同输出机械比对）
pub(all) struct VecOk { src : String, expected : Value }
pub(all) struct VecErr { src : String, err : EvalError }
pub fn diff_vectors_ok() -> Array[VecOk]   // 26 条正向
pub fn diff_vectors_err() -> Array[VecErr] // 4 条错误路径
```

样例覆盖点（对应 §4.2 差分流程的可运行形态）：词法（非法字符/未闭合串）、优先级与结合性（`1+2*3=7`、`10-4-3=3`、三元右嵌套）、数值提升（`null+1=1`、`"3"*"4"=12`、`true+1=2`、`1/0>0`、`-undefined+0!=0`）、短路返回左值（`0&&1=0`、`"a"||"b"="a"`）、双空语义（`null==undefined`、`0??"d"=0`）、成员访问（`maybe?.name=undefined`、`maybe.name` 抛错、缺属性 undefined）、作用域变量与未定义变量、内置函数含 lazy IF、26+4 条向量表驱动比对、解析/词法错误穿透入口。scratch 实测新增工具链事实（WI11 记录之外）：`raise` 注解的 error 类型不支持 union（`raise (A | B)` 解析失败，多错误面用宽化 `raise` 或单一 suberror 承载）[V]；`let test = ...` 中 `test` 是保留字 [V]；match 分支动作为多条语句时必须加花括号块 [V]；`Double::NAN` 不可作构造器引用（用 `0.0/0.0`）[V]；`Map::new` 已废弃（`Map::from_array([])`）[V]；match 分支内的 `let` 后跟语句必须包块 [V]。[V]

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/expression_compiler` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/expression_compiler` → 四后端各 11/11，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

| # | 验收标准 | 可执行判据 |
| --- | --- | --- |
| A-1 | INV-F1/F2：差分向量集 ≥30 条，覆盖 R1–R15 每条求值规则至少 1 例（数值提升/拼接/短路/双空/比较/相等/??/三元/成员/作用域/内置函数） | §5 scratch `diff_vectors_ok` 26 条 + `diff_vectors_err` 4 条 = 30 条 [V]；正式移植时向量集由脚本从 16 个 `*.test.ts` 抽取扩充（WI17 衔接） |
| A-2 | INV-F3 短路：`&&`/`\|\|`/`??`/三元/lazy `IF` 各有「未选分支不求值」证据 | §5 测试 `short circuit` / `null undefined semantics` / `builtins incl lazy IF`（`IF(false, ghost, "lazy-ok")` 实测 ghost 未报错）[V] |
| A-3 | INV-F4 双轨：`null==undefined` 真、`0??"d"` 不穿透、非 optional null base 抛 `EUnpopulatedAccess`、消息面与 TS 逐字对齐 | §5 测试 `null undefined semantics` / `member access`（匹配 `EUnpopulatedAccess("name")`）[V]；正式移植错误消息常量与 `evaluator.ts`:70 逐字 diff |
| A-4 | INV-F5 五类错误可区分：解析/词法、`EUndefinedVar`、`EUnpopulatedAccess`、`EBadCallTarget`、`EBadOperand` 各 ≥1 例且可机械匹配 | §5 `diff_vectors_err` + `parse errors` 测试 [V] |
| A-5 | INV-F7 危险键：`__proto__`/`constructor`/`prototype` 在成员访问/对象键两处拦截有测试 | 正式移植 checklist（样例 `VObj` 无原型链，按 R11 差异登记降级为黑名单校验）；差分向量以 `obj.constructor` 类表达式对拍报错分类 |
| A-6 | 偏差裁决覆盖三类：数值表示（NaN 比对方式）/字符串语义（投影与码元）/错误分类（R12 通知 vs 抛错）各有一条已登记的裁决 | §4.2 三条裁决规则；R2（bigint）/R6（位运算）/R12（容错通道）为登记在案的差异项 |
| A-7 | 根工作区不回归 | `cd <worktree-root> && moon check --deny-warn`（2026-12-23 实跑：no work to do，0 告警）+ `moon test --target all`（wasm 32/32、wasm-gc 31/32+1 unsupported[WI9 已登记]、js 34/34、native 31/33+2 unsupported[已登记]）[V] |

### 原型归置裁决（双分支写死）

- **分支一（推荐）**：建议 roadmap M3/M6 增补「公式差分原型 WI」（`examples/prototypes/formula_differential/`，deps: WI11/WI16）：把 §5 scratch 升级为「向量抽取脚本 + flux 16 个测试文件全量向量集 + `Value` 全变体求值器」的可运行原型，产出机械抽取的 JSON 向量基线与 MoonBit 表驱动执行体，为 WI17 golden 基线合流提供已验证的向量格式与偏差裁决器。
- **分支二（若不增补）**：公式差分验证推迟至 **WI17 golden 基线合流**——WI17 的向量抽取脚本（D5 交付物）直接采用本 WI §4.2 的向量格式与三类偏差裁决规则，16 个 `*.test.ts` 的向量迁移即本方案的全量落地，本 WI 的 §5 scratch 保持为最小可运行验证；A-1 的「向量集 ≥30」门槛在 WI17 验收标准中复述为「全量迁移后逐规则覆盖核对」。两分支均已写死，无 as-needed 残留。

## 7. 风险与未决点

- **R-1 提升规则的长尾**：R 表 15 条之外仍有长尾（`SWITCH` 的配对分支语义、`ARRAY*` 系列的迭代器回调、模板插值 `template.ts` 的 `${}` 嵌套 brace 计数、`pipe-syntax.ts` 的顶层 `\|` 重写、字符串模板与 `CONCATENATE` 的 null→`''` 投影）。影响：全量移植时逐条回归。观察：WI17 抽取脚本按函数名清单逐内置函数对拍（33 个函数清单 = `builtins.ts` `registerFunction` 计数，脚本可机械复核）。[U]
- **R-2 位运算 32 位语义**：`| ^ & << >> >>>` 的 `Number→Int32` 截断与 `>>>` 无符号移位在 MoonBit 需手写（R6）。影响：条件渲染类表达式（位掩码）语义分叉。观察：R 表 A-1 向量补位运算组后实测。[U]
- **R-3 `UnpopulatedScopeAccessError` 消息契约**：TS 侧消息是跨包判别契约（`evaluator.ts`:61–67 注释「must stay verbatim」）；MoonBit 若改用结构化错误，上游（runtime 层捕获该错误类判定「scope 未发布」）的判别逻辑必须改为错误构造匹配而非消息字符串。影响：跨包契约面。观察：正式移植时在 flux-runtime 侧 grep `UnpopulatedScopeAccessError` 的捕获点逐一对账。[S]
- **R-4 缓存语义漂移**：C2 显式缓存键（source + epoch + 选项）替代 TS 的 WeakMap/snapshot identity（`formula-compiler.ts`:174–204），注册表突变 epoch 判定逻辑若不复刻，会命中 stale 编译产物。影响：注册表运行期变更后表达式结果过期。观察：差分向量补「注册表变更后同源重编译」组。[U]
- **R-5 MoonBit 工具链演进**：本次实测新增 6 条工具链事实（§5 末段）；`raise` 注解不支持 error union 这一条直接影响全管线错误类型设计（当前用宽化 `raise` 规避）。影响：§5 代码随版本维护。观察：每次 guide/工具链升级后重跑 scratch 四后端。[V]

## 8. 证据

语料根：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读取证；未引用任何 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/` 副本）。

1. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/lexer.ts` —— **第 132 行** `export function tokenizeFormula(source: string): FormulaToken[]`；第 18–34 行 `TWO_CHAR_OPERATORS`（12 项含 `=>`）/`THREE_CHAR_OPERATORS`（`=== !== >>>`）/`PUNCTUATION`/`KEYWORDS`（`true false null undefined instanceof and or`）；第 38–39 行标识符正则（`[$A-Za-z_\u0080-\uffff]` 起始）；第 57–79 行 `readString`（未闭合 `throw` 第 78 行）；第 81–115 行 `readNumber`（小数点后必须跟数字第 88 行、指数段第 95–107 行）；第 196 行非法字符 `throw` [V]
2. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/parser.ts` —— **第 592 行** `export function parseFormula(source: string): FormulaAstNode`；第 216–233 行 `parseConditional`（三元，consequent/alternate 走完整表达式层）；第 235–248 行 `parseNullCoalesce`（`??` 独立层）；第 250–299 行 `||/and 层 → 位运算层 → 相等层 → 比较层（含 instanceof）→ 移位层 → 加减层 → 乘除层`；第 302–316 行 `parseExponent`（`**` 右结合）；第 318–331 行一元 `! ~ - +`；第 333–410 行 postfix（`?.`/`.`/`[]`/调用，第 361 行 optional call 禁用）；第 428–482 行 primary（字面量/标识符/括号/数组/对象）；第 568–589 行 `parseBinaryChain`（左结合折叠）；第 22 行 `MAX_PARSER_DEPTH = 256` [V]
3. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluator.ts` —— **第 496 行** `export function evaluateAst(ast, options): unknown`；**第 278 行** `switch (node.type)` 求值分派调用点；第 292–301 行 `LogicalExpression` 短路（返回操作数值）；第 303–306 行 `??`；第 307–310 行三元；第 359–395 行 `evaluateIdentifier`（frame → namespaces → functions → `context.resolve` 第 386 行 → `onUndefinedVariable` 第 388–392 行）；第 397–437 行成员访问（null base optional 第 407–409 行、`UnpopulatedScopeAccessError` 抛点第 410 行、危险键拦截第 429–431 行）；第 468–490 行 `evaluateCall`（unshadowed builtin lazy 判定第 474–483 行）；第 98–224 行 `applyBinaryOperator`（串拼接第 116–118 行、数值分支第 127–136 行、比较第 137–200 行、位运算第 201–212 行、`instanceof` 禁用第 213–214 行、相等合并第 215–220 行）；第 79–96 行 `isLegalOperand`/`reportIllegalOperand`；第 68–73 行 `UnpopulatedScopeAccessError`（消息 verbatim 注释第 61–67 行）；第 10–16 行 `DANGEROUS_MEMBER_KEYS`；第 3 行 `import { customEquals, installBuiltins } from './builtins.js'`；第 9 行 `MAX_EVAL_DEPTH = 256` [V]
4. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/builtins.ts` —— 第 56 行 `installBuiltins`（内置函数表锚点，review 采纳）；`grep -c "registerFunction("` = 33（`IF`/`SWITCH` lazy 第 69–90 行，`SUM`/`AVG`/`COUNT` 第 92–99 行，`ARRAY*` 系列，字符串系列，`INT`/`MOD`/`ROUND`/`RAND`/`PI`/`FORMATNUMBER`，`t` 第 220–223 行）；第 60/61/67 行 `$Math`/`$JSON`/`$Date` 命名空间；第 18–40 行 `customEquals`；第 201–211 行 `FORMATNUMBER` 的 `toLocaleString('en-US')`（R 差异面）；第 12 行（`compile/` 目录下 `static-eval.ts`）`IMPURE_NAMESPACE_MEMBERS` 排除 `$Date.now/$Date.today/$Math.random` [V]
5. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/evaluate.ts` —— 第 56 行 `evaluateNode`（第二求值入口：`CompiledValueNode` 静态/表达式/模板/数组/对象五类节点图）；第 97 行 `node.compiled.exec(context, env)`（编译产物执行点）；第 92–109 行依赖收集（`finalize` 在抛错路径也保留，第 101–109 行注释）；第 112–129 行 `changed`/`reusedReference` 记忆化（`Object.is` 比对） [V]
6. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/compile/` —— `formula-compiler.ts`（第 135 行 `createFormulaCompiler`；第 153–228 行 LRU 1024 编译缓存 + 注册表 epoch；第 285–329 行 `compileExpression`：normalize → `rewriteFilterPipeSyntax` → `parseFormula` → `bindAst` → `emitSymbolDiagnostics` → `evaluateStaticAst` → `projectAstDependencyRoots`，exec 内第 310 行调 `evaluateAst`；第 330–428 行 `compileTemplate`）；`static-eval.ts` 第 14 行 `evaluateStaticAst`；`dependency-projection.ts` 第 25 行 `projectAstDependencyRoots`（静态依赖根投影，镜像运行期 recordPath）；`pipe-syntax.ts` `rewriteFilterPipeSyntax`（顶层 `\|` 管道重写）；`compile-node.ts`（值节点编译与编译错误降级 `static-node`）；`expression-compiler.ts` 第 18 行 `createExpressionCompiler`（compileValue/evaluateValue 门面）；`compile.ts` 第 1–2 行 re-export [V]
7. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/scope.ts` —— 第 9 行 `createEvalContext`（resolve/has/materialize，作用域变量解析入口）；第 33–66 行 `createScopeDependencyCollector`（`recordPath`/`recordWildcard`/`finalize`，`paths` 排序输出） [V]
8. `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/flux-formula/src/`（16 个 `*.test.ts`，`ls | wc -l` 核验；向量组织样例：`evaluator.test.ts` 第 27–45 行 `createContext(data)` 的 resolve/has/materialize 手写 context + 手工 AST 构造辅助 `literal/identifier/binary/member`；`evaluator-characterisation.test.ts` 特征化矩阵；`lexer.test.ts`/`parser.test.ts`/`builtins.test.ts`/`template-exec.test.ts`/`scope.test.ts`/`registry.test.ts` 等） [V]
9. 本仓库 scratch：`examples/prototypes/porting_verify/expression_compiler/`（2026-12-26 已迁移入库）（`expression_compiler.mbt`：13 变体 AST + 9 层 RD + 26+4 差分向量 + 11 内联测试；`moon check --deny-warn` exit 0；`moon test --target all` 四后端各 11/11 通过，2026-12-23 实跑）
10. 本仓库 guide：[../nop-platform/06-language-frontend.md](../nop-platform/06-language-frontend.md)（WI11 RD/enum AST/树遍历选型与工具链事实）、[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Value`/定点方案）、[../nop-platform/01-error-model.md](../nop-platform/01-error-model.md)（WI6 checked errors）、[../../02-language/errors-and-effects.md](../../02-language/errors-and-effects.md)（`raise`/catch 构造依据）；姊妹文档：[03-ts-types.md](03-ts-types.md)（INV-T5 `Value` 叶子对齐）、[02-state-model.md](02-state-model.md)；盘点：[00-inventory.md](00-inventory.md) D4
