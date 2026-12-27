///|
/// INV-E1 端到端测试矩阵：合法模型 → 校验通过 → 骨架文本断言；校验失败 /
/// 非法 XML / 不支持类型负例；契约换装演示（stub renderer）。

///|
const GOOD_MODEL : String = "<entity name=\"User\" table=\"t_user\"><field name=\"id\" type=\"string\"/><field name=\"age\" type=\"int\"/><field name=\"active\" type=\"bool\"/></entity>"

///|
test "INV-E1 build_entity：合法模型解析 + 校验通过 + 字段面提取（含类型映射）" {
  let e = @gen.build_entity(model_xml=GOOD_MODEL)
  assert_eq(e.name, "User")
  assert_eq(e.table, "t_user")
  assert_eq(e.fields.length(), 3)
  assert_eq(e.fields[0].name, "id")
  assert_eq(e.fields[0].typ, "String")
  assert_eq(e.fields[1].typ, "Int")
  assert_eq(e.fields[2].typ, "Bool")
}

///|
test "INV-E1 校验面：mandatory 属性缺失 → EValidationFailed（nop-xdefs 接线）" {
  let result = Ok(
    @gen.build_entity(
      model_xml="<entity table=\"t_user\"><field name=\"id\" type=\"string\"/></entity>",
    ),
  ) catch {
    e => Err(e)
  }
  match result {
    Err(@gen.GenError::EValidationFailed(m)) =>
      assert_true(m.contains("name") || m.contains("required"))
    Err(_) => abort("wrong error kind")
    Ok(_) => abort("expected validation failure")
  }
}

///|
test "INV-E1 校验面：未知子标签 → EValidationFailed" {
  let result = Ok(
    @gen.build_entity(
      model_xml="<entity name=\"U\"><field name=\"id\" type=\"string\"/><oops/></entity>",
    ),
  ) catch {
    e => Err(e)
  }
  let failed = match result {
    Err(_) => true
    Ok(_) => false
  }
  assert_true(failed)
}

///|
test "INV-E1 非法 XML → EBadModel" {
  let result = Ok(@gen.build_entity(model_xml="<entity name=\"U\"")) catch {
    e => Err(e)
  }
  let kind = match result {
    Err(@gen.GenError::EBadModel(_)) => "bad"
    _ => "other"
  }
  assert_eq(kind, "bad")
}

///|
test "INV-E1 不支持字段类型 → EUnsupportedType（显式降级不静默）" {
  let result = Ok(
    @gen.build_entity(
      model_xml="<entity name=\"U\"><field name=\"id\" type=\"decimal\"/></entity>",
    ),
  ) catch {
    e => Err(e)
  }
  let kind = match result {
    Err(@gen.GenError::EUnsupportedType(t)) => t
    _ => "other"
  }
  assert_eq(kind, "decimal")
}

///|
test "INV-E1 端到端：model → 校验 → 生成文本断言（struct 字段/props/new）" {
  let task = @task.GenTask::new(target_root_path="/gen/out")
  let target = @task.InMemoryOutputTarget::new()
  let report = @gen.generate_entity(
    model_xml=GOOD_MODEL,
    task~,
    target~,
    renderer=@render.MinimalRenderer::new(),
  )
  assert_eq(report.written.length(), 1)
  assert_eq(report.written[0], "/gen/out/User.mbt")
  let text = match target.get("/gen/out/User.mbt") {
    Some(t) => t
    None => ""
  }
  assert_true(text.contains("pub(all) struct User {"))
  assert_true(text.contains("  id : String"))
  assert_true(text.contains("  age : Int"))
  assert_true(text.contains("  active : Bool"))
  assert_true(
    text.contains(
      "pub fn User::new(id~ : String, age~ : Int, active~ : Bool, ) -> User {",
    ),
  )
  assert_true(text.contains("entity User (table t_user)"))
}

///|
test "INV-E1 契约换装：注入 stub renderer → 输出形随渲染器变化（可插拔证明）" {
  let task = @task.GenTask::new(target_root_path="/gen/out")
  let target = @task.InMemoryOutputTarget::new()
  let report = @gen.generate_entity(
    model_xml=GOOD_MODEL,
    task~,
    target~,
    renderer=UppercaseRenderer,
  )
  assert_eq(report.written.length(), 1)
  let text = match target.get("/gen/out/User.mbt") {
    Some(t) => t
    None => ""
  }
  assert_true(text.contains("UPPER"))
  assert_false(text.contains("pub(all) struct"))
}

///|
test "INV-E1 走 task 编排面：cache 跳过 + forceOverride 复写（端到端二次生成）" {
  let task = @task.GenTask::new(target_root_path="/gen/out")
  let target = @task.InMemoryOutputTarget::new()
  let _ = @gen.generate_entity(
    model_xml=GOOD_MODEL,
    task~,
    target~,
    renderer=UppercaseRenderer,
  )
  let r2 = @gen.generate_entity(
    model_xml=GOOD_MODEL,
    task~,
    target~,
    renderer=UppercaseRenderer,
  )
  assert_eq(r2.written.length(), 0)
  assert_eq(r2.skipped.length(), 1)
  let forced = @task.GenTask::new(
    target_root_path="/gen/out",
    force_override=true,
  )
  let r3 = @gen.generate_entity(
    model_xml=GOOD_MODEL,
    task=forced,
    target~,
    renderer=UppercaseRenderer,
  )
  assert_eq(r3.written.length(), 1)
}

///|
test "INV-E1 gen_error_text 归一面" {
  assert_eq(
    @gen.gen_error_text(@gen.GenError::EUnsupportedType("x")),
    "unsupported field type: x",
  )
}

///|
/// 换装 stub：契约面另一实现（大写面渲染形态——输出随渲染器实现变化）。
priv enum UppercaseRenderer {
  UppercaseRenderer
}

///|
impl @render.TemplateRenderer for UppercaseRenderer with fn render(
  self,
  tpl~ : String,
  scope~ : Map[String, @value.Value],
) -> String raise @render.RenderError {
  let _ = self
  let _ = tpl
  match scope.get("name") {
    Some(@value.VStr(n)) => "UPPER entity " + n
    _ => "UPPER entity ?"
  }
}
