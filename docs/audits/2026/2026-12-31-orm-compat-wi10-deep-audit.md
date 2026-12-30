# nop-orm-compat WI10 独立深度审核报告（ORM 运行时 / EQL / DQL / 缓存 / 扩展竖切片）

- 日期：2026-12-31
- 审计者：morm10-deep-auditor（冷启动独立，非 norm1–norm5 / ndb1–ndb4 / morm8-* / morm9-* / lead 及跨 roadmap 在案 actor 任一）
- 审计对象：main @ `3dc214a`（工作树 clean，`git status --porcelain` 空）
- Owner guide：`docs/age-guides/audit-execution.md`；precedent 形：`docs/audits/2026/2026-12-31-model-compat-wi8-deep-audit.md`
- 上游锚：nop-entropy pin checkout `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca`（只读 `git show`）
- 结论（verdict）：**findings 2**（P0 0 / P1 1（F-1，未裁决）+ P3 1（F-2）；其余全量复核面 verified）

## 1. 结论

WI10 深度审核 **findings 2**。决定性门禁全部独立实跑：nop-dao 成员 native `2663 tests / 2661 passed / 0 failed / 2 unsupported`（与 WI9 交付宣称逐位吻合）；全树四后端 `check-test-counts.mjs 2658,2601,2603,2663` exit 0（wasm 2658 全过 / wasm-gc 2601=2597+4 / js 2603 全过 / native 2663=2661+2）——后端矩阵宣称逐位复现（§RAW-1/RAW-2）。session 7 状态机、identity map、flush 写序、lazy/cascade/dirty 最小更新集、txn 八不变式族、tenant/LD/shard、缓存五契约族、DQL 41 块、扩展竖切片 C1–C12、无反射约束（grep 零命中）、错误谱系（12 错误码逐一对上游 `OrmErrors.java` 行锚实读吻合）、冻结面（git clean、勾选态 coordinator-only）——全部 verified。已裁定的四处已知偏离（EntityCacheModelBits 显式位面 / CAS 败者 miss 投影 / removeAsync 墓碑+fence / 最小关联缓存范围）按裁定不重立。唯一实质缺口在 **EQL 兼容范围宣称面**：roadmap WI6 行（已勾选）的语法面清单超出已交付 + 已登记延期范围，其中三个子项（`AT TIME ZONE`、`CAST/UUID/collate` 拒绝、方言死标志）零实现且零延期登记，四项延期项落在环形/无落点 carrier 上（F-1，P1）。

## 2. Findings

### F-1 — P1（compat 范围宣称缺口）：roadmap WI6 行语法面清单超出交付+登记延期范围；延期 carrier 环形无落点

- **Anchor**：`docs/roadmaps/nop-orm-compat-roadmap.md` WI6 行（L25，已勾选 [x]）vs `docs/plans/nop-orm-compat/2026-12-29-9700-wi6-orm-eql-compat-plan.md`（(c) DELTA 九族 + Deferred 行 L74）vs `modules/nop-eql/README.mbt.md` L40。
- **Evidence**（三类，均为审计者独立实查）：
  1. **零实现且零延期登记的子项**：roadmap WI6 行具名列 `AT TIME ZONE`、`CAST/UUID/collate 拒绝`、`方言能力位与死标志`——`modules/nop-eql/src` 全六文件 grep `time.zone|timezone` 零命中、`cast|collate|uuid` 零命中、`dead` 零命中；WI6 计划 (c) DELTA 九族与 Deferred 行均不含这三者（计划 L74 verbatim：仅 ROLLUP/CUBE/GROUPING、upsert/returning、DML 别名归一、FOR UPDATE 变体、sql-lib 路径、可搜索加密、表达式求值七项延期）。即 WI6 行的三项语法宣称既无交付也无「显式扩展偏离/延期登记」，不符合 roadmap Non-Goals L71「与上游实现有意的偏离必须登记」与 compat 范围纪律。
  2. **环形 carrier**：WI6 计划将 ROLLUP/CUBE/GROUPING、upsert/returning、DML 别名归一、FOR UPDATE 变体、sql-lib 路径延期「→orm WI7」；WI7 计划 Deferred 节 verbatim 为「真实 DB → 宿主；传输层 → api；**EQL 语法 → WI6**」——延期被弹回 WI6，形成无落点环。WI7 计划全文 grep `ROLLUP|upsert|returning|别名归一|FOR UPDATE` 零命中；`modules/nop-eql/src`、`modules/nop-query/src` grep 同族零命中。可搜索加密延期「→WI8」：WI8 计划 grep `可搜索加密|searchable|加密` 计数 **0**。（sql-lib 路径→WI7 已交付、表达式求值→dsl WI6 已交付，两 carrier 有效，不计入。）
  3. **后果面**：roadmap 行为权威面被 parity/support-matrix/后续审核消费；「EQL 全语法与语义兼容」勾选行当前实际交付 = 九查询语义族（README L40 权威口径），行文宣称面 ⊃ 交付面 ∪ 登记延期面。
