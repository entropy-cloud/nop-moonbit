# nop-orm-compat WI12 独立开放式审核报告（对抗式：隐藏语义漂移 / 弱证明 / 边界冒充）

- 日期：2026-12-31
- 审计者：morm12-open-auditor（冷启动独立，非 norm1–norm7 / ndb1–ndb4 / morm8 / morm9 / morm10 / morm11 全集 / lead 任一 actor）
- 审计对象：main @ `fda4308`（工作树 clean，`git status --porcelain` 空）
- 方法：`docs/skills/common/open-ended-audit-prompt.md`（对抗式，目标是找 WI10 深度审核的结构化清单漏掉的）
- 前置阅读：`docs/age-guides/audit-execution.md`；precedent 形：`docs/audits/2026/2026-12-31-model-compat-wi10-open-audit.md`；不重复对象：`docs/audits/2026/2026-12-31-orm-compat-wi10-deep-audit.md`（F-1/F-2 已由 WI11 消费，本审计不重立）
- 上游锚：nop-entropy pin checkout `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca`（只读实读；本审计实读 HEAD `c8bee6e4`，逐文件行锚）
- 结论（verdict）：**findings 7**（P0 0 / P1 3 / P2 2 / P3 2）——P1×3 均为「合同/语义缺口将复现为 live defect」级且未经裁定，**needs revision**（WI13 消费）；无 P0。WI10 深审的 verified 面（状态机谓词/错误谱系/后端矩阵/冻结面/计数勘误落地）经本审计独立反证复核**保持可靠**；本审计增量集中在深审 spot-check 未覆盖的**跨层注入语义与投影保真度**层。

## 1. 结论概述

三个 P1 全部是同一审计盲区的实例：深审对每个**包内**面做了「与上游实名锚逐位吻合」的 spot-check，但三个面在其**跨层接线**处与上游语义分叉且无登记——① EQL 编译期租户/逻辑删除过滤与分片标记注入路由到已关闭 WI6/WI7（OA-1，upstream GenSqlHelper 对每条实体 SQL 自动注入 tenant eq + deleteFlag=false，MoonBit EQL/Query 层零注入零登记）；② FANOUT 分片策略静默降级为单逻辑表（OA-2，upstream 空分片全集 fail-closed 抛 ERR_ORM_SHARD_FANOUT_NOT_SUPPORT）；③ 读写路由冷却语义三重漂移被 wbtest 钉成「语义」（OA-3，单冷却槽/无阈值/无时间半开/冷却回落写库，upstream 全部相反）。反证面：状态机 10 谓词 1:1（上游 L43–79 实读）、save 立即 flushSave 形恒等、postgres 第三方言 capability 抽验吻合、cache 墓碑 LRU 有界（无界增长疑点排除）、九族 EQL 逐族语义测试在案、冻结面与 actor 集干净、F-2 修复后 13/128 独立重计吻合。

## 2. Findings

### OA-1 — P1：EQL 编译期租户默认过滤 / 逻辑删除 flag 自动过滤 / ShardMarkerInjector 三面「归 WI6/WI7」路由到已关闭工作项——零交付、零延期登记、零 issue 承载（unreachable carrier + 兼容语义缺口）

