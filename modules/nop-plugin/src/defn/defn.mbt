/// nop-plugin/defn — 插件定义面（M5-WI23）：*.plugin.xml 声明解析（XNode）、注入 Hasher
/// 契约（唯一哈希落地——禁内置摘要，WI8 先例）、双轨来源声明、nop-ioc 激活钩子面。
///
/// 上游探针（path@commit）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-plugin/`
/// - `nop-plugin-api/src/main/resources/_vfs/nop/schema/plugin/plugin.xdef`
///   （@name 必填 / @requires csv-set / @if-property propName|expectedValue / @activator bean-name；
///   `<beans xdef:ref="/nop/schema/beans.xdef"/>` 子元素——beans 模型面不落，Deferred）
/// - `nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/VfsPluginDefinition.java`
///   parseRequires（csv → Set、trim、空段丢弃）/ parseIfProperty（'|' 首拆、缺省 TRUE、
///   空 name → ERR_PLUGIN_INVALID_COEFFECT_SPEC）/ getName 防御兜底。
/// - `nop-plugin-manager/src/main/java/io/nop/plugin/manager/resolver/HttpPluginResourceResolver.java`
///   + `PluginManagerErrors.java` ERR_PLUGIN_SHA256_MISMATCH：SHA256 校验 = **uber-jar 轨实态**
///   （header/{url}.sha256/expectedHashes 三源、无源显式失败、缓存重验）；VFS 轨（本地
///   *.plugin.xml）零哈希——本包仅落注入 Hasher 契约（jar 轨本体 = 宿主 Deferred）。
/// - `nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/VfsPluginDefinition.java`
///   activateInternal 的 activator 查守（containsBean / ERR_PLUGIN_ACTIVATOR_NOT_FOUND）
///   → 本包 ActivationHook 经 nop-ioc BeanRegistry.get 查守投影。
///
/// 不变量（INV）：
/// - INV-D1：声明解析面 = plugin.xdef 属性投影——name 必填（缺失 InvalidDeclaration）、
///   requires csv-set（trim + 空段丢弃）、if-property 'prop|expected'（缺省 TRUE、空 name
///   InvalidCoeffectSpec）、activator 可选。
/// - INV-D2：Hasher trait 是唯一哈希落地——本包无任何内置摘要实现（WI8 教义：哈希摘要属
///   密码学原语 = 宿主 FFI）；verify_artifact 仅比对注入结果，mismatch → Sha256Mismatch。
/// - INV-D3：双轨来源声明——VFS 轨零哈希（声明解析不触碰 Hasher）；uber-jar 轨 = 宿主
///   Deferred，仅本契约先行钉定。
/// - INV-D4：激活钩子面 = registry 查守——activator 声明存在则必须在 BeanRegistry 中
///   可解析（缺失 ActivatorNotFound），无 activator 声明直接放行（上游 activatorName==null 分支）。

///|
/// 插件声明（plugin.xdef 属性投影；beans 子元素模型面不落——上游 BeansModel 交 nop-ioc 对接 WI）。
#derive(Eq, Debug)
pub(all) struct PluginDecl {
  name : String
  requires : Set[String]
  if_prop : @sm.IfPropSpec?
  activator : String?
}

///|
/// *.plugin.xml 声明解析（INV-D1）。XNode 树经 nop-serialization xml 面解析；
/// 结构不合 → InvalidDeclaration；if-property 空 name → InvalidCoeffectSpec（上游错误码投影）。
pub fn parse_plugin_decl(text : String) -> PluginDecl raise @sm.PluginError {
  let root : @xml.XNode = @xml.xnode_from_text(text~) catch {
    _ => raise @sm.InvalidDeclaration(msg="xml-parse-failed")
  }
  let elem = match root {
    @xml.Elem(e) => e
    @xml.Text(_) => raise @sm.InvalidDeclaration(msg="root-not-element")
  }
  if elem.tag != "plugin" {
    raise @sm.InvalidDeclaration(msg="root-tag-not-plugin")
  }
  let name = elem.attrs.get("name")
  match name {
    Some(n) if !n.is_empty() => ()
    _ => raise @sm.InvalidDeclaration(msg="name-required")
  }
  let requires = match elem.attrs.get("requires") {
    Some(spec) => parse_requires(spec)
    None => Set::from_array([])
  }
  let if_prop = match elem.attrs.get("if-property") {
    Some(spec) => Some(parse_if_property(spec))
    None => None
  }
  {
    name: name.unwrap(),
    requires,
    if_prop,
    activator: elem.attrs.get("activator"),
  }
}

