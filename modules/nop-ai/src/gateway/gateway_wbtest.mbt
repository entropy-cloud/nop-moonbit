/// gateway 包白盒测试：分类矩阵 / 熔断迁移表+探活独占 / 选择策略序+复查+fail-loud /
/// 窗口两分支+N·T 边界先到者越窗 / 指标名与键投影逐字。

///|
/// 可控单调时钟（注入 Int 毫秒；单元素 Array 承载可变面）。
fn make_clock() -> (Array[Int32], () -> Int32) {
  let now : Array[Int32] = [0]
  (now, fn() { now[0] })
}

///|
fn clock_tick(now : Array[Int32], ms : Int32) -> Unit {
  now[0] = now[0] + ms
}

///|
fn catch_ai(body : () -> Unit raise AiError) -> AiError? {
  try {
    let _ = body()
    None
  } catch {
    err => Some(err)
  }
}

///|
///==== 错误分类矩阵（裁决 1 映射表逐行）====

///|
test "timeout -> TRANSIENT" {
  assert_eq(classify_error(exception_kind=Some(Timeout)), TRANSIENT)
}

///|
test "429 -> RATE_LIMITED" {
  assert_eq(classify_error(http_status=Some(429)), RATE_LIMITED)
  assert_eq(
    classify_response(http_status=Some(HTTP_TOO_MANY_REQUESTS)),
    RATE_LIMITED,
  )
}

///|
test "5xx -> TRANSIENT (500/503/599 in; 600 out-of-range falls open to TRANSIENT)" {
  assert_eq(classify_error(http_status=Some(500)), TRANSIENT)
  assert_eq(classify_error(http_status=Some(503)), TRANSIENT)
  assert_eq(classify_error(http_status=Some(599)), TRANSIENT)
  assert_eq(classify_error(http_status=Some(600)), TRANSIENT)
}

///|
test "400-499 -> NON_TRANSIENT (含 401/403 默认启发式)" {
  assert_eq(classify_error(http_status=Some(400)), NON_TRANSIENT)
  assert_eq(classify_error(http_status=Some(401)), NON_TRANSIENT)
  assert_eq(classify_error(http_status=Some(403)), NON_TRANSIENT)
  assert_eq(classify_error(http_status=Some(404)), NON_TRANSIENT)
  assert_eq(classify_error(http_status=Some(499)), NON_TRANSIENT)
}

///|
test "null error -> NON_TRANSIENT" {
  assert_eq(classify_error(), NON_TRANSIENT)
  assert_eq(classify_response(), NON_TRANSIENT)
  assert_eq(
    classify_response(error_classification=None, http_status=None),
    NON_TRANSIENT,
  )
}

///|
test "unknown exception -> TRANSIENT (fail-open)" {
  assert_eq(classify_error(exception_kind=Some(Unknown)), TRANSIENT)
}

///|
test "errorMappings config-only categories reachable (402/401/409)" {
  let mappings = Map::from_array([
    ("402", QUOTA_EXCEEDED),
    ("401", AUTH_INVALID),
    ("409", CACHE_STATE_LOST),
  ])
  assert_eq(
    classify_error(http_status=Some(402), error_mappings=mappings),
    QUOTA_EXCEEDED,
  )
  assert_eq(
    classify_error(http_status=Some(401), error_mappings=mappings),
    AUTH_INVALID,
  )
  assert_eq(
    classify_error(http_status=Some(409), error_mappings=mappings),
    CACHE_STATE_LOST,
  )
  // 无映射时同一状态走默认启发式（零回归红线：默认不可达）
  assert_eq(classify_error(http_status=Some(402)), NON_TRANSIENT)
  // 配置映射优先于超时信号（配置先裁决）
  assert_eq(
    classify_error(
      http_status=Some(402),
      exception_kind=Some(Timeout),
      error_mappings=mappings,
    ),
    QUOTA_EXCEEDED,
  )
  // 无映射键的状态不受配置影响
  assert_eq(
    classify_error(http_status=Some(500), error_mappings=mappings),
    TRANSIENT,
  )
}

