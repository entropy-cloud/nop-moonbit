/// app 包测试：启动序列偏序（INV-B1）、initializer 排序/常量序（INV-B2/B4）、
/// 失败 → 已初始化前缀逆序 destroy（INV-B3）、配置 face、banner gate（INV-B5）、
/// 命令分支最小子集（INV-B6）、插件激活落定（INV-B7）、装配失败面。
/// 黑盒测试面：@app 限定。

///|
#derive(Eq, Debug)
enum SeqOutcome {
  Landed(Array[@app.BootPhase])
  Failed(@app.BootError)
}

///|
/// 测试 bean（显式 BeanOps 元对象面——零反射换范式直证）。
struct DemoBean {
  meta : @meta.BeanMeta
}

///|
impl @meta.BeanOps for DemoBean with fn get_prop(self : DemoBean, prop : String) -> @meta.PropValue raise @meta.BeanError {
  raise @meta.BeanError::UnknownProp(bean=self.meta.name, name=prop)
}

///|
impl @meta.BeanOps for DemoBean with fn set_prop(
  self : DemoBean,
  prop : String,
  _value : @meta.PropValue,
) -> Unit raise @meta.BeanError {
  raise @meta.BeanError::UnknownProp(bean=self.meta.name, name=prop)
}

///|
impl @meta.BeanOps for DemoBean with fn prop_meta(_self : DemoBean) -> Array[
  @meta.PropMeta,
] {
  []
}

///|
fn fail_boot(name : String, msg : String) -> Unit raise @app.BootError {
  raise @app.BootError::EInitFailed(name~, msg~)
}

///|
fn demo_build(
  meta : @meta.BeanMeta,
) -> @registry.StaticBean raise @meta.BeanError {
  if meta.name == "" {
    raise @meta.BeanError::UnknownBean(name=meta.name)
  }
  @registry.static_bean(DemoBean::{ meta, }, meta)
}

///|
fn try_sequence(
  config : @app.AppConfig,
  initializers : Array[@app.Initializer],
  plugins : Array[@app.PluginActivation],
  metas : Array[@meta.BeanMeta],
) -> SeqOutcome {
  let pair = @app.startup_sequence(
    config, initializers, plugins, metas, demo_build,
  ) catch {
    err => return Failed(err)
  }
  let (_, phases) = pair
  Landed(phases)
}

///|
fn mk_init(
  name : String,
  order : Int32,
  trail : Array[String],
  fail_at : String?,
) -> @app.Initializer {
  {
    name,
    order,
    initialize: () => {
      trail.push("init:" + name)
      if fail_at is Some(n) && n == name {
        fail_boot(name, "boom")
      }
    },
    destroy: () => trail.push("destroy:" + name),
  }
}

///|
fn mk_plugin(name : String, gate : Bool) -> @app.PluginActivation {
  @app.PluginActivation::make(name~, gate_satisfied=gate)
}

///|
fn empty_meta(name : String) -> @meta.BeanMeta {
  @meta.BeanMeta::make(name~, type_tag="demo", deps=[], scope=@meta.Singleton)
}

///|
test "INV-B1/B2 startup_sequence: config→registry→plugins→app 偏序 + initializer 升序执行" {
  let trail : Array[String] = []
  let config = @app.AppConfig::make(app_name="demo")
  let inits = [
    mk_init("ioc", @app.INITIALIZER_PRIORITY_IOC, trail, None),
    mk_init("config", @app.INITIALIZER_PRIORITY_CONFIG, trail, None),
    mk_init("vfs", @app.INITIALIZER_PRIORITY_VFS, trail, None),
  ]
  match
    try_sequence(config, inits, [mk_plugin("p1", true)], [empty_meta("b1")]) {
    Landed(phases) => {
      assert_eq(phases, [
        @app.PhaseConfig,
        @app.PhaseRegistry,
        @app.PhasePlugins,
        @app.PhaseApp,
      ])
      // initializer 升序执行（CONFIG 2840 < VFS 2850 < IOC 4900）
      assert_eq(trail, ["init:config", "init:vfs", "init:ioc"])
    }
    Failed(_) => assert_true(false)
  }
}

///|
test "INV-B4 优先级常量序钉定：CONFIG < VFS < IOC（CoreConstants L198-221）" {
  assert_true(@app.INITIALIZER_PRIORITY_CONFIG < @app.INITIALIZER_PRIORITY_VFS)
  assert_true(@app.INITIALIZER_PRIORITY_VFS < @app.INITIALIZER_PRIORITY_IOC)
  assert_eq(@app.INITIALIZER_PRIORITY_INTERNAL, 2800)
  assert_eq(@app.INITIALIZER_PRIORITY_CONFIG, 2840)
  assert_eq(@app.INITIALIZER_PRIORITY_VFS, 2850)
  assert_eq(@app.INITIALIZER_PRIORITY_IOC, 4900)
}

///|
test "INV-B2 sort_initializers：order 升序 + 平序保插入序（稳定排序投影）" {
  let trail : Array[String] = []
  let a = mk_init("a", 100, trail, None)
  let b = mk_init("b", 100, trail, None)
  let c = mk_init("c", 50, trail, None)
  let sorted = @app.sort_initializers([a, b, c])
  assert_eq([sorted[0].name, sorted[1].name, sorted[2].name], ["c", "a", "b"])
}

