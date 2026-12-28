/// INV-E1 契约测试（闭裁决 (a)–(e) 逐项）：迁移矩阵含终态单调性、四分组聚合
/// 向量（权重/比例阈值/排除语义）、幂等重投、委托/转办/加签/顺序签、退避向量
/// （首败 60s / 封顶 1h / 移位上界）、超时表达式经 nop-xlang、信号门、子流程、
/// 错误路径。

///|
fn err_name(e : WfError) -> String {
  match e {
    EInvalidTransition(a, b) => "EInvalidTransition(\{a},\{b})"
    EActionNotAllowed(a, b) => "EActionNotAllowed(\{a},\{b})"
    EDuplicateVote(k) => "EDuplicateVote(\{k})"
    ESignalNotReady(s) => "ESignalNotReady(\{s})"
    EDueEval(m) => "EDueEval(\{m})"
    ESubFlowPhase(s) => "ESubFlowPhase(\{s})"
    EActorNotExists(t, id) => "EActorNotExists(\{t},\{id})"
  }
}

///|
/// 迁移守卫探针：返回 None = 合法迁移，Some(e) = 类型化拒绝。
fn try_t(from : @model.StepStatus, action : @model.WfAction) -> WfError? {
  let box : Array[WfError] = []
  let r = transition(from, action) catch {
    e => {
      box.push(e)
      @model.Created
    }
  }
  let _ignore = r
  if box.length() > 0 {
    Some(box[0])
  } else {
    None
  }
}

///|
/// Unit 返回探针（record / guard_signal 等守卫面）。
fn try_u(f : () -> Unit raise WfError) -> WfError? {
  let box : Array[WfError] = []
  f() catch {
    e => box.push(e)
  }
  if box.length() > 0 {
    Some(box[0])
  } else {
    None
  }
}

///|
fn must_ok(e : WfError?) -> Unit raise Error {
  match e {
    Some(w) => fail("unexpected wf error: \{err_name(w)}")
    None => ()
  }
}

///|
fn must_err(e : WfError?, check : (WfError) -> Bool) -> Unit raise Error {
  match e {
    Some(w) => if !check(w) { fail("wrong error: \{err_name(w)}") }
    None => fail("expected wf error, got none")
  }
}

///|
fn run_t(
  from : @model.StepStatus,
  action : @model.WfAction,
) -> @model.StepStatus raise Error {
  let box : Array[WfError] = []
  let r = transition(from, action) catch {
    e => {
      box.push(e)
      @model.Created
    }
  }
  if box.length() > 0 {
    fail("unexpected wf error: \{err_name(box[0])}")
  }
  r
}

///|

///|
test "transition: happy lifecycle chain" {
  let s = run_t(@model.Created, @model.ActStart)
  assert_eq(s, @model.Activated)
  let s2 = run_t(s, @model.ActExecute)
  assert_eq(s2, @model.Executed)
  let s3 = run_t(s2, @model.ActComplete)
  assert_eq(s3, @model.Completed)
}

///|

///|
test "transition: monotone terminal rule (>=40 cannot leave / return <40)" {
  // 终态族逐个拒绝状态迁移动作——守卫是单调规则而非闭合矩阵（闭裁决 (a)）
  let terminals = [
    @model.Completed,
    @model.Expired,
    @model.Failed,
    @model.Killed,
    @model.Skipped,
    @model.Rejected,
    @model.Withdrawn,
    @model.Cancelled,
    @model.Transferred,
  ]
  for t in terminals {
    must_err(try_t(t, @model.ActStart), fn(w) { w is EInvalidTransition(_, _) })
  }
  // 回迁族：终态上执行任何迁移动作（含 expire/cancel 等出步动作）均拒绝
  for
    a in [
      @model.ActStart,
      @model.ActActivate,
      @model.ActSuspend,
      @model.ActExecute,
      @model.ActComplete,
      @model.ActReject,
      @model.ActFail,
      @model.ActExpire,
      @model.ActKill,
      @model.ActSkip,
      @model.ActWithdraw,
      @model.ActCancel,
    ] {
    must_err(try_t(@model.Completed, a), fn(w) { w is EInvalidTransition(_, _) })
  }
}

