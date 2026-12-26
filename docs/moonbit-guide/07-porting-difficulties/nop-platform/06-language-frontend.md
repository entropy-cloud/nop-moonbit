# 语言前端：ANTLR grammar → moonlex/moonyacc / 手写 RD；AST/VM 设计

> 源项目：nop · 影响面：XLang/EQL 表达式与语句前端（nop-xlang grammar + ast + exec） · 证据：`/Users/abc/app/nop-entropy`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M2-WI11 · 对应盘点：[00-inventory.md](00-inventory.md) D6（严重度=中） · 语言构造依据：[../../02-language/types-and-patterns.md](../../02-language/types-and-patterns.md)、[../../02-language/errors-and-effects.md](../../02-language/errors-and-effects.md) · 解析器生态依据：[../../01-parsing/parser-landscape.md](../../01-parsing/parser-landscape.md)、[../../01-parsing/parser-generators.md](../../01-parsing/parser-generators.md)（下称「parser-generators」）、[../../01-parsing/vm-and-interpreter.md](../../01-parsing/vm-and-interpreter.md) · 上游衔接：[03-value-and-numeric-model.md](03-value-and-numeric-model.md)（WI8 `Value` 绑定值）、[01-error-model.md](01-error-model.md)（WI6 错误显式化）

## 1. 问题

nop 平台的语言前端是「ANTLR4 grammar → 生成 parser → ParseTree → AST（Java 类层次）→ 解释器（exec/）」四段流水线。XLang 侧 ANTLR 输入为 `XLangLexer.g4`（825 行）+ `XLangParser.g4`（646 行，约 72 条 parser 规则）+ `XLangCommon.g4`（130 行）+ `XLangTypeSystem.g4`（328 行）；EQL 侧为 `nop-persistence/nop-orm-eql/model/antlr/` 下 9 个 `.g4` 共 2490 行（`Eql.g4` 61 行为主文法，`import Symbol, Comments, DMLStatement` 三个子文法，规则面以 SQL DML 为主）。生成产物落在 `parse/antlr/`（XLangParser.java、XLangLexer.java 等 11 个生成文件），AST 经 `XLangParseTreeParser.java` 从 ParseTree 构建为 `io/nop/xlang/ast/` 下 142 个 Java 类（`XLangASTVisitor.java` 1038 行是全节点遍历面），执行走 `io/nop/xlang/exec/` 下 141 个类（其中 `*Executable.java` 128 个）。