- **Anchor**：`modules/nop-dao/README.mbt.md` Non-Goal 表行（「EQL 编译期租户默认过滤/分片标记注入（`TenantParamBuilder` 编译期/`ShardMarkerInjector`）| WI6/WI7 载体（Non-Goal）」）；`modules/nop-dao/src/tenant/tenant.mbt` L18/L43、`src/shard/shard.mbt` L20–21 + `src/shard/README.mbt.md` L16、`src/logical_delete/logical_delete.mbt` L30/L175 + `src/logical_delete/README.mbt.md` L20（「EqlTransformVisitor.collectDefaultEntityFilter 归 WI6/WI7」）；`docs/issues/ISS-0058-eql-syntax-residual-gap.md`（九子项均不含此三面）。
- **Evidence**（审计者独立实查）：
  1. `modules/nop-eql/src` 全部 + `modules/nop-query/src` 全部 grep `tenant|delete_flag` = **0 命中**——EQL→SQL 编译层不存在任何租户/逻辑删除自动过滤注入点。
  2. 上游实读：`GenSqlHelper.java` L485–502（`addFixedFilter`：`isUseTenant()` → 自动 `tenant_col = ?(MARKER_TENANT_ID, currentTenantId)`、`isUseLogicalDelete()` → 自动 `deleteFlag = false`，带 `"logicalDelete"` NameMarker）——上游**每条**经 ORM 编译的实体查询都被注入双过滤；`TenantParamBuilder.java`/`ShardMarkerInjector.java`（nop-orm-eql）为 EQL 编译期注入实体，在案存在。
  3. 路由可达性：WI6/WI7 均已 `[x]` 关闭；WI6 行勘误后口径（九族 ∪ ISS-0058）不含此三面；ISS-0058 九子项不含此三面；`docs/issues/` 无其他承载。即「归 WI6/WI7」指向的路由目标既未交付亦无处登记残余——model-compat OA-5「booking 已关闭 WI」同机理的 orm 实例集。
  4. 语义后果：MoonBit 侧任何走 EQL/QueryBean 编译路径的实体查询**不过滤已逻辑删除行、不按租户收敛**——上游兼容语义的静默缺失，will-resurface 为 live defect 形（查询返回软删行/跨租户行）。
- **Severity rationale**：P1——合同/覆盖缺口（compat 纪律「无 active case 不得宣称兼容」+ Non-Goals「有意偏离必须登记」双重不满足）；routing 注记位于**活文档**（非冻结面），勘误可行。WI5 本体面（`apply_tenant_filter`/`delete_flag_filter` 条件投影）诚实且已披露，缺口仅在 EQL 编译期注入本体。
- **Why-new**：深审 §3.2/§3.3 verified 的是九族语法面与 41 块 DQL 面，未对「EQL 编译期注入」路由做可达性勾稽；深审 F-1 的三面实例集（AT TIME ZONE 等）不含 tenant/LD/shard-marker 注入面。
- **Suggested carrier / Disposition**: → WI13（三选一：roadmap/README 行内勘误改为显式 ISS 登记 + 重开条件；或补 EQL 编译期注入交付；或 coordinator 落「EQL 注入 out-of-scope、调用方显式过滤」裁定——裁定须落权威面）。

### OA-2 — P1：FANOUT 分片策略静默降级为单逻辑表，与上游 fail-closed 语义相反；wbtest 把退化路由钉成「语义」

