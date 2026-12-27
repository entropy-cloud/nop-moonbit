/// sm 包测试：穷尽迁移矩阵（合法/illegal 逐对）、门控四分支、暂停计数、coeffect 门控、
/// reconcile 最小面（INV-P1~P6 逐条，测试名显式标注）。
/// 黑盒测试面：@sm 限定。

///|
/// 迁移结果普通数据承载（Result/suberror 出口触发 result_error_return lint——
/// 借 docs/logs/2026/12-23-porting-difficulties.md 同款普通 enum 形态，匹配/判别不变）。
#derive(Eq, Debug)
enum TrOutcome {
  Landed(@sm.PluginState)
  Rejected(@sm.PluginError)
}

///|
#derive(Eq, Debug)
enum GateOutcome {
  Allowed(Bool)
  RejectedGate(@sm.PluginError)
}

///|
fn try_tr(s : @sm.PluginState, e : @sm.PluginEvent) -> TrOutcome {
  (@sm.transition(s, e) catch { err => return Rejected(err) }) |> Landed
}

///|
fn try_gate(s : @sm.PluginState, gate_satisfied : Bool) -> GateOutcome {
  (@sm.gate_activate(s, gate_satisfied) catch {
    err => return RejectedGate(err)
  })
  |> Allowed
}

///|
/// 穷尽枚举（上游 PluginState.java 六态 × 事件投影八值 = 48 对）。
fn all_states() -> Array[@sm.PluginState] {
  [
    @sm.Unloaded,
    @sm.Loaded,
    @sm.Activating,
    @sm.Activated,
    @sm.Deactivating,
    @sm.Failed,
  ]
}

///|
fn all_events() -> Array[@sm.PluginEvent] {
  [
    @sm.EvLoad,
    @sm.EvUnload,
    @sm.EvActivate,
    @sm.EvActivationSucceeded,
    @sm.EvActivationFailed,
    @sm.EvDeactivate,
    @sm.EvDeactivationSucceeded,
    @sm.EvDeactivateFailed,
  ]
}

///|
/// 矩阵期望表（合法落点 / 类型化拒绝——上游锁内分支逐条投影）。
fn legal(state : @sm.PluginState, event : @sm.PluginEvent) -> TrOutcome? {
  match event {
    @sm.EvLoad =>
      match state {
        @sm.Unloaded | @sm.Loaded => Some(Landed(@sm.Loaded))
        _ => None
      }
    @sm.EvUnload =>
      match state {
        @sm.Unloaded | @sm.Loaded | @sm.Failed => Some(Landed(@sm.Unloaded))
        @sm.Activated | @sm.Activating | @sm.Deactivating =>
          Some(Rejected(@sm.NotDeactivated(state~)))
      }
    @sm.EvActivate =>
      match state {
        @sm.Activated => Some(Landed(@sm.Activated))
        @sm.Loaded | @sm.Failed => Some(Landed(@sm.Activating))
        @sm.Activating | @sm.Deactivating =>
          Some(Rejected(@sm.NotDeactivated(state~)))
        @sm.Unloaded => Some(Rejected(@sm.NotLoaded(state~)))
      }
    @sm.EvActivationSucceeded =>
      match state {
        @sm.Activating => Some(Landed(@sm.Activated))
        _ => None
      }
    @sm.EvActivationFailed =>
      match state {
        @sm.Activating => Some(Landed(@sm.Failed))
        _ => None
      }
    @sm.EvDeactivate =>
      match state {
        @sm.Activated => Some(Landed(@sm.Deactivating))
        _ => Some(Landed(state)) // 非激活态幂等 no-op
      }
    @sm.EvDeactivationSucceeded =>
      match state {
        @sm.Deactivating => Some(Landed(@sm.Loaded))
        _ => None
      }
    @sm.EvDeactivateFailed =>
      match state {
        @sm.Deactivating => Some(Landed(@sm.Failed))
        _ => None
      }
  }
}

///|
/// INV-P1 穷尽合法矩阵：每个 state×event 对要么落在合法目标态，要么 InvalidTransition。
test "① exhaustive legal matrix: every legal state×event pair lands on the upstream target state" {
  let mut legal_count = 0
  for s in all_states() {
    for e in all_events() {
      let got = try_tr(s, e)
      match legal(s, e) {
        Some(expect) => {
          legal_count += 1
          assert_eq(got, expect)
        }
        None =>
          match got {
            Landed(_) => fail("expected invalid transition, got landed")
            Rejected(@sm.InvalidTransition(_, _)) => ()
            Rejected(_) => fail("expected InvalidTransition, got other error")
          }
      }
    }
  }
  // 24 非 illegals：合法落点 18（Load 2 + Unload 3 + Activate 3 + ActSucc 1 + ActFail 1
  // + Deactivate 6 + DeactSucc 1 + DeactFail 1）+ 类型化拒绝 6（Unload×激活/中间态 3
  // + Activate×中间态 2 + UNLOADED 1）
  assert_eq(legal_count, 24)
}

