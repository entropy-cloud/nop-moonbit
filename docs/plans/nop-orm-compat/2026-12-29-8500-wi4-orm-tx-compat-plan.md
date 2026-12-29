---
status: active
mission: nop-orm-compat
work-item: WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-8500-wi4-orm-tx-compat-plan 事务与读写分离兼容

> Source: `docs/roadmaps/nop-orm-compat-roadmap.md` WI4；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps WI2 ✓（状态机/session 已交付）+ data-service WI1 ✓ + parity WI1 ✓；Deliverable：事务/读写分离兼容证据。评审须对账已交付 nop-dao session 面（WI2/WI3）并锚上游事务语义实名文件。

## Current Baseline

- moon.work 62 members；orm WI1 ✓/WI2 ✓/WI3 ✓（CRUD/拦截器/session 状态机）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，评审者亲验为上游 HEAD `7ade1ff65c` 祖先，`git merge-base --is-ancestor` 通过）：nop-orm/nop-dao 事务语义，逐文件实名锚定见下方 Closed Adjudication (a)（注：上游无 `OrmSessionManager` 类名；`TransactionTemplate` 形实名真实存在 = `TransactionTemplateImpl`/`ITransactionTemplate`，按实名锚）。

## Closed Adjudication

（评审者冷启动探针已核，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）

- (a) 语义族 → 上游实名文件：
  - with_tx / 事务模板 / REQUIRES_NEW 传播：`nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/ITransactionTemplate.java`（L53 `runInTransaction(txnGroup, propagation, task)`，default REQUIRED）、`impl/TransactionTemplateImpl.java`（`runWithoutTransaction` 挂起/恢复；`TransactionPropagation` 传播 + 组事务 sub-transaction）、`nop-kernel/nop-api-core/src/main/java/io/nop/api/core/annotations/txn/TransactionPropagation.java`、`impl/DefaultTransactionManager.java` + `impl/TransactionRegistry.java`（注册表/挂起标记，可观察生命周期副作用）。
  - 注解事务面（`@Transactional`/`@Tx` 形）：`nop-dao/.../txn/interceptor/TransactionalMethodInterceptor.java`（读注解→`runInTransaction`）、`interceptor/TransactionServiceInterceptor.java`。
  - mutation 默认事务：`nop-service-framework/nop-biz/src/main/java/io/nop/biz/decorator/TransactionActionDecoratorCollector.java`（L53-55 `BIZ_ACTION_TYPE_MUTATION` → defaultTransactional）+ `decorator/TransactionActionDecorator.java`。
  - rollback / afterCommit：`nop-dao/.../txn/impl/AbstractTransaction.java`（L379/393 commit→afterCommit；L440 回滚路径；状态断言 fail-fast）；监听面 `ITransactionListener.java`。
  - `@SingleSession`：`nop-kernel/nop-api-core/.../annotations/orm/SingleSession.java` + `nop-persistence/nop-orm/src/main/java/io/nop/orm/interceptor/SingleSessionMethodInterceptor.java` / `SingleSessionServiceInterceptor.java`（ormTemplate.runInSession 包裹）+ `io/nop/orm/utils/SingleSessionFunctionInvoker.java`。
  - 只读路由 fail-safe：`nop-dao/src/main/java/io/nop/dao/jdbc/datasource/ReadWriteRoutingDataSource.java`（L109-110 PRIMARY/UNSET→写库 fail-safe；L131+ 副本冷却/半开探测）+ `ReadWriteHint.java`、`ReplicaChannel.java`、`IReadWriteLoadBalancer.java`。
  - 会话生命周期可观察副作用：`nop-persistence/nop-orm/src/main/java/io/nop/orm/session/OrmSessionImpl.java`（readOnly 判定/装配）。