- **Severity rationale**：P1——非叙述计数漂移（WI8 审计 F-1/F-2 同类为 P2），而是已勾选工作项行对兼容范围（外部可观察行为边界）的超载宣称 + 有意延期项 carrier 失效；按 audit-execution.md P1「contract/scope gap that will resurface as rework or a live defect」，且 compat 纪律明令「无 active case 期间不得宣称兼容」。代码面本身诚实（nop-eql README 权威口径与实现一致），故不升 P0。
- **Why-new**：WI6 收口审计 pass 基于计划面自洽，未对 roadmap 行文做逐项勾稽；WI7–WI9 复审未触 nop-eql；本审计首次逐项核对行文∪计划∪代码三面。
- **Suggested carrier / Disposition**: → WI11（修复 = 二选一：roadmap WI6 行文勘误锚收窄为九族口径并逐项登记延期/未覆盖面（**需 roadmap-face 编辑授权**，勾选态只读不动），或补登记缺口至 `docs/issues/` + 后续 WI 承载）

### F-2 — P3（叙述计数漂移，erratum 类）：nop-dao 测试块计数宣称 127 实测 128（cache 12 实测 13）

- **Anchor**：`modules/nop-dao/README.mbt.md` L88（「包级合计 127 test 块」「`cache` 包 12 test 块」）；`modules/nop-dao/src/cache/README.mbt.md` L37（「12 test 块」）；`docs/logs/2026/12-31-nop-orm-compat.md` WI9 节（「cache 包 12 test 块…包级 113→127」）。
- **Evidence**：审计者独立逐文件重计（§RAW-4）：cache_wbtest.mbt 实为 **13** 块（region/键形、模型位、读穿透、写穿透、一级优先、fence CAS、flush evict、txn 聚合、租户隔离、逻辑删除交互、批量聚合、宿主边界登记、版本化值解包）；包级合计 **128**（92+21+15）。WI9 链 113→127 与 12 块两处宣称同差 1——四后端 `check-test-counts` 基线（2658/2601/2603/2663）本身正确且实跑吻合，差异仅在 test 块叙述计数。
- **Severity rationale**：P3——计数权威面（moon test 输出 + check-test-counts 基线）自洽且已实证；漂移仅叙述面，无行为后果（lesson 18 勘误锚口径）。
- **Why-new**：WI9 复审/收口以 check-test-counts 为准，未重计包级块数。
- **Suggested carrier / Disposition**: → WI11（勘误三处叙述计数为 13/128）

## 3. 分项复核记录（scope 逐条）

### 3.1 运行时/Session 面（WI2–WI5）——verified

- **7 状态机**：`session/entity_state.mbt` 头注七态 + 谓词与上游 `git show 5b0e96ca:.../OrmEntityState.java` L14–56 逐谓词吻合（isUnsaved=TRANSIENT|SAVING、isAllowLoad=PROXY|MANAGED|DELETING、isGone=MISSING|DELETING|DELETED，§RAW-3）；行锚（markMissing L457、save L548-551、delete L1072-1083）实读在位。
- **测试族实测**：session 30（orm_session 15 + cascade 7 + session 8：状态谓词/迁移表/flush 写序/MISSING 装载失败投影/flush 失败保脏/同表覆盖/EVersionChanged 逐参/级联派发序/孤儿/dirty 最小更新集）+ txn 23（INV-TX1–TX8：REQUIRED/REQUIRES_NEW 挂起恢复/Join/MANDATORY/NEVER/afterCommit Commit→AfterCommit 序/@Tx 注解/SingleSession 复用/读写路由冷却回落半开恢复）+ tenant 15（fill 不覆盖非空/无租户 fail-closed/protect L652-661 锚/temp 全路径恢复/VFS 隔离/按租户缓存分桶）+ logical_delete 11（on_save_init/on_delete_convert 同列仅 newDeleteVersion/绕过位/delete_flag_filter/newDeleteVersion 单调）+ shard 9（四 policy 闭集/缺键 FAIL fail-fast/DEFAULT/NONE/FANOUT 归并/WI2 面回退零重建）。成员 native 全绿实跑（§RAW-1）。
- 上游锚抽验：DaoConstants `DEFAULT_TENANT_ID="0"` @ pin L17 实读吻合；tenant/shard 错误名面逐条见 §3.6。

