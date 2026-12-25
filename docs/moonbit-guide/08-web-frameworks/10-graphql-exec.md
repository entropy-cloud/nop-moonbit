# GraphQL executor + resolver 显式注册表（W10 / M3-WI10）

> Source：roadmap W10（deps：W9 `graphql_schema` @5b1b695、W7 `pg_crud` @dec0644）。
> 交付物：`examples/web/graphql_exec/`（query/mutation 心形 parser → schema 校验 → resolver 注册表 → 求值 → postgres resolver 原型 + 真库 wbtest）。
> 证据等级：`[V]` 本仓库实测 · `[S]` 官方文档/源码直接支持 · `[U]` 未验证。

## 1. 执行模型（pipeline 图）

```
schema SDL 文本 ──@gql.parse──▶ GDocument（W9 AST）
查询文档文本 ────parse_query_doc──▶ QOperation（query/mutation 心形）
        │                              │
        └──────────validate(GDocument, QOperation)──▶ VOperation（校验树，参数默认值回填）
                          │ Err → GqlResponse{ data: None, errors[] }（带点分路径）
                          ▼
        ResolverRegistry（"Type.field" 键，fail-closed lookup）
                          │
        execute_query(client, …)            execute_mutation_tx(pool, …)
        = pool 会话面上逐根字段求值          = 整文档一次 with_transaction（缺口⑥）
                          │
        Value 树（@vae.VMap）+ Array[GqlError{message, path}]  →  { data, errors }
```

语义（W4 §3.3/§3.4 子集口径）：

- 字段级 resolver `Err(msg)` → 该字段位置记入 `errors`（path = 点分选择链，如 `user.notes.title`），数据位 `VNull`，兄弟字段继续求值。
- 非空声明字段（schema `!`）取到 `VNull` / 字段错误 → 同路径记非空违规消息。
- 可空 miss 直通：resolver 返回 `VNull`（或行 miss）→ 子树整体 `VNull`、无错误（null 直通双向下：父 null → 子 null）。
- 子选择集 = 对返回 `VMap` / `VList(VMap)` 的投影：子字段先查注册表（`ChildType.field` 键），miss 则从父 VMap 按名取值（投影语义，不强制每个子字段注册 resolver）。
- **mutation 原子性**：每个操作文档一次 `pool.with_transaction`（文档内全部根 mutation 字段同一 Transaction 面）；任一根字段错误 → callback `Err` → 整文档回滚 → 响应 `data: None` + "transaction rolled back" 错误。

## 2. 查询文档 parser：lex-reuse 决策与接受/拒绝面

**词法面决策：复用 `graphql_schema` 导出的 `lex`**（不另持 lexer）。执行时验证记录：其 `Token` 集（`TIdent/TInt/TFloat/TString/TLParen/TRParen/TLCurly/TRCurly/TColon/TEq/…`）完整覆盖心形所需 `{ } ( ) : = 名称/标量`；逗号按 GraphQL 语义跳过（W9 lexer.mbt 实测）。`lex(src, errs)` 的错误数组非空即转译 `DocErr`（词法错误带原始 pos）。

接受面：`query { field { sub } }` / `mutation` 同形；`field(arg: literal)`（Int/Float/String/true/false/null/enum-name 字面量）；嵌套选择集。

显式拒绝面（每类 ≥1 测试）：

| 输入形 | 拒绝路径 |
| --- | --- |
| 变量 `query ($x: Int) { … }` | `$` 词法面 `TIllegal` → `DocErr` |
| fragment `…f` / 内联 fragment | `…` 词法面 `TIllegal` → 同路径 |
| directive `@x` | `@` 词法面 `TIllegal` → 同路径 |
| 别名 `alias: field` | 选择集上下文 `TColon` → `DocErr("aliases not supported")` |
| 操作名 `query Q1 { … }` | 关键字后 `TIdent` → 显式拒绝（心形仅匿名操作） |
| 空选择集 / 尾随内容 / 非法枚举外结构 | parser 结构检查 |
| 负数字面量 `age: -1`、列表字面量 `[1,2]` | 无 `-` token / `GValue` 无列表变体（承袭 W9 词法面口径，residual 登记 §7） |

## 3. 校验器规则（`validate(GDocument, QOperation)`）

根类型约定：query → `Query`、mutation → `Mutation`（W4 §2.2）。逐字段规则（错误带点分路径）：

