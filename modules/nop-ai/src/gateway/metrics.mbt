/// metrics.mbt：failover 指标名封闭集 + 文本投影（裁决 1 封闭面）。
///
/// 上游锚：nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/FailoverMetricsImpl.java
/// :38-117 + FailoverConstants.java:14-35。指标落点 = 文本投影（宿主 metrics 后端，
/// Deferred 裁决行）；观测面独立于控制面——记录异常不外泄为业务错误（文本投影天然满足）。
/// accountKey 掩码投影（F-AI4-1：保留可区分性，不暴露密钥本体）。

///|
/// request property 键封闭集（FailoverConstants.java 逐字）。
pub const PROP_PROVIDER = "nop.ai.gateway.failover.provider"

///|
pub const PROP_MODEL = "nop.ai.gateway.failover.model"

///|
pub const PROP_ACCOUNT_KEY = "nop.ai.gateway.failover.accountKey"

///|
pub const PROP_API_STYLE = "nop.ai.gateway.failover.apiStyle"

///|
pub const PROP_STREAM = "nop.ai.gateway.failover.stream"

///|
pub const PROP_ATTEMPT = "nop.ai.gateway.failover.attempt"

///|
pub const PROP_ACTIVE = "nop.ai.gateway.failover.active"

///|
/// context attr：本轮共享 router（ATTR_ROUTER 逐字）。
pub const ATTR_ROUTER = "nop.ai.gateway.failover.router"

///|
/// 12 counter 名封闭集（FailoverMetricsImpl.java 逐字）。
pub const METRIC_SWITCH_TOTAL = "nop.ai.gateway.failover.switch.total"

///|
pub const METRIC_RESUBSCRIBE_TOTAL = "nop.ai.gateway.failover.resubscribe.total"

///|
pub const METRIC_CIRCUIT_TRANSITION_TOTAL = "nop.ai.gateway.failover.circuit-transition.total"

///|
pub const METRIC_COOLDOWN_TOTAL = "nop.ai.gateway.failover.cooldown.total"

///|
pub const METRIC_REQUEST_SUCCESS_TOTAL = "nop.ai.gateway.failover.request-success.total"

///|
pub const METRIC_REQUEST_FAILURE_TOTAL = "nop.ai.gateway.failover.request-failure.total"

///|
pub const METRIC_SATURATION_TOTAL = "nop.ai.gateway.failover.saturation.total"

///|
pub const METRIC_CONCURRENCY_ACQUIRE_TOTAL = "nop.ai.gateway.failover.concurrency-acquire.total"

///|
pub const METRIC_CONCURRENCY_RELEASE_TOTAL = "nop.ai.gateway.failover.concurrency-release.total"

///|
pub const METRIC_TAKEOVER_TOTAL = "nop.ai.gateway.failover.takeover.total"

///|
pub const METRIC_DEGRADED_TOTAL = "nop.ai.gateway.failover.degraded.total"

///|
pub const METRIC_STREAM_ELEMENT_TOTAL = "nop.ai.gateway.failover.stream-element.total"

///|
/// timer 名（FailoverMetricsImpl.requestTimer 逐字）。
pub const METRIC_REQUEST_DURATION = "nop.ai.gateway.failover.request.duration"

///|
/// accountKey 掩码（maskAccount 投影：null/空 → 空串；len<=4 → "***"；
/// 其余 → 前 4 位 + "***(" + len + ")"）。
pub fn mask_account(account_key~ : String? = None) -> String {
  match account_key {
    None => ""
    Some(key) =>
      if key == "" {
        ""
      } else if key.length() <= 4 {
        "***"
      } else {
        key[0:4].to_owned() + "***(" + key.length().to_string() + ")"
      }
  }
}

///|
/// null 维度标签规范化（nvl 投影：null → 空串）。
pub fn nvl(value~ : String? = None) -> String {
  match value {
    None => ""
    Some(v) => v
  }
}

