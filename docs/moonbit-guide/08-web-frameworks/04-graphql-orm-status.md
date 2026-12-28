# GraphQL/ORM 现状裁决（W4 / M1-WI4）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W4（用户 2026-12-24 目标）
> Evidence: 本地语料 `~/ai/moonbit/`（只读；子根 `~/ai/moonbit/official/`、`~/ai/moonbit/community/`、`~/ai/moonbit/ecosystem/`）。文中路径均为相对语料根的真实路径，已逐一 grep 验证；禁引 `_tmp/`、`target/`、`build/`。本仓库复用资产路径均为 `examples/prototypes/` 下实存文件，行号逐一核对。
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：每个被引用的符号/签名均 grep 语料源码或 `pkg.generated.mbti`（语料侧）/源文件（本仓库侧）取证并记录出处（含行号）；不凭记忆。本文承接 W1 矩阵（[01-ecosystem-matrix.md](01-ecosystem-matrix.md)）、W2 深读（[02-server-models.md](02-server-models.md)）与 W3 数据访问深读（[03-data-access.md](03-data-access.md)），给出 GraphQL 现状实证（§1）、自研范围裁决（§2）、executor 形态（§3）、ORM 层裁决（§4）、与 W3 交付的衔接（§5）、W1 矩阵引证核对（§6）与 W9/W10 拆解输入（§7）。

## 1. GraphQL 现状实证：roadmap「0 命中」前提被语料证伪，候选 moongql 实存

### 1.1 可重放 grep 方法与计数

以下命令于 2026-12-24 在语料根执行，均可重放（语料只读，未写任何产物）：

| # | 命令（在 `~/ai/moonbit/` 下执行） | 命中数 | 说明 |
| --- | --- | --- | --- |
| G1 | `grep -ril --include="moon.mod" "graphql" official community ecosystem` | official 0、community 0、ecosystem 5 | 包级声明面。5 个命中：`ecosystem/moonbitstack/moongql/moon.mod`（真 GraphQL 框架，见 1.2）、`ecosystem/gaato/moonbit-sdks/github/moon.mod`（GitHub API SDK 的提及）、`ecosystem/moonbitstack/moonctl/moon.mod`、`ecosystem/moonbitstack/moonhelo/moon.mod`、`ecosystem/moonbitstack/moonmodel/moon.mod`（三者 keywords/描述里提及 graphql，非 GraphQL 实现） |
| G2 | `grep -rilI --include="*.mbti" --include="*.mb" graphql ecosystem \| grep -v target \| grep -v build`（在 `~/ai/moonbit/` 下执行；official/community 同命令分别执行） | official 0、community 3、ecosystem 7 | 内容面。ecosystem 7 = moongql ×4（`src/pkg.generated.mbti`、`src/server/pkg.generated.mbti`、`src/examples/23-graphql-ws`、`src/examples/25-graphql-ide`）+ 外围 ×3：`gaato/moonbit-sdks/github/src{,/gen}/pkg.generated.mbti`（GitHub API）、`mizchi/syntree.mbt/src/graphql/pkg.generated.mbti`（语法高亮器 `graphql_highlighter()`，非 GraphQL 框架）；community 3 = `moondiff/.../github/pkg.generated.mbti`（GitHub API）、`opentelemetry.mbt/semantics/*` ×2（属性名提及） |
| G3 | `find official community ecosystem -maxdepth 3 -iname "*gql*"` | 1 个：`ecosystem/moonbitstack/moongql` | gql 系包名扫描。`moonpgq`（`ecosystem/moonbitstack/moonpgq/moon.mod` 0.1.3，keywords `gremlin/cypher/opencypher/iso-39075`）是属性图查询语言包，非 GraphQL，不入候选 |
| G4 | `grep -in "graphql" ~/ai/moonbit/_research/CATALOG.md` | 0（exit 1） | 语料总目录 CATALOG 无 graphql 条目——CATALOG 未收录 moongql，属目录编制遗漏，非语料缺失（目录树里 moongql 实存，G3 为证） |

