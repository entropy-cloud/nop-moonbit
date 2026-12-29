---
status: active
mission: nop-orm-compat
work-item: WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-8000-wi2-orm-session-compat-plan ORM 实体状态机/session/关系读取兼容

> Source: `docs/roadmaps/nop-orm-compat-roadmap.md` WI2；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps 全部已交付（data-service WI1/WI3 ✓ + parity WI1 ✓；WI3 ORM CRUD/拦截器链已交付且其裁决 (f) 显式收窄的状态机面=本 WI 载体）；Deliverable：ORM session/状态机实现扩展 + 兼容证据。评审须对账已交付 `modules/nop-dao/`（session 面 WI3 已有 INSERT/UPDATE 纯逻辑投影）与 `modules/nop-biz/`（CRUD WI3）并逐文件锚上游 OrmSessionImpl 状态机语义。

## Current Baseline

- moon.work 62 members；orm WI1 ✓（模型语义）/WI3 ✓（CRUD/拦截器——裁决 (f) 收窄登记「WI2 未交付，状态机面归 WI2」）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）——逐文件锚（评审亲探 @pin）：
  - `nop-persistence/nop-orm/src/main/java/io/nop/orm/OrmEntityState.java`：7 状态 + isUnsaved/isAllowLoad/isGone 谓词。
  - `session/OrmSessionImpl.java`：get→gone 返 null（~L363）；load→makeProxy 进 PROXY（~L462/:886-898）；markMissing L457；internalAssemble DELETING/DELETED 跳过（~L399）+ERR_ORM_ENTITY_VERSION_CHANGED；save 非 TRANSIENT 抛 ERR_ORM_SAVE_ENTITY_NOT_TRANSIENT（L548-551）；ERR_ORM_UPDATE_ENTITY_NOT_MANAGED（L580/603/645）；delete→DELETING/DELETED（L1072-1083/1264）；evict/evictAll/clear（L331-345）。
  - `session/CascadeFlusher.java`：execute 顺序 forEachDirty cascade→flushBatchLoadQueue→processWaitDeletes→forEachDirty internalFlush；internalFlush SAVING→flushSave/DELETING→flushDelete/MANAGED+dirty→flushUpdate（L248-254）；MAX_FLUSH_LOOP_COUNT。
  - `session/OrmSessionEntityCache.java`：LinkedHashMap idToEntities 按 entityName。
  - `OrmErrors.java`：nop.err.orm.* 码面。
- **状态×事件→状态迁移表（上游逐点）**：load 命中→PROXY；get miss→null / load 失败→MISSING；save 仅 TRANSIENT→SAVING→MANAGED；delete→DELETING→DELETED；internalAssemble 跳过 DELETING/DELETED。
- **DELIVERED vs DELTA（src/session 逐文件）**：session.mbt/cascade.mbt/session_wbtest.mbt/cascade_wbtest.mbt/moon.pkg/pkg.generated.mbti=WI3 cascade/dirty 面（已交付零重做）；状态机/identity map/load-get/代理/flush 写序/懒加载=DELTA；与 modules/nop-biz WI3 CRUD 边界：biz 面不进 session 状态机。

## Goals

- 扩展 `modules/nop-dao/src/session/`（不新建 module；WI3 cascade/dirty-check 面在位）：
  - 7 状态 `TRANSIENT/SAVING/PROXY/MANAGED/MISSING/DELETING/DELETED` 状态机投影（迁移规则逐状态对齐）。
  - identity map；`load` vs `get` 语义（miss 行为分叉）；代理占位；flush/detach/evict。
  - flush 写序（insert/update/delete 派发顺序）与 `MISSING` 装载失败的错误投影（对齐 OrmErrors 码面）；关系懒加载与持久化投影。
  - 证据：状态机/会话语义契约测试族（真实 DB=宿主注入闭包，延续 WI3 形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 DB 执行/SQL 方言（宿主；WI2 db-schema DDL 投影已交付供 live WI）；其它 surface driver；UI。

## Task Route