- **Anchor**：`modules/nop-dao/src/shard/shard.mbt` L142（`Fanout => ShardRoute::Fanout(fanout_plan(model, []))`——**硬编码空 physical 集**）+ L92–98（`fanout_plan` 文注「空 physical 经 WI2 面回退逻辑表」）；`shard_wbtest.mbt` L86–88（断言 `resolve_shard(Fanout)` 结果 `table_names == ["t_order"]`）；roadmap WI5 行（「分片路由/缺分片键 fail-fast/**fanout 归并**/事务一致性」已勾选）。
- **Evidence**（上游实读）：`MissingShardPolicy.java` L20–21——FANOUT =「按分片全集展开执行（执行引擎，plan 2321）。**仅 SELECT** 且满足引擎资格收口；非 SELECT 或越界形态归 `ERR_ORM_SHARD_FANOUT_NOT_SUPPORT`」；`ShardFanoutEngine.java` L90——不可归并构造/排序键未投影/**分片全集为空**）→ `ERR_ORM_SHARD_FANOUT_NOT_SUPPORT`；L49 另有 `ERR_ORM_SHARD_FANOUT_ROW_LIMIT_EXCEEDED` 归并行数上限。即上游三个 fail-closed/资格面（空全集显式失败、SELECT-only、行数上限）在 MoonBit 侧**全部缺失**，且 port 的 policy 解析路径（`resolve_shard`）永远传 `[]`——FANOUT 策略在该入口**不可能**产出真实多分片归并，恒回退单逻辑表（对不存在的物理表执行 = 错误行为），而上游同输入显式报错。README 披露的「空 physical 回退逻辑表」是 WI2 的 DDL **名字生成**回退（`shardTableName ?? tableName`），被挪用为分片全集空缺的策略语义——边界冒充形态。
- **Severity rationale**：P1——已勾选 WI 行宣称「fanout 归并」，实际策略路径零归并能力且把上游显式失败改成静默执行；负向（error）兼容面缺失。fanout_plan 直调入口可传 N 表（wbtest L99–100 在案），故实现底座在，缺口在 policy 接线 + fail-closed 面。
- **Why-new**：深审 §3.1 只验证「四 policy 闭集/缺键 FAIL fail-fast/DEFAULT/NONE/FANOUT 归并」的存在性（wbtest 名），未对上游 FANOUT 执行引擎语义（ShardFanoutEngine 资格/错误面）做对照。
- **Suggested carrier / Disposition**: → WI13（最小修复：空全集 → fail-closed 抛 `ERR_ORM_SHARD_FANOUT_NOT_SUPPORT` 投影 + `resolve_shard` 增 physical 全集入参；或 roadmap 行文收窄 + ISS 登记）。

### OA-3 — P1：ReadWriteRouter 冷却语义三重漂移被裁为「逐位投影」——单冷却槽 / 无阈值无时间半开 / 冷却副本读回落写库（上游恒不落写库）

- **Anchor**：`modules/nop-dao/src/txn/routing.mbt` L63（`mut cooldown : String?` 单槽）+ L76–95（route：冷却命中 → `"write"`）+ L99–105（`report_failure` 立即冷却、无阈值）+ L109–118（仅显式 `report_success` 解除）；头注 L8–9（「读 hint 命中冷却中副本 → 亦回落写库（fail-safe 一致形）」自称上游 L109–110/L131+ 投影）；`txn_wbtest.mbt` L458–466（INV-RW2 断言冷却 → `"write"`）。
- **Evidence**（上游实读）：① per-replica 状态：`ReplicaChannel.java` L23 `private volatile long cooldownUntil`、L43 `isCooling(now)`、L50 `canProbe`（时间半开）、L65 `recordFailure(int threshold, long cooldownMillis, long now)`（**阈值** + **时限** + 单调钟 seam，plan 2572 P4）；`ReadWriteRoutingDataSource.java` L131–147 `getReplicaConnection0` 遍历**所有**非冷却副本（每副本独立冷却态），全冷却 → `noReplicaAvailable` **抛错**。② upstream `getConnection` L109–116：REPLICA hint **只走副本族，永不落写库**。Port 三面全反：单 `String?` 槽（副本 B 失败覆盖 A 的冷却态 → A 静默回归轮转）、零阈值零时限（冷却永不自动解除）、冷却读回落**写库**（上游为「试下一副本 → 全冷却抛错」）。测试用 `MockLoadBalancer`（pick 忽略通道名）恰好掩蔽单槽缺陷。
- **Severity rationale**：P1——可观察行为合同漂移（错误面：上游抛 `noReplicaAvailable` vs port 静默改路由；状态面：多副本冷却互踩）叠加宣称面失真（头注「逐文件实名锚/投影」+ INV-RW1 把自创「回落写库」命名为上游 fail-safe「一致形」——边界冒充：port limitation 贴上游语义标签）。
- **Why-new**：深审 §3.1 verified「读写路由冷却回落半开恢复」为 wbtest 名存在性 + 上游行锚存在性，未做逐谓词对照（本审计 upstream 实读反证）。
- **Suggested carrier / Disposition**: → WI13（per-replica 冷却表 + 阈值 + 时钟注入半开 + 全冷却抛错投影；或行文勘误收窄为「单副本冷却投影」+ ISS 登记偏离）。

### OA-4 — P2：WI11 勘误面把已交付的「方言能力位」整件归入「未实现未延期」——登记面与交付面直接矛盾

- **Anchor**：`docs/issues/ISS-0058-eql-syntax-residual-gap.md` §(a)3（「当前 MoonBit 方言面**无对应能力位**/死标志消费」）；`docs/roadmaps/nop-orm-compat-roadmap.md` WI6 行改注（「未实现未延期 → ISS-0058：…方言能力位与死标志」）+ Deep Audit Record erratum 行同表述。
- **Evidence**：能力位面**已交付且经深审 verified**——`modules/nop-eql/src/semantic.mbt` L43–47 `Capability{supports_fetch/rownum_paging/supports_nulls_order/values_form}` + L53–74 `Capability::of` 三方言默认位 + `modules/nop-dao/src/ext/ext.mbt` INV-EX3（`Capability::of(base)` 输入变换叠加）；深审 §3.2 明载「Capability 位与上游 dialect.xml 抽验吻合：mysql/oracle」。缺口仅「死标志（dead-flag）」半件（grep `dead` 零命中成立）。本审计第三方言反证：upstream `postgresql.dialect.xml` L5 `defaultNullsFirst="false"` + L104 `supportNullsFirst="true"` ↔ port `PostgresD supports_nulls_order: true`——能力位与方言 XML 的映射链路活着。
- **Severity rationale**：P2——唯一登记面（ISS-0058）对交付状态的描述为假，重开条件与后续审计消费都会被误导（例如重开时重做已交付的能力位）；非行为面缺陷故不升 P1。
- **Why-new**：WI11 复审核消的是 F-1 原三类**存在性**，未复核登记文本对已交付面的否定性断言。
- **Suggested carrier / Disposition**: → WI13（ISS-0058 (a)3 与 roadmap 改注收窄为「方言**死标志**」单件；能力位半件移出）。

