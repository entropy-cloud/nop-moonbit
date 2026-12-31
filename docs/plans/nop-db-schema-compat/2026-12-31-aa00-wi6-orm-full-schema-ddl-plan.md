---
status: active
mission: nop-db-schema-compat
work-item: WI6
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, orm-closure, digest-consistency, age-docs, plan-check]
---

# 2026-12-31-aa00-wi6-orm-full-schema-ddl-plan 162 个内置 ORM 全量数据库层 schema/DDL 验收

> 来源: `docs/roadmaps/nop-db-schema-compat-roadmap.md` WI6（全行实读：162 个内置 ORM 全量数据库层 schema/DDL 验收，设计 `docs/architecture/nop-compatibility-work-slicing.md` §3.1；Deliverable: 162 ORM 全量 schema/DDL 证据链 + 套件报告；deps: WI2 ✓ WI3 ✓ WI5 ✓ nop-model-compat WI2 ✓ nop-parity-acceptance WI3 ✓——roadmap 5/13，WI6 为下一个 eligible WI）。
> 相关: db-schema WI1–WI5 交付面（21 方言注册裁决/nop-orm-model src/ddl DDL 生成 + 21 方言封闭词表/dbtool migration 三命令 + h2 channel/reverse-db 拒绝/12×7=84 格 real-db 矩阵 77 not-run + H2 5 run）；nop-model-compat WI2 162 闭包（check-orm-closure.mjs 162/82/80/278/64/98 冻结常量 + runner model_orm_closure 面）；slicing §3.1 三层骨架（全量加载校验闭包/规范化 schema 语义/DDL 可观察矩阵）。
> Coordinator rulings（2026-12-31，lead）：(1) bare `WI6`；plan-id `aa00`（db-schema 目录 max a300，+700 步进——本 roadmap 字母步进先例；实扫无冲突）。(2) **主 checkout 执行**（本 roadmap WI1–WI5 同形先例——不建 worktree）；日志 `docs/logs/2026/12-31.md` append-only 续用。(3) receipt 语法全集内嵌（pass 行严格语法 `- pass <key> <runId> exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf<hash>`；proof 行落 Verification 节内 compact JSON sorted paths 含计划恰一次；`-uall` 展开；blank-hash 禁；log prose 零字面 hash——lesson 10 规则 6；commit CLI `-- $FILES` 去重；**WI-milestone 勾选时序**——coordinator 终快照前 tick WI6 或勾选后重收敛不动点；executor 不勾 roadmap、不翻 plan status）。(4) suite 只读零触碰；Nop 只读（pin `cc59fa9a` 探针产物落 `_tmp/`；live DB faces = 宿主登记不反向依赖 parity WI7）；ISS-0054 冻结零触碰。(5) 审计者排除 = 本 roadmap WI1–WI5 全部 actor（ndb1–ndb5）+ 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(6) 门禁基线 = WI5 `2381,2324,2326,2386`（additive 漂移按实数对账）。(7) pin 祖先关系执行前复跑。(8) **OQ 裁定**：OQ1 证据形落位包 = 评审闭裁（contract 侧 wire WI5 矩阵/not-run 词面 vs orm-model/ddl 侧 wire WI2 DDL faces——按接线主导面闭裁，零新 module）；OQ2 162×13 向量 = 生成式单载体再生（--emit-mbt 形自 inventory，禁手写转写——lesson 口径）+ 落位脚本随证据形入库或 _tmp 记录，评审钉定纪律；OQ3 抽样锚宽 = 声明面投影 + 每方言实名逐位对照锚足够（全量逐位文本对照归 parity live carrier 延后——§3.1 禁令约束枚举不抽样，非逐字节文本比对义务）；OQ4 orm-closure/digest-consistency 各自独立 pass 行（roadmap Cross-Cutting 明文 digest-consistency 入 verify 清单）；OQ5 moon-test-member 随 OQ1 落位包。
> 规划探针（2026-12-31，实探在案，只读，main HEAD 当日）：(1) 上游 oracle——`nop-persistence/nop-orm/src/test/java/io/nop/orm/ddl/TestDdlSqlCreator.java`（`DdlSqlCreator.forDialect().createTables(topo, dropFirst)`；上游无 per-ORM 静态 expected-DDL 存档，oracle=代码路径）；18 `.dialect.xml` + `DialectManager.java` L90–114（WI1/WI5 已验锚）。(2) 闭包守卫——`nop-compat/tools/check-orm-closure.mjs` EXPECTED_ORM_COUNT=162 + `check-digest-consistency.mjs` 常设门禁。(3) WI5 矩阵词面/INV-MH3 `not-run(host-unavailable)` 逐字在案。(4) nop-dao Driver::execute 契约面（无真实 JDBC schema 执行）。

## Current Baseline

