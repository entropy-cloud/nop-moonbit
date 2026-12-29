/// inventory `api` family 全量逐项加载/校验证据（4/4，零抽样 §4.5）。
/// 每 item 五道面：① sha256 守卫（嵌入文本 ↔ inventory 记录逐位合）
/// ② api.xdef 结构解析（parse_api_model fail-closed）
/// ③ 唯一性/缺省语义校验（validate_api_model 错误集空）
/// ④ 必需 ext 属性存在性（extract_ext_attrs 8/8）
/// ⑤ method→operation 契约投影断言（属性面逐项）。
/// fail-closed：任一项任一道不符即测试失败（4/4 计数写死）。

///|
/// 语料结构锚（live 文件实探 2026-12-29，pin 5b0e96ca…）：
/// rule: 5 messages / RuleService 2 methods（executeRule mutation=true）；ext:appName=nop-rule
/// wf:   10 messages / WorkflowService 8 methods（全部 mutation=true）；ext:appName=nop-wf
fn assert_item_load(
  item : CorpusItem,
  expect_messages : Int32,
  expect_ops : Int32,
  expect_service : String,
  expect_app : String,
) -> ApiModel raise {
  // ① sha256 守卫
  let digest = sha256_hex(item.text)
  if digest != item.sha256 {
    fail("sha256 mismatch for \{item.path}: got \{digest}")
  }
  // ② 结构解析
  let model = match parse_api_model(item.text) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  // ③ 唯一性/缺省校验
  assert_eq(validate_api_model(model), [])
  // ④ 必需 ext 属性
  let attrs = match api_root_attrs(item.text) {
    Ok(a) => a
    Err(_) => fail("root attrs failed")
  }
  let ext = match extract_ext_attrs(attrs) {
    Ok(x) => x
    Err(_) => fail("expected-green")
  }
  assert_eq(ext.ext_app_name, expect_app)
  assert_eq(ext.ext_maven_group_id, "io.github.entropy-cloud")
  assert_eq(ext.ext_maven_artifact_id, expect_app)
  assert_eq(ext.ext_maven_version, "2.0.0-SNAPSHOT")
  assert_eq(ext.ext_platform_version, "2.0.0-SNAPSHOT")
  assert_eq(ext.ext_api_module_name, "\{expect_app}-api")
  assert_eq(ext.ext_service_module_name, "\{expect_app}-core")
  // ⑤ 结构计数
  assert_eq(model.messages.length(), expect_messages)
  assert_eq(model.services.length(), 1)
  assert_eq(model.services[0].name, expect_service)
  assert_eq(model.services[0].methods.length(), expect_ops)
  // Delta 面：语料头 __XGEN_FORCE_OVERRIDE__ 在场 + x:schema=api.xdef
  let face = ApiDeltaFace::of(
    attrs.get("x:schema"),
    attrs.get("x:extends"),
    item.text,
  )
  assert_true(face.force_override_marker)
  assert_eq(face.x_schema, Some("/nop/schema/api.xdef"))
  // API vs SPI 面：接口/bean 落 *-api，实现落 *-core
  let pkg = match model.api_package_name {
    Some(p) => p
    None => fail("apiPackageName missing for \{item.path}")
  }
  let spi = ApiSpiFace::of(ext, pkg)
  assert_eq(spi.api_module_name, "\{expect_app}-api")
  assert_eq(spi.service_module_name, "\{expect_app}-core")
  model
}

///|
test "corpus 4/4: all items load/validate/ext/op green (zero sampling)" {
  let items = api_corpus_items()
  // inventory 计数写死：4 items = 2 唯一 relPath × 双路径
  assert_eq(items.length(), 4)
  assert_eq(API_FAMILY_ITEM_COUNT, 4)
  assert_eq(API_FAMILY_UNIQUE_REL_PATHS, 2)
  let mut green = 0
  for item in items {
    let expect = if item.rel_path.contains("rule") {
      (5, 2, "RuleService", "nop-rule")
    } else {
      (10, 8, "WorkflowService", "nop-wf")
    }
    let _ = assert_item_load(item, expect.0, expect.1, expect.2, expect.3)
    green = green + 1
  }
  assert_eq(green, 4)
}

