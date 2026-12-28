---
status: active
mission: nop-engine-compat
work-item: WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-7200-wi2-engine-wf-compat-plan nop-wf 工作流引擎外部兼容（模型求值契约扩展）

> Source: `docs/roadmaps/nop-engine-compat-roadmap.md` WI2；Owner: `docs/moonbit-guide/05-nop-platform/workflow-engine.md`
> Related: deps nop-engines-formats WI2 ✓ + parity-acceptance WI1 ✓；Deliverable：wf 兼容证据 + 扩展已交付 `modules/nop-wf/` 模型求值契约。评审须逐文件锚上游 nop-workflow 语义（xwf 模型/step-transition-action-assignment/14 态生命周期/WfExecGroupType 五组型/幂等键）并对账已交付 `modules/nop-wf/`（28 测试）。

## Current Baseline

- moon.work 62 members；runner adapter ✓；engine WI1 先例形（契约扩展+Driver 直驱证据形+宿主注入闭包）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-workflow 源。
- 已交付 `modules/nop-wf/`（28 测试）——评审者对账既有面 vs 增量。

### Closed Adjudication（neng2-plan-reviewer 冷启动逐文件锚定 @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，`merge-base --is-ancestor`=true）

- (a) 上游逐文件锚（路径均相对 `nop-wf/`）：
  - 模型族：`nop-wf-core/src/main/java/io/nop/wf/core/model/WfExecGroupType.java`（五组型字面值 none/or-group/and-group/seq-group/vote-group）；`nop-wf-core/src/main/java/io/nop/wf/core/model/_gen/_WfStepModel.java` + `IWorkflowStepModel.java`（step/transition/action/assignment 模型面，passWeight/passPercent 字段）。
  - 生命周期族：`nop-wf-core/src/main/java/io/nop/wf/core/_NopWfCoreConstants.java:9-74`（14 态 int 码 CREATED=0/SUSPENDED=10/WAITING=20/ACTIVATED=30/EXECUTED=35/COMPLETED=40/EXPIRED=50/FAILED=60/KILLED=70/SKIPPED=80/REJECTED=90/WITHDRAWN=100/CANCELLED=110/TRANSFERRED=120）；状态历史/待办可观察面：`nop-wf-dao/.../entity/NopWfStatusHistory.java`、`NopWfWork.java`（持久化为宿主，仅投影可观察状态）。
  - 组型语义族：`nop-wf-core/src/main/java/io/nop/wf/core/engine/ExecGroupSupport.java:56-68,116-128`（投票双阈值 passWeight 或 passPercent、缺省 0.5；拒绝判定=剩余权重不可达 passWeight）。
  - backoff 族：`nop-wf-scheduler/src/main/java/io/nop/wf/scheduler/WfTaskScanner.java:63-65,460-461,568-569`（源形 `min(60_000 × (1 << min(failures-1, 12)), 3_600_000)`）。
  - 幂等/终态族：`nop-wf-core/src/main/java/io/nop/wf/core/engine/WorkflowEngineImpl.java:950-951`（EXECUTED 不允许重复执行=终态守卫上游形）；`nop-wf-core/src/main/java/io/nop/wf/core/store/IWorkflowStepRecord.java:74`（actorId 面）；`WfTaskScanner.java:329`（stepKey=wfId/stepId）。
