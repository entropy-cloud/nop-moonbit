---
status: active
mission: nop-engine-compat
work-item: WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-7600-wi4-engine-stream-compat-plan 流处理与 CEP 外部兼容（模型求值契约扩展）

> Source: `docs/roadmaps/nop-engine-compat-roadmap.md` WI4；Owner: `docs/moonbit-guide/05-nop-platform/stream-engine.md`
> Related: deps nop-engines-formats WI15 ✓ + parity-acceptance WI1 ✓；Deliverable：stream 兼容证据 + 宿主边界声明。评审须逐文件锚上游 nop-stream 语义并对账已交付 `modules/nop-stream/`（41 测试，含 sortutil contract-order 面）。

## Current Baseline

- moon.work 62 members；runner adapter ✓；engine WI1/WI2 先例形（契约扩展+宿主注入+降级登记）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-stream 源。
- 已交付 `modules/nop-stream/`（41 测试）——评审者对账既有面 vs 增量（避免重复交付）。

### Closed Adjudication（冷启动评审者锚定 upstream pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已复验 `merge-base --is-ancestor`=true）

- **(a) 逐文件语义锚**（upstream `nop-stream/` @ pin，READ-ONLY）：
  - 内置 stream 模型/stream XML 加载：`nop-stream-core/src/main/java/io/nop/stream/core/model/StreamModel.java`、`model/graph/GraphIR.java`、`model/graph/GraphIRBuilder.java`（声明树→GraphIR 归一化通路，与程序化通路互钉）、`model/GraphIRContracts.java`、`model/StreamRequirementValidator.java`。
  - GraphIR/normalize/canonical JSON/指纹：`model/graph/GraphIRFingerprint.java`、`model/StreamModelFingerprint.java`、`model/graph/StructuralParamClassification.java`、`model/GraphIRRuntimeFace.java`。
  - 窗口/聚合算子：`core/operators/windowing/WindowOperator.java`、`WindowOperatorBuilder.java`、`OverWindowOperator.java`、`windowing/WindowingStrategy.java`、`windowing/assigners/MergingWindowAssigner.java`（session/merging）、`windowing/triggers/`。
  - CEP pattern/NFA/SharedBuffer：`nop-stream-cep/.../pattern/Pattern.java`、`Quantifier.java`、`pattern/conditions/IterativeCondition.java`；`nfa/NFA.java`、`ComputationState.java`、`DeweyNumber.java`、`compiler/`、`aftermatch/`；`nfa/sharedbuffer/{SharedBuffer,SharedBufferAccessor,SharedBufferNode,SharedBufferEdge,EventId,NodeId,Lockable}.java`。
  - 状态与计时器：`model/graph/{GraphStateDecl,GraphStateScope}.java`；`core/operators/{InternalTimerService,HeapInternalTimerService,TimerServiceManager,InternalTimer}.java`、`core/time/TimerService.java`（契约面；执行循环=宿主）。
  - checkpoint/恢复边界：`core/checkpoint/SuspendDataPolicy.java:26-51`（`SKIP_GAP` 仅 `CollectionReplayableSource` 支持 seek，其余源无效果）、`operators/SourceHeadOperator.java:14`、`checkpoint/`（barrier/epoch/storage —— 存储=宿主）。
  - 流 SQL：`nop-stream-sql/src/main/java/io/nop/stream/sql/parse/EqlExprSupport.java`、`compile/StreamSqlCompiler.java`、`eval/StreamSqlAggregations.java`（解析/展开/聚合前端契约）。
  - 连接器宿主边界：`nop-stream-connector-kafka/src/main/java/io/nop/stream/connector/kafka/{KafkaSourceFunction,KafkaTwoPhaseCommitSink}.java` 等全部 connector 族（宿主 I/O，不移植）。
