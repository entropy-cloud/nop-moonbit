---
status: active
mission: nop-orm-compat
work-item: WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-7000-wi3-orm-crud-compat-plan ORM CRUD/查询与拦截器链兼容

> Source: `docs/roadmaps/nop-orm-compat-roadmap.md` WI3；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: parity-acceptance WI1 ✓；deps WI2（roadmap 实态未勾选——本计划只交付不预支 WI2 状态机语义的纯逻辑投影面，见 Closed Adjudication (f)）；Deliverable：ORM CRUD/查询兼容实现 + 证据。**严格有界：CRUD/求值投影（纯逻辑），真实 DB 执行=宿主（后续 live WI）。**

## Current Baseline

- moon.work 62 members；WI1 ✓（模型语义）/WI2 ✗（session 状态机，未交付）；已交付 `modules/nop-dao/`（Driver/Session 面）与 `modules/nop-biz/`（CrudBiz 五方法/service context/order 装饰链）——评审者盘点既有面并对账上游 nop-orm CRUD 语义（get/save/update/delete/findPage/findList/findFirst/updateByQuery/deleteByQuery/批量上限/version 乐观锁/级联派发/dirty check/拦截器族）逐文件锚，见 Closed Adjudication。

## Goals

- 增量落位（评审定：扩展既有 module，不新建 module）：
  - `modules/nop-biz/`：CRUD/查询操作面契约投影（会话/语句=注入闭包，真实 SQL 执行=宿主）：九操作语义、批量参数上限、实体校验/扩展点、pre/post Save/Update/Delete/Load/Flush 显式拦截器族（含 XPL 配置形态=注入闭包投影）。
  - `modules/nop-dao/src/session/`：version 乐观锁冲突错误投影、级联保存/删除派发顺序与孤儿处理、dirty check 最小更新集（UPDATE 仅变更列）。
  - 证据：CRUD 语义契约测试族。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实 DB 执行/SQL 方言落地（宿主；WI2 DDL 投影已交付供后续 live WI）；其它 surface driver；UI。
- EQL 全语法（roadmap WI6）/QueryBean-DQL（WI7）/事务（WI4）/租户·逻辑删除·分片（WI5）/缓存失效（WI9）/ORM drivers；与 WI2 重叠的 session 状态机面（7 状态/identity map/PROXY 占位/懒加载关系持久化）。

## Task Route

- Type: `implementation`（ORM CRUD/查询契约 + 拦截器投影）

## Closed Adjudication

(a) **上游语义逐文件锚**（READ-ONLY `nop-entropy` @ `5b0e96ca`，HEAD `4d7034d` 祖先亲验）：

| 语义族 | 上游文件锚 |
| --- | --- |
| 九操作（session 面） | `nop-persistence/nop-orm/.../IOrmTemplate.java`：get L105 / save L122 / saveOrUpdate L139 / delete L150 / findListByQuery L190 / findFirstByQuery L192 / deleteById L204 |
| 九操作（biz 面：findPage/findList/findFirst/updateByQuery/deleteByQuery 等） | `nop-service-framework/nop-biz/.../CrudBizModel.java`：findPage L348 / findFirst L534 / save L586 / update L898 / get L1070 / delete L1142 / updateByQuery L1561 / deleteByQuery L1625 / findList L1718 |
| 批量参数上限 | `CrudBizModel.java` L474–493（`CFG_BIZ_MAX_BATCH_SIZE` + 实体级 `EXT_MAX_BATCH_SIZE` 覆写 + `ERR_BIZ_BATCH_SIZE_EXCEEDS_LIMIT`）；batchGet L1102–1105 |
| version 乐观锁冲突错误投影 | `nop-orm/.../OrmErrors.java` `ERR_ORM_ENTITY_VERSION_CHANGED`（消费点 `OrmSessionImpl.java` L77 import） |
| dirty check / flush 序 | `nop-orm/.../session/OrmSessionImpl.java`：dirty 标志 L106、flush 门禁与失败后 dirty 保持/flush 窗口内新脏不丢 L199–233、orm_dirty L582、flush 窗口重放 L659；`session/SessionBatchActionQueue.java`（批 DML 队列/写序） |
| 级联派发 + 孤儿 | `nop-orm/.../session/CascadeFlusher.java`：execute L81/L165、cascadeDelete L311–334（L323–324「删除关联对象而非 owner 自身」）、autoCascadeDelete L386 |
| 拦截器族（含 XPL 形态） | `nop-orm/IOrmInterceptor.java` L14–50（pre/post Save/Update/Delete、postLoad、preFlush/postFlush）；`interceptor/XplOrmInterceptor.java` L21；`support/MultiOrmInterceptor.java`（聚合）；`factory/XplOrmInterceptorLoader.java` |
| 模型侧校验/错误 | `nop-orm-model/.../OrmModelErrors.java` |