///|

///|
test "transition: per-action guards reject illegal (status, action) pairs" {
  must_err(try_t(@model.Created, @model.ActSuspend), fn(w) {
    match w {
      EActionNotAllowed(a, s) => a == "suspend" && s == "CREATED"
      _ => false
    }
  })
  // 非迁移动作（agree）不驱动步骤状态
  must_err(try_t(@model.Activated, @model.ActAgree), fn(w) {
    w is EActionNotAllowed(_, _)
  })
  must_err(try_t(@model.Created, @model.ActComplete), fn(w) {
    w is EActionNotAllowed(_, _)
  })
}

///|

///|
test "transition: alternative exit paths" {
  assert_eq(run_t(@model.Waiting, @model.ActExpire), @model.Expired)
  assert_eq(run_t(@model.Suspended, @model.ActKill), @model.Killed)
  assert_eq(run_t(@model.Waiting, @model.ActSkip), @model.Skipped)
  assert_eq(run_t(@model.Activated, @model.ActSuspend), @model.Suspended)
  assert_eq(run_t(@model.Suspended, @model.ActActivate), @model.Activated)
  assert_eq(run_t(@model.Created, @model.ActCancel), @model.Cancelled)
}

///|

///|
test "vote ledger: duplicate (stepId, actor, action) rejected" {
  let l = VoteLedger::new("step-1", 30)
  l.record("u1", "agree", true, 1L)
  l.record("u2", "agree", false, 2L)
  must_err(try_u(fn() raise WfError { l.record("u1", "agree", false, 1L) }), fn(
    w,
  ) {
    match w {
      EDuplicateVote(k) => k == "step-1|u1|agree"
      _ => false
    }
  })
  // 不同动作/成员不冲突
  l.record("u1", "disagree", false, 1L)
  assert_eq(l.votes.length(), 3)
}

///|

///|
test "vote ledger: terminal step status blocks recording (history-bound projection)" {
  let l = VoteLedger::new("step-1", 30)
  l.set_status(40)
  must_err(try_u(fn() raise WfError { l.record("u1", "agree", true, 1L) }), fn(
    w,
  ) {
    w is EActionNotAllowed(_, _)
  })
}

///|
fn m(actor : String, weight : Int64, order : Int32) -> Member {
  Member::new(actor, weight, order)
}

///|
fn led(pairs : Array[(String, Bool, Int64)]) -> VoteLedger raise Error {
  let l = VoteLedger::new("s", 30)
  for p in pairs {
    let action = if p.1 { "agree" } else { "disagree" }
    let box : Array[WfError] = []
    l.record(p.0, action, p.1, p.2) catch {
      e => box.push(e)
    }
    if box.length() > 0 {
      fail("ledger setup error")
    }
  }
  l
}

///|

///|
test "or-group: any approved completes; all rejected rejects; none open" {
  let ms = [m("u1", 1L, 1), m("u2", 1L, 2)]
  assert_eq(aggregate(@model.GOr, ms, led([]), VoteConfig::default()), VOpen)
  assert_eq(
    aggregate(
      @model.GOr,
      ms,
      led([("u1", true, 1L), ("u2", false, 1L)]),
      VoteConfig::default(),
    ),
    VComplete,
  )
  assert_eq(
    aggregate(
      @model.GOr,
      ms,
      led([("u1", false, 1L), ("u2", false, 1L)]),
      VoteConfig::default(),
    ),
    VReject,
  )
}

///|