- (b) DELIVERED vs DELTA：已交付 = `modules/nop-dao/src/session/orm_session.mbt` + `entity_state.mbt` + `entity_cache.mbt` + `cascade.mbt`（WI2 状态机/缓存、WI3 级联/dirty + `OrmRowLoader` 注入闭包）与 `modules/nop-biz/src/core/` CRUD 拦截器链（nop-biz WI3）；既有块零重做。DELTA（残留面）= `modules/nop-dao` 尚无任何事务边界面：with_tx 投影、mutation 默认事务语义、rollback/afterCommit 回调序、REQUIRES_NEW 传播、`@SingleSession` 复用、只读路由 fail-safe、事务事件序断言——全部为本计划新增，不动 session 状态机 API。
- (c) 证据形：事务边界 = 宿主注入闭包（延续 WI2/WI3 `OrmRowLoader` 先例形），注入记录面闭包记录 begin/commit/rollback 事件序（含 propagation 分支、afterCommit 仅成功注册、只读 hint→路由选择），断言为事件序可观察结果，不做真实连接。
- (d) 排除：真实 DB 连接/TLS/池/驱动 = 宿主（nop-db-schema-compat WI5 live 载体）；SQL 方言；其它 surface driver。见 Non-Goals + Deferred But Adjudicated。
- (e) 力度边界：单 work item（roadmap WI4）、单计划两 Phase、单结果面（nop-dao 事务语义契约 + 证据测试族）。

## Goals

- 增量落位（评审对账后定 DELTA——session 既有块零重做）：
  - with_tx/默认事务/rollback/afterCommit/REQUIRES_NEW 语义投影（事务边界=宿主注入闭包，先例形）。
  - `@SingleSession` 会话复用面；只读路由/fail-safe；连接与会话生命周期可观察副作用（事件序断言）。
  - 证据：事务语义契约测试族。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 DB 连接/TLS/池（宿主；db-schema WI5 live 载体）；SQL 方言；其它 surface driver。

## Task Route

