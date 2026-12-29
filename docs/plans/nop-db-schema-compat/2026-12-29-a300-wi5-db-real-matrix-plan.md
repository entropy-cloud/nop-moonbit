---
status: active
mission: nop-db-schema-compat
work-item: WI5
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-a300-wi5-db-real-matrix-plan 真实数据库驱动与 live 宿主兼容矩阵

> Source: `docs/roadmaps/nop-db-schema-compat-roadmap.md` WI5；Owner: `docs/architecture/nop-compatibility-scope.md` §4.3/§4.5
> Related: deps WI3 ✓ + WI4 ✓；Deliverable：real-db 兼容矩阵 + 各声明方言 live schema 对照证据（缺宿主按 `not-run(host-unavailable)` 登记；live CI carrier=nop-parity-acceptance WI7，本 WI 消费不反向依赖）。评审须对账已交付 WI1 meta 面/WI2 方言 DDL 21 面/WI3 migration 面/nop-orm-model DDL faces 并锚上游方言声明实名文件。

## Current Baseline

- moon.work 64 members；db-schema WI1-WI4 ✓（meta 探测/21 方言 DDL+diff/migration 三命令/dbtool 外部契约+reverse-db 拒绝面）；nop-orm-model dialect faces（WI2 交付，21 方言封闭词表）；nop-dbtool WI3 h2 channel（§b.2 cli.migrate.h2 base wi14-0.6.0→wi14 四段链+not-run(host-unavailable) 形先例）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验：`git merge-base --is-ancestor` 于工作树 HEAD `b735923c` 通过）：12 声明方言（H2/PostgreSQL/MySQL/MariaDB/Oracle/MSSQL/DM/DB2/DuckDB/TDengine/PostGIS/H2GIS）的连接/事务/连接池/TLS/宿主边界声明与每方言 schema/DDL/迁移对照声明。评审者已逐方言实名锚定（probe 记录见 §Cold-Start Review Adjudication (a)）。
- 已交付面对账计数（冷启动复核实数）：`modules/nop-dbtool` 45 个 `test` block、66 个 `.mbti` pub fn（meta/sync/migration/contract 四包）；`modules/nop-orm-model` 50 个 `test` block、65 个 `.mbti` pub fn（含 `src/ddl/pkg.generated.mbti` 21 方言封闭词表 DDL faces）。WI3 h2 通道实名载体：`modules/nop-dbtool/src/migration/channel.mbt`（INV-MH3：非 h2 真实方言 = `not-run(host-unavailable)` 词面，WI5/WI7 live carrier）。

## Goals

- 增量落位（DELTA 已由评审闭裁，见 §Cold-Start Review Adjudication (b)——既有方言 DDL/migration 面零重做）：
  - real-db 兼容矩阵：12 方言 × 能维（连接/事务/连接池/TLS/schema/DDL/迁移）× 宿主可用性（H2 通道 WI3 已声明形；其余 not-run(host-unavailable) 登记）。
  - 每方言 live schema 对照证据形：以已交付方言 DDL faces 为对照基线的声明面投影（真实连接=宿主 not-run 登记；H2 通道离线形延展=可行，限定纯逻辑链投影，见 §Cold-Start Review Adjudication (d)）。
  - 宿主边界声明：TLS/连接池/OAuth 形宿主行（README fidelity 表）。
- 证据：矩阵向量 + fail-closed 计数（12 方言闭合、每方言逐维登记无静默）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实连接执行（宿主；live CI=parity WI7 载体）；新驱动 module 实现（module map §6.3 规划名仅登记）；SQL 方言语义（WI2 已交付）。

## Task Route