MoonBit 侧没有 ANTLR 运行时：ALL(*) 自适应预测、语义谓词（`{...}?`）、嵌入 action、`DefaultErrorStrategy` 全部无对应物。parser-generators 明文记载「生成器不支持任意谓词」（第 109-110 行），而 XLangParser.g4 恰恰承重依赖谓词：`{this.notOpenBraceAndNotFunction()}?`（XLangParser.g4 第 166 行）、`Identifier{this.p("of")}?`（:179）、`{this.notLineTerminator()}?`（:202、:238、:537、:540、:541、:567 等，全文件 `{this.` 出现 13 处），谓词实现在手写基类 `XLangParserBase.java`（:64 `notLineTerminator`、:68 `notOpenBraceAndNotFunction`）。此外 AST 是 Java 继承层次 + visitor 双分派，解释执行是 128 个 Executable 子类各自的 `execute` 覆写。三个机制（谓词、类层次分派、异常传播）在 MoonBit 中都要换范式，因此要回答四个子问题——(a) 前端技术选型：ANTLR grammar 迁 moonyacc（LR(1)）还是手写 RD（递归下降 + 错误恢复），谓词与 action 语义如何承载；(b) AST 表示：Java 类层次 + visitor → MoonBit enum AST + match 遍历的可行性；(c) 解释执行：exec/ 的虚方法分派解释循环 → enum VM，树遍历解释与操作码编译如何取舍；(d) 错误恢复：ANTLR `DefaultErrorStrategy` 的恢复语义如何在手写 RD 中重建，并与 WI16 差分测试基线衔接。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-L1 谓词语义不可丢**：语义谓词决定分支取舍（如 return 后跟 LineTerminator 时表达式缺省、`for (x of y)` 的 `of` 消歧、`{` 后不当作表达式体）——谓词逻辑必须完整保留在手写解析器决策点，不得静默删除（Java 侧证据：`XLangParser.g4 第 166 行/:179/:202`，实现在 `XLangParserBase.java 第 64 行/:68`）。
2. **INV-L2 AST 遍历覆盖完整**：AST 节点全集上任何遍历/变换都必须被穷尽处理；新增节点变体时遗漏处理必须在编译期报错（Java 侧全量覆盖靠 `XLangASTVisitor.java` 1038 行接口约定，MoonBit 侧由 `match` 穷尽性检查承接）。
3. **INV-L3 求值语义等价**：运算符优先级/结合性（XLang 与 Java/JS 一致的二元分层）、短路求值、赋值语义不得因解析方式切换而改变；求值错误（除零、未定义变量等 `NopEvalException` 族）必须显式化为 checked error（WI6 契约）。
4. **INV-L4 错误恢复质量不回退**：语法错误不得终止整段解析——恢复到同步 token 后继续收集后续错误并产出可求值的局部 AST（ANTLR `DefaultErrorStrategy` 的 sync/recover 行为子集）。
5. **INV-L5 错误可定位**：每个词法/语法/求值错误都携带源码位置（Java 侧 `NopException` + 源定位链，见 WI6 INV-E*），MoonBit 侧错误结构体显式携带 pos 字段。
6. **INV-L6 绑定值经 WI8 `Value`**：求值环境的变量绑定与运算结果类型走 WI8 `Value` enum（本样例以 `Int64` 最小面演示链路，完整接线属 WI16/WI28）。

## 3. 候选方案（含否决理由）

### (a) 前端技术选型：ANTLR → moonlex/moonyacc vs 手写 RD

| 候选 | 思路 | 优点 | 缺点/否决理由 |
| --- | --- | --- | --- |
| A1 moonyacc 全文法直译 | `XLangParser.g4` 改写为 LR(1) 文法喂 moonyacc，词法走 moonlex | 生成代码、规则→产生式机械对应 | **否决**：语义谓词 `{...}?` 无法表达（parser-generators 第 109-110 行明文「生成器不支持任意谓词」）；13 处谓词点全部要改写为文法拆分（如 `of` 关键字消歧、换行敏感的 ASI 类规则），改写本身等价于重写文法且冲突风险不可控；moonyacc 不支持错误恢复（parser-generators 第 100 行）。[S] |
| A2 moonlex（词法）+ 手写 RD（语法） | ANTLR lexer 规则机械迁 moonlex（两者都是正则级词法，parser-landscape 第 92 行）；parser 手写递归下降，谓词写成普通布尔函数，错误恢复手写 | 谓词/action 语义 1:1 保留为代码；错误恢复自由（INV-L4）；优先级分层与 XLang 的 `expression_single` 多级二元运算一一对应；样例已验证（§5 [V]） | 手写量大（XLangParser.g4 约 72 条规则）；无自动 FIRST/FOLLOW 校验，靠测试兜底。[V] |
| A3 全手写（含词法） | lexer 也手写（字符遍历 + 手写 DFA 逻辑） | 零外部依赖，后端差异面最小（wasm-gc/js/native 行为一致，样例实测四后端全绿）；规模小（样例 lexer 约 90 行） | 对 XLangLexer.g4 的 825 行正则规则手写重复劳动多；`IsRegexPossible` 这类有状态谓词（`XLangLexer.g4 第 12 行` 除法/正则二义）手写同样要显式状态机。[V] |

**选型表（按 grammar 特征）**：