(b) **DELIVERED vs DELTA**：

DELIVERED（不重复交付）：`modules/nop-biz/src/core/crud.mbt` CrudBiz 五方法 get/save/update/delete/find_page（注入 BizStore、mutation with_tx 复用）+ ServiceContext/order 装饰链（module map §6.5，15 测试）；`modules/nop-dao/src/driver|session` Driver 面 + 最小脏跟踪 Session（INV-SE1–5，仅 INSERT/UPDATE，既有裁决③排除 DELETE-marker/回滚快照）；`modules/nop-orm-model` WI1 模型/DDL 面。

DELTA（genuine residue，本计划交付）：findList/findFirst/updateByQuery/deleteByQuery 补齐与九操作完整语义契约、批量上限校验、version 乐观锁冲突错误投影、级联保存/删除派发顺序 + 孤儿处理、dirty check 最小更新集补全（含删除路径；现有 Session 仅 INSERT/UPDATE 两类）、拦截器族 pre/post Save/Update/Delete/Load/Flush + XPL 配置形态投影、实体校验/扩展点。nop-biz 现有面零拦截器族（grep 实测）——拦截器链是全新增量，非 re-delivery。

(c) **落位模块**（依 `docs/architecture/nop-moonbit-module-map.md` §6.3/§6.5 命名口径）：CRUD 契约/批量上限/校验/拦截器族/XPL 投影 → `modules/nop-biz`（其 module map 职责行即含 CrudBiz/service context/拦截器链）；session 级乐观锁投影/级联派发/dirty check 补全 → `modules/nop-dao/src/session`（既有 Session 脏跟踪面的自然延伸）；不得落 `modules/nop-orm-model`（map §6.3 明文「不含 Java nop-orm 运行时」）。

(d) **证据形态**：契约测试族（注入 session/BizStore/`&Driver` 闭包，断言派发顺序、错误分支、UPDATE 列集、批量拒绝）；真实 SQL 执行=宿主注入，不落本计划。

(e) **排除**：见 Non-Goals；另：凡需 session 状态机本体语义的分支（代理装载失败投影、懒加载触发持久化）本计划不实现，留 WI2，避免交叉交付。

