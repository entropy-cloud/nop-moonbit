# 推荐方案总纲：分层架构裁决（W5 / M2-WI5）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W5（用户 2026-12-24 目标）
> Evidence: 本地语料 `~/ai/moonbit/`（只读；子根 `~/ai/moonbit/official/`、`~/ai/moonbit/community/`、`~/ai/moonbit/ecosystem/`）。文中路径均为相对语料根的真实路径；禁引 `_tmp/`、`target/`、`build/`。本仓库复用资产路径均为 `examples/prototypes/` 下实存文件。
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：本文是 W1–W4 的裁决聚合层，不重做语料深读——凡承袭结论一律显式标注「承袭 W<n> 结论」并给章节锚点；**仅 §3 的新取证断言（moongql/moonasgi 依赖面）为本次 grep 实证**，逐条带语料路径与出处（§8 清单 N1–N6），不凭记忆。

## 1. 裁决总览表（定稿文本基础，供 coordinator 采纳 roadmap「Recommended Implementation」节）

| 层 | 推荐 | 一句话理由 | 后端面 |
| --- | --- | --- | --- |
| HTTP 服务骨架 | **moonback 0.9.0**（`~/ai/moonbit/official/moonback`） | 唯一官方仓、唯一有统一 404/500 边界 + 优雅停机 + Module DI + WebSocket 升级的选项（承袭 W2 §7） | native + classic wasm（js 无服务端、wasm-gc 不可用；承袭 W2 §6.5） |
| 路由 | **moonback 内建 trie**（`:id` 参数 / `*rest` 通配 / RouteConflict / per-path fallback） | http_router 与 moonback 不可叠加（W2 §6.6 硬约束），选 moonback 即路由随骨架走；405 语义 moonback 侧自建（小成本） | 同上 |
| GraphQL | **自研子集**（W9 schema parser + W10 executor/resolver） | moongql 复用与混合均被 §3 否决：依赖重量失控（moonasgi + standalone async + 12 包）且语料内无 live 传输适配 | 自研面后端无关（离线单测任意后端，含 wasm-gc）；live 挂接面随骨架 native+wasm |
| 数据访问 | **postgres.mbt**：常规服务用 pgpool，低并发/脚本用 client；SQL 投影复用 eql_subset `SqlDesc` | client FIFO 串行 vs pgpool 跨会话并发（承袭 W3 §2.3）；SqlDesc 即 ORM 投影层，不做全功能 ORM（承袭 W4 §4） | client/pgpool native+wasm（classic）；wasm-gc 无 live 连接；`protocol` 全后端离线可用（承袭 W3 §4） |
| IoC | **显式注册表编译期装配**：App 级依赖用 moonback `TypedKey` DI；请求级状态走 `Context::set_userdata`；GraphQL resolver 用 `"<Type>.<field>"` 字符串键注册表（`state_machine` PredicateRegistry 范式） | 无反射约束下已验证的唯一范式族；三者同构（承袭 W2 §3.5、W4 §3.2） | 范式本身后端无关 |
| 横切面 | moonback `Middleware((Handler)->Handler)` 声明序链；logging/CORS 缺口自建或采 otelmoonback（native-only） | 官方中间件仅 4 个 unstable 目录 + `cancel_on_shutdown`；moonback 500 路径无日志（W2 §3.6） | otelmoonback 声明 `supported_targets = "native"`（承袭 W1 §3.7） |

## 2. HTTP 服务骨架层 + 路由层裁决

### 2.1 候选与结论

候选三案承袭 W2 §5 对比表（签名/中间件/错误处理/后端面逐维度已深读，不重复）：

