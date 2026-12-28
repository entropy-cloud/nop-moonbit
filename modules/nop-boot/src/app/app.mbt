/// nop-boot/app — AppConfig 显式配置面 + App 组装 struct + 显式 initializer 序列 +
/// 启动序列（config→registry→plugins→app，换范式序）。
///
/// 上游探针（path@commit，ISS-0045 全形钉定）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopApplication.java`
///   （启动序列①-⑧实态：logStarting → command-args → shutdown-hook →
///   CoreInitialization.initialize() → banner → logStarted → command branch → destroy）
/// - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopBootConfigs.java`
///   （nop.banner.enabled=true / nop.boot.print-success=false 配置面逐字）
/// - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopBootConstants.java`
///   （DEFAULT_BANNER_PATH="classpath:nop/banner.txt"）
/// - `nop-kernel/nop-core/src/main/java/io/nop/core/initialize/CoreInitialization.java`
///   （装配主体：ServiceLoader.load(ICoreInitializer) + SafeOrderedComparator 按 order()
///   升序 initializeTo 推进；失败 → destroy() → rethrow；destroy = reverseList 逐 initializer）
/// - `nop-kernel/nop-core/src/main/java/io/nop/core/CoreConstants.java` L198-221
///   （INITIALIZER_PRIORITY_INTERNAL=3000-200=2800 / START_CONFIG=+40=2840 /
///   REGISTER_VFS=+50=2850 / IOC=ANALYZE(5000)-100=4900）
///
/// 换范式声明（Evidence `docs/moonbit-guide/05-nop-platform/kernel-core.md` §3/§6）：
/// - ServiceLoader 发现 → **显式 initializer 列表**（`sort_initializers` 按 order 升序
///   稳定排序，平序按插入序）——范式换形声明。
/// - 注解扫描/类路径发现 → **显式构造**（bean 以显式 `BeanMeta` + 构造函数给出）——
///   范式消灭声明。
/// - 插件激活**非** CoreInitialization 阶段（上游经 IoC bean 驱动）；MoonBit
///   config→registry→plugins→app 为换范式序列，不得暗示上游 plugins 为 registry 后
///   兄弟阶段。
///
/// 不变量（INV）：
/// - INV-B1：启动序列严格偏序 config→registry→plugins→app（后续阶段可读先前阶段产物）。
/// - INV-B2：initializer 按 order 升序执行（CoreInitialization.initializeTo 逐 initializer
///   推进投影）；序列中途失败 → 已 initialize 者按序 destroy 后 rethrow（上游
///   initialize-fail → destroy() → rethrow 同构）。
/// - INV-B3：destroy = 真逆序 LIFO（reverseList 逐 initializer.destroy 投影）。
/// - INV-B4：优先级常量序 CONFIG(2840) < VFS(2850) < IOC(4900) 钉定（CoreConstants L198-221）。
/// - INV-B5：banner = 可选文本投影（CFG_BANNER_ENABLED gate；禁用或未给文本 → None）。
/// - INV-B6：命令分支 = 最小子集（首参逐字 `nop-exec` = NOP_EXEC_COMMAND + 开关配置）。
/// - INV-B7：插件激活经六态机 `run_lifecycle` 驱动；门控不满足落 LOADED（非 FAILED）；
///   回退聚合非空（半停不可信）→ 显式 EPluginFailed。

///|
/// 启动失败（nop.core.initialize-fail → destroy + rethrow 投影面）。
#derive(Eq, Debug)
pub(all) suberror BootError {
  EInitFailed(name~ : String, msg~ : String)
  EPluginFailed(name~ : String, msg~ : String)
  EAssembleFailed(cause~ : @meta.BeanError)
  ECommandFailed(msg~ : String)
}

///|
/// 初始化优先级：INTERNAL（CoreConstants：PRECOMPILE 3000 - 200）。
pub const INITIALIZER_PRIORITY_INTERNAL : Int32 = 2800

///|
/// 初始化优先级：读取配置文件（CoreConstants：INTERNAL + 40；INITIALIZER_PRIORITY_START_CONFIG）。
pub const INITIALIZER_PRIORITY_CONFIG : Int32 = 2840

///|
/// 初始化优先级：延迟 VFS 初始化（CoreConstants：INTERNAL + 50；INITIALIZER_PRIORITY_REGISTER_VFS）。
pub const INITIALIZER_PRIORITY_VFS : Int32 = 2850

///|
/// 初始化优先级：IoC 容器（CoreConstants：ANALYZE 5000 - 100；INITIALIZER_PRIORITY_IOC）。
pub const INITIALIZER_PRIORITY_IOC : Int32 = 4900