**结论 [V]：roadmap W4 与 W1 矩阵的「本地语料 grep 0 命中」前提不成立**。W1 取证时的 grep 范围未覆盖 `ecosystem/moonbitstack/` 子根的包名面（矩阵 §2 只收了该 org 的 moonhttp 一行，见 §6.2），G1/G3 两条命令即可复现该遗漏。这不是「候选需联网找」，候选就在语料内。

### 1.2 候选事实：moonbitstack/moongql

`~/ai/moonbit/ecosystem/moonbitstack/moongql/`（`moon.mod`：`name = "moonbitstack/moongql"`，version 0.12.8，`description = "Code-first GraphQL for MoonBit."`，license Apache-2.0）[S]：

- 能力面（README L7 一段原文）[S]：code-first schema（`#gql` 注解从自有类型生成 schema+resolvers）、SDL **print+parse 双向**（print-then-parse 幂等）、query/mutation 执行与 spec 校验、deferred/streamed/incremental delivery、subscription、Apollo Federation subgraph、DataLoader 批量、内置浏览器 IDE（GraphiQL 类）与 schema 文档页、MCP tools 导出；「pure MoonBit and runs on every backend (`wasm`, `wasm-gc`, `js`, `native`)」（README L7，原文）——注意该后端声明成立是因为纯 MoonBit 无 live I/O 依赖，与 live 连接的 wasm-gc 切分线（W3 §4）不冲突。
- 包结构 [S]：`src/` 下 `lang`（GraphQL 文档 parser：`pub fn parse(String) -> Document raise Refused`，`src/lang/pkg.generated.mbti` L13；`Definition/OperationType/Selection/TypeRef/Value` 全套 AST enum，同文件 L42-168）、`schema`（schema 构建 + `parse_sdl.mbt` SDL 解析 + 校验 `check.mbt`）、`exec`（执行核心）、`server`（HTTP/WS 接入）、`federation`、`loader`、`valid`、`orm`（见 §4.2）、`mcp`、`examples`。
- 执行入口 [S]（`src/pkg.generated.mbti` L24-30）：`execute(@schema.Schema, @exec.Resolvers, String, variables?, operation_name?, root_value?, context?, extensions?) -> @json.Json`（同步）与 `execute_async(..., limits? : @exec.Limits)`（async 版）、`execute_subscription`、`execute_incremental`。
- Resolver 注册面 [S]（`src/exec/pkg.generated.mbti` L75-89）：`pub struct Resolvers` + `Resolvers::new()` / `field(Self, String, String, (ResolveInfo) -> @json.Json raise FieldError)` / `field_async` / `permission` / `resolve_type` / `is_type_of` —— **(类型名, 字段名) 二元组键的显式注册表**，无反射。
- HTTP 接入 [S]（`src/server/pkg.generated.mbti` L23-31）：`graphql_handler(...)` 返回 `(@http.Request) -> @http.Response`（core/async http 形态）、`graphql_ws_handler`（WebSocket 订阅）、`graphiql_html`。
- 活跃度 [V]：`git log -1` → `a128a73 Mon Dec 21 2026`（release v0.12.8）；moonorm 同 org 最近提交 `cafab92 2026-12-21`（v0.13.0 准备中）。
- 联网核对（2026-12-24 抓取）[V]：`https://github.com/moonbitstack/moongql`（HTTP 200，仓库标题「Code-first GraphQL for MoonBit.」）与 `https://mooncakes.io/docs/moonbitstack/moongql`（HTTP 200，mooncakes 已收录该包文档）。发布渠道真实存在。

### 1.3 现状结论

MoonBit 生态**有**现成 GraphQL 框架（moongql 0.12.8，活跃、功能面远超自研子集、全后端可编译）。这改变 W4 裁决的性质而不是推翻它：W9/W10 的自研路线在 roadmap 上已立项，本文 §2 在「候选实存」的新事实上重新给出自研范围裁决与重开触发条件；**「复用 moongql vs 自研子集」的对比裁决移交 W5 作为必答题**（§2.4、§7.3）。

## 2. 自研范围裁决：schema 子集语法面