- **A. 裸 core/async http** — ❌ 否决（作示例骨架）。理由：无中间件抽象（W2 §1.4 逐行核对两版 mbti）、无路由、无统一错误边界；横切面全自建。保留价值：它是 B/C 的公共底座，且 passthrough 模式是代理/协议升级场景的唯一选项（W2 §1.3）——示例矩阵（W6–W8）无此类场景。
- **B. core/async http + http_router** — ❌ 否决（作主骨架）。理由：①与 moonback **不可叠加**（moonback handler 拿不到 `ServerConnection`，`Context.conn_info` 为 priv，W2 §6.6 硬约束），即「moonback + http_router 路由」不成立，路由必须二选一；②无 WebSocket/DI/优雅停机，全要自建；③ pre-1.0（README L9-11 兼容性声明，W2 §7）；④ native-only 声明虽判定 wasm 为保守收窄（W2 §6.4），但那只是「可放开」，不是选它的理由。保留价值：405 自动语义（`allowed_methods`）与 trailing-slash redirect 是其独有面，且 wasm 可构建性列入 W6 低成本实测项（W2 §6.4 移交，一行 targets 放开 + 一次构建验证）。
- **C. moonback** — ✅ **推荐**。理由：官方仓（唯一）；统一 404/500 边界 + 优雅停机（`stop_timeout` 宽限 + `cancel_on_shutdown`，W2 §3.2）；`Middleware` 纯函数链 App 级 + per-route 双层（W2 §3.3）；TypedKey DI 与本仓库 IoC 范式同构（W2 §6.7）；WebSocket 升级一等公民（`Responder::upgrade`）；与 warren/rabbita 全栈契约直接对接（W8 输入，W2 §6.8）。

### 2.2 选 moonback 的已登记代价（接受项）

1. **405 语义缺口**：moonback 无内建 405 自动语义（W2 §3.4），http_router 才有。自建成本低（Route miss 时反查 trie 收集方法集，W2 §6.6 给出方向），归入 W6 示例的实现要点（§7.1）。
2. **日志中间件缺口**：moonback 500 路径 `// TODO: log the error`（W2 §3.6）；官方 `unstable_logreq` 是实验目录。W6–W10 示例以自建薄 logreq 中间件带过，不作为框架否决理由。
3. **experimental async 依赖**：moonback 经 `allow-experimental-packages` 引 core/async（W2 §3.1），接受该上游成熟度风险。
4. **moonhttp HTTP/3 出矩阵登记**（承袭 W2 §6.2 移交）：HTTP/3 格式层完整但 core/async socket 无 QUIC 栈，在 async 生态补齐 QUIC 前不进推荐矩阵；HTTP/2 格式层可作长连接/压测场景的候选叠加层，示例矩阵不采用。
5. **js 后端无服务端**（承袭 W2 §1.5/§6.9）：`server.mbt` targets 仅 native+wasm，js 仅 HTTP 客户端——直接改写 W6 的验证形态（§7.1）。

## 3. GraphQL 层必答裁决：复用 moongql vs 自研子集 vs 混合

### 3.1 新取证先行（本节事实基础，全部为 W1–W4 未覆盖的新断言，逐条见 §8 N1–N6）

W4 §1.2 已实证 moongql 0.12.8 能力面（code-first、SDL print+parse、subscription、federation、dataloader、IDE、全后端声明）。本次裁决补充取证其**依赖与挂接面**（均为 grep 实证，路径与命令见 §8）：

- **N1**：moongql 根 `moon.mod` import 块声明 **15 个依赖**，含 `moonbitstack/moonasgi@0.14.2`、`moonbitlang/async@0.22.11`（standalone 版）、`moondb@0.4.6`、`moonorm@0.13.0`、`moonkart@0.2.8`、`moonmcp@0.3.0` 等。
- **N2**：`src/server/pkg.generated.mbti` import 块绑定 `moonbitstack/moonasgi/{http,spec,ws}`——`graphql_handler` 的 `@http.Request/@http.Response` 来自 **moonasgi**，不是 core/async/http（**修正 W4 §1.2 的「core/async http 形态」表述**：签名字面同形 `(@http.Request) -> @http.Response`，但 `@http` 命名空间不同源，不可与 moonback/core-async 类型互赋——判定逻辑承袭 W2 §1.1「同名不同源不可混用」）。
- **N3**：moonasgi README L22 明文「Nothing here owns a socket」、L44 TestClient「No socket, no async runtime, no server」；grep moonasgi 全包无 `run_forever`/core-async http 适配——语料内**不存在** moonasgi→core/async http 的现成传输适配层。
- **N4**：moongql 的 HTTP/WS 示例（`src/examples/22-http-server`、`23-graphql-ws`）均经 `@moonasgi.TestClient` 进程内驱动，无 live server 示例。
- **N5**：`moonasgi/src/dispatch/moon.pkg` 首部注释明文「Work around upstream moonc v1.0.0-rc1 + moonbitlang/async@0.22.11 wasm-gc scheduler global type mismatch」——moonasgi 自身记录了 standalone async 的 wasm-gc 调度器类型不匹配问题。

