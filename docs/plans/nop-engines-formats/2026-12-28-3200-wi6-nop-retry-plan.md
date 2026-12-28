---
status: active
mission: nop-engines-formats
work-item: WI6
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-3200-wi6-nop-retry-plan nop-retry module（重试策略/退避算法——纯逻辑面）

> Source: `docs/roadmaps/nop-engines-formats-roadmap.md` WI6；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5（deps nop-core）；Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`（nop-retry=重试策略/退避算法可移植）
> Related: deps nop-first-batch WI4（nop-core ✓）；moon.work 第 46 member

## Current Baseline

- moon.work 45 members；nop-rule/wf/task/job/batch（WI1-5）交付。
- 上游只读探针锚（path@commit，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD 祖先，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-retry/`（执行者探明文件计数与 core 面：重试策略模型/退避计算/异常分类——逐文件引用）。

## Goals

- 新 module `modules/nop-retry/`（moon.mod §4.4，import 按裁决），子包划分（初版——评审后定稿）：
  - `src/policy/`：重试策略模型（固定/指数退避/抖动/上限/重试条件分类）+ next-delay 纯计算。
  - `src/exec/`：重试执行投影（注入 action 闭包/clock；attempt 循环/异常分类判定/结果面）。
- 发布要件：INV ×2、README ×2 + module README（保真/降级表：真实睡眠=宿主 clock 注入；指标/事件=宿主；断路器=宿主或后续）、`moon info` mbti；moon.work 第 46 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- 真实睡眠/线程（宿主 clock）；指标/事件总线（宿主）；断路器（宿主或后续）；持久化（宿主）。

## Task Route

- Type: `implementation`（新 module：重试策略纯逻辑）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-retry && moon test --target all` |
| `moon-info` | `cd modules/nop-retry && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engines-formats/2026-12-28-3200-wi6-nop-retry-plan.md` |

## Phase 1 — policy/exec 包 + 全树验证

Targets: `modules/nop-retry/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 46 member + 策略模型/next-delay + 执行投影（注入 action/clock） + 错误面 + README/INV + mbti + 测试（退避向量、分类判定、attempt 循环、错误路径）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 两包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游策略语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-nef6-1-1 exit=0 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5
- pass moon-check-all exec-nef6-1-2 exit=0 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5
- pass moon-fmt exec-nef6-1-3 exit=0 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5
- pass moon-test-all exec-nef6-1-4 exit=0 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5
- pass moon-test-member exec-nef6-1-5 exit=0 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5
- pass moon-info exec-nef6-1-6 exit=0 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5
- pass age-docs exec-nef6-1-7 exit=0 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5
- pass plan-check exec-nef6-1-8 exit=0 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5
- payload d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5 base=6a62b22186da038630f97523f1a2fead4ed4df80 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-engines-formats/2026-12-28-3200-wi6-nop-retry-plan.md","modules/nop-retry/README.mbt.md","modules/nop-retry/moon.mod","modules/nop-retry/src/exec/README.mbt.md","modules/nop-retry/src/exec/exec.mbt","modules/nop-retry/src/exec/exec_wbtest.mbt","modules/nop-retry/src/exec/moon.pkg","modules/nop-retry/src/policy/README.mbt.md","modules/nop-retry/src/policy/moon.pkg","modules/nop-retry/src/policy/policy.mbt","modules/nop-retry/src/policy/policy_wbtest.mbt","moon.work"]


RAW tails（全树，实跑）：wasm `Total tests: 1474, passed: 1474, failed: 0.` / wasm-gc `Total tests: 1435, passed: 1431, failed: 0, unsupported: 4.` / js `Total tests: 1437, passed: 1437, failed: 0.` / native `Total tests: 1479, passed: 1477, failed: 0, unsupported: 2.`（基线 1461/1422=1418+4/1424/1466=1464+2 零回退，各后端 +13）。成员级 `cd modules/nop-retry && moon test --target all` 四后端全绿（同一计数面）。包级：policy 7 / exec 6 = 13 新增（各后端一致）。`node tools/check-test-counts.mjs 1474,1435,1437,1479` exit 0。`moon info` 两包 mbti 生成、二次运行无 diff。`check-log-order` exit 0。

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

## Closed Adjudication

（评审者亲写封闭裁决 (a)-(f) 入本节（WI1-WI5 先例形）。实测：pin `5b0e96c` 为上游 HEAD `5b0e96ca` 祖先（HEAD 即本 pin）；nop-retry=9 子模块含 java **72 java**（api 19/engine 26/dao 14/service 9/web 2/app 1/codegen 1；deploy/model/meta/target=0）。上游 nop-retry 是**持久化账本式异步重试引擎**（CompletableFuture + scanner/store/dao/dead-letter），非纯退避库——可移植面仅为策略模型 + next-delay 纯计算 + attempt 循环投影。）