### 2.1 裁决前提的修正

roadmap 原表述「生态内无现成 GraphQL 框架 → 自研」的因果链第一环已被 §1 证伪。修正后的裁决表述 [S]：**自研子集不再是「被迫」，而是「有意收窄」**——目标是为 W9/W10 提供一个规模可控、测试面完备的教学/掌控性实现（IoC 显式注册表范式贯穿），而非生态替代品。子集边界如下。

### 2.2 白名单（进 W9 parser 的语法面）

| 语法元素 | 采纳理由 | 重开触发条件（满足任一即必须重开该元素） |
| --- | --- | --- |
| `type` 定义（含 `Query`/`Mutation` 根类型约定） | 子集的骨架；moongql SDL 输出的主体也是 `type`（README 示例 `type Query`/`type User`） | W10 resolver 侧出现需要多态返回的真实需求，且该需求在 moongql 复用裁决中被否决后仍存在 |
| field 定义（含内建标量 `Int`/`Float`/`String`/`Boolean`/`ID` 引用与对象类型引用） | 无字段即无 schema；标量集取 GraphQL 规范内建五标量，与 `@json.Json`/Value 映射直接（§3.4） | 业务需要自定义标量（如 `Date`/`Decimal` 字面量解析）→ 先走 §4.4 边界外的 ORM 层转型，schema 侧自定义标量仅当转型不可行时重开 |
| argument 定义（含默认值） | `user(id: String!)` 形态是 CRUD 门面（roadmap W10 点名 query/mutation）；默认值实现成本低 | 出现需要输入对象（`input` type）作参数的需求 |
| 非空 `!` | 是参数化 SqlDesc 类型安全链的 schema 侧对偶：非空字段 ↔ `Value` 非 `VNull`（§3.4），可静态拒绝一类空值缺陷 | 无独立重开条件（属白名单核心，删除才需裁决） |
| 列表 `[T]` 与 `[T!]!` 包装 | 列表查询是 CRUD 主形态（pg `select` 多行）；嵌套包装语义（`[T!]!`）实现为 `TypeRef` 递归 enum，成本已含 | 无独立重开条件（同上） |
| `enum` 类型定义 | 状态机/枚举字段在本仓库资产里是主流形态（`state_machine` 状态表）；AST 侧是平凡变体 | —（本行为 W9 建议纳入，超出 roadmap 原文五项白名单，标注为 derived 建议） |

### 2.3 排除清单（不进 W9/W10，逐项理由 + 重开触发条件）

| 排除元素 | 排除理由 | 重开触发条件 |
| --- | --- | --- |
| `union` | 需要类型分辨（`resolve_type`/`is_type_of`）运行期机制，与显式注册表 IoC 的编译期装配取向相悖；子集 CRUD 门面无双态返回需求 | W10 出现单字段多类型返回的硬需求，且 W5 复用裁决已否决 moongql |
| `interface` | 依赖 union 的全部机制再加字段集继承校验，是排除项中实现成本最高者；eql_subset 的经验（ast.mbt L54 注释「INSERT/UPDATE/DELETE/JOIN 超出子集」）表明子集成功的关键是敢切 | 同 union |
| `subscription` | 需要事件流底座（moongql 用 `Subscribers` + WS handler，`src/server/pkg.generated.mbti` L31）；MoonBit async 生态可承载但示例矩阵（W6-W8）无订阅场景；增量交付（`@defer`/`@stream`）连带排除 | roadmap 或用户点名单请求实时推送场景；或 moongql 复用裁决胜出（则 subscription 由 moongql 承担，自研永不重开此项） |
| federation（`@key`/`@external`/subgraph 协议） | Apollo Federation 是多服务编排协议，单服务原型无对象；moongql 已内建（README L7），自研重复实现零收益 | 团队决定以 MoonBit 组建 federation 图且不采用 moongql（现实概率极低，登记即关闭项） |
| 自定义 directive 定义（SDL `directive @`） | 白名单校验器复杂度陡增；`@deprecated`/`@include`/`@skip` 等 spec 内建项的**使用**可后续按需加，定义机制不进 | W10 校验面需要携带 schema 元数据（如权限标注）且选择把它放 schema 侧而非 resolver 注册表侧 |
| `schema { ... }` 显式根声明、`input`/`scalar` 类型定义、查询侧 fragment/variable 语法的**全量**面 | W9 按 roadmap 原文只做 schema 侧五元素；查询文档（operation）解析属 W10 executor 的输入面，按需实现 query/mutation 两操作 | 查询文档出现 fragment 复用需求（`...F` 展开）——届时按「fragment 展开为纯 AST 变换」单独小项重开，不动 schema 面 |

