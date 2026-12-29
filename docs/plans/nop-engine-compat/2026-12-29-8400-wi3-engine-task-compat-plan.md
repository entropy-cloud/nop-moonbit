---
status: active
mission: nop-engine-compat
work-item: WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-8400-wi3-engine-task-compat-plan 任务/调度/批处理/重试/TCC 外部兼容

> Source: `docs/roadmaps/nop-engine-compat-roadmap.md` WI3；Owner: `docs/moonbit-guide/05-nop-platform/remaining-modules.md`
> Related: deps nop-engines-formats WI3-7 ✓ + parity WI1 ✓；Deliverable：task/job/batch/retry/tcc 兼容证据。评审须对账已交付五 module 面（nop-task/nop-job/nop-batch/nop-retry/nop-tcc——既有测试块逐 module 对账）并锚上游语义实名文件。

## Current Baseline

- moon.work 62 members；engine WI1/WI2/WI4 ✓（adapter 执行循环/wf 兼容/stream CEP）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-task（DAG 编排/三通道/choose/if/selector/cron/calendar/trigger/once/分片/checkpoint/断点续传/fencing）；retry/backoff/deadline；TCC 16 状态/补偿/聚合/幂等（nop-tcc）。评审者逐文件实名锚定并对账已交付面。

### Closed Adjudication（评审者亲写，cold-start neng4-plan-reviewer，2026-12-29）