- **(b) DELIVERED vs DELTA 精确对账**（已实测 `grep -c "^test "`：model 12 + normalize 12 + cep 10 + op 7 = 41 测试块，与声明一致，**不重做**）：
  - DELIVERED：GraphIR 数据模型/canonical JSON/sha256/指纹（`src/model/{graphir,jv,sha256,fingerprint}.mbt`）、contracts/validate/classification/builder（`src/model/{contracts,classification,builder,runtimeface}.mbt`）、**sortutil contract-order 面**（`src/model/sortutil.mbt` 自带确定性排序契约，测试 "hash face: node lists sort by id"）；normalize N1–N6（含 N3 `sql`/`sqlTransform` 目前=EUnsupported typed reject）；CEP quantifier/条件代数/DeweyNumber/NFA 单步/notNext/skip 策略/compiler（`src/cep/*.mbt`）；窗口仅区间语义 TimeWindow/GlobalWindow + 8 算子面（`src/op/op.mbt`）；CEP×RocksDB 限制已在 `src/cep/moon.pkg:7`、`src/cep/nfa.mbt:210` 注释级登记。
  - DELTA（纯增量，本 WI 交付）：① 流 SQL 前端契约投影（把 N3 的 typed reject 升级为 parse/expand 契约面）；② session/merging 窗口语义（对齐 `MergingWindowAssigner.java`）与 windowing strategy/trigger 契约投影；③ SharedBuffer 显式投影面（EventId/NodeId/Lockable/accessor 语义，现仅有 NFA 层）；④ 状态声明+计时器契约投影补齐；⑤ checkpoint/恢复边界登记（`SKIP_GAP` 限制**尚未**在交付代码登记）；⑥ connector 宿主边界声明；⑦ 证据测试族 + README/INV。
- **(c) 能力边界 fail-closed 登记**：上游 CEP×RocksDB 不可用声明于 `sharedbuffer/SharedBuffer.java:50,167-171`（node/edge 结构 Java-serialize 内嵌、非 JSON 可序列化 → 仅 Memory 后端）；SKIP_GAP 限制声明于 `SuspendDataPolicy.java:26-51`。移植侧须把两处从注释级升级为**测试可见的 fail-closed 登记**（typed reject / registered-limitation 断言），与 owner doc §6 四条边界（CEP×RocksDB、MemoryBudget record-only、SKIP_GAP、`bufferedEvents` restore 后清零）对齐；`SKIP_GAP` 为本 WI 新登记项。
- **(d) 证据形**：module 契约测试（wbtest）+ 全树 RAW 尾行 + 宿主边界声明写入 owner doc/module README；不触碰 nop-compat suite manifest（engine 面无 suite driver，同 WI1/WI2 裁决）。
- **(e) 排除面**：连接器/真实流管道、checkpoint 持久化存储、runtime 线程/背压/taskmanager（宿主）；其它 surface driver 各归其 WI；UI。
- **(f) 工作量裁决**：单一 work item 不拆分：增量集中于 `modules/nop-stream/` 一模块 + owner doc 状态同步，Phase 1–2 两相就序，与 WI2 同量级。

## Goals

- 扩展 `modules/nop-stream/`（不新建 module）：
  - 内置 stream 模型/stream XML/流 SQL 加载求值契约投影；GraphIR/算子/normalize/canonical JSON 与指纹。
  - 窗口/聚合算子语义；CEP 模式/NFA/SharedBuffer 投影；状态与计时器。
  - checkpoint/恢复边界（含 owner doc 能力边界：**CEP×RocksDB 不可用、`SKIP_GAP` 限制**——fail-closed 显式登记）；连接器宿主边界（降级声明对齐）。
  - 证据：stream/CEP 语义契约测试族。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- 连接器/真实流管道（宿主）；checkpoint 持久化存储（宿主）；其它 surface driver；UI。

## Task Route