(f) **effort 边界**：单 work item、两阶段、一个结果面（两 module 触点 + 同一契约证据族）；deps WI2 未交付（roadmap 实态未勾选）——本计划的依赖面已收窄为 WI1 模型语义 + nop-dao/nop-biz 既有面，需向 lead 回告 roadmap WI3 `deps: WI2` 与此收窄的偏差，由 roadmap 侧复核。

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-biz && moon test --target all && cd ../../modules/nop-dao && moon test --target all` |
| `moon-info` | `cd modules/nop-biz && moon info && cd ../../modules/nop-dao && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-29-7000-wi3-orm-crud-compat-plan.md` |

## Phase 1 — CRUD 契约 + 证据 + 全树验证

Targets: modules/nop-biz, modules/nop-dao/src/session, owner doc 状态同步, 本计划

- [x] Add: nop-biz CRUD/查询契约 + 批量上限 + 拦截器族（含 XPL 投影）+ 校验/扩展点；nop-dao session 乐观锁投影/级联派发/dirty check 补全；证据测试族；README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] CRUD 契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-norm2-1-1 exit=0 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0
- pass moon-check-all exec-norm2-1-2 exit=0 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0
- pass moon-fmt exec-norm2-1-3 exit=0 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0
- pass moon-test-all exec-norm2-1-4 exit=0 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0
- pass moon-test-member exec-norm2-1-5 exit=0 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0
- pass moon-info exec-norm2-1-6 exit=0 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0
- pass age-docs exec-norm2-1-7 exit=0 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0
- pass plan-check exec-norm2-1-8 exit=0 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0
- payload b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0 base=b0ef071bb339feb53a7fc56a5b96c5031da59716 paths=["docs/plans/nop-orm-compat/2026-12-29-7000-wi3-orm-crud-compat-plan.md","modules/nop-biz/README.mbt.md","modules/nop-biz/moon.mod","modules/nop-biz/src/core/README.mbt.md","modules/nop-biz/src/core/core.mbt","modules/nop-biz/src/core/interceptor.mbt","modules/nop-biz/src/core/interceptor_wbtest.mbt","modules/nop-biz/src/core/ops.mbt","modules/nop-biz/src/core/ops_wbtest.mbt","modules/nop-dao/README.mbt.md","modules/nop-dao/moon.mod","modules/nop-dao/src/session/README.mbt.md","modules/nop-dao/src/session/cascade.mbt","modules/nop-dao/src/session/cascade_wbtest.mbt","modules/nop-dao/src/session/session.mbt","modules/nop-dao/src/session/session_wbtest.mbt"]

## Independence Record

- Plan author: lead · Plan review: norm2-plan-reviewer · Executor: norm2-executor · 复审: norm2-reverifier · Closure audit: norm2-closure-auditor（互异、冷启动；与 norm1/ndb2/ndsl2/ndb1/neng1/ndsl1/nsr1/npar 全部互异）

## Draft Review Record

- dispatch review #review-20261229-7000-wi3-orm-crud-compat-plan-1-7e4b1c02 to norm2-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-7000-wi3-orm-crud-compat-plan-1-7e4b1c02
  - 评审钉定 Closed Adjudication (a)–(f) 并入本计划（逐文件锚/DELIVERED vs DELTA/落位模块 nop-biz+nop-dao session/契约测试=注入闭包证据/排除含 WI2 重叠面/单 work item 边界）；更正 deps WI2 误标 ✓（roadmap 实态未勾选，偏差回告 lead）；member/info key 占位符按裁定落位 modules/nop-biz + modules/nop-dao/src/session；上游 pin `5b0e96ca` HEAD `4d7034d` 祖先亲验。

## Execution

- Executor: norm2-executor

2026-12-29（norm2-executor，冷启动独立执行者）——Phase 1 交付面（DELTA ONLY，既有 nop-biz CrudBiz 五方法/INV-C1~C6 与 nop-dao session INV-SE1~SE5 面零重做；上游 READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` HEAD 祖先亲验，逐文件 cite 落包头注；裁决 (f) 收窄执行——WI2 未交付，仅纯逻辑投影面，session 状态机/懒加载/代理装载零触碰）：

