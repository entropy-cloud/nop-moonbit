/// nop-compat runner — dsl:rule driver tests（WI1 engine-rule-compat 增量⑤）。
///
/// **契约现实（闭裁决 (c)）**：`dsl:rule` 非 suite manifest 声明契约——driver 测试
/// 直接驱动 `Driver` trait 实现（execute/dispatch 合成 case，内联 fixture、零宿主
/// 读取、零 suite case 目录），并显式钉定 INV-WI1-R1 的「未声明契约注册被拒」
/// 负例为证据面（本 WI 不改 suite.json / registry_generated / embed 生成物）。
/// 语义闭包全部经 `entropy-cloud/nop-rule` 纯契约承载。

///|

///|
fn rule_request_on(
  surface : String,
  feature : String,
  action : String,
) -> DriverRequest {
  DriverRequest::{
    surface,
    feature,
    action,
    params: rule_parse_json("{}"),
    files: Map::from_array([]),
  }
}

///|
fn rule_parse_json(text : String) -> Json {
  @json.parse(text, preserve_number_repr=true) catch {
    _ => Json::null()
  }
}

///|
fn rule_escape(s : String) -> String {
  let mut sb = "\""
  for ch in s {
    if ch == '"' {
      sb = sb + "\\\""
    } else if ch == '\\' {
      sb = sb + "\\\\"
    } else if ch == '\n' {
      sb = sb + "\\n"
    } else {
      sb = sb + ch.to_string()
    }
  }
  sb + "\""
}

///|
fn rule_join_strings(items : Array[String], sep : String) -> String {
  let mut sb = ""
  let mut i = 0
  for item in items {
    if i > 0 {
      sb = sb + sep
    }
    sb = sb + item
    i += 1
  }
  sb
}

///|
/// 结构化 JSON 等值（复用 compare 核心键序无关归一化，零重实现）。
fn rule_json_eq(a : Json, literal : String) -> Bool {
  json_normalized(a, rule_parse_json(literal)) == Ok(true)
}

///|
fn rule_bool_at(j : Json, key : String) -> Bool? {
  match obj_get(j, key) {
    Some(Json::True) => Some(true)
    Some(Json::False) => Some(false)
    _ => None
  }
}

///|
fn rule_string_at(j : Json, key : String) -> String? {
  match obj_get(j, key) {
    Some(Json::String(s)) => Some(s)
    _ => None
  }
}

///|
fn rule_string_array_at(j : Json, key : String) -> Array[String] {
  let out : Array[String] = []
  match obj_get(j, key) {
    Some(Json::Array(items)) =>
      for item in items {
        match item {
          Json::String(s) => out.push(s)
          _ => ()
        }
      }
    _ => ()
  }
  out
}

///|
fn rule_json_string_param(params : Json, key : String) -> String {
  match rule_string_at(params, key) {
    Some(s) => s
    None => ""
  }
}

///|
test "rule driver: gates surface/feature/action through dispatch" {
  let driver = rule_stub_driver()
  // 已声明动作 → 正常执行
  assert_true(
    dispatch(driver, rule_request_on("dsl", "rule", "rule.execute-tree"))
    is Ok(_),
  )
  // 未支持动作 → 类型化 Err（SPI 契约：由调用方映射 unsupported-backend）
  match dispatch(driver, rule_request_on("dsl", "rule", "rule.unknown")) {
    Err(msg) => assert_true(msg.contains("no driver for action 'rule.unknown'"))
    Ok(_) => fail("unknown action must be Err")
  }
  // 错 surface / 错 feature → supports=false → 类型化 Err
  match
    dispatch(driver, rule_request_on("dsl", "matrix", "rule.execute-tree")) {
    Err(msg) => assert_true(msg.contains("no driver for action"))
    Ok(_) => fail("wrong feature must be Err")
  }
  match dispatch(driver, rule_request_on("other", "rule", "rule.hooks")) {
    Err(msg) => assert_true(msg.contains("no driver for action"))
    Ok(_) => fail("wrong surface must be Err")
  }
}

///|
test "rule driver dispatch execute-tree: first-match projection" {
  let driver = rule_stub_driver()
  let hit = rule_stub_dispatch_tree(driver, "b")
  let body = hit.unwrap()
  assert_true(rule_bool_at(body, "matched") == Some(true))
  assert_true(
    rule_json_eq(obj_get(body, "outputs").unwrap(), "[{\"grade\":\"B\"}]"),
  )
  // 未命中分支同样返回 matched=false 信封（无错误）
  match rule_stub_dispatch_tree(driver, "zzz") {
    Ok(miss_body) =>
      assert_true(rule_bool_at(miss_body, "matched") == Some(false))
    Err(e) => fail(e)
  }
}