///|
test "and-group: all approved completes; any reject rejects" {
  let ms = [m("u1", 1L, 1), m("u2", 1L, 2)]
  assert_eq(
    aggregate(@model.GAnd, ms, led([("u1", true, 1L)]), VoteConfig::default()),
    VOpen,
  )
  assert_eq(
    aggregate(
      @model.GAnd,
      ms,
      led([("u1", true, 1L), ("u2", true, 1L)]),
      VoteConfig::default(),
    ),
    VComplete,
  )
  assert_eq(
    aggregate(
      @model.GAnd,
      ms,
      led([("u1", true, 1L), ("u2", false, 1L)]),
      VoteConfig::default(),
    ),
    VReject,
  )
}

///|

///|
test "vote-group: absolute passWeight threshold vector" {
  let ms = [m("u1", 3L, 1), m("u2", 3L, 2)]
  let cfg : VoteConfig = { pass_weight: Some(5L), pass_percent: None, }
  assert_eq(aggregate(@model.GVote, ms, led([("u1", true, 3L)]), cfg), VOpen)
  assert_eq(
    aggregate(@model.GVote, ms, led([("u1", true, 3L), ("u2", true, 3L)]), cfg),
    VComplete,
  )
  // 仅配 passWeight 时比例分支关闭：一票 3/6 达缺省 0.5 但阈值 5 未达 → Open
}

///|

///|
test "vote-group: default passPercent 0.5 (complete/total >= 0.5)" {
  let ms = [m("u1", 1L, 1), m("u2", 1L, 2), m("u3", 1L, 3), m("u4", 1L, 4)]
  let cfg = VoteConfig::default()
  assert_eq(aggregate(@model.GVote, ms, led([("u1", true, 1L)]), cfg), VOpen)
  assert_eq(
    aggregate(@model.GVote, ms, led([("u1", true, 1L), ("u2", true, 1L)]), cfg),
    VComplete,
  )
}

///|

///|
test "vote-group: explicit passPercent 0.75 dual threshold" {
  let ms = [m("u1", 1L, 1), m("u2", 1L, 2), m("u3", 1L, 3), m("u4", 1L, 4)]
  let cfg : VoteConfig = { pass_weight: None, pass_percent: Some(0.75), }
  assert_eq(
    aggregate(@model.GVote, ms, led([("u1", true, 1L), ("u2", true, 1L)]), cfg),
    VOpen,
  )
  assert_eq(
    aggregate(
      @model.GVote,
      ms,
      led([("u1", true, 1L), ("u2", true, 1L), ("u3", true, 1L)]),
      cfg,
    ),
    VComplete,
  )
}

///|

///|
test "vote-group: cancelled/transferred members excluded from numerator AND denominator" {
  // 三人组，仅一人通过：1/3 < 0.5 → Open；u3 已取消/已转交（excluded，
  // isExcludeInExecGroup）后 total=2，1/2 = 0.5 ≥ 0.5 → Complete——
  // 排除成员不计票、不进分母（闭裁决 (b)）
  let ms = [m("u1", 1L, 1), m("u2", 1L, 2), m("u3", 1L, 3)]
  let votes = led([("u1", true, 1L), ("u3", false, 1L)])
  let t = tally(ms, votes)
  assert_eq(t.total, 3L)
  assert_eq(t.approved, 1L)
  assert_eq(aggregate(@model.GVote, ms, votes, VoteConfig::default()), VOpen)
  let ms2 : Array[Member] = [ms[0], ms[1], { ..ms[2], excluded: true, }]
  // 已排除 u3 的反对票不计票、不进分母
  let t2 = tally(ms2, votes)
  assert_eq(t2.total, 2L)
  assert_eq(t2.approved, 1L)
  assert_eq(t2.rejected, 0L)
  assert_eq(
    aggregate(@model.GVote, ms2, votes, VoteConfig::default()),
    VComplete,
  )
}

///|