- moon.work 64 成员；db-schema WI1–WI5 ✓（faces 如来源行）；nop-model-compat WI2 162 闭包交付 + 守卫常设；套件 cli:db-migration 173 cases（含 1 h2-migrate-observable 真实 JDBC 可观察 case）。
- 门禁基线：`2381,2324,2326,2386`（WI5 实测）。

## Goals

- 层 1（§3.1 骨架 1）：逐声明方言固定 pin 162 ORM 全量加载/校验 + 引用闭包证据——check-orm-closure 162/82/80 实跑对账（冻结常量逐位一致，偏差 fail-closed）+ 方言×162 闭合计数证据形（13 real-db 词表 + default 对象行；es/oracle-reverse/5 mixin 显式非 DDL 对象注记行）。
- 层 2（骨架 2）：逐方言规范化 schema 语义证据——表/列/类型映射/长度精度/默认值/继承/Delta 展开/约束/索引/自增策略/命名大小写折叠：以 WI2 nop-orm-model/src/ddl 交付面为基线的 N×162 声明面投影 + 每方言实名逐位对照锚（上游 DdlSqlCreator 代码路径 cite）+ fail-closed 计数冻结（无静默省略）。
- 层 3（骨架 3）：逐方言 DDL 可观察矩阵——DDL 顺序（topo order 投影）与幂等位、缺失宿主 `not-run(host-unavailable)` 逐格登记（词面 byte-identical WI3 INV-MH3/WI5 matrix）、N×162 不抽样全枚举、越界方言 fail-closed 响亮拒绝（WI5 EUnsupportedOp 形）、H2 通道离线形纯逻辑链投影（WI5 闭裁 (d) 边界：零驱动 I/O 不冒充引擎）。
- 套件报告：三层证据链 + 计数冻结测试族（落位包同包扩展，不新开 module）；README/INV/mbti/owner doc（persistence-and-orm.md）additive 同步。
- 发布要件：四后端全绿 + 新增全绿（RAW）；全树门禁不回退；orm-closure/digest-consistency 实跑 exit 0；Nop 侧与 suite 零触碰。

## Non-Goals

- gen-migration/migrate 可观察验收（WI13 载体）；真实连接建库执行（宿主 + parity WI7 live CI 载体）；新方言能力/DDL 语义实现（WI2 已交付零重做）；新驱动 module。
- 抽样或自写模型替代（§3.1 固定 pin 162 全量禁令）。
- ISS-0054（冻结）；既有 WI1–WI5 面/Deliverable 零重做。

## Task Route

- Type: `implementation`（162×方言 schema/DDL 证据链 + 计数冻结测试族；声明面投影与数据向量为主）
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` §3.1（只读对账）；`docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`（对照行同步）
- Skill Selection Basis: `nop-git` + WI5 先例（矩阵/证据形 + fail-closed 计数形）。

## Infrastructure And Config Prereqs

主 checkout 执行（roadmap 先例）；日志 `docs/logs/2026/12-31.md`；无端口/密钥前置；`NOP_PG_LIVE_TESTS` 不设。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dbtool && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all`（OQ1 落位后钉定） |
| `moon-info` | `cd modules/nop-dbtool && export PATH="$HOME/.moon/bin:$PATH" && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `orm-closure` | `node nop-compat/tools/check-orm-closure.mjs` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-db-schema-compat/2026-12-31-aa00-wi6-orm-full-schema-ddl-plan.md` |