### 3.2 EQL 面（WI6）——verified 交付面，范围宣称缺口见 F-1

- 九族实现+契约向量在案：semantic.mbt ~753 行 + semantic_contract.mbt 10 块（3VL Triage 真值表 / ROWNUM 三方言互斥三层包裹 / nav join_of fail-closed / NULLS gate 改写键 / VALUES 双形 Capability.values_form / window / INTERVAL/datetime / 子查询 / JOIN 七族）；包级 20 块（contract 7 + parser 3 + semantic 10），四后端随全树绿。
- Capability 位与上游 dialect.xml 抽验吻合：mysql `defaultNullsFirst="true"` + 无 OffsetFetch 分页 vs MoonBit `supports_fetch:false/nulls_order:false/RowConstructor`；oracle `OffsetFetchPaginationHandler + supportNullsFirst` vs `supports_fetch/rownum_paging/nulls_order:true`。
- `AT TIME ZONE`/`CAST/UUID/collate 拒绝`/死标志零实现零登记——F-1。

### 3.3 DQL/QueryBean 面（WI7）——verified

- `modules/nop-query` 三包 test 块审计者重计 **41**（model 14 + exec 19 + sqllib 8），与委派简报「Filter TreeBean→Cond 41 test blocks」逐位吻合；WI7 复审回执在案（DELIVERED 28 + 本 WI 13）。
- 抽验在案锚：count `query_to_count_sql`（DaoQueryHelper:274 解耦形）、exists 只判主查询（OrmEntityDao:591）、timeout/distinct/disableLogicalDelete 边界族（exec_wbtest:621）、Filter 直映 14 操作 + 非直映 `EUnsupportedFilterOp` 封闭集（FilterBeanConstants FILTER_OP_*）；CrudBizModel 路径裁决（biz 运行时归 service-runtime WI2、本 WI 只交付 query/store 面）与 `nop-biz/src/core/ops.mbt` 批量上限锚（`getMaxBatchSize` L474-493 投影）实读在位。

### 3.4 缓存面（WI9）——verified

- 五契约族 13 块逐族上游实名锚（§RAW-4 逐块名）；上游锚实读抽验：`EntityPersisterImpl.java` init L78/L95（`useGlobalCache` 双半区）、读穿透 L543、写穿透 missing 分支 invalidate+removeAsync L555-561、repairGlobalCache L573-582 `tryAcquireRepair` CAS 唯一回填公式、pendingTxnEvictKeys 事务级聚合 listener L592-600、`getCacheKey` 租户前缀 L649——MoonBit cache 面 region/键三支/读穿透 loader-恰一次/写穿透双分支/一级优先/flush evict fence+墓碑/聚合 listener afterCommit 派发 rollback 仅清理/fence 迟到回填 CAS 必败/租户键隔离/LD 同路失效/批量聚合/宿主边界登记表四行（`host_boundary_registry()` cache.mbt:508）逐位对应（§RAW-3）。
- 已裁定偏离四处按 mandate 不重立（EntityCacheModelBits 显式位面 probe 披露 / CAS 败者 miss 投影降级表 / removeAsync→墓碑+fence 宿主边界行 / 最小关联缓存范围裁定 13）——README 双表披露在案，与裁定文本一致。
- 计数叙述差一处——F-2。

### 3.5 扩展/竖切片面（WI8+WI9 消费）——verified