///|
/// INV-P2 unload 类型化守卫拒绝逐对显式断言（ACTIVATED/中间态 NOT_DEACTIVATED）。
test "② unload typed-guard rejections: ACTIVATED/ACTIVATING/DEACTIVATING → NotDeactivated" {
  assert_eq(
    try_tr(@sm.Activated, @sm.EvUnload),
    Rejected(@sm.NotDeactivated(state=@sm.Activated)),
  )
  assert_eq(
    try_tr(@sm.Activating, @sm.EvUnload),
    Rejected(@sm.NotDeactivated(state=@sm.Activating)),
  )
  assert_eq(
    try_tr(@sm.Deactivating, @sm.EvUnload),
    Rejected(@sm.NotDeactivated(state=@sm.Deactivating)),
  )
  // FAILED 清理完毕可 unload；UNLOADED 幂等
  assert_eq(try_tr(@sm.Failed, @sm.EvUnload), Landed(@sm.Unloaded))
  assert_eq(try_tr(@sm.Unloaded, @sm.EvUnload), Landed(@sm.Unloaded))
}

///|
/// INV-P5 DeactivateFailed→FAILED（Draft Review 约束⑤显式）+ DeactivationSucceeded→LOADED。
test "⑤ deactivate outcome: DeactivateFailed→FAILED, DeactivationSucceeded→LOADED" {
  assert_eq(
    try_tr(@sm.Deactivating, @sm.EvDeactivateFailed),
    Landed(@sm.Failed),
  )
  assert_eq(
    try_tr(@sm.Deactivating, @sm.EvDeactivationSucceeded),
    Landed(@sm.Loaded),
  )
  // DeactivateFailed 仅在 DEACTIVATING 合法
  assert_eq(
    try_tr(@sm.Activated, @sm.EvDeactivateFailed),
    Rejected(@sm.InvalidTransition(@sm.Activated, @sm.EvDeactivateFailed)),
  )
}

///|
/// INV-P4 门控 activate 四分支逐字。
test "⑦ gate_activate four branches" {
  // ① ACTIVATED 幂等 true
  assert_eq(try_gate(@sm.Activated, false), Allowed(true))
  assert_eq(try_gate(@sm.Activated, true), Allowed(true))
  // ② 中间态 false
  assert_eq(try_gate(@sm.Activating, true), Allowed(false))
  assert_eq(try_gate(@sm.Deactivating, true), Allowed(false))
  // ③ UNLOADED 类型化拒绝
  assert_eq(
    try_gate(@sm.Unloaded, true),
    RejectedGate(@sm.NotLoaded(state=@sm.Unloaded)),
  )
  // ④ LOADED/FAILED 门控透传（不满足 no-op false）
  assert_eq(try_gate(@sm.Loaded, false), Allowed(false))
  assert_eq(try_gate(@sm.Loaded, true), Allowed(true))
  assert_eq(try_gate(@sm.Failed, false), Allowed(false))
  assert_eq(try_gate(@sm.Failed, true), Allowed(true))
}

///|
/// INV-P3 暂停计数：阈值 5 边界（4 未暂停 / 5 暂停 / 6 仍暂停）、显式成功清零解除。
test "③ auto-activation pause counter: threshold=5 boundary, explicit success clears" {
  let mut p = @sm.AutoActivationPause::new()
  assert_false(p.is_auto_activation_paused())
  for _ in 0..<4 {
    p = p.on_activation_failed()
  }
  assert_false(p.is_auto_activation_paused()) // 4 < 5
  p = p.on_activation_failed()
  assert_true(p.is_auto_activation_paused()) // 达到阈值 5
  let mut p6 = p.on_activation_failed()
  assert_true(p6.is_auto_activation_paused()) // 6 仍暂停（幂等置位）
  assert_eq(p6.failures, 6)
  // 显式成功 activate：清计数 + 解除暂停
  p6 = p6.on_activation_succeeded()
  assert_eq(p6, @sm.AutoActivationPause::{ failures: 0, paused: false, })
  assert_false(p6.is_auto_activation_paused())
  // 阈值常量逐字（上游 AUTO_ACTIVATION_FAILURE_THRESHOLD = 5）
  assert_eq(@sm.AUTO_ACTIVATION_FAILURE_THRESHOLD, 5)
}

