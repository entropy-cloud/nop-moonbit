/// assembly 包测试：装配序列契约（INV-A1/A2）、boot-fail 签名（INV-A3）、
/// bean 装配序（INV-A4）、模块扫描（INV-A5）、关闭语义（INV-A6）、
/// ServiceContext 全链传播（INV-A7）、§4.4 第 2 层服务面键（INV-A8）、
/// 插件边界 fail-closed（INV-A9）。黑盒测试面：@assembly/@app/@biz/@source/@sm 限定。

///|
fn ok_step(
  name~ : String,
  order~ : Int32,
  trail : Array[String],
) -> @assembly.CoreStep {
  @assembly.CoreStep::new(
    name~,
    order~,
    initialize=fn() { trail.push("init:" + name) },
    destroy=fn() { trail.push("destroy:" + name) },
  )
}

///|
/// register 结果字符串化（catch 臂类型对齐辅助）。
fn reg_result(
  provider : @assembly.CtxProvider,
  ctx : @biz.ServiceContext?,
) -> String {
  provider.register(ctx) catch {
    _ => return "already"
  }
  "ok"
}

///|
/// instance 结果字符串化（ENotInitialized 面观察辅助）。
fn instance_user(provider : @assembly.CtxProvider) -> String {
  let ctx = provider.instance() catch { _ => return "not-initialized" }
  ctx.user
}

///|
test "INV-A1 优先级阶梯钉定：CONFIG < VFS < IOC < POST_PROCESS（CoreConstants L198-221）" {
  assert_eq(@assembly.priority_ladder(), [
    ("config", 2840),
    ("vfs", 2850),
    ("component", 2900),
    ("ioc", 4900),
    ("post-process", 5100),
  ])
  assert_true(@app.INITIALIZER_PRIORITY_CONFIG < @app.INITIALIZER_PRIORITY_VFS)
  assert_true(@app.INITIALIZER_PRIORITY_VFS < @app.INITIALIZER_PRIORITY_IOC)
  assert_true(
    @app.INITIALIZER_PRIORITY_IOC < @assembly.INITIALIZER_PRIORITY_POST_PROCESS,
  )
  // IOC = ANALYZE(5000) − 100；POST_PROCESS = ANALYZE + 100（CoreConstants 逐式）
  assert_eq(@app.INITIALIZER_PRIORITY_IOC, 5000 - 100)
  assert_eq(@assembly.INITIALIZER_PRIORITY_POST_PROCESS, 5000 + 100)
}

///|
test "INV-A2 initializeTo 投影：order 升序推进 + from_level 跳过 + max_level 显式 skip" {
  let trail : Array[String] = []
  let run = @assembly.initialize_sequence(
    [
      // 乱序输入 + 平序（两条 ioc 段）——稳定排序保插入序
      ok_step(name="ioc-b", order=4900, trail),
      ok_step(name="vfs", order=2850, trail),
      ok_step(name="config", order=2840, trail),
      ok_step(name="ioc-a", order=4900, trail),
      ok_step(name="post", order=5100, trail),
    ],
    from_level=0,
    max_level=4900,
  )
  // fromLevel 循环前一次性捕获（:100 `int fromLevel = initializationLevel`），比较恒用
  // 固定初值——同 order=4900 的 ioc-b 与 ioc-a **都**运行（复审轮-1 P1 修正：此前误读为
  // 逐 initializer 推进 level 而跳过同序第二条）。
  assert_eq(run.ran(), ["config", "vfs", "ioc-b", "ioc-a"])
  assert_eq(run.skipped_high_level(), ["post"])
  assert_eq(run.skipped_below(), [])
  assert_eq(trail, ["init:config", "init:vfs", "init:ioc-b", "init:ioc-a"])
  assert_true(run.log().contains("nop.core.run-initializer:class=config"))
  assert_true(
    run.log().contains("nop.core.skip-initializer-for-high-level:class=post"),
  )
  assert_true(run.log().contains("nop.core.end-initialize"))
  // from_level 以下（已初始化层）跳过
  let trail2 : Array[String] = []
  let run2 = @assembly.initialize_sequence(
    [
      ok_step(name="config", order=2840, trail2),
      ok_step(name="vfs", order=2850, trail2),
    ],
    from_level=2840,
  )
  assert_eq(run2.ran(), ["vfs"])
  assert_eq(run2.skipped_below(), ["config"])
}

