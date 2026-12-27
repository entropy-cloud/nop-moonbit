/// defn 包测试：声明解析（plugin.xdef 属性面）、Hasher 契约 stub（零内置摘要）、
/// nop-ioc 激活钩子查守、全生命周期端到端（INV-D1~D4 逐条，测试名显式标注）。
/// 黑盒测试面：@defn/@sm/@registry/@value 限定。

///|
/// Hasher 测试桩（教义红线：测试亦不内置真实摘要——stub 直接返回钉定 hex）。
#derive(Eq, Debug)
struct StubHasher {
  fixed : String
}

///|
impl @defn.Hasher for StubHasher with fn sha256_hex(self, _data) {
  self.fixed
}

///|
/// INV-D1 声明解析：全属性面（requires csv / if-property / activator）。
test "① parse full declaration: requires csv-set, if-property, activator" {
  let text = "<plugin name=\"agent-core\" requires=\"depA, depB ,, depA\" if-property=\"agent.tools.enabled|true\" activator=\"agentActivator\" />"
  let decl = @defn.parse_plugin_decl(text) catch { _ => fail("parse failed") }
  assert_eq(decl.name, "agent-core")
  assert_eq(decl.requires, Set::from_array(["depA", "depB"])) // trim + 空段丢弃 + 去重
  assert_eq(
    decl.if_prop,
    Some(@sm.IfPropSpec::{
      name: "agent.tools.enabled",
      expected: @value.VBool(true),
    }),
  )
  assert_eq(decl.activator, Some("agentActivator"))
}

///|
/// INV-D1 解析变体：if-property 缺省 expectedValue=TRUE / 字符串值 / name 必填缺失 /
/// 空 if-property name / 错误根标签 / 非 XML。
test "① parse variants: default TRUE, string expected, required name, bad roots" {
  // 缺省 expectedValue 视为 true
  let d1 = @defn.parse_plugin_decl(
    "<plugin name=\"p1\" if-property=\"agent.on\" />",
  ) catch {
    _ => fail("parse failed")
  }
  assert_eq(
    d1.if_prop,
    Some(@sm.IfPropSpec::{ name: "agent.on", expected: @value.VBool(true), }),
  )
  // 非布尔期望 → VString
  let d2 = @defn.parse_plugin_decl(
    "<plugin name=\"p2\" if-property=\"env|prod\" />",
  ) catch {
    _ => fail("parse failed")
  }
  assert_eq(
    d2.if_prop,
    Some(@sm.IfPropSpec::{ name: "env", expected: @value.VStr("prod"), }),
  )
  // name 必填缺失 → InvalidDeclaration
  try {
    let _ = @defn.parse_plugin_decl("<plugin requires=\"depA\" />")
    fail("expected InvalidDeclaration")
  } catch {
    @sm.InvalidDeclaration(msg="name-required") => ()
    _ => fail("wrong error kind")
  }
  // if-property 空 name → InvalidCoeffectSpec（ERR_PLUGIN_INVALID_COEFFECT_SPEC 投影）
  try {
    let _ = @defn.parse_plugin_decl(
      "<plugin name=\"p3\" if-property=\"|true\" />",
    )
    fail("expected InvalidCoeffectSpec")
  } catch {
    @sm.InvalidCoeffectSpec(msg="if-property-empty-name") => ()
    _ => fail("wrong error kind")
  }
  // 根标签不符 / 非 XML
  try {
    let _ = @defn.parse_plugin_decl("<beans />")
    fail("expected root-tag-not-plugin")
  } catch {
    @sm.InvalidDeclaration(msg="root-tag-not-plugin") => ()
    _ => fail("wrong error kind")
  }
  try {
    let _ = @defn.parse_plugin_decl("not xml at all <<")
    fail("expected xml-parse-failed")
  } catch {
    @sm.InvalidDeclaration(msg="xml-parse-failed") => ()
    _ => fail("wrong error kind")
  }
  // 无 coeffect 声明 → 空面
  let d3 = @defn.parse_plugin_decl("<plugin name=\"p4\" />") catch {
    _ => fail("parse failed")
  }
  assert_eq(d3.requires, Set::from_array([]))
  assert_eq(d3.if_prop, None)
  assert_eq(d3.activator, None)
}

///|
/// INV-D2 Hasher 契约 stub：唯一哈希落地 = 注入 trait；mismatch → Sha256Mismatch
/// （大小写不敏感比对，上游同）；本包零内置摘要实现（测试 stub 直接返回钉定 hex）。
test "② hash contract: injected Hasher only, case-insensitive mismatch projection" {
  let hasher : StubHasher = { fixed: "ABCDEF0123456789", }
  // 大小写不敏感命中
  (@defn.verify_artifact(hasher, expected_hex="abcdef0123456789", b"jar") catch {
    _ => fail("expected hash match")
  })
  |> ignore
  // mismatch → ERR_PLUGIN_SHA256_MISMATCH 投影
  try {
    let _ = @defn.verify_artifact(hasher, expected_hex="0000", b"jar")
    fail("expected Sha256Mismatch")
  } catch {
    @sm.Sha256Mismatch(expected="0000", actual="abcdef0123456789") => ()
    _ => fail("wrong error kind")
  }
}

