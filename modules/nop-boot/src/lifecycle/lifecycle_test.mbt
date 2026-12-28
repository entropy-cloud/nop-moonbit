/// lifecycle 包测试：启动阶段序（INV-L1）、停机真逆序（INV-L2）、启动中途失败部分回退
/// （INV-L3）、disposer 失败不阻断（INV-L4）、启动信息投影/elapsed（INV-L5）。
/// 黑盒测试面：@lifecycle 限定。

///|
#derive(Eq, Debug)
enum StartOutcome {
  Landed(Array[@lifecycle.Phase], Array[String], Int32?)
  Failed(@app.BootError, Array[String])
}

///|
fn fail_boot(name : String, msg : String) -> Unit raise @app.BootError {
  raise @app.BootError::EInitFailed(name~, msg~)
}

///|
fn mk_action(
  phase~ : @lifecycle.Phase,
  run_tag~ : String?,
  dispose_tag~ : String?,
  trail : Array[String],
  fail_run~ : String?,
  fail_dispose~ : String?,
) -> @lifecycle.PhaseAction {
  {
    phase,
    run: () => {
      match run_tag {
        Some(tag) => {
          trail.push("run:" + tag)
          if fail_run is Some(n) {
            fail_boot(n, "run failed")
          }
        }
        None => if fail_run is Some(n) { fail_boot(n, "run failed") }
      }
    },
    dispose: () => {
      match dispose_tag {
        Some(tag) => {
          trail.push("dispose:" + tag)
          if fail_dispose is Some(n) {
            fail_boot(n, "dispose failed")
          }
        }
        None => if fail_dispose is Some(n) { fail_boot(n, "dispose failed") }
      }
    },
  }
}

///|
fn try_startup(
  begin_ms : Int32,
  end_ms : Int32,
  plan : Array[(String, Bool, Bool)],
) -> StartOutcome {
  // plan 项：(tag, run_ok, dispose_ok)；阶段按 tag 固定映射 config/registry/plugins/app
  let trail : Array[String] = []
  let actions : Array[@lifecycle.PhaseAction] = []
  for item in plan {
    let (tag, run_ok, dispose_ok) = item
    actions.push(
      mk_action(
        phase=match tag {
          "config" => @lifecycle.PConfig
          "registry" => @lifecycle.PRegistry
          "plugins" => @lifecycle.PPlugins
          _ => @lifecycle.PApp
        },
        run_tag=Some(tag),
        dispose_tag=Some(tag),
        trail,
        fail_run=if run_ok { None } else { Some(tag) },
        fail_dispose=if dispose_ok { None } else { Some(tag) },
      ),
    )
  }
  let rec_ = @lifecycle.startup(
    @lifecycle.StartupInfo::make(app_name="demo", begin_ms~),
    actions,
    end_ms,
  ) catch {
    err => return Failed(err, trail)
  }
  Landed(rec_.phases(), rec_.log(), rec_.elapsed())
}

///|
test "INV-L1/L5 startup：阶段严格顺序 + started 投影 + elapsed 记录" {
  let plan = [
    ("config", true, true),
    ("registry", true, true),
    ("plugins", true, true),
    ("app", true, true),
  ]
  match try_startup(1000, 2500, plan) {
    Landed(phases, log, elapsed) => {
      assert_eq(phases, [
        @lifecycle.PConfig,
        @lifecycle.PRegistry,
        @lifecycle.PPlugins,
        @lifecycle.PApp,
      ])
      assert_eq(log, ["Starting demo", "Started demo in 1.5 seconds"])
      assert_eq(elapsed, Some(1500))
    }
    Failed(_, _) => assert_true(false)
  }
}

///|
test "INV-L5 StartupInfo 投影：starting/started 文本 + elapsed 毫秒" {
  let info = @lifecycle.StartupInfo::make(app_name="entropy", begin_ms=0)
  assert_eq(info.starting_message(), "Starting entropy")
  assert_eq(info.started_message(1500), "Started entropy in 1.5 seconds")
  assert_eq(info.elapsed_ms(1500), 1500)
  assert_eq(info.started_message(0), "Started entropy in 0 seconds")
}