///|

///|
/// 初始化结果包装（失败面观察辅助）。
#derive(Eq, Debug)
enum InitOutcome {
  Landed
  Failed(@app.BootError)
}

///|
fn try_initialize(
  steps : Array[@assembly.CoreStep],
  sink : Array[String],
) -> InitOutcome {
  let run = @assembly.initialize_sequence(
    steps,
    from_level=0,
    max_level=4900,
    log_sink=Some(sink),
  ) catch {
    err => return Failed(err)
  }
  let _ = run
  Landed
}

///|
test "INV-A3 boot-fail 签名：initialize-fail 记录 + 前缀逆序 destroy + 重抛" {
  let trail : Array[String] = []
  let fail = @assembly.CoreStep::new(
    name="ioc",
    order=4900,
    initialize=fn() raise @app.BootError {
      raise @app.BootError::EInitFailed(name="ioc", msg="assemble-fail")
    },
    destroy=fn() { trail.push("destroy:ioc") },
  )
  // log_sink 承载失败路径投影日志（重抛后仍可观察——上游 LOG.error 面）
  let sink : Array[String] = []
  let outcome = try_initialize(
    [
      ok_step(name="config", order=2840, trail),
      ok_step(name="vfs", order=2850, trail),
      fail,
    ],
    sink,
  )
  // 重抛 + 已运行前缀（config、vfs）真逆序 destroy；失败者自身不 destroy
  assert_eq(
    outcome,
    Failed(@app.BootError::EInitFailed(name="ioc", msg="assemble-fail")),
  )
  assert_eq(trail, ["init:config", "init:vfs", "destroy:vfs", "destroy:config"])
  assert_eq(sink, [
    "nop.core.run-initializer:class=config", "nop.core.run-initializer:class=vfs",
    "nop.core.run-initializer:class=ioc", "nop.core.initialize-fail", "nop.core.destroy-initializer:class=vfs",
    "nop.core.destroy-initializer:class=config",
  ])
}

///|
test "INV-A3 IoC 步失败 → parent-container 恢复 → 重抛；destroy 先 stop 后切 parent" {
  let restored : Array[String] = []
  let outcome = try {
    @assembly.run_ioc_step(
      fn() raise @app.BootError {
        raise @app.BootError::ECommandFailed(msg="start-fail")
      },
      fn() { restored.push("parent-restored") },
    )
    "no-restore"
  } catch {
    _ => "rethrown"
  }
  assert_eq(outcome, "rethrown")
  assert_eq(restored, ["parent-restored"])
  // 成功路径不恢复
  let restored2 : Array[String] = []
  @assembly.run_ioc_step(fn() { () }, fn() { restored2.push("wrong") }) catch {
    _ => ()
  }
  assert_eq(restored2, [])
  let order = @assembly.destroy_ioc_step(fn() { restored.push("stopped") }, fn() {
    restored.push("switched")
  })
  assert_eq(order, ["stop", "switch-parent"])
  assert_eq(restored, ["parent-restored", "stopped", "switched"])
}

