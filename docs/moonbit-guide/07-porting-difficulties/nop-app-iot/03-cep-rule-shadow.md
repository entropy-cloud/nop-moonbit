# CEP 规则引擎与设备影子：三模式纯函数化 + 动作声明化 + 影子版本冲突语义裁决

> 源项目：nop-app-iot · 影响面：module-rule-engine（CEP 评估器/规则链/Groovy 脚本动作）+ module-device（设备影子双写） · 证据：`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/`、`/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/shadow/`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M5-WI24 · 对应盘点：[00-inventory.md](00-inventory.md) D3（严重度=高，≈P0） · 事件出口衔接：[01-protocol-parsing.md](01-protocol-parsing.md)（WI22 `TelemetryEvent`） · 窗口分桶纪元衔接：[02-time-series.md](02-time-series.md)（WI23 `bucket_index` 整数除法 + `BoundedWriteQueue` 背压范式） · 状态变换与观察者注入：[../nop-chaos-flux/02-state-model.md](../nop-chaos-flux/02-state-model.md)（WI14 显式通知）与 [../nop-chaos-flux/01-kernel-ui-split.md](../nop-chaos-flux/01-kernel-ui-split.md)（WI13 INV-4 显式注入） · 表达式子集接缝：[../nop-chaos-flux/04-expression-and-compiler.md](../nop-chaos-flux/04-expression-and-compiler.md)（WI16 求值器） · 错误显式化：[../nop-platform/01-error-model.md](../nop-platform/01-error-model.md)（WI6 checked errors） · 值面：[../nop-platform/03-value-and-numeric-model.md](../nop-platform/03-value-and-numeric-model.md)（WI8 `Value`） · 函数类型别名依据：[../nop-app-erp/03-state-machine-and-auth.md](../nop-app-erp/03-state-machine-and-auth.md)（WI20 `type F = (A,B)->C` scratch 实测）

## 1. 问题

语料的规则引擎是「进程内 CEP（nop-stream）+ XLang 谓词 + Groovy 脚本动作 + 条纹锁影子双写」四件套叠加（盘点 D3）。CEP 面：`CepRuleEvaluator`（753 行）对 `ruleType=CEP_PATTERN` 规则解析 `conditionExpr` 头部 `CEP:{"times":N,"direction":"up|down","aggregate":"avg|count|sum|min|max"}` JSON 头（`CEP_HEADER_PREFIX`，`CepRuleEvaluator.java` 第 86 行），编译为 nop-stream `Pattern` 三模式之一——连续 N 次超限 = `begin("start").where(...).timesOrMore(times).within(window)`（第 292-295 行）、趋势 = `begin("s0")` 起 `next` 严格邻接链 + `IterativeCondition` 前序值单调比较（第 299-304 行）、窗口聚合 = `KeyedStream.window(...).aggregate()`（第 271-273 行按 `windowSlideMs` 分派 `SlidingEventTimeWindows.of(size, slide)` / `TumblingEventTimeWindows.of(size)`，事件时间窗 + 有界乱序 watermark 10ms，第 92/250 行）。匹配命中经 `PatternProcessFunction.processMatch`（第 309-312 行）→ 末 stage 事件代表分派动作；聚合命中经 `AggregateFunction`（`AggAcc` sum/count/min/max/first/last，`aggregateValue` 第 378-390 行）后过谓词分派。摄入面是容量 1000 的 `ArrayBlockingQueue` + `droppedEvents` 丢弃计数（第 89/105-106/164-169 行），部署代 = 一环境实例 + 常驻桥线程 + 专用 execute 线程。规则链面：`RuleChainExecutor`（571 行）按 nodeType 走 `CONDITION_BRANCH`（XLang 条件路由）/`SCRIPT_ACTION`（`GroovyChainScriptAction` 沙箱委派，第 374-375/444-455 行）/终端节点 `nodeConfig.actionType` 经 `IRuleActionDispatcher`（第 466-492 行）；`GroovyChainScriptAction`（378 行）是完整的 Groovy 动态编译沙箱（`GroovyClassLoader` + `SecureASTCustomizer` import 白名单 + AST 循环中断注入 + 64KB 源上限 + 256 编译缓存 + 专用线程超时中断）——**MoonBit 无动态编译对应物**。影子面：`DeviceShadowService`（237 行）双写 desired/reported，per-deviceKey 条纹锁 64（`SHADOW_LOCK_STRIPES` 第 51-60 行）串行化读-改-写，`updateDesired` 支持 `expectedVersion` 乐观校验，冲突抛 `ERR_DEV_SHADOW_VERSION_CONFLICT` 并回带 expected/current 双版本（第 63-88 行，错误定义 `IotDevErrors.java` 第 48-50 行）；合并为键级浅合并（null 删键，`mergeJson` 第 184-193 行），`diff(desired, reported)` 输出上线同步载荷。

MoonBit 侧无 JVM、无线程、无运行期动态编译（WI7 已裁决），照搬不可能的卡点集中在四处：(a) **CEP 承载**——nop-stream 进程内引擎（部署代/桥线程/NFA/事件时间 watermark）整体无对应物，三模式 + 窗口语义必须收窄为可检验的纯函数子集，且窗口边界必须与 WI23 分桶纪元对齐（同一事件序列 → 同一触发序列）；(b) **动作面**——Groovy 脚本动作的动态编译 + 沙箱在 MoonBit 侧无对应物，替代方案需裁决且不得引入图灵完备脚本面；(c) **影子并发**——条纹锁 64 + DB 乐观锁行在无线程侧不可直译，需纯变换 + 显式版本冲突语义 + 观察者通知（WI14/WI13 INV-4）；(d) **编排**——CEP 命中 → 动作 → 影子更新的管线拓扑与背压需要接 WI23 `BoundedWriteQueue` 范式落成确定性数据流。