### 3.2 三案逐维度对比

打分口径：✅ 优 / ⚠️ 可接受有代价 / ❌ 差。能力面对照基线：W4 §1.2（moongql）与 W4 §2.2/§2.3（自研白名单/排除清单）。

| 维度 | 案一：复用 moongql | 案二：自研子集（W9/W10） | 案三：混合（moongql 协议面 + 自研 resolver 绑定） |
| --- | --- | --- | --- |
| **依赖重量** | ❌ N1：15 包传递依赖；`moonbitlang/async@0.22.11`（standalone）与推荐骨架 moonback/http_router/postgres.mbt 全部绑定的 core/async **同名不同源**（W2 §1.1/§6.3），等于在同一个服务里引入两套 async 运行时类型体系 | ✅ 零新增依赖；W9/W10 只依赖本仓库既有 `value_and_errors`/`eql_subset` 原型与 moon 工具链 | ❌ moongql 全部依赖照单全收，再自加一层适配，比案一更重 |
| **后端面** | ⚠️ README 声明全后端（承袭 W4 §1.2），但 live 面落不到地：N3/N4 语料内无 socket 传输适配，示例止步 TestClient；N5 记录 wasm-gc 调度器类型不匹配 workaround | ✅ 自研面（parser/AST/SqlDesc 生成/Value 序列化）纯离线、后端无关（承袭 W3 §7.1 protocol 结论）；live 挂接面随骨架 native+wasm，与数据层切分线一致（W3 §4） | ❌ 同案一，且适配层自身还要过一遍后端验证 |
| **与 Value 出口契合** | ❌ resolver 契约是 `@json.Json`（W4 §1.2/§3.4）——`VDec` 定点精度在出口处塌缩为 Double 语义，W3 §6.3 numeric 缺口在 schema 侧的对偶被放弃；要保 `VDec` 只能 Value→Json 前置字符串化，破坏 GraphQL 标量类型 | ✅ resolver 直出 `Value`（W4 §3.4），`VDec`/`VInt(Int64)` 精度贯穿；`Value::to_json` 只在响应出口边界转换 | ❌ 混合案下 resolver 若按 moongql 契约返回 Json 则精度问题同案一；若自建 Value 契约则 executor 是 moongql 的、契约却不是，等于两者都改 |
| **与 IoC 注册表范式契合** | ⚠️ moongql `Resolvers::field(Self, String, String, ...)` 显式 (类型,字段) 注册表与范式同族（W4 §3.2），但装配面在其 API 内，`permission`/`resolve_type` 等槽位语义由它定义；DI 另有 `moondi`（N1）——本仓库范式要在其槽位体系内「寄居」 | ✅ `"<Type>.<field>"` 键 + 函数别名 + fail-closed lookup 直接承袭 `state_machine` PredicateRegistry（W4 §3.2 逐符号取证）；schema 校验阶段反查「字段是否有 resolver」的编译期后最早错误面由自己掌握 | ❌ 两套注册表并存（moongql Resolvers + 自研绑定层），范式分裂 |
| **维护风险** | ⚠️ 上游活跃（v0.12.8，2026-12-21，承袭 W4 §1.2）是加分项，但 0.x minor 间破坏性变更风险与 moonback 同级；依赖树 15 包的联合漂移面由我方承担；W4 未对其做实现层深读，黑盒程度高 | ⚠️ 自研面由我方终身维护，但规模受 W4 §2.2 白名单硬约束（type/field/argument/非空/列表/enum），且全部离线可测（W4 §7.1），风险有界 | ❌ 适配层是第三方两套 API 间的自建桥，两侧任一升级即断，维护面最大 |