- **(a) 策略模型闭面**：落点 `nop-retry-dao/.../entity/_gen/_NopRetryPolicy.java`（PROP 梯）+ `entity/NopRetryPolicy.java`（默认值）。策略字段闭集：`immediateRetryCount`、`immediateRetryIntervalMs`、`maxRetryCount`、`backoffStrategy`、`initialIntervalMs`、`maxIntervalMs`、`jitterRatio`、`deadlineTimeoutMs`、`blockStrategy`（+callback*/ownerId/description/version=管理面，不移植）。常量梯 `nop-retry-dao/.../_NopRetryDaoConstants.java`：`BACKOFF_STRATEGY_FIXED_INTERVAL=1`、`BACKOFF_STRATEGY_EXPONENTIAL_BACKOFF=2`（默认，`NopRetryPolicy.getBackoffStrategyOrDefault` :27）。**无 multiplier 字段**——指数步长硬编码移位；无独立 retry-condition 谓词字段。
- **(b) backoff 计算语义（逐行）**：`RetryEngineImpl.calculateNextTriggerTime`（:988-1007）：`interval = initialIntervalMs`（fixed）或 `initialIntervalMs * (1L << min(retryCount-1, 10))`（exponential，retryCount≥1，封顶 2^10）；`interval = min(interval, maxIntervalMs)`；`jitterRatio > 0` 时 `jitterFactor = 1 + (Math.random()*2 - 1) * jitterRatio`（均匀 ±ratio），`interval = (long)(interval * jitterFactor)`；返回 `recordStore.getCurrentTime() + interval`。MoonBit 投影：`src/policy/next_delay` 纯函数（retryCount/策略 → delay），随机源与 clock 注入（保真/降级表登记 Math.random→注入 RNG）。
- **(c) 重试条件/异常分类**：**无 retryable-exception 白名单**——`handleExecutionFailure`（:852-871）对任意失败重试：`retryCount+1`；`retryCount >= maxRetryCount`（record 覆盖优先 :858）→ `moveToDeadLetter` + callback(false)；否则 nextTriggerTime=按 (b)、status=PENDING。分类只在账本/结果层：dup-key `NopException`（`ERR_SQL_DUPLICATE_KEY` :348-349）判 insert-race 胜者；`TimeoutException`→attempt FAILED（:768/:785）；`deadlineTimeoutMs>0` 且 elapsed 超限→`ERR_RETRY_DEADLINE_EXCEEDED`（:490-495/:838）；`ERR_RETRY_ATTEMPT_TIMEOUT_INVALID`（:1025）超时值非法。即时重试相：`isImmediateRetryPhase`（:513-521）`immediateRetryCount>0 && retryCount < immediateRetryCount` → 固定 `immediateRetryIntervalMs` 延迟（:588-596/:619-622），越过该相才进 backoff。
- **(d) 执行 helper 语义**：上游为异步账本引擎（`nop-retry-api` 19 java：`IRetryEngine`/`IRetryTask` + crud/bean；`nop-retry-engine` 26 java：scanner 驱动 + `RetryTaskImpl` + 每 attempt 终态化 FAILED+endTime+错误三元组，:761-785）。MoonBit 投影 `src/exec/`：同步 attempt 循环（注入 action 闭包 + clock + RNG）：attempt → 成功返回值；失败按 (c) 判 max/deadline → 继续时按 (a)/(b) 取 delay（经 clock 睡眠投影）→ 耗尽返回终态错误（dead-letter 等价：maxRetryCount 用尽 + 末次错误），attempt 计数/结果面随身。
- **(e) deps vs owner 行——nop-core 不复用（零 pom 消费）**：`grep 'nop-core\|io.nop.core' nop-retry/*/pom.xml` = **零命中**；上游异常面来自 `io.nop.api.core`（NopException/NopRebuildException），非 nop-core；`grep io.nop.retry nop-core` 亦零命中（真实消费方=nop-job-retry-adapter/nop-message-core，不在本 WI 范围）。裁决（WI2/WI3/WI5 (e) 先例）：MoonBit `modules/nop-retry` **纯逻辑零 import**（不依赖 nop-core）；module map §6.5 行 deps `nop-core` 交付时订正为无（registered deviation）。
- **(f) 排除面确认**：dao（14，持久化实体）/service（9）/web（2）/app（1）/codegen（1）/api crud+bean 面 /scanner+store（`RetryScannerImpl`/`RetryRecordStoreImpl`——调度与账本）/dead-letter/callback = **宿主或后续**；移植面 = 策略模型 + next-delay 纯计算 + attempt 循环投影；真实睡眠=clock 注入、随机=Math.random→注入（Non-Goals 一致）。