///|
/// requires csv-set → Set（上游 parseRequires：trim + 空段丢弃）。
fn parse_requires(spec : String) -> Set[String] {
  let out : Array[String] = []
  for item in spec.split(",").collect() {
    let trimmed = item.to_owned().trim().to_owned()
    if !trimmed.is_empty() {
      out.push(trimmed)
    }
  }
  Set::from_array(out)
}

///|
/// if-property 'propName|expectedValue'（上游 parseIfProperty：'|' 首拆、缺省 TRUE、
/// 空 name → InvalidCoeffectSpec；expected "true"/"false" → VBool 其余 VString）。
fn parse_if_property(spec : String) -> @sm.IfPropSpec raise @sm.PluginError {
  let trimmed = spec.trim().to_owned()
  // '|' 首拆（char 扫描——nop-config substring_from 同款手写投影）
  let mut pos = -1
  let mut i = 0
  for ch in trimmed {
    if ch == '|' {
      pos = i
      break
    }
    i = i + 1
  }
  let name = if pos < 0 {
    trimmed
  } else {
    substring_range(trimmed, 0, pos).trim().to_owned()
  }
  if name.is_empty() {
    raise @sm.InvalidCoeffectSpec(msg="if-property-empty-name")
  }
  let expected : @value.Value = if pos < 0 {
    @sm.IfPropSpec::default_expected()
  } else {
    match
      substring_range(trimmed, pos + 1, trimmed.length()).trim().to_owned() {
      "true" => @value.VBool(true)
      "false" => @value.VBool(false)
      "" => @sm.IfPropSpec::default_expected()
      raw => @value.VStr(raw)
    }
  }
  { name, expected, }
}

///|
/// substring 手写投影（start 含 / end 不含；nop-config substring_from 同款）。
fn substring_range(s : String, start : Int32, end_ : Int32) -> String {
  let mut sb = ""
  let mut i = 0
  for ch in s {
    if i >= start && i < end_ {
      sb = sb + ch.to_string()
    }
    i = i + 1
  }
  sb
}

///|
/// 哈希契约（INV-D2/D3）：SHA256 摘要经注入 Hasher 提供——本包零内置摘要实现（WI8 教义：
/// 哈希 = 密码学原语 = 宿主 FFI）。uber-jar 轨校验面（HttpPluginResourceResolver 实态）；
/// hex 比对大小写不敏感（上游同）。
pub(open) trait Hasher {
  fn sha256_hex(Self, Bytes) -> String
}

///|
/// artifact 校验（jar 轨契约面；mismatch → Sha256Mismatch，上游 ERR_PLUGIN_SHA256_MISMATCH 投影）。
pub fn verify_artifact(
  hasher : &Hasher,
  expected_hex~ : String,
  data : Bytes,
) -> Unit raise @sm.PluginError {
  let actual = Hasher::sha256_hex(hasher, data).to_lower()
  if actual == expected_hex.to_lower() {
    return
  }
  raise @sm.Sha256Mismatch(expected=expected_hex, actual~)
}