- Type: `implementation`（扩展既有 module：stream/CEP 求值契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-stream && moon test --target all` |
| `moon-info` | `cd modules/nop-stream && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-29-7600-wi4-engine-stream-compat-plan.md` |

## Phase 1 — 求值契约 + 证据 + 全树验证

Targets: `modules/nop-stream/**`, owner doc 状态同步, 本计划

- [x] Add: 求值契约投影（窗口/CEP NFA/状态计时器/流 SQL 声明面/SharedBuffer 显式投影）+ 能力边界 fail-closed 登记（CEP×RocksDB 测试可见断言 + SKIP_GAP 新登记）+ 证据测试族 23 块 + README/INV/owner doc/module map 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行 wasm 2083/2083 · wasm-gc 2040=2036+4 · js 2046/2046 · native 2086=2084+2，对基线 2049/2006=2002+4/2012/2052=2050+2 全树均匀 +34=本执行者 23+并行 model-inventory 执行者 11）；`node tools/check-test-counts.mjs 2083,2044,2046,2088` exit 0；`moon-check/moon-check-all/moon-fmt/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 求值契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 执行者日志一节已落（`docs/logs/2026/12-29.md` WI4 节）；独立复审（对照上游语义逐项+门禁复跑）→ 复审回执归 neng3-reverifier（不自签）。
- [x] Proof: `plan-check` exit 0（pending-reverify 预期）；`check-log-order` exit 0。

Exit Criteria:

- [x] 复审 pending（回执归 neng3-reverifier）；全树门禁不回退（本轮实跑 exit 0）；`plan-check` exit 0。

## Verification

- pass moon-check exec-neng3-1-1 exit=0 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985
- pass moon-check-all exec-neng3-1-2 exit=0 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985
- pass moon-fmt exec-neng3-1-3 exit=0 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985
- pass moon-test-all exec-neng3-1-4 exit=0 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985
- pass moon-test-member exec-neng3-1-5 exit=0 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985
- pass moon-info exec-neng3-1-6 exit=0 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985
- pass age-docs exec-neng3-1-7 exit=0 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985
- pass plan-check exec-neng3-1-8 exit=0 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985

- payload aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985 base=657845894dbb1bc840ca01cc588a9808574689d0 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/stream-engine.md","docs/plans/nop-engine-compat/2026-12-29-7600-wi4-engine-stream-compat-plan.md","modules/nop-stream/README.mbt.md","modules/nop-stream/moon.mod","modules/nop-stream/src/cep/cep_wbtest.mbt","modules/nop-stream/src/cep/pattern.mbt","modules/nop-stream/src/cep/sharedbuffer.mbt","modules/nop-stream/src/cep/sharedbuffer_wbtest.mbt","modules/nop-stream/src/streamsql/moon.pkg","modules/nop-stream/src/streamsql/streamsql.mbt","modules/nop-stream/src/streamsql/streamsql_wbtest.mbt","modules/nop-stream/src/timers/moon.pkg","modules/nop-stream/src/timers/timers.mbt","modules/nop-stream/src/timers/timers_wbtest.mbt","modules/nop-stream/src/windowing/moon.pkg","modules/nop-stream/src/windowing/windowing.mbt","modules/nop-stream/src/windowing/windowing_wbtest.mbt"]

## Independence Record

- Plan author: lead · Plan review: neng3-plan-reviewer · Executor: neng3-executor · 复审: neng3-reverifier · Closure audit: neng3-closure-auditor（互异、冷启动；与 neng2/norm2/ndsl3/ndb3/norm1/nsr1/npar3/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-7600-wi4-engine-stream-compat-plan-1-c4a19e07 to neng3-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-7600-wi4-engine-stream-compat-plan-1-c4a19e07
  （冷启动独立评审者亲写封闭裁决 (a)-(f) 入计划（见 Current Baseline 下 Closed Adjudication 节）：(a) 上游逐文件锚钉定 @pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（祖先复验 `merge-base --is-ancestor`=true）——GraphIRBuilder.java/GraphIRFingerprint.java/WindowOperator.java/MergingWindowAssigner.java/NFA.java/sharedbuffer/*/{GraphStateDecl,GraphStateScope,InternalTimerService,HeapInternalTimerService}.java/SuspendDataPolicy.java:26-51/EqlExprSupport.java+StreamSqlCompiler.java/KafkaSourceFunction.java；(b) DELIVERED 41 测试块实测（model 12+normalize 12+cep 10+op 7，含 sortutil contract-order 面 `src/model/sortutil.mbt`）不重做，DELTA=流 SQL 前端契约（N3 reject 升级）+session/merging 窗口+SharedBuffer 显式投影+计时器契约+SKIP_GAP 登记+connector 宿主声明+证据族；(c) 能力边界 fail-closed：CEP×RocksDB（SharedBuffer.java:50,167-171 非 JSON 可序列化）注释级→测试可见登记，SKIP_GAP（SuspendDataPolicy.java:26-51 仅 CollectionReplayableSource）新登记；(d) 证据形=module wbtest+宿主边界声明，不触 suite manifest；(e) 排除面确认（connector/pipeline/checkpoint 存储/runtime 背压=宿主）；(f) 单一 work item 两相。keys/Non-Goals/Independence（neng3-* 五方互异，与 neng2/norm2/ndsl3/ndb3/norm1/nsr1/npar3/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）/probe pin/Verification placement note（执行者 pass 行置 ## Verification 内）均就序。）

## Execution

