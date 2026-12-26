# 完成总结：MoonBit Web/服务框架 roadmap 收口快照（W11 / M4-WI11）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W11（deps: W6/W7/W8/W10 已交付）
> Related: [00-index.md](00-index.md)（WI 台账）、[05-recommended-architecture.md](05-recommended-architecture.md)（裁决总纲）、[08-fullstack-notes.md](08-fullstack-notes.md)（§3 dual-scheduler Decision）、`docs/roadmaps/moonbit-web-framework-roadmap.md`（Recommended Implementation 定稿节）、`docs/logs/2026/12-24-web-frameworks.md`（W1–W11 逐日记录）
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：本文是聚合快照，不重做取证——凡承袭结论一律标注来源章节锚点；测试计数为本轮 W11 重跑实测（2026-12-24），命令与原文见 §2。

## 1. 架构定稿快照（五层 + dual-scheduler 修订）

```
┌─ HTTP 服务骨架 ──── moonback 0.10.0（registry 解析；语料 0.9.0，漂移登记 06 §1）
│                      App/Module/TypedKey DI + 中间件声明序链 + 优雅停机；路由随内建 trie
│                      （http_router 与 moonback 不可叠加，W2 §6.6 硬约束；wasm 构建实测见 06 §5）
├─ GraphQL 层 ─────── 自研子集（W9 schema parser + W10 executor/resolver 注册表）
│                      moongql 复用/混合被 W5 §3 三案对比否决（依赖重量/Value 出口/IoC 契合三维度结构性胜出）
├─ 数据访问层 ─────── postgres.mbt 0.1.4（pgpool 并发 / client FIFO）+ SqlDesc 投影（INV-S6 值不进文本）
│                      ⚠ dual-scheduler 修订（W8 §3 Decision）：postgres.mbt 绑 standalone async@0.22.5，
│                      moonback 绑 core/async——同进程装配不可行（双向嵌套对称 SIGABRT 实测 +
│                      两套调度器/事件循环源码级根因）。moonback HTTP 面与 pgpool 的绑定
│                      **deferred**，重开条件见 §4 表第 1 行。
├─ IoC 层 ─────────── 显式注册表编译期装配（无反射约束下的唯一已验证范式族）：
│                      App 级 TypedKey DI / 请求级 Context userdata / GraphQL resolver
│                      "Type.field" 字符串键注册表（duplicate-reject 增强，W10 §4）；配置变更=重编译（W5 §5.2）
└─ 后端切分线 ─────── wasm-gc 无 socket/TLS runtime → live 网络/数据库连接仅 native + classic wasm
                       （classic wasm 的 I/O 载体为 moonrun 宿主导入，W3 §4 源码级根因链）；
                       wasm-gc/js 仅离线面（parser/AST/SqlDesc/protocol 编解码）
```

**对 W5 原结论的修订（本 roadmap 唯一裁决级修订）**：W5 §6「整栈 native/classic wasm」矩阵中 moonback+postgres 同进程组合**不成立**。需要 db 的 web 服务场景下，当前上游形态的二选一：(a) 等 postgres.mbt 迁移 core/async（上游单调度器化）；(b) 进程外隔离（standalone async 侧独立进程，经 IPC/HTTP 桥接）。本 roadmap 示例矩阵按此分形交付：moonback 骨架示例（W6/W8）不接 pgpool；postgres/GraphQL executor 示例（W7/W10）不接 moonback HTTP 面。

## 2. 交付清单（12 文档 + 6 示例包，测试计数为本轮重跑实测）

| WI | 文档 | 示例包 | 本轮重跑（2026-12-24） |
| --- | --- | --- | --- |
| W1 | [01-ecosystem-matrix.md](01-ecosystem-matrix.md) | — | — |
| W2 | [02-server-models.md](02-server-models.md) | — | — |
| W3 | [03-data-access.md](03-data-access.md) | — | — |
| W4 | [04-graphql-orm-status.md](04-graphql-orm-status.md) | — | — |
| W5 | [05-recommended-architecture.md](05-recommended-architecture.md) | — | — |
| W6 | [06-minimal-http.md](06-minimal-http.md) | `examples/web/minimal_http/` | check ✅；`moon test --target native -p` → **5/5**（文档计数 6→5 修正登记 §5） |
| W6 附 | — | `examples/web/http_router_wasm_probe/` | check ✅；native `-p` → **1/1** |
| W7 | [07-pg-crud.md](07-pg-crud.md) | `examples/web/pg_crud/` | check ✅；native `-p` → **9/9**（真库） |
| W8 | [08-fullstack-notes.md](08-fullstack-notes.md) | `examples/web/fullstack_notes/server/` | check ✅；native `-p` → **4/4**（回环） |
| W9 | [09-graphql-schema.md](09-graphql-schema.md) | `modules/nop-graphql-schema/`（自 `examples/web/graphql_schema/` 提升，WI18 删除示例副本） | check ✅；native `-p` → **20/20**（四后端矩阵见 09 §6） |
| W10 | [10-graphql-exec.md](10-graphql-exec.md) | `examples/web/graphql_exec/` | check ✅；native/wasm `-p` → **7/7**（真库；W11 补 `check_root_resolvers` 测试 6→7，见 §4 表第 4 行） |
| W11 | 本文（11-closeout.md） | — | 全部 6 包 `moon check --deny-warn` exit 0；`moon test` 循环全绿（primary `-p` 分支，无回退） |