///|
test "switchable set is exactly the adjudicated five" {
  assert_true(is_switchable(QUOTA_EXCEEDED))
  assert_true(is_switchable(AUTH_INVALID))
  assert_true(is_switchable(RATE_LIMITED))
  assert_true(is_switchable(TRANSIENT))
  assert_true(is_switchable(OVERLOADED))
  assert_false(is_switchable(NON_TRANSIENT))
  assert_false(is_switchable(CACHE_STATE_LOST))
  // NON_TRANSIENT / CACHE_STATE_LOST：不切换、不消耗预算
  assert_eq(failover_action(NON_TRANSIENT), StopNoBudget)
  assert_eq(failover_action(CACHE_STATE_LOST), StopNoBudget)
  assert_eq(failover_action(TRANSIENT), SwitchCandidate)
  assert_eq(failover_action(OVERLOADED), SwitchCandidate)
}

///|
test "retry budget default 2, clamp at zero" {
  assert_eq(DEFAULT_RETRY_BUDGET, 2)
  assert_eq(budget_remaining(attempts_used=0), 2)
  assert_eq(budget_remaining(attempts_used=1), 1)
  assert_eq(budget_remaining(attempts_used=2), 0)
  assert_eq(budget_remaining(attempts_used=5), 0)
}

///|
test "classify_response: field first, then status heuristic, else NON_TRANSIENT" {
  // errorClassification 字段优先（覆盖状态启发式）
  assert_eq(
    classify_response(
      error_classification=Some(AUTH_INVALID),
      http_status=Some(500),
    ),
    AUTH_INVALID,
  )
  // 无分类字段 → httpStatus 启发式
  assert_eq(classify_response(http_status=Some(502)), TRANSIENT)
  assert_eq(classify_response(http_status=Some(400)), NON_TRANSIENT)
  assert_eq(classify_response(http_status=Some(429)), RATE_LIMITED)
  // 均无 → NON_TRANSIENT
  assert_eq(classify_response(error_classification=None), NON_TRANSIENT)
}

///|
///==== 熔断状态机：迁移全表 + 探活独占 ====

///|
test "CLOSED -> OPEN at threshold (STARTED), below threshold stays CLOSED" {
  let (_, clock) = make_clock()
  let breaker = CircuitBreaker::new(
    failure_threshold=3,
    cooldown_ms=100,
    clock~,
  )
  assert_eq(breaker.state(), CLOSED)
  breaker.record_failure()
  breaker.record_failure()
  assert_eq(breaker.state(), CLOSED)
  assert_eq(breaker.cooldown_events(), [])
  breaker.record_failure()
  assert_eq(breaker.state(), OPEN)
  assert_eq(breaker.cooldown_events(), [STARTED])
}

///|
test "OPEN rejects before cooldown (REJECTED)" {
  let (now, clock) = make_clock()
  let breaker = CircuitBreaker::new(
    failure_threshold=1,
    cooldown_ms=100,
    clock~,
  )
  breaker.record_failure()
  assert_eq(breaker.state(), OPEN)
  clock_tick(now, 99)
  assert_false(breaker.allow_call())
  assert_eq(breaker.cooldown_events(), [STARTED, REJECTED])
}

///|
test "lazy probe after cooldown: OPEN -> HALF_OPEN, probe allowed" {
  let (now, clock) = make_clock()
  let breaker = CircuitBreaker::new(
    failure_threshold=1,
    cooldown_ms=100,
    clock~,
  )
  breaker.record_failure()
  clock_tick(now, 100)
  assert_true(breaker.allow_call())
  assert_eq(breaker.state(), HALF_OPEN)
  assert_true(breaker.probe_in_flight())
}