### 3.3 结论

**裁决：GraphQL 层 = 自研子集（案二）**。五维度中，依赖重量、Value 出口契合、IoC 范式契合三案二胜出且差距是结构性的（N1/N2 的 standalone-async 类型冲突与 Json 精度塌缩不可通过适配消除）；后端面案二不劣于案一（案一的全后端声明在 N3/N4 面前落不到 live 场景）；维护风险是案一/案三唯一占优的维度，但自研风险受白名单规模与离线测试策略双向封顶（W4 §7.1），且教学/掌控性正是 roadmap W9/W10 的立项意图（W4 §2.1「有意收窄」定性维持）。

**对 moongql 能力面的逐条否决记录**（应 W4 §2.4 要求，不以「不知其存在」为由）：subscription/federation/dataloader/IDE 能力实存且完整，但对 W6–W10 示例矩阵为零需求（无订阅/多服务/批量加载场景）；其代价端（15 包依赖、standalone async 类型冲突、Json 出口、适配缺口 N1–N4）在本仓库的骨架与数据层选型下全部兑现为结构性成本。能力优势不抵代价，否决成立。

**W9/W10 工作项影响：不变**。裁决与 roadmap 自研前提一致，无重开：W9 仍按 W4 §2.2 白名单做 schema parser、W10 仍按 W4 §3 executor/resolver + W3 §6 六项缺口清单消化。`00-index.md` §2 路由表 W9/W10 交付物措辞无需改动（本次核对：现有措辞「GraphQL schema 子集 parser」「executor + resolver 绑定（IoC 显式注册表）」与裁决一致）。W4 §5.2 的「Driver/占位符/codec 三项认领面转移至 moongql @moondb 体系」**不触发**（转移前提是选复用/混合）；重开触发条件维持 W4 §2.2/§2.3 逐项登记不变。

## 4. 数据访问层选型

### 4.1 postgres.mbt：client vs pgpool 选型指引（承袭 W3 §2.3 接口差异表，不重复）

- **用 client（FIFO 单会话）**：脚本/迁移/单连接低并发、需要精确控制事务三态裁决演示（`CommitRolledBack`/`CommitOutcomeUnknown`，W3 §3.2）；生命周期模板 `create → executor.run + ready()`，关闭用 `defer close()` 同步幂等档（W3 §1.2）。
- **用 pgpool（并发池）**：任何被 web 服务并发调用的访问面。普通方法自动 checkout/归还；显式持有走 `with_session`；事务回调压 `with_transaction(Result[T,E])`（Ok 提交/Err 回滚，W3 §8 W7 条目）；归还默认 `DISCARD ALL` 复位（W3 §2.2）——resolver 内不缓存跨请求 Session 句柄。
- **驱动无关挂接点**：`GenericClient` trait（W3 §2.3 末条）是 W10 SqlDesc 适配层的落点。

### 4.2 SqlDesc 投影层复用结论（承袭 W4 §4，重申边界）

- `SqlDesc{sql, values}` + INV-S6（值永不进 SQL 文本、`?` 计数==values 长度）即 ORM 投影层；resolver 把「schema 字段 + arguments」翻译为 `Select` → `SqlDesc`。
- INSERT/UPDATE/DELETE/JOIN 超出子集（`ast.mbt` L54 注释自证）；W7 写操作走原生 SQL 文本 + Value 绑定（W4 §4.2 边界表），不扩张 SqlDesc。
- 不做全功能 ORM：moonorm/moongql-orm 已存在，需要即采不自研（W4 §4.2 第 1 条）。**本次裁决后注记**：moonorm 亦随 moongql 依赖树入镜（N1），但其 `@moondb` 驱动体系与 postgres.mbt 是两条数据面——本裁决不采纳 moonorm，理由同 §3.3（依赖重量与 standalone async 冲突同源）。
- **W3 §6 六项缺口认领：全部留在 W10**（无转移，因 §3 裁决为自研）：`?`→`$n` 重写、Driver async 化、`VDec` numeric codec、异质列表/Map 归一、时间类型双端缺口、事务边界压 `with_transaction`（W3 §6.1–§6.3 逐条）。

