---
status: active
mission: nop-dsl-compat
work-item: WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-6900-wi2-vfs-contract-plan nop-vfs 外部契约扩展（分层/查找顺序/_module/Delta 覆盖兼容）

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` WI2；Owner: `docs/moonbit-guide/05-nop-platform/resources-and-cache.md`
> Related: deps nop-kernel-runtime WI2 ✓（nop-vfs 已交付）+ parity-acceptance WI1 ✓；Deliverable：`modules/nop-vfs/` 外部契约扩展 + 资源解析兼容证据。评审须对账已交付 nop-vfs 面（分层 VFS Tenant→Delta→Base/资源解析顺序/delta 机制已由 kernel WI2 交付——真实增量须逐项对账）。

## Current Baseline

- moon.work 62 members；runner adapter ✓；先例形（ndsl1 WI1 config 契约扩展+driver 测试落 runner+宿主注入）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-core VFS 源（ResourceComponentManager/虚拟文件/`_module`/`_vfs/_delta`）。
- 已交付 `modules/nop-vfs/`（kernel WI2：Tenant→Delta→Base 分层、资源解析顺序、delta 机制）——评审者对账既有面 vs WI2 增量（五来源中 MoonBit 侧声明面对应、dir-override 挂载、多模块冲突拒绝、`_module` 启禁用、first-hit-wins、刷新/失效可观察行为；namespace handler/classpath 扫描/文件监听=宿主降级对账）。

### Closed Adjudication（冷启动评审封闭裁决 ①-⑦）

① 上游逐文件锚 @`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（`merge-base --is-ancestor`=true 已验）：
- 解析链 Tenant→Delta→Base：`nop-kernel/nop-core/.../resource/store/DeltaResourceStore.java:37-40`（层序语义注释）、`:124-162`（tenant 优先 getResource）；`DeltaResourceStoreBuilder.java:69-87`（build：setDeltaLayerIds + 缺省 `default` 层探测）。
- Base 内部五来源：`DeltaResourceStoreBuilder.java:110-130`（VFS 索引 `nop.core.resource.use-nop-vfs-index`，`CoreConfigs.java:217-219`）、`:141-179`（Classpath 扫描 + `scan-ext-vfs-path`，`CoreConfigs.java:241-243`）、`:186-203`（libPaths jar/dir）、`:206-235`（当前项目 `src/main/resources/_vfs`，`include-current-project-resources`，`CoreConfigs.java:221-223`）、`:88-99` + `ResourceHelper.java:1122`（外部覆盖目录 `nop.core.resource.dir-override-vfs`，`CoreConfigs.java:231-232`，OverrideResourceStore 包裹）。
- 同路径冲突拒绝：`DeltaResourceStoreBuilder.java:149-151`/`:226-228`（`check-duplicate-vfs-resource`，`CoreConfigs.java:236-237`；错误码 `nop.err.core.resource.duplicate-vfs-resource`，`CoreErrors.java:574`）；allow-duplicate 仅 `_module` 结尾路径：`DeltaResourceStoreBuilder.java:277-278`。
- `_module` 标记与模块启禁用：`ResourceHelper.java:107-110`（moduleId）；`ModuleManager.java:76-77` + `CFG_MODULE_ENABLED/DISABLED_MODULE_NAMES`（`CoreInitialization.java:273-277`）。
- Delta 整文件覆盖 first-hit-wins：`DeltaResourceStore.java:37-40` 层序 + 逐层首中即返（`:145`/`:151`）。
- 刷新/失效可观察行为：`resource/cache/ResourceCacheEntry.java:149-154`（refreshMinInterval 判定）。

② DELIVERED vs DELTA 对账：已交付面（`modules/nop-vfs/src/{vfs,store,delta,tenant,path}/pkg.generated.mbti`）＝LayeredVfs（mount_base/mount_delta/mount_raw/exists/get_raw_resource/list + layers 构造）、DeltaResourceStore、InMemoryResourceStore、tenant path、VfsError 三态；`src/store/store.mbt:4` 明示 V3 推迟 watch/refresh/namespace handler。真实增量＝（a）`dir-override-vfs` 外部覆盖目录挂载语义（宿主目录=注入闭包的 MoonBit 声明面）；（b）同路径多模块冲突显式拒绝（含 `_module` allow-duplicate 例外）；（c）`_module` 标记投影 + 模块启禁用（CFG_MODULE_ENABLED/DISABLED 投影）；（d）`_module` 重名 first-match 语义；（e）资源刷新/失效可观察行为（契约级，非文件监听）。分层解析顺序/delta 机制已交付零重做。五来源 MoonBit 侧声明面对应：VFS 索引→注入文件列表闭包；Classpath 扫描→宿主（降级声明）；libPaths→注入闭包；项目源码→宿主；外部覆盖目录→本 WI (a) 增量。