///|
test "probe success -> CLOSED, failure counter cleared" {
  let (now, clock) = make_clock()
  let breaker = CircuitBreaker::new(
    failure_threshold=2,
    cooldown_ms=100,
    clock~,
  )
  breaker.record_failure()
  breaker.record_failure()
  clock_tick(now, 100)
  let _ = breaker.allow_call()
  breaker.record_success()
  assert_eq(breaker.state(), CLOSED)
  assert_false(breaker.probe_in_flight())
  // 失败计数清零：再失败一次不迁移（阈值 2）
  breaker.record_failure()
  assert_eq(breaker.state(), CLOSED)
}

///|
test "probe failure -> OPEN, cooldown restarted (STARTED)" {
  let (now, clock) = make_clock()
  let breaker = CircuitBreaker::new(
    failure_threshold=1,
    cooldown_ms=100,
    clock~,
  )
  breaker.record_failure()
  clock_tick(now, 100)
  let _ = breaker.allow_call()
  breaker.record_failure()
  assert_eq(breaker.state(), OPEN)
  assert_eq(breaker.cooldown_events(), [STARTED, STARTED])
  // 冷却重启：clock 未再前进 → 仍拒绝
  assert_false(breaker.allow_call())
  assert_eq(breaker.cooldown_events(), [STARTED, STARTED, REJECTED])
}

///|
test "probe exclusivity: second concurrent caller PROBE_REJECTED" {
  let (now, clock) = make_clock()
  let breaker = CircuitBreaker::new(
    failure_threshold=1,
    cooldown_ms=100,
    clock~,
  )
  breaker.record_failure()
  clock_tick(now, 100)
  assert_true(breaker.allow_call())
  // 探活在飞：HALF_OPEN 下并发调用者按 OPEN 拒绝（内部原语，非第四公共态）
  assert_false(breaker.allow_call())
  assert_eq(breaker.state(), HALF_OPEN)
  assert_eq(breaker.cooldown_events(), [STARTED, PROBE_REJECTED])
}

///|
test "breaker bad config fails loud (EBadConfig)" {
  let (_, clock) = make_clock()
  let caught = catch_ai(fn() raise AiError {
    let _ = CircuitBreaker::new(failure_threshold=0, cooldown_ms=100, clock~)
  })
  assert_eq(caught, Some(EBadConfig("failure_threshold must be > 0")))
}

///|
///==== 选择策略：声明序 + 跳过规则 + 权威复查 + fail-loud + pluggable ====

///|
/// 可控健康视图 stub。
struct StubHealth {
  healths : Map[String, CandidateHealth]
  allow_calls : Map[String, Bool]
  recheck_log : Array[String]
}

///|
impl SelectionHealth for StubHealth with fn health_of(
  self : StubHealth,
  candidate_key : String,
) -> CandidateHealth {
  match self.healths.get(candidate_key) {
    Some(h) => h
    None => healthy()
  }
}

///|
impl SelectionHealth for StubHealth with fn allow_call(
  self : StubHealth,
  candidate_key : String,
) -> Bool {
  self.recheck_log.push(candidate_key)
  match self.allow_calls.get(candidate_key) {
    Some(ok) => ok
    None => true
  }
}

///|
/// 备选策略：总是返回首个未尝试候选（可插拔面证明；单变体 enum 承载——零字段 struct
/// 构造不可用，WI3 先例族）。
enum AlwaysFirstStrategy {
  AlwaysFirst
}

///|
impl SelectionStrategy for AlwaysFirstStrategy with fn select(
  self : AlwaysFirstStrategy,
  request_key : String,
  candidates : Array[String],
  health : &SelectionHealth,
  attempted : Map[String, Bool],
) -> String? {
  ignore(self)
  ignore(request_key)
  ignore(health)
  for candidate_key in candidates {
    match attempted.get(candidate_key) {
      Some(_) => continue
      None => return Some(candidate_key)
    }
  }
  None
}

///|
fn healthy() -> CandidateHealth {
  {
    concurrency_saturated: false,
    breaker_available: true,
    allow_call_projection: true,
  }
}