moon.work 现值 45 members（含 `.`，44 行 modules/）→ 第 46 正确。`## Verification` 直置规则保留（pass/proof 行直接落该节标题下）。

## Independence Record

- Plan author: lead · Plan review: nef6-plan-reviewer · Executor: nef6-executor · 复审: nef6-reverifier · Closure audit: nef6-closure-auditor（互异、冷启动）

## Draft Review Record
- dispatch review #review-20261228-3200-wi6-nop-retry-plan-1-040270bc to nef6-plan-reviewer

### 2026-12-28 冷启动独立评审（nef6-plan-reviewer）——裁决：pass（裁决已钉定）

- 2026-12-28：iteration 1，共识 pass #review-20261228-3200-wi6-nop-retry-plan-1-040270bc
  （评审者亲写封闭裁决 (a)-(f) 入计划 ## Closed Adjudication（WI1-WI5 先例形）。实测：pin `5b0e96ca` 为上游 HEAD 祖先（`git merge-base --is-ancestor` OK）；nop-retry=9 子模块 72 java（api 19/engine 26/dao 14/service 9/web 2/app 1/codegen 1；deploy/model/meta/target=0）。**(a)** 策略闭面=immediateRetryCount/immediateRetryIntervalMs/maxRetryCount/backoffStrategy/initialIntervalMs/maxIntervalMs/jitterRatio/deadlineTimeoutMs/blockStrategy（_gen/_NopRetryPolicy + NopRetryPolicy 默认；常量梯 _NopRetryDaoConstants FIXED_INTERVAL=1/EXPONENTIAL_BACKOFF=2 默认；无 multiplier 字段）；**(b)** backoff=calculateNextTriggerTime（:988-1007）fixed=initial、exponential=initial*2^min(n-1,10)、clamp maxIntervalMs、jitter 均匀 ±ratio、+currentTime；**(c)** 无 retryable 白名单——任意失败重试至 maxRetryCount→dead-letter；deadlineTimeoutMs 总限；即时相固定间隔（:513-521/:588-596）；**(d)** 上游=异步账本引擎（scanner/store/每 attempt 终态化）→MoonBit 同步 attempt 循环投影（action/clock/RNG 注入，结果=值或耗尽+末错）；**(e)** nop-core 零 pom 消费、零反向消费——纯逻辑零 import，module map 行交付时订正（WI2/WI3/WI5 先例，registered deviation）；**(f)** 排除面确认（dao/service/web/app/codegen/api-crud/scanner/store/dead-letter/callback=宿主或后续）。moon.work 45 members→第 46 正确；## Verification 直置注记保留；effort 有界（两包、单阶段交付+收口）。）

## Execution

- Executor: nef6-executor

