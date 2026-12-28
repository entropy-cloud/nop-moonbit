---
status: active
mission: nop-orm-compat
work-item: WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-6600-wi1-orm-model-compat-plan nop-orm-model 语义扩展兼容（模型面契约）

> Source: `docs/roadmaps/nop-orm-compat-roadmap.md` WI1；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps nop-data-service WI3 ✓ + parity-acceptance WI1 ✓；Deliverable：ORM 模型语义扩展 + 兼容证据。评审须逐文件锚上游 nop-orm-model 语义（类型映射/主键/关系/组件/物化/边界）并对账已交付 `modules/nop-orm-model/`（src/ddl+src/model）。

## Current Baseline

- moon.work 62 members；runner adapter 循环 ✓；engine/db-schema WI1 先例形（契约扩展+派生面守卫）。
- 契约锚（探针 path@commit，ISS-0045 形 40 字符 pin）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（nop-orm-model 源——评审者逐文件锚 stdSqlType↔stdDataType 映射/别名/UUID/时区/domain/主键策略/to-one·to-many 与显示路径/alias·kvTable/enc 加密辅助列/masked/JSON 组件/dict/唯一约束·索引物化/继承·多租户·分表边界）。
- 已交付 `modules/nop-orm-model/`：评审者对账既有面 vs 增量（避免重复交付）。

## Goals

- 扩展 `modules/nop-orm-model/`（不新建 module）：
  - 语义面增量（评审对账后定）：stdSqlType 映射/别名/UUID/时区/domain 投影；主键策略；to-one/to-many 与显式路径；alias/kvTable；enc 辅助列/masked/JSON 组件/dict；唯一约束/索引物化；继承/多租户/分表语义边界（fail-closed 未支持边界显式登记）。
  - 兼容证据：orm-model 语义契约测试族（对应 suite orm storage 面的模型级前置——非 DDL/连接面）。
- 发布要件：INV、README 更新（保真/降级表）、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- DDL 生成/EQL/真实 DB（后续 WI，依赖 db-schema WI1 矩阵）；真实连接（宿主）；其它 surface driver。

## Closed Adjudication（norm1 评审钉定，2026-12-29，iteration 1）

探针 pin 复核：`5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 经 `git merge-base --is-ancestor` 确认为 worktree HEAD（`4d7034d0…`）祖先——pin 有效。

### (a) 逐文件语义锚（path@pin，均相对 `nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/`）

| 语义族 | 上游锚文件 |
| --- | --- |
| stdSqlType↔stdDataType 映射/别名/时区/domain | `init/OrmModelInitializer.java`（`syncDomains`：domain→stdDomain/stdSqlType/stdDataType/precision/scale 同步；缺省回退 `col.getStdSqlType().getStdDataType()`；`ERR_ORM_MODEL_COL_NO_STD_SQL_TYPE`）+ `_gen/_OrmColumnModel.java`、`_gen/_OrmDomainModel.java`（stdSqlType/stdDataType/stdDomain 字段面）+ 位面源 `nop-kernel/nop-commons/.../type/StdSqlType.java`（构造参数序） |
| UUID | StdSqlType 位面（`STRING/UUID` 位）+ `_gen/_OrmColumnModel.java`；实体侧 UUID 生成为运行时面，WI1 只钉模型字段位 |
| 主键策略 | `OrmEntityModel.java`（`idProp` 装配经 `init/OrmEntityModelInitializer.java`）+ `OrmCompositePKModel.java` + `_gen/_OrmEntityModel.java`（id/主键字段集） |
| to-one/to-many 与显式路径 | `OrmToOneReferenceModel.java`、`OrmToManyReferenceModel.java`、`OrmRefSetModel.java`、`OrmReferenceModel.java`、`OrmJoinOnModel.java`、`utils/ManyToManyPropMeta.java`；`init/OrmModelInitializer.java#initRefs`（collectionName/refPropIds 装配）；显式路径= `OrmAliasModel.java`（`propPath`，`ERR_ORM_ALIAS_MUST_REF_TO_COLUMN_OR_REFERENCE`） |
| alias/kvTable | `init/OrmEntityModelInitializer.java` L534-599（alias 装配+propPath 校验）+ `_gen/_OrmEntityModel.java`（kvTable 字段位） |
| enc 加密辅助列 | `init/OrmEncAssistedModelValidator.java`（enc-assisted/enc-like 主列→辅助列契约校验）+ `OrmModelConstants.java`（`TAG_ENC_ASSISTED/TAG_ENC_LIKE`） |
| masked / dict / JSON 组件 | `OrmModelConstants.java`（`TAG_MASKED`、`EXT_DICT`）+ `loader/OrmModelLoader.java`（ext dict 合入 baseModel）+ `OrmComponentModel.java`/`_gen/_OrmComponentPropModel.java`（组件字段面） |
| 唯一约束/索引物化 | `OrmUniqueKeyModel.java`（implements ITagSetSupport）、`OrmIndexModel.java`、`OrmIndexColumnModel.java` |
| 继承/多租户/分表边界 | `_gen/_OrmEntityModel.java`（useShard/useTenant/useRevision/useWorkflow 等模型位）+ `OrmViewEntityModel.java` 族；本 WI 只登记模型位存在性，不做运行时/DDL 语义 |

