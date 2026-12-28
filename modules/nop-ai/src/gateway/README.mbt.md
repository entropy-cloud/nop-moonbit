# gateway — LLM 网关 failover 纯逻辑面

`entropy-cloud/nop-ai/gateway` 是 nop-ai 裁决 1 封闭面的 MoonBit 落地：错误规范化分类、
三态熔断状态机、账号/渠道选择策略、流式切换窗口、指标名投影。LLM HTTP 传输/凭据/时钟/
指标后端 = 宿主注入（时钟 Int 毫秒单调、指标 = 文本投影 sink）。零外部 import。

## 契约来源

- 上游只读探针锚（path@commit，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  （本 WI 执行者复钉：`git merge-base --is-ancestor` 实测 ANCESTOR-OK，HEAD `43705cac…`）。
- 逐文件钉定（本包全部语义的源）：
  - `nop-ai-api/src/main/java/io/nop/ai/api/chat/ErrorClassification.java`（7 值枚举逐字 + 零回归红线 javadoc）
  - `nop-ai-core/src/main/java/io/nop/ai/core/reliability/LlmErrorClassifier.java`（映射规则/cause 链/fail-open）
  - `nop-ai-core/src/main/java/io/nop/ai/core/reliability/CircuitState.java`（三态 + 探活独占=内部原语）
  - `nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/CooldownEventType.java`（三事件逐字）
  - `nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/FailoverConstants.java`（HTTP 区间/property 键/ATTR_ROUTER）
  - `nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/ChatServiceFailoverAdapter.java`（:73-75 窗口默认、:536-542 isSwitchable、:548 classifyResponse、DEFAULT_RETRY_BUDGET=2）
  - `nop-ai-gateway/src/main/java/io/nop/ai/gateway/routing/DefaultSelectionStrategy.java`（声明序/跳过规则/权威复查/跳过不记失败）
  - `nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/FailoverMetricsImpl.java`（:38-117 十二 counter + timer + accountKey 掩码）
- 裁决文本：本计划 Draft Review Record 裁决 1（binding）。

## 文件面（INV）

- `error.mbt`（INV-A1）：`AiError` 域 suberror——`ENoCandidate`（全候选跳过，调用方 fail-loud）/`EBadConfig`（构造/契约校验，上游 ERR_AI_AGENT_INVALID_ARG 形）/`ERetryBudgetExhausted`（预算耗尽末次错误，无静默跳过）/`EUnknown`。
- `classify.mbt`（INV-A2）：7 值 `ErrorClassification` 逐字；`classify_error` 纯函数——errorMappings 状态键配置优先（QUOTA_EXCEEDED/AUTH_INVALID/CACHE_STATE_LOST 唯一到达通道）→ Timeout → 429/5xx/4xx 区间（401/403 默认 NON_TRANSIENT 启发式）→ null error → NON_TRANSIENT → 未知 TRANSIENT fail-open；`classify_response`（字段优先 → httpStatus 启发式 → NON_TRANSIENT）；`is_switchable` 五值封闭集 {QUOTA_EXCEEDED, AUTH_INVALID, RATE_LIMITED, TRANSIENT, OVERLOADED}（NON_TRANSIENT/CACHE_STATE_LOST 不切换不耗预算）；`DEFAULT_RETRY_BUDGET = 2` + `budget_remaining` 钳零。
- `circuit.mbt`（INV-A3）：三态 `CircuitState`（CLOSED/OPEN/HALF_OPEN 逐字）+ `CooldownEventType`（STARTED/REJECTED/PROBE_REJECTED 逐字）；`CircuitBreaker`——CLOSED→OPEN（连续失败达阈值，STARTED 冷却启动）、OPEN 冷却期满下一次 `allow_call` 惰性迁移 HALF_OPEN 放行探活、HALF_OPEN→CLOSED（探活成功计数清零）/→OPEN（探活失败 STARTED 冷却重启）；探活独占 `probe_in_flight` 内部原语（并发调用者 PROBE_REJECTED，非第四公共态）；状态观测 = 近似观测（getState 前后对比派生）；时钟注入 Int 毫秒。
- `select.mbt`（INV-A4）：`SelectionHealth`（healthOf + 权威 allowCall）/`SelectionStrategy`（pluggable trait）；`DeclarationOrderStrategy` 默认实现——声明序遍历：跳过已尝试 → 跳过并发饱和 → 跳过熔断不可用且投影 false → 权威 `allow_call` 复查（选中后返回前唯一调用点）→ 首个通过者；全跳过 None → `select_or_fail` raise `ENoCandidate`；跳过不记失败（无副作用）。
- `window.mbt`（INV-A5）：`StreamWindow`——`DEFAULT_BUFFER_SIZE = 10`（N 元素）/`DEFAULT_BUFFER_TIME_MS = 1000`（T 毫秒）逐字，首元素起窗、计数达 N 或 elapsed ≥ T 先到者越窗；`failure_decision`：未转发任何数据 → `Resubscribe`（从头重订阅），已转发 → `BreakStream`（断流不透明）；时钟注入同口径。
- `metrics.mbt`（INV-A6）：十二 counter 名 + `request.duration` timer 名逐字封闭集；request property 七键 + `ATTR_ROUTER` 逐字；`MetricsProjection` 文本投影 sink（行 `counter:<name> k=v …` / `timer:<name> … ms=<n>`，键字典序确定输出）；`mask_account`（前 4 位+长度，F-AI4-1）/`nvl` 空串规范化；`failover_props` 七键构造器。

## 保真 / 降级

| 面 | 语义 | 与上游对齐 |
| --- | --- | --- |
| 错误分类 7 值 + 映射规则 | 纯函数矩阵 | LlmErrorClassifier + classifyResponse 逐行 |
| QUOTA/AUTH/CACHE 类别 | 仅经 errorMappings 配置到达 | 枚举零回归红线实态 |
| 熔断三态 + 惰性探活 + 独占 | 单线程 cell 承载 | ThresholdBreaker 并发原语的顺序化投影 |
| 冷却期事件三值 | `cooldown_events()` 观测序列 | OBS-01 全可达 |
| 选择策略 | String 键等值比较承载候选身份 | 上游对象身份 → 键投影（偏差声明） |
| health == null fail-fast | 不可表达——trait 对象非空类型化，null 通道由类型系统消灭 | ERR_AI_AGENT_INVALID_ARG 的类型化替代（偏差声明） |
| cause 链解包/message 正则回退 | 输入归一为 `ExceptionKind`（Timeout/Unknown）+ httpStatus | 解包与正则归宿主/传输层（LLM HTTP = 宿主） |
| 流式窗口时钟 | 注入 Int 毫秒 | monotonic nanoTime 投影（C7-002 口径） |
| 指标落点 | 文本投影 sink | micrometer → 宿主 metrics 后端（Deferred 裁决行） |
| Retry-After / 429 body 判 quota | 不承载（上游亦丢弃） | 上游 Non-Goal 同形 |

## 测试

`gateway_wbtest.mbt` 31 测试：分类矩阵逐行（含 fail-open、config-only 三类、配置优先于超时、
600 越界回落）、可切换集逐值、预算钳零、熔断迁移全表 + 情性探活 + 探活独占 + EBadConfig、
选择声明序/三跳过/权威复查/复活路径/全跳 fail-loud/可插拔、窗口 N/T 先到者越窗两分支、
指标名与属性键逐字 + 投影行确定性。
