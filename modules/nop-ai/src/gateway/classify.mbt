/// classify.mbt：错误规范化分类 + 可切换决策（裁决 1 封闭面）。
///
/// 上游锚（path@commit 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045）：
/// - nop-ai-api/src/main/java/io/nop/ai/api/chat/ErrorClassification.java（7 值枚举逐字）
/// - nop-ai-core/src/main/java/io/nop/ai/core/reliability/LlmErrorClassifier.java（映射规则）
/// - nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/ChatServiceFailoverAdapter.java
///   （isSwitchable :536-542 / classifyResponse :548 / DEFAULT_RETRY_BUDGET=2 :74）
/// - nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/FailoverConstants.java（HTTP 区间常量）

///|
/// LLM 错误规范化分类（7 值逐字，纯词汇枚举）。
/// 零回归红线：QUOTA_EXCEEDED / AUTH_INVALID / CACHE_STATE_LOST 默认不可达，
/// 仅经 errorMappings 配置到达（枚举 javadoc 实态）。
#derive(Eq, Debug)
pub(all) enum ErrorClassification {
  TRANSIENT
  NON_TRANSIENT
  RATE_LIMITED
  QUOTA_EXCEEDED
  AUTH_INVALID
  CACHE_STATE_LOST
  OVERLOADED
}

///|
/// 异常形态输入（Java cause 链解包投影：超时标记 vs 其余未知异常）。
#derive(Eq, Debug)
pub(all) enum ExceptionKind {
  /// NopTimeoutException / SocketTimeoutException / InterruptedIOException（解包后）
  Timeout
  /// 其余未知异常（无 HTTP 状态信号）
  Unknown
}

///|
/// HTTP 区间常量（FailoverConstants.java 逐字）。
pub const HTTP_TOO_MANY_REQUESTS = 429

///|
pub const HTTP_SERVER_ERROR_MIN = 500

///|
pub const HTTP_SERVER_ERROR_MAX = 600

///|
pub const HTTP_CLIENT_ERROR_MIN = 400

///|
pub const HTTP_CLIENT_ERROR_MAX = 500

///|
/// 重试预算默认值（ChatServiceFailoverAdapter.DEFAULT_RETRY_BUDGET 逐字）。
pub const DEFAULT_RETRY_BUDGET = 2

///|
/// 纯分类函数（映射规则按裁决表）：
/// 1. errorMappings 配置键（HTTP 状态十进制文本，如 "402"/"401"/"409"）优先——
///    QUOTA_EXCEEDED / AUTH_INVALID / CACHE_STATE_LOST 唯一到达路径；
/// 2. Timeout 形 → TRANSIENT；
/// 3. 429 → RATE_LIMITED；5xx → TRANSIENT；400-499 → NON_TRANSIENT（含 401/403 默认启发式）；
/// 4. null error（无状态、无异常形态）→ NON_TRANSIENT；
/// 5. 其余未知 → TRANSIENT（fail-open）。
pub fn classify_error(
  http_status~ : Int32? = None,
  exception_kind~ : ExceptionKind? = None,
  error_mappings~ : Map[String, ErrorClassification] = Map([]),
) -> ErrorClassification {
  // ① 配置映射优先（config-only 分类的唯一通道）
  match http_status {
    Some(status) =>
      match error_mappings.get(status.to_string()) {
        Some(cls) => return cls
        None => ()
      }
    None => ()
  }
  // ② 显式超时 → TRANSIENT
  match exception_kind {
    Some(Timeout) => return TRANSIENT
    Some(Unknown) => ()
    None => ()
  }
  // ③ 状态码启发式
  match http_status {
    Some(status) => {
      if status == HTTP_TOO_MANY_REQUESTS {
        return RATE_LIMITED
      }
      if status >= HTTP_SERVER_ERROR_MIN && status < HTTP_SERVER_ERROR_MAX {
        return TRANSIENT
      }
      if status >= HTTP_CLIENT_ERROR_MIN && status < HTTP_CLIENT_ERROR_MAX {
        return NON_TRANSIENT
      }
    }
    None => ()
  }
  // ④ null error → NON_TRANSIENT（无错误可分类 → 不重试）
  if http_status is None && exception_kind is None {
    return NON_TRANSIENT
  }
  // ⑤ 未知 → TRANSIENT（fail-open；功能策略仍可用预算封顶）
  TRANSIENT
}

///|
/// 响应级分类（ChatServiceFailoverAdapter.classifyResponse :548 投影）：
/// errorClassification 字段优先 → 无分类错误响应按 httpStatus 启发式（与 classify_error
/// 一致，errorMappings 不参与响应面）→ 均无 → NON_TRANSIENT。
pub fn classify_response(
  error_classification~ : ErrorClassification? = None,
  http_status~ : Int32? = None,
) -> ErrorClassification {
  match error_classification {
    Some(cls) => return cls
    None => ()
  }
  match http_status {
    Some(status) => {
      if status == HTTP_TOO_MANY_REQUESTS {
        return RATE_LIMITED
      }
      if status >= HTTP_SERVER_ERROR_MIN && status < HTTP_SERVER_ERROR_MAX {
        return TRANSIENT
      }
      if status >= HTTP_CLIENT_ERROR_MIN && status < HTTP_CLIENT_ERROR_MAX {
        return NON_TRANSIENT
      }
    }
    None => ()
  }
  NON_TRANSIENT
}

///|
/// 可切换判定（ChatServiceFailoverAdapter.isSwitchable :536-542 逐字集）：
/// { QUOTA_EXCEEDED, AUTH_INVALID, RATE_LIMITED, TRANSIENT, OVERLOADED }。
/// NON_TRANSIENT / CACHE_STATE_LOST 不切换、不消耗预算（fail 直接返回）。
pub fn is_switchable(cls : ErrorClassification) -> Bool {
  cls == QUOTA_EXCEEDED ||
  cls == AUTH_INVALID ||
  cls == RATE_LIMITED ||
  cls == TRANSIENT ||
  cls == OVERLOADED
}

///|
/// 编排决策（事实判断→策略判断解耦的投影）：
/// 可切换 → SwitchCandidate（消耗预算）；不可切换 → StopNoBudget（不消耗预算直接失败）。
#derive(Eq, Debug)
pub(all) enum FailoverAction {
  SwitchCandidate
  StopNoBudget
}

///|
pub fn failover_action(cls : ErrorClassification) -> FailoverAction {
  if is_switchable(cls) {
    SwitchCandidate
  } else {
    StopNoBudget
  }
}

///|
/// 预算记账：返回剩余重试额度；耗尽（剩余 <= 0）由调用方 fail-loud
/// （ERetryBudgetExhausted 携带末次错误——无静默跳过契约）。
pub fn budget_remaining(
  budget~ : Int32 = DEFAULT_RETRY_BUDGET,
  attempts_used~ : Int32,
) -> Int32 {
  let remaining = budget - attempts_used
  if remaining < 0 {
    0
  } else {
    remaining
  }
}