- Type: `implementation`（事务语义契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dao && moon test --target all` |
| `moon-info` | `cd modules/nop-dao && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-29-8500-wi4-orm-tx-compat-plan.md` |

## Phase 1 — 事务契约 + 证据 + 全树验证

Targets: `modules/nop-dao/**`（评审定）, owner doc 状态同步, 本计划

- [x] Add: 事务/读写分离语义投影 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 事务契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 执行者侧交付落位（独立复审归 norm4-reverifier）：日志一节 + 计划回执。
- [x] Proof: 复审 pass；`plan-check` exit 0（Phase 2 归 norm4-reverifier 收口）。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0（Phase 2 归 norm4-reverifier 收口）。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-norm4-1-1 exit=0 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258
- pass moon-check-all exec-norm4-1-2 exit=0 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258
- pass moon-fmt exec-norm4-1-3 exit=0 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258
- pass moon-test-all exec-norm4-1-4 exit=0 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258
- pass moon-test-member exec-norm4-1-5 exit=0 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258
- pass moon-info exec-norm4-1-6 exit=0 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258
- pass age-docs exec-norm4-1-7 exit=0 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258
- pass plan-check exec-norm4-1-8 exit=0 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258
- payload dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258 base=3b74561d7dbc36a127c7d3e5549a8a495a7ec33a paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/persistence-and-orm.md","docs/plans/nop-orm-compat/2026-12-29-8500-wi4-orm-tx-compat-plan.md","modules/nop-dao/README.mbt.md","modules/nop-dao/moon.mod","modules/nop-dao/src/txn/README.mbt.md","modules/nop-dao/src/txn/interceptor.mbt","modules/nop-dao/src/txn/listener.mbt","modules/nop-dao/src/txn/moon.pkg","modules/nop-dao/src/txn/routing.mbt","modules/nop-dao/src/txn/single_session.mbt","modules/nop-dao/src/txn/txn.mbt","modules/nop-dao/src/txn/txn_wbtest.mbt"]

## Independence Record

- Plan author: lead · Plan review: norm4-plan-reviewer · Executor: norm4-executor · 复审: norm4-reverifier · Closure audit: norm4-closure-auditor（互异、冷启动；与 norm3/nmod3/nmod2/nmod1/ndsl5/ndsl4/neng4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-8500-wi4-orm-tx-compat-plan-1-6e2b81d4 to norm4-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-8500-wi4-orm-tx-compat-plan-1-6e2b81d4
  - 冷启动亲验：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 为上游 HEAD `7ade1ff65c` 祖先（merge-base --is-ancestor 通过）。
  - Closed Adjudication 五项（(a) 逐语义族实名文件上探针逐位核在、(b) DELIVERED/DELTA 对账 session 状态机已交付且 tx 面为残留、(c) 注入闭包事件序证据形、(d) 排除、(e) 单 work item 两 Phase）已补齐入计划并据此消除 Baseline 中 "上游无该类名则实名锚" 占位（`TransactionTemplateImpl` 实名真实在位）。
  - keys 与 project-context.md 一致（moon-check/-all/fmt/test-all/test-member/info/age-docs/plan-check）；`## Verification` 占位说明在位；Non-Goals + Deferred But Adjudicated 载体齐；norm4 五方（author/review/executor/reverify/closure-audit）互异且与 norm3/nmod3/nmod2/nmod1/ndsl5/ndsl4/neng4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异。

## Execution

- Executor: norm4-executor
- 2026-12-29：WI4 单轮交付（冷启动；上游 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 亲探 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`，Closed Adjudication (a) 逐语义族实名文件对账，WI2/WI3 session 交付面零重做）：
  - 新增 `modules/nop-dao/src/txn/`（五文件 + wbtest + README + moon.pkg）：`txn.mbt` `TxEvent`/`TxPropagation` 闭集/`TxResource` 注入 trait/`MockTxResource`/`TxTemplate::run_in_transaction`（INV-TX1~TX5：缺省 REQUIRED begin→commit|rollback→原错上抛；活跃 Join；同 group 子事务 Join 复用外层物理事务；REQUIRES_NEW Suspend→inner→Resume 全路径成对，内层失败 rollback 内层+恢复外层；NOT_SUPPORTED/SUPPORTS/MANDATORY/NEVER；`ETxNoActiveTransaction`/`ETxProhibited`）+ `run_in_txn`/`run_without_transaction` + `fire_after_commit`/`rollback_with_listeners`（INV-TX6，AbstractTransaction L379/393/440 事件序）；`listener.mbt` `TransactionListener` 注册面（注册序 = 触发序）；`interceptor.mbt` `TxAnnotation`/`transactional_method_intercept`/`transaction_service_intercept`/`BizActionType`/`default_transactional`/`transaction_action_decorate`（INV-TX7/TX8，TransactionActionDecoratorCollector L53-55 投影，nop-biz 源零触碰）；`single_session.mbt` `SingleSessionInvoker`（INV-SS1/SS2）；`routing.mbt` `ReadWriteRouter`（INV-RW1~RW3，L109-110 fail-safe + L131 冷却/半开）。
  - 证据 `txn_wbtest.mbt` 23 契约 test：缺省 REQUIRED 序/rollback 上抛/group Join/跨 group join/REQUIRES_NEW 全序/内层失败恢复/runWithoutTransaction/SUPPORTS 两分支/MANDATORY·NEVER fail-fast/afterCommit 成功序/AfterRollback 序/多监听序/@Tx 两分支/@Tx REQUIRES_NEW/服务级声明/mutation 默认事务/session 复用/close 重开/PRIMARY·UNSET fail-safe/负载均衡副本/冷却回落+半开恢复——全事件序断言，注入闭包承载边界，零真实连接。
  - 发布要件：txn 包 README、module README（包布局行 + 保真/降级表 3 行 + 包计数 34→57）、moon.mod description WI4 additive、owner doc `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md` §3 落位行、`moon info` mbti 再生（gitignore 生成物 tracked 零 diff）。
  - 门禁（全部复跑实测）：`moon check --deny-warn` / `--target all` / `moon fmt --check` exit 0；全树 `moon test --target all` exit 0——wasm 2220/2220 · wasm-gc 2181=2177+4 · js 2183/2183 · native 2225=2223+2（对基线 2177/2138=2134+4/2140/2182=2180+2 均匀 +43 = 本执行者 +23（txn 23→23 新增）+ 并行 nmod3 nop-rpc-model 在途 +20，零回退）；`node tools/check-test-counts.mjs 2220,2181,2183,2225` exit 0；成员级 `cd modules/nop-dao && moon test --target all` exit 0（txn 包 23/23×4 后端全绿）；`moon info` exit 0 且 mbti 无 tracked diff；age-docs 三检 / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 预期）/ `check-log-order` exit 0。
  - 偏差：①首轮门禁与并行 nmod3（nop-rpc-model NEW module，非本 touch surface）共窗——其 `method` 保留字中间态一度阻断 workspace check，其稳定后复跑全绿（exit 码均为最终复跑实测）；②工具链事实：`resume` 保留字→`tx_suspend`/`tx_resume`；trait 引用须 `&Trait`；`ref()` 保留字→可变字段 struct；③Phase 2 复审未自签——归 norm4-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-norm4-reverifier-1-bab373de（norm4-reverifier 冷启动独立，零编辑）：7 面源检+上游锚实位亲验全 pass（ITransactionTemplate L53 REQUIRED/AbstractTransaction L379-383 afterCommit 仅成功路径+L440 rollback/DecoratorCollector L53-55 mutation 默认事务/RoutingDataSource L109-110 PRIMARY/UNSET→write+L131+ 冷却半开；nop-biz 源零触碰 git 实证；全边界注入闭包零真实连接）；偏差①-③成立；实质抽查 4 项 pass（REQUIRES_NEW 内层失败事件序 [Begin,Suspend,Begin,Rollback,AfterRollback,Resume,Commit,AfterCommit] Resume 成对/rollback 后 AfterCommit 零触发/route(Unset)=write/close 幂等）；门禁复跑全 exit 0（2220/2181=2177+4/2183/2225=2223+2 逐位、成员、info 零 tracked diff、counts/log-order）；snapshot payload=bab373de2ac9d652da4fd5a91be79397fe027be55ecf10c113a174a2b97bdb6c base=3b74561——对执行者 4a54579e 漂移=共享 docs/logs 并发 append 归因披露，fixed-point 由收口时刻快照裁定
## Closure
- dispatch audit #audit-norm4-closure-auditor-1-dd1a4702 to norm4-closure-auditor
- accepted #audit-norm4-closure-auditor-1-dd1a4702: 2026-12-29 WI4 事务与读写分离兼容 冷启动独立收口审计 pass（norm4-closure-auditor 冷启动零编辑，五方互异，HEAD 3b74561）：snapshot 13 声明路径逐位复现 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258 base=3b74561（与 coordinator 快照 bit-identical；4a54579e/bab373de 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（REQUIRES_NEW Suspend→inner→Resume 成对含 errdefer 错误路径+内层回滚外层不受影响+原错误重抛；afterCommit 仅 Commit 成功后（L379/393/440 锚）rollback 路径仅 Rollback/AfterRollback；route(Primary|Unset)=write fail-safe+逐通道冷却+半开恢复；SingleSession close 幂等+close-then-invoke 重开；default_transactional(Mutation)=true/Query|Other=false（Collector L53-55 投影）nop-biz 零触碰 git 实证；全边界注入闭包零真实连接）；回执面 pass（8 pass 行+payload 行语法/落位、复审回执 #reverify-norm4-reverifier-1-bab373de、Draft pair 6e2b81d4 canonical、Executor 行、Independence 五方+23 前缀互异、log WI4 节、roadmap WI4 unticked post-commit、plan-check exit 0、receipt-format 4 plans 0 malformed、age-docs 三检）；复跑 moon check --deny-warn(239 tasks)/scoped fmt(nop-dao) exit 0、nop-dao js 2183/2183（含 txn 23/23）。roadmap WI4 勾选 post-commit（payload 外）。 payload=dd1a4702a0479eb6578e75fa97d20852bcb7c2682178b08dc8a4631a30733258 ownership=whole-files



## Deferred But Adjudicated

（真实连接/TLS/池 → 宿主 db-schema WI5 live；SQL 方言 → db-schema；其它 surface driver → 各自 WI）