### OA-5 — P2：权威口径面 `nop-eql/README.mbt.md` L40 Deferred 行未随 WI11 勘误级联——仍列两个已被注销/已交付的环形 carrier 为有效延期

- **Anchor**：`modules/nop-eql/README.mbt.md` L40 尾段（「延期（orm WI7/WI8、dsl WI6 载体）：ROLLUP/CUBE/GROUPING、upsert/returning、DML 别名归一、FOR UPDATE 变体、**sql-lib 执行路径**、可检索加密、**表达式求值引擎**」）。
- **Evidence**：WI11 勘误裁定（ISS-0058 evidence 末条）明确「sql-lib 路径→WI7 已交付、表达式求值→dsl WI6 已交付，两 carrier 有效不计入（注销）」，且 ROLLUP 族/FOR UPDATE 变体/可检索加密三件的延期 carrier 已在 ISS-0058 注销——README L40 的延期清单及其载体指向（WI7/WI8/dsl WI6）与注销裁定全面失配；而 roadmap WI6 行把该 README 封为「权威口径」。同一范围宣称权威面（roadmap 改注）与权威口径面（README）现互斥。
- **Severity rationale**：P2——叙述/登记面漂移（WI11 修复波及面未含该 README），消费 roadmap 的读者按 README 延期行 booking 会指向已关闭 WI（同 OA-1 机理）；零行为后果。
- **Why-new**：WI11 payload 六路径不含 nop-eql README；深审 F-1 只锚 roadmap 行与冻结计划。
- **Suggested carrier / Disposition**: → WI13（README L40 延期行勘误：指向 ISS-0058 九子项清单，删除已注销载体指向）。

### OA-6 — P3（弱证明）：`host_boundary_registry` 边界测试为声明表自证——零「确未实现」反向证据

