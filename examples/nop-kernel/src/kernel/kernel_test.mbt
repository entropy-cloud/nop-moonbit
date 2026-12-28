///|
/// 端到端：启动序列严格偏序 [Config, Registry, Plugins, App]（app-ready 断言）。
test "startup_sequence 严格偏序 + app-ready" {
  let (app, phases, _ran) = @kernel.boot_demo()
  assert_eq(phases, [
    @app.PhaseConfig,
    @app.PhaseRegistry,
    @app.PhasePlugins,
    @app.PhaseApp,
  ])
  assert_eq(phases[phases.length() - 1], @app.PhaseApp)
  assert_eq(app.config().app_name, "nop-kernel-example")
}

///|
/// 序列可观测：initializer 按优先级常量序执行（CONFIG 2840 < VFS 2850 < IOC 4900），
/// 声明序 ioc 在前也被排序纠正。
test "initializer 执行序 = 优先级升序" {
  let (_app, _phases, ran) = @kernel.boot_demo()
  assert_eq(ran, ["config-loader", "vfs", "ioc"])
}

///|
/// bean 查找：assemble 拓扑装配后按名 lookup + 属性读回 + 未知 bean 失败路径
/// （UnknownBean 显式冒出）。
test "bean lookup + 未知 bean 失败路径" {
  let (app, _phases, _ran) = @kernel.boot_demo()
  let order = app.registry().get("orderService")
  assert_eq(order.type_tag(), "orderService")
  assert_eq(order.scope(), @meta.Singleton)
  assert_eq(
    order.get_prop("owner") catch {
      _ => @meta.PropValue::S("unreadable")
    },
    @meta.PropValue::S("demo"),
  )
  let user = app.registry().get("userService")
  assert_eq(
    user.get_prop("retries") catch {
      _ => @meta.PropValue::I(0)
    },
    @meta.PropValue::I(3),
  )
  // 失败路径：未知 bean 显式报错（非 null 面）
  let mut err_name = ""
  let lookup : () -> Unit raise @meta.BeanError = () => {
    ignore(app.registry().get("no-such-bean"))
  }
  lookup() catch {
    UnknownBean(name~) => err_name = name
    _ => ()
  }
  assert_eq(err_name, "no-such-bean")
}

///|
/// 插件终态：门控满足 → 六态机全生命周期（终 UNLOADED）；门控不满足 →
/// no-op 停留 LOADED。
test "plugin 终态两向" {
  let (app, _phases, _ran) = @kernel.boot_demo()
  assert_eq(app.plugin_states(), [@plugin.Unloaded, @plugin.Loaded])
}

///|
/// 配置链：composite（先列者胜）读 profile 解析键 + boot 静态键 + JSON 冒烟
/// 喂入的 config_vars。
test "composite/profile/config_vars 配置链" {
  let config = @kernel.build_app_config()
  let composite = @kernel.build_composite_source(config)
  // profile 解析键（%prod.kernel.mode → kernel.mode，profile=prod 命中）
  assert_eq(
    composite.get_config_var("kernel.mode"),
    Some(@source.ConfigValue::of(@value.VStr("fast"))),
  )
  // boot 静态键（AppConfig::config_source 注入面）
  assert_eq(
    composite.get_config_var("nop.banner.enabled"),
    Some(@source.ConfigValue::of(@value.VBool(true))),
  )
  // JSON 冒烟喂入的 config_vars
  assert_eq(
    config.config_vars.get("app.greeting"),
    Some(@source.ConfigValue::of(@value.VStr("hello-kernel"))),
  )
  assert_eq(
    config.config_vars.get("app.retries"),
    Some(@source.ConfigValue::of(@value.VInt(3L))),
  )
}

///|
/// banner gate：banner_enabled 缺省 true + 显式文本 → 投影文本。
test "banner gate 投影" {
  let config = @kernel.build_app_config()
  assert_eq(@app.banner_text(config), Some("nop-kernel-example ready"))
}

///|
/// serialization 冒烟直断言：JSON → Value → 字段抽取。
test "serialization 冒烟" {
  let vals = @smokes.json_config_values(@kernel.demo_json_text())
  assert_eq(
    vals.get("app.greeting"),
    Some(@source.ConfigValue::of(@value.VStr("hello-kernel"))),
  )
  assert_eq(
    vals.get("app.retries"),
    Some(@source.ConfigValue::of(@value.VInt(3L))),
  )
}

///|
/// xdefs 冒烟直断言：parse + compile + validate（合法 0 违例 / 非法 1 违例，
/// 点分路径）。
test "xdefs 冒烟" {
  let (ok_errors, bad_errors, first_path) = @smokes.xdef_smoke()
  assert_eq(ok_errors, 0)
  assert_eq(bad_errors, 1)
  assert_eq(first_path, "order.amount")
}
