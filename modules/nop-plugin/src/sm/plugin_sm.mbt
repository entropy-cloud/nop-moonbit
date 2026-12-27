/// nop-plugin/sm — 插件单层六态状态机纯函数面（M5-WI23）。
///
/// 上游探针（path@commit，ISS-0045 全形钉定）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-plugin/`
/// - `nop-plugin-api/src/main/java/io/nop/plugin/api/PluginState.java`（六态逐字 + 各态占有关系 javadoc）
/// - `nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/VfsPluginDefinition.java`
///   （activate/deactivate 分支实态、unload 守卫、AUTO_ACTIVATION_FAILURE_THRESHOLD=5、
///   onActivationFailed/onActivationSucceeded 暂停标志位）
/// - `nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/ICoeffectEvaluator.java`
///   （isRequiresSatisfied(Set<String>) + isGlobalConfigMatched(prop, expected) 回引契约）
///
/// 投影声明：上游为守卫式方法（lifecycleLock 内分支，无事件枚举）；本包
/// `transition(state, event)` 为**合法再模型化投影**——事件枚举 = 上游方法进入点的类型化
/// 投影，迁移语义逐条对照上游锁内分支（详见各 event 注释）。
///
/// 不变量（INV）：
/// - INV-P1：一个定义至多一个激活；ACTIVATED 幂等 activate 不重跑 activator（上游 in-flight 单飞）。
/// - INV-P2：unload 守卫类型化拒绝 ACTIVATED/ACTIVATING/DEACTIVATING（ERR_PLUGIN_NOT_DEACTIVATED 投影）；
///   FAILED 已清理完毕可 unload（上游同分支）。
/// - INV-P3：暂停 = 标志位非第七态——连续自动激活失败 ≥ 5（AUTO_ACTIVATION_FAILURE_THRESHOLD）
///   置 isAutoActivationPaused；仅显式成功 activate 清计数 + 解除暂停（上游语义不变迁移）。
/// - INV-P4：门控四分支：ACTIVATED 幂等 true / ACTIVATING·DEACTIVATING false /
///   非 LOADED·FAILED（UNLOADED）类型化拒绝 / LOADED·FAILED 门控不满足 no-op false。
/// - INV-P5：deactivate 失败落定 FAILED（DeactivateFailed 事件投影上游 scope.close/stop 失败聚合落 FAILED）。
/// - INV-P6：coeffect 评估器未注入时保守放行（上游 warn+true 防御面），有 requires/if-property
///   声明时经回引评估（requires 全满足 且 if-property 匹配）。

///|
/// 插件单层六态（上游 PluginState.java 逐字投影；MoonBit 构造子 CamelCase 命名映射）。
#derive(Eq, Debug)
pub(all) enum PluginState {
  /// UNLOADED：定义未加载（初始态 / unload 后）。
  Unloaded
  /// LOADED：定义已加载（静态定义可缓存；无 bean 实例与 effect）。
  Loaded
  /// ACTIVATING：激活中（门控满足后建容器/执行 activator/注册 effect 的中间态）。
  Activating
  /// ACTIVATED：已激活（service/command 可用）。
  Activated
  /// DEACTIVATING：去激活中（LIFO 回退全部 effect 的中间态）。
  Deactivating
  /// FAILED：激活失败或去激活失败（定义保留，可重试激活）。
  Failed
}

///|
/// 生命周期事件（上游方法进入点的类型化投影；守卫式无事件枚举——再模型化声明）。
#derive(Eq, Debug)
pub(all) enum PluginEvent {
  /// load(config)：UNLOADED/LOADED → LOADED（已 LOADED 幂等）。
  EvLoad
  /// unload()：UNLOADED/LOADED/FAILED → UNLOADED；ACTIVATED/中间态类型化拒绝。
  EvUnload
  /// activate()：LOADED/FAILED → ACTIVATING；ACTIVATED 幂等；UNLOADED/中间态拒绝。
  EvActivate
  /// 激活成功（activator 执行完毕）：ACTIVATING → ACTIVATED。
  EvActivationSucceeded
  /// 激活失败（回滚本次激活资源后落定）：ACTIVATING → FAILED。
  EvActivationFailed
  /// deactivate()：ACTIVATED → DEACTIVATING；非激活态幂等 no-op（上游守卫 `state != ACTIVATED → return`）。
  EvDeactivate
  /// 去激活成功（LIFO 回退 + 容器 stop 全部成功）：DEACTIVATING → LOADED（定义保留）。
  EvDeactivationSucceeded
  /// 去激活失败（disposer/stop 失败聚合）：DEACTIVATING → FAILED（半停容器不可信，拒绝回退）。
  EvDeactivateFailed
}

