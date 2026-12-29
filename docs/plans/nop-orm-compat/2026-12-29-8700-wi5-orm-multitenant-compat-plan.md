---
status: active
mission: nop-orm-compat
work-item: WI5
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-8700-wi5-orm-multitenant-compat-plan 多租户/逻辑删除/分片兼容

> Source: `docs/roadmaps/nop-orm-compat-roadmap.md` WI5；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps WI3 ✓ + WI4 ✓ + db-schema WI2 ✓ + parity WI1 ✓；Deliverable：多租户/逻辑删除/分片兼容证据。
>
> 实名勘误：上游 pin 处无 `TenantContext`/`IOrmTenantProvider` 类名；租户上下文实名面为 `ContextProvider.currentTenantId()` + `EntityPersisterImpl` 填充/跨租户保护 + `TenantOrmSessionEntityCache`（见 Closed Adjudication (a)）。

## Current Baseline

- moon.work 63 members；orm WI1-WI4 ✓（模型语义/CRUD/状态机 session/事务）；runner adapter ✓；WI2 db-schema DDL 投影含 shard 回退面（评审对账）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：租户自动过滤/填充/临时切换/跳过/跨租户保护/缓存与 VFS 隔离；`delVersion`/`deleted` 自动初始化、删除转 UPDATE、查询过滤、实体状态、`CrudBizModel` 内置操作与绕过/`findLogicalDelete` 形；分片投影面。逐文件实名锚定见 Closed Adjudication (a)。

## Closed Adjudication

### (a) 上游逐语义族实名文件 pin（@ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 亲探；HEAD `7ade1ff65c` 祖先已验）

- 租户族：`nop-kernel/nop-api-core/src/main/java/io/nop/api/core/context/ContextProvider.java`（`currentTenantId()` 上下文源）；`nop-persistence/nop-orm/.../persister/EntityPersisterImpl.java` L447-467 + L652-661（tenantPropId 空则填 `ContextProvider.currentTenantId()`，非空不匹配抛跨租户错 = fail-closed）；`nop-persistence/nop-orm/.../session/TenantOrmSessionEntityCache.java`（session 一级缓存按 tenantId 分桶 = 缓存隔离）；`nop-persistence/nop-orm/.../sql/GenSqlHelper.java` L101-105/L485-487（SQL 侧 tenant 列 eq 过滤/插入列）；`nop-persistence/nop-orm-eql/.../param/TenantParamBuilder.java`（EQL 参数面，编译期注入归 WI6/WI7）；`nop-persistence/nop-dao/.../DaoConstants.java` L17（`DEFAULT_TENANT_ID="0"`）；`nop-kernel/nop-core/.../resource/tenant/TenantAwareResourceLoadingCache.java` 等（VFS 资源按租户隔离声明）；错误面 `nop-orm/.../OrmErrors.java` L243/L246/L253/L390（`ERR_ORM_MISSING_TENANT_ID`/`..._IN_CONTEXT`/`ERR_ORM_NOT_ALLOW_PROCESS_ENTITY_IN_OTHER_TENANT`/`ERR_ORM_DIRTY_ENTITY_SET_NOT_ALLOW_CHANGE_TENANT`）。
- 逻辑删除族：`nop-persistence/nop-orm-model/.../OrmEntityModel.java` L82-83/L322/L357（`deleteVersionPropId`/`deleteFlagPropId`/`isUseLogicalDelete`）；`nop-persistence/nop-orm/.../persister/LogicalDeleteHelper.java`（onSave：flag 空初始化 `DaoConstants.NO_VALUE`、version 空初始化 0；onDelete：flag/version 同列时写 `env.newDeleteVersion()`，异列时 flag=`YES_VALUE` + version=newDeleteVersion）；`nop-persistence/nop-orm/.../persister/EntityPersisterImpl.java` L308（persist 前 onSave）/L338-339（delete 转 UPDATE 判定）/L838-839（Example 查询自动补 flag 过滤）；`nop-persistence/nop-orm/.../sql/GenSqlHelper.java` L495（集合加载 SQL deleteFlag 过滤）；`nop-persistence/nop-orm/.../support/OrmEntity.java` L737-743 + `IOrmEntity.java` L307-309（`orm_disableLogicalDelete` 绕过位）；`IOrmSessionFactory.compileSql(..., disableLogicalDelete, ...)` + `EqlTransformVisitor.collectDefaultEntityFilter()`（编译期默认过滤，归属 WI6/WI7 载体）；`CrudBizModel.findLogicalDeleted()` 仅 service 层复用形（Non-Goal，见 (f)）。
- 分片族：`nop-persistence/nop-dao/.../shard/`（`IShardSelector`/`MissingShardPolicy` NONE·FAIL·DEFAULT_SHARD·FANOUT、FAIL 抛 `ERR_ORM_SHARD_CONDITION_MISSING` fail-fast/`ShardSelection` 单 querySpace 约束/`ShardAlgorithms`）；`nop-persistence/nop-orm/.../loader/FanoutQueryPlan.java` + `ForcedShardSelector.java`（fanout 归并）；`nop-persistence/nop-orm/.../ddl/ShardDdlHelper.java`（N 表展开，已由 WI2 交付）；`nop-persistence/nop-orm-eql/.../compile/ShardMarkerInjector.java`（EQL 分片标记，归 WI6）。