///|
/// INV-D4 激活钩子查守：registry 命中 / 缺失 ActivatorNotFound / 无声明放行
/// （nop-ioc BeanRegistry 查守——上游 containsBean 分支投影）。
test "④ activation hook: registry lookup guard via nop-ioc BeanRegistry" {
  let reg = @registry.build_sample_registry()
  // 命中样例 bean
  (@defn.check_activator({ registry: reg, activator: Some("userService"), }) catch {
    _ => fail("expected activator present")
  })
  |> ignore
  // 缺失 → ERR_PLUGIN_ACTIVATOR_NOT_FOUND 投影
  try {
    let _ = @defn.check_activator({ registry: reg, activator: Some("nope"), })
    fail("expected ActivatorNotFound")
  } catch {
    @sm.ActivatorNotFound(activator="nope") => ()
    _ => fail("wrong error kind")
  }
  // 无 activator 声明 → 放行（上游 activatorName==null 分支）
  (@defn.check_activator({ registry: reg, activator: None, }) catch {
    _ => fail("expected pass-through")
  })
  |> ignore
}

///|
/// 端到端：load→activate→deactivate→unload 全生命周期 + LIFO 回退序（回退记录断言）。
test "e2e lifecycle happy path: load→activate→deactivate→unload with LIFO rollback order" {
  let decl = @defn.parse_plugin_decl("<plugin name=\"e2e\" />") catch {
    _ => fail("parse failed")
  }
  let scope = @eff.EffectScope::new()
  let order : Array[String] = []
  let _e1 = scope.effect(fn() { order.push("container-stop") })
  let _e2 = scope.effect(fn() { order.push("activator-effect") })
  let (state, pause, agg) = @defn.run_lifecycle(
    decl,
    true,
    scope,
    @sm.AutoActivationPause::new(),
  )
  assert_eq(state, @sm.Unloaded) // 全生命周期走完
  assert_eq(order, ["activator-effect", "container-stop"]) // LIFO
  assert_eq(agg, Some(@eff.DisposalAggregate::{ disposed: 2, failures: [], }))
  assert_false(pause.is_auto_activation_paused()) // 显式成功清零
  assert_eq(pause.failures, 0)
}

///|
/// 端到端失败路径：门控不满足 no-op 停留 LOADED；disposer 失败聚合 → FAILED
/// （INV-E3/P5；暂停计数面 = 激活失败专用，上游实态）。
test "e2e failure paths: gate no-op stays LOADED, disposer aggregate lands FAILED with pause counting" {
  let decl = @defn.parse_plugin_decl("<plugin name=\"e2e-fail\" />") catch {
    _ => fail("parse failed")
  }
  // 门控不满足：no-op false，停留 LOADED，effect 不得触达
  let scope0 = @eff.EffectScope::new()
  let _untouched = scope0.effect(fn() raise @sm.PluginError {
    raise @sm.ActivationFailed(msg="disposer must not run when gate blocks")
  })
  let (s0, p0, a0) = @defn.run_lifecycle(
    decl,
    false,
    scope0,
    @sm.AutoActivationPause::new(),
  )
  assert_eq(s0, @sm.Loaded)
  assert_eq(p0, @sm.AutoActivationPause::{ failures: 0, paused: false, })
  assert_eq(a0, None)
  // disposer 失败聚合 → FAILED
  let scope1 = @eff.EffectScope::new()
  let ran : Array[String] = []
  let _f1 = scope1.effect(fn() { ran.push("good") })
  let _f2 = scope1.effect(fn() raise @sm.PluginError {
    raise @sm.ActivationFailed(msg="half-stop")
  })
  let (s1, pause1, agg1) = @defn.run_lifecycle(
    decl,
    true,
    scope1,
    @sm.AutoActivationPause::new(),
  )
  assert_eq(s1, @sm.Failed)
  assert_eq(ran, ["good"]) // 失败不阻断回退
  match agg1 {
    Some(agg) => assert_eq(agg.failures.length(), 1)
    None => fail("expected aggregate")
  }
  // 上游实态：去激活失败不入自动激活暂停计数（activationFailures 仅激活失败驱动）
  assert_eq(pause1.failures, 0)
  assert_false(pause1.is_auto_activation_paused())
  // 连续 5 次【激活】失败 → 暂停（阈值 5，INV-P3——sm 面已测）；本端到端复验去激活
  // 失败 5 轮计数不增长
  let mut p = @sm.AutoActivationPause::new()
  for _ in 0..<5 {
    let scope_n = @eff.EffectScope::new()
    let _bad = scope_n.effect(fn() raise @sm.PluginError {
      raise @sm.ActivationFailed(msg="x")
    })
    let (s, pn, _) = @defn.run_lifecycle(decl, true, scope_n, p)
    assert_eq(s, @sm.Failed)
    p = pn
  }
  assert_eq(p.failures, 0)
  assert_false(p.is_auto_activation_paused())
}
