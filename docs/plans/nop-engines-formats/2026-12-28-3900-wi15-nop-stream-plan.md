---
status: active
mission: nop-engines-formats
work-item: WI15
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-3900-wi15-nop-stream-plan nop-stream module（流处理 GraphIR/normalize/算子/CEP/流 SQL 前端——core 优先纯逻辑面，有界子集）

> Source: `docs/roadmaps/nop-engines-formats-roadmap.md` WI15；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5（deps nop-core）；Evidence: `docs/moonbit-guide/05-nop-platform/stream-engine.md`
> Related: deps WI11 ✓ + nop-first-batch WI4（nop-core ✓；normalize 输入 XNode 实际消费 nop-serialization——见 Closed Adjudication (f)）；moon.work 第 51 member。**规模警戒**：上游 nop-stream 全家 898 java——本 WI 仅取可移植纯逻辑有界子集（闭裁决圈定），runtime/checkpoint/rocksdb/connectors=宿主。

## Current Baseline

- moon.work 50 members；WI1-14 交付。
- 上游只读探针锚（实 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD `ec8bece4` 祖先（`git merge-base --is-ancestor` OK，评审者亲验），ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-stream/`。**实测订正：src/main java 888 + src/test java 1107 = 1995 全量**（初稿「898」为主源近似）；13 子模块 main 计数：core 469 / runtime 134 / flow 109 / cep 73 / sql 17 / fraud-example 16 / rocksdb 20 / connector 19 / connector-batch 9 / connector-debezium 9 / connector-jdbc 6 / connector-kafka 4 / format-avro 3。逐文件引用见下方 Closed Adjudication (a)-(f)。

## Goals

- 新 module `modules/nop-stream/`（moon.mod §4.4，import 按裁决），子包划分（初版——评审后按闭裁决定稿，可能有 2-3 包）：
  - GraphIR/normalize 面（图模型/规范化变换纯函数）、算子面（算子接口+纯算子子集）、CEP 模式匹配（模式/匹配纯函数）、流 SQL 前端（解析投影——范围按闭裁决）。
- 发布要件：INV ×2-3、README ×N + module README（保真/降级表：runtime/checkpoint/rocksdb/connectors/执行线程=宿主；状态后端=宿主；水位线源=注入）、`moon info` mbti；moon.work 第 51 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- runtime/checkpoint/rocksdb（宿主）；kafka/batch connectors（宿主）；执行线程/背压（宿主）；avro/format（宿主或后续）；fraud-example（不移植）。

## Task Route

- Type: `implementation`（新 module：流处理 core 纯逻辑有界子集）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engines-formats/2026-12-28-3900-wi15-nop-stream-plan.md` |

## Phase 1 — 闭裁决圈定包 + 全树验证