///|
test "vote-group: reject when remaining weight cannot reach passWeight" {
  let ms = [m("u1", 3L, 1), m("u2", 3L, 2)]
  let cfg : VoteConfig = { pass_weight: Some(5L), pass_percent: None, }
  // 一票通过(3) + 反对(3) → 最优可达 3 < 5 → 拒绝
  assert_eq(
    aggregate(@model.GVote, ms, led([("u1", true, 3L), ("u2", false, 3L)]), cfg),
    VReject,
  )
  // 仅一票通过、未定 3 权重仍可达（3+3=6 >= 5）→ Open
  assert_eq(aggregate(@model.GVote, ms, led([("u1", true, 3L)]), cfg), VOpen)
}

///|

///|
test "delegate resolution: delegate_ wins over owner" {
  assert_eq(resolve_actor({ owner: "u1", delegate_: "", }), "u1")
  assert_eq(resolve_actor({ owner: "u1", delegate_: "boss", }), "boss")
}

///|

///|
test "addActor (加签): appended member widens denominator" {
  let ms = [m("u1", 1L, 1), m("u2", 1L, 2)]
  let ms2 = add_actor(ms, "u3", 2L)
  assert_eq(ms2.length(), 3)
  assert_eq(ms2[2].exec_order, 3)
  let t = tally(ms2, led([]))
  assert_eq(t.total, 4L)
  // and-group：加签后未获全员通过 → Open
  assert_eq(
    aggregate(
      @model.GAnd,
      ms2,
      led([("u1", true, 1L), ("u2", true, 1L)]),
      VoteConfig::default(),
    ),
    VOpen,
  )
}

///|

///|
test "transfer: unknown member rejected; target carries weight" {
  must_err(
    try_u(fn() raise WfError {
      let _ = transfer_member([m("u1", 3L, 1)], "ghost", "u9")
    }),
    fn(w) { w is EActionNotAllowed(_, _) },
  )
  let box : Array[WfError] = []
  let ms2 = transfer_member([m("u1", 3L, 1)], "u1", "u9") catch {
    e => {
      box.push(e)
      []
    }
  }
  if box.length() > 0 {
    fail("transfer failed")
  }
  assert_true(ms2[0].excluded)
  assert_eq(ms2[1].actor, "u9")
  assert_eq(ms2[1].weight, 3L)
}

///|

///|
test "seq-group: next activation by execOrder; completion when all done" {
  let ms = [m("a", 1L, 3), m("b", 1L, 1), m("c", 1L, 2)]
  assert_eq(seq_next(ms), Some("b"))
  let ms1 : Array[Member] = [
    { ..ms[0], done: true, },
    { ..ms[1], done: true, },
    ms[2],
  ]
  assert_eq(seq_next(ms1), Some("c"))
  let ms2 : Array[Member] = [
    { ..ms[0], done: true, },
    { ..ms[1], done: true, },
    { ..ms[2], done: true, },
  ]
  assert_eq(seq_next(ms2), None)
  assert_eq(
    aggregate(@model.GSeq, ms2, led([]), VoteConfig::default()),
    VComplete,
  )
  assert_eq(aggregate(@model.GSeq, ms, led([]), VoteConfig::default()), VOpen)
  // 排除成员不进顺序链
  let ms3 : Array[Member] = [
    { ..ms[0], excluded: true, },
    { ..ms[1], done: true, },
    ms[2],
  ]
  assert_eq(seq_next(ms3), Some("c"))
}

///|

///|
test "backoff: first failure 60s, doubling, shift cap, 1h ceiling" {
  assert_eq(backoff_ms(0L), 60_000L)
  assert_eq(backoff_ms(1L), 60_000L)
  assert_eq(backoff_ms(2L), 120_000L)
  assert_eq(backoff_ms(3L), 240_000L)
  assert_eq(backoff_ms(6L), 1_920_000L)
  // 60_000 * 2^6 = 3.84M > 1h cap → 截断（源形 min(...)
  assert_eq(backoff_ms(7L), 3_600_000L)
  // 移位上界 12：第 13 次不再倍增
  assert_eq(backoff_ms(13L), 3_600_000L)
  assert_eq(backoff_ms(100L), 3_600_000L)
  assert_eq(BACKOFF_BASE_MS, 60_000L)
  assert_eq(BACKOFF_MAX_MS, 3_600_000L)
  assert_eq(BACKOFF_MAX_SHIFT, 12L)
}