- (b) DELIVERED vs DELTA 对账（避免重交付）：DELIVERED `modules/nop-wf/` 28 测试块（model 6 + exec 22）已覆盖——14 态 int 码+终态 ≥40 单调界+from_code 往返；五组型字面值/标签；投票双阈值（绝对 passWeight/passPercent 0.5/0.75/成员取消转办同出分子分母/拒绝不可达）；`(stepId,actor,action)` 幂等键拒重+终态守卫；delegate/加签(addActor)/transfer；seq-group execOrder 串签；驳回路径；backoff 首败 60s/倍增/移位封顶/1h；timeout dueTimeExpr+dueAction；signal 门控；子流程结果收集。不重做。DELTA（本计划增量）：① xwf 模型加载/求值契约投影统一入口（definition/step/transition/action/assignment 拼装）；② 状态历史/待办工作项可观察状态投影（对应 NopWfStatusHistory/NopWfWork 面）；③ 抄送（cc）语义（既有测试族未显式覆盖）；④ assignment 参与者解析模型面（人/角色/部门标注，身份数据靠宿主）；⑤ 上述增量的证据测试族 + README/INV 更新。
- (c) 证据形：`modules/nop-wf/` 内契约测试族（扩展 model_wbtest/exec_wbtest）；持久化/扫描/条带锁=宿主，按已交付降级声明（owner doc §3/§5）不做实现、不做宿主冒充断言；本 WI 不触碰 nop-compat suite manifest（roadmap WI2 无 surface driver 交付项）。
- (d) 排除面确认：持久化/扫描/条带锁（宿主）；其它 surface driver；UI；XPL 钩子完整解释器（owner doc 定为子集/函数值中界）。
- (e) 工作量裁决：单一 work item 不拆分——增量集中于 `modules/nop-wf` 单模块 + owner doc 状态同步，量级与 WI1 相当，Phase 1-2 两相就序。

## Goals

- 扩展 `modules/nop-wf/`（不新建 module）：
  - 内置 `xwf` 模型加载/求值契约投影：step/transition/action/assignment；14 态生命周期与状态历史/待办工作项可观察状态。
  - `WfExecGroupType` 五组型语义：会签/并签/串签/加签/投票双阈值/驳回/抄送/子流程/信号/超时升级。
  - backoff 源形公式；`(stepId,actor,action)` 幂等键与终态守卫。
  - 持久化/扫描/条带锁=宿主边界（降级声明对齐）。
  - 证据：wf 语义契约测试族。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 持久化/扫描/条带锁（宿主）；其它 surface driver；UI。

## Task Route

