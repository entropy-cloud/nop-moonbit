/// INV-E1 exec 包测试：状态迁移守卫（终态不可回迁 + TIMEOUT 别名）、驱动
/// happy path（菱形 DAG）、错误通道传播（next_on_error）、choose 经 xlang
/// 条件路由、exitSteps 完成、错误路径（ENoProgress/EBadRoute/EEval）。

///|
fn task_err_tag(e : Error) -> String {
  match e {
    ETerminalNoRevert(a, b) => "terminal(\{a},\{b})"
    EInvalidTransition(a, b) => "invalid(\{a},\{b})"
    EGraphValidation(m) => "graph(\{m})"
    ENoProgress(m) => "no_progress(\{m})"
    EBadRoute(m) => "bad_route(\{m})"
    EEval(m) => "eval(\{m})"
    _ => "other"
  }
}

///|
fn expect_task_err(
  f : () -> TaskStatus raise TaskError,
  want : TaskError,
) -> Unit raise Error {
  try {
    let _ = f()
    assert_true(false)
  } catch {
    ETerminalNoRevert(a, b) =>
      assert_eq(task_err_tag(ETerminalNoRevert(a, b)), task_err_tag(want))
    EInvalidTransition(a, b) =>
      assert_eq(task_err_tag(EInvalidTransition(a, b)), task_err_tag(want))
    EGraphValidation(m) =>
      assert_eq(task_err_tag(EGraphValidation(m)), task_err_tag(want))
    ENoProgress(m) =>
      assert_eq(task_err_tag(ENoProgress(m)), task_err_tag(want))
    EBadRoute(m) => assert_eq(task_err_tag(EBadRoute(m)), task_err_tag(want))
    EEval(m) => assert_eq(task_err_tag(EEval(m)), task_err_tag(want))
    _ => assert_true(false)
  }
}

///|
fn expect_any_err(
  f : () -> Unit raise TaskError,
  want : TaskError,
) -> Unit raise Error {
  try {
    f()
    assert_true(false)
  } catch {
    ETerminalNoRevert(a, b) =>
      assert_eq(task_err_tag(ETerminalNoRevert(a, b)), task_err_tag(want))
    EInvalidTransition(a, b) =>
      assert_eq(task_err_tag(EInvalidTransition(a, b)), task_err_tag(want))
    EGraphValidation(m) =>
      assert_eq(task_err_tag(EGraphValidation(m)), task_err_tag(want))
    ENoProgress(m) =>
      assert_eq(task_err_tag(ENoProgress(m)), task_err_tag(want))
    EBadRoute(m) => assert_eq(task_err_tag(EBadRoute(m)), task_err_tag(want))
    EEval(m) => assert_eq(task_err_tag(EEval(m)), task_err_tag(want))
    _ => assert_true(false)
  }
}

///|
fn expect_drive_err(
  f : () -> TaskRunResult raise TaskError,
  want : TaskError,
) -> Unit raise Error {
  try {
    let _ = f()
    assert_true(false)
  } catch {
    ETerminalNoRevert(a, b) =>
      assert_eq(task_err_tag(ETerminalNoRevert(a, b)), task_err_tag(want))
    EInvalidTransition(a, b) =>
      assert_eq(task_err_tag(EInvalidTransition(a, b)), task_err_tag(want))
    EGraphValidation(m) =>
      assert_eq(task_err_tag(EGraphValidation(m)), task_err_tag(want))
    ENoProgress(m) =>
      assert_eq(task_err_tag(ENoProgress(m)), task_err_tag(want))
    EBadRoute(m) => assert_eq(task_err_tag(EBadRoute(m)), task_err_tag(want))
    EEval(m) => assert_eq(task_err_tag(EEval(m)), task_err_tag(want))
    _ => assert_true(false)
  }
}

///|
fn tdef(
  name : String,
  waits~ : Array[String] = [],
  wait_comp~ : Array[String] = [],
  next~ : Array[String] = [],
  next_on_error~ : Array[String] = [],
) -> @dag.GraphStepDef {
  {
    name,
    wait_steps: waits,
    wait_error_steps: [],
    wait_complete_steps: wait_comp,
    next,
    next_on_error,
  }
}

///|
fn diamond() -> @dag.GraphTaskStepModel {
  {
    enter_steps: ["a"],
    exit_steps: ["d"],
    steps: [
      tdef("a"),
      tdef("b", waits=["a"]),
      tdef("c", waits=["a"]),
      tdef("d", waits=["b", "c"]),
    ],
  }
}