### 4.3 sqlite3.mbt 定位

仅作测试夹具/本地缓存候选，不进 W6–W10 示例主线：无事务 API、`Column` 无 `Bool`、wasm 走 moonrun-only 宿主导入（承袭 W3 §5/§7.2）。跨方言 Bool 不对称登记为 W10 类型矩阵输入（W3 §6.3 第 4 条）。

## 5. IoC 层定稿：显式注册表编译期装配

### 5.1 范式定稿

无运行期反射约束下的唯一已验证范式族（承袭 W2 §6.7、W4 §3.2）：**编译期显式装配、运行期查表、miss 即 fail-closed**。三层适用分界：

| 注册面 | 键 | 装配时机 | 依据 |
| --- | --- | --- | --- |
| App 级依赖（DB 连接池、配置、服务实例） | moonback `TypedKey[T]`（自增 Int32 身份 + box/unbox） | `Module` 初始化闭包内 `provide`，重复 provide 抛 `DependencyError` | W2 §3.5 第 1 层 |
| 请求级状态（鉴权用户、trace 上下文） | 同一 `TypedKey[T]` 机制，落 `Context::set_userdata` | 中间件链内写入、handler 内读取 | W2 §3.5 第 3 层 |
| GraphQL resolver | `"<Type>.<field>"` 字符串键 + `ResolverFn` 函数别名 | 宿主显式 `register`（`default_registry` 形），schema 校验反查 | W4 §3.2（`state_machine` `PredicateRegistry` 同构映射） |

- `state_machine` 谓词注册表（`examples/prototypes/state_machine/state_table.mbt` L61-149）与 moonback TypedKey 的差异仅在键类型与容器（不可变 SortedMap vs Map），范式同族——**不做第三种注册表机制**，避免范式分裂。
- **适用分界判据**：生命周期是 App 级 → TypedKey DI；是请求级 → userdata；是「schema 派生的静态绑定面」 → 字符串键注册表（编译期装配后不再变）。

### 5.2 配置变更 = 重编译口径

本裁决采用**配置变更=重编译**口径：装配面（Module 闭包、resolver 注册表、TypedKey provide 清单）全部是 MoonBit 源码级常量，运行期不提供热重载/外部配置注入通道；环境差异（端口、DSN）经环境变量传入装配闭包（warren `WARREN_*` 契约即先例，W2 §4.2），但依赖拓扑与 resolver 清单变更必须走重新编译。理由：无反射约束下运行期改装配等于放弃类型安全注册表（`DependencyError`/fail-closed lookup 均以编译期装配为前提）；代价是「改配置重跑构建」，在本项目的原型/教学定位下可接受。此为本次裁决的设计决策 [S]，非语料事实。

## 6. 后端总矩阵：整栈组合

切分线根因承袭 W3 §4（native=C stub / classic wasm=moonrun 宿主导入 / wasm-gc 两条依赖链均不参与编译）；moonback 后端面承袭 W2 §6.5（随 core/async：native+wasm）。moongql/moonasgi 行含 N5 新证。

| 组合 | HTTP 骨架 | GraphQL（W9/W10 自研面） | 数据访问 | IoC/横切面 | 判定 |
| --- | --- | --- | --- | --- | --- |
| **整栈 native** | ✅ moonback（preferred_target） | ✅ 全部 | ✅ postgres.mbt client/pgpool（TLS/SCRAM 全量，W3 §1） | ✅ 全部 | **主开发/验收后端**（W6–W8 默认） |
| **整栈 classic wasm** | ✅ moonback（server.mbt 含 wasm；宿主为 moonrun 类运行时，W2 §1.5） | ✅ 全部（自研面后端无关） | ✅ postgres.mbt（`supported_targets = "native+wasm"`，W3 §1.1；socket/TLS 走 moonrun 宿主导入，W3 §4 第 2 条） | ✅ 全部 | **可部署备选**（warren `cmd/server` 默认产物即 wasm，W2 §4.3）；sqlite3.mbt wasm = moonrun-only（W3 §7.2.1） |
| **wasm-gc** | ❌ core/async 服务端不可用 | ⚠️ 仅离线层可编译可测：parser/AST/SqlDesc 生成/`Value::to_json`/`protocol` 编解码（W3 §4 结论 + W4 §5.1）——mock Driver 单测任意后端含 wasm-gc | ❌ live 连接不可用（socket/TLS runtime 缺失，W3 §4） | ✅ 范式与注册表代码本身可编译 | **仅离线层**（单测/协议面），不做服务部署 |
| **js** | ❌ 无服务端（W2 §1.5/§6.9） | ⚠️ 同 wasm-gc 离线面 | ❌ client/pgpool 未声明 js | — | **仅客户端**（HTTP client `client.js.mbt`，W6 的 js 验证形态见 §7.1） |