### (b) DELIVERED vs DELTA 对账

DELIVERED（`modules/nop-orm-model/src/model`：`model.mbt`/`sqltype.mbt`/`pkg.generated.mbti`；`src/ddl`：`ddl.mbt`/`diff.mbt`）：stdSqlType↔stdDataType 双向映射位面（sqltype.mbt，含反向回退首对）、列/实体字段骨架（std_sql_type/std_data_type/std_domain/domain、unique_keys/indexes、to-one 13 项+one_to_one/constraint、refSet 求和形态、db_pk_name、useShard/useTenant/kvTable 等位）、`add_index`/`add_unique_key` 查找+去重物化。

DELTA（WI1 真实增量，不得重复交付上列既有面）：① alias `propPath` 语义（显式路径解析+必须指向列或关联的 fail-closed 校验，现仅 `Array[String]` 名面）；② enc 加密辅助列模型契约（enc-assisted/enc-like 主↔辅校验规则）；③ masked/ext:dict 位与加载语义；④ JSON 组件字段面（Component 目前在排除清单内，仅钉字段位+降级登记）；⑤ 主键策略模型面（单键/复合键/idProp 装配语义）；⑥ domain 同步规则（stdDomain/stdSqlType/stdDataType 冲突行为：warn vs throw）；⑦ 继承/多租户/分表 fail-closed 边界登记（见 (d)）；⑧ 以上各项的模型级契约测试族。

### (c) 证据形式

仅模型级契约测试（构造模型对象→断言语义结果/错误投影），禁 DDL 生成、禁真实连接/DB——DDL/建库对照等 db-schema WI1 矩阵。

### (d) fail-closed 边界登记

继承（view-entity 派生）、多租户（useTenant 运行时过滤）、分表（useShard 路由）在 WI1 仅登记模型位存在，未支持语义一律 fail-closed：加载/构造遇到即返回显式未支持错误（错误码/名称入 INV 降级表），不得静默忽略。

### (e) 排除

Non-Goals 全项 + `Deferred But Adjudicated` 全项；另：View 族/Compute/Filter 深语义、表达式计算列、拦截器模型族（WI3）、`lazy/loader` 装载器 IO 面。

### (f) 工作量边界

单 work item、本计划 2 阶段内完成；增量限定 modules/nop-orm-model 既有 module 内扩展，不新建 module、不触 Nop 侧。

## Task Route

