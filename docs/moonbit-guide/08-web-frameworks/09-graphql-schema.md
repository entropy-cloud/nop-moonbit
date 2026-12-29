# GraphQL schema 子集 parser（手写 RD → enum AST）（W9 / M3-WI9）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W9（deps: W5 已交付；W4 §2 范围裁决为输入）
> Related: [04-graphql-orm-status.md](04-graphql-orm-status.md)（§2.2 白名单 / §2.3 排除清单）、[05-recommended-architecture.md](05-recommended-architecture.md) §3、`docs/plans/web-frameworks/2026-12-24-1600-w9-graphql-schema-plan.md`
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：本文法面与代码一一对应（一手事实为发布面 `modules/nop-graphql-schema/src/`，自 `examples/web/graphql_schema/` 提升，WI9/WI18）；与 W4 白名单的对应关系逐条可核（§4）；默认值字面量枚举为计划派生而非 W4 原文，见 §4 注记。实现承袭 `examples/prototypes/eql_subset` 的手写 RD + enum AST + INV 契约注释先例，未参考 moongql 代码（语料只读边界，plan Current Baseline 裁决）。

## 1. 交付物与目录结构

```
modules/nop-graphql-schema/src/   # （自 examples/web/graphql_schema/ 提升，WI18 删除示例副本）
├── moon.pkg        # 纯算法包：仅 moonbitlang/core，无 I/O、无 mooncakes 依赖
├── ast.mbt         # enum AST：GType/GValue/GArg/GField/GTypeDef/GEnumDef/GDef/GDocument
├── lexer.mbt       # 手写 lexer：名称/Int/Float/String + 9 标点；错误收集 + TIllegal 同步 token
├── parser.mbt      # 错误模型（ParseErrKind/ParseError/ParseOutcome）+ RD parser + 入口 parse()
├── printer.mbt     # AST → 规范化 SDL 文本（round-trip 支撑）
├── contract.mbt    # 文法产生式正例测试（每条 ≥2）
├── errors.mbt      # 错误路径 + 白名单排除反例测试
└── roundtrip.mbt   # parse → print → re-parse Eq 等价测试
```

包级 `moon test -p` 四后端全绿（§6 矩阵）；无 I/O import，与 W6/W7 的 I/O 切分线不同，本包全后端可跑（plan Goals 预期成立）。

## 2. 文法（EBNF，与代码互核）

`document = definition*`

```
definition  = typedef | enumdef | excluded      (* excluded → 解析拒绝，见 §3/§4 *)
typedef     = "type" NAME implements? "{" field* "}"    (* implements? → 出现即拒绝 *)
enumdef     = "enum" NAME "{" enum_value* "}"
enum_value  = NAME
field       = NAME args? ":" type
args        = "(" arg (SEP arg)* ")"                   (* SEP = 逗号；lexer 按 GraphQL 语义跳过逗号，有无逗号均可 *)
arg         = NAME ":" type ( "=" default )?
type        = NAME "!"? | "[" type "]" "!"?            (* 可嵌套：[ [ T! ]! ]! *)
default     = INT | FLOAT | STRING | "true" | "false" | "null" | NAME   (* NAME → enum 值 *)
NAME        = [_A-Za-z][_A-Za-z0-9]*                   (* 关键字 type/enum 大小写敏感，按名称面识别 *)
STRING      = '"' (escape | 非 '"' 字符)* '"'           (* escape ∈ \" \\ \n \t *）
```

词法面（`lexer.mbt`）：空白与逗号跳过（GraphQL 规范语义——逗号是无意义分隔符）；标点 `! ( ) { } : = [ ]`；块字符串 `"""` 与 `@`、`|` 等其余字符记 `IllegalToken` 并产出 `TIllegal` 同步 token 继续词法。

## 3. AST 形状（`ast.mbt`）

| AST 节点 | 形状 | 对应文法 |
| --- | --- | --- |
| `GDocument` | `{ defs : Array[GDef] }` | document |
| `GDef` | `DType(GTypeDef) \| DEnum(GEnumDef)` | definition |
| `GTypeDef` | `{ name : String, fields : Array[GField] }` | typedef |
| `GEnumDef` | `{ name : String, values : Array[String] }` | enumdef |
| `GField` | `{ name : String, args : Array[GArg], field_type : GType }` | field |
| `GArg` | `{ name : String, arg_type : GType, default : GValue? }` | arg |
| `GType` | `TNamed(String) \| TNonNull(GType) \| TList(GType)` | type（递归，可嵌套） |
| `GValue` | `VInt(Int) \| VFloat(Double) \| VString(String) \| VBool(Bool) \| VNull \| VEnum(String)` | default |

全部 `#derive(Eq, Debug)`。span 裁决：AST 不携带 source span（plan Goals-3 可选项），位置信息保留在 `ParseError`/token 层；round-trip 等价性因此可直接用 `Eq` 比较（无 span 归一问题）。

