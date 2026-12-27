# nop-plugin/sm

插件单层六态状态机纯函数面（M5-WI23 Phase 1）：`PluginState` 六枚举 + `transition(state, event)`
raise 风格纯转移函数（穷尽 match，非法迁移 raise `PluginError::InvalidTransition`）+
门控 activate 四分支 + FAILED 重试 + 连续 5 次自动激活失败暂停计数（标志位非第七态）+
`CoeffectEvaluator` 回引契约（is_requires_satisfied/is_global_config_matched）+
reconcile 自动激活最小面。

- 上游探针（path@commit，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下 `nop-core-framework/nop-plugin/nop-plugin-api/src/main/java/io/nop/plugin/api/PluginState.java`（六态逐字 + 各态占有关系 javadoc）、`nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/VfsPluginDefinition.java`（activate/deactivate/unload 守卫/暂停阈值/gate 评估实态）、`impl/ICoeffectEvaluator.java`（回引契约逐面）。
- INV-P1~P6 见 `plugin_sm.mbt` 头注；测试矩阵：48 对 state×event 穷尽（合法落点 18 +
  类型化拒绝 6 + InvalidTransition 24）、门控四分支、暂停阈值边界（4/5/6 + 显式成功清零）、
  coeffect 驱动门控、reconcile 最小面、全生命周期状态链。
- 投影声明：上游为守卫式方法（lifecycleLock 内分支、无事件枚举），`PluginEvent` = 方法
  进入点的类型化投影（合法再模型化）；`sync-activate / async-deactivate` 不对称由纯函数链
  侧保留（activate 同步 Bool、deactivate 经 eff 包 LIFO 聚合面）。
- 工具链事实：`Result[T, suberror]` 出口触发 `result_error_return` lint → transition/gate
  采用 `T raise E` 风格（Evidence 草图原形）；黑盒测试经 TrOutcome/GateOutcome 普通 enum
  承载判定（docs/logs/2026/12-23-porting-difficulties.md 同款）。