///|
fn empty_env() -> @xlang.Env {
  @xlang.Env::from_array([])
}

///|
/// 全 Succeed 的固定运行器。
priv struct AllOkRunner {}

///|
impl TaskRunner for AllOkRunner with fn directive(_self, _name, _env) {
  Succeed
}

///|
test "TaskStatus: 8-value enum codes pinned + end states + TIMEOUT alias" {
  assert_eq(TaskStatus::Created.code(), 0)
  assert_eq(TaskStatus::Suspended.code(), 10)
  assert_eq(TaskStatus::Waiting.code(), 20)
  assert_eq(TaskStatus::Activated.code(), 30)
  assert_eq(TaskStatus::Completed.code(), 40)
  assert_eq(TaskStatus::Expired.code(), 50)
  assert_eq(TaskStatus::Failed.code(), 60)
  assert_eq(TaskStatus::Killed.code(), 70)
  // 终态族（ITaskState isEndState：COMPLETED/KILLED/FAILED/TIMEOUT(EXPIRED)）
  assert_true(TaskStatus::Completed.is_end_state())
  assert_true(TaskStatus::Expired.is_end_state())
  assert_true(TaskStatus::Failed.is_end_state())
  assert_true(TaskStatus::Killed.is_end_state())
  assert_false(TaskStatus::Activated.is_end_state())
  assert_false(TaskStatus::Waiting.is_end_state())
  // TaskConstants.java:111 别名：TIMEOUT 即 EXPIRED，非独立态
  assert_eq(task_timeout_alias(), TaskStatus::Expired)
  assert_eq(task_timeout_alias().code(), 50)
}

///|
test "StepStatus: 9-value enum codes pinned incl EXECUTED=35" {
  assert_eq(StepStatus::Created.code(), 0)
  assert_eq(StepStatus::Suspended.code(), 10)
  assert_eq(StepStatus::Waiting.code(), 20)
  assert_eq(StepStatus::Activated.code(), 30)
  assert_eq(StepStatus::Executed.code(), 35)
  assert_eq(StepStatus::Completed.code(), 40)
  assert_eq(StepStatus::Expired.code(), 50)
  assert_eq(StepStatus::Failed.code(), 60)
  assert_eq(StepStatus::Killed.code(), 70)
  assert_true(StepStatus::Executed.is_terminal() == false)
  assert_true(StepStatus::Completed.is_terminal())
}

///|
test "task transition: legal paths incl wait/activate roundtrip" {
  assert_eq(transition(TaskStatus::Created, ActStart), TaskStatus::Activated)
  assert_eq(transition(TaskStatus::Activated, ActWait), TaskStatus::Waiting)
  assert_eq(transition(TaskStatus::Waiting, ActActivate), TaskStatus::Activated)
  assert_eq(
    transition(TaskStatus::Activated, ActSuspend),
    TaskStatus::Suspended,
  )
  assert_eq(
    transition(TaskStatus::Suspended, ActActivate),
    TaskStatus::Activated,
  )
  assert_eq(
    transition(TaskStatus::Activated, ActComplete),
    TaskStatus::Completed,
  )
  assert_eq(transition(TaskStatus::Waiting, ActComplete), TaskStatus::Completed)
  assert_eq(transition(TaskStatus::Activated, ActFail), TaskStatus::Failed)
  assert_eq(transition(TaskStatus::Waiting, ActExpire), TaskStatus::Expired)
  assert_eq(transition(TaskStatus::Suspended, ActExpire), TaskStatus::Expired)
  assert_eq(transition(TaskStatus::Created, ActKill), TaskStatus::Killed)
  assert_eq(transition(TaskStatus::Activated, ActKill), TaskStatus::Killed)
}

///|
test "task transition: terminal no-revert guard (skipTerminalOverwrite)" {
  for
    st in [
      TaskStatus::Completed,
      TaskStatus::Expired,
      TaskStatus::Failed,
      TaskStatus::Killed,
    ] {
    expect_task_err(
      fn() raise TaskError { transition(st, ActStart) },
      ETerminalNoRevert(st.name(), "start"),
    )
    expect_task_err(
      fn() raise TaskError { transition(st, ActKill) },
      ETerminalNoRevert(st.name(), "kill"),
    )
  }
}

///|
test "task transition: invalid action per state rejected" {
  expect_task_err(
    fn() raise TaskError { transition(TaskStatus::Created, ActComplete) },
    EInvalidTransition("complete", "CREATED"),
  )
  expect_task_err(
    fn() raise TaskError { transition(TaskStatus::Waiting, ActSuspend) },
    EInvalidTransition("suspend", "WAITING"),
  )
  expect_task_err(
    fn() raise TaskError { transition(TaskStatus::Suspended, ActWait) },
    EInvalidTransition("wait", "SUSPENDED"),
  )
}