1. **字段存在**：未知字段 → `unknown field \`x\` on type \`T\``（path 如 `user.wat`）。
2. **argument 名匹配**：未知参数 → error；提供参数字面量与 schema 参数类型匹配（`GValue` 六变体 ↔ 内建五标量；`Int` 字面量向 `Float` 协变；枚举值须在枚举定义值集内；列表/输入对象字面量不匹配——心形排除）。
3. **必填匹配**：schema 参数为 `TNonNull` 且无默认值且未提供 → `missing required argument`；提供 `VNull` 给非空参数 → type mismatch。
4. **默认值回填**：schema 参数默认值在校验期回填进参数包（实测：`users` 不带参数 → `limit=10`/`offset=0`）。
5. **选择集形态**：对象类型字段必须带非空子选择集；叶子（内建标量/schema 枚举）不得带子选择集。
6. **类型引用存在**：字段类型具名引用（非五标量）必须在校验文档中有 `type`/`enum` 定义。

校验树 `VField{ parent_type, name, args, field_type, children, path }` 供 executor 直接消费（不重复查 schema）。

## 4. 注册表 API（`registry.mbt`）

```moonbit
pub type ResolverFn =
  async (&@pgpool.GenericClient, Map[String, @gql.GValue]) -> Result[@vae.Value, String] raise

pub fn ResolverRegistry::new() -> ResolverRegistry
pub fn ResolverRegistry::register(self, key : String, fn_ : ResolverFn) -> Result[Unit, String]
pub fn ResolverRegistry::lookup(self, key : String) -> ResolverFn?
pub fn ResolverRegistry::size(self) -> Int
```

- 键 = `"<Type>.<field>"`（`Query.users`、`Mutation.createUser`…）——state_machine `PredicateRegistry` 同构映射（W5 §5.1 第 3 层），**差异点：duplicate-reject**——`register` 对已存在键返回 `Err("duplicate resolver registration: …")`，不做 state_machine 的静默覆盖（plan Phase 1 显式要求冲突注册报错）。
- lookup miss = fail-closed：executor 上报 `no resolver registered for \`Type.field\``；`check_root_resolvers(doc, q, reg)` 提供校验阶段反查（Query/Mutation 根字段必须已注册）。
- 首参 `&@pgpool.GenericClient`（对象类型）由 executor 注入：query = pool 会话面、mutation = 文档级 Transaction 面——resolver 自身无连接管理职责。

## 5. postgres resolver 结构（`users.mbt` + `adapter.mbt`）

- 表 DDL：`id bigserial primary key`（int8 ↔ `Value::VInt(Int64)` 通道）、`balance numeric(12,2)`。
- **读路径 = SqlDesc 投影全链**：`@eql.Select`（columns/where/order_by/limit）→ `gen_sql(Postgres)` → `?`→`$n` 重写 → Value 装箱 → 真库查询 → 按 `USER_SHAPE`（每列期望变体）解箱回 `@vae.Value`。
- **写路径 = 原生参数化 SQL + Value 绑定**（INSERT/UPDATE/DELETE 超出 eql_subset Select 子集，W4 §4.2 边界裁决；`exec_values` 同样过 `?`→`$n` 通用适配，值永不进文本）。
- resolver 面：`Query.user(id)`（可空 miss 直通）、`Query.users(limit, offset)`（SqlDesc LIMIT/OFFSET 分页）、`Mutation.createUser`（insert + returning id + 回读）、`Mutation.updateUser`（动态 set 面、missing id → 业务 Err）、`Mutation.deleteUser`（affected 计数 → `VBool`）。
- 装配：`make_users_registry(table)` 宿主显式逐键 `register`（表名闭包捕获，测试每表独立注册表）。

### 5.1 W4 §5.2 / 03-data-access §6 缺口逐条裁决表

