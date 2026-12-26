# XLang 移植到 MoonBit：分层分析与方案

> 何时读我：当你要把 `nop-xlang`（Java）或 `flux-xlang-*`（TS）的表达式/DSL 能力搬到 MoonBit，或在 MoonBit 里实现 nop 平台的 XPL/XLang 语义时。
> 证据：`nop-entropy/nop-kernel/nop-xlang` 源码实测（文件数/行数，2026-12-22）+ MoonBit 工具链 `moonc v1.0.0-rc2`。标记：`[S]` 源码/文档，`[V]` 本仓库实测，`[U]` 未验证。

## 1. XLang 的架构（从源码读出来的）

```
源文本
  │  ANTLR4（model/antlr/XLang{Lexer,Parser,Common,TypeSystem}.g4，共 1,929 行）
  ▼
ParseTree
  │  XLangASTBuildVisitor / _XLangASTBuildVisitor（parse/ 21.4k 行里含生成的 parser）
  ▼
AST（io.nop.xlang.ast，142 个直接节点 + 117 个 _gen 基类，共 32k 行）
  │  compile/：LexicalScopeAnalysis → TypeInferenceProcessor → ControlFlowGraphBuilder
  │            → ExpressionOptimizer → BuildExecutableProcessor（6.3k 行）
  ▼
Executable 树（io.nop.xlang.exec，141 个类，11.7k 行；AbstractExecutable implements IExecutableExpression）
  │  IExpressionExecutor 解释执行（EvalRuntime + 作用域 + 反射 BeanTool）
  ▼
值（Object）
```

配套：
- `xdef/`（11.6k 行）+ `xmeta/`（10k）：XML/JSON DSL 的元模型与校验，`delta/` 用它做“原型 + 覆盖”合并。
- `xpl/`（9.4k）：XPL 模板语言（`<c:if>` 之类），`expr/`（3k）+ `xpath/`（1.8k）：表达式与路径。
- 错误：`NopException` + `ErrorCode`（运行期异常），与 MoonBit 的 checked error 模型不同。

## 2. 子包规模与移植难度

| 子包 | 文件 | Java 行 | 难度 | 说明 |
| --- | --- | --- | --- | --- |
| `ast/` | 268 | 32,014 | 中 | 大量节点类，主要是数据；适合 enum + struct |
| `parse/` | 13 | 21,408 | 高 | ANTLR 生成代码占大头；文法本身 1,929 行 |
| `exec/` | 141 | 11,650 | 中 | 类层次清晰，适合 enum + match |
| `xdef/` | 62 | 11,570 | 中 | 元模型/校验，可与 xmeta 合并 |
| `xmeta/` | 71 | 9,971 | 中 | 元模型 |
| `xpl/` | 84 | 9,351 | 中 | 模板语言，依赖 parse/exec |
| `compile/` | 12 | 6,290 | 中 | 类型推断/CFG/优化，纯算法 |
| `xdsl/` | 39 | 4,952 | 低-中 | DSL 加载/序列化 |
| `expr/` | 20 | 3,057 | 低 | 表达式工具 |
| `xpath/` | 41 | 1,773 | 低 | 路径求值 |
| `delta/` | 8 | 1,192 | 低 | 结构合并，纯算法 |
| `scope/` | 3 | 1,081 | 低 | 词法作用域 |
| 其余（api/backend/functions/janino/…） | ~50 | ~5,000 | 低 | 外围 |

## 3. 分层移植方案

顺序的原则：**先搬不依赖解析器的纯算法，再搬数据模型，再搬 VM，最后搬解析器和元模型。**

### L0 纯算法层（最先做）

`delta/` → `scope/` → `xpath/` → `expr/`。

- `delta/DeltaMerger.merge(XNode xa, XNode xb, IXDefNode defNode, boolean forPrototype)`：按 `XDslKeys` 与 `XDefOverride` 规则合并两个 XML 节点树。这是纯树的递归算法，不依赖求值器。
- MoonBit 落点：一个 `XNode`/`XDefNode` 数据结构 + 纯函数 `merge`，测试用 nop 的既有用例做 golden 对照。

### L1 AST 数据模型

Java 用类层次（`Expression` → `BinaryExpression` → …）。MoonBit 不要照搬继承，改成：

```moonbit
///|
#derive(Debug)
pub(all) enum Expr {
  Literal(Value)
  Identifier(Ident)
  Binary(op~ : BinaryOp, left~ : Expr, right~ : Expr)
  Call(callee~ : Expr, args~ : Array[Expr])
  If(cond~ : Expr, then_~ : Expr, else_~ : Expr?)
}
```

规则：
- Java 的 `abstract class` + `instanceof` → MoonBit `enum` + `match`（穷尽性由编译器保证）。
- Java 的公共字段 → struct 字段；`label~` 用于构造器标签参数。
- 节点上的 `SourceLocation` 用 `loc~ : SourceLocation?` 可选字段保留。
- `_gen` 基类里的通用逻辑（accept/visit）→ 在 enum 上写一个 `fn Expr::walk(self, f)` 或用 trait。

### L2 Executable VM

`exec/` 的类层次（`AbstractExecutable` → `BinaryExecutable`、`IfExecutable`、`CallExecutable`…）→：

```moonbit
///|
pub(all) enum Executable {
  Const(Value)
  LoadSlot(Int)
  Binary(BinaryOp, Executable, Executable)
  JumpIfFalse(Executable, Int)
  Call(Executable, Array[Executable])
}
```

