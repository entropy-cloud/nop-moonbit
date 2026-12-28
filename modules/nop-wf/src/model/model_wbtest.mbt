/// INV-M1 契约测试：14 状态常量逐值、history-bound=40 终态面、from_code 往返、
/// 结构面构造、分组五值标签（无 SignPolicy enum，闭裁决 (b)）、动作面。

///|
fn status_names() -> Array[(StepStatus, Int32, String)] {
  [
    (Created, 0, "CREATED"),
    (Suspended, 10, "SUSPENDED"),
    (Waiting, 20, "WAITING"),
    (Activated, 30, "ACTIVATED"),
    (Executed, 35, "EXECUTED"),
    (Completed, 40, "COMPLETED"),
    (Expired, 50, "EXPIRED"),
    (Failed, 60, "FAILED"),
    (Killed, 70, "KILLED"),
    (Skipped, 80, "SKIPPED"),
    (Rejected, 90, "REJECTED"),
    (Withdrawn, 100, "WITHDRAWN"),
    (Cancelled, 110, "CANCELLED"),
    (Transferred, 120, "TRANSFERRED"),
  ]
}

///|

///|
test "step status: 14 constants, upstream int codes" {
  let all = status_names()
  assert_eq(all.length(), 14)
  for p in all {
    assert_eq(p.0.code(), p.1)
    assert_eq(p.0.name(), p.2)
  }
  // EXECUTED=35 是 Evidence 生命周期链漏写、源码钉定的中间态（闭裁决 (a)）
  assert_eq(Executed.code(), 35)
}

///|

///|
test "history bound: terminal at >= COMPLETED(40)" {
  assert_eq(HISTORY_BOUND, 40)
  assert_false(Activated.is_terminal())
  assert_false(Executed.is_terminal())
  for
    s in [
      Completed,
      Expired,
      Failed,
      Killed,
      Skipped,
      Rejected,
      Withdrawn,
      Cancelled,
      Transferred,
    ] {
    assert_true(s.is_terminal())
  }
}

///|

///|
test "from_code roundtrip; unknown code rejected" {
  for p in status_names() {
    let got = step_status_from_code(p.1)
    assert_true(got is Some(s) && s == p.0)
  }
  assert_true(step_status_from_code(5) is None)
  assert_true(step_status_from_code(999) is None)
}

///|

///|
test "struct construction: definition / step / assignment / vote / subflow" {
  let a1 : Assignment = { owner: "u1", delegate_: "", }
  let a2 : Assignment = { owner: "u2", delegate_: "boss", }
  let step : WfStepModel = {
    name: "approve",
    group_type: GVote,
    exec_order: 2,
    participants: [a1, a2],
    assignee: "u1",
  }
  let def : WfDefinition = { id: "wf1", name: "报销审批", steps: [step], }
  assert_eq(def.steps.length(), 1)
  assert_eq(def.steps[0].participants[1].delegate_, "boss")
  let v : Vote = { actor: "u1", weight: 3L, decision: true, }
  assert_eq(v.weight, 3L)
  assert_true(v.decision)
  let args : Map[String, @vae.Value] = Map::from_array([
    ("amount", @vae.VInt(500L)),
  ])
  let sf : WfSubFlowModel = { start: "sub-wf", args, return_: "result", }
  assert_eq(sf.start, "sub-wf")
  assert_eq(sf.return_, "result")
}

///|

///|
test "exec group types: five upstream values, labels, is_none" {
  let groups = [
    (GNone, "none"),
    (GOr, "or-group"),
    (GAnd, "and-group"),
    (GSeq, "seq-group"),
    (GVote, "vote-group"),
  ]
  assert_eq(groups.length(), 5)
  for g in groups {
    assert_eq(g.0.label(), g.1)
  }
  assert_true(GNone.is_none())
  assert_false(GVote.is_none())
}

///|

///|
test "signal state: construction face" {
  let s = SignalState::new()
  assert_eq(s.subscriptions.length(), 0)
  let got = s.on.get("evt-1")
  assert_true(got is None)
  let ac : WfAction = ActAgree
  assert_eq(ac.name(), "agree")
  assert_eq(ActAddActor.name(), "addActor")
}