- `dynamic` 8 块（列存取/四类边界表逐类/compute·view 只读拒绝/component 嵌套列映射/domain 扩列 wire 消费 WI1 映射/同一 session 面 SaveOp/响亮投影）+ `ext` 3 块（实体/DAO/方言三扩展点，替换语义 + 回退缺省动态工厂 + Capability 输入变换叠加）+ `slice` 12 块（C1–C12：读命中/miss/INSERT·最小 UPDATE 逐字派发/flush 失败保脏/事务提交回滚事件序/租户 fill+filter+跨租户 fail-closed/LD 读计划/WI9 占位→消费/C11 二级缓存开关/C12 租户键隔离）。
- `WI9_CACHE_CARRIER` 占位升级消费（裁定 12 兑现）与 INV-SL3 占位→实现差异诚实披露在案；BridgeDriver「桥内全行应用/全等匹配非 SQL 引擎」边界在 case 表 C4 + README 双面诚实声明。

### 3.6 错误谱系——verified

- MoonBit 侧 12 个 ORM 错误码逐一对上游 `git show 5b0e96ca:nop-persistence/nop-orm/src/main/java/io/nop/orm/OrmErrors.java` 实读吻合（§RAW-5）：`nop.err.orm.dao.update-entity-not-managed`(L200)、`entity.no-entity-name`(L176)、`save-entity-not-transient`(L303)、`entity-version-changed`(L310)、`flush-loop-count-exceed-limit`(L257)、`entity-prop-not-allow-set`(L224)、`missing-tenant-id`(L243)、`missing-tenant-id-in-context`(L246)、`not-allow-process-entity-in-other-tenant`(L253)、`dirty-entity-set-not-allow-change-tenant`(L390)、`shard-condition-missing`(L348)——行锚与 MoonBit 头注声明的行号逐一吻合。值谱系单一（nop-core Value/SqlDesc，无第二套同名模型）；绑定值走 `?` 占位（INV-S6），零 SQL 文本拼接。

### 3.7 无反射约束——verified

- `modules/nop-dao/src` + `modules/nop-eql/src` + `modules/nop-query/src` 全量 grep `reflect|getClass|forName|instanceof|dynamic_cast` **零命中**；反射替代显式注册表面（EntityRegistry/DaoRegistry/DialectRegistry）即为 WI8 三扩展点交付面，README/owner doc 登记在案（roadmap L71 口径）。

### 3.8 后端矩阵与证据口径——verified（除 F-2）

- 四后端 `node tools/check-test-counts.mjs 2658,2601,2603,2663` exit 0（§RAW-2），与 WI9 交付宣称及 WI9 收口复审记录逐位吻合；unsupported 4（wasm-gc）/2（native）为 target 依赖既有位，与宣称一致。
- README 保真/降级表、case 表 C1–C12、INV 块（SE/CA/TX/SS/RW/D/QF/SL/EX 系列）与代码逐一对得上；门禁宣称（moon-check/fmt/info/age-docs/plan-status）有 RAW payload 锚在 plan 收口节。
- 冻结面：`git status --porcelain` 空；WI1–WI9 全 [x]、WI10–WI14 未勾（勾选态 coordinator-only，本审计零 roadmap 改动）；WI8/WI9 计划收口节 receipt 语法 canonical、findings 无 `findings=` 伪记号。

## 4. Verdict

**findings 2** —— P0 0；P1 1（F-1，未裁决：roadmap WI6 行范围超载 + 延期 carrier 环形，carrier WI11，**需 roadmap-face 编辑授权**）；P3 1（F-2 计数勘误，carrier WI11）。运行时/EQL 交付面/DQL/缓存/扩展竖切片/错误谱系/无反射/后端矩阵全部 verified；已裁定偏离未重立。

## RAW（决定性证据 verbatim）

### RAW-1 nop-dao 成员 native + 全树 native（2026-12-31 本审计亲测）

```
$ cd modules/nop-dao && moon test --target native
Total tests: 2663, passed: 2661, failed: 0, unsupported: 2.   (exit 0)
$ cd /Volumes/data2/app/nop-moonbit && moon test --target native
Total tests: 2663, passed: 2661, failed: 0, unsupported: 2.   (exit 0)
```

### RAW-2 四后端 check-test-counts

