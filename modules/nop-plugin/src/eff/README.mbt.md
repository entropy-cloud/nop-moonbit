# nop-plugin/eff

effect 资源栈（LIFO 回退）+ 失败聚合面（M5-WI23 Phase 2）：`EffectScope.effect` 注册
（唯一 ref id）+ `close_all` 注册逆序回退 + 失败逐段尽力不阻断 + `DisposalAggregate`
失败项 refs 保留 + `to_plugin_error` 聚合 → `DeactivateFailed`（由 sm 面映射
EvDeactivateFailed → FAILED）。

- 上游探针（path@commit）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下 `nop-core-framework/nop-plugin/nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/VfsPluginDefinition.java`（doDeactivate 先 scope.close() LIFO 再容器 stop；失败逐段尽力、失败聚合保留原引用、聚合落 FAILED——裁定②失败终态表）、`impl/PluginScopeImpl.java`（effect 注册面）。
- INV-E1~E4 见 `eff.mbt` 头注；测试：LIFO 回退序、失败聚合 refs 保留、部分失败逐项聚合、
  close 幂等面、聚合 → FAILED 映射。
- 降级声明：容器 stop 段（IBeanContainer.stop）不落——bean 装配本体对接 nop-ioc WI；
  并发锁面（lifecycleLock/FutureHelper）= 宿主并发面。