另有索引 [00-index.md](00-index.md)（状态台账）+ 本文 = 00–11 共 12 个文档。跨包累计本轮 native 面包级测试：5+1+9+4+20+7 = **46 tests, 0 failed**（2026-12-24 交付时点快照，`moon test -p` 包级口径；与整仓台账计数无换算关系，现行口径以 `docs/references/moonbit-guide-verification.md` 表头日期实跑为准）。

## 3. 后端约束切分线总表（承袭 W5 §6 + W3 §4，dual-scheduler 修订并入）

| 能力面 | native | classic wasm（moonrun 类宿主） | wasm-gc | js |
| --- | --- | --- | --- | --- |
| HTTP 服务端（moonback / core/async http） | ✅ | ✅ | ❌（server 类型不在编译面） | ❌（无服务端；仅 HTTP 客户端） |
| postgres.mbt live 连接 | ✅（TLS/SCRAM 全量） | ✅（socket/TLS 走 moonrun 宿主导入，W7 实测真库跑通） | ❌（socket/TLS runtime 缺失，整条依赖链不参与编译） | ❌（未声明） |
| GraphQL 自研面（W9/W10 离线层：parser/AST/校验/Value 序列化） | ✅ | ✅ | ✅（离线单测，W9 四后端 20/20） | ✅（同左） |
| GraphQL executor live 面（pool 挂接） | ✅（W10 真库 7/7） | ✅（同 postgres 行） | ❌ | ❌ |
| IoC/注册表范式代码 | ✅ | ✅ | ✅ | ✅ |
| **moonback + postgres 同进程** | ❌ dual-scheduler 互斥（W8 §3） | ❌ 同左 | — | — |
| warren 分发 | ✅ `--server-target native` / `--bundle` 单执行体 | ✅ 默认 `server.wasm`（bundle 接入后 in-tree wasm 构建互斥，见 §4 表第 2 行） | ❌ | ✅ 浏览器入口恒 js |

## 4. 遗留与重开条件汇总表（全 roadmap 残留收口）

| # | 残留 | 处置裁决 | 重开条件 |
| --- | --- | --- | --- |
| 1 | **W8 dual-scheduler 互斥**：moonback（core/async）+ postgres.mbt（standalone async）同进程不可行；moonback HTTP 绑定与 pool-TypedKey pool 实例接入 deferred | 维持 W8 §3 显式否决（本轮复核无新证据，不重开） | 满足其一：① postgres.mbt/pgpool 迁 core/async（上游单调度器化）；② 上游提供官方跨调度器桥正式 API；③ MoonBit 提供可用 OS 线程隔离 + 显式通道移交且 postgres 官方认可该宿主形态（[U]，未实测） |
| 2 | **W8 bundle 与 wasm 分发互斥**：`moonbit-community/bundle` 声明 `supported_targets = "native"`，接入即钉死 server 包 native | 维持：本示例以 bundle native 单执行体为主分发形态；wasm 产物结构以 W8 接入前实测清单为准（08 §4/§6） | 示例需要 wasm 分发回归时，拆独立 server 入口包（wasm 版不带 `moon.pkg.in`/bundle 依赖） |
| 3 | **W8 hydration 浏览器闭环无自动化**（W11 评估项） | **登记 residual（裁决：不补自动化）**。理由：`App::hydrate()` 的浏览器闭环（DOM diff 接管、`__rabbita_transcript` 消费）需真实浏览器驱动 MoonBit js bundle——本仓库 e2e 基建（flux-test-server）面向 React 渲染器内核驱动，不覆盖 MoonBit 浏览器产物；为此单建浏览器自动化基建超出本 roadmap 示例定位。JS 入口构建与 SSR 侧契约已自动化（4/4 回环）+ warren dev/build 注入面 live 断言，风险有界 | 仓库出现可驱动 MoonBit js/wasm 浏览器产物的 e2e 基建，或 rabbita 暴露可编程 hydration 观测面时，补 DOM diff 接管 + transcript 消费断言 |
| 4 | **W10 `check_root_resolvers` 无测试覆盖**（W11 评估项） | **补 1 测试（裁决：补测）**。新增离线测试「fail-closed root 反查 + 子对象字段投影豁免」：未注册 → 每根字段一条 `unregistered resolver` 错误；注册后反查通过；mutation 根同口径；子对象字段（投影语义）不报错。native/wasm 各 7/7 全绿，`moon check --deny-warn` exit 0（销账） | —（已销账） |
| 5 | W6 无真实端口 e2e smoke（`listen(port=3000)` 仅 live smoke 手测一次） | 登记 residual（低风险：handler 面已由回环 wbtest 覆盖，live smoke 2026-12-24 实测三路由全过） | 常驻 CI 引入端口监听型冒烟时并入 |
| 6 | moonback 无内建 405 自动语义（W5 §2.2 代价 1，W6 §3 登记） | 未实现（示例矩阵无场景） | 需要时按 W2 §6.6 方向落地（Route miss 反查 trie 收集方法集） |
| 7 | numeric Binary wire 16 位窄化头（W7 §5.1 实测登记） | 实测结论维持（两值交叉验证） | 上游 postgres.mbt 补官方 numeric codec 后以官方实现重验 |
| 8 | W4 §2.3 GraphQL 排除项（fragment/union/interface/subscription/federation/directive/输入对象/列表与负数字面量） | 各项排除理由与重开触发维持 W4 原文（fragment = 「AST 变换」单独小项；其余见 04 §2.3 表） | 按各自行内触发条件 |
| 9 | W10 类型缺口（VList/VMap 归一、时间类型双端、UInt64 入 Value、跨库 Bool 不对称） | 显式不支持/登记（10 §5.1 ⑤⑥⑦ 行） | 各自行内触发条件（jsonb 需 `@json` 通道单独小项；Value 变体扩展属 value_and_errors owner） |
| 10 | moonhttp HTTP/3 无 QUIC 底座（W2 §6.2 移交） | 不进推荐矩阵 | async 生态补齐 QUIC 传输层 |
| 11 | moongql/moonorm 复用重开 | W4/W5 裁决维持（自研子集），否决理由在案（W5 §3） | W4 §2.4 触发条件不变（如上游 moongql 出 core/async 传输适配 + Value 契约） |