Printer（`printer.mbt`）：`print_document : GDocument -> String`，输出规范化文本（无冗余空白/逗号），`parse ∘ print` 幂等等价（Eq）。

## 4. 与 W4 白名单逐条对应（§2.2 / §2.3）

### 4.1 白名单接受面

| W4 §2.2 白名单元素 | 本实现对应 | 状态 |
| --- | --- | --- |
| `type` 定义（含 `Query`/`Mutation` 根约定） | `typedef` 产生式 + `GTypeDef`；`type Query { … }` 正例测试 | ✅ 接受 |
| field 定义（内建五标量 + 对象类型引用） | `field` 产生式；标量集不设白名单校验，任意 `NAME` 作类型引用（标量集约束属校验器面，非文法面，与 W4「引用」表述一致） | ✅ 接受 |
| argument 定义（含默认值） | `arg` 产生式 + `GArg.default : GValue?` | ✅ 接受 |
| 非空 `!` | `GType::TNonNull`，参数/字段类型后缀 | ✅ 接受 |
| 列表 `[T]` 与 `[T!]!` 包装 | `GType::TList` 递归，嵌套组合成立（`[ [ T! ]! ]!` 正例） | ✅ 接受 |
| `enum` 类型定义（W9 derived 建议） | `enumdef` 产生式 + `GEnumDef` | ✅ 接受 |

**默认值字面量枚举注记（review 要求）**：W4 §2.2 白名单仅写「argument 定义（含默认值）」一句，**未枚举**默认值可取的字面量类型；本文 `default` 产生式与 `GValue` 六变体（Int/Float/String/布尔/null/enum 值）的枚举为**本计划派生**（plan Current Baseline 裁决「默认值字面量面 = …（随 W4 白名单）」），**非 W4 原文引用**。若后续 W10 校验器需要扩展默认值面（如输入对象），按 §4.3 重开条件走计划流程。

### 4.2 排除清单拒绝面（§2.3 逐项，测试 `errors.mbt` 各 ≥1）

| W4 §2.3 排除元素 | 输入形 | 拒绝路径 | 测试 |
| --- | --- | --- | --- |
| `union` | `union U = A \| B` | 顶层非 type/enum 定义 → `UnexpectedToken`（`|` 词法面即 `IllegalToken`） | `白名单外顶层语法定义被拒绝` |
| `interface` | `interface Node { … }` | 顶层拒绝 `UnexpectedToken`；type 内关键字亦拒绝 | 同上 + `implements 关键字被拒绝` |
| `subscription` | `subscription S { … }` | 顶层非 type/enum 定义 → `UnexpectedToken`（与 union 同路径，同一测试循环覆盖形） | `白名单外顶层语法定义被拒绝`（路径覆盖） |
| federation（`@key` 等） | `@` 字符 | 词法面 `IllegalToken`（与 directive 同字符路径） | 同 directive 用例 |
| 自定义 directive 定义 | `directive @auth on FIELD` | `@` 词法面 `IllegalToken` → 解析拒绝 | 同上 |
| `schema { … }` 显式根声明 | `schema { query: Query }` | 顶层非 type/enum 定义 → `UnexpectedToken` | `白名单外顶层语法定义被拒绝` |
| description / 块字符串 `"""` | `"""文档"""` | 词法面 `IllegalToken`（「块字符串/description 不在文法面」）——W4 未列 descriptions，遇即拒绝并登记（plan Current Baseline 裁决） | `description 块字符串被拒绝` |
| `implements` 关键字 | `type User implements Node { … }` | type 名后即 `UnexpectedToken`（plan Current Baseline 点名） | `implements 关键字被拒绝` |
| `scalar`/`input`/`extend` 定义 | `scalar Date` 等 | 顶层非 type/enum 定义 → `UnexpectedToken` | `白名单外顶层语法定义被拒绝` |

`subscription` 无独立用例：其拒绝路径与 union 完全同一（顶层非 type/enum 定义首名称），按同路径覆盖登记；如 W10 校验面需要独立形态用例，随 W10 补。

### 4.3 重开条件

逐项重开触发条件以 W4 §2.2/§2.3 原文为准，本文不另立；默认值面扩展（如输入对象作参数默认值）触发 §4.1 注记的派生面重开。

## 5. 错误模型（`parser.mbt`）

| 错误类别 | 产生面 | 语义 |
| --- | --- | --- |
| `IllegalToken` | lexer：非法字符（`@` `|` `#` 等）、块字符串 `"""` | 词法面白名单外字符 |
| `UnterminatedString` | lexer：字符串无闭合 `"` | 含转义处理后仍无闭合 |
| `UnexpectedToken` | parser：期望 token/名称/定义首不匹配；白名单外语法拒绝 | 主错误类，消息带期望面（中文 + 位置） |
| `MalformedType` | parser：`[` 未闭合等类型包装畸形 | 嵌套列表畸形可判定区分 |