///|
/// NOP_EXEC_COMMAND 逐字（上游 ICommandExecutor.java L19）。
pub const NOP_EXEC_COMMAND : String = "nop-exec"

///|
/// 显式配置面（NopBootConfigs.java 投影 + Evidence §3 AppConfig 可行结构）。
#derive(Eq, Debug)
pub(all) struct AppConfig {
  app_name : String
  /// nop.banner.enabled（上游默认 true）
  banner_enabled : Bool
  /// NopBanner classpath 文本 → 显式文本投影（classpath 发现 = 范式消灭）
  banner_text : String?
  /// nop.boot.print-success（上游默认 false）
  print_success : Bool
  /// nop.command.executor.enabled 开关（CFG_CORE_NOP_COMMAND_EXECUTOR_ENABLED 投影）
  command_executor_enabled : Bool
  /// 额外配置键值（bootstrap.yaml → ConfigProvider assignConfigValue 投影）
  config_vars : Map[String, @source.ConfigValue]
}

///|
pub fn AppConfig::make(
  app_name~ : String,
  banner_enabled~ : Bool = true,
  banner_text~ : String? = None,
  print_success~ : Bool = false,
  command_executor_enabled~ : Bool = false,
  config_vars~ : Map[String, @source.ConfigValue] = Map([]),
) -> Self {
  {
    app_name,
    banner_enabled,
    banner_text,
    print_success,
    command_executor_enabled,
    config_vars,
  }
}

///|
/// 显式配置 face：AppConfig → StaticConfigSource（nop-config source 面——boot 键 +
/// config_vars 合并；显式键投影 @Value("${x}") 读法）。
pub fn AppConfig::config_source(self : AppConfig) -> @source.StaticConfigSource {
  let vals : Map[String, @source.ConfigValue] = Map([])
  vals.set(
    "nop.banner.enabled",
    @source.ConfigValue::of(@value.VBool(self.banner_enabled)),
  )
  vals.set(
    "nop.boot.print-success",
    @source.ConfigValue::of(@value.VBool(self.print_success)),
  )
  for key, val in self.config_vars {
    vals.set(key, val)
  }
  @source.StaticConfigSource::new("nop-boot", vals)
}

///|
/// 显式配置 face：AppConfig → ConfigProvider（nop-config dyn 组合面入口）。
pub fn AppConfig::config_provider(self : AppConfig) -> @dyn.ConfigProvider {
  @dyn.ConfigProvider::new(self.config_source())
}

///|
/// 显式 initializer（ICoreInitializer 投影：name/order/initialize/destroy）——
/// ServiceLoader 发现换范式为显式构造列表（范式换形声明）。
#derive(Debug)
pub(all) struct Initializer {
  name : String
  order : Int32
  initialize : () -> Unit raise BootError
  destroy : () -> Unit raise BootError
}

///|
/// ServiceLoader + order() 排序换范式：显式列表按 order 升序稳定排序
/// （SafeOrderedComparator.DEFAULT 投影；平序保插入序，INV-B2）。
pub fn sort_initializers(items : Array[Initializer]) -> Array[Initializer] {
  let tagged : Array[(Int32, Int32, Initializer)] = []
  for i, it in items {
    tagged.push((it.order, i, it))
  }
  tagged.sort_by(fn(a, b) { if a.0 != b.0 { a.0 - b.0 } else { a.1 - b.1 } })
  let out : Array[Initializer] = []
  for t in tagged {
    out.push(t.2)
  }
  out
}

///|
/// 插件激活请求（声明 + 门控输入 + 暂停态注入）——上游插件激活经 IoC bean 驱动的
/// MoonBit 换范式面（六态机 run_lifecycle 驱动，非 CoreInitialization 阶段模型）。
#derive(Debug)
pub(all) struct PluginActivation {
  decl : @defn.PluginDecl
  gate_satisfied : Bool
  pause : @sm.AutoActivationPause
}

///|
/// 显式构造 face：空门控声明（requires 换范式为显式集合——测试/宿主便捷面）。
pub fn PluginActivation::make(name~ : String, gate_satisfied~ : Bool) -> Self {
  {
    decl: {
      name,
      requires: @set.Set::from_array([]),
      if_prop: None,
      activator: None,
    },
    gate_satisfied,
    pause: @sm.AutoActivationPause::new(),
  }
}

///|
/// App 组装 struct（Evidence §3：注入 = 显式构造产物；容器 = 宿主自组无 Spring 面）。
pub struct App {
  config : AppConfig
  registry : @registry.BeanRegistry
  plugin_states : Array[@sm.PluginState]
  initializers : Array[Initializer]
}