///|
/// 插件错误族（上游 PluginApiErrors/PluginManagerErrors 关键码投影）。
#derive(Eq, Debug)
pub(all) suberror PluginError {
  /// 非法迁移（穷尽矩阵中的非法 state×event 对）。
  InvalidTransition(PluginState, PluginEvent)
  /// ERR_PLUGIN_NOT_DEACTIVATED 投影：ACTIVATED/ACTIVATING/DEACTIVATING 态 unload/activate 被拒。
  NotDeactivated(state~ : PluginState)
  /// ERR_PLUGIN_DEFINITION_NOT_LOADED 投影：UNLOADED 态 activate 被拒。
  NotLoaded(state~ : PluginState)
  /// ERR_PLUGIN_ACTIVATION_FAILED 投影：激活失败（消息 = 失败摘要）。
  ActivationFailed(msg~ : String)
  /// 去激活失败聚合（上游 deactivate failure 落 FAILED 面）。
  DeactivateFailed(msg~ : String)
  /// 插件声明解析失败（*.plugin.xml 结构面）。
  InvalidDeclaration(msg~ : String)
  /// ERR_PLUGIN_INVALID_COEFFECT_SPEC 投影：if-property spec 空 name 等。
  InvalidCoeffectSpec(msg~ : String)
  /// ERR_PLUGIN_ACTIVATOR_NOT_FOUND 投影：registry 中无声明 activator bean。
  ActivatorNotFound(activator~ : String)
  /// ERR_PLUGIN_SHA256_MISMATCH 投影：uber-jar 轨 artifact 摘要不匹配（jar 轨本体 = Deferred 宿主面）。
  Sha256Mismatch(expected~ : String, actual~ : String)
}

///|
/// 连续自动激活失败阈值（上游 VfsPluginDefinition.AUTO_ACTIVATION_FAILURE_THRESHOLD = 5 逐字）。
pub const AUTO_ACTIVATION_FAILURE_THRESHOLD : Int32 = 5

///|
/// 暂停机制状态（标志位非第七态——INV-P3）：连续失败计数 + isAutoActivationPaused 标志位。
#derive(Eq, Debug)
pub(all) struct AutoActivationPause {
  failures : Int32
  paused : Bool
}

///|
pub fn AutoActivationPause::new() -> AutoActivationPause {
  { failures: 0, paused: false, }
}

///|
/// 上游 onActivationFailed：计数 +1；达到阈值且未暂停 → 置暂停标志（幂等，仅首次置位时警示面）。
pub fn AutoActivationPause::on_activation_failed(
  self : AutoActivationPause,
) -> AutoActivationPause {
  let failures = self.failures + 1
  {
    failures,
    paused: self.paused || failures >= AUTO_ACTIVATION_FAILURE_THRESHOLD,
  }
}

///|
/// 上游 onActivationSucceeded（仅显式成功 activate 触达）：清计数 + 解除暂停。
pub fn AutoActivationPause::on_activation_succeeded(
  _self : AutoActivationPause,
) -> AutoActivationPause {
  { failures: 0, paused: false, }
}

///|
/// 上游 isAutoActivationPaused：reconcile 自动激活读取（暂停 → 跳过自动尝试）。
pub fn AutoActivationPause::is_auto_activation_paused(
  self : AutoActivationPause,
) -> Bool {
  self.paused
}

///|
/// 定义级 if-property 声明（上游 IfPropertySpec：格式 propName|expectedValue，
/// 缺省 expectedValue 视为 true；值域收敛到 nop-core Value）。
#derive(Eq, Debug)
pub(all) struct IfPropSpec {
  name : String
  expected : @value.Value
}

///|
/// 缺省期望值（上游 expected==null||empty → Boolean.TRUE）。
pub fn IfPropSpec::default_expected() -> @value.Value {
  @value.VBool(true)
}

///|
/// coeffect 评估器回引契约（上游 ICoeffectEvaluator 逐面）：实现侧持有 manager 级状态
/// （其他定义的激活状态、全局配置）；定义自身无 manager 引用——load 时注入（数据流缝）。
pub(open) trait CoeffectEvaluator {
  /// requires 依赖集是否满足：每个依赖名对应的 plugin 存在且处于 ACTIVATED。
  fn is_requires_satisfied(Self, Set[String]) -> Bool
  /// 定义级 if-property 是否满足：全局配置中 propName 值等于 expected（宽松比较）。
  fn is_global_config_matched(Self, prop : String, expected : @value.Value) -> Bool
}