### 2.4 裁决的总重开触发（优先级高于 2.2/2.3 单项）

**W5 必答题**：moongql 实存且活跃（§1.2）。W5 推荐方案总纲必须显式裁决「GraphQL 层 = 复用 moongql / 自研子集 / 混合（moongql 承担协议面、SqlDesc 承担数据面）」，并给出否决理由。若裁决为复用或混合，W9/W10 的自研范围整体降级或改形（重开本节全部条目）；若裁决为自研，须逐条记录对 moongql 能力面的否决理由（不能以「不知其存在」为由——本文已实证）。触发条件即「W5 进入执行」本身。

## 3. executor 形态

### 3.1 执行模型：query/mutation 两操作的树遍历

自研子集的执行模型 [S]（形态参照 moongql `execute` 签名，`~/ai/moonbit/ecosystem/moonbitstack/moongql/src/pkg.generated.mbti` L24-30，收敛为子集所需的最小面）：

- 输入：schema AST（W9 产物）+ resolver 注册表 + 操作文档（query 或 mutation）+ 变量映射。
- 执行：定位根类型（`Query`/`Mutation`）→ 按选择集逐字段查注册表 → 字段 resolver 返回 `Value` → 按字段类型（标量/对象/列表/非空）递归求值子选择集 → 组装响应。
- query 与 mutation 的差异只有两点：根类型不同；mutation 语义上串行（逐字段顺序执行）、query 可并行。子集实现按串行统一处理（MoonBit 侧先无并发压力，串行是正确且最简的语义）。
- 同步签名起步（对齐 `Driver` trait 的同步形态，`examples/prototypes/eql_subset/driver.mbt` L16-21）；async 化作为 W10 与 postgres.mbt 对接时的同一批裁决（03-data-access.md §6.1 第 3 条，见 §5.2），不在 schema 层预付。

### 3.2 resolver 显式注册表：承袭 state_machine PredicateRegistry 范式

范式源（本仓库 [V]）：`examples/prototypes/state_machine/state_table.mbt`——`pub(all) struct PredicateRegistry { preds : Map[String, PredicateFn] }`（L61-63）、`PredicateRegistry::new()` 显式构造非全局单例（L67-69）、`register(Self, String, PredicateFn)`（L72-78）、`lookup -> PredicateFn?`（L81-83，miss 返回 `Option` 由调用方 fail-closed）、`default_registry()` 生产装配闭包（L143-149，命名谓词逐个显式 `register`）。类型别名 `pub type PredicateFn = (FsmContext, EntitySnapshot) -> Bool`（L57）解决无 trait object 的异构注入。

映射到 GraphQL executor [S]：

- 键：`"<Type>.<field>"` 二元组字符串（与 moongql `Resolvers::field(Self, String, String, ...)` 的 `(类型, 字段)` 双参同构，`src/exec/pkg.generated.mbti` L83）。
- 值：`type ResolverFn = (ResolveCtx, Array[@vae.Value]) -> @vae.Value` 形态的函数别名（参数化 + 返回 `Value`，§3.4）；MoonBit 无反射、无 trait object，函数别名 + Map 是该约束下的既证范式。
- 装配：宿主显式构造注册表并逐字段 `register`（`default_registry` 形）；schema 校验阶段（W10）反查「schema 中每个字段是否有 resolver」——注册表 miss 是编译期后最早的错误面，fail-closed。
- 与 IoC 的关系：与 moonback `TypedKey` DI（02-server-models.md §3.5 第 1 层）同一范式族——「显式注册表编译期装配、运行期查表、无反射」，本文将其延伸到 GraphQL 字段解析面。