///|
/// request property 键构造器（7 键 + attr router 全集；None → "" 规范化）。
pub fn failover_props(
  provider~ : String? = None,
  model~ : String? = None,
  account_key~ : String? = None,
  api_style~ : String? = None,
  stream~ : Bool? = None,
  attempt~ : Int32? = None,
  active~ : Bool? = None,
) -> Map[String, String] {
  let props : Map[String, String] = Map([])
  props["provider"] = nvl(value=provider)
  props["model"] = nvl(value=model)
  props["accountKey"] = mask_account(account_key~)
  props["apiStyle"] = nvl(value=api_style)
  props["stream"] = match stream {
    Some(true) => "true"
    Some(false) => "false"
    None => ""
  }
  props["attempt"] = match attempt {
    Some(n) => n.to_string()
    None => ""
  }
  props["active"] = match active {
    Some(true) => "true"
    Some(false) => "false"
    None => ""
  }
  props
}

///|
/// 文本投影 sink：每条记录落一行 "counter:<name> k=v k=v" / "timer:<name> k=v k=v ms=<n>"
/// （键按字典序输出保证确定性；掩码由调用方经 failover_props/mask_account 承担）。
pub(all) struct MetricsProjection {
  lines : Array[String]
}

///|
pub fn MetricsProjection::new() -> MetricsProjection {
  { lines: [], }
}

///|
/// 已投影行数。
pub fn MetricsProjection::line_count(self : MetricsProjection) -> Int32 {
  self.lines.length()
}

///|
/// 只读行视图（防御拷贝）。
pub fn MetricsProjection::lines_view(self : MetricsProjection) -> Array[String] {
  let out : Array[String] = []
  for line in self.lines {
    out.push(line)
  }
  out
}

///|
/// 码元字典序比较（工具链事实：String `>` / `String::compare` 均非纯字典序——长度优先，
/// WI5 先例实测；本投影以 charcode_at 逐码元比较自承载）。
fn key_less(a : String, b : String) -> Bool {
  let len_a = a.length()
  let len_b = b.length()
  let n = if len_a < len_b { len_a } else { len_b }
  for i in 0..<n {
    // String 索引 = UTF-16 码元（UInt16）
    let ca = a[i].to_int()
    let cb = b[i].to_int()
    if ca != cb {
      return ca < cb
    }
  }
  len_a < len_b
}

///|
/// 键字典序排列（小 n 插入排序；MoonBit Map 迭代序不保证确定）。
fn sorted_keys(props : Map[String, String]) -> Array[String] {
  let keys : Array[String] = []
  for key, _ in props {
    keys.push(key)
  }
  for i in 1..<keys.length() {
    let key = keys[i]
    let mut j = i - 1
    while j >= 0 && key_less(key, keys[j]) {
      keys[j + 1] = keys[j]
      j = j - 1
    }
    keys[j + 1] = key
  }
  keys
}

///|
fn format_labels(props : Map[String, String]) -> String {
  let buf = StringBuilder()
  for key in sorted_keys(props) {
    match props.get(key) {
      Some(value) => {
        buf.write_string(" ")
        buf.write_string(key)
        buf.write_string("=")
        buf.write_string(value)
      }
      None => ()
    }
  }
  buf.to_string()
}

///|
/// counter 记录（文本投影）。
pub fn MetricsProjection::counter(
  self : MetricsProjection,
  name~ : String,
  props~ : Map[String, String] = Map([]),
) -> Unit {
  self.lines.push("counter:" + name + format_labels(props))
}

///|
/// timer 记录（文本投影，毫秒值内联）。
pub fn MetricsProjection::timer(
  self : MetricsProjection,
  name~ : String,
  duration_ms~ : Int32,
  props~ : Map[String, String] = Map([]),
) -> Unit {
  self.lines.push(
    "timer:" + name + format_labels(props) + " ms=" + duration_ms.to_string(),
  )
}