- `modules/nop-biz/src/core/interceptor.mbt`（DELTA ⑥，INV-I1~I5）：ORM 拦截器族投影——`OrmEvent`（pre/post Save/Update/Delete + PostLoad/PostReset/PreFlush/PostFlush，`IOrmInterceptor.java` L14-50 方法面）、`OrmInterceptor{order,name,handle}` + `dispatch_pre_event`（首个 Stop 短路，`MultiOrmInterceptor.java` L47-56 逐位）/`dispatch_post_event`（恒全部执行不短路，L74+ void 面），order 升序 = 包内稳定插入排序（lesson-14/ISS-0053：合同面禁平台 sort，nsr1 先例同族）；XPL 配置形态投影（`XplOrmInterceptor.java` L21 + `XplOrmInterceptorLoader.java` L32-63）：`load_xpl_interceptor` 条目流 → event→entity→actions 三层表 + 逐 entity order 稳定排序 + `is_empty`（L39-48 同构）+ `dispatch`/`to_interceptor`；XPL 求值引擎 = 宿主注入闭包（闭裁决 (d)，DSL 解析/VFS 扫描 = 宿主域）。
- `modules/nop-biz/src/core/ops.mbt`（DELTA ①②⑦，INV-O1~O8）：`CrudOps` 九操作补齐面（复用既有 `BizStore` trait 零新存储契约）——findList/findFirst（`CrudBizModel.java` L1718/L534）、findListByQuery/findFirstByQuery（`IOrmTemplate.java` L190/L192，行窗显式注入、过滤排序=宿主）、updateByQuery（L1561-1570+doUpdateMulti：空 data 先于任何变更返回 0 且零 store 调用零拦截器；逐命中行 data∪{pk:id} 更新）、deleteByQuery（L1625）、saveOrUpdate（`IOrmTemplate` L139，pk 在场性投影）、deleteById（L204，Bool→行数 1/0）、batchSave（batchGet L1102-1105 上限消费位）；批量上限（DELTA ②）`BizLimits{max_batch_size, ext_max_batch_size}` 注入闭包 + `effective_max_batch_size`（`getMaxBatchSize` L474-480 逐位：实体级 EXT 覆写**仅升不降**）+ `check_max_batch_size` → `EBatchSizeExceedsLimit(bizObjName,param,size,max)`（L482-493 逐参，超限零派发）；prepare 校验/扩展点链 `EntityPrepare`/`apply_entity_prepares`（invokeDefaultPrepare* 钩子位，order 升序链式变换、失败沿链上行）。`core.mbt` `BizError` additive 两变体（`EBatchSizeExceedsLimit`/`EInterceptorAbort`）。
- `modules/nop-dao/src/session/cascade.mbt`（DELTA ③④⑤，INV-CA1~CA6）：version 乐观锁冲突投影 `check_version` → `EVersionChanged(entity,id,old,new)`（`OrmErrors.java` L310 `ERR_ORM_ENTITY_VERSION_CHANGED` 逐参；消费点 `OrmSessionImpl.java` L77/L414-426；`SessionError` additive 变体 + derive Eq/Debug）；级联派发纯逻辑投影——`CascadeGraph` 注入 trait（关系模型/装载/孤儿判定=宿主闭包，闭裁决 (d)）+ `cascade_save_order`（owner 先行 + relations 声明序 + 仅 transient 子元素派生，`CascadeFlusher.java` cascadeEntity L311-334）/`cascade_delete_order`（cascade_delete 关系已装载非 gone 子元素先于 owner 递归、未装载 None=waitDeletes 宿主队列位不入序、owner 最后一位=调用方删除意图——L323-324「级联删除的是关联对象而非 owner 自身」）+ `delete_orphans`（仅 isOrphan 成立的 removed 子元素派生，cascadeCollection removed 循环）；dirty check 最小更新集 `diff_fields`/`Session::update_with_baseline`（`OrmSessionImpl` L106/L199-233/L582/L659 + SessionBatchActionQueue「按最终脏属性构建 SQL」投影：UPDATE 仅变更列、无变更零脏登记 no-op UPDATE 消除；既有 set/flush 语义零改动）。
- 证据测试族（闭裁决 (d)）：`interceptor_wbtest.mbt` 7 test + `ops_wbtest.mbt` 11 test（派发序/短路/恒行/XPL 分组排序+isEmpty/空 data no-op/逐行派发∪{pk}/insert-update 分支/行数投影/超限零派发/覆写只升不降/中止零调用/prepare 链）+ `cascade_wbtest.mbt` 7 test（冲突逐参/保存序/删除序+gone 跳过+非级联零派生/to-one 未装载/孤儿/最小更新集/flush UPDATE 仅变更列）；真实 SQL 执行 = 宿主 store/driver 闭包，零具体实现落本计划。
- 发布要件：module/package README 四文件（包布局/保真降级表新增 WI3 行/测试计数 core 15→33、session 8→15、nop-dao 12→19）+ 两 `moon.mod` description additive；`moon info` mbti 再生（gitignore 生成物，tracked 零 diff）；`SessionError`/`BizError` 全树零外部 match 消费者（grep 实测）。