- Type: `implementation`（扩展既有 module：session/状态机契约）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-29-8000-wi2-orm-session-compat-plan.md` |

## Phase 1 — session/状态机契约 + 证据 + 全树验证

Targets: `modules/nop-dao/src/session/**`, owner doc 状态同步, 本计划

- [x] Add: 状态机/identity map/load-get/代理/flush 写序/懒加载契约投影 + 证据测试族 + README/INV 更新。
- [x] Add: 状态机/identity map/load-get/代理/flush 写序/懒加载契约投影 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] session 契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 执行者侧交付落位（独立复审归 norm3-reverifier）：日志一节 + 计划回执。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0（Phase 2 归 norm3-reverifier 收口）。

## Verification

- pass moon-check exec-norm3-1-1 exit=0 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3
- pass moon-check-all exec-norm3-1-2 exit=0 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3
- pass moon-fmt exec-norm3-1-3 exit=0 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3
- pass moon-test-all exec-norm3-1-4 exit=0 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3
- pass moon-test-member exec-norm3-1-5 exit=0 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3
- pass moon-info exec-norm3-1-6 exit=0 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3
- pass age-docs exec-norm3-1-7 exit=0 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3
- pass plan-check exec-norm3-1-8 exit=0 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3
- payload 8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3 base=9e11d2e7cec1c61661f838d1d99f41f0c4e31990 paths=["docs/logs/2026/12-29.md","docs/plans/nop-orm-compat/2026-12-29-8000-wi2-orm-session-compat-plan.md","modules/nop-dao/README.mbt.md","modules/nop-dao/src/session/README.mbt.md","modules/nop-dao/src/session/entity_cache.mbt","modules/nop-dao/src/session/entity_state.mbt","modules/nop-dao/src/session/orm_session.mbt","modules/nop-dao/src/session/orm_session_wbtest.mbt"]

## Independence Record

- Plan author: lead · Plan review: norm3-plan-reviewer · Executor: norm3-executor · 复审: norm3-reverifier · Closure audit: norm3-closure-auditor（互异、冷启动；与 norm2/nmod1/neng3/npar3/neng2/ndb3/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-8000-wi2-orm-session-compat-plan-1-a8f3d201 to norm3-plan-reviewer
- 2026-12-29：iteration 1，共识 needs-revision #review-20261229-8000-wi2-orm-session-compat-plan-1-a8f3d201
  - 上游 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 亲验为 HEAD `4d7034d038ee6128c73d8f8fe5bb6219f391b57a` 祖先（merge-base --is-ancestor 通过）。
  - 已满足：Closed Adjudication (d) 证据形（真实 DB=宿主注入闭包，延续 WI3 形）、(e) 排除（Non-Goals + Deferred But Adjudicated）、(f) 单 work item 边界（单计划 2 phases）；gate keys、`## Verification` 占位说明、independence 记录（norm3-* 与所列 16 名互异）均在位。
  - 缺口（需修订后复审）：
    1. (a) 逐文件锚缺失：须按语义族钉上游文件（状态枚举 `nop-persistence/nop-orm/src/main/java/io/nop/orm/OrmEntityState.java`；session/identity map/load-get/代理/flush 入口 `.../orm/session/OrmSessionImpl.java`；flush 写序/级联 `.../orm/session/CascadeFlusher.java`（execute 顺序：forEachDirty cascade → flushBatchLoadQueue → processWaitDeletes → forEachDirty internalFlush；internalFlush 按 SAVING→flushSave / DELETING→flushDelete / MANAGED+dirty→flushUpdate 派发）；identity map `.../orm/session/OrmSessionEntityCache.java`（LinkedHashMap idToEntities per entityName）；MISSING 错误码 `io/nop/orm/OrmErrors.java`（如 `nop.err.orm.save-entity-not-transient`、`nop.err.orm.dao.update-entity-not-managed`、`nop.err.orm.entity-version-changed`））。
    2. (b) DELIVERED vs DELTA 对账不逐文件：须列 `modules/nop-dao/src/session/` 现有文件（`session.mbt`/`cascade.mbt`/`session_wbtest.mbt`/`cascade_wbtest.mbt`/`pkg.generated.mbti`/`moon.pkg`）中 WI3 cascade/dirty-check 面为 DELIVERED、状态机/identity map/load-get/代理/flush 写序/懒加载为 DELTA 增量，并与 `modules/nop-biz` WI3 CRUD 交付面划界。
    3. (c) 迁移规则表缺失：须从 `OrmEntityState.java` 谓词（isUnsaved/isAllowLoad/isGone 等）与 `OrmSessionImpl.java` 迁移点（load→PROXY `makeProxy`；get miss→null、internalLoad 失败→MISSING `markMissing`；save 非 TRANSIENT 抛错、成功→SAVING→MANAGED；delete→DELETING→DELETED；internalAssemble 对 DELETING/DELETED 跳过、版本变更抛 ERR_ORM_ENTITY_VERSION_CHANGED）逐 (state × event → state) 落表入计划。
- dispatch review #review-20261229-8000-wi2-orm-session-compat-plan-2-b4c7e910 to norm3-plan-reviewer
- 2026-12-29：iteration 2，共识 pass #review-20261229-8000-wi2-orm-session-compat-plan-2-b4c7e910
  - 三项缺口全闭合并经评审亲探复核：(a) 逐文件锚（Baseline L16-21）与上游 pin 语义逐点一致（OrmEntityState/OrmSessionImpl/CascadeFlusher/OrmSessionEntityCache/OrmErrors 行号与派发顺序均符）；(b) DELIVERED vs DELTA 逐文件对账（L23，六个 WI3 文件零重做 + nop-biz CRUD 划界）；(c) 状态×事件迁移表（L22）覆盖 load→PROXY/get-miss→null/装载失败→MISSING/save TRANSIENT-only→SAVING→MANAGED/delete→DELETING→DELETED/internalAssemble 跳过全部分叉点。

## Execution

- Executor: norm3-executor
- 2026-12-29：WI2 单轮交付（冷启动；上游 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 亲探 `nop-entropy-wt/nop-entropy-master`，`git cat-file -e` + OrmEntityState.java/OrmSessionImpl.java/CascadeFlusher.java 逐文件 READ-ONLY 实读）：
  - 新增 `modules/nop-dao/src/session/entity_state.mbt`：7 状态 `EntityState`（TRANSIENT/SAVING/PROXY/MANAGED/MISSING/DELETING/DELETED）+ 谓词逐位（isUnsaved=TRANSIENT|SAVING / isAllowLoad=PROXY|MANAGED|DELETING / isGone=MISSING|DELETING|DELETED，OrmEntityState.java 逐谓词）。
  - 新增 `entity_cache.mbt`：identity map `EntityCache`（插入序承载 LinkedHashMap idToEntities per entityName；幂等 put、evict/evictAll/clear L331-345 投影；INV-EC1/EC2）。
  - 新增 `orm_session.mbt`（INV-OS1~OS7）：load/get 分叉（`load`→makeProxy PROXY 占位零 DB 触碰 ~L462/:886-898；`get` miss→None+markMissing ~L363/L457，gone→None）；save 门禁（仅 TRANSIENT L548-551→SAVING→SaveOp→MANAGED，`ESaveNotTransient` = nop.err.orm.save-entity-not-transient 投影）；update/delete 门禁（`EUpdateNotManaged` = nop.err.orm.dao.update-entity-not-managed，L580/603/645 逐位；delete 迁移表 L1072-1083 + persisterPostDelete L1264）；internalAssemble 跳过 DELETING/DELETED（~L399）+ `_version` 冲突复用 WI3 `check_version`；flush 写序 = CascadeFlusher execute（CascadePass→BatchLoad→WaitDelete→internalFlush SAVING/DELETING/MANAGED+dirty L248-254→flushChanged MAX_FLUSH_LOOP_COUNT=10 守卫 L36/L120）；关系懒加载占位 `proxy_for`。真实 DB = 宿主注入闭包 `OrmRowLoader`（WI3 形），派发序经 `FlushOp` 记录面承载；nop-biz CRUD 面零触碰。
  - 新增 `orm_session_wbtest.mbt`：15 契约 test（谓词真值表/identity map 幂等序/load 零触碰/get miss→MISSING/get 命中装配/save 门禁/update 门禁/delete 迁移表/assemble 跳过 gone/版本冲突/flush 写序全序断言/装载缺失零 DeleteOp/循环守卫/evict 族/懒加载占位复用）。
  - WI3 cascade/dirty 面（session.mbt/cascade.mbt/cascade_wbtest.mbt/session_wbtest.mbt）零重做零改动；README（session + module）与 `moon info` mbti 同步。
  - 门禁（全部复跑实测）：`moon check --deny-warn` / `--target all` / `moon fmt --check` exit 0；全树 `moon test --target all` exit 0——wasm 2118/2118 · wasm-gc 2079=2075+4 · js 2081/2081 · native 2123=2121+2（对基线 2083/2044=2040+4/2046/2088=2086+2 均匀 +35 = 本执行者 +15（session WI2 15→30）+ 并行执行者在途面 +20，零回退）；`node tools/check-test-counts.mjs 2118,2079,2081,2123` exit 0；成员级 `cd modules/nop-dao && moon test --target all` exit 0（session 包计 30/30×4 后端全绿）；`moon info` exit 0 且 mbti 无 stale；age-docs 三检 exit 0。偏差：①门禁中途多轮被并行执行者 ndsl4 在途 `modules/nop-xdefs/src/delta` 红阻断（首轮 6 失败→2 失败→其稳定后复跑全绿，exit 码均为最终复跑实测；先例同形）；②Phase 2 复审未自签——归 norm3-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-norm3-reverifier-1-dac85617（norm3-reverifier 冷启动独立，零编辑）：裁决逐点实探 pass（上游 pin 祖先亲验；OrmEntityState 7 状态+谓词逐位一致；OrmSessionImpl 实读 get-gone→null ~L363/markMissing L457/load→makeProxy ~L462/internalAssemble 跳过 ~L399+MANAGED 版本检查 L414-426/save 仅 TRANSIENT L548-551/update 门禁 L580/603/645 逐位对齐/delete 迁移表 L1072-1083/persisterPostDelete L1264/evict 族 L331-345；CascadeFlusher MAX=10 L36/flushChanged count>MAX L120/internalFlush L248-254/execute 写序；EntityCache LinkedHashMap L56 插入序投影成立；`_version` 复用 WI3 check_version 无重复实现；WI3 四文件+nop-biz 零触碰）；偏差①-③成立；substance 15 test 逐一在位（flush_write_order 全序断言/迁移表/loop guard/懒加载复用 make_proxy）+P3×1（delete_direct 不可达防御分支，上游同位无此分支，纯防御不阻塞）；门禁全复跑 exit 0（2118/2079=2075+4/2081/2123=2121+2、成员级、moon info 零 tracked diff、counts/log-order）；snapshot 零漂移 payload=dac856178f580ed6bb9c3e16b1081b3fe7a20b2436e1c3a066f47c2682379b58 base=9e11d2e
## Closure
- dispatch audit #audit-norm3-closure-auditor-1-8c0df715 to norm3-closure-auditor
- accepted #audit-norm3-closure-auditor-1-8c0df715: 2026-12-29 WI2 ORM 实体状态机/session/关系读取兼容 冷启动独立收口审计 pass（norm3-closure-auditor 冷启动零编辑，五方互异，HEAD 9e11d2e）：snapshot 8 声明路径逐位复现 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3 base=9e11d2e（与 coordinator 快照 bit-identical；dac85617 为执行/复审时点 7/8 路径历史值——lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（迁移分叉 load→make_proxy/get miss→markMissing/save 仅 TRANSIENT/update·delete MANAGED 门禁/internalAssemble 跳过/`_version` 复用 WI3 check_version L255-258 无重复实现/evict 族；flush_write_order 全序断言 CascadePass→BatchLoad→WaitDelete→internalFlush+MAX=10 loop guard；identity map 插入序+幂等 put；proxy_for 复用 make_proxy；WI3 四文件+nop-biz 零触碰 diff 空；15 wbtest 全在）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-norm3-reverifier-1-dac85617、Draft Review canonical 2 轮 a8f3d201/b4c7e910、Executor 行、Independence 五方+16 前缀互异、log WI2 节、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/scoped fmt(nop-dao)/age-docs 三检 exit 0、nop-dao js 2081/2081（session 30）。roadmap WI2 勾选 post-commit（payload 外）。 payload=8c0df715d54b4c9bad1d27f408efb90aaff384b241293789451e2df8caabddd3 ownership=whole-files



## Deferred But Adjudicated

（真实 DB 执行 → 宿主 live WI；其它 surface driver → 各自 WI）