```
$ node tools/check-test-counts.mjs 2658,2601,2603,2663
wasm: Total tests: 2658, passed: 2658, failed: 0.
wasm-gc: Total tests: 2601, passed: 2597, failed: 0, unsupported: 4.
js: Total tests: 2603, passed: 2603, failed: 0.
native: Total tests: 2663, passed: 2661, failed: 0, unsupported: 2.
exit=0
```

### RAW-3 上游锚实读抽验（pin 5b0e96ca，git show）

```
GenerationFence.java:72  boolean tryAcquireRepair(String cacheKey, long readGen) {
                         return fenceFor(cacheKey).compareAndSet(readGen, readGen + 1); }
EntityPersisterImpl.java:95  this.useGlobalCache = entityModel.isUseGlobalCache() && CFG_ENTITY_GLOBAL_CACHE_ENABLED.get();
EntityPersisterImpl.java:543 loadFromGlobalCache → VersionedCacheValue.unwrap(globalCache.get(getCacheKey(entity)))
EntityPersisterImpl.java:555 if (entity.orm_state().isMissing()) { genFence.invalidate(...); globalCache.removeAsync(...); }
EntityPersisterImpl.java:592+ private final ConcurrentHashMap<ITransaction, Set<String>> pendingTxnEvictKeys
OrmEntityState.java:14-56  TRANSIENT/SAVING/PROXY/MANAGED/MISSING/DELETING/DELETED + isUnsaved/isAllowLoad/isGone
DaoConstants.java:17       String DEFAULT_TENANT_ID = "0";
mysql.dialect.xml:7        defaultNullsFirst="true"
oracle.dialect.xml:16,112  OffsetFetchPaginationHandler / supportNullsFirst="true"
```

### RAW-4 审计者独立 test 块重计（grep '^test ' 逐文件）

```
cache 13 | driver 4 | dynamic 8 | ext 3 | logical_delete 11 | session(cascade 7 + orm_session 15 + session 8)=30
shard 9 | slice 12 | tenant 15 | txn 23  →  包级合计 128（README/log 宣称 127，差 1）
nop-query: model 14 + exec 19 + sqllib 8 = 41   nop-eql: contract 7 + parser 3 + semantic 10 = 20
```

### RAW-5 错误谱系对账（MoonBit 全部 ORM 错误码 ↔ 上游 OrmErrors.java 行号）

```
nop.err.orm.dao.update-entity-not-managed ↔ L200   nop.err.orm.entity.no-entity-name ↔ L176
nop.err.orm.save-entity-not-transient ↔ L303       nop.err.orm.entity-version-changed ↔ L310
nop.err.orm.flush-loop-count-exceed-limit ↔ L257   nop.err.orm.entity-prop-not-allow-set ↔ L224
nop.err.orm.missing-tenant-id ↔ L243               nop.err.orm.missing-tenant-id-in-context ↔ L246
nop.err.orm.not-allow-process-entity-in-other-tenant ↔ L253
nop.err.orm.dirty-entity-set-not-allow-change-tenant ↔ L390
nop.err.orm.shard-condition-missing ↔ L348         （12/12 吻合，行锚逐条实读）
```

### RAW-6 F-1 零实现/零登记实证（grep 计数）

```
modules/nop-eql/src + modules/nop-query/src:
  grep -i 'time.zone|timezone'      → 0 命中
  grep -i 'cast|collate|uuid'       → 0 命中
  grep 'ROLLUP|upsert|returning|FOR UPDATE|NOWAIT|AT TIME ZONE|GROUPING' → 0 命中
docs/plans/nop-orm-compat/2026-12-29-a000-wi7-orm-querybean-compat-plan.md:
  grep 'ROLLUP|upsert|returning|别名归一|FOR UPDATE' → 0 命中；Deferred 节 verbatim「EQL 语法 → WI6」（环形）
docs/plans/nop-orm-compat/2026-12-31-a700-wi8-orm-extensions-compat-plan.md:
  grep '可搜索加密|searchable|加密' → 0 命中
WI6 计划 (c) L74 Deferred 行不含 AT TIME ZONE / CAST/UUID/collate 拒绝 / 方言死标志
```

---

报告冻结。findings 处置状态只存在于各自 carrier（F-1/F-2 → WI11），本报告不做后续状态维护。
