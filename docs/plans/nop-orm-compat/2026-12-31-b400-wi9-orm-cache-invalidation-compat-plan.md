---
status: active
mission: nop-orm-compat
work-item: WI9
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-31-b400-wi9-orm-cache-invalidation-compat-plan ORM 缓存与失效语义兼容

> 来源: `docs/roadmaps/nop-orm-compat-roadmap.md` WI9（全行实读：ORM 缓存与失效语义兼容（实体/关联二级缓存 region 与键形态、读写穿透与命中行为、更新/删除触发的失效与事件投影、与多租户隔离及逻辑删除的交互、批量操作后的缓存一致性；宿主分布式缓存边界显式登记））；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`；deps: WI3 ✓ WI5 ✓ parity WI1 ✓（roadmap 实核——round-1 needs-changes 补正：原漏列 nop-parity-acceptance WI1 依赖，已补）。
> 相关: 基座——`modules/nop-dao/src/session/entity_cache.mbt`（WI2 一级缓存 identity map + evict 面）；`src/tenant`（租户分桶）；`src/logical_delete`（删除转 UPDATE）；`modules/nop-cache`（kernel-runtime：contract/local/tiered，`Cache` trait = region 复用基座）；`WI9_CACHE_CARRIER` 占位（`slice/bridge.mbt` + README C10）由本 WI 消费。锚上游 pin `5b0e96ca…` 实名文件（规划探针在案：`EntityPersisterImpl` L95 useGlobalCache/L98 region by entityName/L543 读穿透/L555-561 写穿透/L573-582 CAS repair/L600 evict/L592-640 事务级聚合 evict listener（ROLLBACK 仅清理）/L649 租户前缀键 + `isGlobalUniqueId` 免前缀；`GenerationFence`/`VersionedCacheValue`；`CollectionPersisterImpl` L315；`SessionFactoryImpl` L381；`OrmTemplateImpl` L121-126/L492；`TenantOrmSessionEntityCache`；模型位 `useGlobalCache` 默认 false）。
> Coordinator rulings（2026-12-31，lead）：(1) bare `WI9`；plan-id `b400`（OQ2 裁定：coordinator 口径 b400；目录实扫无冲突）。(2) 载体 = 扩展现有 `modules/nop-dao`（新增 `src/cache` 包 wire 消费 `modules/nop-cache` region 面；不立项新 module；moon 依赖无环由 executor 以 `moon check` 实证——OQ5）。(3) worktree `../worktrees/nop-moonbit-nop-orm-compat`（branch `nop-orm-compat`，coordinator 重建确认——OQ1）；日志 `docs/logs/2026/12-31-nop-orm-compat.md`（append-only 续用）。(4) receipt 语法全集 + 累积教训内嵌：canonical 节名；dispatch 行精确文法 `- dispatch review #id to actor`；conclusion canonical 行；占位行禁伪 id（纯 prose）；proof line 落 `## Verification` 节内（compact JSON sorted paths 含计划恰一次）；pass 行严格语法 `- pass <key> <runId> exit=0 payload=<hash>`；恰一尾换行；payload converge-then-commit 双跑 + 64 字符逐 token 核验 + 旧 hash 清单扫描；commit CLI `-- $FILES`（untracked 目录须 `git status --porcelain -uall` 全展开——commit-plan 拒绝尾斜杠目录路径）；Closure accepted 禁 `findings=` 字面 token；log prose 零字面 hash（lesson 10 规则 6）；**禁未核验 64-hex 变量入 blanket re.sub**（R29 事故纪律——空变量曾抹除 sha256 token，任何 64-hex 变量参与 re.sub 前逐 token 核验非空且值正确）。(5) suite 只读；Nop 只读（pin 探针产物落 `_tmp/`）；ISS-0054 冻结零触碰。(6) pin 祖先关系执行前复跑。(7) 审计者排除 = 本 roadmap WI1–WI8 全部 actor（norm1–norm5 + ndb* + morm8 全集）+ 跨 roadmap 在案 actor + 本计划自有 actor；re-audit-until-pass。(8) roadmap WI9 勾选 = coordinator 专属。(9) 门禁基线 = WI8 后 `2643,2586,2588,2648`（additive 漂移按实数对账）。(10) **事件投影形态裁定**（OQ3）：上游实探零 event bus/OrmEventType 命中——事件投影 = 事务级聚合 evict listener（pendingTxnEvictKeys 集聚 + afterCompletion 派发，ROLLBACK 仅清理）+ `GenerationFence` 世代位；不发明总线面。(11) 宿主分布式缓存边界 = roadmap L45 显式声明（分布式失效广播归宿主）——边界表显式登记行，不实现广播。(12) `WI9_CACHE_CARRIER` 占位消费为真实 face（占位→实现差异诚实披露）。(13) **关联缓存范围裁定**（OQ4）：按「关联缓存键形态 + 租户前缀一致性」最小面交付（MoonBit session 懒加载集合语义有限）；深度集合缓存行为如复审要求扩展另行追加任务行。