## 5. 一致性检查与前提修正登记（W11 横向审计）

- **修正 1（roadmap Current Baseline 前提）**：W1「生态内无现成 GraphQL 框架（语料 grep 0 命中）」前提被 W4 §1 证伪——`ecosystem/moonbitstack/moongql`（0.12.8，活跃至 2026-12-21）实存，W1 取证 grep 未覆盖 `ecosystem/moonbitstack/` 包名面。W4/W5 对比裁决后仍维持自研（有意收窄），roadmap Current Baseline 该行已按此改写；裁决链 W4→W5→W10 无自相矛盾。
- **修正 2（01 状态标记）**：01-ecosystem-matrix.md Status 行 `🚧 调研中` 为漏更，改 `✅ 已交付`（00-index 与 roadmap 均已勾选）。
- **修正 3（06 测试计数）**：06 文档「6 个 async test」与包代码不符，实测 `moon test -p` 为 5——以包代码为准修正（W6 日志为 append-only 历史记录，不改写，本行即登记）。
- **术语一致性核对结论**：dual-scheduler 结论在 07 §8.1（运行时崩溃级证据）/08 §3（Decision 落盘原文：不可行、显式否决）/10 §7（互斥引用）三处为同一裁决的不同粒度引用，无矛盾，08 §3 为唯一权威原文；后端切分线措辞（wasm-gc 无 socket/TLS runtime → live 连接仅 native + classic wasm）跨 00/01/03/05/07/08 一致；注册表范式（显式注册表编译期装配、无反射、fail-closed）跨 02/04/05/10 一致。00-index 状态列 vs 各文档 Status 行核对：除修正 2 外全部一致。
- **示例命令抽查**：全部 6 包 `moon check --deny-warn` 循环 exit 0；`moon test` 循环（graphql_schema/graphql_exec/pg_crud/fullstack_notes/server/minimal_http/http_router_wasm_probe，primary `-p` 分支，无需回退）全绿；文档命令与实测一致。

## 6. 后续建议（W11 之后，非本 roadmap 承诺）

1. **moonback HTTP 绑定重开**：跟踪 postgres.mbt 上游调度器迁移；一旦单调度器化，按 §4 表第 1 行重开「moonback + pgpool 同进程」的 fullstack-with-db 参考示例（W7 §9 的 pool-TypedKey 装配机制面已就绪）。
2. **jsonb/时间类型支持**：jsonb 列经 `@json` 序列化通道单独小项（§4 表第 9 行）；时间类型需 driver carrier 与 Value 变体双侧同步补。
3. **独立 roadmap 候选「MoonBit Web 服务生产化」**：认证/会话层（moonback cookie + 持久会话存储）、观测性（otelmoonback native-only 面的补全）、CI 四后端矩阵固化（per-target 实测口径的自动化）、moonhttp HTTP/2 叠加层评估。
4. **wasm 分发双轨**：§4 表第 2 行拆包方案落地后，恢复 warren wasm 分发回归测试。