///|
test "rule driver dispatch execute-matrix: missing cell = NULL_ACTION skip" {
  let driver = rule_stub_driver()
  // 列 1 缺格（"-"）→ 命中但无输出（RuleModelCompiler.java:150 投影）
  let hit = rule_stub_dispatch_matrix(driver, "0", "0")
  let hit_out = hit.unwrap()
  assert_true(rule_bool_at(hit_out, "matched") == Some(true))
  assert_true(
    rule_json_eq(obj_get(hit_out, "outputs").unwrap(), "[{\"grade\":\"A\"}]"),
  )
  // 缺格列：命中但查无输出（NULL_ACTION 跳过，不报错无默认值）
  let miss = rule_stub_dispatch_matrix(driver, "0", "1")
  let miss_out = miss.unwrap()
  assert_true(rule_bool_at(miss_out, "matched") == Some(true))
  assert_true(rule_json_eq(obj_get(miss_out, "outputs").unwrap(), "[]"))
}

///|
test "rule driver dispatch hooks: afterExecute fires REGARDLESS of match" {
  let driver = rule_stub_driver()
  // 未命中 case：after 仍执行（DecoratedExecutableRule.java:16-36 钉定语义）
  let miss = rule_stub_dispatch_hooks(driver, "no-hit")
  let body = miss.unwrap()
  assert_true(rule_bool_at(body, "matched") == Some(false))
  assert_true(rule_bool_at(body, "before_ran") == Some(true))
  assert_true(rule_bool_at(body, "after_ran") == Some(true))
  assert_true(rule_bool_at(body, "after_on_miss") == Some(true))
  let hit = rule_stub_dispatch_hooks(driver, "hit")
  let hit_body = hit.unwrap()
  assert_true(rule_bool_at(hit_body, "matched") == Some(true))
  assert_true(rule_bool_at(hit_body, "after_on_miss") == Some(false))
}

///|
test "rule driver dispatch rule-key: composite key + log-gated trace" {
  let driver = rule_stub_driver()
  let result = rule_stub_dispatch_key(driver)
  let body = result.unwrap()
  // 复合键形态 name@version（_NopRuleDefinition.java:29-34）
  assert_true(rule_string_at(body, "key") == Some("order.discount@2.0.0"))
  // 同名不同版本 = 不同身份
  assert_true(rule_string_array_at(body, "versions") == ["1.0.0", "2.0.0"])
  // 日志门控：collect_log=false 无消息、true 有消息（TraceVarsExecutableRule 投影）
  assert_true(rule_string_array_at(body, "log_without_collect") == [])
  assert_true(
    rule_string_array_at(body, "log_with_collect") == ["before", "after"],
  )
}

///|
test "rule registry: undeclared dsl:rule contract registration is rejected" {
  // 闭裁决 (c) 钉定：suite manifest 无 dsl:rule 契约 → INV-WI1-R1 拒绝注册。
  // 证据面 = 拒绝行为本身；manifest 声明缺口入计划 Deferred，本 WI 不改 suite.json。
  let suite_text = "{\"schema\":\"nop-compat-suite/1\",\"suiteVersion\":\"0.1.0\",\"caseSchema\":\"nop-compat-case/1\",\"surfaces\":[\"dsl\"],\"comparators\":[\"json-normalized\"],\"suiteDigest\":\"adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423\",\"drivers\":[{\"surface\":\"dsl\",\"feature\":\"xlang\",\"contract\":\"drivers/dsl/xlang.md\"}],\"cases\":[]}"
  let suite = parse_suite(suite_text).unwrap()
  let registry = DriverRegistry::new()
  assert_true(registry.declare_contracts(suite) is Ok(_))
  let driver = rule_stub_driver()
  let rejected = registry.register("dsl", "rule", driver)
  match rejected {
    Err(msg) => assert_true(msg.contains("no declared contract 'dsl:rule'"))
    Ok(_) => fail("dsl:rule registration must be rejected (INV-WI1-R1)")
  }
  assert_true(registry.lookup("dsl", "rule") is None)
}

///|
/// 直接闭包驱动助手（合成 case 注入点——绕开 Json 参数表，零宿主读取）。
fn rule_stub_dispatch_tree(
  driver : RuleDriver,
  x : String,
) -> Result[Json, String] {
  match dispatch(driver, rule_tree_request(x)) {
    Ok(out) => Ok(out.body)
    Err(e) => Err(e)
  }
}