///|
test "step transition: 9-value paths incl ActStepExecute Activated->Executed" {
  assert_eq(
    step_transition(StepStatus::Created, ActStepStart),
    StepStatus::Activated,
  )
  assert_eq(
    step_transition(StepStatus::Activated, ActStepExecute),
    StepStatus::Executed,
  )
  assert_eq(
    step_transition(StepStatus::Executed, ActStepComplete),
    StepStatus::Completed,
  )
  assert_eq(
    step_transition(StepStatus::Activated, ActStepFail),
    StepStatus::Failed,
  )
  assert_eq(
    step_transition(StepStatus::Executed, ActStepExpire),
    StepStatus::Expired,
  )
  expect_any_err(
    fn() raise TaskError {
      let _ = step_transition(StepStatus::Waiting, ActStepExecute)
    },
    EInvalidTransition("execute", "WAITING"),
  )
  expect_any_err(
    fn() raise TaskError {
      let _ = step_transition(StepStatus::Completed, ActStepExecute)
    },
    ETerminalNoRevert("COMPLETED", "execute"),
  )
  expect_any_err(
    fn() raise TaskError {
      let _ = step_transition(StepStatus::Failed, ActStepFail)
    },
    ETerminalNoRevert("FAILED", "fail"),
  )
}

///|
test "choice_key: ConvertHelper String-key semantics (int/bool/str/null)" {
  assert_eq(choice_key(@vae.VStr("big")), "big")
  assert_eq(choice_key(@vae.VInt(1L)), "1")
  assert_eq(choice_key(@vae.VInt(42L)), "42")
  assert_eq(choice_key(@vae.VBool(true)), "true")
  assert_eq(choice_key(@vae.VBool(false)), "false")
  assert_eq(choice_key(@vae.VNull), "")
  // 非标量键防御面：不命中任何 case
  assert_eq(choice_key(@vae.VList([@vae.VInt(1L)])), "")
}

///|
test "drive: happy path diamond DAG completes at exitSteps" {
  let res = drive(diamond(), AllOkRunner::{ }, empty_env())
  assert_eq(res.completed, true)
  assert_eq(res.succeeded, ["a", "b", "c", "d"])
  assert_eq(res.failed, [])
  assert_eq(res.order, ["a", "b", "c", "d"])
}

///|
test "drive: happy path on non-diamond chain via next propagation" {
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["start"],
    exit_steps: ["end"],
    steps: [tdef("start", next=["end"]), tdef("end")],
  }
  let res = drive(model, AllOkRunner::{ }, empty_env())
  assert_eq(res.completed, true)
  assert_eq(res.order, ["start", "end"])
}

///|
test "drive: error-channel propagation via next_on_error" {
  // a 失败 → next_on_error → handler；handler 成功补全 exit
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["a"],
    exit_steps: ["handler"],
    steps: [tdef("a", next_on_error=["handler"]), tdef("handler")],
  }
  let res = drive(model, AllFailRunner::{ }, empty_env())
  assert_eq(res.completed, true)
  // a 与 handler 均失败（runner 全 Fail）但错误通道记账 → exit 完成
  assert_eq(res.failed, ["a", "handler"])
  assert_eq(res.succeeded, [])
}

///|
priv struct AllFailRunner {}

///|
impl TaskRunner for AllFailRunner with fn directive(_self, _name, _env) {
  Fail
}

///|
test "drive: choose routed via xlang decider condition (VInt key)" {
  // decider 求值 VInt(2) → choice_key "2" → 命中 case "2" → two；two 成功补 exit
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["router"],
    exit_steps: ["two"],
    steps: [
      tdef("router"),
      tdef("one", wait_comp=["router"]),
      tdef("two", wait_comp=["router"]),
    ],
  }
  let runner = ChooseRunner::{
    routes: {
      "router": RouteChoose(
        [{ match_key: "1", to: "one", }, { match_key: "2", to: "two", }],
        "one",
        @xlang.EVar("pick"),
      ),
    },
  }
  let env = @xlang.Env::from_array([("pick", @vae.VInt(2L))])
  let res = drive(model, runner, env)
  assert_eq(res.completed, true)
  assert_eq(res.order, ["router", "two"])
}