**(a) 上游逐文件实名锚**（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`；pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 复验 `git merge-base --is-ancestor`=true，HEAD=7ade1ff65caace3cfa9b5977566876bb33766094）：

| 语义族 | 上游实名文件 |
| --- | --- |
| task DAG 步骤集 | `nop-task/nop-task-core/src/main/java/io/nop/task/step/{SequentialTaskStep,ParallelTaskStep,ForkTaskStep,ForkNTaskStep,AbstractForkTaskStep,GraphTaskStep,LoopTaskStep,LoopNTaskStep,ChooseTaskStep,IfTaskStep,SelectorTaskStep,ExitTaskStep,SuspendTaskStep,TimeoutTaskStepWrapper,RateLimitTaskStepWrapper,ThrottleTaskStepWrapper,TryTaskStepWrapper}.java`；`…/task/model/TaskChooseCaseModel.java`、`ChooseTaskStepModel.java`、`TaskChooseOtherwiseModel.java` |
| 三通道（真实词汇对账） | 上游 nop-task **无 Channel 类**；真实面 = `…/task/TaskStepReturn.java` + `…/task/ITaskStepRuntime.java` 的 result/record 投影路径。计划与 DELTA 禁用虚构 channel 类名，按 TaskStepReturn 投影锚定 |
| 状态存储/fencing | `…/task/state/DefaultTaskStateStore.java`、`AbstractTaskStateCommon.java`、`ITaskStateStore.java`；fencing 实证 `nop-task/nop-task-ext/src/test/java/io/nop/task/ext/reliability/TestTaskStateFencingR409.java` |
| retry/timeout 步装饰 | `nop-task/nop-task-ext/src/main/java/io/nop/task/ext/retry/RetryTaskStepDecorator.java`、`…/ext/timeout/TimeoutTaskStepDecorator.java` |
| cron/calendar/trigger/once | `nop-job/nop-job-core/src/main/java/io/nop/job/core/trigger/{CronTrigger,AnchorRepeatTrigger,TriggerBuilder}.java`、`…/core/calendar/{CronCalendar,CalendarBuilder}.java`；`nop-job/nop-job-api/src/main/java/io/nop/job/api/spec/{TriggerSpec,ITriggerSpec,CalendarSpec}.java` |
| retry backoff/deadline | `nop-retry/nop-retry-api/src/main/java/io/nop/retry/api/beans/NopRetryPolicyInputBean.java`、`…/crud/NopRetryPolicyApi.java`、`…/dao/entity/NopRetryPolicy.java`。**WI2 对账**：nop-wf 已交付 backoff 源形公式面（WfTaskScanner），本 WI 不重交公式；nop-retry 只锚 policy/deadline 面 |
| TCC 16 状态 | `nop-tcc/nop-tcc-api/src/main/java/io/nop/tcc/api/TccStatus.java` 实测 0–15 全 16 值（CREATED…KILLED）；补偿/聚合/幂等语义实证 `nop-tcc/nop-tcc-core/src/test/java/io/nop/tcc/core/impl/{TestTccTransactionEndStates,TestTccBranchTransactionSemantics,TestTccRunner,TestTccEngineTransactions,TestTccLedgerCleanup_C10_007}.java` |

**(b) DELIVERED vs DELTA**（实测 `grep -c '^test '`，2026-12-29）：

| module | 既有 test 块 | 文件 | 已覆盖面（不重做） |
| --- | --- | --- | --- |
| nop-task | 34 | dag_wbtest 15 + exec_wbtest 19 | graph/choose/if/selector/loop/sequential/exit/suspend/timeout/try |
| nop-job | 13 | exec_wbtest 8 + cron_wbtest 5 | cron/calendar/trigger/once/misfire |
| nop-batch | 35 | chk_wbtest 21 + shard_wbtest 14 | checkpoint/fencing/once/shard |
| nop-retry | 13 | exec_wbtest 6 + policy_wbtest 7 | policy/backoff/deadline |
| nop-tcc | 27 | model_wbtest 9 + exec_wbtest 18 | 16 态枚举+code 映射（model.mbt:12/16/34-62 含 Trying/Confirming）、isFinished/isAllowConfirm/isCancelled/isConfirmed 派生谓词（model.mbt:78-134，行级上游锚）、branch 聚合/exec 分支 |

**(c) 真实 DELTA（单 work item 界内，最高价值切片）**：

1. nop-task fork/fork-n/parallel 面（ForkTaskStep/ForkNTaskStep/AbstractForkTaskStep/ParallelTaskStep 投影）+ timeout/rate-limit/throttle 步包装面 —— 既有 34 块零覆盖。
2. nop-tcc 补偿（cancel 失败路径 CANCEL_FAILED/BIZ_CANCEL_FAILED 转移）+ 幂等守卫面（exec 既有 18 块仅 1 处 idempot 提及）。
3. nop-job AnchorRepeatTrigger 面；nop-batch 断点续传 resume 断言补强；nop-retry 证据族与步骤装饰（RetryTaskStepDecorator）deadline 集成面。
4. 其余 residue 显式 defer：nop-job coordinator/worker 分布式面、nop-retry service/dao 宿主持久化、nop-tcc interceptor/integration 宿主面、rate-limit/延迟宿主面 → 宿主注入排除；deep-audit carrier = 本 roadmap WI10/WI12（已立项，非本 WI）。

**(d) 证据形**：module wbtest 契约测试族；`nop-compat/suite/suite.json` 实测 0 个 task/schedule/job/batch/retry/tcc surface case（现存 surface 仅 cli/config/dsl/graphql/http/rpc/storage）→ 本 WI 不触碰 suite manifest，证据 = Driver-direct 先例形；真实调度/时钟/存储 = 宿主注入闭包（注入 clock/scheduler/store，先例形）。

**(e) 排除面**：真实分布式协调/存储（宿主）、UI、其它 surface driver、suite manifest 声明、nop-wf backoff 公式重交。

**(f) 工作量裁决**：单一 work item 两相（Phase 1 契约扩展+证据+全树验证、Phase 2 复审收口），DELTA 集中于上述 4 条，与 WI1/WI2 同量级，不拆分。

keys/Non-Goals/Independence（neng4-* 五方互异：author=lead / plan-review=neng4-plan-reviewer / executor=neng4-executor / 复审=neng4-reverifier / closure-audit=neng4-closure-auditor，与 neng3/ndsl5/nmod2/nmod1/norm3/ndsl3/npar3/neng2/ndb3/norm2/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）/probe pin 复验/Verification placement note（执行者 pass 行置 `## Verification` 内）均就序。

## Goals

- 增量落位（评审对账后定 DELTA——既有 module 既有块零重做）：
  - 未覆盖语义面逐 module 扩展（DAG/触发器/fencing/退避/TCC 状态机投影等评审实测缺口）。
  - 证据：兼容契约测试族（真实调度/时钟/存储=宿主注入闭包，先例形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 真实分布式协调/存储（宿主）；UI；其它 surface driver。

## Task Route

