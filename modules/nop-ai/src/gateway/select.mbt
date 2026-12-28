/// select.mbt：账号/渠道选择策略（裁决 1 封闭面）。
///
/// 上游锚：nop-ai-gateway/src/main/java/io/nop/ai/gateway/routing/DefaultSelectionStrategy.java
/// （声明序遍历；跳过规则；权威 allowCall 复查；全跳过 = null 调用方 fail-loud；
/// 跳过不记失败——失败记账归编排层）。
///
/// 偏差声明：上游 `health == null` fail-fast（ERR_AI_AGENT_INVALID_ARG）在本工具链
/// 不可表达——trait 对象参数非空类型化，null 通道由类型系统消灭（README 降级表载）。
/// 上游候选对象身份比较投影为 String 键等值比较。

///|
/// 候选健康视图投影（CandidateHealth）。
#derive(Eq, Debug)
pub(all) struct CandidateHealth {
  /// 并发饱和（isConcurrencySaturated）
  concurrency_saturated : Bool
  /// 熔断可用（isAvailable）
  breaker_available : Bool
  /// allowCall 投影（isAllowCall，非权威）
  allow_call_projection : Bool
}

///|
/// 健康视图端口（IModelClassHealth 投影）：healthOf 查询面 + 权威状态迁移 allowCall。
pub(open) trait SelectionHealth {
  fn health_of(self : Self, candidate_key : String) -> CandidateHealth
  /// 权威复查：OPEN 冷却期满候选经此恢复可达（HALF_OPEN 放行探活）；探针在飞/冷却未满
  /// → false。选中后、返回前的唯一调用点。
  fn allow_call(self : Self, candidate_key : String) -> Bool
}

///|
/// 选择策略端口（ISelectionStrategy 投影）：pluggable——返回 None = 无可用候选，
/// 调用方 fail-loud（select_or_fail）。attempted 以 Map[String, Bool] 承载（Set 等值面）。
pub(open) trait SelectionStrategy {
  fn select(
    self : Self,
    request_key : String,
    candidates : Array[String],
    health : &SelectionHealth,
    attempted : Map[String, Bool],
  ) -> String?
}

///|
/// 默认策略（DefaultSelectionStrategy 单变体承载——零字段 struct 构造不可用，WI3 先例族）。
/// 声明序遍历：跳过本轮已尝试 → 跳过并发饱和 → 跳过熔断不可用且投影 false →
/// 权威 allowCall 复查失败跳过 → 返回首个通过者；全跳过 = None。
/// 跳过不记失败（无失败记账副作用）。
pub(all) enum DeclarationOrderStrategy {
  DeclarationOrder
}

///|
pub impl SelectionStrategy for DeclarationOrderStrategy with fn select(
  self,
  request_key : String,
  candidates : Array[String],
  health : &SelectionHealth,
  attempted : Map[String, Bool],
) -> String? {
  ignore(self)
  ignore(request_key)
  for candidate_key in candidates {
    // 跳过本轮已尝试
    match attempted.get(candidate_key) {
      Some(_) => continue
      None => ()
    }
    let h = health.health_of(candidate_key)
    // 并发饱和：跳过（不记失败）
    if h.concurrency_saturated {
      continue
    }
    // 熔断 OPEN 且 allowCall 投影 false：跳过（不记失败）
    if !h.breaker_available && !h.allow_call_projection {
      continue
    }
    // 权威状态迁移 allowCall 复查（选中后、返回前的唯一调用点）
    if !health.allow_call(candidate_key) {
      continue
    }
    return Some(candidate_key)
  }
  None
}

///|
/// fail-loud 门面：策略返回 None → raise ENoCandidate（携带请求键定位文本）。
pub fn select_or_fail(
  strategy~ : &SelectionStrategy,
  request_key~ : String,
  candidates~ : Array[String],
  health~ : &SelectionHealth,
  attempted~ : Map[String, Bool],
) -> String raise AiError {
  match strategy.select(request_key, candidates, health, attempted) {
    Some(candidate_key) => candidate_key
    None =>
      raise ENoCandidate(
        "request=" +
        request_key +
        " candidates=" +
        candidates.length().to_string(),
      )
  }
}