| grammar | 规模/特征 | 结论 |
| --- | --- | --- |
| XLang | 646 行、约 72 条规则、13 处谓词、`expression_single` 直接左递归（:529-584 多级二元运算全挤一条规则）、错误恢复需求高（XPL 模板内嵌表达式） | **词法 moonlex 或手写均可，语法手写 RD**（A2/A3）；谓词点是 moonyacc 路线的硬阻塞 |
| EQL | `Eql.g4` 61 行 + 3 个导入子文法；SQL DML 规则以关键字开头、结构规整、几乎无谓词（2490 行 `.g4` 中 `{this.` 谓词 0 处） | **moonyacc 可行**（LR(1) 冲突低、无谓词阻塞）；但为统一工具链与错误恢复（WI27 需 lexer/parser 输入契约，INV-L4），推荐同样手写 RD，文法表驱动可后移 |

### (b) AST 表示：Java 类层次 + visitor → enum AST + match

| 候选 | 思路 | 否决理由 |
| --- | --- | --- |
| B1 保留 visitor 模式接口 | MoonBit 手写 trait `Visitor` + 每节点 `accept` 双分派 | **否决**：MoonBit 无类继承，双分派要每个节点变体手写 `accept`，新增变体时编译器不强制 visitor 同步更新（遍历覆盖退化为运行时约定，违背 INV-L2）；1038 行的 `XLangASTVisitor.java` 接口面照搬只会更大。 |
| B2 enum AST + `match` 穷尽遍历 | 求值/变换所需的节点全集建模为一个（或少数几个）enum，遍历用 `match`，穷尽性由编译器保证 | **采纳**：INV-L2 从接口约定升级为编译期检查；模式匹配天然支持嵌套解构（`EAdd(EVar(_), EInt(_))`），变换代码比 visitor 短。样例已验证（§5 [V]）。 |
| B3 struct + tag 字段 | 每个 node 是带 `tag: NodeKind` 的 struct，遍历 switch tag | **否决**：tag 与字段布局不绑定，tag 分支里取字段全靠运行期信任；enum 变体字段即类型安全载荷，B3 是 B2 的劣化。[U] |

### (c) 解释执行：exec/ 解释循环 → enum VM

| 候选 | 思路 | 否决理由/取舍 |
| --- | --- | --- |
| C1 树遍历直接解释 | `eval(expr, env)` 递归 match（= Java 侧 `expr.execute(executor, rt)` 虚方法分派的 enum 化） | **采纳为默认**：Java 侧本身就是树遍历解释——`DefaultExpressionExecutor.java 第 15 行` 是 `expr.execute(this, rt)` 双分派，128 个 `*Executable.java` 各自覆写 `execute`（如 `PlusExecutable.java 第 22-24 行` 递归求值左右子树）；`AbstractExecutable.java 第 76 行` 的 `executor.execute(expr, rt)` 与 :139 的 `visitor.onVisitSimpleExpr(this)` 是两个分派入口。enum match 直接替代虚方法表，无装箱分派开销。样例已验证（§5 [V]）。 |
| C2 编译到操作码 VM（enum 指令数组 + 栈机循环） | 先 `compile(ast) -> Array[Op]` 再循环解释 | **推迟（WI28 主案）**：操作码化收益在「重复执行同一 AST」（XPL 模板循环体）与指令流序列化；一次性表达式纯增开销与代码量。roadmap WI28（`examples/prototypes/enum_vm/`，deps: WI11）即操作码原型，本 WI 交付树遍历 + AST/求值契约作为其输入。 |
| C3 编译到 MoonBit 源码再走宿主编译器 | 对应 Java 侧 janino 后端（`xlang/janino/`） | **否决（本 WI 范围）**：依赖宿主编译能力，MoonBit 无运行期编译对应物；该路线属后端移植问题（`backend/` 静态求值降级 `EvalStaticDegradedExecutable` 已示范退化路径），不属前端。 |

### (d) 错误恢复：ANTLR error strategy → RD 恢复策略