///|
test "declaration order: first healthy candidate wins" {
  let health = StubHealth::{
    healths: Map([]),
    allow_calls: Map([]),
    recheck_log: [],
  }
  let picked = SelectionStrategy::select(
    DeclarationOrder,
    "req-1",
    ["a", "b", "c"],
    health,
    Map([]),
  )
  assert_eq(picked, Some("a"))
}

///|
test "skip attempted, saturated, breaker-unavailable-projection candidates" {
  let health = StubHealth::{
    healths: Map::from_array([
      ("b", { ..healthy(), concurrency_saturated: true, }),
      (
        "c",
        { ..healthy(), breaker_available: false, allow_call_projection: false, },
      ),
    ]),
    allow_calls: Map([]),
    recheck_log: [],
  }
  let attempted = Map::from_array([("a", true)])
  let picked = SelectionStrategy::select(
    DeclarationOrder,
    "req-2",
    ["a", "b", "c", "d"],
    health,
    attempted,
  )
  assert_eq(picked, Some("d"))
}

///|
test "authoritative allowCall recheck: stale projection true, authority false -> skip" {
  let health = StubHealth::{
    healths: Map::from_array([("a", healthy())]),
    allow_calls: Map::from_array([("a", false), ("b", true)]),
    recheck_log: [],
  }
  let picked = SelectionStrategy::select(
    DeclarationOrder,
    "req-3",
    ["a", "b"],
    health,
    Map([]),
  )
  assert_eq(picked, Some("b"))
  // 权威复查只对通过前置跳过规则的候选发生（a 被复查拒绝，b 被复查后入选）
  assert_eq(health.recheck_log, ["a", "b"])
}

///|
test "recheck revives cooled-open candidate (projection true path)" {
  let health = StubHealth::{
    healths: Map::from_array([
      (
        "open-candidate",
        {
          breaker_available: false,
          allow_call_projection: true,
          concurrency_saturated: false,
        },
      ),
    ]),
    allow_calls: Map::from_array([("open-candidate", true)]),
    recheck_log: [],
  }
  let picked = SelectionStrategy::select(
    DeclarationOrder,
    "req-4",
    ["open-candidate"],
    health,
    Map([]),
  )
  assert_eq(picked, Some("open-candidate"))
}

///|
test "all skipped -> None; select_or_fail raises ENoCandidate" {
  let health = StubHealth::{
    healths: Map::from_array([
      (
        "a",
        {
          breaker_available: false,
          allow_call_projection: false,
          concurrency_saturated: false,
        },
      ),
    ]),
    allow_calls: Map([]),
    recheck_log: [],
  }
  let picked = SelectionStrategy::select(
    DeclarationOrder,
    "req-5",
    ["a"],
    health,
    Map([]),
  )
  assert_eq(picked, None)
  let caught = catch_ai(fn() raise AiError {
    let _ = select_or_fail(
      strategy=DeclarationOrder,
      request_key="req-5",
      candidates=["a"],
      health~,
      attempted=Map([]),
    )
  })
  assert_true(caught is Some(_))
  // 跳过不记失败：健康视图无副作用面（DefaultSelectionStrategy 无失败记账契约）
  assert_eq(health.healths.get("a").unwrap().breaker_available, false)
}

///|
test "pluggable strategy: alternative impl honored via trait object" {
  let health = StubHealth::{
    healths: Map([]),
    allow_calls: Map([]),
    recheck_log: [],
  }
  let attempted = Map::from_array([("a", true)])
  // AlwaysFirst：跳过已尝试后取首个（不复查）
  let picked = SelectionStrategy::select(
    AlwaysFirst,
    "req-6",
    ["a", "b"],
    health,
    attempted,
  )
  assert_eq(picked, Some("b"))
  assert_eq(health.recheck_log, [])
  // DeclarationOrder 同输入：b 通过权威复查入选
  let picked_do = SelectionStrategy::select(
    DeclarationOrder,
    "req-6",
    ["a", "b"],
    health,
    attempted,
  )
  assert_eq(picked_do, Some("b"))
  assert_eq(health.recheck_log, ["b"])
}