- Type: `implementation`（task/job/batch/retry/tcc 契约扩展）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd <评审定模块> && moon test --target all` |
| `moon-info` | `cd <评审定模块> && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-29-8400-wi3-engine-task-compat-plan.md` |

## Phase 1 — 契约扩展 + 证据 + 全树验证

Targets: 评审定模块, owner doc 状态同步, 本计划

- [x] Add: DELTA 语义面投影 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约扩展就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-neng4-1-1 exit=0 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb
- pass moon-check-all exec-neng4-1-2 exit=0 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb
- pass moon-fmt exec-neng4-1-3 exit=0 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb
- pass moon-test-all exec-neng4-1-4 exit=0 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb
- pass moon-test-member exec-neng4-1-5 exit=0 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb
- pass moon-info exec-neng4-1-6 exit=0 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb
- pass age-docs exec-neng4-1-7 exit=0 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb
- pass plan-check exec-neng4-1-8 exit=0 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb
- payload 116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb base=3b25b3bae2047fdeff3bb275b326ea046069328b paths=["docs/logs/2026/12-29.md","docs/plans/nop-engine-compat/2026-12-29-8400-wi3-engine-task-compat-plan.md","modules/nop-batch/README.mbt.md","modules/nop-batch/src/chk/resume_wbtest.mbt","modules/nop-job/README.mbt.md","modules/nop-job/src/cron/anchor.mbt","modules/nop-job/src/cron/anchor_wbtest.mbt","modules/nop-retry/README.mbt.md","modules/nop-retry/src/exec/deadline_wbtest.mbt","modules/nop-retry/src/policy/input.mbt","modules/nop-tcc/README.mbt.md","modules/nop-tcc/src/exec/cancel.mbt","modules/nop-tcc/src/exec/cancel_wbtest.mbt","modules/nop-task/README.mbt.md","modules/nop-task/src/exec/fork.mbt","modules/nop-task/src/exec/fork_wbtest.mbt"]

## Independence Record

- Plan author: lead · Plan review: neng4-plan-reviewer · Executor: neng4-executor · 复审: neng4-reverifier · Closure audit: neng4-closure-auditor（互异、冷启动；与 neng3/ndsl5/nmod2/nmod1/norm3/ndsl3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-8400-wi3-engine-task-compat-plan-1-a3f90c12 to neng4-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-8400-wi3-engine-task-compat-plan-1-a3f90c12
  （冷启动独立评审者亲写封闭裁决 (a)-(f) 入计划（见 Current Baseline 下 Closed Adjudication 节）：(a) 上游逐文件实名锚钉定——step 17 文件族/TaskStepReturn+ITaskStepRuntime 三通道真实词汇对账（上游无 Channel 类，纠正虚构风险）/DefaultTaskStateStore+TestTaskStateFencingR409 fencing/CronTrigger+AnchorRepeatTrigger+CalendarBuilder/NopRetryPolicyInputBean/TccStatus.java 0–15 全 16 值亲测；(b) DELIVERED 122 测试块逐 module 实测（task 34/job 13/batch 35/retry 13/tcc 27）不重做，16 态与派生谓词行级锚已交付；(c) DELTA 收敛为 4 条有界切片，residue 显式 defer 至宿主边界与 WI10/WI12；(d) suite.json 实测 0 个引擎面 case → module wbtest Driver-direct 形，不触 manifest；(e) 排除面确认；(f) 单一 work item 两相。pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 祖先复验 true。）

## Execution

- Executor: neng4-executor
- 2026-12-29（Phase 1，冷启动独立执行者；闭裁决 4 有界切片逐条落位，DELIVERED 122 块零重做，证据 = module wbtest Driver-direct 形、suite manifest 零触碰）：
  - **切片 1 nop-task fork/fork-n/parallel + 包装面**：`src/exec/fork.mbt` 新文件（INV-F1~F7，上游 cite 落包头注 @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`：AbstractForkTaskStep/ForkTaskStep/ForkNTaskStep/ParallelTaskStep/Timeout|RateLimit|Throttle|TryTaskStepWrapper + AsyncJoinType 四值闭集）——fork/parallel 聚合核心（join anySuccess/anyFailure/allComplete/allSuccess；挂起传播；提前返回未完成分支补取消占位 plan 349 Phase 5；fork 键 1..n / parallel 键 stepName）、forkN count 运行期上界守卫（CFG_TASK_STEP_MAX_FORK_COUNT 默认 1000，count<=0 空 fork no-op）、超时（deadline 探测闭包 + BrRunning→ECancelled，TIMEOUT=EXPIRED 别名不另立态）/限流（keyExpr 空回退 stepPath，ERateExceeded）/节流（先获取后检测 + held 键集重入硬失败 + errdefer 全路径成对归还 W-04/W-06）/try（取消不被 catch 吞 + finally 全路径携原始错误）四包装；真实调度/时钟/限流器/信号量 = 注入闭包（闭裁决 (d)）。证据 `fork_wbtest.mbt` 12 块。
  - **切片 2 nop-tcc cancel 失败转移 + 幂等守卫**：`src/exec/cancel.mbt` 新文件（INV-C10，TccRunner.cancelAllAsync/aggregateCancelBranchStatus/TccTransaction.doCancelAsync/endAsync + 五核心上游测试语义）——`cancel_repeat_decision` 16 态 + null 全闭集决策表（ReDrive 七态含 CANCEL_FAILED/TIMEOUT_FAILED/BEFORE_TIMEOUT 重驱动；BIZ_CANCEL_FAILED NoBizRetry 终态不可重驱；NoOpDone 含已补偿幂等跳过 + confirm 侧活跃 + null 脏态）、`recover_cancel` cancel 失败族恢复重驱动闭集入口（闭集外相位守卫拒绝）、`cancel_all_idempotent` 按决策表幂等驱动（跳过分支零状态写、逐分支隔离）；复用已交付 begin/finish_cancel + aggregate（INV-E4/E5/E6）零重做。证据 `cancel_wbtest.mbt` 9 块（含事务级 end_async 二次调用 NoOp 幂等 + CANCEL_FAILED 强制 cancel 恢复链）。
  - **切片 3 nop-job/nop-batch/nop-retry**：`src/cron/anchor.mbt` 新文件（INV-J2 AnchorRepeatTrigger 投影：构造期 Guard every<1/unit/ISO 日期、matchesAnchor day 整日差 mod / week floor(diff/7) mod、anchor_next MAX_SCAN=36600 → -1 终止约定；内层触发器 = 注入闭包，时刻 = epoch 秒口径）+ `anchor_wbtest.mbt` 6 块（含 RP-04 day/week 判别向量）；`src/chk/resume_wbtest.mbt` 4 块断言补强（失败 chunk at-least-once 重放计数累计、resume 闸三拒绝 + 旁路、无行 fail-loud + worker 换乘、should_rebuild_output 严格 >0 边界）；`src/policy/input.mbt` 新文件（INV-R6 NopRetryPolicyInputBean PROP 梯闭集投影 RetryPolicyInput + policy_from_input None→缺省 / backoff 码闭集 1/2 非法 EBadConfig）+ `src/exec/deadline_wbtest.mbt` 5 块 deadline 集成（未耗尽前越限 DeadlineExceeded 携末错、deadline=0 缺省关闭、耗尽先于 deadline、bean 驱动即时相内触发）——WI2 nop-wf backoff 公式零重交（闭裁决 (a) 对账）。
  - **切片 4 residue defer**：nop-job coordinator/worker 分布式面、nop-retry service/dao 宿主持久化、nop-tcc interceptor/integration 宿主面、rate-limit/延迟宿主面 → 记入 Deferred But Adjudicated（carrier = 本 roadmap WI10/WI12），零交付。
  - 发布要件：五 module README additive 增补行；`moon info` 五 module 再生（mbti = gitignore 生成物，tracked 零 diff）。Nop 侧零触碰、suite manifest 零触碰、未 commit。