Targets: `modules/nop-stream/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 51 member + 闭裁决圈定各包 + 错误面 + README/INV + mbti + 测试。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 各包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。（Phase 2 复审不自签——留 nef15-reverifier，本执行仅完成日志一节）
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nef15-1-1 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass moon-check-all exec-nef15-1-2 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass moon-fmt exec-nef15-1-3 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass moon-test-all exec-nef15-1-4 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass moon-test-member exec-nef15-1-5 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass moon-info exec-nef15-1-6 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass age-docs exec-nef15-1-7 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass plan-check exec-nef15-1-8 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass check-plan-receipt-format exec-nef15-1-9 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass check-test-counts exec-nef15-1-10 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- pass check-log-order exec-nef15-1-11 exit=0 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898
- payload 423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898 base=1b83b4721a628757e0c29e2edae1a5cd681cc911 paths=["docs/architecture/nop-moonbit-module-map.md","docs/issues/ISS-0053-moon-array-sort-nondeterminism.md","docs/logs/2026/12-28.md","docs/plans/nop-engines-formats/2026-12-28-3900-wi15-nop-stream-plan.md","modules/nop-stream/moon.mod","modules/nop-stream/README.mbt.md","modules/nop-stream/src/cep/aftermatch.mbt","modules/nop-stream/src/cep/cep_wbtest.mbt","modules/nop-stream/src/cep/compiler.mbt","modules/nop-stream/src/cep/moon.pkg","modules/nop-stream/src/cep/nfa.mbt","modules/nop-stream/src/cep/pattern.mbt","modules/nop-stream/src/cep/README.mbt.md","modules/nop-stream/src/model/builder.mbt","modules/nop-stream/src/model/classification.mbt","modules/nop-stream/src/model/contracts.mbt","modules/nop-stream/src/model/fingerprint.mbt","modules/nop-stream/src/model/graphir.mbt","modules/nop-stream/src/model/jv.mbt","modules/nop-stream/src/model/model_wbtest.mbt","modules/nop-stream/src/model/moon.pkg","modules/nop-stream/src/model/README.mbt.md","modules/nop-stream/src/model/runtimeface.mbt","modules/nop-stream/src/model/sha256.mbt","modules/nop-stream/src/model/sortutil.mbt","modules/nop-stream/src/normalize/moon.pkg","modules/nop-stream/src/normalize/normalize_wbtest.mbt","modules/nop-stream/src/normalize/normalize.mbt","modules/nop-stream/src/normalize/README.mbt.md","modules/nop-stream/src/op/moon.pkg","modules/nop-stream/src/op/op_wbtest.mbt","modules/nop-stream/src/op/op.mbt","modules/nop-stream/src/op/README.mbt.md","moon.work"]

RAW 尾行（`moon test --target <t> | tail -1`，全树）：

- wasm `Total tests: 1624, passed: 1624, failed: 0.` · wasm-gc `Total tests: 1585, passed: 1581, failed: 0, unsupported: 4.` · js `Total tests: 1587, passed: 1587, failed: 0.` · native `Total tests: 1629, passed: 1627, failed: 0, unsupported: 2.`（= 新基线 1624/1585=1581+4/1587/1629=1627+2，对基线 1583/1544=1540+4/1546/1588=1586+2 均匀 +41 零回退）

## Independence Record

- Plan author: lead · Plan review: nef15-plan-reviewer · Executor: nef15-executor · 复审: nef15-reverifier · Closure audit: nef15-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-3900-wi15-nop-stream-plan-1-9d41c27e to nef15-plan-reviewer

- 2026-12-28：iteration 1，共识 pass #review-20261228-3900-wi15-nop-stream-plan-1-9d41c27e
  （评审者亲写闭裁决 (a)-(f) 入下方 Closed Adjudication 节 + Baseline java 清点实测订正 + Related 行 nop-serialization 消费注记，零 REQUIRED，触碰面仅本计划文件）

## Execution

- Executor: nef15-executor

2026-12-29（nef15-executor，冷启动独立执行，Phase 1）：

- **脚手架**：`modules/nop-stream/`（moon.mod §4.4 形：`entropy-cloud/nop-stream`，按 owner 行 import `entropy-cloud/nop-core@0.1.0`、repository=""、source="src"、preferred_target="wasm"）；moon.work 第 51 member；四包 `src/{model,normalize,op,cep}` + 包 README ×4 + module README.mbt.md（path@commit 逐面探针钉 + 关键发现 + 保真/降级表 20 行）+ `moon info` mbti ×4（gitignored 生成面）。
- **闭裁决落实**：(a) GraphIR 17 文件 structs（IR_VERSION=2）+ 4 纯契约 + ir-fp-4 指纹（手写 SHA-256 FIPS 向量钉定 + 键序 canonical JSON + hashFace 结构投影）+ 分类表 v2 fail-closed + derive_ir 六族派生 + typed 合同 + Builder；(b) normalize 纯函数（上游唯一实现在 flow——口径订正入 module README；原生 XNode 树投影，nop-serialization 不声明零消费 WI11 登记）；(c) 8 标记形状 + 5 纯算子（reduce 缺 key context typed fail 逐字）+ TimeWindow/GlobalWindow；(d) 模式代数 + 9 条件 Cond 投影 + DeweyNumber + SharedBuffer 纯内存投影（上游 survey §6 不可序列化限制→README 降级表）+ nfa_process 单事件步 + AfterMatchSkipStrategy 族 + compile_nfa；(e) 流 SQL 前端整体 CUT；(f) 四包零 import（nop-core 声明未消费登记）+ 排除面降级表。
- **41 新增测试**（model 12 + normalize 12 + op 7 + cep 10，黑盒 `*_wbtest.mbt`）：SHA-256 FIPS 向量（空/abc/56 字节向量——第三例尾段以 sha256sum 实测订正初记错误）、canonical JSON 键序幂等、指纹确定性/逻辑面不变性（bean 换实现不换结构）与结构敏感度（parallelism 变更即不兼容）+ diff_summary、派生六族状态/需求、合同 fail 矩阵、分类四面矩阵、builder HASH keying 推导、JoinType/JoinMatch/JoinSideRecord；normalize 金样等价声明序（等价 DSL 两种写法指纹逐字节相同）、keyBy 摊平扇出（首边保 id/id@downstream）、虚拟 window 内联、命名流绑定（chan/chan@consumer 派生）、typed fail 全路径（未知 kind/重复 id/flow-control 边/HASH 入 union/keyBy→consumer partition/端点合同/sink 双入边/sql+sqlTransform）、cep pattern registry、checkpointParticipants；5 算子语义（时间戳保持/透传/flatMap 0..N/reduce 末值赢+纯步/union 输入序）、TimeWindow 相交/覆盖/adjacent 不相交、GlobalWindow Long.MAX、8 标记形状；Quantifier typed fail 矩阵、条件代数九型求值（Iterative 上下文）、DeweyNumber 兼容/递增/加阶/解析/溢出、NFA 单事件步端到端（letter 金样：a-x-y 完成匹配 [a:x,b:y] + start 重注入版本递增）、notNext Stop 丢路（上游时序：NOT 分支下一事件判定）、noSkip 全发 vs skipPastLast 剪枝向量、skipToFirst/Last/Next pruning id + throwExceptionOnMiss + NoSkip bug guard、compile_nfa 端到端 + canProduceEmptyMatches + 错误路径（空名/保留名/重复名）。
- **工具链事实（本 WI 新增）**：`Array::sort/sort_by` 确定性误排序复现（黑盒 4 元素 String 数组不排序——推断 wasm 后端问题；canonical 序=字节稳定合同→包内 `insertion_sort` 规避，附待登记 issue）；Int32 移位计数取模 32（SHA-256 长度字段错位——显式守卫）；保留字 `metatype`/`ref`/`derive`/`where`；泛型 `fn[T] f` 名前形；`pub(all)` 同行；`return raise` 非法；`try?` 已移除；String `get_char`/`is_empty`/`trim`（无 charcode_at/nonempty/trim_ascii）；UInt32 `+` 自回绕、按位非用 `^ 0xFFFFFFFFU`；0 字段 struct `Name::{}`；`#derive(Eq, Debug)` 供 assert_eq。
- **门禁 RAW**（runId exec-nef15-1，实跑）：全树——wasm **1624**/1624、wasm-gc **1585（1581+4 unsupported）**、js **1587**/1587、native **1629（1627+2 unsupported）** uniform 绿（基线 1583/1544=1540+4/1546/1588=1586+2 均匀 **+41** 零回退）；成员级 `cd modules/nop-stream && moon test --target all` 四后端全绿同数；`moon check --deny-warn` / `--deny-warn --target all` / `moon fmt --check` / `moon info`（幂等）/ age-docs 三连 / `check-test-counts(1624,1585,1587,1629)` / `check-plan-receipt-format`（directory 形）/ `plan-status --check`（pending-reverify 形）/ `check-log-order` 全 exit 0。snapshot payload 见 Verification pass 行。触碰面：modules/nop-stream/** + moon.work +1 行 + 本计划 + 本日志 + module map §6.5 nop-stream 行——Nop 侧（上游 worktree 只读探针零改动）/其它 module/roadmap 零触碰；未 commit（交付归 coordinator）。偏差：①joinSpec windowStrategyRef 内联/sideInputs/join timeout 时长 typed 解析不移植（README 降级表）；②Pattern.times 计数状态机收窄为 Times 声明面；③Phase 2 复审不自签——复审回执留 nef15-reverifier。


- 2026-12-28：复审 pass #reverify-nef15-reverifier-1-5f420738（nef15-reverifier 冷启动独立，零编辑）：binding (a)-(f) 逐项+上游源码亲验全 pass（GraphIR 17 文件模型族对应+StreamModel 排除+runtime face 单一 normalize；normalize 1702 行纯函数覆盖 keyBy 摊平/命名流绑定/虚拟 window 内联/HASH union reject/typed fail 全路径/等价声明指纹逐字节稳定；**union pass-through 无 dedup、reduce last-value-wins 错误文案逐字一致** 亲验；模式代数+Quantifier typed-fail 矩阵+9 条件+DeweyNumber+NFA TAKE/IGNORE/PROCEED 决策图+skip 族 prune+compile；SQL CUT 落实仅 4 包+sql= EUnsupported typed reject；四包零外部 import+WI11 登记/§6.5 行同步）；**SHA-256 FIPS 向量 sha256sum 独立复验**（空串/abc/56 字节向量逐字节一致）；偏差全登记（joinSpec 内联/sideInputs/join timeout/Pattern.times 收窄/ISS-0053 insertion_sort 规避在案）；实质抽查 pass；门禁复跑全 exit 0（1624/1585=1581+4/1587/1629=1627+2 全中预期、成员级+逐包 12/12/7/10、moon info 幂等、counts/log-order exit 0）；**snapshot flag**：重打 payload=5f4207384b5f378d888265b002de972d2280178cded528eca92ec29d3fd07d6c base=1b83b472（≠计划记录 f7136319——计划快照后散文续写，收口按本值重打 fixed point）；次要订正：上游 test java 实测 1099 非 1107（main 888 精确吻合）
## Closure
- dispatch audit #audit-nef15-closure-auditor-1-734b0071 to nef15-closure-auditor
- accepted #audit-nef15-closure-auditor-1-734b0071: 2026-12-28 WI15 nop-stream 冷启动独立收口审计 pass（nef15-closure-auditor 零编辑，HEAD 1b83b472）：实质抽检全 pass（SHA-256 FIPS 三向量 sha256sum 独立复验逐字节；normalize 纯函数签名/union 保序/reduce last-value-wins 逐字错误文案；NFA 单事件步+skip prune；零外部 import（normalize 仅兄弟包 model）+nop-core 零消费 WI11 登记/§6.5 行同步/ISS-0053 在案）；回执面 pass（11 pass 行、复审回执 #reverify-nef15-reverifier-1-5f420738、Draft Review 机读对 canonical、Independence 五方互异、log WI15 节、plan-status exit 0、receipt-format 11 plans 0 malformed）；snapshot 两遍确定性复现 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898 base=1b83b472（34 路径交付集含 ISS-0053；审计者 33 路径口径 734b0071 为其复现值，工具按实际交付集（含 ISS-0053）hint 423fd749 重锚，与派发注记 34 差 1=路径集口径以计划 paths 数组为准；56387c37/f7136319/5f420738 均 lesson-10 散文漂移前时点值，豁免面确认不改摘要——accepted/payload 行写入不动它）；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、cep js 10/10。roadmap WI15 勾选 post-commit（payload 外）。 payload=423fd7498e826c82736ad66c0f390033447093222ca160b55513aedd44b55898 ownership=whole-files



## Deferred But Adjudicated

（runtime/checkpoint/rocksdb → 宿主；connectors → 宿主；执行线程/背压 → 宿主；状态后端 → 宿主；avro/format → 宿主或后续；未圈定 core 面 → 后续 WI 扩展）

## Closed Adjudication

上游 pin `5b0e96ca`（HEAD 祖先已验）只读探针，路径前缀 `nop-stream-<m>/src/main/java/io/nop/stream/`。**闭口径：本 WI 圈定 4 包 ≈72 上游类（逐文件如下）**——为 WI15（史上最大 module）2-phase 可落地而收窄；WI1-14 单 module 机检峰值 35 类，本闭面 ≈2x 峰值但全部为纯数据/纯算法低单类逻辑面，测试以金样/向量为主。

**(a) GraphIR 闭面（21 类，全纯数据/纯函数）**：`core/model/graph/` 全 17 文件——GraphIR/GraphNode/GraphStream/EdgePartitioning/KeyingSpec/WindowSpec/GraphSourceSpec/GraphSinkSpec/GraphStateDecl/GraphStateScope/GraphPatternSpec/GraphRequirement/JoinSpec/StructuralParamClassification/GraphIRFingerprint（SHA-256(canonicalJson(hashFace))，TreeMap 键序 canonical，边序保持——union 多输入序是语义面）/GraphIRBuilder（程序化通路）/GraphIRRuntimeFace（单一 normalize 实现共用三入口：DSL normalize、程序化 builder、Java ApiIrGraph）；加 `core/model/` 纯契约 4 文件：GraphIRContracts（canonicalRequirements 镜像）、JoinType、JoinMatch、JoinSideRecord。**排除**：StreamModel.java（import SinkFunction/SourceFunction/Transformation——非纯）。

**(b) normalize 闭面（1 类）**：`nop-stream-flow/src/main/java/io/nop/stream/flow/normalize/StreamModelNormalizer.java`——`normalize(XNode) -> GraphIR` 纯函数（上游唯一实现在 flow，不在 core——计划正文「nop-stream-core 内」口径订正）。nop-stream-flow 其余 main 108 文件（builder/model/_gen/assembly/maintain/validate/spi）不圈定。

**(c) 算子接口闭面（16 类）**：`core/operators/` 接口与纯算子子集——StreamOperator/OneInputStreamOperator/Input/Output/Triggerable/ChainingStrategy/Shareable/KeyContext（8 接口/标记）+ 纯算子 StreamMap/StreamFilter/StreamFlatMap/StreamReduceOperator/StreamUnionOperator（5）+ `core/windowing/windows/` 纯数据 Window/TimeWindow/GlobalWindow（3）。**排除（宿主/有状态）**：AbstractStreamOperator/AbstractUdfStreamOperator/ChainingOutput/HeapInternalTimerService/InternalTimer(Service)/ProcessingTimeService/TimerServiceManager/TimerStateKeys/SourceHeadOperator/SourceReaderOperator/PrintSink/StreamSinkOperator/StreamSourceOperator/TimestampsAndWatermarksOperator/StreamingRuntimeContext/TimestampedCollector/SimpleStreamOperatorFactory/StreamOperatorFactory/IWindowOperatorFactory/KeyExtractingOutput/join/、windowing/{assigners 11, triggers 12, evictors 4, functions 5, WindowOperator 族, MergingWindowSet, NamespaceAware* 状态}（→ Deferred）。

**(d) CEP 模式/匹配闭面（34 类）**：`nop-stream-cep`（main 73）纯算法子集——pattern 代数 14：Pattern/Quantifier/GroupPattern/WithinType/MalformedPatternException + pattern/conditions/ 9（IterativeCondition/SimpleCondition/RichAnd/RichOr/RichNot/RichComposite/RichIterative/Subtype/BooleanConditions）；NFA 匹配 20：nfa/{NFA,NFAState,ComputationState,State,StateTransition,StateTransitionAction,DeweyNumber} + nfa/compiler/{NFACompiler,NFAStateNameHandler} + nfa/aftermatch/ 8（AfterMatchSkipStrategy + 7 策略）+ nfa/sharedbuffer/ 6（SharedBuffer/Accessor/Node/Edge/EventId/NodeId/Lockable）；EventComparator。**排除**：model/（CepPattern*Model 及 _gen 生成元模型）、operator/{CepOperator,CepRuntimeContext,StreamRecordComparator}、functions/adaptors 4、PatternStream/PatternStreamBuilder/PatternProcessFunction(Builder)/Pattern*Function 接口、CEP.java、TimeContext、NopCepConfigs（运行时装配/DSL 粘合面）。匹配语义注记：SharedBuffer 携带 survey §6 已登记限制（不可 JSON 序列化、CEP×RocksDB 不可用）——移植以纯内存匹配语义为准，限制记入 README 降级表。

**(e) 流 SQL 前端：裁决 CUT（deferred to future WI）**。上游 `nop-stream-sql` main 17 文件：parse/EqlExprSupport + compile/4（StreamSqlCompiler/Provider、SqlScalarXplPrinter、CompileErrors）+ eval/12。裁决依据（effort）：(1) eval/ 绑 StreamRecord/运行时求值——宿主面；(2) compile/ 依赖 EQL 表达式解析（EqlExprSupport）与 xpl printer，而 modules/nop-eql 交付面为单实体最小 Select（WI14 (e) 已钉：无 join/别名/聚合投影），承载不了流 SQL parse-to-plan 保真；(3) 本闭面已 ≈72 类，SQL 前端整体后移不破坏 (a)-(d) 自洽（GraphIR 是稳定目标 IR，前端可后补投影）。未来 WI 载体：StreamSqlCompiler→GraphIR 投影（EQL 扩面之后）。

**(f) deps vs owner + 排除确认**：owner 行 §6.5 deps=`nop-core`；**实测消费订正**：normalize 输入 `XNode` 由 `modules/nop-serialization`（xml）提供——moon.mod 按 owner 声明 nop-core，实 import nop-core + nop-serialization（指纹哈希手写 canonical JSON+hash，不依赖 @crypto）；若执行通路以 MoonBit 原生声明树代 XNode 而未消费 nop-serialization，按 WI11 F-1 口径登记「声明未消费」。排除面确认：nop-stream-runtime（134 main，checkpoint/execution/task/transport）、rocksdb（20）、connector 族 5 submodule（main 47）、format-avro（3）、fraud-example（16）、core 内 checkpoint/27+incremental 6+participant 1+storage 4、common/state 全族（34+backend 11+memory 15+shard 9）、execution 全族（29+buffer/flow/materialization/plan/task/transport）、assembly/8、environment/3、metrics/4、source/13+coordinator 3、connector+registry/24、datastream/11、credentials/1、streamrecord 运行时水印/4+watermark/2、time/1、util/7+clock/2、graph/（StreamGraph/StreamNode/StreamEdge/PartitionedPlanGenerator——PhysicalInfo 装配层）、transformation/9、jobgraph/7+region/5、typeinfo 5/typeutils 5、accumulators/15、functions 主族（18+impl/sink/source——SinkFunction/SourceFunction 载体）——全部宿主或后续 WI；执行线程/背压/水位线源=宿主（README 降级表列明）。