///|

///|
test "timeout: dueTimeExpr via nop-xlang eval + configured dueAction" {
  let env = @xlang.Env::from_array([("overdue", @vae.VBool(true))])
  assert_eq(
    evaluate_due(@xlang.EVar("overdue"), env, Some(@model.ActExpire)),
    Due(@model.ActExpire),
  )
  let env2 = @xlang.Env::from_array([("overdue", @vae.VBool(false))])
  assert_eq(
    evaluate_due(@xlang.EVar("overdue"), env2, Some(@model.ActExpire)),
    NoDue,
  )
  // 数值真值：非零为到点
  let env3 = @xlang.Env::from_array([("age", @vae.VInt(7L))])
  assert_eq(
    evaluate_due(@xlang.EVar("age"), env3, Some(@model.ActTransfer)),
    Due(@model.ActTransfer),
  )
  // dueAction 缺失 = WARN 无副作用（NoDue，不自动升级——闭裁决 (d)）
  let env4 = @xlang.Env::from_array([("overdue", @vae.VBool(true))])
  assert_eq(evaluate_due(@xlang.EVar("overdue"), env4, None), NoDue)
  // 求值失败路径
  let env5 = @xlang.Env::from_array([])
  must_err(
    try_u(fn() raise WfError {
      let _ = evaluate_due(@xlang.EVar("missing"), env5, Some(@model.ActExpire))
    }),
    fn(w) {
      match w {
        EDueEval(msg) => msg.contains("undefined var")
        _ => false
      }
    },
  )
}

///|

///|
test "signal gate: action blocked until turn_signal_on; subscribe matched" {
  let s = @model.SignalState::new()
  must_err(try_u(fn() raise WfError { guard_signal(s, "evt-approve") }), fn(w) {
    match w {
      ESignalNotReady(n) => n == "evt-approve"
      _ => false
    }
  })
  subscribe(s, "evt-approve")
  assert_eq(turn_signal_on(s, "evt-approve"), ["evt-approve"])
  // 就绪后动作放行
  must_ok(try_u(fn() raise WfError { guard_signal(s, "evt-approve") }))
  // 关闭后再次阻断
  turn_signal_off(s, "evt-approve")
  must_err(try_u(fn() raise WfError { guard_signal(s, "evt-approve") }), fn(w) {
    w is ESignalNotReady(_)
  })
  // 未订阅信号置位不产生命中
  assert_eq(turn_signal_on(s, "evt-other").length(), 0)
}

///|

///|
test "sub-flow: start -> WAITING -> collect VAR_SUB_WF_RESULTS; double collect rejected" {
  let sfm : @model.WfSubFlowModel = {
    start: "sub-approval",
    args: Map::from_array([("amount", @vae.VInt(500L))]),
    return_: "verdict",
  }
  let h = start_sub_flow(sfm)
  assert_eq(h.phase, SFWaiting)
  assert_eq(h.start, "sub-approval")
  let results : Map[String, @vae.Value] = Map::from_array([
    ("verdict", @vae.VStr("approved")),
    ("extra", @vae.VInt(1L)),
  ])
  let box : Array[WfError] = []
  let out = collect_sub_flow(h, results) catch {
    e => {
      box.push(e)
      @vae.VNull
    }
  }
  if box.length() > 0 {
    fail("collect failed")
  }
  match out {
    @vae.VMap(mm) => {
      match mm.get("VAR_SUB_WF_RESULTS") {
        Some(@vae.VMap(inner)) => assert_eq(inner.length(), 2)
        _ => fail("missing VAR_SUB_WF_RESULTS")
      }
      match mm.get("verdict") {
        Some(@vae.VStr(s)) => assert_eq(s, "approved")
        _ => fail("missing named return projection")
      }
    }
    _ => fail("expected VMap result")
  }
  // 重复汇收拒绝
  must_err(try_u(fn() raise WfError { let _ = collect_sub_flow(h, results) }), fn(
    w,
  ) {
    match w {
      ESubFlowPhase(start) => start == "sub-approval"
      _ => false
    }
  })
}

