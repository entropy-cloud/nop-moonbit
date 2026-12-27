/// dyn 包测试：diff（旧值域含 removed）、pattern 匹配正负例、dirty-flag 合并
/// （约束③：多次 requestUpdate 单次 handler）、activate/deactivate、
/// DynamicConfigSource 触发、wire 全链路（diff + 订阅 + old-value payload）。

///|
fn dscv(v : @value.Value) -> @source.ConfigValue {
  @source.ConfigValue::of(v)
}

///|
fn mkmap(
  entries : Array[(String, @value.Value)],
) -> Map[String, @source.ConfigValue] {
  let m : Map[String, @source.ConfigValue] = Map([])
  for pair in entries {
    let (k, v) = pair
    m[k] = dscv(v)
  }
  m
}

///|
test "diff：更新/新增/删除/不变四象限（旧值域、removed included、新增 VNull）" {
  let old_values = mkmap([
    ("a", @value.VStr("a-old")),
    ("b", @value.VStr("b-same")),
    ("gone", @value.VStr("gone-old")),
  ])
  let new_values = mkmap([
    ("a", @value.VStr("a-new")),
    ("b", @value.VStr("b-same")),
    ("added", @value.VStr("added-new")),
  ])
  let changed = @dyn.diff_config_values(old_values, new_values)
  // 更新 → 旧值
  assert_eq(changed.get("a"), Some(@value.VStr("a-old")))
  // 不变 → 不进变更集
  assert_eq(changed.get("b"), None)
  // 删除 → 旧值（removed included）
  assert_eq(changed.get("gone"), Some(@value.VStr("gone-old")))
  // 新增 → 旧值 = VNull（上游 Java null 投影）
  assert_eq(changed.get("added"), Some(@value.VNull))
  assert_eq(changed.length(), 3)
}

///|
test "diff：值相等判定走 value_eq（VInt/VDec 数值语义不误报）" {
  let old_values = mkmap([("n", @value.VInt(5L))])
  let new_values = mkmap([("n", @value.VInt(5L))])
  assert_eq(@dyn.diff_config_values(old_values, new_values).length(), 0)
}

///|
test "pattern 匹配正负例（matchSimplePattern 投影）" {
  assert_true(@dyn.pattern_matches("app.name", "app.name"))
  assert_true(@dyn.pattern_matches("app.name", "app.*"))
  assert_true(@dyn.pattern_matches("app.name", "*.name"))
  assert_true(@dyn.pattern_matches("app.db.port", "app.*.port"))
  assert_true(@dyn.pattern_matches("app.db.port", "app.*"))
  assert_true(@dyn.pattern_matches("anything", "*"))
  assert_false(@dyn.pattern_matches("other.name", "app.*"))
  assert_false(@dyn.pattern_matches("app", "app.*"))
  assert_false(@dyn.pattern_matches("app.port", "app.db.*"))
  assert_false(@dyn.pattern_matches("app.name", "app.named"))
}

///|
test "ChangeSubscriptions：simple 精确名订阅按变更键直查" {
  let subs = @dyn.ChangeSubscriptions::new()
  let fired : Array[String] = []
  let _unsub = subs.subscribe("app.name", fn(changed) {
    fired.push("hit:\{changed.length()}")
  })
  subs.trigger(Map([("other.key", @value.VStr("x"))]))
  assert_eq(fired, [])
  subs.trigger(Map([("app.name", @value.VNull), ("noise", @value.VNull)]))
  assert_eq(fired, ["hit:2"])
}

///|
test "ChangeSubscriptions：pattern 订阅变更键集任一命中即触发" {
  let subs = @dyn.ChangeSubscriptions::new()
  let fired : Array[String] = []
  let _unsub = subs.subscribe("app.*", fn(_changed) {
    fired.push("pattern-hit")
  })
  subs.trigger(Map([("other.key", @value.VNull)]))
  assert_eq(fired, [])
  subs.trigger(Map([("app.name", @value.VNull)]))
  assert_eq(fired, ["pattern-hit"])
}

///|
test "ChangeSubscriptions：触发顺序 = 订阅登记序 + 反订阅移除最近登记位" {
  let subs = @dyn.ChangeSubscriptions::new()
  let fired : Array[String] = []
  let _u1 = subs.subscribe("app.name", fn(_changed) { fired.push("first") })
  let u2 = subs.subscribe("app.name", fn(_changed) { fired.push("second") })
  u2()
  subs.trigger(Map([("app.name", @value.VNull)]))
  // u2 反订阅移除「最近登记位」（近似声明）：本次触发仅剩 first
  assert_eq(fired, ["first"])
  let _u3 = subs.subscribe("app.name", fn(_changed) { fired.push("third") })
  subs.trigger(Map([("app.name", @value.VNull)]))
  assert_eq(fired, ["first", "first", "third"])
}

///|
/// 手动 executor：捕获排程不立即执行（显形合并窗口）。
/// 工具链事实（WI4 先例）：测试块内不可声明本地类型——提升至文件顶层。
struct ManualExecutor {
  runs : Array[() -> Unit]
}

///|
pub impl @dyn.ChangeExecutor for ManualExecutor with fn execute(
  self : ManualExecutor,
  run : () -> Unit,
) -> Unit {
  self.runs.push(run)
}