### (b) DELIVERED vs DELTA（nop-dao 对账）

- DELIVERED（零重做）：`modules/nop-dao/src/session/`（WI2 7 状态机/identity map/flush 写序/assemble DELETING·DELETED 跳过，`entity_state.mbt` + `orm_session.mbt`）；`modules/nop-dao/src/txn/`（WI4 事务传播/afterCommit/SingleSession/读写路由，zero-redo）。
- DELTA（本 WI 残留面）：租户面（填充/过滤/临时切换/跳过/跨租户保护 fail-closed/缓存分桶声明）、逻辑删除面（自动初始化/删除转 UPDATE/查询过滤/绕过位）、分片运行时投影面（selector/policy/fanout 投影）——落 `modules/nop-dao/`（session/txn 包旁新增或包内 additive，执行者按现有包结构定，不改已交付 session/txn 语义）。

### (c) 删除转 UPDATE × 状态机交互形（对齐已交付 EntityState 面）

- 形状：session `internalDelete` 将 MANAGED→DELETING（已交付 `orm_session.mbt`）；flush 派发时 persister 判 `isUseLogicalDelete && !disableLogicalDelete` → 调 `LogicalDeleteHelper.onDelete` 置 flag/version 后按 **UPDATE**（dirty 写集）而非 DELETE 派发，终态仍 DELETED（`persisterPostDelete` 形）；`TRANSIENT|SAVING` 无行可删路径与 `MISSING` 不动路径不改变。证据对齐已交付状态机谓词（`is_gone`/`is_deleted`）与 assemble DELETING·DELETED 跳过，不重做状态机。

### (d) 分片 wire-not-rebuild 裁决

- WI2 已交付 `nop-orm-model` DDL shard 回退面（`create_table_sharded`/`shard_table_names`，`shardTableName ?? tableName` 回退 + INV-DE3 fail-closed，`src/ddl/dialect_wbtest.mbt`）：本 WI **只 wire 消费**（N 表展开语义），不重建。
- 新建 DELTA 仅运行时投影：分片路由选择（selector/strategy 形）、缺分片键 fail-fast（FAIL/`ERR_ORM_SHARD_CONDITION_MISSING` 形）、fanout 归并投影面、事务一致性声明（复用 WI4 TxTemplate，不重做事务）。

### (e) 证据形

- 契约测试族全部以注入闭包/trait 承载边界（selector、tenant 上下文源、tx 资源均为注入闭包或 Mock trait），零真实连接、零真实多数据源；事件序断言形（与 WI2/WI4 证据形同构）。

### (f) 排除（并入 Non-Goals）

- EQL 编译期默认过滤/分片标记注入（`EqlTransformVisitor`/`ShardMarkerInjector`）→ WI6/WI7 载体；`CrudBizModel` 运行时含 `findLogicalDeleted` → service-runtime WI2；真实多数据源/分片中间件 → 宿主；SQL 方言 → db-schema。