///|

///|
test "error surface: WfError variants carry derivation and names" {
  let e : WfError = ESignalNotReady("x")
  let e2 : WfError = ESignalNotReady("x")
  assert_eq(e, e2)
  assert_eq(
    err_name(EInvalidTransition("COMPLETED", "ACTIVATED")),
    "EInvalidTransition(COMPLETED,ACTIVATED)",
  )
}

///|

///|
test "status history: record projects wfId/from/to codes + operator" {
  let h = StatusHistoryLedger::new("wf-9")
  let e = h.record(@model.Created, @model.ActStart, "op-1")
  assert_eq(e.wf_id, "wf-9")
  assert_eq(e.from_status_code, 0)
  assert_eq(e.to_status_code, 30)
  assert_eq(e.operator_id, "op-1")
  let e2 = h.record(@model.Activated, @model.ActExecute, "op-2")
  assert_eq(e2.to_status_code, 35)
  assert_eq(h.entries.length(), 2)
}

///|

///|
test "status history: terminal state rejected, ledger unchanged (EXECUTED guard)" {
  // WorkflowEngineImpl.java:950-951：EXECUTED 不允许重复执行（终态守卫投影）
  let h = StatusHistoryLedger::new("wf-9")
  let _ = h.record(@model.Created, @model.ActStart, "op")
  let e = must_err(
    try_u(() => {
      let _ = h.record(@model.Completed, @model.ActExecute, "op")
    }),
    fn(w) { w is EInvalidTransition(_, _) },
  )
  let _ = e
  assert_eq(h.entries.length(), 1)
}

///|

///|
test "status history: action-level guard rejected, ledger unchanged" {
  let h = StatusHistoryLedger::new("wf-9")
  let _ = must_err(
    try_u(() => {
      let _ = h.record(@model.Created, @model.ActComplete, "op")
    }),
    fn(w) { w is EActionNotAllowed(_, _) },
  )
  assert_eq(h.entries.length(), 0)
}

///|

///|
test "work item: todo lifecycle open/read/finish" {
  let w = WorkItem::open("wk-1", "wf-9", "approve", WTodo, "审批单", "alice")
  assert_eq(w.work_type.label(), "todo")
  assert_false(w.read)
  assert_false(w.finished)
  w.mark_read()
  assert_true(w.read)
  w.finish()
  assert_true(w.finished)
  let _ = must_err(try_u(() => w.finish()), fn(w2) {
    w2 is EActionNotAllowed(_, _)
  })
}

///|

///|
test "work item: cc type label face" {
  assert_eq(WCc.label(), "cc")
  let w = WorkItem::open("wk-2", "wf-9", "notify-step", WCc, "传阅", "bob")
  assert_eq(w.work_type.label(), "cc")
}

///|

///|
test "cc guard: agree/disagree/reject/complete denied on cc step (oa.xlib)" {
  for
    a in [
      @model.ActAgree,
      @model.ActDisagree,
      @model.ActReject,
      @model.ActComplete,
    ] {
    let err = try_t_cc("cc", @model.Activated, a)
    let _ = must_err(err, fn(w) { w is EActionNotAllowed(_, _) })
  }
}

///|

///|
test "cc guard: confirm completes cc step from Activated only" {
  assert_eq(is_cc_step("cc"), true)
  assert_eq(is_cc_step(""), false)
  let box : Array[WfError] = []
  let r = xwf_eval_action("cc", @model.Activated, @model.ActConfirm) catch {
    e => {
      box.push(e)
      @model.Created
    }
  }
  assert_eq(box.length(), 0)
  assert_eq(r, @model.Completed)
  let _ = must_err(try_t_cc("cc", @model.Executed, @model.ActConfirm), fn(w) {
    w is EActionNotAllowed(_, _)
  })
}