///|
test "dirty-flag 合并：多次 requestUpdate → executor 单次排程（约束③①）" {
  let runs : Array[() -> Unit] = []
  let exec : &@dyn.ChangeExecutor = ManualExecutor::{ runs, }
  let applied : Array[Int32] = []
  let applier = @dyn.ConfigChangeApplier::new(exec, fn() {
    applied.push(applied.length() + 1)
  })
  @dyn.ConfigChangeApplier::activate(applier)
  // activate 即排程一次
  assert_eq(runs.length(), 1)
  assert_eq(applied.length(), 0)
  // dirty 位已置：后续 requestUpdate 不再排程
  @dyn.ConfigChangeApplier::request_update(applier)
  @dyn.ConfigChangeApplier::request_update(applier)
  assert_eq(runs.length(), 1)
  // executor 执行 → applyChange 清位 + handler 单次运行
  runs[0]()
  assert_eq(applied, [1])
  // 清位后新 requestUpdate 可再排程
  @dyn.ConfigChangeApplier::request_update(applier)
  assert_eq(runs.length(), 2)
  runs[1]()
  assert_eq(applied, [1, 2])
}

///|
test "dirty-flag：deactivate 后 requestUpdate 无排程、applyChange 不跑 handler" {
  let runs : Array[() -> Unit] = []
  let exec : &@dyn.ChangeExecutor = ManualExecutor::{ runs, }
  let applied : Array[Bool] = []
  let applier = @dyn.ConfigChangeApplier::new(exec, fn() { applied.push(true) })
  @dyn.ConfigChangeApplier::activate(applier)
  @dyn.ConfigChangeApplier::deactivate(applier)
  @dyn.ConfigChangeApplier::request_update(applier)
  assert_eq(runs.length(), 1)
  // 已排程的 applyChange 在非 active 下运行：清位但不跑 handler（上游实态）
  runs[0]()
  assert_eq(applied, [])
}

///|
test "DynamicConfigSource：set_config_vars 整体替换 + 触发 + close 契约" {
  let source = @dyn.DynamicConfigSource::new("dyn")
  let fired : Array[Int32] = []
  @source.ConfigSource::add_on_change(source, fn() {
    fired.push(fired.length() + 1)
  })
  @dyn.DynamicConfigSource::set_config_vars(
    source,
    mkmap([("k1", @value.VStr("v1"))]),
  )
  assert_eq(fired, [1])
  assert_eq(
    @source.ConfigSource::get_config_values(source)["k1"].value,
    @value.VStr("v1"),
  )
  @dyn.DynamicConfigSource::trigger_on_change(source)
  assert_eq(fired, [1, 2])
  let closed : Array[Bool] = []
  @dyn.DynamicConfigSource::set_on_close(source, fn() { closed.push(true) })
  @dyn.DynamicConfigSource::close(source)
  assert_eq(closed, [true])
}

///|
test "wire 全链路：源变化 → requestUpdate → diff → 订阅收 old-value payload（含 removed）" {
  let source = @dyn.DynamicConfigSource::new("dyn")
  let src : &@source.ConfigSource = source
  // 初值快照先行：provider 构造即取源快照（v1/gone-old 入快照）
  @dyn.DynamicConfigSource::set_config_vars(
    source,
    mkmap([
      ("app.name", @value.VStr("v1")),
      ("app.gone", @value.VStr("gone-old")),
      ("app.keep", @value.VStr("same")),
    ]),
  )
  let provider = @dyn.ConfigProvider::new(src)
  let payloads : Array[Array[@value.Value]] = []
  let _unsub = @dyn.ConfigProvider::subscribe(provider, "app.*", fn(changed) {
    // old-value payload：app.name 旧值、app.gone 旧值（removed）
    payloads.push([changed["app.name"], changed["app.gone"]])
  })
  let applier = @dyn.wire_change_applier(provider)
  @dyn.ConfigChangeApplier::activate(applier)
  @dyn.DynamicConfigSource::set_config_vars(
    source,
    mkmap([("app.name", @value.VStr("v2")), ("app.keep", @value.VStr("same"))]),
  )
  // set_config_vars 触发的源级回调不等于 provider 变更应用——显式 requestUpdate
  @dyn.ConfigChangeApplier::request_update(applier)
  @dyn.ConfigChangeApplier::request_update(applier)
  // 内联 executor 已即时应用；payload：app.name 旧 v1、app.gone 旧 gone-old
  assert_eq(payloads, [[@value.VStr("v1"), @value.VStr("gone-old")]])
  // 二次 requestUpdate 无新 diff（快照已同步）——合并窗口后无重复触发
  assert_eq(payloads.length(), 1)
}

///|
test "ConfigProvider 初值快照：构造即取源快照，无变化 applyChange 不触发" {
  let source = @dyn.DynamicConfigSource::new("dyn")
  let src : &@source.ConfigSource = source
  @dyn.DynamicConfigSource::set_config_vars(
    source,
    mkmap([("k", @value.VStr("v"))]),
  )
  let provider = @dyn.ConfigProvider::new(src)
  let fired : Array[Int32] = []
  let _unsub = @dyn.ConfigProvider::subscribe(provider, "k", fn(_changed) {
    fired.push(1)
  })
  @dyn.ConfigProvider::apply_change(provider)
  assert_eq(fired, [])
}
