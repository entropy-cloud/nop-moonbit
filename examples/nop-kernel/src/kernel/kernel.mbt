/// nop-kernel-example/kernel — 内核竖切片（M5-WI25）：驱动 nop-boot 自身
/// `startup_sequence`（不另造平行 boot）——config → registry → plugins → app
/// 单一样例内可运行可断言的全链。
///
/// 组装叙事：
/// ① config：serialization 冒烟（JSON 文本 → Value → 逐字段抽取）产出
///    AppConfig.config_vars（nop-config ConfigValue 域）；AppConfig 经
///    nop-config source 面组 composite（先 profile 源（%prod. 前缀键解析），
///    后 boot 自身 StaticConfigSource——先列者胜）。
/// ② registry：静态 BeanMeta 集（userService 无依赖 + orderService 依赖
///    userService）经 nop-ioc BeanRegistry::assemble 拓扑装配；显式
///    initializer 列表按优先级常量序 CONFIG(2840) < VFS(2850) < IOC(4900)
///    执行（排序由 nop-boot sort_initializers 承担）。
/// ③ plugins：两个 PluginActivation——greeter 门控满足（全生命周期，终态
///    UNLOADED）、auditor 门控不满足（no-op 停留 LOADED）。
/// ④ app：App 组装 struct 落定（phases 严格偏序 [Config, Registry, Plugins,
///    App] = app-ready 断言面）。
///
/// 换范式声明（沿 nop-boot 钉值）：ServiceLoader 发现 → 显式 initializer
/// 列表；注解扫描/类路径发现 → 显式 BeanMeta 构造；插件激活经六态机
/// run_lifecycle 驱动，非上游 CoreInitialization 阶段模型。

///|
/// JSON 冒烟文本（serialization 值域 → config_vars 的喂入源）。
pub fn demo_json_text() -> String {
  "{\"app.greeting\":\"hello-kernel\",\"app.retries\":3}"
}

///|
/// 显式配置面：JSON 冒烟值域 + banner 文本 → AppConfig（nop-boot 显式 face）。
pub fn build_app_config() -> @app.AppConfig raise {
  let config_vars = @smokes.json_config_values(demo_json_text())
  @app.AppConfig::make(
    app_name="nop-kernel-example",
    banner_text=Some("nop-kernel-example ready"),
    config_vars~,
  )
}

///|
/// nop-config source 面：composite（先 profile 源、后 boot 静态源——先列者胜）。
/// profile 源承载 %prod. 前缀键（ProfileConfigSource 解析后键名剥前缀）。
pub fn build_composite_source(
  config : @app.AppConfig,
) -> @source.CompositeConfigSource {
  let profile_vals : Map[String, @source.ConfigValue] = Map([])
  profile_vals.set(
    "%prod.kernel.mode",
    @source.ConfigValue::of(@value.VStr("fast")),
  )
  let profiled = @source.ProfileConfigSource::new(
    ["prod"],
    @source.StaticConfigSource::new("profile-props", profile_vals),
  )
  @source.CompositeConfigSource::new([profiled, config.config_source()])
}

///|
/// 显式 initializer 集（优先级常量序 CONFIG < VFS < IOC；执行序由
/// nop-boot sort_initializers 按 order 升序稳定排序承担）。ran 为执行/
/// 逆序 destroy 观测 log（序列可观测面）。
pub fn build_initializers(ran : Array[String]) -> Array[@app.Initializer] {
  [
    @app.Initializer::{
      name: "ioc",
      order: @app.INITIALIZER_PRIORITY_IOC,
      initialize: fn() { ran.push("ioc") },
      destroy: fn() { ran.push("~ioc") },
    },
    @app.Initializer::{
      name: "config-loader",
      order: @app.INITIALIZER_PRIORITY_CONFIG,
      initialize: fn() { ran.push("config-loader") },
      destroy: fn() { ran.push("~config-loader") },
    },
    @app.Initializer::{
      name: "vfs",
      order: @app.INITIALIZER_PRIORITY_VFS,
      initialize: fn() { ran.push("vfs") },
      destroy: fn() { ran.push("~vfs") },
    },
  ]
}

///|
/// 插件激活集：greeter 门控满足（全生命周期）、auditor 门控不满足（no-op LOADED）。
pub fn build_plugin_activations() -> Array[@app.PluginActivation] {
  [
    @app.PluginActivation::make(name="greeter", gate_satisfied=true),
    @app.PluginActivation::make(name="auditor", gate_satisfied=false),
  ]
}

///|
/// 静态 BeanMeta 集（userService 无依赖；orderService 依赖 userService——
/// assemble 拓扑序消费面）。
pub fn build_bean_metas() -> Array[@meta.BeanMeta] {
  [
    @meta.BeanMeta::make(
      name="userService",
      type_tag="userService",
      deps=[],
      scope=@meta.Singleton,
    ),
    @meta.BeanMeta::make(
      name="orderService",
      type_tag="orderService",
      deps=["userService"],
      scope=@meta.Singleton,
    ),
  ]
}

///|
/// 显式构造（注解扫描 = 范式消灭声明）：type_tag → BeanOps 样例 bean
/// （nop-ioc meta 自带 UserService/OrderService 手写兜底）。
fn build_bean(
  meta : @meta.BeanMeta,
) -> @registry.StaticBean raise @meta.BeanError {
  match meta.type_tag {
    "userService" =>
      @registry.static_bean(
        @meta.UserService::{ name: "demo", retries: 3, },
        meta,
      )
    "orderService" =>
      @registry.static_bean(@meta.OrderService::{ owner: "demo", }, meta)
    tag => raise @meta.BeanError::NoCandidate(type_tag=tag)
  }
}

///|
/// 竖切片全链：返回（App, BootPhase 序, initializer 执行 log）。
/// BootPhase 序 = [PhaseConfig, PhaseRegistry, PhasePlugins, PhaseApp]
/// 严格偏序（INV-B1）即 app-ready 断言面。
pub fn boot_demo() -> (@app.App, Array[@app.BootPhase], Array[String]) raise @app.BootError {
  let ran : Array[String] = []
  let config = build_app_config() catch {
    err =>
      // JSON 冒烟失败 → 启动序列 init-fail 投影（上游 initialize-fail rethrow 同构）
      raise @app.BootError::EInitFailed(
        name="config-loader",
        msg=err.to_string(),
      )
  }
  let (app, phases) = @app.startup_sequence(
    config,
    build_initializers(ran),
    build_plugin_activations(),
    build_bean_metas(),
    build_bean,
  )
  (app, phases, ran)
}