///|
test "INV-A4 bean 装配序：merged 命中单源；否则 auto-config→module→main→csv 逐序" {
  // merged-beans 存在即单源（loadMergedFile true → loadBeansFile 不执行）
  assert_eq(
    @assembly.bean_load_sequence(
      @assembly.BeanLoadConfig::new(merged_enabled=true, merged_exists=true),
      auto_config_files=["auto/a.beans"],
      enabled_modules=["nop.dao"],
      main_files=["app.beans"],
    ),
    ["/nop/main/beans/merged-app.beans.xml"],
  )
  // 无 merged：auto-config → 各 module _app.beans → main → csv（stripedSplit 空段丢弃）
  let seq = @assembly.bean_load_sequence(
    @assembly.BeanLoadConfig::new(
      merged_enabled=true,
      merged_exists=false,
      app_beans_files_csv=Some("extra/x.beans,extra/y.beans,"),
    ),
    auto_config_files=["auto/a.beans", "auto/b.beans"],
    enabled_modules=["nop.dao", "nop.biz"],
    main_files=["app.beans"],
  )
  assert_eq(seq, [
    "auto/a.beans", "auto/b.beans", "nop.dao/_app.beans", "nop.biz/_app.beans", "main/app.beans",
    "extra/x.beans", "extra/y.beans",
  ])
  // 开关关闭段消失（CFG = false 分支）
  let seq2 = @assembly.bean_load_sequence(
    @assembly.BeanLoadConfig::new(
      auto_config_enabled=false,
      app_beans_file_enabled=false,
    ),
  )
  assert_eq(seq2, [])
}

///|
test "INV-A5 模块扫描：disabled 跳过 + enabled allow-list + TreeMap 字典序" {
  let files = ["/nop/dao/_module", "/nop/biz/_module", "/nop/auth/_module"]
  // 无过滤：TreeMap 字典序
  assert_eq(@assembly.module_scan(module_files=files), [
    "nop.auth", "nop.biz", "nop.dao",
  ])
  // disabled 命中跳过（nop.core.ignore-disabled-module 面）
  assert_eq(
    @assembly.module_scan(module_files=files, disabled_names=Some(["nop.biz"])),
    ["nop.auth", "nop.dao"],
  )
  // enabled 非空 allow-list：白名单外跳过
  assert_eq(
    @assembly.module_scan(
      module_files=files,
      enabled_names=Some(["nop.dao", "nop.biz"]),
    ),
    ["nop.biz", "nop.dao"],
  )
  // enabled 空数组 = 配置为空集：无过滤（上游 `!enabledModuleNames.isEmpty()` 分支，
  // 空集 = allow-all；CFG null 分支仅 None 承载）
  assert_eq(@assembly.module_scan(module_files=files, enabled_names=Some([])), [
    "nop.auth", "nop.biz", "nop.dao",
  ])
  // moduleId 派生 + ModuleModel 缺省 version=1.0
  assert_eq(@assembly.module_id_from_name("nop.dao"), "nop/dao")
  assert_eq(@assembly.load_module_model("nop.dao"), {
    module_id: "nop/dao",
    version: "1.0",
  })
  assert_eq(
    @assembly.load_module_model("nop.dao", config_version=Some("2.5")),
    { module_id: "nop/dao", version: "2.5", },
  )
}

///|
test "INV-A6 关闭语义：真逆序 destroy + destroy-fail 记 log 不中断 + cleanups 守护 + destroy 收尾" {
  let trail : Array[String] = []
  let boom = @assembly.CoreStep::new(
    name="vfs",
    order=2850,
    initialize=fn() { () },
    destroy=fn() raise @app.BootError {
      trail.push("destroy:vfs")
      raise @app.BootError::ECommandFailed(msg="destroy-fail")
    },
  )
  let log = @assembly.destroy_sequence(
    [
      ok_step(name="config", order=2840, trail),
      boom,
      ok_step(name="ioc", order=4900, trail),
    ],
    initialization_level=4900,
    cleanups=[
      fn() { trail.push("cleanup:a") },
      fn() raise @app.BootError {
        raise @app.BootError::ECommandFailed(msg="cleanup-fail")
      },
    ],
  )
  assert_eq(trail, ["destroy:ioc", "destroy:vfs", "destroy:config", "cleanup:a"])
  // destroy-fail 不中断后续（config 仍 destroy）+ 记 log + cleanup-fail 记 log + 收尾行
  assert_true(log.contains("nop.core.destroy-initializer-fail:class=vfs"))
  assert_true(log.contains("nop.core.run-cleanup-fail"))
  assert_eq(log[log.length() - 1], "nop.core.destroy")
  // initialization_level 以下未初始化者跳过（order > level continue 分支）
  let trail2 : Array[String] = []
  let log2 = @assembly.destroy_sequence(
    [
      ok_step(name="config", order=2840, trail2),
      ok_step(name="ioc", order=4900, trail2),
    ],
    initialization_level=2840,
  )
  assert_eq(trail2, ["destroy:config"])
  assert_eq(log2.length(), 2)
}