- Executor: neng3-executor
- 2026-12-29（neng3-executor，冷启动独立执行者）：按 Closed Adjudication DELTA 七项交付于既有 `modules/nop-stream`（41 测试基线零重做；DELIVERED 面 model/normalize/cep/op 四包零触碰——唯一例外 `src/cep/pattern.mbt` additive 两个 CepError 变体 ELockOverRelease/ECepRocksdbUnavailable，既有变体零改动）：① `src/streamsql/`（新增包）流 SQL 前端声明面——表达式 parse 子集 RD 解析器（EqlExprSupport.parseExpr 投影：空白输入 None；字面/列引/算术/比较/逻辑/NOT/IS NULL/聚合调用 count(*)、count(distinct x)）+ 聚合目录 resolve/builtin_ids（sum/count/avg/min/max/maxBy/distinct；unknown id → None 调用方 fail-fast）+ managed type 闭集校验 + 语句 parse/compile 投影（TUMBLE → WindowAgg(sql-row-agg)；GROUP BY 无 TUMBLE → ContinuousReduce 末值赢 D1；全局聚合/GROUP BY 无聚合/SELECT */SELECT DISTINCT/WITH/UNION/ORDER BY/LIMIT/JOIN/HAVING 无 GROUP BY/空 sinkBean 一律 typed reject；EqlASTParser/StreamSqlCompiler/StreamSqlAggregations @pin 逐文件锚定）；② `src/windowing/`（新增包，additive import `entropy-cloud/nop-stream/op`）窗口契约投影——WindowingStrategy 守卫矩阵（allowedLateness/maxDelay ≥0）+ AccumulationMode + TriggerResult/TriggerContract 声明面 + SessionWindows（gap>0 守卫、Long.MIN 时间戳/溢出 typed fail、默认触发器契约）+ merge_session_windows（TimeWindow.mergeWindows 排序-求交-cover 分组，toBeMerged/mergeResult 回调形；包内插入排序沿用 sortutil 误排序规避先例；WindowingStrategy.java/MergingWindowAssigner.java/EventTimeSessionWindows.java/TimeWindow.java 锚定）；③ `src/cep/sharedbuffer.mbt`（新增文件）SharedBuffer 显式投影——Lockable 引用计数（release over-release typed fail 计数回零守卫/release_or_detach 零计数 detach）+ SharedBufferNode 边链（Lockable 包装 ref 0）+ SharedBufferEntry（register_event 单调 id/put/lockNode/release_node/事件锁注册表）+ SharedBufferAccessor 双访问制（null scope=legacy close 冲刷 / keyed scope=write-through no-op）+ `check_cep_state_backend` CEP×RocksDB **测试可见 fail-closed 断言**（"memory" 通过，其余 ECepRocksdbUnavailable，锚 SharedBuffer.java:50,167-171）（Lockable.java/SharedBufferNode.java/SharedBufferAccessor.java/SharedBuffer.java 锚定）；④ `src/timers/`（新增包）计时器契约——InternalTimer（timestamp 优先序 TIMER_COMPARATOR 面）+ HeapInternalTimerService 纯注册表（processing/event-time 四 register/delete + advanceWatermark 触发到期且水位不回退 + fireProcessingTimeTimers + hasProcessingTimeTimersDue）+ TimerServiceManager 注册序扇出（执行循环/调度线程=宿主）+ **SuspendDataPolicy SKIP_GAP 新登记**：resolve_suspend_seek（REPLAY_GAP 默认重放/SkipGap 仅 CollectionReplayableSource SeekToLatest/其余 ReplayableSource ESkipGapUnsupportedSource typed 启动期拒绝/非可重放源 NoEffect，锚 SuspendDataPolicy.java:26-51）（InternalTimerService.java/HeapInternalTimerService.java/TimerServiceManager.java/InternalTimer.java 锚定）；⑤ 证据测试族 23 块（cep +5、windowing +4、timers +6、streamsql +8，全 assert_eq/typed 错误消息面黑盒钉定）；⑥ connector 宿主边界声明行入 module README 降级表（KafkaSourceFunction/KafkaTwoPhaseCommitSink 等 47 文件全族=宿主 I/O）；⑦ 发布要件：moon.mod description WI4 增量、README 包布局表 +3 行/降级表 +6 行/边界声明行、owner doc `stream-engine.md` 已交付行 + §2 SQL 前端行 + §6 能力边界四条→fail-closed 断言对齐 + module map `nop-stream` 行 WI4 状态。偏差披露：①门禁窗口与并行 model-inventory 执行者（nop-compat/runner 三文件，非本 WI touch surface）共享全树 gate，其文件在途曾短暂阻断 workspace 编译（终态 exit 0 实跑），全树 +34 中 11 块归该执行者；②`check_cep_state_backend`/`resolve_suspend_seek` 为 MoonBit 侧测试可见登记面（宿主侧真实 RocksDB/SUSPEND 行为不在 scope，闭裁决 (e)）；③Phase 2 复审未自签——归 neng3-reverifier；④`check-test-counts` 以 2083,2044,2046,2088（含 unsupported 的全树 total 口径）exit 0。未 commit（交付归 coordinator）。payload = commit-plan --snapshot 固定点（自引用归一化构造性不动点）。