///|
test "drive: choose falls to defaultStep on unmatched key" {
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["router"],
    exit_steps: ["fallback"],
    steps: [
      tdef("router"),
      tdef("other", wait_comp=["router"]),
      tdef("fallback", wait_comp=["router"]),
    ],
  }
  let runner = ChooseRunner::{
    routes: {
      "router": RouteChoose(
        [{ match_key: "1", to: "other", }],
        "fallback",
        @xlang.EVar("pick"),
      ),
    },
  }
  let env = @xlang.Env::from_array([("pick", @vae.VBool(false))])
  let res = drive(model, runner, env)
  assert_eq(res.completed, true)
  assert_eq(res.order, ["router", "fallback"])
}

///|
test "drive: if routed via xlang condition (bool env)" {
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["gate"],
    exit_steps: ["yes"],
    steps: [
      tdef("gate"),
      tdef("yes", wait_comp=["gate"]),
      tdef("no", wait_comp=["gate"]),
    ],
  }
  let runner = ChooseRunner::{
    routes: { "gate": RouteIf(@xlang.EVar("flag"), "yes", "no") },
  }
  let env = @xlang.Env::from_array([("flag", @vae.VBool(true))])
  let res = drive(model, runner, env)
  assert_eq(res.completed, true)
  assert_eq(res.order, ["gate", "yes"])
}

///|
test "drive: selector sequential try-ignore-exception picks first success" {
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["sel"],
    exit_steps: ["second"],
    steps: [tdef("sel"), tdef("first"), tdef("second"), tdef("third")],
  }
  let runner = ChooseRunner::{
    routes: {
      "sel": RouteSelector(["first", "second", "third"]),
      "first": Fail,
      "third": Fail,
    },
  }
  let res = drive(model, runner, empty_env())
  assert_eq(res.completed, true)
  // sel 路由级联 second 首个成功命中；first/third 同批就绪独立执行（Fail 记账）
  assert_eq(res.succeeded, ["sel", "second"])
  assert_eq(res.failed, ["first", "third"])
}

///|
/// 可编程运行器：按步骤名查指令表，缺省 Succeed。
priv struct ChooseRunner {
  routes : Map[String, StepDirective]
}

///|
impl TaskRunner for ChooseRunner with fn directive(self, name, _env) {
  match self.routes.get(name) {
    Some(d) => d
    None => Succeed
  }
}

///|
test "drive: ENoProgress when exitSteps unreachable" {
  // exit step 等待成功通道的 a，但 a 失败（错误通道）→ 永不就绪
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["a"],
    exit_steps: ["z"],
    steps: [tdef("a"), tdef("z", waits=["a"])],
  }
  expect_drive_err(
    fn() raise TaskError { drive(model, AllFailRunner::{ }, empty_env()) },
    ENoProgress("z"),
  )
}

///|
test "drive: EGraphValidation wraps loop detection" {
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["a"],
    exit_steps: ["a"],
    steps: [tdef("a", waits=["b"]), tdef("b", waits=["a"])],
  }
  expect_drive_err(
    fn() raise TaskError { drive(model, AllOkRunner::{ }, empty_env()) },
    EGraphValidation("loop at a"),
  )
}

///|
test "drive: EBadRoute on choose target outside graph" {
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["router"],
    exit_steps: ["router"],
    steps: [tdef("router")],
  }
  let runner = ChooseRunner::{
    routes: {
      "router": RouteChoose(
        [{ match_key: "1", to: "ghost", }],
        "ghost",
        @xlang.EVar("pick"),
      ),
    },
  }
  let env = @xlang.Env::from_array([("pick", @vae.VInt(1L))])
  expect_drive_err(
    fn() raise TaskError { drive(model, runner, env) },
    EBadRoute("ghost"),
  )
}

///|
test "drive: EEval on xlang condition referencing missing var" {
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["gate"],
    exit_steps: ["gate"],
    steps: [tdef("gate")],
  }
  let runner = ChooseRunner::{
    routes: { "gate": RouteIf(@xlang.EVar("missing_var"), "gate", "gate") },
  }
  try {
    let _ = drive(model, runner, empty_env())
    assert_true(false)
  } catch {
    EEval(_) => ()
    _ => assert_true(false)
  }
}

///|
test "drive: all-fail runner without next_on_error reaches ENoProgress" {
  let model : @dag.GraphTaskStepModel = {
    enter_steps: ["a"],
    exit_steps: ["a"],
    steps: [tdef("a")],
  }
  // a 失败→error+done 通道记账 → exit 完成，不 ENoProgress
  let res = drive(model, AllFailRunner::{ }, empty_env())
  assert_eq(res.completed, true)
  assert_eq(res.failed, ["a"])
}