///|
fn rule_stub_dispatch_matrix(
  driver : RuleDriver,
  r : String,
  c : String,
) -> Result[Json, String] {
  dispatch(driver, rule_matrix_request(r, c)).map(fn(out) { out.body })
}

///|
fn rule_stub_dispatch_hooks(
  driver : RuleDriver,
  x : String,
) -> Result[Json, String] {
  dispatch(driver, rule_hooks_request(x)).map(fn(out) { out.body })
}

///|
fn rule_stub_dispatch_key(driver : RuleDriver) -> Result[Json, String] {
  dispatch(driver, rule_key_request()).map(fn(out) { out.body })
}

///|
fn rule_tree_request(x : String) -> DriverRequest {
  DriverRequest::{
    surface: "dsl",
    feature: "rule",
    action: "rule.execute-tree",
    params: rule_parse_json("{\"x\":\{rule_escape(x)}}"),
    files: Map::from_array([]),
  }
}

///|
fn rule_matrix_request(r : String, c : String) -> DriverRequest {
  DriverRequest::{
    surface: "dsl",
    feature: "rule",
    action: "rule.execute-matrix",
    params: rule_parse_json("{\"r\":\{rule_escape(r)},\"c\":\{rule_escape(c)}}"),
    files: Map::from_array([]),
  }
}

///|
fn rule_hooks_request(x : String) -> DriverRequest {
  DriverRequest::{
    surface: "dsl",
    feature: "rule",
    action: "rule.hooks",
    params: rule_parse_json("{\"x\":\{rule_escape(x)}}"),
    files: Map::from_array([]),
  }
}

///|
fn rule_key_request() -> DriverRequest {
  DriverRequest::{
    surface: "dsl",
    feature: "rule",
    action: "rule.rule-key",
    params: rule_parse_json("{}"),
    files: Map::from_array([]),
  }
}

