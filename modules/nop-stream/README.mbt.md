# nop-stream

`entropy-cloud/nop-stream` 是 nop 平台 MoonBit 移植的流处理纯逻辑 core module
（GraphIR 图模型 + SHA-256(canonicalJson) 指纹 + 确定性 runtime-face 派生 +
typed 合同校验 + stream.xml normalize 变换 + 5 纯算子/窗口数据类型 + CEP
模式代数与 NFA 单事件步匹配语义）：上游 `nop-stream/`（13 maven 子模块，
src/main java 888 + src/test java 1107 = 1995 全量）可移植面为闭裁决圈定的
≈72 类纯数据/纯算法面（Closed Adjudication (a)-(d)），其余为宿主面
（(f) 排除面确认）。

**WI4 增量（nop-engine-compat，2026-12-29）**：在 41 测试基线之上交付评审
Closed Adjudication DELTA 七项——① 流 SQL 前端**声明面**（`src/streamsql`：
表达式 parse（EqlExprSupport.parseExpr 投影：空白输入 None、子集 RD 解析器、
fail-fast 矩阵 typed reject）+ 聚合目录（sum/count/avg/min/max/maxBy/distinct，
unknown id → None 调用方 fail-fast，绝不静默回退）+ 语句 compile 投影
（TUMBLE → keyBy+window+聚合（复合入口 fnId=sql-row-agg）；无 TUMBLE+GROUP BY →
连续 reduce 末值赢（D1）；全局聚合 fail-fast；SELECT */DISTINCT/CTE/UNION/
JOIN/ORDER BY/LIMIT 一律 typed reject）；完整 SQL 引擎（EQL printer/xpl/记录级
求值）=宿主边界）；② session/merging 窗口契约（`src/windowing`：
WindowingStrategy（allowedLateness/maxDelay 守卫 + AccumulationMode）+
SessionWindows 赋窗（非法时间戳/溢出 typed fail）+ TimeWindow.mergeWindows
合并语义（排序-求交-cover）+ TriggerResult/触发器声明面；触发器运行时=宿主）；
③ SharedBuffer 显式投影（`src/cep/sharedbuffer.mbt`：Lockable 引用计数
（over-release typed fail）+ SharedBufferNode 边链 + SharedBufferAccessor
双访问制（null scope=legacy close 冲刷 / keyed scope=write-through close no-op）
+ 事件锁注册表）；④ 计时器契约（`src/timers`：InternalTimer（时间戳优先级）
+ HeapInternalTimerService 纯计时器注册表（注册/删除/advanceWatermark 触发
event-time 到期/不回退水位/fireProcessingTimeTimers）+ TimerServiceManager
注册序扇出；执行循环/调度线程=宿主）；⑤ 能力边界 fail-closed 升级为
**测试可见断言**：CEP×RocksDB 不可用（`check_cep_state_backend`，
SharedBuffer.java:50,167-171 Java-serialize 非 JSON → 仅 Memory 后端）+
SKIP_GAP 新登记（`resolve_suspend_seek`：仅 CollectionReplayableSource 可
seek，其余 ReplayableSource typed 启动期拒绝，非可重放源无效果，
SuspendDataPolicy.java:26-51）；⑥ connector 宿主边界声明行（见降级表）；
⑦ 证据测试族 + README/INV/owner doc 同步。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-stream@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，为上游 HEAD `ec8bece4` 祖先，`git merge-base --is-ancestor` OK，
评审者亲验）。逐文件探针钉定：

**关键发现（闭裁决逐项）**：

- **normalize 唯一实现在 flow 不在 core**（(b) 关键裁决）：计划正文
  「nop-stream-core 内」口径订正——`normalize(XNode) -> GraphIR` 纯函数唯一
  实现位于 `nop-stream-flow/src/main/java/io/nop/stream/flow/normalize/
  StreamModelNormalizer.java`（1150 行）；flow 其余 main 108 文件
  （builder/model/_gen/assembly/maintain/validate/spi）不圈定。
- **XNode 原生树投影，nop-serialization 声明未消费**（(f)）：normalize 输入
  上游为 io.nop.core.lang.xml.XNode（nop-serialization xml）；本 module 以
  src/normalize 内原生 `XNode` 声明树投影承载（tag/attrs/children/text +
  canonical xml() 渲染），moon.mod 按 owner 行（module map §6.5）声明
  nop-core；**nop-serialization 不声明、nop-core 全包实测零 import**——按
  WI11「声明未消费」口径登记（零消费先例 WI12/WI13/WI14 成立）。