///|
/// 定义级 coeffect 门控评估（上游 isDefinitionGateSatisfied 逐分支）：
/// 评估器未注入 → 保守放行 true（上游 warn+true 防御面）；requires 非空且不满足 → false；
/// if-property 声明且不匹配 → false；否则 true。
pub fn is_definition_gate_satisfied(
  requires : Set[String],
  if_prop : IfPropSpec?,
  evaluator : &CoeffectEvaluator?,
) -> Bool {
  let e = match evaluator {
    None => return true
    Some(e) => e
  }
  if !requires.is_empty() &&
    !CoeffectEvaluator::is_requires_satisfied(e, requires) {
    return false
  }
  match if_prop {
    None => true
    Some(p) =>
      CoeffectEvaluator::is_global_config_matched(e, p.name, p.expected)
  }
}

///|
/// 门控 activate 四分支（INV-P4，Draft Review 约束⑦逐字）：
/// ① ACTIVATED 幂等 true（并发重复 activate 不重跑 activator）；
/// ② ACTIVATING/DEACTIVATING → false（中间态，同步 Bool 面）；
/// ③ 非 LOADED·FAILED（即 UNLOADED）→ 类型化拒绝 NotLoaded；
/// ④ LOADED/FAILED 门控不满足 → no-op false（不抛异常，§五）。
pub fn gate_activate(
  state : PluginState,
  gate_satisfied : Bool,
) -> Bool raise PluginError {
  match state {
    Activated => true
    Activating | Deactivating => false
    Unloaded => raise NotLoaded(state~)
    Loaded | Failed => gate_satisfied
  }
}

///|
/// 六态状态机纯转移函数（穷尽 match；非法迁移 → InvalidTransition——INV-P1/P2/P5 全矩阵）。
pub fn transition(
  state : PluginState,
  event : PluginEvent,
) -> PluginState raise PluginError {
  match event {
    EvLoad =>
      // 上游 load：置 LOADED（已 LOADED 幂等——不重复 load，config 并入定义级配置域）
      match state {
        Unloaded | Loaded => Loaded
        _ => raise InvalidTransition(state, event)
      }
    EvUnload =>
      // 上游 unload 守卫：ACTIVATED/中间态类型化拒绝；FAILED 清理完毕可 unload；UNLOADED 幂等
      match state {
        Unloaded | Loaded | Failed => Unloaded
        Activated | Activating | Deactivating => raise NotDeactivated(state~)
      }
    EvActivate =>
      // 上游 activate 分支序：ACTIVATED 幂等 / 中间态 NOT_DEACTIVATED / UNLOADED NOT_LOADED /
      // LOADED·FAILED → ACTIVATING（门控不满足在门控面处理，不入迁移）
      match state {
        Activated => Activated
        Activating | Deactivating => raise NotDeactivated(state~)
        Unloaded => raise NotLoaded(state~)
        Loaded | Failed => Activating
      }
    EvActivationSucceeded =>
      match state {
        Activating => Activated
        _ => raise InvalidTransition(state, event)
      }
    EvActivationFailed =>
      // 激活失败：回滚本次激活创建的资源后落定 FAILED（不残留半激活状态）
      match state {
        Activating => Failed
        _ => raise InvalidTransition(state, event)
      }
    EvDeactivate =>
      // 上游 doDeactivate 守卫 `state != ACTIVATED → return`：非激活态幂等 no-op
      match state {
        Activated => Deactivating
        _ => state
      }
    EvDeactivationSucceeded =>
      match state {
        Deactivating => Loaded
        _ => raise InvalidTransition(state, event)
      }
    EvDeactivateFailed =>
      // 失败聚合落定 FAILED（临界区出口前落定，不滞留中间态；半停容器不可信）
      match state {
        Deactivating => Failed
        _ => raise InvalidTransition(state, event)
      }
  }
}

///|
/// reconcile 自动激活最小面（上游 reconcile 级联收敛投影）：仅 LOADED（待激活）/FAILED
/// （可重试）态、未暂停（isAutoActivationPaused=false）、门控满足时尝试自动激活。
pub fn reconcile_should_auto_activate(
  state : PluginState,
  paused : Bool,
  gate_satisfied : Bool,
) -> Bool {
  match state {
    Loaded | Failed => !paused && gate_satisfied
    _ => false
  }
}