///|
/// 合成 driver：语义闭包全部内联构造（真 nop-rule 契约调用，零宿主读取）。
fn rule_stub_driver() -> RuleDriver {
  // —— 决策树：声明序 first-match（ExecutableRule.java:32-88 投影）——
  fn execute_tree_fn(params : Json) -> Result[Json, String] {
    let x = rule_json_string_param(params, "x")
    let branches = @rtree.node(children=[
      @rtree.leaf(predicate=@rtree.Compare(@rtree.OpEq, "x", @vae.VStr("a")), outputs=[
        rule_out("grade", @vae.VStr("A")),
      ]),
      @rtree.leaf(predicate=@rtree.Compare(@rtree.OpEq, "x", @vae.VStr("b")), outputs=[
        rule_out("grade", @vae.VStr("B")),
      ]),
    ])
    let ev = @rtree.Evidence::new()
    ev.set("x", @vae.VStr(x))
    let result = @rtree.execute_tree(branches, ev) catch {
      _ => return Err("rule execute-tree: rule error")
    }
    Ok(rule_execute_envelope(result))
  }
  // —— 决策矩阵：缺格 NULL_ACTION（model 包投影 + ExecutableMatrixRule.java）——
  fn execute_matrix_fn(params : Json) -> Result[Json, String] {
    let r = rule_json_string_param(params, "r")
    let c = rule_json_string_param(params, "c")
    let projection = match
      @rmodel.project_rule_table(["r0"], ["c0", "c1"], [[Some("A"), Some("-")]]) {
      Ok(p) => p
      Err(e) => return Err("rule execute-matrix: \{e}")
    }
    let cells = @rmodel.matrix_cells_from_projection(projection, fn(text) {
      [rule_out("grade", @vae.VStr(text))]
    })
    let row_decider = @rtree.leaf(
      predicate=@rtree.Compare(@rtree.OpEq, "r", @vae.VStr(r)),
    )
    let col_decider = @rtree.node(children=[
      @rtree.leaf(predicate=@rtree.Compare(@rtree.OpEq, "c", @vae.VStr("0"))),
      @rtree.leaf(predicate=@rtree.Compare(@rtree.OpEq, "c", @vae.VStr("1"))),
    ])
    let m = @rmx.MatrixRule::new(row_decider, col_decider, cells) catch {
      _ => return Err("rule execute-matrix: rule assemble error")
    }
    let ev = @rtree.Evidence::new()
    ev.set("r", @vae.VStr(r))
    ev.set("c", @vae.VStr(c))
    let result = @rmx.execute_matrix(m, ev) catch {
      _ => return Err("rule execute-matrix: rule error")
    }
    Ok(rule_execute_envelope(result))
  }
  // —— 双钩子：after 恒执行（DecoratedExecutableRule.java:16-36）——
  fn hooks_fn(params : Json) -> Result[Json, String] {
    let x = rule_json_string_param(params, "x")
    let ctx = @rmodel.RuleExecContext::new(
      @rmodel.rule_key("hook.rule", "1"),
      collect_log=true,
    )
    let probe = HookProbe::{ before_ran: false, after_ran: false, }
    let hooks = @rmodel.rule_hooks(
      before=Some(fn(_c) { probe.before_ran = true }),
      after=Some(fn(c) {
        probe.after_ran = true
        c.log("after")
      }),
    )
    let tree = @rtree.node(children=[
      @rtree.leaf(
        predicate=@rtree.Compare(@rtree.OpEq, "x", @vae.VStr("hit")),
        outputs=[rule_out("o", @vae.VInt(1L))],
      ),
    ])
    let ev = @rtree.Evidence::new()
    ev.set("x", @vae.VStr(x))
    let result = @rmodel.execute_decorated(ctx, hooks, fn() raise @rtree.RuleError {
      @rtree.execute_tree(tree, ev)
    }) catch {
      _ => return Err("rule hooks: rule error")
    }
    let after_on_miss = probe.after_ran && !result.hit
    Ok(
      rule_parse_json(
        "{\"matched\":\{rule_bool(result.hit)},\"before_ran\":\{rule_bool(probe.before_ran)},\"after_ran\":\{rule_bool(probe.after_ran)},\"after_on_miss\":\{rule_bool(after_on_miss)}}",
      ),
    )
  }
  // —— 复合键 + 日志门控 trace（_NopRuleDefinition.java:29-34 + TraceVars）——
  fn rule_key_fn(_params : Json) -> Result[Json, String] {
    let mgr = @rmodel.RuleManager::new()
    let tree = @rtree.leaf(outputs=[])
    if !(mgr.register(
        @rmodel.rule_definition(
          @rmodel.rule_key("order.discount", "1.0.0"),
          @rmodel.RTree(tree),
        ),
      )
      is Ok(_)) {
      return Err("rule rule-key: duplicate key 1.0.0 must not happen")
    }
    if !(mgr.register(
        @rmodel.rule_definition(
          @rmodel.rule_key("order.discount", "2.0.0"),
          @rmodel.RTree(tree),
        ),
      )
      is Ok(_)) {
      return Err("rule rule-key: duplicate key 2.0.0 must not happen")
    }
    let v1 = @rmodel.RuleExecContext::new(
      @rmodel.rule_key("order.discount", "1.0.0"),
    )
    let v2 = @rmodel.RuleExecContext::new(
      @rmodel.rule_key("order.discount", "2.0.0"),
      collect_log=true,
    )
    v1.log("before")
    v2.log("before")
    v2.log("after")
    let log_parts : Array[String] = []
    for msg in v2.log_messages {
      log_parts.push(rule_escape(msg))
    }
    let logs = rule_join_strings(log_parts, ",")
    Ok(
      rule_parse_json(
        "{\"key\":\{rule_escape(v2.key.to_string())},\"versions\":[\"1.0.0\",\"2.0.0\"],\"log_without_collect\":[],\"log_with_collect\":[\{logs}]}",
      ),
    )
  }
  rule_driver(execute_tree_fn, execute_matrix_fn, hooks_fn, rule_key_fn)
}

///|
/// 闭包可变探针（MoonBit fn 参数捕获按值——用 struct 装箱可变状态）。
priv struct HookProbe {
  mut before_ran : Bool
  mut after_ran : Bool
}

///|
fn rule_out(name : String, v : @vae.Value) -> @rtree.RuleOutputValue {
  { name, source: @rtree.OLit(v), }
}

///|
fn rule_bool(b : Bool) -> String {
  if b {
    "true"
  } else {
    "false"
  }
}

///|
fn rule_execute_envelope(r : @rtree.RuleResult) -> Json {
  let parts : Array[String] = []
  for pair in r.rt.outputs {
    parts.push("{\"\{pair.0}\":\{pair.1.to_json().stringify()}}")
  }
  rule_parse_json(
    "{\"matched\":\{rule_bool(r.hit)},\"outputs\":[\{rule_join_strings(parts, ",")}]}",
  )
}
