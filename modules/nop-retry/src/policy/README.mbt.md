# nop-retry/policy

重试策略模型 + next-delay 纯计算包。契约来源：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（逐行引用见包内 INV-R1~R5 注）：
`nop-retry-dao/.../entity/_gen/_NopRetryPolicy.java`（PROP 梯字段闭集）、
`entity/NopRetryPolicy.java:26-27`（backoffStrategy 默认 EXPONENTIAL）、
`dao/_NopRetryDaoConstants.java:59,:64`（FIXED_INTERVAL=1 /
EXPONENTIAL_BACKOFF=2）、
`nop-retry-engine/.../impl/RetryEngineImpl.java`
（calculateNextTriggerTime :988-1007 / isImmediateRetryPhase :513-521 /
deadline 闸 :490-495 + :838-843）。

## 面

- `RetryPolicy` 字段闭集（INV-R1）：immediate_retry_count /
  immediate_retry_interval_ms / max_retry_count / backoff_strategy /
  initial_interval_ms / max_interval_ms / jitter_ratio /
  deadline_timeout_ms / block_strategy（管理面仅承载）。**无 multiplier
  字段**——指数步长硬编码移位。
- `next_delay`（INV-R3）：即时相（retryCount < immediateRetryCount）→
  固定 immediateRetryIntervalMs；否则 fixed = initialIntervalMs /
  exponential = initialIntervalMs * (1 << min(retryCount-1, 10))；
  clamp min(interval, maxIntervalMs)；jitterRatio>0 →
  factor = 1 + (rand01*2 - 1)*ratio（均匀 ±ratio，随机源注入）。
- `is_immediate_phase`（INV-R2）：immediateRetryCount>0 且
  retryCount < immediateRetryCount。
- `deadline_exceeded`（INV-R5）：deadlineTimeoutMs>0 且
  elapsed > deadlineTimeoutMs（严格 >，上游实态）。
- `RetryError` suberror（INV-R4）：EBadRetryCount / EBadConfig。

测试 7：即时相、fixed 向量、指数移位序列 1..1024 封顶、clamp、jitter
边界（rand 0→1-ratio / 1→1+ratio / 0.5→1.0）、deadline 严格 > 与 0 关闭、
错误路径矩阵。