- 2026-12-28：Phase 1 执行（exec-nef6-1，冷启动独立执行）。闭裁决 (a)-(f) 逐项落地：**(a)** `RetryPolicy` struct 字段闭集 = _NopRetryPolicy PROP 梯（immediate_retry_count/immediate_retry_interval_ms/max_retry_count/backoff_strategy/initial_interval_ms/max_interval_ms/jitter_ratio/deadline_timeout_ms/block_strategy——block_strategy 仅承载字段，callback*/ownerId/description/version 管理面不移植）+ `BackoffStrategy` enum FixedInterval=1/ExponentialBackoff=2（_NopRetryDaoConstants :59,:64 + NopRetryPolicy.getBackoffStrategyOrDefault :26-27 默认）；**无 multiplier 字段**——指数步长硬编码移位；**(b)** `next_delay` 逐行投影 calculateNextTriggerTime :988-1007：fixed=initial、exponential=initial*(1<<min(n-1,10))、clamp min(interval,maxIntervalMs)、jitterRatio>0 → factor=1+(rand01*2-1)*ratio（Math.random→注入 RNG，rand01 仅 jitter 消费）、即时相（:513-521/:588-596 投影）返回固定 immediateRetryIntervalMs；**(c)** 无 retryable-exception 白名单——`exec.run` 对任意失败计数；retryCount>=maxRetryCount → `Exhausted`（dead-letter 等价终态 = max + 末次错误，handleExecutionFailure :852-871 moveToDeadLetter 投影）；deadlineTimeoutMs 总限（:490-495/:838-843 → `DeadlineExceeded` 终态）；**(d)** 上游异步账本引擎 → 同步 attempt 循环投影（注入 action `() -> Result[T,E]` + Clock/Rng pub(open) trait；结果面 `RetryResult[T,E]` Done/Exhausted/DeadlineExceeded）；**(e)** 零 import 纯逻辑（moon.mod 无 import 块，nop-mqtt-codec 零 import 先例；module map §6.5 行 deps 已订正为无，registered deviation）；**(f)** dao/service/web/app/codegen/scanner/store/dead-letter/callback = 宿主或后续（README 降级表载）。测试 13（policy 7：即时相/fixed 向量/指数移位序列 1..1024 封顶/clamp/jitter 边界 0→1-ratio·1→1+ratio·0.5→1.0/deadline 严格 >/错误路径矩阵；exec 6：成功首试零延迟/N 败后成功延迟序列（stub clock 记录）/耗尽终态+末次错误传播/deadline 总限/即时相先于 backoff（首败 retryCount=1<2 即时相、第二败越过——:513-521 实态，初版测试期望 [5,5,100,..] 修正为 [5,100,100,..]）/种子化 jitter 延迟向量）。偏差：①action 取 Result 形（typed raise 闭包错误捕获无法以 E 形回收——WI4/WI24 先例族，README 载）；②deadline_exceeded clamp 分支加 maxIntervalMs>0 守卫（缺省 60000，上游 getOrDefault 同形）；③Phase 2 复审不自签——留 nef6-reverifier。门禁：见 ## Verification pass 行（exec-nef6-1-1..8）；`git status` 仅 moon.work + module map 1 行 + 新增 module/计划/日志——原型/Nop 侧/既有 module 零触碰。未 commit。


- 2026-12-28：复审 pass #reverify-nef6-reverifier-1-266fc94b（nef6-reverifier 冷启动独立，零编辑）：闭裁决 (a)-(f) 逐项亲读上游 :485-622/:830-880/:988-1007 全 pass（字段梯+无 multiplier；backoff 逐行——偏差②即时相修正核验成立：上游每败先 retryCount+1 再判 rc<immediateRetryCount（:513-521/:588-596 实态），irc=1 首败即越相、序列 [immediate,backoff,…]，投影与测试向量一致；无白名单+Exhausted/DeadlineExceeded 终态严格 >；零 import+module map §6.5 行订正实读）；偏差①③④ sound；实质实测（指数序列封顶 2^10/clamp/jitter 边界/耗尽末败不 sleep/deadline 严格）全对；门禁复跑全 exit 0（1474/1435=1431+4/1437/1479=1477+2 零回退、policy 7+exec 6、mbti 无 diff、counts/log-order/receipt-format exit 0）；snapshot payload=266fc94bac1bffb1ffadb695ef60574d38a98afc311ea81856389527bcd86f98 base=6a62b221… 无发散（14 路径=module/3 docs/moon.work/plan；mbti ignored 排除）
## Closure
- dispatch audit #audit-nef6-closure-auditor-1-1f8e2c04 to nef6-closure-auditor
- accepted #audit-nef6-closure-auditor-1-1f8e2c04: 2026-12-28 WI6 nop-retry 冷启动收口审计 pass（nef6-closure-auditor 独立审计零编辑，异于 plan author/reviewer/executor/reverifier，HEAD 6a62b22）。实质抽检全 pass（backoff 投影精确——fixed=initial/exponential shift 封顶 2^10/clamp max>0 守卫/jitter 仅 ratio>0/即时相 fixed；无白名单任意失败计数；Exhausted/DeadlineExceeded 终态严格 >；零 import moon.mod 无 import 块；module map §6.5 行已交付同步「deps 无+registered deviation」）；回执面 pass（8 pass 行语法合规直置 ## Verification L70-77、复审回执 #reverify-nef6-reverifier-1-266fc94b 在案、Independence 五方互异、log WI6 节、plan-status --check exit 0、check-plan-receipt-format 6 plans 0 malformed；注：复审散文回执仍引 lesson-10 移位前 266fc94b 点时值，现树快照复现 07b115a6 无矛盾）；snapshot 复现 payload=d73474ab2aee3e97912aa6410ee66854867d022e6251ed1f776db720cc0bc3e5 base=6a62b221… 位同（coordinator 重锚 proof 行定点）；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、js policy 7/7。roadmap WI6 勾选 post-commit（payload 外）。 ownership=whole-files



## Deferred But Adjudicated

（真实睡眠 → 宿主 clock；指标/事件 → 宿主；断路器 → 宿主或后续；持久化 → 宿主）