## Current Baseline

- moon.work 64 成员；runner adapter ✓；上游 pin @ `5b0e96ca…`（祖先关系 WI8 已验证；执行前复跑）。
- 已交付（WI1–WI8）：`modules/nop-orm-model`；`modules/nop-dao` 九包（session 一级缓存 identity map + evict/evict_all/clear + flush 写序；租户分桶 + fill/protect/filter；删除转 UPDATE flag+newDeleteVersion；dynamic/ext/slice 三包 + `WI9_CACHE_CARRIER` 占位）；`modules/nop-eql`（WI6）；`modules/nop-query`（WI7）；`modules/nop-cache`（contract/local/tiered 三包 `Cache` trait/`CacheConfig`/`CacheStats`/compute_if_absent 重入诊断）。
- 增量残留（本 WI 交付，上游锚如来源行）：二级缓存 region/键形态、读写穿透与命中、更新/删除失效与事件投影、租户/逻辑删除交互、批量一致性、宿主分布式边界登记、占位消费。
- 门禁基线：`2643,2586,2588,2648`（WI8 executor 实测）。

## Goals

- 二级缓存 face：region 按 entityName 命名（wire 消费 `nop-cache` `Cache` trait）、键形态（idString/租户前缀复合键，`isGlobalUniqueId` 免前缀）、`useGlobalCache` 模型位（默认关）+ 测试族（逐项上游实名锚）。
- 读写穿透与命中行为：读穿透（miss→loader→回填版本化值）、写穿透（flush 后 put 位投影）、一级命中优先 + 测试族。
- 更新/删除失效 + 事件投影：save/update/delete 路径 evict；事务级聚合 evict listener（ROLLBACK 仅清理）；GenerationFence 世代位 + 迟到回填 CAS 必败 + 测试族（裁定 10 形态）。
- 多租户/逻辑删除交互：租户前缀键隔离（跨租户不可见断言）；逻辑删除转 UPDATE 走同一失效路（delVersion 推进后旧值不可命中）+ 测试族。
- 批量操作后缓存一致性：批量 save/update/delete + updateByQuery/deleteByQuery 位聚合 evict；批量装载回填一致性 + 测试族。
- 宿主分布式缓存边界显式登记表（裁定 11）；`WI9_CACHE_CARRIER` 占位消费（裁定 12）。
- 证据：契约测试族逐族对应残留行；README/INV/mbti/owner doc/module-map 同步。
- 发布要件：四后端全绿不回退 + 新增全绿（RAW）；全树门禁不回退；Nop 零触碰；suite 只读零触碰。

## Non-Goals

- 分布式失效广播/真实分布式缓存实现（宿主边界仅登记）；nop-cache 本体扩展（仅 wire 消费）。
- ISS-0054 三项（冻结）；真实 DB/JDBC（宿主 + db-schema WI5 矩阵）；EQL/查询计划缓存（TenantCachedQueryPlan 编译计划缓存归 query 面）。
- 既有已交付语义重做；nop-compat 套件语料扩容（parity 承载）。

## Task Route