///|
test "INV-L2 shutdown：真逆序 LIFO + nop.core.destroy 投影行" {
  let trail : Array[String] = []
  let actions : Array[@lifecycle.PhaseAction] = [
    mk_action(
      phase=@lifecycle.PConfig,
      run_tag=Some("config"),
      dispose_tag=Some("config"),
      trail,
      fail_run=None,
      fail_dispose=None,
    ),
    mk_action(
      phase=@lifecycle.PRegistry,
      run_tag=Some("registry"),
      dispose_tag=Some("registry"),
      trail,
      fail_run=None,
      fail_dispose=None,
    ),
    mk_action(
      phase=@lifecycle.PPlugins,
      run_tag=Some("plugins"),
      dispose_tag=Some("plugins"),
      trail,
      fail_run=None,
      fail_dispose=None,
    ),
  ]
  let rec_ = @lifecycle.startup(
    @lifecycle.StartupInfo::make(app_name="demo", begin_ms=0),
    actions,
    10,
  )
  assert_eq(rec_.disposer_depth(), 3)
  let count = @lifecycle.shutdown(rec_)
  assert_eq(count, 3)
  assert_eq(trail, [
    "run:config", "run:registry", "run:plugins", "dispose:plugins", "dispose:registry",
    "dispose:config",
  ])
  assert_eq(rec_.disposer_depth(), 0)
  assert_eq(rec_.log()[2], "nop.core.destroy")
}

///|
test "INV-L3 启动中途失败 → 部分回退（真逆序）+ initialize-fail 投影 + rethrow" {
  let plan = [
    ("config", true, true),
    ("registry", true, true),
    ("plugins", false, true),
    ("app", true, true),
  ]
  let outcome = try_startup(0, 10, plan)
  match outcome {
    Failed(err, trail) => {
      assert_eq(
        err,
        @app.BootError::EInitFailed(name="plugins", msg="run failed"),
      )
      // 部分回退：config/registry 已成功，逆序 dispose registry→config；plugins/app 未入栈
      assert_eq(trail, [
        "run:config", "run:registry", "run:plugins", "dispose:registry", "dispose:config",
      ])
    }
    Landed(_, _, _) => assert_true(false)
  }
}

///|
test "INV-L4 disposer 抛错不阻断后续回退（destroy-initializer-fail 投影）" {
  let trail : Array[String] = []
  let actions : Array[@lifecycle.PhaseAction] = [
    mk_action(
      phase=@lifecycle.PConfig,
      run_tag=Some("config"),
      dispose_tag=Some("config"),
      trail,
      fail_run=None,
      fail_dispose=None,
    ),
    mk_action(
      phase=@lifecycle.PRegistry,
      run_tag=Some("registry"),
      dispose_tag=Some("registry"),
      trail,
      fail_run=None,
      fail_dispose=Some("registry"),
    ),
  ]
  let rec_ = @lifecycle.startup(
    @lifecycle.StartupInfo::make(app_name="demo", begin_ms=0),
    actions,
    10,
  )
  let count = @lifecycle.shutdown(rec_)
  assert_eq(count, 2)
  assert_eq(trail, [
    "run:config", "run:registry", "dispose:registry", "dispose:config",
  ])
}

///|
test "INV-L1 成功启动后栈深 = 阶段数 + failed_at 落 None 面" {
  let trail : Array[String] = []
  let actions : Array[@lifecycle.PhaseAction] = [
    mk_action(
      phase=@lifecycle.PConfig,
      run_tag=Some("config"),
      dispose_tag=Some("config"),
      trail,
      fail_run=None,
      fail_dispose=None,
    ),
  ]
  let rec_ = @lifecycle.startup(
    @lifecycle.StartupInfo::make(app_name="demo", begin_ms=0),
    actions,
    5,
  )
  assert_eq(rec_.disposer_depth(), 1)
  assert_eq(rec_.failed_at(), None)
  assert_eq(rec_.phases(), [@lifecycle.PConfig])
}