- **流 SQL 前端 CUT**（(e)）：上游 nop-stream-sql main 17 文件
  （parse/EqlExprSupport + compile/4 + eval/12）整体后移——eval/ 绑
  StreamRecord 运行时求值（宿主面）、compile/ 依赖 EQL 表达式解析与 xpl
  printer（nop-eql 交付面为单实体最小 Select，承载不了流 SQL parse-to-plan
  保真）；未来 WI 载体：StreamSqlCompiler→GraphIR 投影（EQL 扩面之后）。
- **指纹哈希手写**（(f)）：`GraphIRFingerprint = SHA-256(canonicalJson(hashFace))`
  的 SHA-256 为包内手写实现（FIPS 180-4 向量钉定），canonical JSON 为键序
  排序手写序列化——不依赖 @crypto；hashFace 结构投影（拓扑/keying/窗口声明/
  状态 schema/连接器白名单/patterns 除 bean/join typed spec/规范排序
  requirements）逐字段镜像上游 ir-fp-4 版；hashFaceVersion `ir-fp-4`、
  分类表 `CLASSIFICATION_VERSION=2` 钉定。
- **SharedBuffer 序列化限制 → 纯内存投影**（(d)）：上游 sharedbuffer/ 6 类
  携带 survey §6 已登记限制（不可 JSON 序列化 → CEP×RocksDB 不可用）；本
  module 以纯内存 Map 投影（NodeId/EventId/边链 + 引用计数投影），匹配语义
  完整，结构化 GC/序列化=宿主；限制记入下方降级表。