- 2026-12-29：复审 pass #reverify-neng3-reverifier-1-62513165（neng3-reverifier 冷启动独立，零编辑）：裁决 (a)-(f) 逐项亲验（pin 祖先复验/SharedBuffer.java:50,167-171 Java-serialize 值图/SuspendDataPolicy:26-51 SKIP_GAP 仅 CollectionReplayableSource/TimeWindow.mergeWindows 排序-求交-cover 逐读对账）；DELIVERED 41 块零重做（model/op/normalize 零触碰；pattern.mbt 纯 additive 两 CepError 变体=偏差 (b) 成立）；fail-closed 测试可见（check_cep_state_backend 仅 memory；resolve_suspend_seek SKIP_GAP 非 CollectionReplayableSource→ESkipGapUnsupportedSource）；substance 抽查 pass（merge_session_windows 三窗 cover 向量/StreamSqlCompiler fail-fast 矩阵/SharedBufferAccessor null-scope 冲刷 vs keyed no-op/advanceWatermark 只升不降）；check-test-counts 口径亲读源码=Total 含 unsupported，执行者 2083,2044,2046,2088 恰为工具期望口径；门禁复跑 exit 0（2083/2044=2040+4/2046/2086=2084+2 与声明一致、成员级、moon info 零 tracked diff、counts/log-order）；snapshot 复算 payload=62513165c600c1a26cec7e46aa4c3d245383a3dba662d05313007861c8252e31 base=657845894dbb1bc840ca01cc588a9808574689d0——对执行者 4bb5a809 漂移=共享 docs/logs 被 nmod1 并发 prepend 已归因，fixed-point 由收口时刻快照裁定
## Closure
- dispatch audit #audit-neng3-closure-auditor-1-aa447688 to neng3-closure-auditor
- accepted #audit-neng3-closure-auditor-1-aa447688: 2026-12-29 WI4 流处理与 CEP 外部兼容 冷启动独立收口审计 pass（neng3-closure-auditor 冷启动零编辑，五方互异，HEAD 6578458）：snapshot 19 声明路径逐位复现 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985 base=6578458（与 coordinator 快照 bit-identical；4bb5a809/62513165 为执行/复审时点历史值——漂移链=coordinator Phase-2 勾选+回执追加+nmod1 并发 shared-docs prepend 在案，lesson-10 renewal）；实质抽检全 pass（streamsql typed fail-fast 矩阵 EUnsupportedConstruct/EParseError+unknown-agg→None；merge_session_windows=TimeWindow 排序-求交-cover；SharedBufferAccessor close legacy-flush vs keyed no-op；advance_watermark 只升不降；memory-only+SKIP_GAP 双 fail-closed 测试可见；pattern.mbt additive-only 2 CepError 变体）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-neng3-reverifier-1-62513165 含漂移归因、Draft Review canonical c4a19e07、Executor 行、Independence 五方、log WI4 节、plan-status exit 0、receipt-format 3 plans 0 malformed）；复跑 moon check --deny-warn/scoped fmt/age-docs 三检 exit 0、nop-stream js 2046/2046（含 +23）。roadmap WI4 勾选 post-commit（payload 外）。 payload=aa4476885029725d4caedc632b5f87e98bebb478ef9e38ae79cf9f4e1b4f5985 ownership=whole-files



## Deferred But Adjudicated

（连接器/真实流管道 → 宿主；checkpoint 持久化 → 宿主；CEP×RocksDB 与 SKIP_GAP → 能力边界 fail-closed；其它 surface driver → 各自 WI）