- 2026-12-29：复审 pass #reverify-neng4-reverifier-1-3f4883eb（neng4-reverifier 冷启动独立，零编辑）：闭裁决 4 切片逐项上游源对账 pass（fork join 四值闭集 anySuccess/anyFailure/allComplete/allSuccess+forkN 1000 上界 1001→EMaxForkCount+未完成分支占位补取消+suspend 传播+parallel keys=stepName/fork keys 1..n；wrapper timeout ECancelled（TIMEOUT=EXPIRED 别名非新态）/rate-limit keyExpr→stepPath 回退/throttle 先取后查重入硬失败+errdefer 配对释放/try ECancelled 重抛不吞+finally 全路径；TCC cancel_repeat_decision 16 态+null 决策表 1:1 对 TccStatus.java（ReDrive 7 态含 TIMEOUT_FAILED、NoBizRetry=BIZ_CANCEL_FAILED 终态、NoOpDone 幂等集）+recover_cancel 闭集+cancel_all_idempotent 跳过支零写；AnchorRepeatTrigger day diff%every/week floor(diff/7)%every 与上游逐位一致+MAX_SCAN=36600→-1；batch resume 4 块+deadline 先于耗尽序+WI2 backoff 零重交实证）；DELIVERED 122 块零重做（5 模块 diff 恰=9 新文件+5 README 行）；偏差披露（fmt workspace 绿为 ndsl5 终态后观测；计数取 +45 形 ndsl5 终态在盘）；门禁独立复跑（moon clean 后）全 exit 0（check 673 tasks/check-all 1348/fmt/test-all RAW 2177/2138=2134+4/2140/2182=2180+2/member×5/info×5/age-docs 三检/receipt-format 4 plans/plan-status pending-reverify/counts/log-order）；snapshot payload=3f4883ebd1ccd5cc288a8588ea79a8ae15e5dc95a531de837ad51b92b142a3e4 base=3b25b3b——对执行者 1d4e463b 漂移=并行 ndsl5 于共享 docs/logs 在执行者快照后插入其节，非 WI3 内容变更，fixed-point 由收口时刻快照裁定
## Closure
- dispatch audit #audit-neng4-closure-auditor-1-116aa126 to neng4-closure-auditor
- accepted #audit-neng4-closure-auditor-1-116aa126: 2026-12-29 WI3 任务/调度/批处理/重试/TCC 外部兼容 冷启动独立收口审计 pass（neng4-closure-auditor 冷启动零编辑，五方互异，HEAD 08d307d≥3b25b3b）：snapshot 16 声明路径逐位复现 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb base=3b25b3b（与 coordinator 快照 bit-identical；1d4e463b/3f4883eb 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（fork join 四值闭集+early-return 占位补取消+forkN 上界 1000 对 ForkNTaskStep.java:49-55；timeout ECancelled TIMEOUT=EXPIRED 别名；throttle 先取后查重入硬失败+errdefer 全路径配对 fork.mbt:320-326+try ECancelled 重抛不吞 :359；TCC cancel_repeat_decision 16 态+null 逐 1:1 对 TccStatus.java 0-15+ReDrive 7 态+BizCancelFailed 终态+NoOpDone 幂等；AnchorRepeatTrigger day diff%every/week (diff/7)%every 对上游 :59-68 逐位+MAX_SCAN=36600；deadline 先于耗尽序在案；nop-wf 零 diff=WI2 backoff 零重交实证；DELIVERED 122=34+13+35+13+27 零重做）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-neng4-reverifier-1-3f4883eb 含漂移归因、Draft pair a3f90c12 canonical、Executor 行、Independence 五方+21 前缀互异、log WI3 节、plan-check exit 0、receipt-format 4 plans 0 malformed、age-docs 三检）；复跑 moon check --deny-warn/scoped fmt 零 diff/成员 js nop-tcc+nop-task 各 2140/2140 exit 0；F2 披露：neng4 WI3 日志节已随 ndsl5 交付 34c7eef 共享日志扫入落盘（登记于本行，剩余未提交恰=其余 15 声明路径）。roadmap WI3 勾选 post-commit（payload 外）。 payload=116aa126a93c6cb12f057fcc667fb3aeeeb86c8749f1ac4059d24e278d5688cb ownership=whole-files



## Deferred But Adjudicated

（真实调度/时钟/存储 → 宿主注入；其它 surface driver → 各自 WI）

- nop-job coordinator/worker 分布式调度面（选主/分片派发/worker 心跳）→ 宿主；deep-audit carrier = 本 roadmap WI10。
- nop-retry service/dao 宿主持久化账本（recordStore/dead-letter/scanner 调度）→ 宿主；carrier = 本 roadmap WI10/WI12。
- nop-tcc interceptor/integration 宿主面（IContext 属性域传播、spring/bytes 集成）→ 宿主；carrier = 本 roadmap WI12。
- rate-limit/延迟宿主面（真实 IRateLimiter/ISemaphore/scheduled executor）→ 宿主注入闭包已承载语义投影，真实并发设施 = 宿主。