///|
/// 测试桩评估器（coeffect 门控驱动）。
#derive(Eq, Debug)
struct StubEvaluator {
  active : Set[String]
  config : Map[String, @value.Value]
}

///|
impl @sm.CoeffectEvaluator for StubEvaluator with fn is_requires_satisfied(
  self,
  requires,
) {
  for dep in requires {
    if !self.active.contains(dep) {
      return false
    }
  }
  true
}

///|
impl @sm.CoeffectEvaluator for StubEvaluator with fn is_global_config_matched(
  self,
  prop,
  expected,
) {
  match self.config.get(prop) {
    Some(v) => v == expected
    None => false
  }
}

///|
/// INV-P6 coeffect 驱动门控：requires 全满足 / 部分不满足 / if-property 匹配与不匹配 /
/// 评估器未注入保守放行（上游 warn+true 防御面）。
test "⑥ coeffect-driven gate: requires/if-property via injected evaluator, absent evaluator allows" {
  let eval : StubEvaluator = {
    active: Set::from_array(["depA", "depB"]),
    config: Map::from_array([("agent.tools.enabled", @value.VBool(true))]),
  }
  let requires = Set::from_array(["depA", "depB"])
  let if_prop = @sm.IfPropSpec::{
    name: "agent.tools.enabled",
    expected: @value.VBool(true),
  }
  // requires 满足 + if-property 匹配
  assert_true(
    @sm.is_definition_gate_satisfied(requires, Some(if_prop), Some(eval)),
  )
  // requires 部分不满足
  let partial = Set::from_array(["depA", "depX"])
  assert_false(
    @sm.is_definition_gate_satisfied(partial, Some(if_prop), Some(eval)),
  )
  // if-property 不匹配（期望 false 实际 true）
  let neg = @sm.IfPropSpec::{
    name: "agent.tools.enabled",
    expected: @value.VBool(false),
  }
  assert_false(
    @sm.is_definition_gate_satisfied(requires, Some(neg), Some(eval)),
  )
  // 未声明 requires/if-property（空集 + None）恒满足
  assert_true(
    @sm.is_definition_gate_satisfied(Set::from_array([]), None, Some(eval)),
  )
  // 评估器未注入 → 保守放行
  assert_true(@sm.is_definition_gate_satisfied(requires, Some(if_prop), None))
}

///|
/// reconcile 自动激活最小面：LOADED/FAILED 且未暂停且门控满足才尝试。
test "reconcile minimal face: only LOADED/FAILED unpaused gate-satisfied attempts auto-activate" {
  assert_true(@sm.reconcile_should_auto_activate(@sm.Loaded, false, true))
  assert_true(@sm.reconcile_should_auto_activate(@sm.Failed, false, true))
  assert_false(@sm.reconcile_should_auto_activate(@sm.Loaded, true, true)) // 暂停
  assert_false(@sm.reconcile_should_auto_activate(@sm.Loaded, false, false)) // 门控不满足
  assert_false(@sm.reconcile_should_auto_activate(@sm.Activated, false, true)) // 已激活
  assert_false(@sm.reconcile_should_auto_activate(@sm.Unloaded, false, true))
  assert_false(@sm.reconcile_should_auto_activate(@sm.Activating, false, true))
  assert_false(
    @sm.reconcile_should_auto_activate(@sm.Deactivating, false, true),
  )
}

///|
/// 全生命周期状态序列（load→activate→deactivate→unload 经 transition 纯函数链）。
test "lifecycle state chain via transition: load→activate→activated→deactivate→loaded→unload" {
  let step = fn(
    s : @sm.PluginState,
    e : @sm.PluginEvent,
  ) -> @sm.PluginState raise {
    @sm.transition(s, e)
  }
  let s = step(@sm.Unloaded, @sm.EvLoad)
  let s = step(s, @sm.EvActivate)
  let s = step(s, @sm.EvActivationSucceeded)
  assert_eq(s, @sm.Activated)
  let s = step(s, @sm.EvDeactivate)
  assert_eq(s, @sm.Deactivating)
  let s = step(s, @sm.EvDeactivationSucceeded)
  assert_eq(s, @sm.Loaded)
  let s = step(s, @sm.EvUnload)
  assert_eq(s, @sm.Unloaded)
  // 激活失败重试链：ACTIVATING → FAILED → (重试) ACTIVATING
  let f = step(@sm.Activating, @sm.EvActivationFailed)
  assert_eq(f, @sm.Failed)
  assert_eq(step(f, @sm.EvActivate), @sm.Activating)
}
