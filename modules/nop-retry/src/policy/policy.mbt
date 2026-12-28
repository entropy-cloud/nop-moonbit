///|
/// INV-R1 策略模型闭面（闭裁决 (a)）：_NopRetryPolicy PROP 梯字段闭集。
/// 契约来源（path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 下
/// nop-retry/nop-retry-dao/src/main/java/io/nop/retry/dao/entity/_gen/_NopRetryPolicy.java
/// （PROP 梯：immediateRetryCount/immediateRetryIntervalMs/maxRetryCount/
/// backoffStrategy/initialIntervalMs/maxIntervalMs/jitterRatio/
/// deadlineTimeoutMs/blockStrategy；callback*/ownerId/description/version
/// = 管理面，不移植）+
/// entity/NopRetryPolicy.java:26-27（getBackoffStrategyOrDefault 默认
/// BACKOFF_STRATEGY_EXPONENTIAL_BACKOFF）+
/// _NopRetryDaoConstants.java:59,64（BACKOFF_STRATEGY_FIXED_INTERVAL=1 /
/// BACKOFF_STRATEGY_EXPONENTIAL_BACKOFF=2）。
/// **无 multiplier 字段**——指数步长硬编码移位（闭裁决 (a)）。
pub(all) enum BackoffStrategy {
  FixedInterval // BACKOFF_STRATEGY_FIXED_INTERVAL = 1
  ExponentialBackoff // BACKOFF_STRATEGY_EXPONENTIAL_BACKOFF = 2（上游默认）
}

///|
/// INV-R1 策略 struct：字段闭集 = 上游 PROP 梯可移植面。
/// block_strategy 上游为字符串管理面（admin 面，不移植语义——仅承载）。
pub(all) struct RetryPolicy {
  immediate_retry_count : Int32
  immediate_retry_interval_ms : Int64
  max_retry_count : Int32
  backoff_strategy : BackoffStrategy
  initial_interval_ms : Int64
  max_interval_ms : Int64
  jitter_ratio : Double
  deadline_timeout_ms : Int64
  block_strategy : String
}

///|
/// INV-R1 缺省策略：backoffStrategy 默认 EXPONENTIAL_BACKOFF
/// （NopRetryPolicy.getBackoffStrategyOrDefault :26-27）。
pub fn default_policy() -> RetryPolicy {
  {
    immediate_retry_count: 0,
    immediate_retry_interval_ms: 0L,
    max_retry_count: 3,
    backoff_strategy: ExponentialBackoff,
    initial_interval_ms: 1000L,
    max_interval_ms: 60000L,
    jitter_ratio: 0.0,
    deadline_timeout_ms: 0L,
    block_strategy: "",
  }
}

///|
/// INV-R4 错误面：策略/退避参数非法（上游账本层错误分类投影——
/// ERR_RETRY_ATTEMPT_TIMEOUT_INVALID 形族的纯逻辑侧投影）。
pub(all) suberror RetryError {
  EBadRetryCount(String)
  EBadConfig(String)
}

///|
/// INV-R2 即时重试相判定（闭裁决 (c)）：isImmediateRetryPhase
/// （RetryEngineImpl.java:513-521）——immediateRetryCount>0 且
/// retryCount < immediateRetryCount。
pub fn is_immediate_phase(policy : RetryPolicy, retry_count : Int32) -> Bool {
  policy.immediate_retry_count > 0 && retry_count < policy.immediate_retry_count
}

///|
/// INV-R3 next-delay 纯计算（闭裁决 (b)）：RetryEngineImpl.
/// calculateNextTriggerTime（:988-1007）逐行投影——
/// fixed = initialIntervalMs；exponential = initialIntervalMs *
/// (1 << min(retryCount-1, 10))；clamp min(interval, maxIntervalMs)；
/// jitterRatio>0 → factor = 1 + (rand01*2-1)*ratio（均匀 ±ratio，
/// Math.random → 注入 rand01）；即时相（:588-596/:619-622 投影）返回
/// 固定 immediateRetryIntervalMs。rand01 仅 jitter 消费（ratio=0 时
/// 不取值——上游 Math.random 短路面同形）。
pub fn next_delay(
  policy : RetryPolicy,
  retry_count : Int32,
  rand01 : Double,
) -> Int64 raise RetryError {
  if retry_count < 0 {
    raise EBadRetryCount("retry_count must be >= 0, got \{retry_count}")
  }
  if policy.jitter_ratio < 0.0 || policy.jitter_ratio > 1.0 {
    raise EBadConfig(
      "jitter_ratio must be in [0,1], got \{policy.jitter_ratio}",
    )
  }
  if policy.initial_interval_ms < 0L {
    raise EBadConfig(
      "initial_interval_ms must be >= 0, got \{policy.initial_interval_ms}",
    )
  }
  // 即时相：固定 immediateRetryIntervalMs（上游 :588-596/:619-622）。
  if is_immediate_phase(policy, retry_count) {
    return policy.immediate_retry_interval_ms
  }
  if retry_count < 1 {
    // 越过即时相仍无 backoff 输入：上游 calculateNextTriggerTime 仅在
    // retryCount（已 +1）>=1 时被调（handleExecutionFailure :852-871 先
    // 递增再取 nextTriggerTime）；投影侧 fail-loud。
    raise EBadRetryCount("backoff phase requires retry_count >= 1")
  }
  // exponential = initial * (1 << min(retryCount-1, 10))（:993-994）。
  let interval = match policy.backoff_strategy {
    ExponentialBackoff => {
      let shift = if retry_count - 1 < 10 { retry_count - 1 } else { 10 }
      policy.initial_interval_ms * (1L << shift)
    }
    FixedInterval => policy.initial_interval_ms
  }
  // clamp（:996）。
  let interval = if policy.max_interval_ms > 0L &&
    interval > policy.max_interval_ms {
    policy.max_interval_ms
  } else {
    interval
  }
  // jitter（:998-1001）：factor = 1 + (rand01*2 - 1)*ratio。
  let interval = if policy.jitter_ratio > 0.0 {
    let factor = 1.0 + (rand01 * 2.0 - 1.0) * policy.jitter_ratio
    (interval.to_double() * factor).to_int64()
  } else {
    interval
  }
  interval
}

///|
/// INV-R5 deadline 总限检查（闭裁决 (c)）：deadlineTimeoutMs>0 且
/// elapsed > deadlineTimeoutMs → 截止超限（RetryEngineImpl :490-495 闸 +
/// :838-843 handleDeadlineExceeded → moveToDeadLetter("DEADLINE_EXCEEDED")）。
pub fn deadline_exceeded(
  policy : RetryPolicy,
  create_time_ms : Int64,
  now_ms : Int64,
) -> Bool {
  let elapsed = now_ms - create_time_ms
  policy.deadline_timeout_ms > 0L && elapsed > policy.deadline_timeout_ms
}