### (g) effort 边界

- 单 work item（WI5），2 Phase（契约+证据 / 复审+收口），一个结果面（`modules/nop-dao` + 兼容证据）；不跨 plan 拆分。

## Goals

- 增量落位（DELTA 已裁定，见 Closed Adjudication (b)——session/txn 既有块零重做）：
  - 租户面投影：自动过滤/填充/临时切换/跳过/跨租户保护（fail-closed）/缓存与 VFS 隔离声明。
  - 逻辑删除面：`delVersion`/`deleted` 自动初始化、删除转 UPDATE、查询过滤、实体状态交互（对齐 WI2 状态机）、绕过/findLogicalDelete 形。
  - 分片投影面（对齐 db-schema WI2 shard 回退裁决）。
  - 证据：契约测试族（注入闭包先例形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实多数据源/分片中间件（宿主）；SQL 方言（db-schema）；CrudBizModel 运行时（service-runtime WI2 后续）；EQL 编译期默认过滤/分片标记注入（WI6/WI7 载体）。

## Task Route

- Type: `implementation`（多租户/逻辑删除/分片契约）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-29-8700-wi5-orm-multitenant-compat-plan.md` |

## Phase 1 — 契约 + 证据 + 全树验证

Targets: `modules/nop-dao/**`（DELTA 面，见 Closed Adjudication (b)）, owner doc 状态同步, 本计划

- [x] Add: 租户/逻辑删除/分片语义投影 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-norm5-1-1 exit=0 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca
- pass moon-check-all exec-norm5-1-2 exit=0 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca
- pass moon-fmt exec-norm5-1-3 exit=0 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca
- pass moon-test-all exec-norm5-1-4 exit=0 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca
- pass moon-test-member exec-norm5-1-5 exit=0 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca
- pass moon-info exec-norm5-1-6 exit=0 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca
- pass age-docs exec-norm5-1-7 exit=0 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca
- pass plan-check exec-norm5-1-8 exit=0 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca
- payload 7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca base=d288e9f02f87808506097be655e515adf254b00d paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/persistence-and-orm.md","docs/plans/nop-orm-compat/2026-12-29-8700-wi5-orm-multitenant-compat-plan.md","modules/nop-dao/README.mbt.md","modules/nop-dao/moon.mod","modules/nop-dao/src/logical_delete/README.mbt.md","modules/nop-dao/src/logical_delete/logical_delete.mbt","modules/nop-dao/src/logical_delete/logical_delete_wbtest.mbt","modules/nop-dao/src/logical_delete/moon.pkg","modules/nop-dao/src/shard/README.mbt.md","modules/nop-dao/src/shard/moon.pkg","modules/nop-dao/src/shard/shard.mbt","modules/nop-dao/src/shard/shard_wbtest.mbt","modules/nop-dao/src/tenant/README.mbt.md","modules/nop-dao/src/tenant/moon.pkg","modules/nop-dao/src/tenant/tenant.mbt","modules/nop-dao/src/tenant/tenant_wbtest.mbt"]

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

## Independence Record

- Plan author: lead · Plan review: norm5-plan-reviewer · Executor: norm5-executor · 复审: norm5-reverifier · Closure audit: norm5-closure-auditor（互异、冷启动；与 norm4/nmod3/nmod2/nmod1/norm3/ndsl5/ndsl4/neng4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-8700-wi5-orm-multitenant-compat-plan-1-9f4c2a71 to norm5-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-8700-wi5-orm-multitenant-compat-plan-1-9f4c2a71
  - 冷启动亲验：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 为上游 HEAD `7ade1ff65c` 祖先（`git merge-base --is-ancestor` 通过，`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 逐文件亲探）。
  - Closed Adjudication 七项闭合：(a) 租户/逻辑删除/分片三族逐文件实名 pin 在位（含 `TenantContext`/`IOrmTenantProvider` 勘误——上游实名面为 `ContextProvider.currentTenantId()`/`EntityPersisterImpl` L447-467/`TenantOrmSessionEntityCache`/`LogicalDeleteHelper`/`MissingShardPolicy` FAIL fail-fast/`FanoutQueryPlan`）；(b) DELIVERED session(WI2)+txn(WI4) 零重做、DELTA=租户/删除/分片残留面；(c) 删除转 UPDATE×状态机交互形对齐已交付 EntityState/assemble 面；(d) 分片 wire-not-rebuild：WI2 `nop-orm-model` shard 回退面（INV-DE3）只消费，运行时投影为新建 DELTA；(e) 证据形=注入闭包/trait 事件序断言；(f) 排除四项归位；(g) 单 work item 两 Phase 边界成立。
  - keys 与 project-context.md/WI4 先例一致；`## Verification` 占位说明保留在位；标题编号 8600→8700 与文件名对齐；norm5 五方互异且与 23 个既有前缀全部互异。

## Execution

- Executor: norm5-executor
- 2026-12-29：WI5 单轮交付（冷启动独立执行者；上游 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 亲探 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`，Closed Adjudication (a) 租户/逻辑删除/分片三族实名文件对账；DELIVERED session(WI2)/txn(WI4) 面零重做零触碰——tracked diff 仅 `modules/nop-dao/moon.mod` additive 两行 + README，session/txn/driver 源文件零改动）：
  - 新包 `modules/nop-dao/src/tenant/`（tenant.mbt + tenant_wbtest.mbt 15 test + README + moon.pkg）：`TenantProvider` 注入 trait（ContextProvider.currentTenantId() 投影，闭裁决 (e) 注入闭包先例形）+ `MockTenantProvider` + `tenant_fill`（EntityPersisterImpl L447-467：空租户填上下文、已填不覆盖、上下文无租户 ERR_ORM_MISSING_TENANT_ID_IN_CONTEXT fail-closed、模型未声明 tenant 列零操作）+ `tenant_protect`（L652-661 跨租户 ETenantOtherTenant fail-closed）+ `tenant_guard_set`（OrmErrors L390 脏 MANAGED 实体改租户列拒绝，TRANSIENT 初始化不受限）+ `require_entity_tenant`（L243 ERR_ORM_MISSING_TENANT_ID 位）+ `tenant_filter`/`apply_tenant_filter`/`TenantFilter::sql`（GenSqlHelper L101-105/L485-487 eq 过滤投影 + TenantParamBuilder 参数名位，注入可观察；`disabled` = orm_disableTenantFilter 跳过位）+ `DEFAULT_TENANT_ID="0"`（DaoConstants L17）/`effective_tenant` 缺省回落 + `with_temp` 临时切换（ContextProvider switch 投影，成功/抛错全路径恢复）+ `TenantOrmSessionEntityCache`（WI2 EntityCache 按 tenantId 分桶投影：懒建分区/幂等登记/跨租户零可见/remove_all/clear）+ `TenantResourceCache`（TenantAwareResourceLoadingCache VFS 隔离声明面）。租户上下文源 = 宿主注入；实体模型面消费 WI1 `nop-orm-model` `OrmEntityModel.tenant_prop`（wire-not-rebuild）；EQL 编译期注入归 WI6/WI7（Non-Goal (f)）。
  - 新包 `modules/nop-dao/src/logical_delete/`（logical_delete.mbt + wbtest 11 test + README + moon.pkg）：`DELETE_FLAG_NO=0`/`DELETE_FLAG_YES=1`（DaoConstants NO/YES_VALUE）+ `DISABLE_LOGICAL_DELETE_PROP="orm_disableLogicalDelete"`（IOrmEntity L307-309 逐字面）+ `DeleteVersionGenerator` 注入 trait/MockDeleteVersions 单调版本源（env.newDeleteVersion() 闭包面）+ `use_logical_delete`（OrmEntityModel L322 投影，消费 WI1 use_logical_delete/delete_flag_prop/delete_version_prop wire-not-rebuild）+ `on_save_init`（LogicalDeleteHelper onSave：flag 空初始化 0/version 空初始化 0，已有值不覆盖，非逻辑删除模型零操作；EntityPersisterImpl L308 persist 前调用位）+ `on_delete_convert`/`DeleteWritePlan`（L338-339 delete→UPDATE 判定：异列 flag=1+newDeleteVersion、同列仅写 newDeleteVersion；绕过位/非逻辑删除模型 → 物理 DELETE；转换面不触碰实体状态——终态 DELETED 归 WI2 状态机 persisterPostDelete 位，闭裁决 (c)）+ `delete_flag_filter`（L838-839 + GenSqlHelper L495 查询自动补 `flag = 0`，注入与否可观察）+ `compile_sql`/`CompiledSql`（IOrmSessionFactory compileSql disableLogicalDelete 形，disable 位随计划承载；EqlTransformVisitor 编译期默认过滤归 WI6/WI7，`CrudBizModel.findLogicalDeleted()` service 层 Non-Goal (f)）。
  - 新包 `modules/nop-dao/src/shard/`（shard.mbt + wbtest 9 test + README + moon.pkg）：`SHARD_CONDITION_MISSING="ERR_ORM_SHARD_CONDITION_MISSING"` 错误码字面 + `ShardMissingPolicy` 四值闭集（MissingShardPolicy NONE/FAIL/DEFAULT_SHARD/FANOUT 逐值）+ `ShardSelector` 注入 trait（IShardSelector 投影）+ `ForcedShardSelector` 强制分片投影 + `ShardSelection` 单 querySpace 约束（结构单字段承载）+ `FanoutQueryPlan`/`fanout_plan`（**wire 消费 WI2 已交付 `nop-orm-model` `@ddl.shard_table_names`**：空 physical 数组回退逻辑表名、显式 N 表展开、重复/空串 loud fail-closed——INV-DE3 只消费零重建，闭裁决 (d)）+ `resolve_shard`/`ShardRoute` 路由闭集（缺键 FAIL fail-fast/DEFAULT_SHARD 回落逻辑表名/FANOUT 全表归并/NONE 按逻辑表；命中键走 selector）。分片事务一致性复用 WI4 `TxTemplate` 面零重做；`ShardMarkerInjector` 归 WI6（Non-Goal (f)）。
  - 证据（闭裁决 (e)）：35 契约 test 全注入闭包/事件序可观察断言，零真实上下文源/连接/数据源——tenant 15（填充 5/保护 2/脏列拒绝/过滤注入+bypass+fail-closed/临时切换两路径恢复/缓存分桶隔离/VFS 隔离/L243 面）、logical_delete 11（初始化 3/转换 4 含事件序版本单调/查询过滤 2/版本源）、shard 9（闭集/命中单分片/FAIL fail-fast/DEFAULT/FANOUT 回退/N 表展开/WI2 loud 消费/强制选择器）。
  - 发布要件：module README（包布局 3 行 + 保真/降级表 4 行 + 包计数 57→92）、三新包 README.mbt.md、moon.mod description WI5 additive + `nop-orm-model@0.1.0` 一行 import（shard wire 消费 `@ddl.shard_table_names` 所需，依赖无环：nop-orm-model 仅依赖 nop-core/nop-eql）、owner doc `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md` §3 后租户/删除/分片落位段、`moon info` mbti 再生（gitignore 生成物 tracked 零 diff）。
  - 门禁（全部复跑实测）：`moon check --deny-warn` / `--target all` / `moon fmt --check` exit 0；全树 `moon test --target all` exit 0——wasm 2255/2255 · wasm-gc 2216=2212+4 · js 2218/2218 · native 2260=2258+2（对基线 2220/2181=2177+4/2183/2225=2223+2 均匀 +35 = 本执行者 35 块，零回退零失败）；`node tools/check-test-counts.mjs 2255,2216,2218,2260` exit 0；成员级 `cd modules/nop-dao && moon test --target all` exit 0（tenant 15/logical_delete 11/shard 9 ×4 后端全绿）；`moon info` exit 0 mbti 零 tracked diff；age-docs 三检 / `check-plan-receipt-format`（5 plan 0 malformed）/ `plan-status --check`（pending-reverify 预期）/ `check-log-order` exit 0。
  - 偏差：①并行执行者 nmod4（nop-biz-model 新 module 在途，非本 touch surface）门禁窗口归因披露——本轮全树 gate 四后端全绿未受其在途中间态阻断，基线对账按本执行者 +35 均匀计；②`moon.mod` 一行 additive import（shard wire-not-rebuild 消费 WI2 面所需，超初步 touch surface 一项，additive-only）；③Phase 2 复审未自签——归 norm5-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-norm5-reverifier-1-e1a85fdb（norm5-reverifier 冷启动独立，零编辑）：三面逐项对照上游 pin 亲验全闭合（tenant fill no-overwrite L138+ETenantMissingInContext fail-closed+no-column no-op/cross-tenant ETenantOtherTenant L148-164/guard L170-183 对 OrmErrors L390/require L116-124 对 L243/filter 注入可观察 `table.column = :tenant`/DEFAULT_TENANT_ID="0" L40/fallback L85-90/with_temp 双路径 restore L243-256/逐租户桶隔离；logical-delete on_save_init 0/0 no-overwrite L101-114/on_delete_convert → DeleteWritePlan flag=1+newDeleteVersion 同列仅 version L141-146+bypass→物理 writes:[]+不触实体状态 WI2 终态保留/filter inject-or-not L161-171/compile_sql disable L182-197；shard 4 值闭集+FAIL → EShardConditionMissing 字面量对 MissingShardPolicy.java L17+fanout_plan L94-99 wire 消费 WI2 @ddl.shard_table_names 空回退+tx 一致性 WI4 声明面）；EQL compile-stage 无代码在案=Non-Goal (f) 合规；偏差①-③成立（moon.mod additive import 无环亲验——nop-orm-model 仅依赖 nop-core+nop-eql）；substance 抽查 pass（wildcard 断言族/双路径 restore/FAIL 字面量 assert_eq/单调 version）；门禁复跑全 exit 0（2255/2216=2212+4/2218/2260=2258+2 与声明逐位、info 仅声明 README/moon.mod diff）；snapshot 零漂移 payload=e1a85fdb904459ce1ab95e4cc1f1435d0e9ea41ee49202c8695ed4befa5f0a89 base=d288e9f
## Closure
- dispatch audit #audit-norm5-closure-auditor-1-71797171 to norm5-closure-auditor
- accepted #audit-norm5-closure-auditor-1-71797171: 2026-12-29 WI5 多租户/逻辑删除/分片兼容 冷启动独立收口审计 pass（norm5-closure-auditor 冷启动零编辑，norm5 五方互异且与 23 既有前缀全异，HEAD d288e9f）：commit-plan --snapshot 17 声明路径重放逐位一致 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca base=d288e9f02f87808506097be655e515adf254b00d（e1a85fdb 为执行/复审时点历史值——lesson-10 renewal 链在案，pass/payload 豁免行续期=本编辑 hash 中性）；substance 抽检 pass（tenant fill 空≠填/无上下文 fail-closed/跨租户 ETenantOtherTenant fail-closed/guard L390 TRANSIENT 豁免/with_temp 双路径 restore；on_delete_convert → DeleteWritePlan 绕过/非逻辑→物理 writes:[] 且零实体状态变更（WI2 终态 DELETED 保留）；shard FAIL 字面量 assert_eq+FAIL fail-fast+fanout_plan wire 消费 WI2 @ddl.shard_table_names；moon.mod 严格 additive+session/txn 零触碰）；回执形 pass（pass 行 grammar+置于 ## Verification、reverifier 回执在 Execution、Draft Review 9f4c2a71 配对、plan-status --check/check-plan-receipt-format/check-log-order exit 0）；复跑 exit 0（moon check --deny-warn、nop-dao scoped fmt 全 src、age-docs 三检、nop-dao js 179/179 含 tenant/logical_delete/shard 35）；roadmap WI5 勾选 post-commit payload 排除面；全树 fmt/test 当前红仅因 nmod4 在途 nop-biz-model 非本 WI 面（reverifier 全树全绿 run 对 WI5 成立）。 payload=7179717180113c940d1dbf1238fca23d877bdad5223ff20645796f5c3c95c8ca ownership=whole-files



## Deferred But Adjudicated

（真实多数据源/分片中间件 → 宿主；CrudBizModel 运行时 → service-runtime；SQL 方言 → db-schema）