///|
test "corpus rule op-contract: executeRule mutation, getRuleMeta sync, message faces" {
  let model = match parse_api_model(api_corpus_items()[0].text) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  let faces = model.operation_faces()
  assert_eq(faces.length(), 2)
  assert_eq(faces[0].method_name, "executeRule")
  assert_eq(faces[0].mutation, true)
  assert_eq(
    faces[0].request_message,
    Some("io.nop.rule.api.beans.RuleRequestBean"),
  )
  assert_eq(faces[0].response_message, "io.nop.rule.api.beans.RuleResultBean")
  assert_eq(faces[1].method_name, "getRuleMeta")
  assert_eq(faces[1].mutation, false)
  assert_eq(faces[1].request_message, Some("io.nop.rule.api.beans.RuleKeyBean"))
  // 消息字段面：RuleRequestBean.ruleName mandatory=true propId=1 schema type String
  let req = model.messages[0]
  assert_eq(req.name, "RuleRequestBean")
  assert_eq(req.fields[0].name, "ruleName")
  assert_eq(req.fields[0].mandatory, true)
  assert_eq(req.fields[0].prop_id, 1)
  assert_eq(req.fields[0].schema_type, Some("String"))
  // src 与 target/classes 双路径同文本（同 sha 记录）——item0/item1 逐字节等值
  assert_eq(api_corpus_items()[0].text, api_corpus_items()[1].text)
}

///|
test "corpus wf op-contract: 8 mutations, responseMessage void/Object, corpus quirk pin" {
  let model = match parse_api_model(api_corpus_items()[2].text) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  let faces = model.operation_faces()
  assert_eq(faces.length(), 8)
  for f in faces {
    // WorkflowService 全部 8 方法 mutation=true（语料实态）
    assert_true(f.mutation)
  }
  assert_eq(faces[1].method_name, "notifySubFlowEnd")
  assert_eq(faces[1].response_message, "void")
  assert_eq(faces[2].method_name, "invokeAction")
  assert_eq(faces[2].response_message, "Object")
  // 语料怪癖钉定（上游宽容实态）：WfChangeActorRequestBean 的 actorId/actorDeptId
  // 同 propId=6——propId 仅 `!int` 必需、无 unique-attr（唯一性面是 field name），
  // 故 ③ 校验仍全绿；本测试把该上游行为登记为可观察怪癖，不按错误收紧。
  let mut change_actor : ApiMessageModel? = None
  for m in model.messages {
    if m.name == "WfChangeActorRequestBean" {
      change_actor = Some(m)
    }
  }
  let change_actor = match change_actor {
    Some(m) => m
    None => fail("WfChangeActorRequestBean missing")
  }
  assert_eq(change_actor.fields[5].name, "actorId")
  assert_eq(change_actor.fields[5].prop_id, 6)
  assert_eq(change_actor.fields[6].name, "actorDeptId")
  assert_eq(change_actor.fields[6].prop_id, 6)
  // src/target/classes 双路径同文本
  assert_eq(api_corpus_items()[2].text, api_corpus_items()[3].text)
}

///|
test "corpus fail-closed probe: tampered corpus must break sha guard (guard is live)" {
  let item = api_corpus_items()[0]
  let tampered = CorpusItem::{
    ..item,
    text: item.text.replace(old="RuleRequestBean", new="RuleRequestBeann"),
  }
  let digest = sha256_hex(tampered.text)
  assert_false(digest == tampered.sha256)
}

///|
test "corpus negative probe: synthetic ext-missing api.xml rejected by ext face" {
  // 语料是 8/8 ext 全绿的；合成缺 ext 文本必须被 ④ 拒（fail-closed 方向验证）
  let text = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<api apiPackageName=\"x\"/>\n"
  let attrs = match api_root_attrs(text) {
    Ok(a) => a
    Err(_) => fail("parse failed")
  }
  match extract_ext_attrs(attrs) {
    Ok(_) => fail("ext face should reject")
    Err(errors) => assert_eq(errors.length(), 8)
  }
}