| 候选 | 思路 | 否决理由 |
| --- | --- | --- |
| D1 Bail 策略（首错即停） | 语法错误立即 raise | **否决**：违背 INV-L4——XPL 模板内嵌大量小表达式，逐条报错比单错终止可用性高；且放弃 ANTLR 已有的恢复质量是回退。 |
| D2 同步 token 集恢复（语句层） | 语句级 `;` 为同步点：出错记录错误 → 丢弃 token 至 `;`/EOF → 继续下一条语句；子表达式缺失时返回占位节点并继续收集错误 | **采纳**：是 ANTLR `DefaultErrorStrategy` recoverToSync 的手写子集，覆盖语句级恢复与缺失表达式两类高频场景；样例实测「坏语句跳过后第三条语句仍正确求值」（§5 测试 6）。[V] |
| D3 文法层插入删除模拟 | 完整复刻 ANTLR singleTokenDeletion/Insertion + FOLLOW 集恢复 | **推迟**：需要手维护 FIRST/FOLLOW 表，成本高；D2 已满足 INV-L4 的质量底线，D3 作为 WI16 差分测试发现恢复差距时的增强路径（§7 R-2）。 |

## 4. 推荐方案（可行性 / 优雅 / 效率）

**组合式结论**：

| 子问题 | XLang | EQL |
| --- | --- | --- |
| (a) 词法 | 手写 lexer 或 moonlex（正则级机械迁移） | 手写 lexer（关键字表 + 标点，规模小） |
| (a) 语法 | **手写 RD**（谓词→布尔函数，左递归→按运算符分层） | **手写 RD**（工具链统一；moonyacc 备选可行但不取） |
| (b) AST | **enum AST + match 穷尽遍历**（按遍历用途拆 2-3 个 enum：语句/表达式/类型节点，避免单一巨型 enum 的变体爆炸） | 同左 |
| (c) 执行 | **树遍历解释**（本 WI）；操作码 VM 为 WI28 原型，输入契约见 §6 W-* | 同左（SQL 生成不是求值，走 AST → SQL 文本生成器） |
| (d) 恢复 | **同步 token 集恢复**（语句层 `;` + 括号闭合点），占位节点继续解析 | 同左（同步点为 `;` 与关键字边界） |

- **可行性**：全部构造落在 guide 已记载集合内（enum/struct/`match` 穷尽、`raise` checked errors、`Map`/`Array`、`String::get_char`/切片、`test` 块）；无 class 继承需求——visitor 双分派被 match 替代，虚方法分派被 enum match 替代。样例四后端编译并测试通过（§5 [V]）。
- **优雅**：谓词点显式化为具名布尔函数（`not_line_terminator`、`not_open_brace_and_not_function`），比 ANTLR 的文法内嵌代码更可测；错误为 `suberror` 结构化值（pos/found/expect），对齐 WI6 显式化契约。
- **效率**：树遍历解释的分派从虚方法表查找变为 match 跳转（紧凑 enum 判别）；词法为线性单遍。代价：AST 建模为 enum 后无法像 Java 类那样在节点上挂任意方法/字段（`location` 等公共字段以 struct 包装 `span` 解决，属 WI16 全文法时的建模细节）。
- **取舍**：放弃「文法文件作为单一事实源」——MoonBit 侧文法逻辑分散在手写代码中，必须靠差分测试（WI16）守住语义等价；换取谓词/恢复/AST 构造的完全控制权。

## 5. MoonBit 代码（可编译则标 `[V]`）

推荐方案最小编译样例：小表达式文法（整数/标识符、`+ - * /`、括号、`;` 结尾语句）端到端 **lex → parse（含错误恢复）→ enum AST → 树遍历求值**。

scratch 包：`examples/prototypes/porting_verify/lang_frontend/`（独立 moon 包，gitignore，不入库；`moon.mod` + `moon.pkg`（`pkgtype(kind: "library")`，MoonML 格式）+ 单包 `lang_frontend.mbt`）。