上游 pin 只读 checkout `cc59fa9a…` @ `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（探针产物落 `_tmp/`；执行前祖先复跑）。

## Phase 1 — 162×方言证据链 + 全树验证

Targets: `modules/nop-dbtool/src/contract/**` 或 `modules/nop-orm-model/src/ddl/**`（OQ1 评审闭裁落位）、owner doc、相应 README/INV、本计划

- [x] Add: 层 1 证据形——方言对象集闭合向量 × 162 全枚举闭合计数 + check-orm-closure 口径对账断言 + 测试族。
- [x] Add: 层 2 证据形——规范化 schema 语义投影向量 + 上游实名锚包头注 + 每方言实名逐位对照测试族。
- [x] Add: 层 3 证据形——DDL 顺序/幂等位矩阵 + not-run 逐格登记（词面 byte-identical）+ N×162 不抽样枚举 + 越界 fail-closed + H2 离线形投影 + 计数冻结/恒等式/词面一致性/越界测试族。
- [x] Add: README/INV/mbti/owner doc 同步（additive；偏差声明沿用保真/降级表形）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`check-test-counts.mjs <新基线>` exit 0（自 2381,2324,2326,2386 对账）；orm-closure/digest-consistency/age-docs/plan-check exit 0；Nop 侧与 suite 零触碰（git 实证）；pin 祖先复跑通过。

Exit Criteria:

- [x] 三层证据形就位（逐层上游实名锚）、162 全枚举无静默、计数冻结、全树四后端绿。
- [x] owner doc 对照节同步（162 全量门槛面改「已交付证据链」口径）或显式记录无需更新。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-31.md`、本计划

- [x] Follow-up: coordinator 派发独立复审（对照 §3.1 三层逐项 + 守卫实跑复跑 + not-run 词面/唯一 carrier 核查 + ISS-0054/suite 冻结面核查）→ 复审回执；findings 回本计划修复循环直至 pass。
- [x] Proof: 复审 accepted；payload 不动点双跑复现；`plan-check` exit 0。

Exit Criteria:

- [x] 复审通过；全树门禁不回退；`plan-check` exit 0。

## Execution

- Executor: ndb6-executor
  （2026-12-31 冷启动独立执行；主 checkout @ f67a965；OQ1/OQ2/OQ3/OQ5 评审闭裁承接——证据形落 `modules/nop-dbtool/src/contract`，OQ2 生成式单载体再生脚本执行期落 `_tmp/` 仅输出向量入库，suite/Nop 侧零触碰）

## Independence Record

- Plan author: mdb6-planner · Plan review: <待派> · Executor: <待派> · 复审/收口审计: <待派>（互异、冷启动；排除 ndb1–ndb5 + 跨 roadmap 在案 actor + 本计划自有 actor）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-aa00-wi6-orm-full-schema-ddl-plan-1-cc70fc00 to ndb6-plan-reviewer
- 2026-12-31：iteration 1，共识 pass #review-20261231-2026-12-31-aa00-wi6-orm-full-schema-ddl-plan-1-cc70fc00
  （冷启动独立复审通过：10 verify 键全被识别为独立 domain（orm-closure/digest-consistency 一等键实跑识别）；§3.1 三层骨架逐层映射 + no-sampling 硬令承接；证据抽查亲验（check-orm-closure L61 EXPECTED_ORM_COUNT=162 偏差 fail-closed、matrix.mbt L50 MATRIX_NOT_RUN 词面、WI2 ddl mbti 面齐、上游 oracle 文件存在且 checkout HEAD=cc59fa9a 一致、WI5 基线 2381,2324,2326,2386 亲见、plan-id aa00 空闲）。**闭裁钉定值**：OQ1 证据形落 modules/nop-dbtool/src/contract（nop-dbtool 已依赖 nop-orm-model 亲验，反向依赖否决；not-run 词面同源引用 byte-identity）；OQ2 生成式单载体再生（--emit-mbt 形自固定 pin inventory，禁手写转写；脚本执行期落 _tmp、路径+sha256 记入 Verification prose，输出向量入库，再生产物逐位一致为断言面）；OQ3 声明面投影 + 每方言实名逐位锚足够（全量逐位文本比对延后 parity live）；OQ5 moon-test-member/moon-info 键目标 = modules/nop-dbtool。可翻 active 派发 executor。）

## Verification

（执行后落全键 RAW pass 行 + payload 行；proof line 落本节内，compact JSON sorted paths 含计划文件恰一次。）

执行证据（ndb6-executor，2026-12-31，主 checkout @ f67a965）：

- RAW 尾行（全树 `moon test --target all`，四后端全绿零失败）：wasm `Total tests: 2672, passed: 2672, failed: 0.`；wasm-gc `Total tests: 2615, passed: 2611, failed: 0, unsupported: 4.`；js `Total tests: 2617, passed: 2617, failed: 0.`；native `Total tests: 2677, passed: 2675, failed: 0, unsupported: 2.`（exit 0）。nop-dbtool member `moon test --target all` 同四后端全绿（含本 WI 新增 7 测试块全绿）。`check-test-counts.mjs 2672,2615,2617,2677` exit 0（新基线；自 WI5 2381,2324,2326,2386 的 additive 漂移含同日他 roadmap 交付累计，实数对账）。
- OQ2 生成纪律实证：生成脚本 `_tmp/wi6-gen-orm-ddl-vectors.mjs` sha256 `c70fadb3386606ac1ec93636435035d8563d417d098278d1d72930c3030432a5`（执行期落 `_tmp/`，不入库；输入只读 = 固定 pin inventory `nop-compat/suite/inventories/nop-builtin-models.json` 162 orm 族 + 21 项 dialectRegistry + pin checkout 实名 `.dialect.xml` 字节锚）；输出向量 `modules/nop-dbtool/src/contract/orm_ddl_vectors.mbt` sha256 `71fb1632a5063aa856454e402f659b7c45ca3aa795752670c0f00c9d6494d89d`（入库单载体）；再生（--emit-mbt 形）→ `moon fmt` 双循环不动点逐位一致（两轮同 sha）。
- 守卫与词面：`check-orm-closure.mjs` exit 0（162/162 closed：src 82 full-load/xdef-validated + build 80/80 same-sha pairing）；`check-digest-consistency.mjs` exit 0；层 3 not-run 词面同源 wire `MATRIX_NOT_RUN`（零转写副本；测试断言与 `@mig.migrate_channel_status("mysql")` 逐字一致）。pin 祖先复跑：`cc59fa9a…` 与 inventory pin `8d1d72ab…` 均 ancestor-of-HEAD 通过（/Volumes/data2/app/nop-entropy-wt/nop-compat-migration 只读探针）。
- 零触碰实证（git 实证）：`git status --porcelain -uall` 脏集仅允许集 = `modules/nop-dbtool/src/contract/**`（orm_ddl_evidence.mbt / orm_ddl_evidence_wbtest.mbt / orm_ddl_vectors.mbt / moon.pkg additive @vae import）+ `modules/nop-dbtool/README.mbt.md` + `modules/nop-dbtool/src/contract/README.mbt.md` + owner doc + 本计划 + 日志；nop-compat/suite、nop-orm-model、docs/audits、docs/roadmaps 零触碰（WI6 roadmap 勾选 = coordinator 终快照前）。
- mbti 面：`moon info`（modules/nop-dbtool）后 `git diff --exit-code -- '*.mbti'` 干净（mbti 为 generated 忽略件，ADDITIVE 新面 9 consts + 17 fns 落 pkg.generated.mbti）。

- pass moon-check exec-ndb6-1-1 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass moon-check-all exec-ndb6-1-2 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass moon-fmt exec-ndb6-1-3 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass moon-test-all exec-ndb6-1-4 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass moon-test-member exec-ndb6-1-5 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass moon-info exec-ndb6-1-6 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass orm-closure exec-ndb6-1-7 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass digest-consistency exec-ndb6-1-8 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass age-docs exec-ndb6-1-9 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf
- pass plan-check exec-ndb6-1-10 exit=0 payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf

- payload c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf base=f67a965973c8e75a5433cd16c5c0294f2847f88d paths=["docs/logs/2026/12-31.md","docs/moonbit-guide/05-nop-platform/persistence-and-orm.md","docs/plans/nop-db-schema-compat/2026-12-31-aa00-wi6-orm-full-schema-ddl-plan.md","docs/roadmaps/nop-db-schema-compat-roadmap.md","modules/nop-dbtool/README.mbt.md","modules/nop-dbtool/src/contract/README.mbt.md","modules/nop-dbtool/src/contract/moon.pkg","modules/nop-dbtool/src/contract/orm_ddl_evidence.mbt","modules/nop-dbtool/src/contract/orm_ddl_evidence_wbtest.mbt","modules/nop-dbtool/src/contract/orm_ddl_vectors.mbt"]

## Closure Findings
- 零 findings（复审 pass，八项门独立复验）。复审 OQ2 再生验证期间曾用未格式化产物覆盖向量文件，两轮 moon fmt 不动点恢复至已提交字节（sha 71fb1632 精确复现）——无残留，脏集回恰 9 路径。逐位锚超配额抽验 4/13（db2/mysql/postgresql/h2）全部通过。

（占位：复审 findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-aa00-wi6-orm-full-schema-ddl-plan-1-b4e82a61 to ndb6-fix-auditor
- accepted #audit-20261231-2026-12-31-aa00-wi6-orm-full-schema-ddl-plan-1-b4e82a61: 复审 FIX AUDIT VERDICT pass 零 findings（162 ORM 全量 schema/DDL 验收计划全项独立复验：零触碰 9 路径恰等；三层 faces 读码核验（L1 2106 格全笛卡尔恒等 + 冻结常量偏差响亮；L2 11 维投影 + 逐位锚超配额 4/13 自验；L3 not-run 同源词面 byte-identity 含跨包对照 + 越界响亮 + N×162 不抽样 + H2 零驱动 I/O）；OQ2 纪律审计者亲跑生成器再生逐位复现 71fb1632；上游锚 pin 抽验；门禁 RAW 新基线 2672/2615/2617/2677 逐位；payload 终态见 proof 行；语法诚实全过）payload=c77874d1a8dbe390825ae5ae29f547e4842001c11aed7a8e334c8a9ec07d8cbf ownership=whole-files

## Deferred But Adjudicated

### gen-migration/migrate 可观察验收

- 分类：carrier 边界（WI13 本体，§3.1 明示不在本切片）。
- 需要后续计划：`yes`（WI13 本体）。

### 真实连接建库执行 / 全量逐位 DDL 文本比对

- 分类：宿主边界（parity WI7 live CI carrier；bitwise 比对延后至 live 面）。
- 需要后续计划：`no`（既有 carrier）。

### ISS-0054 边界

- 分类：`watch-only`（冻结零触碰；零 channel-gap 新行）。