///|
///==== 流式切换窗口：两分支 + N/T 边界（先到者越窗）====

///|
test "window boundary by count N (first-to-cross)" {
  let (now, clock) = make_clock()
  let win = StreamWindow::new(window_size=3, window_time_ms=1000, clock~)
  assert_eq(DEFAULT_BUFFER_SIZE, 10)
  assert_eq(DEFAULT_BUFFER_TIME_MS, 1000)
  clock_tick(now, 10)
  assert_false(win.on_element())
  clock_tick(now, 10)
  assert_false(win.on_element())
  assert_eq(win.buffered(), 2)
  assert_false(win.forwarded_any())
  clock_tick(now, 10)
  // 第 3 个元素：计数先到（elapsed=20 < 1000）→ 越窗
  assert_true(win.on_element())
  assert_eq(win.buffered(), 0)
  assert_true(win.forwarded_any())
}

///|
test "window boundary by time T (first-to-cross)" {
  let (now, clock) = make_clock()
  let win = StreamWindow::new(window_size=100, window_time_ms=500, clock~)
  clock_tick(now, 100)
  assert_false(win.on_element())
  clock_tick(now, 100)
  assert_false(win.on_element())
  clock_tick(now, 100)
  assert_false(win.on_element())
  clock_tick(now, 100)
  assert_false(win.on_element())
  // 第 5 个元素：elapsed=400 < 500
  clock_tick(now, 100)
  assert_false(win.on_element())
  // 第 6 个元素：elapsed=500 >= 500 → 时间先到越窗
  clock_tick(now, 100)
  assert_true(win.on_element())
}

///|
test "in-window failure -> Resubscribe; post-forward failure -> BreakStream" {
  let (_, clock) = make_clock()
  let win = StreamWindow::new(window_size=3, window_time_ms=1000, clock~)
  let _ = win.on_element()
  let _ = win.on_element()
  // 未转发任何数据 → 从头重订阅
  assert_eq(win.failure_decision(), Resubscribe)
  // 第 3 个元素越窗转发
  let _ = win.on_element()
  // 已转发后失败 → 断流报错（不透明）
  assert_eq(win.failure_decision(), BreakStream)
}

///|
test "window bad config fails loud" {
  let (_, clock) = make_clock()
  let caught = catch_ai(fn() raise AiError {
    let _ = StreamWindow::new(window_size=0, window_time_ms=1000, clock~)
  })
  assert_eq(caught, Some(EBadConfig("window_size must be > 0")))
}

///|
///==== 指标名 / 属性键投影逐字 ====

///|
test "12 counter names + timer name verbatim" {
  assert_eq(METRIC_SWITCH_TOTAL, "nop.ai.gateway.failover.switch.total")
  assert_eq(
    METRIC_RESUBSCRIBE_TOTAL,
    "nop.ai.gateway.failover.resubscribe.total",
  )
  assert_eq(
    METRIC_CIRCUIT_TRANSITION_TOTAL,
    "nop.ai.gateway.failover.circuit-transition.total",
  )
  assert_eq(METRIC_COOLDOWN_TOTAL, "nop.ai.gateway.failover.cooldown.total")
  assert_eq(
    METRIC_REQUEST_SUCCESS_TOTAL,
    "nop.ai.gateway.failover.request-success.total",
  )
  assert_eq(
    METRIC_REQUEST_FAILURE_TOTAL,
    "nop.ai.gateway.failover.request-failure.total",
  )
  assert_eq(METRIC_SATURATION_TOTAL, "nop.ai.gateway.failover.saturation.total")
  assert_eq(
    METRIC_CONCURRENCY_ACQUIRE_TOTAL,
    "nop.ai.gateway.failover.concurrency-acquire.total",
  )
  assert_eq(
    METRIC_CONCURRENCY_RELEASE_TOTAL,
    "nop.ai.gateway.failover.concurrency-release.total",
  )
  assert_eq(METRIC_TAKEOVER_TOTAL, "nop.ai.gateway.failover.takeover.total")
  assert_eq(METRIC_DEGRADED_TOTAL, "nop.ai.gateway.failover.degraded.total")
  assert_eq(
    METRIC_STREAM_ELEMENT_TOTAL,
    "nop.ai.gateway.failover.stream-element.total",
  )
  assert_eq(METRIC_REQUEST_DURATION, "nop.ai.gateway.failover.request.duration")
}