///|
test "INV-A6b ShutdownHook 投影：disposables 优先级升序运行 + destroyed-once" {
  let runner = @assembly.ShutdownRunner::new()
  let trail : Array[String] = []
  runner.add_disposable(10, fn() { trail.push("d10") })
  runner.add_disposable(5, fn() { trail.push("d5") })
  runner.add_disposable(1, fn() { trail.push("d1") })
  assert_eq(runner.run(), 3)
  // AtomicBoolean destroyed-once：第二次 run 零效果
  assert_eq(runner.run(), 0)
  assert_eq(trail, ["d1", "d5", "d10"])
}

///|
test "INV-A7 ContextProvider 两段式注册 fail-closed + attrs + tenant 作用域" {
  let provider = @assembly.CtxProvider::new()
  // 默认已注册（BaseContextProvider 同构，context 为空默认面）；
  // 重复注册非 null → EAlreadyInitialized（默认 provider 不被替换）
  assert_eq(
    reg_result(provider, Some(@biz.ServiceContext::new(user="alice"))),
    "already",
  )
  assert_eq(instance_user(provider), "")
  // 两段式替换：先注销再注册
  assert_eq(reg_result(provider, None), "ok")
  assert_eq(instance_user(provider), "not-initialized")
  assert_eq(
    reg_result(
      provider,
      Some(@biz.ServiceContext::new(user="bob", tenant="t1")),
    ),
    "ok",
  )
  assert_eq(instance_user(provider), "bob")
  // setContextAttr（getOrCreateContext）+ getContextAttr
  provider.set_context_attr("trace", @value.VStr("t-1")) catch {
    _ => ()
  }
  assert_eq(provider.get_context_attr("trace"), Some(@value.VStr("t-1")))
  assert_eq(provider.get_context_attr("missing"), None)
  // runWithTenantId / runWithoutTenantId：作用域生效 + 恢复原值
  let seen : Array[String] = []
  provider.run_with_tenant_id("t2", fn() {
    seen.push(provider.current().unwrap().tenant)
  })
  assert_eq(seen, ["t2"])
  assert_eq(provider.current().unwrap().tenant, "t1")
  provider.run_without_tenant_id(fn() {
    seen.push(provider.current().unwrap().tenant)
  })
  assert_eq(seen, ["t2", ""])
  assert_eq(provider.current().unwrap().tenant, "t1")
}

///|
test "INV-A7b ServiceContext 全链传播：handler 经 txn 装饰器见 user/tenant/depth/attrs" {
  let seen : Array[(String, String, Int32)] = []
  let handler : (@value.Value, @biz.ServiceContext) -> @value.Value raise @biz.BizError = fn(
    _data,
    ctx,
  ) {
    seen.push((ctx.user, ctx.tenant, ctx.txn_depth))
    @value.VStr("ok")
  }
  let decorated = @biz.apply_decorators(handler, [
    // 大 order 先包（更内层）；txn 装饰器最小 order = 最外层（INV-B4 同构）
    @biz.BizDecorator::{ order: 200, wrap: fn(inner) { inner }, },
    @assembly.txn_decorator(100),
  ])
  let ctx = @biz.ServiceContext::new(user="alice", tenant="t1")
  ctx.attrs.set("trace", @value.VStr("t-9"))
  let out = decorated(@value.VStr("req"), ctx) catch { _ => @value.VStr("err") }
  assert_eq(out, @value.VStr("ok"))
  // handler 内可见：user/tenant 全链透传 + txn 深度 +1（TransactionActionDecorator :41-45）
  assert_eq(seen, [("alice", "t1", 1)])
  // 外层调用方 context 深度不变（装饰器不改调用方 context 同构）
  assert_eq(ctx.txn_depth, 0)
}