### 6.1 未验证项登记

- http_router wasm 可构建性：保守声明判定成立（无 C stub，W2 §6.4），实测归 W6（一行 targets 放开 + 构建验证）——本裁决不依赖其结果（http_router 已否决为主路由），实测价值是矩阵完整性。
- moongql/moonasgi 在本仓库骨架下的实际可编译性：未实测（裁决已否决采用，无实测义务；N5 仅登记上游自述的 wasm-gc 问题）。

## 7. W6/W7/W8 示例实现要点（按本裁决）

### 7.1 W6 `examples/web/minimal_http/`（最小 HTTP 服务）

- 骨架：moonback `App(ctx => {…})` + `@moonback.listen` + `serve`（承袭 W2 §3.1 quick start 形）。
- 路由：演示内建 trie `:id` 参数与 `*rest`；自建 405 中间件/兜底（§2.2 代价 1 的落地）。
- 后端验证形态：**native 服务端 + js 客户端**组合（roadmap 原文「native+js 双后端」按 W2 §6.9 修正——js 无服务端）；native 主路径验收，js 侧用 core/async http client 打真实请求闭环。
- 附带实测项：http_router wasm 构建放开验证（§6.1），结果只进矩阵不改变主裁决。
- 中间件：自建薄 logreq（请求行 + 状态码 + 耗时）挂 App 级链，演示声明序 compose（W2 §3.3）。

### 7.2 W7 `examples/web/pg_crud/`（真实 PostgreSQL CRUD）

- 连接模板（承袭 W3 §8）：`Pool::create` + spawn executor + readiness 确认；业务访问全走 `with_session`/`with_transaction`。
- 事务演示三分支：`Ok` 自动提交、`Err` 自动回滚（pgpool `Result[T,E]` 形）、client 侧 `CommitRolledBack`（三态裁决的可观测分支，W3 §3.2）。
- 读路径演示 SqlDesc 投影（`Select` → `?` 占位符 → PgAdapter `?`→`$n` 重写 + Value 装箱 `&ToSql`）；写路径用原生 SQL 文本 + 参数绑定（§4.2 边界）；`VDec` 字段现场演示 numeric codec 缺口的 Text codec 解法（W3 §6.3 第 1 条）。
- IoC：池实例经 moonback TypedKey `provide`，resolver/handler 经 `require` 获取（§5.1 第 1 行的实例化）。
- 并发演示：两个并发 `with_session` 请求证明 FIFO 单 client 不够、pool 必要（W3 §1.3 vs §2）。

### 7.3 W8 `examples/web/fullstack_notes/`（fullstack 参考，notes 形态）

- 基线契约（承袭 W2 §4.2/§6.8）：warren `WARREN_*` 环境变量 + rabbita `Server::Server(api~, assets?)` + Dev 注入 reload 脚本；`warren build` 产物矩阵（server wasm 默认 / `--server-target native` / `--bundle` native 单可执行喂 `unstable_static.from_assets`）。
- 骨架升级：fullstack-moonbit 参考示例依赖旧坐标 `hackwaly/moonback@0.8.1` + `moonbitlang/async@0.21.0`（W1 §3.10）——notes 记录升级到 `moonbitlang/moonback 0.9.0` + core/async 的改动面（改名坐标、`Request`→`(Request, Responder)` handler 形、DI 接 TypedKey 现行 API），**并点名 §3 N1 的教训**：依赖树里 standalone async 与 core/async 混用是真实风险面（moonasgi/moongql 即现成反例）。
- 本示例按裁决不引入 rabbita 实现细节深读（非本 roadmap 范围），notes 只登记契约与升级路径。

