/// INV-R6 策略输入 bean 闭面（WI3 闭裁决 (c) 切片 3；上游只读探针锚，
/// path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-retry/nop-retry-api/src/main/java/io/nop/retry/api/beans/
///   NopRetryPolicyInputBean.java——PROP 梯可移植闭集：sid/namespaceId/
///   groupId/name/status（管理标识面）+ immediateRetryCount/
///   immediateRetryIntervalMs/maxRetryCount/backoffStrategy/
///   initialIntervalMs/maxIntervalMs/jitterRatio/deadlineTimeoutMs/
///   blockStrategy——全部可空 wrapper（Integer/Long/Double，null = 未设
///   置）；callback*/ownerId/description/version = 管理面，不移植（与
///   policy.mbt INV-R1 同一裁决）。
///   entity/NopRetryPolicy.java:26-27——getBackoffStrategyOrDefault 默认
///   BACKOFF_STRATEGY_EXPONENTIAL_BACKOFF；_NopRetryDaoConstants.java:59,64
///   ——FIXED_INTERVAL=1 / EXPONENTIAL_BACKOFF=2。
///
/// 投影裁决：null → default_policy() 缺省（bean 未设置字段按实体缺省
/// 语义落策略面——toPolicy 投影）；管理标识面仅承载不参与策略计算。

///|
/// INV-R6 输入 bean struct（NopRetryPolicyInputBean PROP 梯闭集投影；
/// 可空面 = 上游 Integer/Long/Double wrapper）。backoff_strategy 取上游
/// dao int 闭集 1/2（_NopRetryDaoConstants），None = 未设置。
#derive(Eq)
#derive(Debug)
pub(all) struct RetryPolicyInput {
  sid : String
  namespace_id : String
  group_id : String
  name : String
  status : String
  immediate_retry_count : Int32?
  immediate_retry_interval_ms : Int64?
  max_retry_count : Int32?
  backoff_strategy : Int32?
  initial_interval_ms : Int64?
  max_interval_ms : Int64?
  jitter_ratio : Double?
  deadline_timeout_ms : Int64?
  block_strategy : String?
}

///|
/// INV-R6 全空 bean（CRUD 新建入参投影）：管理标识空串、策略字段全 None。
pub fn RetryPolicyInput::empty(
  sid~ : String = "",
  group_id~ : String = "",
  name~ : String = "",
) -> RetryPolicyInput {
  {
    sid,
    namespace_id: "",
    group_id,
    name,
    status: "",
    immediate_retry_count: None,
    immediate_retry_interval_ms: None,
    max_retry_count: None,
    backoff_strategy: None,
    initial_interval_ms: None,
    max_interval_ms: None,
    jitter_ratio: None,
    deadline_timeout_ms: None,
    block_strategy: None,
  }
}

///|
/// INV-R6 bean → 策略面（toPolicy 投影）：None 字段 → default_policy()
/// 缺省（backoffStrategy 缺省 EXPONENTIAL_BACKOFF，:26-27）；非法
/// backoff_strategy 码（非 1/2）→ EBadConfig fail-loud。
pub fn policy_from_input(
  input : RetryPolicyInput,
) -> RetryPolicy raise RetryError {
  let def = default_policy()
  let strategy : BackoffStrategy = match input.backoff_strategy {
    None => def.backoff_strategy
    Some(1) => FixedInterval
    Some(2) => ExponentialBackoff
    Some(code) =>
      raise EBadConfig(
        "backoff_strategy must be 1(FIXED_INTERVAL) or 2(EXPONENTIAL_BACKOFF), got \{code}",
      )
  }
  {
    immediate_retry_count: match input.immediate_retry_count {
      Some(v) => v
      None => def.immediate_retry_count
    },
    immediate_retry_interval_ms: match input.immediate_retry_interval_ms {
      Some(v) => v
      None => def.immediate_retry_interval_ms
    },
    max_retry_count: match input.max_retry_count {
      Some(v) => v
      None => def.max_retry_count
    },
    backoff_strategy: strategy,
    initial_interval_ms: match input.initial_interval_ms {
      Some(v) => v
      None => def.initial_interval_ms
    },
    max_interval_ms: match input.max_interval_ms {
      Some(v) => v
      None => def.max_interval_ms
    },
    jitter_ratio: match input.jitter_ratio {
      Some(v) => v
      None => def.jitter_ratio
    },
    deadline_timeout_ms: match input.deadline_timeout_ms {
      Some(v) => v
      None => def.deadline_timeout_ms
    },
    block_strategy: match input.block_strategy {
      Some(v) => v
      None => def.block_strategy
    },
  }
}