///|

///|
test "cc guard: delegate allowed on cc step, status unchanged" {
  let box : Array[WfError] = []
  let r = xwf_eval_action("cc", @model.Activated, @model.ActTransfer) catch {
    e => {
      box.push(e)
      @model.Created
    }
  }
  assert_eq(box.length(), 0)
  assert_eq(r, @model.Activated)
}

///|

///|
test "cc guard: confirm not allowed on normal step; normal actions pass through" {
  let _ = must_err(try_t_cc("", @model.Activated, @model.ActConfirm), fn(w) {
    w is EActionNotAllowed(_, _)
  })
  let box : Array[WfError] = []
  let r = xwf_eval_action("", @model.Activated, @model.ActComplete) catch {
    e => {
      box.push(e)
      @model.Created
    }
  }
  assert_eq(box.length(), 0)
  assert_eq(r, @model.Completed)
}

///|

///|
test "xwf advance: complete step → next step id from first transition" {
  let m = build_two_step_model()
  let (st, next) = advance_ok(m, "apply", @model.Created, @model.ActStart)
  assert_eq(st, @model.Activated)
  let got = match next {
    Some(_) => fail("not completed yet, expected None")
    None => ()
  }
  let _ = got
  let (st2, next2) = advance_ok(
    m,
    "apply",
    @model.Activated,
    @model.ActComplete,
  )
  assert_eq(st2, @model.Completed)
  match next2 {
    Some("approve") => ()
    _ => fail("expected next=approve")
  }
}

///|

///|
test "xwf advance: end sentinel retained, non-completed has no next" {
  let s : @model.XwfStep = {
    id: "done",
    name: "",
    special_type: "cc",
    group_type: @model.GNone,
    exec_order: 1,
    assignment: None,
    transitions: [{ to_step: "@end", }],
    actions: [],
  }
  let m = load_xwf_mbt([s])
  let (st, next) = advance_ok(m, "done", @model.Activated, @model.ActConfirm)
  assert_eq(st, @model.Completed)
  match next {
    Some("@end") => ()
    _ => fail("expected next=@end")
  }
  let (_st2, next2) = advance_ok(
    m,
    "done",
    @model.Activated,
    @model.ActTransfer,
  )
  let _ = _st2
  assert_true(next2 is None)
}

///|

///|
test "xwf advance: unknown step id rejected" {
  let m = build_two_step_model()
  let box : Array[WfError] = []
  let _ignored = xwf_advance(m, "ghost", @model.Activated, @model.ActComplete) catch {
    e => {
      box.push(e)
      (@model.Created, None)
    }
  }
  let _ = must_err(if box.length() > 0 { Some(box[0]) } else { None }, fn(w) {
    w is EActionNotAllowed(_, _)
  })
}

///|

///|
test "participants: static user/role/dept resolution via host resolver" {
  let a1 = @model.XwfAssignmentActor::new("user", "alice")
  let a2 = @model.XwfAssignmentActor::new("role", "auditor")
  let a3 = @model.XwfAssignmentActor::new("dept", "d-7")
  let asg = @model.XwfAssignment::new([a1, a2, a3])
  let resolver = fn(t : String, id : String, _dept : String) {
    match (t, id) {
      ("user", "alice") => ["alice"]
      ("role", "auditor") => ["alice", "bob"]
      ("dept", "d-7") => ["carol"]
      _ => []
    }
  }
  let out = resolve_participants_checked(asg, resolver)
  assert_eq(out.length(), 3)
  // 去重：alice 由 user 与 role 双路径命中，首见保留（actorKeys Set 面）
  assert_eq(out[0].actor, "alice")
  assert_eq(out[0].weight, 1L)
  assert_eq(out[1].actor, "bob")
  assert_eq(out[2].actor, "carol")
}

///|