③ dir-override-vfs 挂载语义形：MoonBit 侧不落真实目录 IO；挂载面=注入闭包注册进 LayeredVfs 的最高优先 Base 层，可观察语义=OverrideResourceStore 包裹（override 命中遮蔽 base、未命中回落）。

④ 已存在 vs 增量：Tenant→Delta→Base 顺序、delta 层机制、路径 normalize/join、InMemory store=已交付；增量仅 ②(a)-(e)。

⑤ 证据形：解析链向量/覆盖/冲突拒绝/刷新四族契约测试落 `modules/nop-vfs` member 测试；RAW 尾行 + `check-test-counts` 基线 + 四门禁；nop-vfs 保持纯 mbti 面，不 import nop-compat。

⑥ 排除面：文件监听（`resource/watch/*`）、Classpath 扫描、namespace handler、真实目录 IO=宿主（Non-Goals/Deferred 已载，不重述）。

⑦ 工作量裁决：单一 work item 不拆分——增量集中于 `modules/nop-vfs` 一模块 + owner 文档同步，phases 1-2 两相就序，远低于拆分阈值。

keys / Non-Goals / Independence（ndsl2-* 五方互异，与 ndsl1/ndb2/norm1/nsr1/ndb1/neng1/npar 零交集，已核全树无第二处 ndsl2-）/probe pin（祖先已验）/Verification placement note（执行者 gate 回执行置于 `## Verification` 节内）均就序。

## Goals

- 扩展 `modules/nop-vfs/`（不新建 module）：
  - 增量面（评审对账后定）：`nop.core.resource.dir-override-vfs` 外部覆盖目录挂载语义（宿主目录=注入闭包）；同路径多模块冲突的显式拒绝；`_module` 标记与模块启禁用投影；Delta 整文件覆盖 first-hit-wins 与资源刷新/失效可观察行为。
  - 兼容证据：资源解析契约测试族（解析链向量/覆盖/冲突/刷新）。
- 发布要件：INV、README 更新（保真/降级表：文件监听/宿主目录 IO=宿主注入）、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 文件监听/classpath 扫描（宿主）；真实目录 IO（宿主注入闭包替代）；其它 surface driver。

## Task Route