- **工具链发现**：本工具链 `Array::sort/sort_by` 存在确定性误排序复现
  （黑盒上下文 4 元素 String 数组排序不生效——推断为 wasm 后端问题），
  指纹 canonical 序是字节稳定合同，故 src/model 携带包内 `insertion_sort`
  自排序实现，不依赖内建排序（已附待登记 issue 面）。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/model` | GraphIR 图模型 structs + Jv canonical JSON + 手写 SHA-256 + 指纹（ir-fp-4）+ 结构参数分类（v2）+ runtime-face 确定性派生 + typed 合同校验 + GraphIRBuilder + JoinType/JoinMatch/JoinSideRecord | INV-M1~M8 |
| `src/normalize` | XNode 原生声明树 + StreamModelNormalizer 纯函数投影（keyBy 摊平/命名流绑定/虚拟 window/端点合同/cep pattern spec/canonical 排序） | INV-N1~N6 |
| `src/op` | 8 接口/标记 enum/struct 形状 + StreamMap/Filter/FlatMap/Reduce/Union 纯函数 + TimeWindow/GlobalWindow | INV-O1~O6 |
| `src/cep` | 模式代数（Pattern/Quantifier/GroupPattern + 9 条件类型）+ DeweyNumber 版本化 + SharedBuffer 纯内存投影 + NFA 单事件步 + AfterMatchSkipStrategy 族 + NFACompiler 链编译 + SharedBuffer 显式投影（Lockable/Node/Accessor/CEP×RocksDB fail-closed，WI4） | INV-C1~C7 |
| `src/windowing` | 窗口契约投影（WindowingStrategy + AccumulationMode + SessionWindows 赋窗/合并 + TriggerResult/触发器声明面，WI4） | INV-W1~W4 |
| `src/timers` | 计时器契约（InternalTimer/HeapInternalTimerService/TimerServiceManager）+ SuspendDataPolicy SKIP_GAP 登记（WI4） | INV-T1~T6 |
| `src/streamsql` | 流 SQL 前端声明面（表达式 parse + 聚合目录 + managed type 闭集 + 语句 compile 投影 + fail-fast 矩阵，WI4） | INV-S1~S8 |

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| GraphIR 17 文件模型族（graph-ir design §3.2） | structs 逐字段投影 + `IR_VERSION=2` | 保真 |
| StreamModel.java（SinkFunction/SourceFunction/Transformation 载体） | **不存在**——非纯，宿主 | 宿主（闭裁决 (a)） |
| GraphIRFingerprint ir-fp-4 hashFace 投影 | hash_face 逐字段投影（inputs 保边序/outputs 排序/states 引用排序/patterns 除 bean/requirements 排序）+ SHA-256 手写 | 保真（digest 数值不同实现自证，字节稳定合同由测试钉定） |
| StructuralParamClassification v2 分类表 | classify_param 四面（join 族白名单/连接器源/汇/全局 watermarkInterval）+ fail-closed | 保真 |
| GraphIRRuntimeFace.derive 确定性派生 | derive_ir（enumerator/reader/keyed/join/pattern/commit 六族 + 需求派生 + canonical 序） | 保真 |
| GraphIRContracts typed 校验 | validate_state_decls / validate_requirements / parse_requirement / canonical_requirements | 保真 |
| GraphIRBuilder 程序化通路 | GraphIRBuilder（绑定推导=摊平边唯一事实源 + id 排序 + derive） | 保真 |
| JoinType/JoinMatch/JoinSideRecord（WI13 纯契约） | enum + 泛型 structs（is_outer/matched 单发守卫位） | 保真 |
| StreamModelNormalizer（flow，1150 行） | normalize 纯函数（keyBy 摊平扇出/命名流 as=/input=/虚拟 window/端点 maxParallelism/rateLimit/consistencyCapability→commitProtocol/cep pattern registry/lifecycle/canonical 排序 + derive + typed 校验） | 保真（受限闭集：见下行降级） |
| sideInputs 广播注入 / joinSpec windowStrategyRef 内联 / join timeout 时长 typed 解析 | **不移植** | 降级（声明面留存字段，展开=宿主或后续） |
| XNode（nop-serialization xml） | 原生 `XNode` 声明树投影（canonical xml() 渲染承载数据） | 形状投影（声明未消费登记，(f)） |
| 8 算子接口/标记（StreamOperator/OneInput/Input/Output/Triggerable/Chaining/Shareable/KeyContext） | enum/struct 形状投影（ChainingStrategy 三值 + KeyContext key 面） | 形状投影（闭裁决 (c)） |
| StreamMap/StreamFilter/StreamFlatMap/StreamUnionOperator | 纯函数（时间戳保持/filter 透传原记录/union 输入序保持） | 保真（无 Output collector——宿主） |
| StreamReduceOperator（LAST-VALUE-WINS D1=(a) 末值赢语义） | reduce_step 纯步（缺 key context typed fail 逐字镜像；快照/restore=宿主） | 保真（受限） |
| windowing/windows/ Window/TimeWindow/GlobalWindow | TimeWindow [start,end)（maxTimestamp=end-1/intersects/cover）+ GlobalWindow Long.MAX | 保真 |
| windowing assigners 11/triggers 12/evictors 4/WindowOperator 族 | tumbling/sliding 等 8 assigner 运行时族不移植；**session/merging 契约面已交付**（WindowingStrategy + SessionWindows 赋窗/合并 + 触发器声明面，WI4 DELTA ②）；定时器/状态后端=宿主 | 宿主 + WI4 契约投影 |
| WindowingStrategy（windowing/WindowingStrategy.java） | structs + 构造守卫（allowedLateness/maxDelay ≥0、DISCARDING 默认、WI8 maxDelay 面）+ TriggerResult/触发器声明面 | 保真（WI4） |
| TimeWindow.mergeWindows + MergingWindowAssigner/EventTimeSessionWindows | merge_session_windows（排序-求交-cover 分组 + toBeMerged/result 回调形）+ SessionWindows::assign_window（Long.MIN/溢出 typed fail） | 保真（WI4） |
| InternalTimer/InternalTimerService/HeapInternalTimerService/TimerServiceManager | InternalTimer（timestamp 优先序）+ HeapInternalTimerService 纯注册表（register/delete 四域 + advanceWatermark 触发到期不回退 + fireProcessingTimeTimers + hasDue）+ Manager 注册序扇出；调度线程/执行循环=宿主 | 契约投影（WI4 DELTA ④） |
| checkpoint/SuspendDataPolicy.java:26-51 | SuspendDataPolicy enum + resolve_suspend_seek（REPLAY_GAP 默认重放；SKIP_GAP 仅 CollectionReplayableSource seek-to-latest；其余 ReplayableSource **typed 启动期拒绝**；非可重放源无效果） | fail-closed 登记（WI4 DELTA ⑤，owner doc §6 新登记项） |
| **流 SQL 前端**（nop-stream-sql 17 文件） | **声明面已交付**（src/streamsql：表达式 parse 子集 RD 解析器 + 聚合目录 + 语句 compile 投影到算子/窗口声明面 + fail-fast 矩阵 typed reject；EqlExprSupport/StreamSqlCompiler/StreamSqlAggregations 锚定）；EQL 完整语法/AST printer/xpl/记录级运行时求值=宿主 | 声明面（WI4 DELTA ①；完整引擎=宿主边界） |
| Pattern/Quantifier/GroupPattern/WithinType/MalformedPatternException | structs + 构造器 + 组合子 typed fail 矩阵逐条镜像（combinations/consecutive/optional/greedy 互斥检查） | 保真 |
| conditions/ 9 类 | Cond[T] 单 enum 投影（True/False=BooleanConditions、Simple、And/Or/Not=Rich*、Composite=RichComposite、Iterative（携已匹配事件上下文）、Subtype=accept-all 投影） | 形状投影（typed 运行时=宿主） |
| Pattern.times(n..m) 计数状态机 | Times 声明面 + 校验（from>0、to≥from） | 降级（计数展开状态机不移植） |
| nfa/ NFA/NFAState/ComputationState/State/StateTransition/Action | structs + `nfa_process` 单事件步（TAKE/IGNORE/PROCEED 决策图 + Dewey 版本预算 + start 重注入 + Stop 丢路 + optional PROCEED→Final） | 保真（单事件步语义；advanceTime/超时=宿主） |
| DeweyNumber 版本化 | is_compatible_with/increase(溢出 typed fail)/add_stage/from_string | 保真 |
| sharedbuffer/ 6 类（Node/Edge/EventId/NodeId/Lockable/Accessor/SharedBuffer） | 纯内存 Map 投影（put/lock/release/extractPatterns DFS/materializeMatch）；release=引用计数投影，结构 GC/序列化=宿主 | 投影（上游 survey §6 不可 JSON 序列化限制 → 纯内存面；CEP×RocksDB 不可用限制随宿主化消除） |
| NFACompiler（1123 行）+ NFAStateNameHandler | compile_nfa 链编译（TAKE/IGNORE 按消费策略 + NOT proceed→Stop + 名称唯一/保留名 typed fail）+ canProduceEmptyMatches | 投影（looping 计数状态机/skip 策略内层状态机细节收窄；times 计数=声明面） |
| aftermatch/ 8 类 | AfterMatchSkipStrategy struct（NoSkip/SkipPastLast/SkipToNext/SkipToFirst/Last + throwExceptionOnMiss + prune） | 保真（getPruningId max/min/index 语义逐条镜像） |
| CepOperator/PatternStream(Builder)/PatternProcessFunction/CEP.java/NopCepConfigs/model/ _gen | **不存在**——运行时装配/DSL 粘合=宿主 | 宿主（闭裁决 (d)） |
| **流 SQL 前端**（nop-stream-sql 17 文件） | **不存在**——整体 CUT（闭裁决 (e)） | 后续 WI |
| nop-stream-runtime 134/rocksdb 20/format-avro 3/fraud-example 16 | **不存在**——宿主 | 宿主（闭裁决 (f)） |
| nop-stream-connector 族 47（batch/jdbc/debezium/kafka：KafkaSourceFunction/KafkaTwoPhaseCommitSink 等） | **不存在**——宿主 I/O（source/sink 协议、事务、rebalance=宿主）；宿主边界声明行（WI4 DELTA ⑥） | 宿主（闭裁决 (a)(e)；WI4 声明登记） |
| SharedBuffer.java:50,167-171 CEP×RocksDB 限制（Lockable 值图 Java-serialize 内嵌、非 JSON 可序列化） | 注释级 → **测试可见 fail-closed**：`check_cep_state_backend`（"memory" 通过，其余 ECepRocksdbUnavailable） | fail-closed 登记（WI4 DELTA ⑤，owner doc §6 对齐） |

## 验证

四后端全绿（`moon test --target all`），全树门禁不回退；指纹确定性/结构敏感度、
normalize 金样等价声明序、NFA 端到端匹配、skip 策略剪枝向量均以黑盒测试钉定
（各包 INV 见包 README）。

## 边界声明

执行线程/背压/水位线源/checkpoint 存储/状态后端/连接器（batch/jdbc/debezium/kafka 全族）/序列化持久化=宿主；CEP 生产使用限 Memory 状态后端（fail-closed 断言见 src/cep/sharedbuffer.mbt）；SUSPEND 恢复 SKIP_GAP 仅 CollectionReplayableSource（fail-closed 断言见 src/timers/timers.mbt）；
本 module 全部包零 import（moon.mod 声明 nop-core 按 owner 行，WI11
declared-unconsumed 登记）。