本篇逐点裁决这四个子问题，并把裁决落成 MoonBit 侧可检验的语义规格（§4）、四后端实测样例（§5）与可执行验收项（§6）。告警（N4）、OTA（N2）、导出（N3）、数字孪生（N5）等 N1–N5 待立项项不在本 WI。

## 2. 约束与不变量

移植后必须保持（编号供 §6 验收引用）：

1. **INV-C1 窗口边界确定性（对齐 WI23 分桶纪元）**：窗口起点由整数除法唯一决定——滚动窗 `w = ts - ts % size`（WI23 `bucket = (ts - start) / intervalMs` 在 start=0 纪元下的同一语义，窗口起点 `w`、终点 `w + size`，`[w, w+size)` 左闭右开）；滑动窗覆盖集 = `{w | w ≡ 0 (mod slide), w <= ts < w + size}`。同一事件时间戳无论摄入顺序如何，窗口归属恒定。语料锚点：`CepRuleEvaluator.java` 第 271-273 行 `SlidingEventTimeWindows.of(size, slide)` / `TumblingEventTimeWindows.of(size)` 分派。
2. **INV-C2 事件语义等价**：同一事件序列 → 同一窗口触发序列；聚合结果与摄入顺序无关（窗口归属按事件时间 ts 决定，乱序不影响值面）；空窗不触发（对齐 WI23 INV-T2「空窗口不产生结果行」与语料 `aggregateValue` count==0 语义）。
3. **INV-C3 三模式语义钉死**：连续 N 次 = 谓词连续成立次数 ≥ times 且连续段首尾时间跨度 ≤ within 时窗（NFA 状态生命周期上界，`within` 第 295 行）；趋势 = 严格邻接链相邻两值单调 up/down（`trendCondition` 前序值比较，第 299-304 行），单调断裂后当前事件成为新链头；窗口聚合 = 窗口内事件按 `avg/count/sum/min/max` 五算子聚合（`aggregateValue` 第 378-390 行，count==0 时 avg=0），命中代表时间戳取段内末事件 ts。
4. **INV-C4 状态上界保留**：`times ≤ 64`、`windowSizeMs ≤ 7 天` 编译期 fail（`MAX_CEP_TIMES`/`MAX_CEP_WINDOW_MS`，`CepRuleEvaluator.java` 第 528-529/575-579 行）；MoonBit 侧同一上界在规则装载期校验（模式状态每 key 缓存窗口内事件的内存红线不因纯函数化消失）。
5. **INV-C5 摄入背压不静默**：摄入队列容量 1000（`EVENT_QUEUE_CAPACITY`，第 89 行）、满即丢弃且 `droppedEvents` 计数递增（第 164-169 行，首报 + 每 1000 条采样）——MoonBit 侧保留「有界 + 拒绝 + 计数」三件套（WI23 INV-T4 同构）。
6. **INV-S1 影子版本冲突可观测**：`expectedVersion != desiredVersion` 时返回显式冲突错误并携带 expected/current 双版本（`ERR_DEV_SHADOW_VERSION_CONFLICT` + `ARG_EXPECTED_VERSION`/`ARG_CURRENT_VERSION`，`DeviceShadowService.java` 第 69-72 行、`IotDevErrors.java` 第 48-50 行），不静默覆盖、不自动重试；冲突路径不改动影子状态。
7. **INV-S2 合并语义**：键级浅合并——新键覆盖旧键、null 值删除键（`mergeJson` 第 184-193 行）；desired/reported 各自独立单调递增版本号；`diff(desired, reported)` 输出 desired 中与 reported 缺失或不等的键值集（第 126-140 行），确定性输出序。
8. **INV-S3 观察者显式注入（WI13 INV-4 落地）**：影子写通知不经全局注册表——宿主在调用点显式传入 observer 回调；observer 缺省（None）时写路径近乎零成本旁路（对齐 WI14 INV-S3「空注册表早退」语义）；观察者只做旁路通知，不参与影子状态收敛。
9. **INV-A1 动作声明化有界**：MoonBit 侧动作面只含封闭的动作枚举 + 参数表（对齐语料字典 `iot-rule/action-type` 的 ALARM/NOTIFICATION/DATA_FORWARD/DEVICE_COMMAND/SAVE_ATTRIBUTE/SCRIPT/LOG 七值，`_app.orm.xml` 第 52-61 行）；未知动作类型显式标记不静默（对齐 `DefaultActionDispatcher` `unknownActionCount` warn 语义）；不引入图灵完备脚本解释面（Groovy 裁决见 §3b）。
10. **INV-A2 动作异常隔离**：单动作失败不中断后续动作（`DefaultActionDispatcher` handler 异常隔离 + `failedDispatchCount` 计数同构）；MoonBit 侧动作标记产出后交宿主执行，kernel 侧动作面零 IO。
11. **INV-C6 四后端语义一致**：窗口归属/聚合/模式判定/影子版本冲突在 wasm/wasm-gc/js/native 上对同一输入逐位一致（`moon test --target all` 验证）。

MoonBit 侧硬约束：无线程——条纹锁 64（`DeviceShadowService.java` 第 51-60 行 hash 取模分片）不可直译，同设备串行化由宿主调度保证（WI9 边界），kernel 只见纯变换 + 版本校验；无运行期动态编译——Groovy 沙箱整体无对应物（WI7）；`CompletableFuture` 下行发送留 host（`IShadowDownlinkSender` 异步面归宿主适配）。

## 3. 候选方案（含否决理由）

### 3a CEP 承载：窗口/模式语义（子问题 a）