- Type: `implementation`（扩展既有 module：VFS 外部契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-vfs && moon test --target all` |
| `moon-info` | `cd modules/nop-vfs && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-29-6900-wi2-vfs-contract-plan.md` |

## Phase 1 — 契约扩展 + 证据 + 全树验证

Targets: `modules/nop-vfs/**`, owner doc 状态同步, 本计划

- [x] Add: 增量契约面 + 资源解析证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约面就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- payload f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d base=f3384883417508f3ade9e7cdb6adf8edc2d93a99 paths=["docs/architecture/nop-moonbit-module-map.md","docs/moonbit-guide/05-nop-platform/resources-and-cache.md","docs/plans/nop-dsl-compat/2026-12-29-6900-wi2-vfs-contract-plan.md","modules/nop-vfs/README.mbt.md","modules/nop-vfs/src/cache/README.mbt.md","modules/nop-vfs/src/cache/cache.mbt","modules/nop-vfs/src/cache/moon.pkg","modules/nop-vfs/src/module/README.mbt.md","modules/nop-vfs/src/module/module.mbt","modules/nop-vfs/src/module/moon.pkg","modules/nop-vfs/src/path/path.mbt","modules/nop-vfs/src/store/store.mbt","modules/nop-vfs/src/vfs/moon.pkg","modules/nop-vfs/src/vfs/vfs.mbt"]
- pass moon-check exec-ndsl2-1-1 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass moon-check-all exec-ndsl2-1-2 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass moon-fmt exec-ndsl2-1-3 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass moon-test-all exec-ndsl2-1-4 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass moon-test-member exec-ndsl2-1-5 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass moon-info exec-ndsl2-1-6 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass age-docs exec-ndsl2-1-7 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass plan-check exec-ndsl2-1-8 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass check-test-counts exec-ndsl2-1-9 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d
- pass check-log-order exec-ndsl2-1-10 exit=0 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d

（RAW 尾行：wasm 1955 passed 1955 failed 0 · wasm-gc 1916 passed 1912 failed 0 unsupported 4 · js 1918 passed 1918 failed 0 · native 1960 passed 1958 failed 0 unsupported 2——对 nsr1/norm1 基线 1928/1889=1885+4/1891/1933=1931+2 均匀 +27（本执行者 +14 + 并行 ndb2 ddl 面同窗 +13），零回退）

## Independence Record

- Plan author: lead · Plan review: ndsl2-plan-reviewer · Executor: ndsl2-executor · 复审: ndsl2-reverifier · Closure audit: ndsl2-closure-auditor（互异、冷启动；与 ndsl1/ndb2/norm1/nsr1/ndb1/neng1/npar 全部互异）

## Draft Review Record

- dispatch review #review-20261229-6900-wi2-vfs-contract-plan-1-3a586961 to ndsl2-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-6900-wi2-vfs-contract-plan-1-3a586961
  （冷启动独立评审者亲写封闭裁决 ①-⑦ 入计划：①上游逐文件锚钉定于 Closed Adjudication（DeltaResourceStore.java:37-40/124-162、DeltaResourceStoreBuilder.java:69-235/277-278、CoreConfigs.java:217-243、ResourceHelper.java:107-110/1122、CoreErrors.java:574、ModuleManager.java:76-77、ResourceCacheEntry.java:149-154）；②已交付 vs 增量对账钉定——分层/解析顺序/delta 机制零重做，增量=dir-override 挂载闭包、冲突拒绝+`_module` 例外、`_module` 启禁用投影、first-match、刷新可观察行为五项；③dir-override-vfs=注入闭包+OverrideResourceStore 包裹语义形；④五来源 MoonBit 声明面 vs 宿主面逐项对应；⑤证据形=member 四族契约测试+RAW+counts+四门禁、不 import nop-compat；⑥排除面确认；⑦单一 work item 不拆分。keys/Non-Goals/Independence（ndsl2-* 五方互异）/probe pin（`merge-base --is-ancestor`=true）/Verification placement note 均就序。）

## Execution

- Executor: ndsl2-executor

- 2026-12-29：冷启动独立执行（DELTA ONLY，已交付分层/解析顺序/delta 机制零重做）。上游锚亲验：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（`git merge-base --is-ancestor`=true），逐文件 cite 落包头注。增量②(a) dir-override：`store` 包新增 `OverrideResourceStore`（first=override 命中遮蔽 second=base、未命中回落、list 按名合并 first 优先去重——OverrideResourceStore.java:40-59 包裹语义）+ `InMemoryResourceStore::clear_all` 失效面；`vfs` 包 `LayeredVfs::mount_override(注入闭包)`（宿主目录快照 = 闭包条目 `(path,content)`，重挂载先整体清空——真实目录 IO = 宿主，裁决③），`LayeredVfs::new` 装配改为 `DeltaResourceStore(OverrideResourceStore(override, memory))`（Java DeltaResourceStoreBuilder.java:84-87 buildBaseStore 包裹位同构）。增量②(b) 冲突拒绝：新包 `module`——`ModuleResourceRegistry::register` 同路径不同模块 → `VfsDuplicateResource`（新 error variant，CoreErrors.java:574），`/_module` 结尾 allow-duplicate（:277-278）、同模块幂等、`check_duplicate=false` 降级放行（CoreConfigs.java:236-237 配置位投影）。增量②(c) `_module` 标记 + 启禁用投影：`module_id_from_std_path`/`module_name`（ResourceHelper.java:168-171/:187-200）+ `discover_modules(enabled~/disabled~)`（ModuleManager.java:76-90 findAll `"*/*/_module"` 扫描形 + 禁用剔除 :85-87 + 启用白名单 :88-90——CFG_MODULE_ENABLED/DISABLED 投影，CoreInitialization.java:273-277）。增量②(d) first-match：同名模块重复发现按扫描序（list 字典序确定性）保留首个。增量②(e) 刷新/失效：新包 `cache`——`ResourceCacheEntry::is_refresh_enabled(now_ns, interval_ms)` 严格大于阈值判定（ResourceCacheEntry.java:149-154 判定结构，注入单调纳秒时钟）+ `mark_loaded` 重装载记时 + `invalidate` 失效标记取值显式 `VfsNotFound`。证据测试族 14 块（store 3 + module 6 + cache 2 + vfs 3）落 member；nop-vfs 保持纯 mbti 面、不 import nop-compat；`moon info` mbti 再生（gitignore 生成物）。README/module map/owner doc（05-nop-platform resources-and-cache 映射表+移植结论行）同步。门禁实跑：moon-check/check-all/fmt --check exit 0；moon-test-all wasm 1955/wasm-gc 1916=1912+4/js 1918/native 1960=1958+2（对 nsr1/norm1 基线 1928/1889=1885+4/1891/1933=1931+2 均匀 +27 = 本执行者 +14 + 并行 ndb2 同窗 +13，零回退）+ check-test-counts exit 0；age-docs 三检/receipt/plan-status（pending-reverify 预期）/log-order exit 0。偏差：①门禁首轮被并行执行者 ndb2 的在途 `modules/nop-orm-model/src/ddl/` 未跟踪文件编译红阻断（ndb1 先例同形），其稳定后复跑全绿（exit 码均为复跑实测）；②Phase 2 复审未自签——归 ndsl2-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-ndsl2-reverifier-1-38178188（ndsl2-reverifier 冷启动独立，零编辑）：①-⑦ 逐项上游源亲读一致（OverrideResourceStore 包裹/挂载闭包+装配三明治/冲突拒绝+_module 例外+幂等+check_duplicate 放行/扫描+启禁用+first-match/刷新严格大于阈值+invalidate→VfsNotFound；tenant-first/delta 层序零重做——delta/tenant 包未触碰、path 仅 additive 错误变体）；偏差①②成立（over-wide edit 已复原——Independence/Draft Review 含机器对完整）；实质抽查 pass（遮蔽向量/冲突负例/幂等/阈值边界恰等 false+1ns true/first-match 归一）；门禁全复跑 exit 0（1955/1916=1912+4/1918/1960=1958+2 与预期逐位）；snapshot 复算 payload=38178188cdb92eb3751f89107ffe8f2faab34c11bddc9e7f0506828b5017f0fc base=ba4637c4——对执行者 a347c2cd 漂移归因共享 docs/logs 被 ndb2 同窗并发 append（预期内，非内容回退），fixed-point 由收口时刻快照裁定
## Closure
- dispatch audit #audit-ndsl2-closure-auditor-1-db21bb58 to ndsl2-closure-auditor
- accepted #audit-ndsl2-closure-auditor-1-db21bb58: 2026-12-29 WI2 nop-vfs 外部契约扩展 冷启动独立收口审计 pass（ndsl2-closure-auditor 冷启动零编辑，五方互异，HEAD ba4637c）：snapshot 15 声明路径逐位复现 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d base=ba4637c4（与 coordinator 快照 bit-identical；a347c2cd 为执行者时点历史值、38178188 为复审时点值——漂移归因共享 docs/logs ndb2 同窗并发 append 在案，lesson-10 renewal）；实质抽检全 pass（OverrideResourceStore 包裹 store.mbt:236-291 first 遮蔽+list 合并 first-wins；装配三明治 vfs.mbt:35-49 buildBaseStore 同构；mount_override 注入闭包 clear-then-remount :83-91 零真实目录 IO；冲突拒绝→VfsDuplicateResource+/_module 例外+同模块幂等+check_duplicate 放行 module.mbt:70-99；_module 扫描禁用剔除/启用白名单+first-match :104-136；刷新严格大于阈值恰等 false/+1ns true cache.mbt:40-46,64-76+invalidate→VfsNotFound；tenant-first 零重做——delta/tenant 包 git diff 零触碰）；回执面 pass（10 pass 行语法/落位、复审回执 #reverify-ndsl2-reverifier-1-38178188 含漂移归因、Draft Review canonical #…-3a586961、Executor 行、Independence 五方零重叠、log WI2 节双节完整、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/scoped fmt/age-docs 三检 exit 0、nop-vfs js 1918/1918（含本 WI 14）。roadmap WI2 勾选 post-commit（payload 外）。 payload=f26f96cc2cf070bc1b73bc1bb5c99b9e30ae835c3c7fedb262335c418426b02d ownership=whole-files



## Deferred But Adjudicated

（文件监听/classpath 扫描 → 宿主；真实目录 IO → 宿主注入；其它 surface driver → 各自 WI）