| # | 缺口（03-data-access §6） | W10 裁决 | 落点 | 重开条件 |
| --- | --- | --- | --- | --- |
| ① | numeric/DECIMAL 无内建通道 | **实现**：`DecText`（ToSql，Text wire 写定点字符串）+ `NumericDec`（FromSql，Text 直析/Binary base-10000 位组解码）双向 carrier，自 W7 pg_crud 移植 | adapter.mbt | 上游 postgres.mbt 内建 numeric codec 后可删自有 carrier |
| ② | 通用 `?`→`$n` 重写 | **实现**：`rewrite_placeholders`（单引号字符串字面量防御性跳过）+ `query_sqldesc`/`exec_values` 全链挂接 | adapter.mbt | postgres.mbt 原生支持 `?` 或 eql_subset 直接产出 `$n` |
| ③ | Driver trait async 化 | **实现（绕行裁决）**：不改同步 Driver trait，resolver 契约直接 async（`ResolverFn` async 签名），事务面压 `with_transaction`——同步三方法 Driver 在本包不被消费 | registry.mbt / exec.mbt | 出现非 postgres 第二驱动需要 Driver 抽象时再评估 async Driver trait |
| ④ | VList/VMap → 异质数组/结构化归一 | **显式不支持**：`box_value`/`unbox_row` 对 VList/VMap raise（异质列表无同质 `Array[T]` 通道；jsonb 列需 `@json.Json` 语义另立） | adapter.mbt | 出现 jsonb/hstore 列需求时按 `@json` 序列化通道单独小项重开 |
| ⑤ | UInt64 语义（execute 计数） | **窄化登记**：`execute` 返回 `UInt64` 保留原值与 0/1 比较（`affected == 1UL`），不入 `@vae.Value`（Value 无 UInt 变体，不为此扩 Value 面）；溢出语义不适用（计数只做等值比较） | users.mbt `user_delete` | Value 需要承载任意行数计数时重开（加 VUInt 变体属 value_and_errors owner） |
| ⑥ | 时间类型双端缺口 | **显式不支持**：postgres.mbt 无时间类型 codec 且 `@vae.Value` 无时间变体（双侧同步缺口，W3 §6.3 第 5 条原文），本包 users 表不含时间列 | —（双侧） | 双端任一侧补时间类型后同步重开（需同时动 driver carrier 与 Value 变体） |
| ⑦ | 跨库 Bool 不对称 | **登记不实现**：postgres.mbt Bool 双向内建（本包唯一驱动，不受影响）；sqlite3 Column 无 Bool 的不对称登记为跨方言类型矩阵输入（W3 §6.3 第 4 条），W10 不引入第二驱动 | — | 引入 sqlite 第二驱动时需 VBool→Int 降级适配 |
| ⑧ | 事务边界压 `with_transaction` | **实现**：`execute_mutation_tx` = 每操作文档一次 `pool.with_transaction`；根字段错误整文档回滚（真库回滚断言数据不变） | exec.mbt | 嵌套子事务需求 → savepoint 面（W3 §3.3）另立 |

## 6. 测试矩阵（实测）

命令：`cd examples/web/graphql_exec && moon test --target <t> -p entropy-cloud/nop-moonbit/examples/web/graphql_exec`（真库 PostgreSQL 17.9 @127.0.0.1:5432/web_frameworks_w7，`PG_EXEC_URL` 可注入）。

| target | 结果 | 测试数 |
| --- | --- | --- |
| native | ✅ 全绿 | 7 |
| wasm（classic，moonrun 宿主 socket/TLS） | ✅ 全绿 | 7 |
| js / wasm-gc | ❌ 不适用 | —（live-I/O 链不编译，承 W3 §4 切分线与 pg_crud 后端矩阵口径） |

7 个测试（离线 4 + 真库 3，唯一表名隔离；第 4 项离线测试为 W11 收口补齐的 `check_root_resolvers` 覆盖，此前登记为无测试残留）：

1. `querydoc parser`（离线）：心形正例 ×2 + 变量/fragment/别名/操作名/空选择集/尾随拒绝 ×6。
2. `validator`（离线）：正例 ×3（含默认值回填、嵌套对象路径）+ 负例 ×7（未知字段/必填缺失/未知参数/类型不匹配/缺子选择集/叶子带子选择集/嵌套未知字段带点分路径）。
3. `registry`（离线）：register/lookup/size + duplicate-reject。
4. `end-to-end query`（真库 `wb_gql_users_q`）：mutation 造 5 行 → get（VDec 1.50 定点回读）/miss VNull 直通/分页三边界（offset 0/4/100）/校验负例端到端/空注册表 fail-closed。
5. `mutation 事务`（真库 `wb_gql_users_m`）：多根字段同一事务提交（create×2+update+delete → 计数 1）/回滚数据不变（createUser+updateUser(missing id→业务 Err) → 整文档回滚，计数不变）/重做成功/query 文档误入通道拒绝。
6. `psql 复核`（真库 `gql_exec_proof`）：mutation 落库后**数据有意保留**，psql 侧独立查询复核（实测：`w10-gql-exec-proof | 42 | t | 7.25`——VDec 定点经 numeric 精度无损落库）。

`moon check --deny-warn` exit 0。

## 7. 边界与 residual

- fragment/变量/别名/操作名/列表与负数字面量：parser 显式拒绝（§2 拒绝面）；重开条件承 W4 §2.3（fragment 按「AST 变换」单独小项）。
- subscription/内省/federation：W4 排除清单，不进 W10。
- moonback HTTP 绑定：W8 已证 dual-scheduler 互斥（moonback=core/async + postgres=standalone async 同进程崩溃），executor 暂无 HTTP 面；重开条件 = postgres.mbt 迁 core/async 或进程外隔离裁决。
- 单一操作文档：多操作文档 + `operationName` 选择不在心形面（显式拒绝操作名即排除）。
- mutation 根字段为顺序求值（单 Transaction 面天然串行，GraphQL spec mutation 串行语义满足）。
- `balance` 标量：schema 以 `Float` 声明；出口侧 Value 通道保 `VDec` 定点（leaf 标量不参与运行期类型检查，W4 白名单面）；入参 Float 字面量经 Double 到达、`double_to_dec2` 四舍五入收窄 scale 2——Float 字面量精度边界登记为 residual。
