/// nop-plugin/eff — effect 资源栈（LIFO 回退）+ 失败聚合面（M5-WI23）。
///
/// 上游探针（path@commit）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-plugin/`
/// - `nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/VfsPluginDefinition.java`
///   doDeactivate/rollbackActivation：先 scope.close()（LIFO 回退全部注册 effect）再子容器 stop；
///   失败逐段尽力、失败聚合保留原引用（裁定②：FAILED 残留 = 待恢复入口处置的显式信号）、
///   聚合落 FAILED（半停容器不可信，拒绝回退 ACTIVATED/LOADED）。
/// - `nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/PluginScopeImpl.java`
///   （scope.effect 注册面；close = 逆序回退）。
///
/// 不变量（INV）：
/// - INV-E1：LIFO 回退序——close_all 以注册逆序逐个执行 disposer，后注册先回退。
/// - INV-E2：失败聚合保留 refs——单个 disposer 异常不阻断后续回退（逐段尽力），失败项
///   以注册 id 保留在 DisposalAggregate.failures；引用（Disposer 自身）随聚合面可追溯。
/// - INV-E3：聚合 → FAILED——aggregate_error 非空 → PluginError::DeactivateFailed，
///   由生命周期面映射 EvDeactivateFailed → FAILED（sm 包 INV-P5）。
/// - INV-E4：close_all 幂等面——回退后栈清空，重复 close 为空聚合。

///|
/// disposer：注册时分配唯一 ref id（INV-E2 聚合追溯键）+ 回退闭包（可 raise @sm.PluginError）。
pub(all) struct Disposer {
  id : Int32
  dispose : () -> Unit raise @sm.PluginError
}

///|
/// effect 资源栈（上游 PluginScopeImpl 的 effect 注册 + LIFO close 投影）。
/// 可变面以 Array cell 承载（WI5 先例族：struct 可变面单元素 Array cell）。
pub(all) struct EffectScope {
  priv stack : Array[Disposer]
  priv next_id : Array[Int32]
}

///|
pub fn EffectScope::new() -> EffectScope {
  { stack: [], next_id: [0], }
}

///|
/// 注册 effect（上游 scope.effect）；返回 ref id。
pub fn EffectScope::effect(
  self : EffectScope,
  dispose : () -> Unit raise @sm.PluginError,
) -> Int32 {
  let id = self.next_id[0]
  self.next_id[0] = id + 1
  self.stack.push({ id, dispose, })
  id
}

///|
/// 当前未回退 effect 数（测试/观测面）。
pub fn EffectScope::depth(self : EffectScope) -> Int32 {
  self.stack.length()
}

///|
/// 单个回退失败（INV-E2：ref id 保留 + 错误保留）。
#derive(Eq, Debug)
pub(all) struct DisposalFailure {
  id : Int32
  error : @sm.PluginError
}

///|
/// 回退聚合（INV-E2/E3）：disposed = 成功回退数；failures = 失败项（ref 保留）。
#derive(Eq, Debug)
pub(all) struct DisposalAggregate {
  mut disposed : Int32
  failures : Array[DisposalFailure]
}

///|
/// close_all：LIFO 回退全部 effect（INV-E1/E4）。逐段尽力——失败不阻断后续回退，
/// 聚合失败项（refs 保留）。回退后栈清空（重复 close = 空聚合）。
pub fn EffectScope::close_all(self : EffectScope) -> DisposalAggregate {
  let agg : DisposalAggregate = { disposed: 0, failures: [], }
  let mut i = self.stack.length() - 1
  while i >= 0 {
    let d = self.stack[i]
    try {
      (d.dispose)()
      agg.disposed += 1
    } catch {
      error => agg.failures.push({ id: d.id, error, })
    }
    i -= 1
  }
  self.stack.clear()
  agg
}

///|
/// 聚合 → 错误面（INV-E3）：无失败 → None；有失败 → DeactivateFailed（含成功/失败计数摘要），
/// 由生命周期面映射 EvDeactivateFailed → FAILED。
pub fn DisposalAggregate::to_plugin_error(
  self : DisposalAggregate,
) -> @sm.PluginError? {
  if self.failures.is_empty() {
    None
  } else {
    Some(
      @sm.DeactivateFailed(
        msg="disposal-aggregate: disposed=\{self.disposed} failed=\{self.failures.length()}",
      ),
    )
  }
}
