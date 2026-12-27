/// eff 包测试：LIFO 回退序、失败聚合 refs 保留、部分失败、幂等面、聚合→FAILED 映射
/// （INV-E1~E4 逐条，测试名显式标注）。黑盒测试面：@eff/@sm 限定。

///|
/// INV-E1 LIFO 回退序：后注册先回退（3→2→1）。
test "① LIFO rollback order: disposers run in reverse registration order" {
  let scope = @eff.EffectScope::new()
  let order : Array[String] = []
  let _a = scope.effect(fn() { order.push("first") })
  let _b = scope.effect(fn() { order.push("second") })
  let _c = scope.effect(fn() { order.push("third") })
  assert_eq(@eff.EffectScope::depth(scope), 3)
  let agg = scope.close_all()
  assert_eq(order, ["third", "second", "first"])
  assert_eq(agg, @eff.DisposalAggregate::{ disposed: 3, failures: [], })
  assert_eq(@eff.EffectScope::depth(scope), 0)
}

///|
/// INV-E2 失败聚合 refs 保留：单个 disposer raise → 失败项携带 ref id 与错误，不阻断其余回退。
test "② aggregation retains refs: raising disposer does not block the rest" {
  let scope = @eff.EffectScope::new()
  let ran : Array[String] = []
  let id_a = scope.effect(fn() { ran.push("a") })
  let id_b = scope.effect(fn() raise @sm.PluginError {
    ran.push("b")
    raise @sm.ActivationFailed(msg="disposer-b blew up")
  })
  let id_c = scope.effect(fn() { ran.push("c") })
  let agg = scope.close_all()
  // 回退序 3→2→1 全部尝试（失败不阻断）
  assert_eq(ran, ["c", "b", "a"])
  assert_eq(agg.disposed, 2)
  assert_eq(agg.failures, [
    @eff.DisposalFailure::{
      id: id_b,
      error: @sm.ActivationFailed(msg="disposer-b blew up"),
    },
  ])
  assert_eq(id_a, 0)
  assert_eq(id_b, 1)
  assert_eq(id_c, 2)
}

///|
/// INV-E2 部分失败：多个 disposer 失败逐项聚合（refs 各自保留、注册序）。
test "② partial failure: multiple failing disposers aggregate each ref" {
  let scope = @eff.EffectScope::new()
  let id_first = scope.effect(fn() raise @sm.PluginError {
    raise @sm.ActivationFailed(msg="boom-1")
  })
  let _mid = scope.effect(fn() {  })
  let id_last = scope.effect(fn() raise @sm.PluginError {
    raise @sm.ActivationFailed(msg="boom-2")
  })
  let agg = scope.close_all()
  assert_eq(agg.disposed, 1) // 仅中间成功
  assert_eq(agg.failures.length(), 2)
  // LIFO 回退序 = 聚合记录序：last(id=2) 先于 first(id=0)
  assert_eq(agg.failures[0].id, id_last)
  assert_eq(agg.failures[0].error, @sm.ActivationFailed(msg="boom-2"))
  assert_eq(agg.failures[1].id, id_first)
  assert_eq(agg.failures[1].error, @sm.ActivationFailed(msg="boom-1"))
}

///|
/// INV-E4 幂等面：close 后重复 close = 空聚合（栈已清空）。
test "④ close_all is idempotent: second close yields empty aggregate" {
  let scope = @eff.EffectScope::new()
  let mut runs = 0
  let _d = scope.effect(fn() { runs += 1 })
  let first = scope.close_all()
  assert_eq(first.disposed, 1)
  let second = scope.close_all()
  assert_eq(second, @eff.DisposalAggregate::{ disposed: 0, failures: [], })
  assert_eq(runs, 1) // disposer 不重复执行
}

///|
/// INV-E3 聚合 → FAILED 映射：空聚合 None；失败聚合 DeactivateFailed → EvDeactivateFailed → FAILED。
test "③ aggregate maps to FAILED: to_plugin_error + DeactivateFailed transition" {
  let ok_agg = @eff.DisposalAggregate::{ disposed: 2, failures: [], }
  assert_eq(ok_agg.to_plugin_error(), None)
  let bad_agg = @eff.DisposalAggregate::{
    disposed: 1,
    failures: [
      @eff.DisposalFailure::{ id: 0, error: @sm.ActivationFailed(msg="x"), },
    ],
  }
  match bad_agg.to_plugin_error() {
    Some(err) =>
      assert_eq(
        err,
        @sm.DeactivateFailed(msg="disposal-aggregate: disposed=1 failed=1"),
      )
    None => fail("expected aggregate error")
  }
  // 聚合错误驱动生命周期：DEACTIVATING --DeactivateFailed--> FAILED
  let landed = @sm.transition(@sm.Deactivating, @sm.EvDeactivateFailed) catch {
    _ => fail("DeactivateFailed must be legal from Deactivating")
  }
  assert_eq(landed, @sm.Failed)
}

///|
/// 空栈 close：零 effect 直接回退 = 空聚合。
test "empty scope close: zero disposers yields empty aggregate" {
  let scope = @eff.EffectScope::new()
  assert_eq(scope.close_all(), @eff.DisposalAggregate::{
    disposed: 0,
    failures: [],
  })
}