**候选 A：三模式 + 窗口聚合自研纯函数子集（推荐，见 §4）。** 思路：`window_start`/`covering_windows`（整数除法边界，INV-C1）+ `aggregate_window`（空窗 None）+ `eval_consecutive`/`eval_trend`（显式化 NFA within/next 语义）作为 kernel 纯函数；事件源 = WI22 `TelemetryEvent` 投影，watermark/乱序容忍归宿主调度（批评估形态，对齐语料 `evaluateBatch` 生产 harness 语义——`CepRuleEvaluator.java` 第 223-241 行「createTestEnvironment→fromCollection→keyBy→CEP.pattern→execute 阻塞返回后分派已完成」本身就是有界集确定性触发）。优点：三模式语义一处定义、逐条可测（INV-C2/C3）；窗口边界与 WI23 同一整数除法公式，跨 WI 语义自洽；四后端差分零障碍。缺点：nop-stream NFA 的完整行为面（跳变模式/duplicate 事件处理/inProcessingTime vs 事件时间双形态）只覆盖语料实际使用的三模式子集——超出子集的规则配置在装载期显式拒绝而非静默偏差。**结论：推荐。** [V]（§5 实测）

**候选 B：nop-stream 移植（CEP/窗口/NFA 引擎整体移植进 MoonBit）。** 思路：照搬 `io.nop.stream.cep`/`windowing.assigners` 包结构。优点：行为面理论上全覆盖。缺点（否决理由）：**依赖面与线程模型双重不可行**——nop-stream 依赖 `StreamExecutionEnvironment` 专用 execute 线程、`SourceFunction` 桥线程（`CepRuleEvaluator.java` 第 702-738 行 `BridgeSource` 轮询循环）、checkpoint 语义（`ProcessingGuarantee.AT_LEAST_ONCE` 显式声明，第 690-693 行）；语料消费面（盘点 D3 + 本 WI 全量取证）只用到 `Pattern.begin/next/timesOrMore/within` + 两类 EventTimeWindows + 单算子 aggregate，全引擎移植的 90% 代码无消费面；且 Non-Goal 明确「不移植 nop-stream 全引擎」。**否决：无消费面的巨量移植面 + 线程模型不可直译。** [S]（import 清单第 22-40 行与调用点核验）

**候选 C：事件溯源重放（不做窗口/模式增量评估，事件落库后按序重放求值）。** 思路：遥测事件经事件存储持久化，规则评估 = 对历史区间全量重放纯函数。优点：天然确定性、可重算。缺点（否决理由）：**实时性语义不成立**——CEP 的价值是事件到达时近实时触发（语料 feed→队列→桥→NFA 全链为低延迟设计，`BRIDGE_POLL_MS=100` 第 94 行），全量重放把触发延迟变成「重放窗口时长」；且与 WI23 时序存储的下推/降采样裁决冲突（重放读取面会把 raw 行全量拉回，WI23 §3b-C 数据量否决同型）；事件存储本身归 WI32 之后的面，本 WI 不引入新存储依赖。**否决：实时语义不成立 + 与时序下推裁决冲突；仅保留为 §6 差分对拍形态（重放窗口事件序列应与增量窗口聚合同值）。** [S]

### 3b 规则链动作：Groovy 替代（子问题 b）

**候选 A：动作声明化——内置动作枚举 + 参数表（推荐，见 §4）。** 思路：`ActionMark` 封闭枚举（`MarkAlarm`/`MarkShadowPatch`/`MarkLog`…对齐语料 action-type 七值）+ 每动作一张参数表（`actionConfig` JSONB → 具名参数 struct）；kernel 只产出动作标记，副作用（HTTP 告警、云转发、设备指令）由宿主按标记执行（INV-A2 零 IO）。优点：动作面封闭可枚举、参数可校验（装载期 fail，对齐 INV-C4）、四后端可测；未知类型显式登记（INV-A1）。缺点：新增动作类型需扩枚举（显式成本，与语料 handler 注册制同构——`DefaultActionDispatcher.registerHandler` 也是显式注册）。**结论：推荐。** [V]（§5 实测标记面）

**候选 B：Groovy 保留归 host（脚本动作整体留在 Java 侧执行，MoonBit 侧跳过 SCRIPT 节点）。** 思路：MoonBit 管线遇 SCRIPT 节点产出「交宿主脚本执行」标记。优点：脚本能力零损失。缺点（否决理由）：**作为唯一方案被否决、作为登记例外保留**——Groovy 沙箱是 `GroovyChainScriptAction` 378 行的重安全面（SecureAST 白名单 + AST 中断注入 + 超时线程 + 编译缓存），归 host 意味着规则链的SCRIPT 节点永远无法进 MoonBit kernel，链编排的差分测试在该节点断链；且语料已裁决「JDK 无内置 JS 引擎、Groovy 单引擎」（`GroovyChainScriptAction.java` 第 38-41 行 javadoc），脚本面本来就是历史包袱而非语义刚需——语料七个 action-type 中 SCRIPT 只是其一（`_app.orm.xml` 第 60 行）。**裁决：登记为宿主例外**（存量含 SCRIPT 节点的规则集在宿主侧执行，MoonBit 侧装载期对 SCRIPT 动作出具显式例外登记，INV-A1 覆盖），不作为主通路。**否决为主方案：能力面归 host 后 kernel 可测性断链。** [S]

**候选 C：表达式子集接 WI16 求值器（脚本用途收窄为「事件变换表达式」）。** 思路：SCRIPT 节点的实际用途（变量改写/简单计算）用 WI16 flux 公式子集表达，宿主执行表达式。优点：无图灵完备面，表达式语义已有差分基线（WI16）。缺点（否决理由）：**WI16 求值器是 flux 侧公式资产，非 IoT 规则链资产**（WI20 §4 同型裁决「XPL 直译否决：MoonBit 侧无 XPL 求值设施」）；脚本变量面（`ChainScriptContext` 八变量，`ChainScriptContext.java` 第 25-40 行）与 flux 公式作用域模型不同源，强行接缝要再造一层变量投影；且语料 SCRIPT 节点在主通路中占比极小（例外登记已覆盖）。**否决：跨域资产错配 + 投影层成本大于收益。** [S]