- 解释器是一个 `fn exec(env : EvalEnv, code : Executable) -> Value raise EvalError` 的 match 循环。
- Java 的 `EvalRuntime`（栈 + 作用域 + 上下文）→ struct；`SourceLocation` 只在错误里保留。
- Java 的回调/反射（`BeanTool`、`IBeanModel`）是最大障碍：MoonBit 没有运行期反射，必须换成显式 trait（例如 `trait Bean { get_field(Self, String) -> Value raise; set_field(...) }`）或生成代码。

### L3 编译管线

`LexicalScopeAnalysis`、`TypeInferenceProcessor`、`ControlFlowGraphBuilder`、`ExpressionOptimizer`、`BuildExecutableProcessor` 都是 AST → AST / AST → IR 的纯变换：

- 每个 pass 写成 `fn pass(ast : Expr) -> Expr`（或返回诊断数组），用 struct 保存上下文。
- 类型推断的结果用 enum `Type` + `Map[Int, Type]` 保存；`UnionTypeNarrower` 对应模式匹配后的类型收窄。
- 优化器可以在 MoonBit 里用同一套 AST 重写，测试对比优化前后的可观察行为。

### L4 解析层

ANTLR 文法 1,929 行。两条路：

1. **moonyacc（LR(1)）**：如果文法接近 LR(1)，把 `.g4` 的规则翻译成 `.mbty`，语义动作直接建 AST。
2. **手写递归下降**：如果文法是 ALL(*) 且冲突多，用手写 RD（参考 `official/parser/handrolled_parser` 的错误恢复）。

MoonBit 侧参考实现：
- 词法：`lexscan`/`lexmatch` 正则字面量（`official/core/json/lex_main.mbt`）或 `moonlex`。
- 解析：`official/parser`（手写 LL(k) + moonyacc LR(1) 并存）。
- CST/错误恢复：`seam` + `loom`（见 [parser-landscape](parser-landscape.md)）。

### L5 元模型

`xdef` + `xmeta`：XML/JSON DSL 的 schema、校验、合并规则。MoonBit 侧建议先做一个最小 `XDefNode`（结构体 + 子节点 Map + 属性类型），只覆盖 delta 需要的部分，不要一次搬完 21k 行。

## 4. 关键设计决策

| 决策 | 建议 | 理由 |
| --- | --- | --- |
| AST 用 enum 还是类层次 | enum + struct payload | MoonBit 无继承；match 穷尽 |
| Executable 用 enum 还是 trait object | enum | 需要按指令分派，enum 最快 |
| 错误类型 | `suberror XLangError { ... }` + `raise` | checked error，调用方必须处理 |
| 反射（BeanTool） | trait + 显式实现/代码生成 | 无运行期反射 |
| 作用域 | `Map[String, Value]` + 父指针 | 与 Java 语义一致 |
| 值类型 | `enum Value { Null; Bool(Bool); Int(Int64); Double(Double); Str(String); Json(Json) ... }` | 统一动态值，注意 BigDecimal → BigInt/Decimal 包 |
| 解析器 | 先手写 RD，后评估 moonyacc | ALL(*) 文法转 LR 成本高 |
| 测试 | `nop-xlang-java-e2e` 的脚本 + golden 输出 | 行为对照 |

## 5. 里程碑建议（对应 roadmap）

| 阶段 | 内容 | 验收 |
| --- | --- | --- |
| 1 | L0 delta + scope + xpath + expr | MoonBit 测试 + nop golden 用例 |
| 2 | L1 AST 子集 + L2 VM | 表达式求值结果与 Java 版一致 |
| 3 | L3 作用域/类型推断/CFG | 同输入 AST 的诊断与优化结果一致 |
| 4 | L4 解析器 | 解析 nop 的 XLang 脚本样例，AST 与 Java 版等价 |
| 5 | L5 xdef/xmeta 最小集 + xpl | delta 合并与模板渲染端到端 |

## 6. 风险

1. **反射**：Java `exec` 大量依赖 `BeanTool`/`IBeanModel`，MoonBit 没有运行期反射，需要显式 trait 或生成代码，工作量可能被低估。
2. **动态值模型**：Java `Object` + 自动装箱/`BigDecimal`，MoonBit 需要设计一个统一的 `Value` enum；数值精度（decimal）要选好表示。
2. **文法**：ANTLR ALL(*) 可能有 LR 冲突，转 moonyacc 不是机械翻译。
3. **错误语义**：Java `NopException` 可能在任何地方抛出并带上下文，MoonBit 的 `raise` 需要显式声明，调用链上的传播要重新设计。
4. **规模**：145k 行不能一次搬，必须按上表切片，每片独立验收。

## 7. 证据索引

| 主题 | 路径 |
| --- | --- |
| ANTLR 文法 | `~/app/nop-entropy/nop-kernel/nop-xlang/model/antlr/*.g4` |
| AST | `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/ast/`、`~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/ast/_gen/` |
| 编译管线 | `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/compile/` |
| Executable VM | `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/exec/`（含 `AbstractExecutable.java`） |
| Delta 合并 | `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/delta/` |
| 作用域 | `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/scope/` |
| MoonBit 解析器参考 | `~/ai/moonbit/official/parser/README.md`、`~/ai/moonbit/official/core/json/` |
| MoonBit 语言规则 | `docs/architecture/moonbit-dev-guide.md`（G1–G30） |