### 3.3 错误模型：错误即数据

GraphQL 规范要求错误以响应内 `errors` 数组返回而非异常中断整个响应。承接面 [S]：字段级 resolver 抛错 → 该字段位置记入 `errors`（含 path/locations/message），对应数据位在非空时整体上冒、可空时置 `VNull`——与 moongql `FieldError` suberror + `build_response(@json.Json?, Array[@lang.GqlError], ...)`（`src/exec/pkg.generated.mbti` L19）同形。本仓库侧错误模型沿用 `value_and_errors` 的既有错误面（该原型已含错误类型与 `Value` 的组合语义，`examples/prototypes/value_and_errors/value_numeric.mbt`），W10 不新造错误层级，只定义「字段错误 → 响应 errors 数组」的映射规则。

### 3.4 Value 出口：value_and_errors 作为统一动态值

`Value` enum（`examples/prototypes/value_and_errors/value_numeric.mbt` L218-226）：`VNull | VBool(Bool) | VInt(Int64) | VDec(Dec) | VStr(String) | VList(Array[Value]) | VMap(Map[String, Value])`。对接面 [S]：

- resolver 返回 `Value`（而非裸 `Json`）→ 保持定点 `VDec` 精度不丢失（moongql 走 `@json.Json` 即 Double 语义，`Dec` 是自研路线的差异化点，03-data-access.md §6.3 缺口 ① 的 schema 侧对偶）。
- 响应序列化：`Value::to_json(self) -> Json`（同文件 L329）是出口边界；GraphQL 响应 JSON = `{data, errors?}` 两键。
- schema 非空校验 ↔ Value：字段类型非空（`!`）而 resolver 返回 `VNull` → 记入 errors 并按规范上冒（§3.3）；可空字段 `VNull` 直通。

## 4. ORM 层裁决

### 4.1 裁决：复用 eql_subset SqlDesc 作为投影层

本仓库 ORM 面的裁决 [V]：**不造全功能 ORM；`SqlDesc` 即 ORM 投影层**。证据链：

- `SqlDesc{sql : String, values : Array[@vae.Value]}`（`examples/prototypes/eql_subset/ast.mbt` L68-70），契约「值永不进 SQL 文本（INV-S6）」、占位符恒为 `?`（同文件 L66 注释 + `contract.mbt` W-1 断言 `count_qmarks == values.length()`）；`Select` AST（同文件 L56-64，注释明文「INSERT/UPDATE/DELETE/JOIN 超出子集」）→ `sqlgen.mbt` 生成 `SqlDesc` → `Driver` trait（`driver.mbt` L16-21：`begin/commit/rollback/execute(SqlDesc) -> Int`）执行。
- GraphQL 层的 ORM 需求恰好是投影：字段选择集 → 列投影（`Select.columns`）+ 过滤（`Cond`）+ 排序/分页（`OrderItem`/`Limit`）。resolver 把「schema 字段 + arguments」翻译成 `Select` → `SqlDesc`，数据面全部参数化，SQL 注入面归零（值不进文本）。
- `ts_query`（分桶聚合/查询下推）在聚合型查询需要时叠加，不改变边界。

### 4.2 边界与「不做全功能 ORM」的理由

不做全功能 ORM 的理由 [S]：