## 8. 新断言取证清单（W1–W4 未覆盖、本文新引入的事实）

全部于 2026-12-24 在语料根 `~/ai/moonbit/ecosystem/moonbitstack/` grep/读文件实证，只读未写产物：

| # | 断言 | 出处（真实路径与位置） | 取证方式 |
| --- | --- | --- | --- |
| N1 | moongql 根依赖 15 包，含 `moonasgi@0.14.2`、`moonbitlang/async@0.22.11`（standalone）、`moondb@0.4.6`、`moonorm@0.13.0`、`moonkart@0.2.8`、`moonmcp@0.3.0`、`moondi@0.1.1` 等 | `~/ai/moonbit/ecosystem/moonbitstack/moongql/moon.mod` import 块（逐行核对） | 读文件 |
| N2 | `graphql_handler` 的 `@http` 命名空间来自 `moonbitstack/moonasgi/http`（非 core/async/http）；server 包还 import `moonasgi/{spec,ws}` 与 `moonkart` | `~/ai/moonbit/ecosystem/moonbitstack/moongql/src/server/pkg.generated.mbti` import 块 + `graphql_handler` 签名行 | 读文件 |
| N3 | moonasgi 不持有 socket，语料内无其到 core/async http 的传输适配；TestClient 进程内驱动（「No socket, no async runtime, no server」） | `~/ai/moonbit/ecosystem/moonbitstack/moonasgi/README.md` L22、L44、L60「Running without a server」节；grep moonasgi 全包 `run_forever`/`async/http` 0 命中 | grep + 读文件 |
| N4 | moongql HTTP/WS 示例仅经 `@moonasgi.TestClient` 驱动，无 live server 示例 | `~/ai/moonbit/ecosystem/moonbitstack/moongql/src/examples/22-http-server/main.mbt`（`TestClient::new(@moongql.graphql_handler(...))`）与 `23-graphql-ws/moon.pkg`（仅 import moongql+moonasgi） | 读文件 |
| N5 | moonasgi 自述 standalone async@0.22.11 的 wasm-gc 调度器全局类型不匹配（upstream workaround 注释）；dispatch 测试 targets 为 native/wasm/js | `~/ai/moonbit/ecosystem/moonbitstack/moonasgi/src/dispatch/moon.pkg` 首部注释 + `options(targets: …)` 行 | 读文件 |
| N6 | moonasgi 0.14.2 自身依赖 10 包（`moonbitlang/async@0.22.11`、moonbase、mooncrypt、moondate、moonhttp、moonjson、moonregex、moonsync、moonurl、moonward、moonzip） | `~/ai/moonbit/ecosystem/moonbitstack/moonasgi/moon.mod` import 块 | 读文件 |

**修正登记（不改 W4 文件，非本计划 Target）**：W4 §1.2「HTTP 接入……（core/async http 形态）」的 `@http` 来源表述按 N2 修正为 moonasgi；签名形态描述不受影响，判定逻辑（与 core/async 同名类型不可互赋，W2 §1.1）不变。更正落盘移交 W4 owner / coordinator。

**承袭声明**：本文其余全部事实断言均为承袭——W1（矩阵 §2/§3 后端面与活跃度）、W2（§1.1/§1.4/§1.5 两版 async 与服务端 targets、§3 moonback 深读、§4 warren、§5–§7 路线对比与回签）、W3（§1–§4 client/pgpool/事务/切分线、§6 缺口清单、§7 回签、§8 移交）、W4（§1 现状、§2 自研范围、§3 executor/Value、§4 ORM 边界、§5 衔接、§7 测试策略与验收草案）——各处已标注锚点，未凭记忆新增任何语料事实。
