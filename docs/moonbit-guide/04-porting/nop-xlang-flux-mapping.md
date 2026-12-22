# nop-xlang ↔ nop-chaos-flux 对照与共享 kernel 设计

> 何时读我：要在 MoonBit 里同时服务 nop 平台与 nop-chaos-flux、决定两边哪些能力合并成一个 kernel、或安排移植顺序时。
> 证据：`nop-entropy/nop-kernel/nop-xlang`（Java 源码实测）、`nop-chaos-flux/packages/*`（TS 行数实测，2026-12-22）。`[S]` 源码、`[V]` 本仓库实测。

## 1. 两边是什么关系

- **nop-xlang（Java）**：Nop 平台的通用 DSL/表达式语言。AST、ANTLR 解析器、编译管线、Executable 解释器、xdef 元模型、delta 合并、XPL 模板。145k 行。
- **nop-chaos-flux（TS）**：低代码渲染器的前端运行时。schema/AST（`flux-core` 11.7k）、DSL 编译（`flux-compiler` 9.1k）、公式（`flux-formula` 3.8k）、action（`flux-action-core` 2.8k）、运行时（`flux-runtime` 20k）、设计器 core（表格/流程/报表/Word/页面）。

两者是同一类东西的两代/两侧实现：**schema → 编译 → 求值**，外加元模型与结构合并。这正是可以共享 MoonBit kernel 的部分。

## 2. 概念映射

| nop-xlang（Java） | nop-chaos-flux（TS） | 说明 |
| --- | --- | --- |
| `ast/`（32k 行，259 个节点类） | `flux-core/src/types`、`schema-diagnostics` | 都是 AST/诊断数据模型 |
| `parse/`（ANTLR，21.4k 行） | `flux-compiler`（9.1k）、`flux-xlang-lang` | 语法分析 |
| `compile/`（6.3k） | `flux-compiler` 的编译阶段 | 作用域/类型推断/优化/生成可执行物 |
| `exec/`（11.7k，141 类） | `flux-runtime`、`flux-action-core` | 求值与 action 执行 |
| `scope/` | `flux-runtime` 的 scope | 词法作用域 |
| `xdef/` + `xmeta/`（21.5k） | `flux-core` 的 schema/类型定义 | 元模型/校验 |
| `delta/`（1.2k） | `flux-core/src/json-merge` | 原型 + 覆盖合并 |
| `expr/` + `xpl/`（12.4k） | `flux-formula`（3.8k） | 表达式 |
| `xpath/`（1.8k） | 无直接对应物 | nop 特有 |
| `xdsl/`（5k） | `flux-core/src/authoring` | DSL 加载/序列化 |
| `NopException`/`ErrorCode` | flux 的诊断类型 | 错误模型 |
| `XLangParser.g4` 等 4 个文法 | `flux-compiler` 的文法 | 语法来源 |

## 3. 共享 kernel 的边界

建议一个 MoonBit module（例如 `nop-moonbit-kernel`），按包分层：

```
kernel/
├── value/        # 统一动态值 Value + 数值/字符串/JSON 互转
├── source/       # SourceSpan、SourceId、诊断（severity/message/labels/fix）
├── schema/       # XDef/Flux schema 的共同元模型（类型、属性、子节点、override 指令）
├── delta/        # 结构合并（XML/JSON 共用；nop delta + flux json-merge）
├── expr/         # 表达式 AST + 求值（nop expr/xpl + flux-formula 的公共子集）
├── ast/          # 通用 AST 接口（保留各自语言节点，用泛型/扩展包）
├── parse/        # lexer 基础设施（lexscan、token、trivia、CST 事件）
└── host/         # 宿主适配：JSON 输入/输出、错误码、日志
```

原则：

- **共享“机制”，不强行共享“语义”**：Value、SourceSpan、诊断、delta、表达式核心可以共享；各自的 DSL 节点与求值规则留在上层包。
- **边界是 JSON/普通值**：TS 宿主与 Java 宿主都通过 JSON 与 kernel 交换数据。
- **不迁 UI**：flux 的渲染器保持 TS。
- **错误模型统一**：一个 `suberror KernelError` + 结构化字段（code、span、args），映射到两边的错误码。
- **不使用运行期反射**：nop 的 BeanTool 类逻辑在 kernel 里用 trait/注册表替代。

## 4. 建议移植顺序

| 波次 | 内容 | 依据 |
| --- | --- | --- |
| 1 | `value` + `source` + `delta` | 纯算法、两边都用、规模小（delta 1.2k Java + flux json-merge） |
| 2 | `expr` 核心 | nop `expr` 3k + flux-formula 3.8k |
| 3 | `schema` 最小集 | xdef 只取 delta 需要的部分；flux schema 类型 |
| 4 | `ast` + `eval`（enum VM） | nop `exec` 11.7k 的子集 |
| 5 | `parse` | ANTLR/TS 解析器重写 |
| 6 | 各自上层 DSL（XPL / flux renderer kernel） | 独立包，不共享语义 |

## 5. 边界与风险

1. **语义不同**：XLang 与 Flux DSL 不是同一种语言；共享 kernel 只能到机制层，不能强行统一 AST。
2. **数值模型**：Java `BigDecimal`/`long` 与 TS `number` 都需要显式映射到 MoonBit 的 `Int64`/`Double`/`BigInt`/`Decimal`。
3. **错误码**：两边都有庞大的错误码表，需要生成 MoonBit enum 或保留 code 字符串 + 参数。
4. **元模型深度**：xdef 11.6k 行，不要一次搬完；只为 delta/校验做最小集。
5. **宿主边界**：JVM 侧只能通过 wasm/进程边界调用 kernel；要先确定部署形态。

## 6. 证据

- `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/`
- `~/app/nop-chaos-flux-wt/nop-chaos-flux-master/packages/{flux-core,flux-compiler,flux-formula,flux-action-core,flux-runtime}/src`
- 前置分析：`docs/analysis/2026-12-22-moonbit-porting-candidates.md`
- XLang 移植细节：`docs/moonbit-guide/01-parsing/xlang-porting.md`
- Delta 算法：`docs/moonbit-guide/01-parsing/delta-merge.md`