### 3c 设备影子：并发与版本（子问题 c）

**候选 A：纯变换 + 显式版本冲突 + 注入观察者（推荐，见 §4）。** 思路：`DeviceShadow` 不可变 struct（desired/reported 双 `Map[String, JVal]` + 双版本号），`update_desired(shadow, patch, expected_version, observer) -> Result[DeviceShadow, ErrVersionConflict]` 纯函数——版本不符返回携带 expected/current 的冲突错误（INV-S1），成功返回新影子（版本 +1）并通知注入 observer（INV-S3）。优点：条纹锁的「串行化同设备写」由宿主调度承担（kernel 见到的已是串行序列），版本冲突语义逐位保留且可四后端测试；观察者零全局状态（WI13 INV-4）。缺点：不建模「API 写与 reporter 写并发竞争」——该竞争在宿主串行化后不存在，冲突面完全收敛到 expectedVersion 校验（与语料一致性语义等价）。**结论：推荐。** [V]（§5 实测）

**候选 B：条纹锁直译（kernel 内建模 64 槽锁表 + 临界区）。** 思路：`Array[Lock]` 64 槽 hash 取模。优点：结构对齐语料。缺点（否决理由）：**无线程**——MoonBit kernel 无 synchronized/monitor 设施，锁表只能是有声明无语义的摆设；串行化本来就该由宿主事件循环/单线程调度保证（WI9 边界裁决）；且锁槽分配逻辑（hashCode 取模）在 kernel 不可测（宿主 hash 语义）。**否决：技术不可行（无线程）。** [S]

**候选 C：DB 乐观锁行直译（版本字段落存储层，冲突由 DB CAS 返回）。** 思路：影子版本冲突交给 `dao().updateEntityDirectly` 下的行版本 CAS。优点：冲突判定与持久化一体。缺点（否决理由）：**冲突可观测面丢失**——语料把冲突显式抛为携带双版本参数的错误码（`ERR_DEV_SHADOW_VERSION_CONFLICT` + ARG_EXPECTED_VERSION/ARG_CURRENT_VERSION，`DeviceShadowService.java` 第 71-73 行），DB CAS 只能给「影响行数=0」，调用方无从拿到 current 版本回带语义（P6 stale 请求回带当前版本是 javadoc 明载语义，第 24-26 行）；且 kernel 侧无 JDBC（WI10 边界），版本判定必须先行于 host 写点。**否决：冲突语义降级 + 越出 kernel 边界；版本校验在 kernel、落库在 host（§4 编排）。** [S]

### 3d 编排：CEP → 动作 → 影子管线（子问题 d）

**候选 A：有界队列批评估管线（推荐，见 §4）。** 思路：摄入面 `BoundedWriteQueue` 范式（WI23 同构：容量 1000、满即丢弃计数，INV-C5）→ 宿主按批 drain → 窗口/模式纯函数评估 → 动作标记序列产出 → 宿主执行（含影子更新走 3c-A）。优点：全链 kernel 侧确定性（同一批 → 同一标记序列），丢弃计数可观测，四后端可测；与语料 `evaluateBatch` 有界集形态同构（第 223-241 行）。缺点：常驻桥线程的「低延迟逐事件」形态退化为「宿主批量/定时批评估」——延迟上界由宿主调度决定，kernel 侧不承诺（§7 R-2 登记）。**结论：推荐。** [V]（§5 实测）

**候选 B：kernel 内建模部署代生命周期（环境/桥/线程重建语义照搬）。** 思路：`Deployment`（指纹比对 → 停旧代启新代）入 kernel。优点：规则热更新语义完整。缺点（否决理由）：线程与生命周期全是宿主职责（WI9），指纹比对只是一行字符串相等判断（`syncRules` 第 182-197 行），不足以支撑独立 kernel 面；`jobErrorCount` Error 韧性计数同理归宿主进程面。**否决：宿主职责入 kernel 无可测增量。** [S]

**候选 C：逐事件全推（每事件独立评估全窗口，无队列无批量）。** 思路：每事件到达即对其可能覆盖的窗口全量重算。优点：延迟最低、无队列。缺点（否决理由）：**背压面消失**——语料两处容量 1000 有界队列（CEP 摄入 `EVENT_QUEUE_CAPACITY` 第 89 行 + 时序写队列 WI23）都依赖「满即丢弃计数」保护下游；逐事件全推没有丢弃点，事件风暴直接打穿评估面（语料 pu2-wi8 丢弃采样警告正是为此设计，第 166-169 行）；窗口覆盖集计算从 O(批) 变 O(事件×窗口数)。**否决：背压红线不可放弃（INV-C5）。** [S]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐 3a-A × 3b-A × 3c-A × 3d-A 组合**：CEP = 三模式 + 整数除法窗口纯函数子集（超子集配置装载期拒绝）；动作 = 声明化枚举 + 参数表（kernel 产标记、宿主执行，SCRIPT 登记宿主例外）；影子 = 纯变换 + 显式版本冲突 + 注入观察者；编排 = 有界队列批评估管线（WI23 范式）。