- **Anchor**：`modules/nop-dao/src/cache/cache_wbtest.mbt` L436–447（`host_boundary_registry()` 返回值断言 `length==4` 且 `declared_not_implemented==true`）。
- **Evidence**：测试把 `host_boundary_registry()` 的产出对自身断言——无论四行声明是否诚实，测试恒绿；无任何「无广播/簇/removeAsync 实现代码」的反向探针位。本审计代为执行了其中一行（cache-remove-async 墓碑）的对抗探针并反证其诚实（见 §3.2），但测试面本身仍是空真值。
- **Severity rationale**：P3——登记行本身诚实（探针在案），剩余风险仅测试证据强度；mandate 点名的「boundary tables asserted against themselves」实例。
- **Why-new**：深审 §3.4 verified「宿主边界登记表四行逐位对应」，未质疑测试的自证形。
- **Suggested carrier / Disposition**: watch-only → WI13 顺手补一行反向证据断言（如 nop-dao 源 grep 无 broadcast 字面）或接受声明面自证形并记录。

### OA-7 — P3（nit，观察）：`delete_direct` 死分支 + WI11 计划 Independence Record 占位残留

- **Anchor**：`modules/nop-dao/src/session/orm_session.mbt` L370–372（`delete_direct` 在 `!(state is Managed)` 门禁后 `if e.state is Deleting return` 不可达——枚举互斥，Deleting ≠ Managed）；`docs/plans/nop-orm-compat/2026-12-31-15300-wi11-…plan.md` L111（「复审/收口审计: `<待派>`」与同文件 Closure 节已记 `morm11-fix-auditor` accepted 并存）。
- **Evidence**：两处均为活文档/源码内的自洽性残留：前者冗余分支（行为无害），后者计划内事实已由 Closure 节承载、Independence 行未回填——非第二账本，仅占位残留。
- **Severity rationale**：P3——cosmetic/一致性 nit。
- **Why-new**：深审/WI11 复审均未触此两点。
- **Suggested carrier / Disposition**: 无独立 carrier（P3 nit）；WI13 触碰相邻文件时可顺手清。

## 3. 分项复核记录（mandate 五探针逐条）

### 3.1 语义漂移 hunt——OA-1/OA-2/OA-3 三实锤 + 反证记录

- **Session 状态机**：upstream `OrmEntityState.java` L43–79 实读恰 **10** 谓词（isUnsaved/isProxy/isAllowLoad/isGone/isManaged/isTransient/isSaving/isDeleting/isDeleted/isMissing）↔ `entity_state.mbt` 10 谓词逐位恒等；**clean**（深审结论保持）。
- **save 时机**：upstream `OrmSessionImpl.java` L549–556 internalSave：TRANSIENT 门禁 → SAVING → **立即 `flushSave(entity)`**——port `save()` 立即录 SaveOp + MANAGED 与上游恒等，非漂移（mandate 疑点排除）。
- **flush 写序**：五段序（CascadePass→BatchLoad→WaitDelete→internalFlush→flushChanged MAX=10）与上游 CascadeFlusher L81/L114–135（`count > MAX` 同式）吻合；跨实体依赖序上游由 save 时立即 flushSave 承载，port 同形——**clean**。
- **ReadWriteRouter**：OA-3。
- **Shard fanout**：OA-2。
- **租户注入点**：OA-1（上游 GenSqlHelper L485–490 自动 eq 注入；port EQL 零注入）。
- **logical_delete 进 EQL**：OA-1（上游 GenSqlHelper L495–503 `flag = false` 自动补 + NameMarker；port `delete_flag_filter` 仅独立条件投影 + `compile_sql` 自建 `SELECT *` 字符串投影面，EQL 层零消费）。

### 3.2 弱证明 hunt——OA-6 实锤 + 逐项反证