验证（实跑，ndsl3 并行在途面稳定后复跑实测）：`moon check --deny-warn` / `--target all` / `moon fmt --check` exit 0；`moon test --target all` exit 0——wasm 1999/1999 · wasm-gc 1960=1956+4 · js 1962/1962 · native 2004=2002+2（对 ndb2 基线 1955/1916=1912+4/1918/1960=1958+2 均匀 +44 = 本执行者 +25（nop-biz core +18、nop-dao session +7）+ 并行 ndsl3 +19，零回退）；`node tools/check-test-counts.mjs 1999,1960,1962,2004` exit 0；成员级 `cd modules/nop-biz && moon test --target all` / `cd modules/nop-dao && moon test --target all` 全绿（成员内含全树解析，本执行者包计 nop-biz/core 33、nop-dao 19 四后端逐数绿）；`moon info`（nop-biz + nop-dao）exit 0 且 mbti 无 tracked diff；age-docs 三检 / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 预期，exit 0）/ `check-log-order` exit 0；payload = commit-plan --snapshot 固定点（PLACEHOLDER→payload 回填后二次 snapshot 逐位一致）。偏差：①依赖面收窄执行（裁决 (f)）：roadmap WI3 `deps: WI2` 未交付——已按评审钉定仅交付纯逻辑投影面并回告 lead 由 roadmap 侧复核 deps 标注；②门禁首轮被并行执行者 ndsl3 在途 `modules/nop-xdefs/` 编译红/5 test 失败阻断（先例同形），其稳定后复跑全绿（exit 码均为复跑实测）；③Phase 2 复审未自签——归 norm2-reverifier。未 commit（交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-norm2-reverifier-1-9c93030b（norm2-reverifier 冷启动独立，零编辑）：九操作/批量上限（effective=max(config, ext 仅升) 超限零派发）/version 冲突/级联序（children-first owner-last+orphan-only）/dirty 最小集（零 diff 零脏登记）/拦截器族（首 Stop 短路 pre+post 恒全执行+XPL 三层表 L39-48 同构+注入闭包求值）/prepare 链逐位对账上游亲验；WI2 收窄 honored（无状态机/懒加载/代理面）；既有面零触碰（crud.mbt 零 diff、session 仅 additive +7 行）；偏差①-④ sound（deps 收窄回告 roadmap 侧）；门禁全复跑 exit 0（1999/1960=1956+4/1962/2004=2002+2 与预期逐位、member ×2、info ×2、counts/log-order）；snapshot 零漂移 payload=9c93030be72438a853a6d364b946be00214ac47f7210e942d028ed4f69cf007c base=16264e1
## Closure
- dispatch audit #audit-norm2-closure-auditor-1-2524aab1 to norm2-closure-auditor
- accepted #audit-norm2-closure-auditor-1-2524aab1: 2026-12-29 WI3 ORM CRUD/查询与拦截器链兼容 冷启动独立收口审计 pass（norm2-closure-auditor 冷启动零编辑，五方互异，HEAD 16264e1）：snapshot 17 声明路径逐位复现 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0 base==["docs/logs/2026/12-29.md","docs/plans/nop-orm-compat/2026-12-29-7000-wi3-orm-crud-compat-plan.md","modules/nop-biz/README.mbt.md","modules/nop-biz/moon.mod","modules/nop-biz/src/core/README.mbt.md","modules/nop-biz/src/core/core.mbt","modules/nop-biz/src/core/interceptor.mbt","modules/nop-biz/src/core/interceptor_wbtest.mbt","modules/nop-biz/src/core/ops.mbt","modules/nop-biz/src/core/ops_wbtest.mbt","modules/nop-dao/README.mbt.md","modules/nop-dao/moon.mod","modules/nop-dao/src/session/README.mbt.md","modules/nop-dao/src/session/cascade.mbt","modules/nop-dao/src/session/cascade_wbtest.mbt","modules/nop-dao/src/session/session.mbt","modules/nop-dao/src/session/session_wbtest.mbt"]（与 coordinator 快照 bit-identical；9c93030b 为执行/复审时点历史值——lesson-10 renewal 链在案）；实质抽检全 pass（effective_max_batch_size ops.mbt:61 EXT 仅升+check_max_batch_size ops.mbt:74 超限零派发前置门；EVersionChanged cascade.mbt:116 四参；cascade_delete children-first/owner-last+gone 跳过+非级联零派生+delete_orphans orphan-only；dirty-check 零 diff→零脏登记 cascade.mbt:223,244+wbtest 245；拦截器 dispatch_pre_event 首 Stop 短路 interceptor.mbt:84-92 vs dispatch_post_event 恒全执行 101-108；XPL load/is_empty/dispatch 150/198/215 求值=注入闭包；crud.mbt 对 HEAD 零 diff（CrudBiz 五方法 intact）；core.mbt BizError 纯加法 2 变体；测试块 nop-biz core 15+7+11=33 ✓ nop-dao session 8+7=15 ✓）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-norm2-reverifier-1-9c93030b、Draft Review canonical #…-7e4b1c02、Executor 行带 dash、Independence 五方、plan-status exit 0、receipt-format 2 scanned 0 malformed、log WI3 节双节完整）；复跑 moon check --deny-warn(231 tasks)/scoped fmt ×2/age-docs 三检/log-order exit 0、biz+dao js 各 1962/1962 绿；三项信息性发现（payload 续期=本编辑；WI3-with-WI2-undelivered deps 收窄已录 adjudication (f) 归 roadmap 侧复核；ndsl3 在途噪声排除于 17-path 集外）。roadmap WI3 勾选 post-commit（payload 外；deps 收窄裁决记入）。 payload=b45e587569bb6d1f0e08b13cdd6622055adc508c5e23d1376999376ea8e3a4e0 ownership=whole-files



## Deferred But Adjudicated

（真实 SQL 执行 → 宿主 live WI；其它 surface driver → 各自 WI；session 状态机/懒加载面 → WI2）