///|
test "INV-B3 序列中途 initializer 失败 → 已完成前缀真逆序 destroy + rethrow" {
  let trail : Array[String] = []
  let config = @app.AppConfig::make(app_name="demo")
  let inits = [
    mk_init("ioc", @app.INITIALIZER_PRIORITY_IOC, trail, None),
    mk_init("config", @app.INITIALIZER_PRIORITY_CONFIG, trail, None),
    mk_init("vfs", @app.INITIALIZER_PRIORITY_VFS, trail, Some("vfs")),
  ]
  match try_sequence(config, inits, [], []) {
    Failed(err) => {
      assert_eq(err, @app.BootError::EInitFailed(name="vfs", msg="boom"))
      // init 序 config,vfs（vfs 半途失败未完成）；destroy 仅已完成的 config
      // （上游 initializationLevel 成功后才推进——失败者不 destroy，同构）
      assert_eq(trail, ["init:config", "init:vfs", "destroy:config"])
    }
    Landed(_) => assert_true(false)
  }
}

///|
test "INV-B7 插件段运行：gate 满足走全段终 UNLOADED + 聚合空不失败；不满足 no-op 落 LOADED" {
  let config = @app.AppConfig::make(app_name="demo")
  let (app, _) = @app.startup_sequence(
    config,
    [],
    [mk_plugin("p-on", true), mk_plugin("p-off", false)],
    [],
    demo_build,
  )
  // run_lifecycle = 完整生命周期段：gate=true → activate→deactivate→unload 终 UNLOADED
  // （聚合空 = 干净回退）；gate=false → 门控 no-op 终 LOADED（非 FAILED）。
  assert_eq(app.plugin_states(), [@sm.Unloaded, @sm.Loaded])
}

///|
test "INV-B7b 门控不满足插件不落 FAILED（no-op false 投影）" {
  let config = @app.AppConfig::make(app_name="demo")
  // 聚合非空 → EPluginFailed（半停不可信）在 app.mbt 聚合判定；此处钉 no-op 路径恒成功。
  let (app, _) = @app.startup_sequence(
    config,
    [],
    [mk_plugin("p-off", false), mk_plugin("p-on", true)],
    [],
    demo_build,
  )
  assert_eq(app.plugin_states(), [@sm.Loaded, @sm.Unloaded])
}

///|
test "INV-B5 banner gate：启用 + 文本 → 投影；禁用/缺文本 → None" {
  let with_banner = @app.AppConfig::make(
    app_name="demo",
    banner_text=Some("NOP CORE"),
  )
  assert_eq(@app.banner_text(with_banner), Some("NOP CORE"))
  let disabled = @app.AppConfig::make(
    app_name="demo",
    banner_enabled=false,
    banner_text=Some("NOP CORE"),
  )
  assert_eq(@app.banner_text(disabled), None)
  let no_text = @app.AppConfig::make(app_name="demo")
  assert_eq(@app.banner_text(no_text), None)
}

///|
test "显式配置 face：boot 键 + config_vars 入 StaticConfigSource/ConfigProvider" {
  let config = @app.AppConfig::make(app_name="demo", config_vars={
    "demo.url": @source.ConfigValue::of(@value.VStr("jdbc:demo")),
  })
  let vals = @source.ConfigSource::get_config_values(config.config_source())
  assert_eq(vals["nop.banner.enabled"].value, @value.VBool(true))
  assert_eq(vals["nop.boot.print-success"].value, @value.VBool(false))
  assert_eq(vals["demo.url"].value, @value.VStr("jdbc:demo"))
  let provider = config.config_provider()
  let snapshot = provider.source.get_config_values()
  assert_eq(snapshot["demo.url"].value, @value.VStr("jdbc:demo"))
}

///|
test "INV-B6 命令分支最小子集：nop-exec 逐字 + 开关" {
  let enabled = @app.AppConfig::make(
    app_name="demo",
    command_executor_enabled=true,
  )
  let disabled = @app.AppConfig::make(app_name="demo")
  assert_eq(@app.NOP_EXEC_COMMAND, "nop-exec")
  assert_true(@app.should_exec_command(["nop-exec", "cmd.x"], enabled))
  assert_false(@app.should_exec_command(["nop-exec", "cmd.x"], disabled))
  assert_false(@app.should_exec_command([], enabled))
  assert_false(@app.should_exec_command(["other"], enabled))
}

///|
test "run_success_line：nop.app.run-success:usedTime= 投影" {
  assert_eq(@app.run_success_line(1234), "nop.app.run-success:usedTime=1234")
}

///|
test "装配失败面：缺依赖 → EAssembleFailed(cause)" {
  let config = @app.AppConfig::make(app_name="demo")
  let metas = [
    @meta.BeanMeta::make(
      name="consumer",
      type_tag="demo",
      deps=["ghost"],
      scope=@meta.Singleton,
    ),
  ]
  match try_sequence(config, [], [], metas) {
    Failed(err) =>
      match err {
        @app.BootError::EAssembleFailed(cause~) =>
          assert_eq(
            cause,
            @meta.BeanError::MissingDependency(bean="consumer", dep="ghost"),
          )
        _ => assert_true(false)
      }
    Landed(_) => assert_true(false)
  }
}