- Type: `implementation`（real-db 矩阵+对照证据形）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dbtool && moon test --target all` |
| `moon-info` | `cd modules/nop-dbtool && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-db-schema-compat/2026-12-29-a300-wi5-db-real-matrix-plan.md` |

## Phase 1 — 矩阵/对照证据形 + 全树验证

Targets: `modules/nop-dbtool/src/contract/**`（矩阵/证据形落 contract 包：契约面与 reverse-db 边界同包，不新开 module）, owner doc 状态同步, 本计划

- [x] Add: real-db 矩阵投影 + 逐方言对照证据形 + not-run 登记 + 宿主边界行 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 矩阵就位、全树四后端绿。
- [x] 矩阵就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（逐方言复核+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-ndb5-1-1 exit=0 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937
- pass moon-check-all exec-ndb5-1-2 exit=0 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937
- pass moon-fmt exec-ndb5-1-3 exit=0 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937
- pass moon-test-all exec-ndb5-1-4 exit=0 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937
- pass moon-test-member exec-ndb5-1-5 exit=0 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937
- pass moon-info exec-ndb5-1-6 exit=0 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937
- pass age-docs exec-ndb5-1-7 exit=0 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937
- pass plan-check exec-ndb5-1-8 exit=0 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937

- payload 137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937 base=6b9a2090e31da6e0057b1e587df11d061e902c01 paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/persistence-and-orm.md","docs/plans/nop-db-schema-compat/2026-12-29-a300-wi5-db-real-matrix-plan.md","modules/nop-dbtool/README.mbt.md","modules/nop-dbtool/moon.mod","modules/nop-dbtool/src/contract/README.mbt.md","modules/nop-dbtool/src/contract/matrix.mbt","modules/nop-dbtool/src/contract/matrix_wbtest.mbt"]

## Independence Record

- Plan author: lead · Plan review: ndb5-plan-reviewer · Executor: ndb5-executor · 复审: ndb5-reverifier · Closure audit: ndb5-closure-auditor（互异、冷启动；与 ndb4/napi2/napi1/norm7/norm6/neng6/nmod5/nmod4/nmod3/nmod2/nmod1/neng5/neng4/nsr2/nsr1/norm5/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Cold-Start Review Adjudication

### (a) 上游逐方言声明实名锚（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，只读探针）

- 方言声明载体（13 real-db 逐文件实名）：`nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/{h2,postgresql,mysql,mariadb,oracle,mssql,db2,duckdb,tdengine,postgis,h2gis,mysql5.7}.dialect.xml`（本 WI 矩阵用 WI5 行 12 方言清单；`mysql5.7` 双登记差异按 WI1 钉定并入 mysql 行标注 dual-registration，不单独开矩阵行）；同目录另有 `default/es/oracle-reverse/geo-support/window-expr-support.dialect.xml`（非矩阵对象；postgis/h2gis 经 geo-support mixin 组合生效，矩阵行标注组合事实）。
- 注册与选择面：`nop-persistence/nop-dao/src/main/resources/_vfs/nop/core/registry/dialect.register-model.xml`（fileType=`dialect.xml`，loader `DialectModelLoader`）；`nop-persistence/nop-dao/src/main/java/io/nop/dao/dialect/DialectManager.java` L90–114 `getDialectName(Connection)`（productName/version/driver selector 链，无匹配 → `ERR_DAO_NO_DIALECT_FOR_DATASOURCE` 响亮失败）。
- 连接/凭据/驱动声明面（宿主行输入）：`nop-auth/nop-auth-app/src/main/resources/application.yaml` L33 等 `nop.datasource.jdbc-url` 用例；`nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/jdbc-datasource.credential-type.xml`（username/password；jdbcUrl/driverClassName 留 connectionConfig）；`docs/dev-guide/orm/multi-datasource.md`。TLS/连接池无上游兼容契约声明（owner §4.3 明示连接/线程/池实现不在兼容范围）→ 矩阵 TLS/连接池维=宿主边界声明行，非 parity 维。

### (b) DELIVERED vs DELTA（已闭裁，零重做）

- DELIVERED（不重做）：WI1 meta 探测面（`nop-dbtool/src/meta`）；WI2 21 方言 DDL/diff 封闭词表（`nop-orm-model/src/ddl/pkg.generated.mbti`，21 词表含 13 real-db）；WI3 migration 三命令 + `channel.mbt` h2 通道（INV-MH3 形）；WI4 contract/reverse-db 拒绝面。实测计数：nop-dbtool 45 test blocks / 66 mbti fns；nop-orm-model 50 test blocks / 65 mbti fns。
- DELTA（本 WI 唯一增量）：① 12×7 宿主可用性矩阵（84 格，逐格显式登记）；② 每方言 live schema 对照证据形（已交付 DDL faces 的声明面投影）；③ 宿主边界行（TLS/连接池/OAuth 形，README fidelity 表）；④ 证据测试族 + fail-closed 计数 + README/INV/mbti 更新。矩阵与证据形是 residue 的全部——不含任何新方言能力/DDL 语义。

### (c) not-run(host-unavailable) 登记形（逐格，无静默省略）

- 11 个非 H2 方言 × 7 维（连接/事务/连接池/TLS/schema/DDL/迁移）= 77 格，逐格 `not-run(host-unavailable)` 显式登记（词面与 WI3 INV-MH3 一致），登记表落 contract 包数据向量；任何方言或维度缺失登记 = fail-closed error。
- H2 行：连接/事务/schema/DDL/迁移 5 维 = h2 通道已声明形（可验证登记）；连接池/TLS 2 维仍为宿主边界行（`not-run(host-unavailable)` + 宿主行指向——即使 H2 本地可得，池/TLS 亦非 MoonBit 侧可验证维）。
- live-schema 对照证据形：11 方言 = 以已交付 DDL faces 为基线的声明面投影 + not-run 登记；H2 = 离线形（见 (d)）。

### (d) H2 通道离线形延展可行性

- 裁定：可行，限定为纯逻辑链投影——延展 `migration/channel.mbt` 的 `migrate_h2_chain_steps` 决策面与对照证据向量，不新增真实连接、不冒充 H2 引擎（channel.mbt 头注 Closed Adjudication 不变）；真实 H2 JDBC 可观察执行仍归 parity WI7 live CI 载体（本 WI 消费不反向依赖）。MoonBit 侧不承接任何驱动 I/O。

### (e) 证据形与 fail-closed 计数

- 证据 = 矩阵数据向量（12 方言闭合）+ 84 格逐格登记枚举 + 逐方言证据形投影 + fail-closed 计数测试族：计数断言 12 方言、7 维、84 格、77 个 not-run 格、H2 5+2 维划分；任一格/方言/维缺失 → 测试 fail（exit≠0）。README fidelity 表 + INV/mbti 同步更新。

### (f) 排除项（Non-Goals 补钉）

- 真实连接执行与池/TLS/OAuth 运行时（宿主面 + parity WI7 载体）；mysql5.7 独立矩阵行（按 WI1 双登记钉定并入 mysql 行）；SQL 方言语义（WI2 已交付）；新驱动 module（module map §6.3 规划名登记）。

### (g) 工作量界

- 单一 work item：单计划、2 阶段、单一结果面（`nop-dbtool/src/contract` 矩阵/证据形 + owner doc/README/INV/mbti 同步）。DELTA 为声明面投影与数据向量，不含算法/DDL 语义实现，规模不触发拆分。

## Draft Review Record

- dispatch review #review-20261229-a300-wi5-db-real-matrix-plan-1-b011736f to ndb5-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-a300-wi5-db-real-matrix-plan-1-b011736f
  - 冷启动独立评审（ndb5-plan-reviewer）：上游 pin `5b0e96ca…49e2` 祖先已验（`merge-base --is-ancestor` vs HEAD `b735923c`）；18 个 `.dialect.xml`/注册模型/DialectManager 选择链/application.yaml+credential-type 连接面逐文件实名核对（(a)）；DELIVERED/DELTA 闭裁（(b)，实测 45+50 test blocks）；84 格 not-run 逐格登记形（(c)，77 显式 + H2 5+2）；H2 离线形可行（(d)）；fail-closed 计数与排除/工作量界（(e)(f)(g)）均已钉入计划；成员/信息占位（`评审定`/`评审裁定`/标题 a200→a300）已修复。verdict：pass。

## Execution

- Executor: ndb5-executor

- 2026-12-29：Phase 1 执行（冷启动独立）。DELTA ONLY 于 `modules/nop-dbtool/src/contract` 新 2 文件（矩阵/证据形落 contract 包=契约面与 reverse-db 边界同包，不新开 module；既有 WI1–WI4 面零触碰零重做）：①real-db 矩阵数据面 `matrix.mbt`（INV-CM1~CM6）——12 方言注册行（WI5 清单；mysql5.7 双登记按 WI1 并入 mysql 行标注 dual-registration；postgis/h2gis geo-support mixin 组合事实标注；13 实名 `.dialect.xml` + `dialect.register-model.xml` + `DialectManager.java` L90–114 逐文件 cite 落包头注，pin `5b0e96ca` 祖先亲验）× 7 维 = 84 格逐格显式登记（`matrix_cells()` 无静默省略）；登记形（闭裁 (c)）：11 非 H2 方言全 7 维 = 77 格 `not-run(host-unavailable)`（词面与 WI3 INV-MH3 `migrate_channel_status` 逐字一致，测试位亲证）、H2 = 5 可验证维 `run(h2-channel)` + pool/tls 2 宿主边界行（5+2+77=84）；越界方言/维 = fail-closed 响亮 `EUnsupportedOp`（mysql5.7/oauth/es 词表外皆拒）；②逐方言 live-schema 对照证据形 `live_schema_evidence_shape`（闭裁 (b)②）——WI2 `@ddl.ddl_dialect_names` 封闭词表成员判定 + WI3 迁移 carrier wire + 方言注记，声明面投影零 I/O；H2 离线形延展 `h2_offline_evidence_chain`（闭裁 (d)）——wire `migrate_h2_chain_steps` 决策面纯逻辑链投影（四段链逐 step 证据行 + base 前缀 + 零驱动 I/O 标注；不冒充 H2 引擎，真实执行=parity WI7 live CI 载体）；③选择链投影 `dialect_for_product`（DialectManager L90–114 productName → 方言单射；无匹配 `ERR_DAO_NO_DIALECT_FOR_DATASOURCE` 响亮 fail-loud 逐位）；④宿主边界行 `host_boundary_rows`（TLS/连接池/OAuth 形——上游无兼容契约声明，owner §4.3；OAuth 形=credential jdbc-datasource username/password、jdbcUrl/driverClassName 留 connectionConfig）；⑤证据测试族 `matrix_wbtest.mbt` 9 test 块（fail-closed 计数冻结 12/7/84/77/5+2、84 格枚举、词面一致性、越界族、注记族、证据形族、选择链族、宿主行、H2 链）；发布要件：包 README WI5 节（测试计数 11→20）、module README additive（包布局 WI5 矩阵面行 + 保真降级表 3 行 + INV +CM1~CM6）、`moon.mod` description additive、owner doc `persistence-and-orm.md` 交付对照行同步、`moon info` mbti 再生（tracked 零 diff）。门禁实测：`moon check --deny-warn`/`--target all`/`moon fmt --check` exit 0；全树 `moon test --target all` exit 0——wasm 2381/2381 · wasm-gc 2324=2320+4 · js 2326/2326 · native 2386=2384+2（对基线 2372/2315=2311+4/2317/2377=2375+2 全树均匀 +9 = 本执行者 9 矩阵向量块，零回退零失败，无并行执行器本轮）；`check-test-counts 2381,2324,2326,2386` exit 0；成员级 `cd modules/nop-dbtool && moon test --target all` 四后端全绿；age-docs 三检 / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 预期）/ `check-log-order` exit 0；payload = commit-plan --snapshot 固定点（占位→回填，回执行豁免面）。Nop 侧零触碰、未 commit（交付归 coordinator）。偏差：①首轮 scoped check 6 红（String 无 charcode_at、split 返回 Iter 非 Array、attempt 闭包须 Unit、guard 非穷尽、not-run 77 计数须排除 H2 宿主 2 格）当轮修复归零；②Phase 2 复审未自签——归 ndb5-reverifier。


- 2026-12-29：复审 pass #reverify-ndb5-reverifier-1-cd2e02d1（ndb5-reverifier 冷启动独立，零编辑）：闭裁逐项对账全 pass（matrix.mbt 12×7=84 格逐格显式无静默；H2=5 可验证维 run(h2-channel) wire WI3+pool/tls 2 宿主行；11 非 H2 全 7 维 not-run；MATRIX_NOT_RUN="not-run(host-unavailable)" 与 WI3 channel.mbt L134 migrate_channel_status 词面逐字 byte-identical 源亲读+测试逐格断言 status==@mig.migrate_channel_status(dialect)；mysql5.7 folded/postgis+h2gis geo 注记在场；dialect_for_product 无匹配→ERR_DAO_NO_DIALECT_FOR_DATASOURCE fail-loud 对 DialectManager L90-114；live_schema_evidence_shape=WI2 @ddl.ddl_dialect_names 成员判定+WI3 carrier wire 零 I/O；h2_offline_evidence_chain=migrate_h2_chain_steps 纯逻辑投影零驱动 I/O；host_boundary_rows pool/tls/oauth；越界→EUnsupportedOp；计数冻结 12/7/84/77/5+2 matrix_wbtest 9 块）；DELIVERED 零重做 git 实证（5 tracked additive+3 新文件）；实质抽查 pass（词面逐字节/H2 接线/selector unknown/77 计数排除 H2 宿主 2 格）；门禁复跑全 exit 0（2381/2324=2320+4/2326/2386=2384+2 逐位、成员、info 幂等、counts/log-order）；snapshot 零漂移 payload=cd2e02d161b7c4de0a7293b8766b022c82035d0cbeeec02728332b58c36f879e base=6b9a209
## Closure
- dispatch audit #audit-ndb5-closure-auditor-1-137c95c1 to ndb5-closure-auditor
- accepted #audit-ndb5-closure-auditor-1-137c95c1: 2026-12-29 WI5 真实数据库驱动与 live 宿主兼容矩阵 冷启动独立收口审计 pass（ndb5-closure-auditor 冷启动零编辑，五方互异，HEAD 6b9a209）：snapshot 8 声明路径逐位复现 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937 base=6b9a209（与 coordinator 快照 bit-identical；cd2e02d1 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行续期=本编辑）；实质抽检全 pass（matrix.mbt 12×7=84 格 matrix_cells 无静默；MATRIX_NOT_RUN="not-run(host-unavailable)" 与 WI3 channel.mbt L134 migrate_channel_status byte-equal；H2 5 run(h2-channel)+2 宿主行 pool/tls；selector fail-loud ERR_DAO_NO_DIALECT_FOR_DATASOURCE；计数冻结 matrix_wbtest「12/7/84/77/5+2」测试在案；git diff 仅 4 tracked additive+2 新 contract 文件——WI1-WI4 面零触碰 channel.mbt 未动）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-ndb5-reverifier-1-cd2e02d1、Draft pair b011736f canonical、Executor 行前导 dash、Independence 五方互异、log WI5 节、plan-check exit 0、receipt-format exit 0）；复跑 moon check --deny-warn/scoped fmt(nop-dbtool)/age-docs 三检 exit 0、nop-dbtool js 2326/2326（含 matrix 9）。P3 cosmetic：Phase 1 Exit Criteria 重复行（纯外观无载体）。roadmap WI5 勾选 post-commit（payload 外）。 payload=137c95c1ef7c2e4d3a9cd68de3cdea2d5c5426dbb4a1c6cecca794110e10a937 ownership=whole-files



## Deferred But Adjudicated

（真实连接执行 → 宿主 + parity WI7 live CI 载体；新驱动 module → module map §6.3 规划名登记；SQL 方言语义 → WI2 已交付）