- **九族 EQL 逐族证据**：`semantic_contract.mbt` 「语义①–⑨」10 块实读（①两块含 fail-closed 负路），每族 ≥1 语义测试，断言为**手写期望 SQL 字面量**（非自产自证，例：语义① 全量 SQL 相等 + 绑定值断言）——九族宣称成立，**clean**。
- **边界表自证**：OA-6。
- **INV 块**：INV-RW 系列断言的是漂移语义本身（归 OA-3）；INV-OS/TX/CA 抽验锚在位。
- **计数勘误落地**：本审计独立重计 `grep -c '^test'`——cache 13 / slice 12（10+2）/ orm_session 15 / session 8 / cascade 7 / txn 23 / tenant 15 / ld 11 / shard 9 / dynamic 8 / ext 3 / driver 4 → 包级 128；两 README（L88/L37）已现值 13/128——F-2 修复**恒等**，**clean**。
- **ISS-0058 可达性**：八/九子项可达（见 §3.4），但 (a)3 半件描述失真（OA-4）。

### 3.3 边界冒充 hunt——OA-2/OA-3 命名冒充实例 + 墓碑有界性反证

- **cache-remove-async 墓碑无界增长疑点（mandate 点名对抗探针）→ 排除**：`modules/nop-dao/src/cache/cache.mbt` L150 `LruCache::new(64)`——容量构造即定（nop-cache `local.mbt` L16 容量 ≥1 裁决 + evictions 计数 + 容量边界 wbtest L119–134）——墓碑行 LRU 有界、世代 fence 存独立 fences map 不随墓碑驱逐，长驻 region 无无界积累。`declared_not_implemented` 对该行**诚实**（no-carrier 观察）。
- **方言 capability 第三方抽验**：postgres 吻合（§OA-4 evidence）——mysql/oracle 之外的第三方言 **clean**。
- **host_boundary_registry 另三行**（broadcast/cluster/ttl）：face 描述与源码实态一致（无广播代码、region=local、tick 注入），**clean**。

### 3.4 流程漂移——WI11 勘误质量 + 冻结面 + actor 集

- **ISS-0058 形制**：三节逐子项 + 每子项重开条件 + `status: open`，单 commit `68c5a52` 新增——形制合规；内容面 OA-4 一处失真。
- **roadmap 勘误锚**：WI6 行改注 + DAR erratum 行引冻结报告 F-1 与 ISS-0058，锚链完整；但 erratum 行与 WI6 行沿用「方言能力位」整件表述（OA-4 同源）。
- **冻结面**：`git log --follow` 深审报告单 commit（460ec04）未改；WI11 commit `68c5a52` 触碰面恰 = payload 六路径（`git show --stat` 实读），audits/、WI6/WI7/WI8 冻结计划零触碰；`check-plan-receipt-format` → 10 plan 0 malformed、WI11 `plan-status --check` delivery-ready（本审计实跑）。
- **actor 集**：orm 九计划 Independence Record 逐计划前缀互异（norm1–norm7 / morm8/9/11），无身份碰撞实锤；WI11 计划 L111 占位残留见 OA-7。
- **README 勘误波及面**：OA-5。

## 4. RAW（决定性证据 verbatim）

### RAW-1 上游注入面实读（本审计亲读，pin checkout HEAD c8bee6e4）