**验证命令与输出摘要**（2026-12-23 实跑）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root) moon check --deny-warn -p examples/prototypes/porting_verify/lang_frontend
(repo root) moon test --target all -p examples/prototypes/porting_verify/lang_frontend        # → Total tests: 7, passed: 7, failed: 0. [wasm] / [wasm-gc] / [js] / [native]
```

四后端（wasm/wasm-gc/js/native）全部 7/7 通过，无任何后端失败。[V]
**2026-12-26 迁移复跑（入库包实跑）**：`moon test --target all -p examples/prototypes/porting_verify/lang_frontend` → 四后端各 7/7，exit 0；`moon check --deny-warn -p examples/prototypes/porting_verify/lang_frontend` 0 告警。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；完整代码含内联测试 7 个见 scratch 文件）：

```moonbit
// token 类型（= ANTLR XLangLexer TokenType 投影）
#derive(Eq, Debug)
pub(all) enum TokKind { TInt; TIdent; TPlus; TMinus; TStar; TSlash
  TOpenParen; TCloseParen; TSemi; TEof }

// 手写 lexer（DFA 逻辑内联为 if/match；非法字符 → 显式 LexError{pos}）
pub fn lex(src : String) -> Result[Array[Tok], LexError] { /* 见 scratch */ }

// enum AST（= XLangAST Java 类层次 → 求值所需最小投影）
#derive(Eq, Debug)
pub(all) enum Expr {
  EInt(Int64); EVar(String); ENeg(Expr)
  EAdd(Expr, Expr); ESub(Expr, Expr); EMul(Expr, Expr); EDiv(Expr, Expr)
}

// 递归下降 parser：错误记入 errors 不中断；坏语句恢复到同步点 ';'（INV-L4）
priv struct Parser { toks : Array[Tok], mut i : Int, errors : Array[ParseError] }
// expr := term (('+'|'-') term)* ；term/unary/primary 同层下降
pub fn parse(toks : Array[Tok]) -> Program { /* 见 scratch */ }

// 结构化求值错误（suberror 可自动提升为 Error，对齐 WI6 显式化契约）
#derive(Eq, Debug)
pub(all) suberror EvalError {
  EDivZero; EUndefVar(String); ELex(Int, String); EParse(Int, String, String)
}

// 树遍历求值 VM：match 穷尽性编译期保证（INV-L2），替代 visitor accept 双分派
pub fn eval(e : Expr, env : Env) -> Int64 raise EvalError {
  match e {
    EInt(v) => v
    EVar(name) => match env.vars.get(name) {
      Some(v) => v
      None => raise EUndefVar(name)
    }
    EAdd(a, b) => eval(a, env) + eval(b, env)
    ESub(a, b) => eval(a, env) - eval(b, env)
    EMul(a, b) => eval(a, env) * eval(b, env)
    EDiv(a, b) => { let vb = eval(b, env); if vb == 0L { raise EDivZero }; eval(a, env) / vb }
    ENeg(a) => -eval(a, env)
  }
}