///|
/// IFailoverMetrics 十二事件面投影（onSwitchAttempt..onStreamElementConverted）：
/// 计数名/维度键逐字对齐 FailoverMetricsImpl。
pub fn MetricsProjection::on_switch(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  account_key~ : String? = None,
) -> Unit {
  self.counter(name=METRIC_SWITCH_TOTAL, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
  })
}

///|
pub fn MetricsProjection::on_resubscribe(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  account_key~ : String? = None,
) -> Unit {
  self.counter(name=METRIC_RESUBSCRIBE_TOTAL, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
  })
}

///|
pub fn MetricsProjection::on_circuit_transition(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  to_state~ : CircuitState,
) -> Unit {
  self.counter(name=METRIC_CIRCUIT_TRANSITION_TOTAL, props={
    "provider": provider,
    "model": model,
    "to-state": match to_state {
      CLOSED => "CLOSED"
      OPEN => "OPEN"
      HALF_OPEN => "HALF_OPEN"
    },
  })
}

///|
pub fn MetricsProjection::on_cooldown(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  cooldown_type~ : CooldownEventType,
) -> Unit {
  self.counter(name=METRIC_COOLDOWN_TOTAL, props={
    "provider": provider,
    "model": model,
    "type": match cooldown_type {
      STARTED => "started"
      REJECTED => "rejected"
      PROBE_REJECTED => "probe_rejected"
    },
  })
}

///|
pub fn MetricsProjection::on_request_success(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  account_key~ : String? = None,
  duration_ms~ : Int32,
) -> Unit {
  self.counter(name=METRIC_REQUEST_SUCCESS_TOTAL, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
  })
  self.timer(name=METRIC_REQUEST_DURATION, duration_ms~, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
    "outcome": "success",
  })
}

///|
pub fn MetricsProjection::on_request_failure(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  account_key~ : String? = None,
  duration_ms~ : Int32,
) -> Unit {
  self.counter(name=METRIC_REQUEST_FAILURE_TOTAL, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
  })
  self.timer(name=METRIC_REQUEST_DURATION, duration_ms~, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
    "outcome": "failure",
  })
}

///|
pub fn MetricsProjection::on_saturation(
  self : MetricsProjection,
  provider~ : String,
  model_class~ : String,
) -> Unit {
  self.counter(name=METRIC_SATURATION_TOTAL, props={
    "provider": provider,
    "model-class": model_class,
  })
}

///|
pub fn MetricsProjection::on_concurrency_acquire(
  self : MetricsProjection,
  provider~ : String,
  account_key~ : String? = None,
) -> Unit {
  self.counter(name=METRIC_CONCURRENCY_ACQUIRE_TOTAL, props={
    "provider": provider,
    "account": mask_account(account_key~),
  })
}

///|
pub fn MetricsProjection::on_concurrency_release(
  self : MetricsProjection,
  provider~ : String,
  account_key~ : String? = None,
) -> Unit {
  self.counter(name=METRIC_CONCURRENCY_RELEASE_TOTAL, props={
    "provider": provider,
    "account": mask_account(account_key~),
  })
}

///|
pub fn MetricsProjection::on_takeover(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  account_key~ : String? = None,
) -> Unit {
  self.counter(name=METRIC_TAKEOVER_TOTAL, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
  })
}

///|
pub fn MetricsProjection::on_degraded_termination(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  account_key~ : String? = None,
) -> Unit {
  self.counter(name=METRIC_DEGRADED_TOTAL, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
  })
}

///|
pub fn MetricsProjection::on_stream_element_converted(
  self : MetricsProjection,
  provider~ : String,
  model~ : String,
  account_key~ : String? = None,
) -> Unit {
  self.counter(name=METRIC_STREAM_ELEMENT_TOTAL, props={
    "provider": provider,
    "model": model,
    "account": mask_account(account_key~),
  })
}