///|
pub fn App::config(self : App) -> AppConfig {
  self.config
}

///|
pub fn App::registry(self : App) -> @registry.BeanRegistry {
  self.registry
}

///|
pub fn App::plugin_states(self : App) -> Array[@sm.PluginState] {
  self.plugin_states
}

///|
pub fn App::initializers(self : App) -> Array[Initializer] {
  self.initializers
}

///|
/// 启动阶段投影（MoonBit 换范式序列；非上游 CoreInitialization 阶段模型——上游阶段
/// 为 order() 分级 CONFIG<VFS<IOC<INTERNAL，插件激活经 IoC bean 驱动不占阶段）。
#derive(Eq, Debug)
pub(all) enum BootPhase {
  PhaseConfig
  PhaseRegistry
  PhasePlugins
  PhaseApp
}

///|
/// 已初始化前缀的真逆序 LIFO destroy（INV-B3；上游 destroy reverseList 同构）。
fn destroy_prefix(sorted : Array[Initializer], count : Int32) -> Array[String] {
  let destroyed : Array[String] = []
  let mut i = count - 1
  while i >= 0 {
    let it = sorted[i]
    (it.destroy)() catch {
      _ => ()
    }
    destroyed.push(it.name)
    i -= 1
  }
  destroyed
}

///|
/// 启动序列：config → registry → plugins → app（INV-B1 严格偏序）。
/// - ① config：bootstrap 配置面入 ConfigProvider（loadBootstrapConfig 投影）。
/// - ② registry：IoC 装配主体（INITIALIZER_PRIORITY_IOC 段；BeanRegistry::assemble
///   拓扑序 + 缺依赖/环 fail-loud）；initializers 按 order 升序执行（INV-B2）。
/// - ③ plugins：六态机 run_lifecycle 驱动（换范式声明；回退聚合非空 → EPluginFailed）。
/// - ④ app：App 组装 struct 落定。
pub fn startup_sequence(
  config : AppConfig,
  initializers : Array[Initializer],
  plugin_activations : Array[PluginActivation],
  bean_metas : Array[@meta.BeanMeta],
  build_bean : (@meta.BeanMeta) -> @registry.StaticBean raise @meta.BeanError,
) -> (App, Array[BootPhase]) raise BootError {
  let phases : Array[BootPhase] = []
  // ① config
  let _provider = config.config_provider()
  phases.push(PhaseConfig)
  // ② registry（IoC 装配段）+ 显式 initializer 序列
  let registry = @registry.BeanRegistry::assemble(bean_metas, build_bean) catch {
    err => raise BootError::EAssembleFailed(cause=err)
  }
  let sorted = sort_initializers(initializers)
  for ran, it in sorted {
    errdefer {
      let _ = destroy_prefix(sorted, ran)
    }
    (it.initialize)()
  }
  phases.push(PhaseRegistry)
  // ③ plugins（六态机驱动）
  let scope = @eff.EffectScope::new()
  let states : Array[@sm.PluginState] = []
  for act in plugin_activations {
    let (state, _pause, agg) = @defn.run_lifecycle(
      act.decl,
      act.gate_satisfied,
      scope,
      act.pause,
    )
    states.push(state)
    match agg {
      Some(aggregate) =>
        // 聚合非空（回退段失败残留）→ 显式失败（半停不可信）；空聚合 = 干净全段运行。
        if !aggregate.failures.is_empty() {
          raise BootError::EPluginFailed(
            name=act.decl.name,
            msg="disposal aggregate non-empty",
          )
        }
      None => ()
    }
  }
  phases.push(PhasePlugins)
  // ④ app
  let app = { config, registry, plugin_states: states, initializers: sorted, }
  phases.push(PhaseApp)
  (app, phases)
}

///|
/// banner 文本投影（NopBanner.print gate：CFG_BANNER_ENABLED + 显式文本；INV-B5）。
pub fn banner_text(config : AppConfig) -> String? {
  if config.banner_enabled {
    config.banner_text
  } else {
    None
  }
}

///|
/// 命令分支最小子集（NopApplication.run command branch 投影；INV-B6）。
pub fn should_exec_command(args : Array[String], config : AppConfig) -> Bool {
  config.command_executor_enabled &&
  args.length() > 0 &&
  args[0] == NOP_EXEC_COMMAND
}

///|
/// nop.app.run-success:usedTime={} 文本投影（NopApplication.run 尾段逐字前缀）。
pub fn run_success_line(used_ms : Int32) -> String {
  "nop.app.run-success:usedTime=" + used_ms.to_string()
}