///|
/// 激活钩子面（INV-D4）：nop-ioc BeanRegistry 查守——上游 activateInternal 的
/// containsBean/ERR_PLUGIN_ACTIVATOR_NOT_FOUND 分支投影。轻量耦合裁定：registry.get
/// 存在性查守 + 声明透传，bean 装配本体（BeanContainerBuilder 管线）不落——对接 WI。
pub(all) struct ActivationHook {
  registry : @registry.BeanRegistry
  activator : String?
}

///|
/// 激活前置查守：无 activator 声明 → Ok；有声明则必须在 registry 中可解析，
/// 缺失 → ActivatorNotFound。
pub fn check_activator(hook : ActivationHook) -> Unit raise @sm.PluginError {
  match hook.activator {
    None => ()
    Some(id) =>
      (hook.registry.get(id) catch {
        _ => raise @sm.ActivatorNotFound(activator=id)
      })
      |> ignore
  }
}

///|
/// 全生命周期端到端（load→activate→deactivate→unload + 回退序；sm 纯函数链 + eff LIFO 聚合）：
/// 门控不满足 → no-op 停留 LOADED；门控通过 → ACTIVATED（显式成功清暂停计数）→ deactivate
/// close_all LIFO 回退——失败聚合 → EvDeactivateFailed → FAILED（计数 +1），成功 → LOADED
/// → UNLOADED。返回（终态, pause', 聚合可选）。
pub fn run_lifecycle(
  decl : PluginDecl,
  gate_satisfied : Bool,
  scope : @eff.EffectScope,
  pause : @sm.AutoActivationPause,
) -> (@sm.PluginState, @sm.AutoActivationPause, @eff.DisposalAggregate?) {
  ignore(decl)
  // load：UNLOADED → LOADED（恒合法；防御分支保持显式）
  let state = @sm.transition(@sm.Unloaded, @sm.EvLoad) catch {
    _ => return (@sm.Failed, pause, None)
  }
  // 门控 activate 四分支
  let mut state = state
  let allowed = @sm.gate_activate(state, gate_satisfied) catch {
    _ => return (state, pause, None) // 类型化拒绝（UNLOADED 不可达——上方已 load）
  }
  if !allowed {
    // 门控不满足 no-op / 中间态 false：生命周期就地返回（上游 activate no-op false）
    return (state, pause, None)
  }
  if state != @sm.Activated {
    // LOADED/FAILED → ACTIVATING → ACTIVATED（激活子步恒成功面——activator 执行
    // 由宿主装配承载；显式成功清计数 + 解除暂停）
    state = @sm.transition(state, @sm.EvActivate) catch {
      _ => return (@sm.Failed, pause, None)
    }
    state = @sm.transition(state, @sm.EvActivationSucceeded) catch {
      _ => return (@sm.Failed, pause, None)
    }
  }
  let pause = pause.on_activation_succeeded()
  // deactivate：ACTIVATED → DEACTIVATING → close_all LIFO → 聚合判定
  state = @sm.transition(state, @sm.EvDeactivate) catch {
    _ => return (@sm.Failed, pause, None)
  }
  let agg = scope.close_all()
  if agg.failures.is_empty() {
    state = @sm.transition(state, @sm.EvDeactivationSucceeded) catch {
      _ => return (@sm.Failed, pause, Some(agg))
    }
  } else {
    // 聚合失败 → EvDeactivateFailed → FAILED（INV-E3/P5）。上游实态：暂停计数面
    // （activationFailures）仅由激活失败驱动（onActivationFailed）；去激活失败落 FAILED
    // 不入自动激活暂停计数（上游 doDeactivate 无计数调用）
    state = @sm.transition(state, @sm.EvDeactivateFailed) catch {
      _ => return (@sm.Failed, pause, Some(agg))
    }
  }
  // unload（仅 LOADED 可达；FAILED 停留不 unload——半停不可信）
  if state == @sm.Loaded {
    state = @sm.transition(state, @sm.EvUnload) catch {
      _ => return (@sm.Failed, pause, Some(agg))
    }
  }
  (state, pause, Some(agg))
}