- **可行性**：只用 guide 记载与前序 WI scratch 实测构造——struct/enum/`Map([])`/`Array`/`Int64` 整除/`Result`/`Option`/函数类型（观察者，WI20 `type F = (A,B)->C` 同款）/`#derive(Eq, Debug)`；本 WI scratch 独立模块四后端实测通过（§5）。[V]
- **优雅**：四个 Java 概念各有一个对齐结构——`Sliding/TumblingEventTimeWindows.of(...)` ↔ `covering_windows`/`window_start`（同一整数除法边界，INV-C1）；`timesOrMore+within` / `next 链` / `window().aggregate()` ↔ `eval_consecutive` / `eval_trend` / `aggregate_window`（三模式一一对应）；条纹锁 64 + expectedVersion ↔ 宿主串行化 + `update_desired` 版本校验（冲突错误携带双版本，INV-S1）；`IRuleActionDispatcher` handler 注册 ↔ `ActionMark` 封闭枚举 + 宿主执行表。命中面（`processMatch` 末 stage 代表事件 / `AggResult` 代表时间戳）↔ `AggResult.rep_ts`。
- **效率**：窗口聚合单遍 O(n) 累加（每窗一次过滤扫描，窗口数少时等价 WI23 插入排序形态）；`covering_windows` 对齐起点向下枚举 O(size/slide)；影子合并是 `Map.copy()` + 键级写入 O(patch)；观察者 None 时零成本。
- **取舍声明**：低延迟换可测性——常驻桥线程逐事件形态退化为宿主批量/定时批评估，触发延迟上界由宿主调度承诺（kernel 不建模时间等待）；这是显式选择（候选 3d-C 因背压红线否决），不是遗漏。

**MoonBit 语义规格（定稿）**：

1. **窗口**：`window_start(ts, size_ms) = ts - ts % size_ms`（滚动，INV-C1）；`covering_windows(ts, size_ms, slide_ms) -> Array[Int64]` 升序覆盖窗口起点（slide≤0 或 ≥size 退化滚动，语料第 271-273 行裁决同构）；`aggregate_window(events, kind, start, end) -> AggResult?` 仅取 `start <= ts < end`，空窗 `None` 不触发（INV-C2）。
2. **模式**：`eval_consecutive(events, times, window_ms, predicate)` 谓词连续成立 ≥ times 且连续段跨度 ≤ window_ms（超窗当前事件重启段）；`eval_trend(events, times, dir, predicate)` 严格邻接单调链，断裂后当前事件为新链头（INV-C3）；装载期校验 `times ≤ 64`、`window_ms ≤ 7 天`（INV-C4）。
3. **动作**：`ActionMark` 封闭枚举 + 宿主执行表；未知动作类型装载期显式拒绝或登记宿主例外（INV-A1）；kernel 侧零 IO（INV-A2）。
4. **影子**：`merge_json` 键级浅合并 + JNull 删键（INV-S2）；`update_desired` 版本不符 → `ErrVersionConflict(expected, current)`，不改动状态；成功 → 版本 +1 + 通知注入 observer（INV-S3）；`shadow_diff(desired, reported)` 按键排序确定性输出。
5. **编排**：`BoundedWriteQueue` 范式（容量缺省 1000，offer 即刻成败，`dropped` 不随 drain 重置）→ 宿主批 drain → 评估 → 动作标记升序窗口触发（INV-C2 同序）→ 宿主执行标记（影子更新走第 4 条）。

## 5. MoonBit 代码（[V]）

scratch 包：`examples/prototypes/porting_verify/cep_shadow/`（2026-12-26 已迁移入库）（**独立 moon 模块**：自带 `moon.mod`（`nop/cep-shadow-scratch`）+ 空 `moon.pkg`，gitignore，不入根模块扫描——根目录复跑计数与 WI23 基线完全一致可证隔离）。单文件 `cep_shadow.mbt`。覆盖点：滚动/滑动窗口整数除法边界（对齐 WI23 分桶纪元）、事件时间窗口聚合（空窗 None / 乱序无关）、三模式判定（连续 within / 趋势严格邻接）、影子键级合并 + `expectedVersion` 冲突 + 注入观察者通知、有界队列丢弃计数管线。

**验证命令与输出摘要**（2026-12-23 实跑，两处运行位置）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
# ① scratch 包内（工作目录 examples/prototypes/porting_verify/cep_shadow，独立模块）
moon check --deny-warn   # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning，exit 0）
moon test --target all   # → wasm 7 passed/7；wasm-gc 7 passed/7；js 7 passed/7；native 7 passed/7
# ② worktree 根（scratch 完成后复跑）
moon check --deny-warn   # → Finished. moon: no work to do（exit 0）
moon test --target all   # → wasm 37/37、wasm-gc 36 passed + 1 unsupported（基线遗留）、
#                          js 39/39、native 36 passed + 2 unsupported（基线遗留）——与 WI23 既有
#                          基线计数完全一致（scratch 未入根模块扫描），exit 0
```

说明：scratch 因自带 `moon.mod` 与根模块完全隔离，两处计数独立；**本样例 7 个内联测试在四后端全部通过、无一 unsupported**；根目录 unsupported 1/2 项为 WI19 之前既有基线遗留，与本样例无关。无任何后端失败。[V]

核心代码（与 scratch 实跑版本一致，节选主干；7 个内联测试见 scratch 文件）：

```moonbit
// 窗口边界（INV-C1）：整数除法，与 WI23 bucket=(ts-start)/interval 同一纪元语义
pub fn window_start(ts : Int64, size_ms : Int64) -> Int64

// 滑动窗口覆盖集：{w | w≡0 (mod slide), w<=ts<w+size}，升序；
// slide<=0 或 >=size 退化滚动（语料 CepRuleEvaluator.java 第 271-273 行裁决同构）
pub fn covering_windows(ts : Int64, size_ms : Int64, slide_ms : Int64) -> Array[Int64]

// 事件时间窗口聚合（INV-C2）：仅取 start<=ts<end，空窗 None 不触发
pub fn aggregate_window(events : Array[TelemetryEvent], kind : AggKind,
                        start : Int64, end : Int64) -> AggResult?