///|
test "property keys + attr router verbatim" {
  assert_eq(PROP_PROVIDER, "nop.ai.gateway.failover.provider")
  assert_eq(PROP_MODEL, "nop.ai.gateway.failover.model")
  assert_eq(PROP_ACCOUNT_KEY, "nop.ai.gateway.failover.accountKey")
  assert_eq(PROP_API_STYLE, "nop.ai.gateway.failover.apiStyle")
  assert_eq(PROP_STREAM, "nop.ai.gateway.failover.stream")
  assert_eq(PROP_ATTEMPT, "nop.ai.gateway.failover.attempt")
  assert_eq(PROP_ACTIVE, "nop.ai.gateway.failover.active")
  assert_eq(ATTR_ROUTER, "nop.ai.gateway.failover.router")
}

///|
test "failover_props builder: nvl empty + account mask + bool/int projection" {
  let props = failover_props(
    provider=Some("openai"),
    model=Some("gpt-4o"),
    account_key=Some("sk-1234567890"),
    api_style=Some("openai_chat"),
    stream=Some(true),
    attempt=Some(2),
    active=Some(false),
  )
  assert_eq(props.get("provider"), Some("openai"))
  assert_eq(props.get("accountKey"), Some("sk-1***(13)"))
  assert_eq(props.get("stream"), Some("true"))
  assert_eq(props.get("attempt"), Some("2"))
  assert_eq(props.get("active"), Some("false"))
  let empty = failover_props()
  assert_eq(empty.get("provider"), Some(""))
  assert_eq(empty.get("accountKey"), Some(""))
  // 短密钥全掩码 / 空 / null
  assert_eq(mask_account(account_key=Some("abc")), "***")
  assert_eq(mask_account(account_key=Some("")), "")
  assert_eq(mask_account(account_key=None), "")
  assert_eq(nvl(value=None), "")
  assert_eq(nvl(value=Some("x")), "x")
}

///|
test "metrics projection lines (sorted keys, deterministic)" {
  let m = MetricsProjection::new()
  m.on_switch(provider="openai", model="gpt-4o", account_key=Some("key-123456"))
  m.on_circuit_transition(provider="openai", model="gpt-4o", to_state=HALF_OPEN)
  m.on_cooldown(provider="openai", model="gpt-4o", cooldown_type=PROBE_REJECTED)
  m.on_request_success(
    provider="openai",
    model="gpt-4o",
    account_key=None,
    duration_ms=42,
  )
  let lines = m.lines_view()
  assert_eq(m.line_count(), 5)
  assert_eq(
    lines[0],
    "counter:nop.ai.gateway.failover.switch.total account=key-***(10) model=gpt-4o provider=openai",
  )
  assert_eq(
    lines[1],
    "counter:nop.ai.gateway.failover.circuit-transition.total model=gpt-4o provider=openai to-state=HALF_OPEN",
  )
  assert_eq(
    lines[2],
    "counter:nop.ai.gateway.failover.cooldown.total model=gpt-4o provider=openai type=probe_rejected",
  )
  assert_eq(
    lines[3],
    "counter:nop.ai.gateway.failover.request-success.total account= model=gpt-4o provider=openai",
  )
  assert_eq(
    lines[4],
    "timer:nop.ai.gateway.failover.request.duration account= model=gpt-4o outcome=success provider=openai ms=42",
  )
}