- Type: `implementation`（扩展既有 module：ORM 模型语义契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-orm-model && moon test --target all` |
| `moon-info` | `cd modules/nop-orm-model && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-29-6600-wi1-orm-model-compat-plan.md` |

## Phase 1 — 语义契约扩展 + 全树验证

Targets: `modules/nop-orm-model/**`, owner doc 状态同步, 本计划

- [x] Add: 语义面增量 + 兼容证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 语义契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check norm1-exec-1 exit=0 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117
- pass moon-check-all norm1-exec-2 exit=0 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117
- pass moon-fmt norm1-exec-3 exit=0 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117
- pass moon-test-all norm1-exec-4 exit=0 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117
- pass moon-test-member norm1-exec-5 exit=0 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117
- pass moon-info norm1-exec-6 exit=0 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117
- pass age-docs norm1-exec-7 exit=0 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117
- pass plan-check norm1-exec-8 exit=0 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117

RAW 尾行（`moon test --target all`）：wasm `Total tests: 1928, passed: 1928, failed: 0.` · wasm-gc `Total tests: 1889, passed: 1885, failed: 0, unsupported: 4.` · js `Total tests: 1891, passed: 1891, failed: 0.` · native `Total tests: 1933, passed: 1931, failed: 0, unsupported: 2.`（对基线 1898/1859=1855+4/1861/1903=1901+2 均匀 +30，零回退；`node tools/check-test-counts.mjs 1928,1889,1891,1933` exit 0）

- payload b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117 base=bdde0c067bf4739dc50945324dffec864521b475 paths=["docs/logs/2026/12-29.md","docs/plans/nop-orm-compat/2026-12-29-6600-wi1-orm-model-compat-plan.md","modules/nop-boot/moon.mod","modules/nop-orm-model/README.mbt.md","modules/nop-orm-model/src/model/compat.mbt","modules/nop-orm-model/src/model/compat_wbtest.mbt","modules/nop-orm-model/src/model/model.mbt"]

## Independence Record

- Plan author: lead · Plan review: norm1-plan-reviewer · Executor: norm1-executor · 复审: norm1-reverifier · Closure audit: norm1-closure-auditor（互异、冷启动；与 ndb1/neng1/ndsl1/npar 全部互异）

## Draft Review Record

- dispatch review #review-20261229-6600-wi1-orm-model-compat-plan-1-3c91b7e4 to norm1-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-6600-wi1-orm-model-compat-plan-1-3c91b7e4
  - 评审钉定 Closed Adjudication (a)–(f) 并入本计划（逐文件锚/DELIVERED vs DELTA/模型级证据/fail-closed 边界/排除/单 work item 边界）；探针 pin 复核为 HEAD 祖先。

## Execution

- Executor: norm1-executor

2026-12-29（cold-start，iteration 1）：按 Closed Adjudication (b) DELTA ①~⑧ 逐项交付，
全部落 `modules/nop-orm-model/src/model/compat.mbt`（INV-C1~C8 头注逐项锚上游
path@pin 文件）+ `compat_wbtest.mbt`（17 模型级契约 test）+ `model.mbt`（错误面
加法扩展 13 变体，上游 `OrmModelErrors.java` 命名位投影）+ 模块 README（WI1
保真/降级表块）。逐项：① `OrmAliasModel` propPath 首段解析 + fail-closed
（`EUnknownProp`/`EAliasMustRef`）；② enc 辅助列八响亮位逐规则投影（上游
`OrmEncAssistedModelValidator` 对读）；③ masked/ext:dict 投影（`is_masked`/
`has_tag`/`col_dict`）；④ JSON 组件字段位（`OrmComponentModel`/`OrmComponentPropModel`
封闭 struct + 重复检测 + 降级登记）；⑤ `OrmPkStrategy` 三态（PkNone/PkSingle/
PkComposite，声明序 = buildPkNames 投影）；⑥ `OrmDomainModel` + `sync_entity_domains`
warn-vs-throw（stdDomain/stdSqlType 冲突 warn 名集合、stdDataType 冲突 throw、
未知名 throw、末尾 col-no-std-sql-type throw + stdDataType 回填）；⑦ view-entity/
useTenant/useShard 三边界 fail-closed（`EUnsupportedOp` + README 降级表行）；⑧
17 test 全模型级（构造对象→断言语义/错误投影，零 DDL/零 DB）。证据：`moon info`
幂等（mbti 为 gitignore 生成物，pub face 已入 `pkg.generated.mbti`）；四后端全绿
RAW 1928/1889(1885+4 unsupported)/1891/1933(1931+2)；`check-test-counts
1928,1889,1891,1933` exit 0。偏差（并行协调登记）：并行执行者 nsr1 的
`modules/nop-boot/src/assembly/` 初版缺模块级依赖声明，本人补 `modules/nop-boot/
moon.mod` 一行 `"entropy-cloud/nop-biz@0.1.0"`（其自身 import 的必需前置，最小
append-only）；nsr1 assembly 源文件零触碰，其测试收敛后全树门禁复跑绿。Phase 2
复审留 norm1-reverifier。


- 2026-12-29：复审 pass #reverify-norm1-reverifier-1-d0f521ed（norm1-reverifier 冷启动独立，零编辑）：8 项裁决逐项 pass（①alias fail-closed 对读 checkPropNames 同构；②enc 八规则逐规则一致含顺序（not-enc 先行/两段式孤儿 tag）；③④⑤投影面；⑥domain sync 逐分支一致（两条 warn 日志名逐字/三 throw 分支/空位回填/正向映射回填）；⑦三命名错误+README 降级三行；⑧17 测试全模型级零 DDL/DB）；封闭 struct 未触（model.mbt 仅 +13 错误变体与上游 OrmModelErrors.java 逐字对读、INV-M6 intact）；偏差①-③ sound（moon.mod +1 纯 additive 且与 nsr1 声明逐字同形；Phase-2 未自签；日志双条并存 log-order 绿）；门禁全复跑 exit 0（1928/1889=1885+4/1891/1933=1931+2 与计划逐位）；snapshot 零 divergence payload=d0f521edcd6d4e92b41c08eb22a66722ebc1320e7e232b8fecde5bd176e886d8 base=bdde0c067bf4739dc50945324dffec864521b475；P3 非阻塞：README 计数行 ddl 11→10 疑口径重述，不影响实跑
## Closure
- dispatch audit #audit-norm1-closure-auditor-1-b732563d to norm1-closure-auditor
- accepted #audit-norm1-closure-auditor-1-b732563d: 2026-12-29 WI1 ORM 模型语义扩展兼容（模型面契约）冷启动独立收口审计 pass（norm1-closure-auditor 零编辑，与 norm1-plan-reviewer/executor/reverifier 及 nsr1/ndb1/neng1/ndsl1/npar 全互异，HEAD bdde0c06）：snapshot 7 声明路径逐位复现 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117 base=bdde0c06（与 coordinator 快照 bit-identical 零 race divergence；d0f521ed 为执行/复审时点历史值，lesson-10 renewal）；实质抽检全 pass（enc 八规则逐规则+两段式序、domain sync warn-vs-throw 双 warn 名逐字/三 throw 分支/回填、alias propPath fail-closed、三边界 EUnsupportedOp 名+README 降级行、model.mbt 28 插入 0 删除纯加法且采样错误名与上游 OrmModelErrors.java define 首参逐字一致、封闭 struct 零改动、17 新 test 全模型级）；回执面 pass（pass 行语法/落位、Executor 行、Independence 五方、Draft Review 机器对 #…-3c91b7e4、reverifier 回执 #reverify-norm1-reverifier-1-d0f521ed、log WI1 节、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/scoped fmt ×2/age-docs 三检 exit 0、orm-model js 1891/1891；P3 非阻塞（payload 证明行续期=本编辑；README ddl 计数措辞同 37 总量）。roadmap WI1 勾选 post-commit（payload 外）。 payload=b732563d0fa0d1af882e2370c211c33c65483aacb9af87ae5b5b062150505117 ownership=whole-files



## Deferred But Adjudicated

（DDL/EQL/真实 DB → 后续 WI（依赖 db-schema WI1 矩阵）；真实连接 → 宿主；其它 surface driver → 各自 WI）