// 三模式（INV-C3）：连续 N 次（within 时窗上界）/ 严格邻接趋势链
pub fn eval_consecutive(events : Array[TelemetryEvent], times : Int,
                        window_ms : Int64,
                        predicate : (TelemetryEvent) -> Bool) -> Bool
pub(all) enum Direction { DirUp; DirDown }
pub fn eval_trend(events : Array[TelemetryEvent], times : Int,
                  dir : Direction,
                  predicate : (TelemetryEvent) -> Bool) -> Bool

// 影子（INV-S2）：键级浅合并，JNull 删键（mergeJson 同构）
pub(all) enum JVal { JNum(Double); JStr(String); JBool(Bool); JNull }
pub fn merge_json(current : Map[String, JVal],
                  patch : Map[String, JVal]) -> Map[String, JVal]

// 版本冲突（INV-S1）：expected 不符 → ErrVersionConflict(expected, current)，
// 不改动状态；对齐 ERR_DEV_SHADOW_VERSION_CONFLICT + ARG_EXPECTED/CURRENT_VERSION
#derive(Eq, Debug)
pub(all) enum ShadowError { ErrVersionConflict(Int, Int) }
pub fn update_desired(shadow : DeviceShadow, patch : Map[String, JVal],
                      expected_version : Int?, device_key : String,
                      observer : ShadowObserver?) -> Result[DeviceShadow, ShadowError]

// 观察者注入（INV-S3，WI13 INV-4 / WI14 显式通知）：零全局注册表，None 时零成本
type ShadowObserver = (String, String, Int) -> Unit   // (deviceKey, kind, version)

// 编排（INV-C5）：有界队列 offer 即刻成败 + dropped 计数不静默；批评估产动作标记
pub(all) enum ActionMark { MarkAlarm(String); MarkShadowPatch(String, Map[String, JVal]); MarkLog }
pub fn run_window_pipeline(events : Array[TelemetryEvent], kind : AggKind,
                           size_ms : Int64, slide_ms : Int64,
                           queue_capacity : Int) -> (Array[ActionMark], Int64)