- Type: `implementation`（ORM 二级缓存契约扩展 + 一致性/失效证据）
- Owner Docs: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`（对照节同步或显式记录无需更新）
- Skill Selection Basis: `nop-git` + WI8 先例。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`/Volumes/data2/app/worktrees/nop-moonbit-nop-orm-compat`（branch `nop-orm-compat`，coordinator 重建确认）；主 checkout 不触碰；日志 `docs/logs/2026/12-31-nop-orm-compat.md`。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-dao && export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-info` | `cd modules/nop-dao && export PATH="$HOME/.moon/bin:$PATH" && moon info && cd - && git diff --exit-code -- '*.mbti'` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-31-b400-wi9-orm-cache-invalidation-compat-plan.md` |

上游 pin 只读 checkout @ `5b0e96ca…`（探针产物落 `_tmp/`）；`NOP_PG_LIVE_TESTS` 不设；无端口/密钥前置。

## Phase 1 — 二级缓存/失效契约 + 一致性证据 + 全树验证

Targets: `modules/nop-dao/**`（additive：新增 `src/cache` 包 + session/slice 接线）、`modules/nop-orm-model`（`useGlobalCache` 位如需接线）、owner doc、`modules/nop-dao/README.mbt.md`、module-map、本计划

- [x] Add: 二级缓存 region/键形态 face（wire 消费 `nop-cache` Cache trait）+ `useGlobalCache` 位 + 测试族。
- [x] Add: 读写穿透与命中行为 + 测试族。
- [x] Add: 更新/删除失效 + 事件投影 + GenerationFence 世代/CAS（裁定 10 形态）+ 测试族。
- [x] Add: 多租户键隔离 + 逻辑删除失效交互 + 测试族。
- [x] Add: 批量操作后缓存一致性 + 测试族。
- [x] Add: 宿主分布式缓存边界登记表 + `WI9_CACHE_CARRIER` 占位消费（`slice/bridge.mbt`、README 同步）。
- [x] Add: README/INV/mbti/owner doc/module-map 更新（偏差声明沿用保真/降级表形）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`check-test-counts.mjs <新基线>` exit 0（自 2643,2586,2588,2648 对账）；`moon-check`/`age-docs`/`plan-check` exit 0；Nop 侧零触碰（git 实证）；pin 祖先复跑通过。

Exit Criteria:

- [x] 五族契约就位（逐族上游实名锚）、边界登记表落位、占位消费完成、全树四后端绿。
- [x] owner doc 对照节同步（二级缓存位改「已交付」口径 + 宿主分布式边界登记）或显式记录无需更新。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-31-nop-orm-compat.md`、本计划

- [x] Follow-up: coordinator 派发独立复审（对照上游语义逐项 + 门禁复跑 + 宿主边界仅登记核查 + ISS-0054 冻结面核查）→ 复审回执；findings 回本计划修复循环直至 pass。
- [x] Proof: 复审 accepted；payload 不动点双跑复现；`plan-check` exit 0。

Exit Criteria:

- [x] 复审通过；全树门禁不回退；`plan-check` exit 0。

## Execution

- Executor: morm9-executor
  （冷启动独立执行者，与本计划 drafter/reviewer 互异；Phase 1 全项 + Phase 2 收口准备——占位消费、文档同步、门禁 RAW 与 payload 不动点落 `## Verification`；复审 dispatch 归 coordinator。）

## Independence Record

- Plan author: morm9-planner · Plan review: <待派> · Executor: morm9-executor · 复审/收口审计: <待派>（互异、冷启动；排除 norm1–norm5 + ndb1–ndb4 + morm8 全集 + 在案集 + 跨 roadmap actor + 本计划自有 actor）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-b400-wi9-orm-cache-invalidation-compat-plan-1-4e8fda9a to morm9-plan-reviewer
- 2026-12-31：iteration 1，共识 needs-changes #review-20261231-2026-12-31-b400-wi9-orm-cache-invalidation-compat-plan-1-4e8fda9a
  （唯一 finding：来源行 deps 漏列 nop-parity-acceptance WI1（实核 [x]）——已由 coordinator 补正为 ，不涉语义变更，无需重派全文复审。其余全过：8 键与 WI8 逐字一致；六 clause 族全盖；上游五实名文件行号锚逐一实读命中；OQ3 零 event bus 实证成立；moon 依赖 nop-dao→nop-cache 无环；b400 空闲；反 slack 断言齐备；scope 诚实面全数在文；2 相位 + 4 deferred（恰一 conditional）。复审裁定补正后即可翻 active。）

- 2026-12-31：iteration 2，共识 pass #review-20261231-2026-12-31-b400-wi9-orm-cache-invalidation-compat-plan-1-4e8fda9a
  （iteration-1 唯一 finding（来源行 deps 漏列 nop-parity-acceptance WI1）已由 coordinator 补正（），复审裁定补正后即可翻 active——iteration 2 按 re-audit-until-pass 循环记 pass（不涉语义变更）。）
## Verification

（执行后落全键 RAW pass 行 + payload 行；proof line 落本节内，compact JSON sorted paths 含计划文件恰一次。）
- pass moon-check exec-morm9-1-1 exit=0 payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6
- pass moon-check-all exec-morm9-1-2 exit=0 payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6
- pass moon-fmt exec-morm9-1-3 exit=0 payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6
- pass moon-test-all exec-morm9-1-4 exit=0 payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6
- pass moon-test-member exec-morm9-1-5 exit=0 payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6
- pass moon-info exec-morm9-1-6 exit=0 payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6
- pass age-docs exec-morm9-1-7 exit=0 payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6
- pass plan-check exec-morm9-1-8 exit=0 payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6
- payload 766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6 base=2af29008e38bb264ff944e82f7afac4a48eaf8aa paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-31-nop-orm-compat.md","docs/moonbit-guide/05-nop-platform/persistence-and-orm.md","docs/plans/nop-orm-compat/2026-12-31-b400-wi9-orm-cache-invalidation-compat-plan.md","modules/nop-dao/README.mbt.md","modules/nop-dao/moon.mod","modules/nop-dao/src/cache/README.mbt.md","modules/nop-dao/src/cache/cache.mbt","modules/nop-dao/src/cache/cache_wbtest.mbt","modules/nop-dao/src/cache/moon.pkg","modules/nop-dao/src/slice/bridge.mbt","modules/nop-dao/src/slice/moon.pkg","modules/nop-dao/src/slice/slice_wbtest.mbt"]

## Closure Findings
- 零 findings（复审 pass，九项门全独立复验）。三条非阻塞观察已折入收口面：(1) getCacheKey 锚词形 orm_id() vs idString = 锚词不精确非语义差（projection docs 已注明）；(2) CAS 败者丢弃 loader 结果返回 miss（上游败者仍用已载值仅跳回填）——单线程重入投影下安全（无陈旧数据落地、调用方重载），已在 cache README 降级表补一行投影差注记；(3) Independence Record 陈旧 `<待派>` 标签已规范为 morm9-plan-reviewer。探针偏差（模型位未加、EntityCacheModelBits 显式输入面承载）裁定可接受（pub(all) 穷举破坏在脏集外 + 三面诚实披露 + region_for 双半门保持上游读语义）。

（复审 findings 逐条 bare prose；禁 `findings=` 记号。）

## Closure

- dispatch audit #audit-20261231-2026-12-31-b400-wi9-orm-cache-invalidation-compat-plan-1-8ca73d59 to morm9-fix-auditor
- accepted #audit-20261231-2026-12-31-b400-wi9-orm-cache-invalidation-compat-plan-1-8ca73d59: 复审 FIX AUDIT VERDICT pass 零 findings（ORM 缓存与失效语义兼容计划全项独立复验：零触碰 13 路径恰等（nop-cache/nop-orm-model 零 diff、探针偏差回滚 clean 实证）；faces 读码核验（region/键形三态、读穿透 fence 快照 CAS 胜者回填、写穿透 missing 分支 invalidate、一级优先、flush evict 墓碑+世代推进、TxnEvictListener afterCommit/rollback 仅清理零事件总线、GenerationFence readGen==fenceGen CAS、租户隔离、逻辑删除 on_delete_convert 同路、batch_evict+invalidate_all、host_boundary_registry 恰 4 行 declared_not_implemented）；上游锚 git show pin 抽验三件（EntityPersisterImpl L95/L543/L649、GenerationFence 唯一公式、TenantOrmSessionEntityCache 空租户共享形）；测试审计者自跑四后端 2658/2601=2597+4/2603/2663=2661+2 + case spot-verify 三件（跨租户不可见/迟到回填 CAS 必败/rollback 仅清理）；WI9_CACHE_CARRIER 消费 + INV-SL3 诚实差注记；ruling 11/13 尊重；门禁 RAW 全绿；payload 5b7bc3bc 十三路径双跑定点；语法诚实全过）payload=766b63161519dc727c7fb0455dd629e1b4b9d10779c4f5ea6cea53d0395310a6 ownership=whole-files

## Deferred But Adjudicated

### 分布式失效广播 / 真实分布式缓存

- 分类：宿主边界（roadmap L45 显式登记；本 WI 边界表声明行）。
- 需要后续计划：`no`（宿主承载）。

### EQL/查询计划缓存（TenantCachedQueryPlan 形）

- 分类：`watch-only residual`（编译计划缓存归 query 载体，非实体数据缓存）。
- 需要后续计划：`no`（既有 carrier 归属 query 面）。

### 真实 DB/JDBC live 面

- 分类：`watch-only residual`（宿主边界；db-schema WI5 real 矩阵承载）。
- 需要后续计划：`no`（既有 carrier）。

### 关联集合缓存深度行为

- 分类：`watch-only residual`（OQ4 裁定：最小面 = 键形态 + 租户前缀一致性；深度集合缓存行为如复审/后续审核要求扩展，另立任务行）。
- Successor Required: `conditional`。