1. **生态已供给**：`~/ai/moonbit/ecosystem/moonbitstack/moonorm/`（0.13.0，SQLAlchemy 风格：`moon.mod` keywords `orm/migration/session/unit-of-work/sqlite+postgres+mysql/sqlalchemy`，`src/{schema,query,migrate,session,mapper,engine}/`）与 moongql 自带的 `src/orm/`（`Database[D]`/`AsyncDatabase[D]` 泛型数据库门面 + `attach`/`select`/`session`，`src/orm/pkg.generated.mbti` L20-47，依赖 `@moondb.Driver`）都已存在。自研全功能 ORM 是对已有开源成果的低质量重复；需要全功能 ORM 时正确动作是采用 moonorm/moongql-orm（并入 §2.4 W5 对比裁决），不是自研。（取代注记，ISS-0009）该裁决的适用边界已被 Nop 兼容目标取代收窄——在 Nop 兼容范围内，兼容边界以 `docs/architecture/nop-compatibility-scope.md` §4.5 为唯一口径锚，落地规划见 `docs/roadmaps/nop-orm-compat-roadmap.md` 与 `docs/roadmaps/nop-db-schema-compat-roadmap.md`；既有 `nop-dao`/`nop-orm-model` 投影层不构成完整 ORM 兼容；moonorm 采纳仅在"需要全功能 ORM 能力且不在声明兼容面内"时成立。
2. **本仓库原型的目标不是产品化 ORM**：porting-difficulties WI26/WI27 交付的是「参数化投影 + 驱动无关执行」的最小契约，价值在契约本身（INV-S6、mock Driver 事件序列测试模式）；扩张成 ORM 会稀释该契约。
3. **测试成本不对称**：SqlDesc 层可完全离线测试（§5.1），全功能 ORM 的 session/identity-map/迁移面无法离线闭环。

边界表 [S]：

| 能力 | 归属 | 依据 |
| --- | --- | --- |
| SELECT 投影/过滤/排序/分页 → 参数化 SQL | ✅ eql_subset SqlDesc（本裁决范围） | ast.mbt L56-70 |
| INSERT/UPDATE/DELETE、JOIN | ❌ 超出子集（ast.mbt L54 注释自证）；W7 CRUD 示例如需写操作，走原生 SQL 文本 + Value 绑定或留 W10 按需小项 | 同上 |
| 事务边界 | ✅ `Driver` trait 三方法（driver.mbt L17-19）；W10 对接 postgres 时按 03-data-access.md §8 建议压到 `with_transaction` | 同上 |
| schema/migration/UnitOfWork/多方言 DDL | ❌ 不自研；需要即采 moonorm（W5 裁决） | §4.2 第 1 条 |
| `?`→`$n` 占位符重写、numeric codec 等 postgres 适配 | ❌ 属 W10 适配层（§5.2），非 ORM 层 | 03-data-access.md §6 |

## 5. 与 W3 交付的衔接

### 5.1 protocol 后端无关 → GraphQL 层离线单测

[03-data-access.md](03-data-access.md) §7.1 第 2 条已回签「能」：`protocol/moon.pkg`（L1-9）零 async import、无 target 声明，导出面纯同步编解码，W4/W9 的 SQL 文本层单测可用 `protocol` + `moon test` 任意后端离线跑。对本文的推论：**自研子集（W9 parser、W10 executor 的 SQL 生成面）的全部单测不触网**——parser 测 AST 往返、executor 用 mock Driver（`driver.mbt` MockDriver 事件记录模式）断言 `SqlDesc` 序列，wasm-gc 后端同样成立。这条结论进 §7.2 测试策略。

### 5.2 03-data-access.md §6 缺口清单的认领框架（W10-scoped，非新 W4 义务）

§6 六项缺口（占位符重写、Driver async 化、numeric codec、异质数组/Map 归一、时间类型双端缺口、事务边界压 `with_transaction`）的认领框架 [S]：这些是 **W10 范围内的既有声明**（03-data-access.md §6 标题即「对接面（给 W10）」、§8 已逐条指派 W10），本文不为其创设新的 W4 义务，只确认两点：(a) 它们全部落在 SqlDesc→postgres 适配层，不动 §2/§4 裁决的边界；(b) 若 §2.4 的 W5 对比裁决选了 moongql 复用，其中 Driver/占位符/codec 三项由 moongql 的 `@moondb` 驱动体系承接，认领面随之转移——该转移本身是 W5 裁决的输出，不是本文的决定。