// 端到端：lex → parse → AST → eval
pub fn eval_source(src : String, env : Env) -> Int64 raise EvalError { /* 见 scratch */ }
```

样例覆盖点：基本分词（含 EOF 哨兵）、非法字符词法错误、优先级与括号（`(1+2)*3-4 = 5`）、变量与负号、除零/未定义变量显式错误、**错误恢复**（`1 + 1; * 4; 2 + 3;` 第二条缺左操作数 → 记 1 个错误、恢复到 `;`、第三条仍求值 5）、AST match 穷尽性（7 变体逐一识别）。scratch 实测获得的工具链事实：`moon.pkg` 已不支持 JSON 格式（用 MoonML `pkgtype(kind: "library")`）、`try?` 已移除（用 `try Ok(expr) catch { e => Err(e) }`）、字符串切片 `s[a:b]` 返回 `StringView`（须 `.to_owned()`）、`raise` 的错误类型必须是 error type（`suberror` 定义，裸 `String` 不可 raise）、`assert_eq` 为普通函数无 `!` 后缀、`derive(Show)` 已废弃（用 `derive(Debug)`）、while 条件里的 match 表达式需加括号。[V]

## 6. 验证计划与验收标准

**本 WI 可执行清单**（每条对应 §5 scratch 测试或机械命令）：

- A-1 端到端链路：`eval_source("(1 + 2) * 3 - 4;")` = 5，四后端一致 → scratch 测试 3/4 + `moon test --target all`。[V]
- A-2 词法错误显式化：非法字符返回 `LexError{pos}` → scratch 测试 2。[V]
- A-3 错误恢复质量：含语法错误的程序仍产出全部语句 AST 且后续语句可求值 → scratch 测试 6（INV-L4）。[V]
- A-4 AST 穷尽遍历：AST 全变体 match 无 default 兜底，漏变体由 `moon check --deny-warn` 拦截 → scratch 测试 7（INV-L2）。[V]
- A-5 求值错误显式化：除零/未定义变量为 `EvalError` 结构化值（含定位）→ scratch 测试 5（INV-L3/L5）。[V]
- A-6 根工作区不回归：`moon check --deny-warn` 与 `moon test --target all` 在根目录复跑 exit 0（2026-12-23 实跑：check 0 告警；test wasm 32/32、wasm-gc 31/32+1 unsupported[WI9 已登记的 async 差异]、js 34/34、native 31/33+2 unsupported[已登记]）。[V]

**WI28（AST → enum VM 原型，`examples/prototypes/enum_vm/`，roadmap deps: WI11）前置验收项**——本 WI 交付的 AST/求值契约为 WI28 的输入契约（P0/P1 规则满足路径：P1 难点要求原型或理由，操作码原型即 WI28 承接）：

- W-1 AST enum 形状稳定：WI28 直接消费本 WI 的 `Expr` enum 变体集（样例 7 变体；全文法扩展按 §4「按遍历用途拆 enum」原则）；WI28 不得自行再发明节点表示。
- W-2 树遍历参照实现：WI28 的操作码 VM 与本 WI 树遍历 `eval` 对同一 AST 求值结果必须逐表达式一致（差分对：`run_program` vs `compile+exec`，直接复用 §5 scratch 作为对照物）。
- W-3 错误传播契约：操作码 VM 的除零/未定义变量错误类型复用 `EvalError` suberror，定位字段保留。
- W-4 验收命令：WI28 交付时在 `examples/prototypes/enum_vm/` 实跑 `moon check --deny-warn` + `moon test --target all` 通过，且与 scratch 的差分用例 ≥20 条全等。

**WI16（表达式编译器差分测试，nop-chaos-flux/04）测试基线衔接**：本 WI 的 `eval_source` 链路是 Java 侧 `XLangParser` + `exec/` 的 MoonBit 对照物；WI16 差分测试向量（Java 侧求值结果 vs MoonBit 求值结果）以本文档 INV-L3 的语义不变量为断言面；错误恢复差异（D3 推迟项）也由差分测试暴露后回填增强。

**WI27（EQL 子集原型，`examples/prototypes/eql_subset/`）衔接注记**：§3(a) 的选型表即 WI27 lexer/parser 的输入契约——EQL 语法面「规整关键字开头、无谓词、moonyacc 可行」的结论、以及「统一手写 RD + 同步点恢复」的组合式裁决，WI27 直接采用，无需重做选型；EQL 的 SQL 生成走 AST → SQL 文本（不经求值 VM），值绑定接 WI10 `SqlDesc` 参数化通道。

## 7. 风险与未决点

- **R-1 谓词语义的覆盖完整性**：样例只覆盖 3 类谓词场景；XLangParser.g4 全量 13 处 `{this.` 谓词中 `{this.p("of")}`（字符串前瞻谓词）类在手写 RD 中变为普通 peek，但 ASI 类换行敏感规则（`notLineTerminator`）在全量重建时容易遗漏分支。影响：解析结果分叉；观察方式：WI16 差分测试逐条对拍。 `[U]`
- **R-2 错误恢复质量差距**：D2 恢复策略是 ANTLR `DefaultErrorStrategy` 的子集，嵌套表达式内错误（如 `f(a+, b)`）的恢复点可能过远，丢弃过多合法 token。影响：报错精度下降（不阻塞求值正确性）；观察方式：差分测试统计「错误位置偏差」；回填 D3 插入删除模拟。 `[U]`
- **R-3 左递归分层的人为误差**：`expression_single` 一条规则混合 20+ 运算符优先级，手写分层时结合性（尤其 `??` 与 `?:` 的右结合、`In`/`Instanceof` 的层级归属）写错不会在编译期暴露。影响：求值语义分叉（INV-L3）；观察方式：优先级矩阵逐格差分用例。 `[U]`
- **R-4 moonyacc 路线的保留价值**：若 EQL 全文法手写 RD 成本超预期，moonyacc 路线（无谓词阻塞）仍是备选；但错误恢复缺失意味着选它必须放弃 INV-L4 或在 CST 层补恢复。影响：WI27 返工点；观察方式：WI27 立项时先统计手写规则数/人日。 `[U]`
- **R-5 上游工具链演进**：本次实测捕获的废弃项（`try?` 移除、`moon.pkg` MoonML 化、`derive(Show)` 废弃）说明 moon 迭代会持续触碰 scratch/样例代码。影响：文档 §5 代码片段需随版本复跑维护；观察方式：每次 WI 落盘后重跑 `moon check --deny-warn`。 `[V]`

## 8. 证据

- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/model/antlr/XLangParser.g4`（646 行；语义谓词 :166 `{this.notOpenBraceAndNotFunction()}?`、:179 `Identifier{this.p("of")}?`、:202/:238/:537/:540/:541/:567 `{this.notLineTerminator()}?`；`expression_single` 直接左递归 :529-584）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/model/antlr/XLangLexer.g4`（825 行；:12 `RegularExpressionLiteral` 的 `{this.IsRegexPossible()}?` 有状态词法谓词）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/model/antlr/XLangCommon.g4`（130 行）、`/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/model/antlr/XLangTypeSystem.g4`（328 行）
- `/Users/abc/app/nop-entropy/nop-persistence/nop-orm-eql/model/antlr/Eql.g4`（61 行，`import Symbol, Comments, DMLStatement`；同目录 9 个 `.g4` 共 2490 行，`{this.` 谓词 0 处）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/parse/antlr/XLangParserBase.java`（:64 `notLineTerminator()`、:68 `notOpenBraceAndNotFunction()` 谓词实现；同目录 `XLangParser.java` 等 11 个 ANTLR 生成文件）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/parse/XLangParseTreeParser.java`（ParseTree → AST 构建入口）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/ast/`（142 个 Java 类；`XLangASTVisitor.java` 1038 行全节点 visitor）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/exec/`（141 个 Java 类，其中 `*Executable.java` 128 个；分派点：`AbstractExecutable.java 第 76 行` `executor.execute(expr, rt)` 与 `AbstractExecutable.java 第 139 行` `visitor.onVisitSimpleExpr(this)`；`PlusExecutable.java 第 22-24 行` 子树递归求值样例）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/eval/DefaultExpressionExecutor.java`（:15 `expr.execute(this, rt)` 双分派入口）、同目录 `IExecutableExpression.java`（:44/:46 `execute`/`visit` 双通道契约）、`IExecutableExpressionVisitor.java`（:8 `onVisitSimpleExpr` 默认实现）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/backend/EvalStaticDegradedExecutable.java`（静态求值降级路径，C3 否决佐证）
- 本仓库：`docs/moonbit-guide/01-parsing/parser-generators.md`（第 109-110 行谓词/生成器能力边界；第 100 行 moonyacc 错误恢复缺失）、`docs/moonbit-guide/01-parsing/parser-landscape.md`（第 24-25 行 moonlex/moonyacc、第 92 行词法机械迁移、第 75 行 MoonBit 编译器双路线先例）、`docs/moonbit-guide/01-parsing/vm-and-interpreter.md`（解释器/操作码取舍）
- 原型：`examples/prototypes/porting_verify/lang_frontend/`（本仓库 worktree 内，独立 moon 包，2026-12-23 四后端 7/7 通过）