///|
test "INV-A8 §4.4 第 2 层服务面键：默认放行 / 覆盖合法 / Boolean 非法值 boot 期拒绝" {
  // 默认：resolve 无值 → 无拒绝（默认生效）
  assert_eq(
    @assembly.service_plane_boot_rejections(fn(_k) { None }).length(),
    0,
  )
  // 覆盖：合法值放行
  assert_eq(
    @assembly.service_plane_boot_rejections(fn(k) {
      if k == "nop.orm.init-database-schema" {
        Some("true")
      } else {
        None
      }
    }).length(),
    0,
  )
  // 非法值：Boolean 键 `yes`（YAML 1.1 布尔陷阱，PB8 形）→ boot 期 var-convert-to-type-fail
  let rej = @assembly.service_plane_boot_rejections(fn(k) {
    if k == "nop.orm.init-database-schema" {
      Some("yes")
    } else {
      None
    }
  })
  assert_eq(rej.length(), 1)
  assert_eq(rej[0].key(), "nop.orm.init-database-schema")
  assert_eq(rej[0].code(), "nop.err.api.config.var-convert-to-type-fail")
  assert_eq(rej[0].raw(), "yes")
  // RuntimeLazy 键 boot 期不读不拒（惰性契约）
  assert_eq(
    @assembly.service_plane_boot_rejections(fn(k) {
      if k == "nop.profile" {
        Some("also-not-checked-at-boot")
      } else {
        None
      }
    }).length(),
    0,
  )
}

///|
test "INV-A8b 服务面键集钉定 + RuntimeLazy 拒绝时机面" {
  let vars = @assembly.service_plane_config_vars()
  assert_eq(vars.length(), 4)
  assert_eq(vars[0].key(), "nop.orm.init-database-schema")
  assert_eq(vars[0].type_name(), "Boolean")
  // RuntimeLazy 键经 runtime_rejection 面检查（探针运行时）
  let profile = vars[1]
  assert_eq(profile.key(), "nop.profile")
  assert_eq(profile.phase() is @source.RuntimeLazy, true)
  // String 类型不在拒绝投影面 → 不拒绝（face 边界钉定）
  assert_eq(@source.runtime_rejection(profile, "anything") is None, true)
}

///|
test "INV-A9 插件边界 fail-closed：gate 不满足落 LOADED 非 FAILED；非法迁移类型化拒绝" {
  // fail-closed 登记：门控不满足 → LOADED（不静默激活、不落 FAILED）
  let scope = @eff.EffectScope::new()
  let pause = @sm.AutoActivationPause::new()
  let decl : @defn.PluginDecl = {
    name: "p-off",
    requires: @set.Set::from_array([]),
    if_prop: None,
    activator: None,
  }
  let (state, _pause2, agg) = @defn.run_lifecycle(decl, false, scope, pause)
  assert_eq(state, @sm.Loaded)
  match agg {
    Some(a) => assert_eq(a.failures.length(), 0)
    None => ()
  }
  // 门控满足 → 六态机全段（终 UNLOADED，聚合空 = 干净回退）
  let (state2, _p3, _agg2) = @defn.run_lifecycle(decl, true, scope, pause)
  assert_eq(state2, @sm.Unloaded)
  // 非法迁移 = 类型化 PluginError（fail-closed 拒绝）
  let outcome = try {
    let _st = @sm.transition(@sm.Unloaded, @sm.EvActivationFailed)
    "accepted"
  } catch {
    _ => "rejected"
  }
  assert_eq(outcome, "rejected")
  // app.PluginActivation 面同构（门控不满足 → LOADED）
  let act = @app.PluginActivation::make(name="p-off2", gate_satisfied=false)
  let (state3, _p4, _agg3) = @defn.run_lifecycle(
    act.decl,
    act.gate_satisfied,
    scope,
    act.pause,
  )
  assert_eq(state3, @sm.Loaded)
}