- Type: `implementation`（扩展既有 module：wf 模型求值契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-wf && moon test --target all` |
| `moon-info` | `cd modules/nop-wf && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-29-7200-wi2-engine-wf-compat-plan.md` |

## Phase 1 — 求值契约 + 证据 + 全树验证

Targets: `modules/nop-wf/**`, owner doc 状态同步, 本计划

- [x] Add: 模型求值契约投影（五组型/幂等键/生命周期可观察面）+ 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行 wasm 2020/2020 · wasm-gc 1981=1977+4 · js 1983/1983 · native 2025=2023+2）；`node tools/check-test-counts.mjs 2020,1981,1983,2025` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 求值契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-neng2-1-1 exit=0 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3
- pass moon-check-all exec-neng2-1-2 exit=0 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3
- pass moon-fmt exec-neng2-1-3 exit=0 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3
- pass moon-test-all exec-neng2-1-4 exit=0 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3
- pass moon-test-member exec-neng2-1-5 exit=0 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3
- pass moon-info exec-neng2-1-6 exit=0 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3
- pass age-docs exec-neng2-1-7 exit=0 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3
- pass plan-check exec-neng2-1-8 exit=0 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3
- payload a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3 base=5aaf2912662b9af58c255ced7ac9a0267e698fed paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/workflow-engine.md","docs/plans/nop-engine-compat/2026-12-29-7200-wi2-engine-wf-compat-plan.md","modules/nop-wf/README.mbt.md","modules/nop-wf/src/exec/README.mbt.md","modules/nop-wf/src/exec/exec.mbt","modules/nop-wf/src/exec/exec_wbtest.mbt","modules/nop-wf/src/exec/projection.mbt","modules/nop-wf/src/model/README.mbt.md","modules/nop-wf/src/model/model.mbt","modules/nop-wf/src/model/model_wbtest.mbt","modules/nop-wf/src/model/xwf.mbt"]

RAW 尾行：wasm `Total tests: 2020, passed: 2020, failed: 0.` · wasm-gc
`Total tests: 1981, passed: 1977, failed: 0, unsupported: 4.` · js
`Total tests: 1983, passed: 1983, failed: 0.` · native
`Total tests: 2025, passed: 2023, failed: 0, unsupported: 2.`（对基线
1999/1960=1956+4/1962/2004=2002+2 均匀 +21 = 本执行者 model +6 / exec +15，
零回退零失败；本轮无并行执行者）。持久化/扫描/条带锁=宿主按已交付降级
声明零实现；nop-compat suite manifest 零触碰。

## Independence Record

- Plan author: lead · Plan review: neng2-plan-reviewer · Executor: neng2-executor · 复审: neng2-reverifier · Closure audit: neng2-closure-auditor（互异、冷启动；与 neng1/norm2/ndsl3/ndb2/ndsl2/ndb1/ndsl1/nsr1/norm1/npar 全部互异）

## Draft Review Record

- dispatch review #review-20261229-7200-wi2-engine-wf-compat-plan-1-28bcc493 to neng2-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-7200-wi2-engine-wf-compat-plan-1-28bcc493
  （冷启动独立评审者亲写封闭裁决 (a)-(e) 入计划（见 Current Baseline 下 Closed Adjudication 节）：(a) 上游逐文件锚钉定——WfExecGroupType 五值、_NopWfCoreConstants.java:9-74 十四态 int 码、ExecGroupSupport.java 双阈值缺省 0.5、WfTaskScanner.java:63-65/460/568 backoff 源形、WorkflowEngineImpl.java:950-951 终态守卫；(b) DELIVERED 28 测试块（model 6+exec 22，与 `grep -c "^test "` 实测一致）不重做，DELTA=模型投影统一入口/状态历史与待办可观察投影/抄送/assignment 参与者解析面/证据族；(c) 证据形=module 契约测试+宿主降级声明，不触碰 suite manifest；(d) 排除面确认；(e) 单一 work item 两相。probe pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 祖先复验 `merge-base --is-ancestor`=true；keys/Non-Goals/Independence（neng2-* 五方互异，与 neng1/norm2/ndsl3/ndb2/ndsl2/ndb1/ndsl1/nsr1/norm1/npar 无冲突命名）/Verification placement note（执行者 pass 行置 ## Verification 内）均就序。）

## Execution

- Executor: neng2-executor

### 2026-12-29 — neng2-executor（冷启动独立执行者）

- DELTA 五项落位（闭裁决 (b) DELIVERED 28 测试块零重做）：①`src/model/xwf.mbt`
  `load_xwf` 统一装载入口（definition/step/transition/action/assignment 拼装 +
  `EEmptySteps`/`EDuplicateStep`/`EBadTransition` 结构守卫，`@end` 特殊步合法；
  上游锚 `NopWfCoreConstants.java` `XDEF_PATH_WF`/`FILE_TYPE_XWF="xwf"`/
  `STEP_ID_END="@end"` + `IWorkflowStepModel`/`WfTransitionModel`/
  `WfActionModel`/`WfAssignmentModel`）+ `XwfAssignmentActor` 人/角色/部门/
  `wf-actor:` 动态标注面（`_WfAssignmentActorModel` 字段缺省逐位）；
  `src/exec/projection.mbt` `xwf_eval_action`/`xwf_advance` 求值统一入口。
  ②`StatusHistoryLedger`（`_NopWfStatusHistory` wfId/fromStatus/toStatus/
  operatorId 可观察面，append-only 经 transition 双守卫——
  `WorkflowEngineImpl.java:950-951` EXECUTED 终态守卫同源）+ `WorkItem`/
  `WorkType{todo,cc}`（`_NopWfWork` 面，mark_read/finish 守卫）；持久化=宿主。
  ③cc 传阅语义：agree/disagree/reject/complete 拒绝、confirm 完成、transfer
  放行不改状态（nop-wf-core xlib `oa.xlib` WhenAllow* 逐字）。④
  `resolve_participants` 参与者解析（`WfActorAssignSupport.getAssignmentActors`
  投影：静态缺失=`EActorNotExists`（`ERR_WF_ACTOR_NOT_EXISTS`），动态多结果
  按 actorKey 去重首见保留，身份数据靠宿主）。⑤证据族 +21 块（model 6 +
  exec 15）+ README/INV 更新（INV-M2/INV-E2 包头注 + module/包 README +
  owner doc + module map 同步）+ `moon info` mbti 再生。
- additive 面：`WfAction`+`ActConfirm`="confirm"（`ACTION_CONFIRM` 面）、
  `WfError`+`EActorNotExists(type,id)`；既有 28 测试块与 pub face 逐位保留
  （exec 22 + model 6 全数复跑绿）。
- 偏差：①plan Targets「owner doc 状态同步」（`workflow-engine.md` 一句 +
  module map `nop-wf` 行）超 lead 初步 touch surface，按 Phase 1 Targets 执行
  并列入 snapshot paths；②Phase 2 复审未自签——归 neng2-reverifier。未 commit
  （交付归 coordinator）。


- 2026-12-29：复审 pass #reverify-neng2-reverifier-1-4c233bf4（neng2-reverifier 冷启动独立，零编辑）：闭裁决 (a)-(e) 上游逐锚亲验（五字面值/14 态逐值/双阈值缺省 0.5+拒绝不可达/EXECUTED 终态守卫/backoff 公式两处/actorId/oa.xlib WhenAllow* 逐字——cc 四动作拒 confirm·delegate 放行）；DELTA 五项交付面逐项对账（load_xwf 三守卫+@end 白名单/StatusHistoryLedger 双守卫 append-only/WorkItem{todo,cc}+重复办结拒/cc 语义四动作 EActionNotAllowed+confirm Activated→Completed+transfer 放行/resolve_participants 静态缺失 loud+动态去重+voteWeight 逐条目）；既有 28 块零触碰（exec_wbtest 400/0、model_wbtest 143/0 纯增量）；偏差①-③成立；干净复现树（HEAD 5aaf291+neng2 overlay，ndb3 在途天然不在）四后端 2020/1981=1977+4/1983/2025=2023+2 全绿（native 首轮 4 fail=端口占用环境噪声复跑消解）；实树门禁受阻 55 err 全归属 ndb3 在途 nop-dbtool/src/migration 非本 WI 回归；snapshot 零漂移 payload=4c233bf402f8bf35a4c668387622589a745b151f0741c2e4b277448792298802 base=5aaf2912662b9af58c255ced7ac9a0267e698fed
## Closure
- dispatch audit #audit-neng2-closure-auditor-1-32615307 to neng2-closure-auditor
- accepted #audit-neng2-closure-auditor-1-32615307: 2026-12-29 WI2 nop-wf 工作流引擎外部兼容 冷启动独立收口审计 pass（neng2-closure-auditor 冷启动零编辑，五方互异，HEAD 5aaf291）：snapshot 13 声明路径逐位复现 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3 base=5aaf291（与 coordinator 快照 bit-identical；4c233bf4 为交付时值——回执豁免行续期收敛=本编辑，lesson-10 renewal）；实质抽检全 pass（load_xwf 三守卫+@end 合法 XWF_STEP_ID_END；StatusHistoryLedger 双守卫（终态 ≥40 拒+动作级拒）先于 push append-only+终态记录零条目；cc 四动作拒→EActionNotAllowed+confirm Activated→Completed+transfer 透传+非 cc confirm 拒；resolve_participants 静态空解析 loud+动态按 key 去重首见保留+voteWeight 逐条目；additive-only diff（ActConfirm+EActorNotExists+注释措辞）；测试块 12+37=49 grep 实证=28 既有+21 增量）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-neng2-reverifier-1-4c233bf4、Draft Review canonical #…-28bcc493、Executor 行、Independence 五方、log WI2 节、plan-status exit 0、receipt-format 2 plans 0 malformed）；隔离 worktree（HEAD+13 文件 overlay）复跑 moon check --deny-warn/scoped fmt/age-docs 三检 exit 0、nop-wf js 1983/1983（=基线 1962+21）；实树门禁红全归属 ndb3 在途 nop-dbtool/src/migration（非本 WI）。roadmap WI2 勾选 post-commit（payload 外）。 payload=a55bfd7e7de4a654a52288599636e85b860e93752003dd5548f1182c1ae56cf3 ownership=whole-files



## Deferred But Adjudicated

（持久化/扫描/条带锁 → 宿主；其它 surface driver → 各自 WI）