`ParseError { kind, message, pos }`——`pos` 为源码字节偏移（0 基），错误信息带位置（plan Exit Criteria）。`ParseOutcome { ast : GDocument?, errors : Array[ParseError] }`：入口 `parse(src : String) -> ParseOutcome`；**任一错误（词法或解析）即不产 AST**（`ast = None`）——裁决理由：半 token 流上的伪 AST 会被 W10 executor 误用；错误恢复仍完整收集全部错误并同步到下一定义首（承袭 eql_subset INV-L4 面的同步不吞定义首性质，测试「错误恢复同步」验证错误计数 = 1 无连带噪声）。

## 6. 四后端测试矩阵（实测）

命令：`cd modules/nop-graphql-schema && moon test --target all`

| target | 结果 | 测试数 |
| --- | --- | --- |
| native | ✅ 全绿 | 20 |
| wasm | ✅ 全绿 | 20 |
| js | ✅ 全绿 | 20 |
| wasm-gc | ✅ 全绿 | 20 |

测试组织（20 个）：正例 6（`contract.mbt`：type/enum/field/类型包装/默认值六类/混合文档，每产生式 ≥2 正例）；错误 + 排除 8（`errors.mbt`：意外 token/未终止字符串/畸形嵌套列表/顶层排除（union、interface、schema{}、directive、scalar、input、subscription 同路径）/implements/description 块字符串/同步恢复/负数默认值——词法面无 `-` token，`= -1` 按 IllegalToken 拒绝）；round-trip 6（`roundtrip.mbt`：默认值参数/嵌套非空列表/混合文档/完整 schema/转义字符字符串默认值（printer 按文法转义集 `\" \\ \n \t` 重转义，审计 round 1 blocking 修复）/转义默认值重 parse 值恒等）。

## 7. W10 executor 对接面（AST 公开 API 清单）

W10 executor（`examples/web/graphql_exec/`）可直接消费的本包公开 API（`pkg.generated.mbti` 面）：

- `parse(src : String) -> ParseOutcome` —— 唯一解析入口；W10 侧按 `ast` Some/None + `errors` 分派启动失败/成功路径。
- `ParseOutcome { ast : GDocument?, errors : Array[ParseError] }`、`ParseError { kind, message, pos }`、`ParseErrKind`（四类别可判定区分）。
- AST 全集：`GDocument`/`GDef`（`DType`/`DEnum`）/`GTypeDef`/`GEnumDef`/`GField`/`GArg`/`GType`（`TNamed`/`TNonNull`/`TList`）/`GValue`（六变体）——全部 `pub(all)` + `Eq`/`Debug`，W10 注册表装配可直接按 `GTypeDef.name` 建 resolver 注册项、按 `GType::TNonNull` 判空值约束（W4 §3.4 非空 ↔ `Value` 非 `VNull` 对偶）。
- `print_document(doc : GDocument) -> String` —— schema 规范化输出（W10 调试/内省面可选）。
- `lex(src : String, errs : Array[ParseError]) -> Array[Tok]` 与 `Token`/`Tok` —— W10 通常不需要，供工具面（如 schema diff）使用。

对接约定：W10 不应绕过 `parse()` 直接拼 `ParseOutcome`；错误上报按 `ParseError.pos` 映射回源码位置；AST 无 span，W10 如需定位辅助以 `pos` 为准。

## 8. schema/introspection 投影子包（nop-api-compat WI1）

根包文法面之上，子包 `src/schema/`（包 id `entropy-cloud/nop-graphql-schema/schema`）承载 schema 构建投影（`ObjMetaToGraphQLDefinition.toObjectDefinition` 语义：published/点分名/无类型面过滤、mandatory→NonNull、list→List、操作投影 `{bizObj}__{action}`）、`__schema`/`__type` 响应投影（`__Schema/__Type/__Field/__InputValue/__EnumValue/__Directive/__TypeKind` 面）、`CFG_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED` 配置门禁（关→`nop.err.graphql.introspection-not-enabled`，开但未知 `__` 名→`nop.err.graphql.unknown-builtin-type`；分支序先 gate 后具名）、深度守卫 10、`__typename` 合成 FixedValueFetcher 常量面、五个 `GraphQLErrors` 错误字 literal 类型化拒绝面，以及显式 `excluded_types`/`excluded_fields` 规则的可见性裁剪声明面（published/点分名/无类型面/条件装载分支在 build/introspect 面承载——上游无独立 trim 面）。§4 的文法白名单/排除清单是本子包 schema 拒绝分族（union 定义排除、directives 恒空、subscription 根恒 None）的声明源。证据向量 14 test 块按 nop-compat suite graphql:Query 8 case 的 json-pointer 形状断言组织；introspection 进入请求执行管线的接线随 nop-api-compat WI2。