```

内联测试 7 个：窗口边界（`0/999/1000/1499/1999/2000` 六点滚动起点 + 空窗 None + 端点归属 `[1000,2000)`）、滑动窗口覆盖集（`{0,400,800}` 三窗成员 + slide≥size/≤0 退化滚动 + 重叠窗多成员聚合）、乱序事件（窗口归属按 ts、聚合与顺序无关、rep_ts 取段内末事件）、三模式（连续命中/谓词中断/超窗重启 + 趋势严格递增命中/平值断裂/反向不命中）、版本冲突（stale expected=0 vs current=1 → `ErrVersionConflict(0,1)` + 状态不变 + 观察者无通知 + 匹配版本成功递增 + 通知计数）、影子合并与 diff（JNull 删键 + 版本递增 + diff 三键输出 + 全等空 diff）、管线（容量 1000 无丢弃单窗触发 + 容量 2 第三事件 `dropped=1` 不静默）。scratch 实测新增工具链事实：`assert_eq!`/`fail!` 后缀 `!` 应用已移除（须 `assert_eq(...)`/`fail(...)`）；`pub(all)`/`priv` 与 `struct`/`enum` 必须同行（换行解析错）；enum 变体不支持括号内具名字段（须位置字段）；struct 字面量不支持 `...spread`（须逐字段展开）；`Map` 空构造须 `Map([])`（`Map[]` 是把构造器当高阶函数使用，禁止）；`Map.set` 返回 `Unit` 不可链式；`typealias` 关键字不可用，函数类型别名用 `type F = ...`（WI20 事实复现）。

**2026-12-26 迁移复跑（入库包实跑）**：`moon check --deny-warn -p examples/prototypes/porting_verify/cep_shadow` 0 告警；`moon test --target all -p examples/prototypes/porting_verify/cep_shadow` → 四后端各 7/7，exit 0。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

## 6. 验证计划与验收标准

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | scratch 包编译零告警 | `moon check --deny-warn -p examples/prototypes/porting_verify/cep_shadow` exit 0 |
| A-2 | 窗口边界有正反例 | scratch 测试「窗口边界」+「滑动窗口覆盖集」通过（含端点归属、空窗 None、退化滚动负例） |
| A-3 | 乱序事件有测试 | scratch 测试「乱序事件」通过（窗口归属按 ts、聚合与顺序无关、rep_ts 段内末事件） |
| A-4 | 版本冲突有测试 | scratch 测试「影子版本冲突」通过（stale 冲突携带 expected/current、状态不变、匹配版本成功） |
| A-5 | 影子合并/diff 有测试 | scratch 测试「影子合并与 diff」通过（JNull 删键、版本递增、diff 输出、全等空 diff） |
| A-6 | 动作声明化覆盖语料全部动作类型或登记例外 | 语料字典七值（`_app.orm.xml` 第 52-61 行）逐一落位：ALARM/NOTIFICATION/DATA_FORWARD/DEVICE_COMMAND/SAVE_ATTRIBUTE/LOG → `ActionMark` 枚举扩展 + 宿主执行表（本样例落 MarkAlarm/MarkShadowPatch/MarkLog 三形态验证机制）；SCRIPT → §3b-B 显式宿主例外登记；未知类型装载期拒绝（INV-A1）。验收时逐值核对枚举覆盖表 |
| A-7 | 三模式语义对拍有载体 | scratch 测试「三模式」通过（连续 within/中断/超窗三分支 + 趋势单调/断裂/反向）；与 nop-stream NFA 的差分对拍向量组（同事件序列 → 同触发序列）归 cep_shadow 原型 WI 前置验收（见下原型归置） |
| A-8 | 背压丢弃可观测 | scratch 测试「管线」通过（容量边界丢弃计数、不随 drain 重置） |
| A-9 | 四后端语义一致（INV-C6） | `moon test --target all` 输出中本样例 7 测试在 wasm/wasm-gc/js/native 全部 passed、无新增 unsupported |
| A-10 | 根工作区不受影响 | worktree 根 `moon check --deny-warn` 与 `moon test --target all` exit 0，计数与 WI23 基线一致（scratch 独立模块隔离） |
| A-11 | 文档引用无悬空 | `node tools/check-doc-references.mjs`、`node tools/check-doc-timeliness.mjs`、`node tools/check-docs-garbled.mjs` 全部 exit 0 |

**原型归置（双分支写死）**：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单现有 WI26–WI32 七原型，无 CEP/影子原型位。**裁决：建议 roadmap 增补 `cep_shadow` 原型 WI（`examples/prototypes/cep_shadow/`，deps：WI24/WI22/WI8）**——本难点是 P0（盘点 D3 高≈P0），kernel 侧最小机制已随本 WI scratch 落地（A-1～A-6/A-8/A-9），剩余不可省略面为：三模式与 nop-stream NFA 的差分对拍向量组（A-7 后半，需从语料 `TestThresholdRuleEvaluator`/`CepTestSupport` 既有向量导出 golden）、动作枚举七值全量覆盖 + 宿主执行表生产化、影子 host 写点（版本校验先行 + DB 持久化）端到端。这些面有独立 API 形状（对拍向量格式、动作执行表签名、host 影子写点协议），不钉住会让后续 WI 各自发明形状——与 WI22 `protocol_codec` 增补同型理由。**否决「推迟至 WI23 时序原型合流」分支**：WI32 `ts_query` 的交付面是查询/降采样对拍，与 CEP 模式判定、动作执行、影子写点零重叠——合流不减少任何剩余面，只会让 P0 难点的原型验证悬空到 M6 末尾；仅「窗口边界对拍」一小块与 WI23 共享向量格式（共享格式、独立 WI）。本 WI 不创建 `examples/prototypes/` 目录（Non-Goal），roadmap 增补由 coordinator 在验收后执行（不改 roadmap，Non-Goal）。

## 7. 风险与未决点

- **R-1 within 时窗语义的近似**：语料 `within` 是 nop-stream NFA 的模式状态生命周期（匹配事件缓存窗口，per-key），本方案显式化为「连续段首尾时间跨度 ≤ window_ms」。对「连续 N 次」判定两者在单调时间流下等价，但 NFA 对窗口过期事件的主动清理（内存上界行为）本方案不建模——纯函数无驻留状态，上界由批评估批次天然封顶。影响：极长批次内事件数即内存上界。观察方式：cep_shadow 原型差分对拍中加超窗重启用例（本样例已含）。
- **R-2 批评估延迟上界**：常驻桥线程逐事件形态退化为宿主批量/定时批评估，触发延迟由宿主调度承诺，kernel 不建模。影响：告警类规则的最坏延迟从 ~100ms（`BRIDGE_POLL_MS` 第 94 行）变为批间隔。观察方式：宿主调度侧SLA 登记；如需逐事件低延迟，宿主可缩小批间隔（kernel 侧无需改动）。
- **R-3 watermark 归宿主**：语料事件时间窗用 `forBoundedOutOfOrderness(10ms)`（第 92/250 行）触发窗口收口；纯函数批评估以「批内事件全集」定义窗口内容，乱序容忍隐含在批语义中。影响：跨批迟到的窗口归属事件不回补已触发窗口（与 watermark 收口语义有差）。观察方式：cep_shadow 原型差分对拍时用同序列对照 watermark 触发点；宿主侧可通过延迟批提交覆盖（登记为宿主配置面）。
- **R-4 Groovy 例外登记的存量面**：语料既有规则集若含 SCRIPT 动作，MoonBit 侧装载出具显式例外并由宿主执行——例外清单需随规则集审计（数量、脚本用途），不可静默扩容。观察方式：装载期例外计数器（对齐 `unknownActionCount` 语义）。
- **R-5 上游依赖**：`Value` 全量归 WI8（本篇 `JVal` 为影子面最小投影）、checked errors 归 WI6（`ShadowError` 为 scratch 最小枚举）、宿主串行化与事务边界归 WI9/WI10、`TelemetryEvent` 归 WI22、`BoundedWriteQueue` 正式定义归 WI23——本篇均以 scratch 最小投影存在；平台层定型后需替换并复跑 A-1～A-9。

## 8. 证据

源码（语料只读；引用前已 `ls`/`grep`/`wc` 逐一核验；不含 `_tmp/`、`target/`、`dist/`、语料根 `_vfs/` 等禁取目录，`_app.orm.xml` 为 module 内 `src/main/resources/_vfs/` 原件）：

- **CEP 评估器**：`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/CepRuleEvaluator.java`（`wc -l` = 753；第 22-40 行 nop-stream import 清单（`CEP`/`Pattern`/`IterativeCondition`/`WatermarkStrategy`/`SlidingEventTimeWindows`/`TumblingEventTimeWindows`/`TimeWindow` 等）；第 86 行 `CEP_HEADER_PREFIX = "CEP:"`；第 89 行 `EVENT_QUEUE_CAPACITY = 1000`；第 92 行 `WATERMARK_OUT_OF_ORDER_MS = 10`；第 105-106 行摄入队列 + `droppedEvents`；第 164-169 行 `feed` offer 满丢弃计数采样——**带行号的摄入背压调用点**；第 223-241 行 `evaluateBatch` 有界集批评估 harness；第 250 行 `forBoundedOutOfOrderness`；第 271-273 行 `SlidingEventTimeWindows.of(size, slide)` / `TumblingEventTimeWindows.of(size)` 窗口分派——**带行号的窗口构建调用点**；第 292-295 行 `timesOrMore+within`；第 299-304 行趋势 `begin("s0")→next` 链 + `within`；第 309-312 行 `CEP.pattern(...).inProcessingTime().process(PatternProcessFunction)` 命中分派；第 332-366 行 `AggregateFunction`（`AggAcc`/`AggResult`）；第 378-390 行 `aggregateValue` 五算子；第 528-529 行 `MAX_CEP_TIMES=64`/`MAX_CEP_WINDOW_MS=7天`；第 575-579 行上界 fail 编译；第 690-693 行 `ProcessingGuarantee.AT_LEAST_ONCE`；第 702-738 行 `BridgeSource` 桥线程）
- **规则链**：`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/RuleChainExecutor.java`（`wc -l` = 571；第 72-74 行 `NODE_CONDITION_BRANCH`/`NODE_SCRIPT_ACTION` 节点类型；第 374-375 行 SCRIPT_ACTION 委派分支；第 444-455 行 `executeScriptNode` 缺位记日志跳过 + 异常隔离；第 466-492 行终端节点 `nodeConfig.actionType` 经 `IRuleActionDispatcher` 分派）；同目录 `DefaultActionDispatcher.java`（67 行：handler 注册制 + 未知类型 `unknownActionCount` warn + 单 handler 异常隔离 `failedDispatchCount`）；同目录 `ChainScriptContext.java`（69 行：脚本变量面八键 value/deviceKey/metric/ts/ruleId/severity/nodeId/nodeName，零服务句柄零 DAO）
- **Groovy 沙箱**：`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-service/src/main/java/io/nop/app/iot/rule/service/rule/GroovyChainScriptAction.java`（`wc -l` = 378；第 38-41 行「JDK26 无内置 JS 引擎、Groovy 单引擎」裁决 javadoc；第 59-68 行 `SCRIPT_TYPE_GROOVY`/`MAX_SCRIPT_CHARS=65536`/`MAX_CACHED_SCRIPTS=256`/超时与中断宽限常量；第 137-146 行 execute 入口 + 非 GROOVY 结构化 warn；第 44-55 行 import 白名单补集沙箱注释——动态编译面证据）
- **设备影子**：`/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/shadow/DeviceShadowService.java`（`wc -l` = 237；第 24-26 行 javadoc：desiredVersion 乐观锁 + stale 回带当前版本 + 键级浅合并 + diff 上线同步语义；第 51-60 行 `SHADOW_LOCK_STRIPES = 64` + hash 取模 `shadowLock`——**带行号的条纹锁并发调用点**；第 63-88 行 `updateDesired`：第 69-72 行 `expectedVersion` 校验 + 抛 `ERR_DEV_SHADOW_VERSION_CONFLICT` 并 `.param` 回带双版本——**带行号的版本冲突调用点**，第 75-76 行合并 + 版本递增；第 89-105 行 `updateReported`；第 126-140 行 `diff`；第 143-166 行 `syncOnConnect` 上线同步（diff 非空且在线才下发）；第 184-193 行 `mergeJson` null 删键）；错误定义 `/Users/abc/app/nop-app-iot/module-device/iot-dev-service/src/main/java/io/nop/app/iot/dev/service/IotDevErrors.java`（第 17-18 行 `ARG_EXPECTED_VERSION`/`ARG_CURRENT_VERSION`；第 48-50 行 `ERR_DEV_SHADOW_VERSION_CONFLICT` 定义）；下行接口同目录 `shadow/IShadowDownlinkSender.java`（17 行，异步下行归 host）
- **动作类型字典**：`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-dao/src/main/resources/_vfs/iot/rule/orm/_app.orm.xml`（第 52-61 行 dict `iot-rule/action-type` 七值：ALARM/NOTIFICATION/DATA_FORWARD/DEVICE_COMMAND/SAVE_ATTRIBUTE/SCRIPT/LOG）；注册面实证 `/Users/abc/app/nop-app-iot/module-alarm/iot-alarm-service/src/main/java/io/nop/app/iot/alarm/service/alarm/AlarmActionHandler.java`（第 118-120 行 `actionType() = "alarm"`）与 `/Users/abc/app/nop-app-iot/module-integration/iot-intg-service/src/main/java/io/nop/app/iot/intg/service/export/DataForwardActionHandler.java`（第 74-76 行 `actionType() = ACTION_DATA_FORWARD`）
- **规则评估接口与遥测事件源**：`/Users/abc/app/nop-app-iot/module-rule-engine/iot-rule-api/src/main/java/io/nop/app/iot/rule/api/rule/IRuleActionDispatcher.java`、同目录 `IRuleActionHandler.java`（`actionType()` 字典注释）、同目录 `RuleActionContext.java`（actionType/alarmType/severity/record/actionConfig 上下文）；`/Users/abc/app/nop-app-iot/module-telemetry/iot-tel-api/src/main/java/io/nop/app/iot/tel/api/store/TelemetryRecord.java`（CEP 事件源 `CepEvent.record` 的行模型）

本仓库：

- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/cep_shadow/`（2026-12-26 已迁移入库）（独立 moon 模块 `nop/cep-shadow-scratch`；`moon check --deny-warn` 0 告警；`moon test --target all` 7 测试 wasm/wasm-gc/js/native 各 7/7 通过）
- 契约衔接：`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`（WI22 `TelemetryEvent` 出口）；`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md`（WI23 分桶纪元 INV-T2 + `BoundedWriteQueue` INV-T4 背压范式）；`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md`（WI13 INV-4 无宿主全局注册表）；`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/02-state-model.md`（WI14 显式通知 + 注入观察者）；`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md`（WI16 表达式子集，§3b-C 否决引用）；`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md`（WI20 函数类型别名 + 谓词注入先例）；`docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`（WI6 checked errors）
- 语料只读取证根：`/Users/abc/app/nop-app-iot`（不修改；证据不含禁取副本目录）