///|
test "participants: static actor missing → EActorNotExists" {
  let a = @model.XwfAssignmentActor::new("user", "ghost")
  let asg = @model.XwfAssignment::new([a])
  let resolver = fn(_t : String, _id : String, _d : String) { [] }
  let box : Array[WfError] = []
  let _ignored = resolve_participants(asg, resolver) catch {
    e => {
      box.push(e)
      []
    }
  }
  match box[0] {
    EActorNotExists(t, id) => {
      assert_eq(t, "user")
      assert_eq(id, "ghost")
    }
    _ => fail("wrong error")
  }
}

///|

///|
test "participants: dynamic wf-actor: multi expansion, no not-exists on empty" {
  let dy2 : @model.XwfAssignmentActor = {
    actor_type: "wf-actor:deptManager",
    actor_id: "x",
    actor_name: "",
    dept_id: "",
    vote_weight: 3L,
    assign_for_user: false,
    select_user: true,
  }
  let asg = @model.XwfAssignment::new([dy2])
  let resolver = fn(t : String, _id : String, _d : String) {
    if t == "wf-actor:deptManager" {
      ["m1", "m2", "m1"]
    } else {
      []
    }
  }
  let out = resolve_participants_checked(asg, resolver)
  assert_eq(out.length(), 2)
  assert_eq(out[0].weight, 3L)
  // 动态条目空解析不触发 EActorNotExists（与静态条目判别）
  let empty_resolver = fn(_t : String, _id : String, _d : String) { [] }
  let box : Array[WfError] = []
  let _ignored2 = resolve_participants(asg, empty_resolver) catch {
    e => {
      box.push(e)
      []
    }
  }
  assert_eq(box.length(), 0)
}

///|

///|
/// cc 探针：special_type + 迁移守卫求值。
fn try_t_cc(
  special_type : String,
  from : @model.StepStatus,
  action : @model.WfAction,
) -> WfError? {
  let box : Array[WfError] = []
  let r = xwf_eval_action(special_type, from, action) catch {
    e => {
      box.push(e)
      @model.Created
    }
  }
  let _ignore = r
  if box.length() > 0 {
    Some(box[0])
  } else {
    None
  }
}

///|
fn build_two_step_model() -> @model.XwfModel raise Error {
  let mk : (String, String, Array[@model.XwfTransition]) -> @model.XwfStep = fn(
    id,
    sp,
    ts,
  ) {
    {
      id,
      name: "",
      special_type: sp,
      group_type: @model.GNone,
      exec_order: 1,
      assignment: None,
      transitions: ts,
      actions: [],
    }
  }
  load_xwf_mbt([
    mk("apply", "", [{ to_step: "approve", }]),
    mk("approve", "", [{ to_step: "@end", }]),
  ])
}

///|
fn load_xwf_mbt(steps : Array[@model.XwfStep]) -> @model.XwfModel raise Error {
  let box : Array[@model.XwfModelError] = []
  let r = @model.load_xwf("wf-t", "t", steps) catch {
    e => {
      box.push(e)
      @model.XwfModel::{ id: "", name: "", steps: [], }
    }
  }
  if box.length() > 0 {
    fail("unexpected xwf model error")
  }
  r
}

///|
fn advance_ok(
  m : @model.XwfModel,
  step_id : String,
  from : @model.StepStatus,
  action : @model.WfAction,
) -> (@model.StepStatus, String?) raise Error {
  let box : Array[WfError] = []
  let r = xwf_advance(m, step_id, from, action) catch {
    e => {
      box.push(e)
      (@model.Created, None)
    }
  }
  if box.length() > 0 {
    fail("unexpected wf error: \{err_name(box[0])}")
  }
  r
}

///|
fn resolve_participants_checked(
  asg : @model.XwfAssignment,
  resolver : (String, String, String) -> Array[String],
) -> Array[ResolvedActor] raise Error {
  let box : Array[WfError] = []
  let r = resolve_participants(asg, resolver) catch {
    e => {
      box.push(e)
      []
    }
  }
  if box.length() > 0 {
    fail("unexpected wf error")
  }
  r
}