**W10 裁决结果回指（2026-12-24 交付）**：六项缺口在 [10-graphql-exec.md](10-graphql-exec.md) §5.1 逐条落档——占位符重写/numeric codec/Driver async 化（resolver 契约直接 async、事务压 `with_transaction`）/事务边界四项**实现**；VList/VMap 归一、时间类型、UInt64 计数（窄化为等值比较不入 Value 面）、跨库 Bool 不对称**显式不支持/登记**（各带重开条件）。W5 对比裁决选自研（§3），本节 (b) 分支的认领面转移不触发。

## 6. W1 矩阵引证核对（citation check only）

1. **矩阵无专属 →W4 标注项** [V]：`grep -n "W4" docs/moonbit-guide/08-web-frameworks/01-ecosystem-matrix.md` 命中 1 处——L129（§3.8 开放问题 2「`protocol` 包后端无关的边界（能否支撑 W4/W9 的纯 SQL 文本层单测不触网）」），且该行挂 §3.8 的「开放问题（→W3/W7）」块下，是 →W3 项的顺带提及，非专属 →W4 锚点。故本文不设独立回签清单，与计划 §6 的修正表述一致。
2. **L129 与 03-data-access.md §7 一致性** [V]：L129 问「能否支撑纯 SQL 文本层单测不触网」，03-data-access.md L181 §7.1 第 2 条已回签「**能**」并给出 `protocol/moon.pkg` L1-9 证据链。两者引证一致，本文 §5.1 直接引用该结论，无新增核对义务。
3. **矩阵事实缺口登记（不改矩阵）** [V]：矩阵 §2 未收录 moongql/moonorm（G1/G3 可复现其 grep 范围未覆盖 `ecosystem/moonbitstack/` 包名面）。矩阵文件不在本计划 Targets 内，本文只在 §1 记录事实与复现命令；矩阵更正移交 W1 owner / coordinator 决定（建议随 W5 对比裁决一并落）。

## 7. W9/W10 拆解输入（derived：裁决的自然产出，非 roadmap W4 原文点名）

### 7.1 测试策略（W9/W10 共用）

1. **parser（W9）**：schema 子集文本 → AST 往返测试；非法输入（孤立 `!`、未闭合列表、重复字段名）→ 解析错误面测试。全部离线。
2. **executor SQL 面（W10）**：mock Driver 事件序列断言（`DriverEvent{TxBegin|TxCommit|TxRollback|Exec(SqlDesc)}`，`driver.mbt` L8-13）——resolver 调用产生的 `SqlDesc` 逐字符断言 + `count_qmarks == values.length()`（INV-S6 契约测试沿用 `contract.mbt` W-1 模式）。
3. **executor 语义面**：非空上冒、可空 `VNull` 直通、字段错误进 `errors` 数组、mutation 串行（§3.1/§3.3）。
4. **离线保证**：全部测试基于 mock Driver / 纯 AST / `Value::to_json`，零网络零数据库（§5.1 结论）；live 路径留给 W7 示例。

### 7.2 验收草案（W9/W10 各自的可勾选面）

- W9：给定 §2.2 白名单 schema 文本，解析出 AST 并打印回等价文本；白名单外每类语法（§2.3 逐项）有「明确拒绝」的测试用例。
- W10：单一 CRUD schema（`Query.user(id)` / `Mutation.createUser`）+ 显式注册表装配 → mock Driver 下产出正确 `SqlDesc` 序列与 `{data, errors}` 响应；注册表 miss（schema 字段无 resolver）在校验阶段报错。
- 两项验收均不要求连接真实 PostgreSQL（那是 W7）。

### 7.3 移交登记

| 移交项 | 去向 | 内容 |
| --- | --- | --- |
| 「复用 moongql vs 自研子集」对比裁决 | **W5（必答）** | §2.4；证据面 §1.2（含联网核对 URL/日期）；若选复用，§2/§7 全部重开、§5.2 认领面转移 |
| 矩阵 moongql/moonorm 缺行更正 | W1 owner / coordinator | §6.3；复现命令 G1/G3 |
| SqlDesc→postgres 适配六项缺口 | W10（既有声明，非新增） | §5.2 |
| 测试策略 + 验收草案 | W9/W10 计划起草 | §7.1/§7.2 |