```
GenSqlHelper.java:487-491  if (entityModel.isUseTenant()) { ... appendCol(sb, dialect, owner, tenantCol);
                           sb.append('='); sb.markWithProvider("?", OrmEqlConstants.MARKER_TENANT_ID,
                           () -> ContextProvider.currentTenantId(), false); }
GenSqlHelper.java:494-503  if (entityModel.isUseLogicalDelete()) { ... appendCol(...deleteFlagCol);
                           ... sb.append("= ").append(deleted); ... "logicalDelete" NameMarker }
ReadWriteRoutingDataSource.java:110-113  if (ReadWriteHint.currentHint() == REPLICA) return getReplicaConnection();
                           // PRIMARY与UNSET都走写库 …；REPLICA 分支永不触写库
ReadWriteRoutingDataSource.java:135-152  for (ReplicaChannel replica : loadBalancer.order(available)) { try {…recordSuccess…}
                           catch { replica.recordFailure(replicaFailThreshold, replicaCooldownMillis, monoNanos()); } }
                           → 全冷却：throw noReplicaAvailable(now)
ReplicaChannel.java:23,43,65  cooldownUntil / isCooling(now) / recordFailure(int threshold, long cooldownMillis, long now)
MissingShardPolicy.java:20-21  FANOUT：按分片全集展开执行（执行引擎）… 非 SELECT 或越界形态归 ERR_ORM_SHARD_FANOUT_NOT_SUPPORT
ShardFanoutEngine.java:90  （…分片全集为空）→ ERR_ORM_SHARD_FANOUT_NOT_SUPPORT
OrmSessionImpl.java:549-556  !state.isTransient() → throw SAVE_NOT_TRANSIENT；orm_state(SAVING)；… flushSave(entity)
```

### RAW-2 port 零注入/漂移实证（本审计实跑 grep/实读）

```
modules/nop-eql/src + modules/nop-query/src: grep -i 'tenant|delete_flag' → 0 命中
shard.mbt:142  Fanout => ShardRoute::Fanout(fanout_plan(model, []))   ← 空 physical 硬编码
fanout_plan 空集回退 → ["t_order"]（shard_wbtest L86-88 断言的即此退化路由）
routing.mbt:63  mut cooldown : String?                                ← 单槽
routing.mbt:86-89 冷却命中 → "write"                                  ← 上游恒不落写库
```

### RAW-3 门禁与计数（2026-12-31 本审计实跑）

```
node tools/check-plan-receipt-format.mjs docs/plans/nop-orm-compat → 10 plan 0 malformed
node tools/plan-status.mjs --check <wi11 plan> → delivery-ready
git status --porcelain → (empty)
grep -c '^test' cache_wbtest.mbt = 13；包级重计 = 128（92+23+13，README 已现值）
postgres third-dialect: postgresql.dialect.xml L5 defaultNullsFirst="false" + L104 supportNullsFirst="true"
                        ↔ semantic.mbt PostgresD supports_nulls_order: true
cache.mbt:150  LruCache::new(64)  → 墓碑 LRU 有界（无界增长疑点排除）
git show --stat 68c5a52 → 恰 6 payload 路径；audits/ 冻结计划零触碰
```

## 5. Verdict

**findings 7**（P0 0 / P1 3 未裁定 / P2 2 / P3 2）→ **needs revision**：OA-1/OA-2/OA-3 必须由 WI13 逐条消费（补交付、fail-closed 化或权威面显式裁定+登记，不许静默降级）；OA-4/OA-5 P2 带 carrier WI13（勘误级联）；OA-6/OA-3(P3 部分)/OA-7 按规则路由。WI10 深审在其清单范围内可靠（状态机/错误谱系/计数/冻结面复核全部保持）；本审计增量全部在**跨层注入接线、fail-closed 负向面、投影语义逐谓词对照**——结构化清单「包内实名锚存在性」核法的盲区。

残余 watchfulness：① WI13 修复若选择「EQL 注入 out-of-scope 裁定」路线，裁定必须落 roadmap/需求单权威面并同步 ISS 登记（model-compat OA-1 先例教训）；② `tenant_filter`/`compile_sql` 走字符串条件投影（`flag = 0` 插值），与「零 SQL 文本拼接（INV-S6）」主张并存——常量插值无注入面，但若 WI13 扩展注入面须走参数通道；③ slice C11/C12 命名在 nop-dao README（「占位消费+租户隔离切片」）与 cache README（「二级缓存开关/租户键隔离」）间有微差描述，随下次触碰该面时统一。

---

报告冻结。findings 处置状态只存在于各自 carrier（OA-1–OA-5 → WI13；OA-6 watch-only；OA-7 无独立 carrier），本报告不做后续状态维护。
