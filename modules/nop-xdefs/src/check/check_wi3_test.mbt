/// WI3 增量测试族：xschema 实例侧投影（SchemaBasedValidator 错误形态）、
/// x:schema 元模型 VFS 解析（BASE-NOT-SHADOWED）、validate 通道外部契约
/// （信封 + 两类拒绝形 + unknown-model-file-type 冻结 + 多文件混合）。

///|
/// union 子定义构造 helper（type_value 判别值 + obj prop 集）。
fn union_sub(
  tv~ : String,
  props~ : Array[@check.XSchemaProp],
) -> @check.XSchema {
  let s = @check.XSchema::empty(kind=@model.SchemaKind::SchemaObj)
  { ..s, type_value: Some(tv), props, }
}

///|
/// 简单 obj 实例（属性面，无子节点）。
fn obj_node(attrs~ : Array[(String, String)]) -> @check.XInstanceValue {
  let mut text = "<e"
  for pair in attrs {
    text = text + " " + pair.0 + "=\"" + pair.1 + "\""
  }
  text = text + "/>"
  let node = @xml.xnode_from_text(text~) catch {
    _ => abort("fixture xml invalid")
  }
  match node {
    @xml.Elem(e) => @check.XNode(e)
    @xml.Text(_) => abort("fixture xml invalid")
  }
}

///|
/// 空字典注入 stub（上游 DictProvider 未命中字典 → containsValue=false 面）。
struct EmptyDicts {}

///|
pub fn EmptyDicts::new() -> EmptyDicts {
  EmptyDicts::{ }
}

///|
pub impl @check.DictIndex for EmptyDicts with fn contains_value(
  _self,
  dict_name~,
  value~,
) -> Bool {
  let _ = dict_name
  let _ = value
  false
}

///|
/// 白名单字典注入 stub。
struct ListDicts {
  dict_name : String
  values : Array[String]
}

///|
pub impl @check.DictIndex for ListDicts with fn contains_value(
  self,
  dict_name~,
  value~,
) -> Bool {
  if dict_name != self.dict_name {
    return false
  }
  for v in self.values {
    if v == value {
      return true
    }
  }
  false
}

///|
/// 自定义 validator 注入 stub（固定违规对）。
struct BoomValidator {}

///|
pub fn BoomValidator::new() -> BoomValidator {
  BoomValidator::{ }
}

///|
pub impl @check.SchemaValidator for BoomValidator with fn run(_self) -> Array[
  (String, String),
] {
  [("nop.err.custom.boom", "custom validator fired")]
}

///|
/// xschema 校验辅助：返回全部违规 code 集（collect-all 面，string/int 域）。
fn run_xschema_codes(
  schema : @check.XSchema,
  value : @check.XInstanceValue,
  dicts~ : &@check.DictIndex,
) -> Array[String] raise {
  let collector = @validate.ValidationCollector::new()
  let domains = @check.StdDomainRegistry::new(handlers=[
    @check.StringDomain::new(),
    @check.IntDomain::new(),
  ])
  @check.validate_xschema(
    schema,
    value,
    prop_name="p",
    path="root",
    domains~,
    dicts~,
    collector~,
  )
  let codes : Array[String] = []
  for e in collector.all_errors() {
    codes.push(e.code)
  }
  codes
}

///|
test "xschema obj：mandatory 空 → @check.ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY；默认值补位满足必填" {
  let mandatory_name : @check.XSchemaProp = {
    name: "name",
    mandatory: true,
    default_value: None,
    schema: None,
  }
  let with_default : @check.XSchemaProp = {
    name: "name",
    mandatory: true,
    default_value: Some("dflt"),
    schema: None,
  }
  let schema = @check.XSchema::empty(kind=@model.SchemaKind::SchemaObj)
  let s_mandatory = { ..schema, props: [mandatory_name], }
  // 缺失（XNull）→ mandatory 空
  let codes1 = run_xschema_codes(
    s_mandatory,
    obj_node(attrs=[]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes1, [@check.ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY])
  // 空文本同判空（isEmptyObject 面）
  let codes2 = run_xschema_codes(
    s_mandatory,
    obj_node(attrs=[("name", "")]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes2, [@check.ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY])
  // 有值放行
  let codes3 = run_xschema_codes(
    s_mandatory,
    obj_node(attrs=[("name", "v")]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes3, [])
  // 默认值补位 → 不报 mandatory 空
  let s_default = { ..schema, props: [with_default], }
  let codes4 = run_xschema_codes(
    s_default,
    obj_node(attrs=[]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes4, [])
}

///|
test "xschema union：判别 prop 空 → SUB_TYPE_PROP_IS_EMPTY；未知值无回落 → NO_SUB_SCHEMA_DEFINITION" {
  let sub = union_sub(tv="a", props=[])
  let schema = @check.XSchema::union(sub_type_prop="type", one_of=[sub])
  let codes1 = run_xschema_codes(
    schema,
    obj_node(attrs=[]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes1, [@check.ERR_SCHEMA_UNION_SUB_TYPE_PROP_IS_EMPTY])
  let codes2 = run_xschema_codes(
    schema,
    obj_node(attrs=[("type", "")]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes2, [@check.ERR_SCHEMA_UNION_SUB_TYPE_PROP_IS_EMPTY])
  let codes3 = run_xschema_codes(
    schema,
    obj_node(attrs=[("type", "zzz")]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes3, [@check.ERR_SCHEMA_UNION_NO_SUB_SCHEMA_DEFINITION])
}

///|
test "xschema union：unknown-item \"*\" 回落声明路由（命中 * 子定义继续校验）" {
  let star = union_sub(tv="*", props=[
    { name: "extra", mandatory: true, default_value: None, schema: None, },
  ])
  let schema = @check.XSchema::union(sub_type_prop="type", one_of=[star])
  // type=zzz 未精确命中 → "*" 回落子定义 → 其 mandatory prop 报空（路由证明）
  let codes = run_xschema_codes(
    schema,
    obj_node(attrs=[("type", "zzz")]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes, [@check.ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY])
  let codes2 = run_xschema_codes(
    schema,
    obj_node(attrs=[("type", "zzz"), ("extra", "1")]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes2, [])
}

///|
test "getUnionSubSchema：oneOf 空即 None；精确命中优先于 \"*\" 回落" {
  assert_true(
    @check.get_union_sub_schema(
      @check.XSchema::union(sub_type_prop="t", one_of=[]),
      "a",
    )
    is None,
  )
  let exact = union_sub(tv="a", props=[])
  let star = union_sub(tv="*", props=[])
  let schema = @check.XSchema::union(sub_type_prop="t", one_of=[star, exact])
  match @check.get_union_sub_schema(schema, "a") {
    Some(sub) => assert_true(sub.type_value is Some("a"))
    None => assert_true(false)
  }
  match @check.get_union_sub_schema(schema, "zzz") {
    Some(sub) => assert_true(sub.type_value is Some("*"))
    None => assert_true(false)
  }
}

///|
test "xschema dict：NOT_IN_DICT（白名单字典注入契约）+ 命中放行" {
  let schema = @check.XSchema::simple(std_domain="string", dict=Some("Color"))
  let dicts : ListDicts = { dict_name: "Color", values: ["red", "blue"], }
  let codes1 = run_xschema_codes(schema, @check.XText("green"), dicts~)
  assert_eq(codes1, [@check.ERR_SCHEMA_PROP_VALUE_NOT_IN_DICT])
  let codes2 = run_xschema_codes(schema, @check.XText("red"), dicts~)
  assert_eq(codes2, [])
  // 未注册字典（contains_value=false 面）同报 NOT_IN_DICT
  let codes3 = run_xschema_codes(
    schema,
    @check.XText("red"),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes3, [@check.ERR_SCHEMA_PROP_VALUE_NOT_IN_DICT])
}

///|
test "xschema list：非集合值 → NOT_COLLECTION；集合值逐项递归（validateCollection 基数面）" {
  let item = @check.XSchema::empty(kind=@model.SchemaKind::SchemaObj)
  let item_schema = {
    ..item,
    props: [{ name: "x", mandatory: true, default_value: None, schema: None, }],
  }
  let s = @check.XSchema::empty(kind=@model.SchemaKind::SchemaList)
  let schema = { ..s, item_schema: Some(item_schema), }
  let codes1 = run_xschema_codes(
    schema,
    @check.XText("scalar"),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes1, [@check.ERR_SCHEMA_PROP_VALUE_NOT_COLLECTION])
  let codes2 = run_xschema_codes(
    schema,
    @check.XList([obj_node(attrs=[("x", "1")]), obj_node(attrs=[])]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes2, [@check.ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY])
}

///|
test "xschema map：非 Map 值 → NOT_MAP；条目逐项校验（含 std-domain 类型转换）" {
  let value_schema = @check.XSchema::simple(std_domain="int")
  let s = @check.XSchema::empty(kind=@model.SchemaKind::SchemaMap)
  let schema = { ..s, map_value_schema: Some(value_schema), }
  let codes1 = run_xschema_codes(
    schema,
    @check.XText("scalar"),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes1, [@check.ERR_SCHEMA_PROP_VALUE_NOT_MAP])
  let entries : Map[String, @check.XInstanceValue] = Map([
    ("a", @check.XText("5")),
    ("b", @check.XText("zz")),
  ])
  let codes2 = run_xschema_codes(
    schema,
    @check.XMap(entries),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes2, [@check.ERR_SCHEMA_PROP_VALUE_TYPE_CONVERT_FAIL])
}

///|
test "xschema simple：std-domain 类型转换失败（ConverterStdDomainHandler 面）+ 命中放行" {
  let schema = @check.XSchema::simple(std_domain="int")
  let codes1 = run_xschema_codes(
    schema,
    @check.XText("abc"),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes1, [@check.ERR_SCHEMA_PROP_VALUE_TYPE_CONVERT_FAIL])
  let codes2 = run_xschema_codes(
    schema,
    @check.XText("42"),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes2, [])
}

///|
test "xschema obj：自定义 validator 注入契约（runValidator 面）违规收集" {
  let schema = @check.XSchema::empty(kind=@model.SchemaKind::SchemaObj)
  let s = { ..schema, validator: Some(BoomValidator::new()), }
  let codes = run_xschema_codes(s, obj_node(attrs=[]), dicts=EmptyDicts::new())
  assert_eq(codes, ["nop.err.custom.boom"])
}

///|
test "xschema obj：嵌套 prop schema 递归（prop 路径累积）" {
  let inner = @check.XSchema::simple(std_domain="int")
  let schema = @check.XSchema::empty(kind=@model.SchemaKind::SchemaObj)
  let s = {
    ..schema,
    props: [
      {
        name: "count",
        mandatory: false,
        default_value: None,
        schema: Some(inner),
      },
    ],
  }
  let codes = run_xschema_codes(
    s,
    obj_node(attrs=[("count", "bad")]),
    dicts=EmptyDicts::new(),
  )
  assert_eq(codes, [@check.ERR_SCHEMA_PROP_VALUE_TYPE_CONVERT_FAIL])
}

///|
fn amount_domain_is_int(prop : @check.XSchemaProp) -> Bool {
  match prop.schema {
    Some(s) => s.std_domain is Some("int")
    None => false
  }
}

///|
test "xschema_from_definition：XDefNode → @check.XSchema 投影（mandatory/std-domain/list item 面）" {
  let schema = @check.xschema_from_definition(order_xdef())
  assert_true(schema.kind is @model.SchemaKind::SchemaObj)
  let mut id_mandatory = false
  let mut amount_int = false
  let mut item_list : @check.XSchema? = None
  for prop in schema.props {
    if prop.name == "id" {
      id_mandatory = prop.mandatory
    }
    if prop.name == "amount" {
      amount_int = amount_domain_is_int(prop)
    }
    if prop.name == "item" {
      item_list = prop.schema
    }
  }
  assert_true(id_mandatory)
  assert_true(amount_int)
  match item_list {
    Some(item_schema) =>
      assert_true(item_schema.kind is @model.SchemaKind::SchemaList)
    None => assert_true(false)
  }
}

///|
/// base 层内置元模型闭包 fixture（marker 属性仅 base 版本声明——遮蔽判定面）。
const BASE_XDEF_TEXT = "<test-root xmlns:xd=\"/nop/schema/test.xdef\" name=\"!string\" base_only=\"string\"/>"

///|
test "VfsSchemaRegistry：base 层装载 + 未命中 PRef（ERR_XDEF_UNKNOWN_DEFINITION_REF 面）+ 缓存" {
  let registry = @check.VfsSchemaRegistry::new(base=[
    ("/nop/schema/test.xdef", BASE_XDEF_TEXT),
  ]) catch {
    _ => abort("base mount invalid")
  }
  let def = @check.RefSchemaRegistry::load_schema(
    registry,
    path="/nop/schema/test.xdef",
  )
  assert_eq(def.root_node.tag_name, "test-root")
  // base 版本特有 attr 声明在案
  assert_true(def.root_node.get_attr("base_only") is Some(_))
  let mut caught : @parse.XDefError? = None
  try {
    let _ = @check.RefSchemaRegistry::load_schema(
      registry,
      path="/missing.xdef",
    )
  } catch {
    e => caught = Some(e)
  }
  match caught {
    Some(@parse.PRef(_)) => ()
    other => assert_eq("@PRef", str_of(other))
  }
}

///|
test "BASE-NOT-SHADOWED：case 层挂同名资源，base 解析仍返回 base 版本" {
  let registry = @check.VfsSchemaRegistry::new(base=[
    ("/nop/schema/test.xdef", BASE_XDEF_TEXT),
  ]) catch {
    _ => abort("base mount invalid")
  }
  let workspace = @check.CaseWorkspace::new()
  // case 层挂同名遮蔽资源（无 base_only 声明）
  @check.CaseWorkspace::mount(
    workspace, "/nop/schema/test.xdef", "<test-root xmlns:xd=\"/nop/schema/test.xdef\" name=\"string\"/>",
  ) catch {
    _ => abort("case mount invalid")
  }
  // base 解析仅查 base 层：base_only 声明仍在（case 资源未遮蔽）
  let def = @check.RefSchemaRegistry::load_schema(
    registry,
    path="/nop/schema/test.xdef",
  )
  assert_true(def.root_node.get_attr("base_only") is Some(_))
  // case 层读取独立可达（双层互不可见的另一半）
  let case_text = @check.CaseWorkspace::read(workspace, "/nop/schema/test.xdef")
  assert_true(case_text is Some(_))
  let missing = @check.CaseWorkspace::read(workspace, "/not/mounted")
  assert_true(missing is None)
}

///|
test "resolve_instance_schema：x:schema 属性 → 仅 base 层解析元模型" {
  let registry = @check.VfsSchemaRegistry::new(base=[
    ("/nop/schema/test.xdef", BASE_XDEF_TEXT),
  ]) catch {
    _ => abort("base mount invalid")
  }
  let workspace = @check.CaseWorkspace::new()
  @check.CaseWorkspace::mount(
    workspace, "/_vfs/test/instance.xml", "<e x:schema=\"/nop/schema/test.xdef\"/>",
  ) catch {
    _ => abort("case mount invalid")
  }
  let def = @check.resolve_instance_schema(
    workspace,
    registry,
    entry_path="/_vfs/test/instance.xml",
  )
  assert_eq(def.root_node.tag_name, "test-root")
}

///|
test "resolve_instance_schema：缺失 case 文件 / 无 x:schema / base 未命中 → PRef 显式拒绝" {
  let registry = @check.VfsSchemaRegistry::new(base=[
    ("/nop/schema/test.xdef", BASE_XDEF_TEXT),
  ]) catch {
    _ => abort("base mount invalid")
  }
  let workspace = @check.CaseWorkspace::new()
  @check.CaseWorkspace::mount(workspace, "/_vfs/test/no-schema.xml", "<e/>") catch {
    _ => abort("case mount invalid")
  }
  @check.CaseWorkspace::mount(
    workspace, "/_vfs/test/unknown-base.xml", "<e x:schema=\"/nop/schema/absent.xdef\"/>",
  ) catch {
    _ => abort("case mount invalid")
  }
  fn expect_pref(entry : String) -> Unit raise {
    let mut caught : @parse.XDefError? = None
    try {
      let _ = @check.resolve_instance_schema(
        workspace,
        registry,
        entry_path=entry,
      )
    } catch {
      e => caught = Some(e)
    }
    match caught {
      Some(@parse.PRef(_)) => ()
      other => assert_eq("@PRef", str_of(other))
    }
  }
  expect_pref("/_vfs/test/absent.xml")
  expect_pref("/_vfs/test/no-schema.xml")
  expect_pref("/_vfs/test/unknown-base.xml")
}

///|
test "validate_channel：全过信封（exit 0 + 逐文件 [OK] + All passed summary）" {
  let result = @check.validate_channel(
    files=["a.xdef", "b.xdef"],
    registered_types=["xdef", "xlib"],
    load=fn(_file) { @check.ValidateOutcome::OutOk },
  )
  assert_eq(result.exit_code, 0)
  assert_eq(result.files.length(), 2)
  assert_true(result.files[0].status is @check.ValidateFileStatus::StatusOk)
  assert_true(result.files[1].status is @check.ValidateFileStatus::StatusOk)
  assert_eq(result.summary, @check.validate_summary_all(2))
  assert_eq(result.summary, "Validation completed: All 2 file(s) passed.")
}

///|
test "validate_channel：多文件混合 OK+FAIL 逐文件形态 + exit 1 计数 summary" {
  let result = @check.validate_channel(
    files=["a.xdef", "b.xdef", "c.xdef"],
    registered_types=["xdef"],
    load=fn(file) {
      if file == "b.xdef" {
        @check.ValidateOutcome::OutReject(
          @check.ValidateRejection::FormatError(file),
        )
      } else {
        @check.ValidateOutcome::OutOk
      }
    },
  )
  assert_eq(result.exit_code, 1)
  assert_eq(result.files.length(), 3)
  assert_true(result.files[0].status is @check.ValidateFileStatus::StatusOk)
  assert_true(result.files[1].status is @check.ValidateFileStatus::StatusFail)
  assert_true(result.files[2].status is @check.ValidateFileStatus::StatusOk)
  assert_eq(result.summary, "Validation completed: 1 of 3 file(s) failed.")
}

///|
test "validate_channel：两类拒绝形（格式错 / 未知缺失 base）均 [FAIL]、无钉定错误码" {
  let result = @check.validate_channel(
    files=["bad.xdef", "nobase.xdef"],
    registered_types=["xdef"],
    load=fn(file) {
      if file == "bad.xdef" {
        @check.ValidateOutcome::OutReject(
          @check.ValidateRejection::FormatError(file),
        )
      } else {
        @check.ValidateOutcome::OutReject(
          @check.ValidateRejection::UnknownBase(file, "/nop/schema/absent.xdef"),
        )
      }
    },
  )
  assert_eq(result.exit_code, 1)
  assert_eq(result.summary, "Validation completed: 2 of 2 file(s) failed.")
  for r in result.files {
    assert_true(r.status is @check.ValidateFileStatus::StatusFail)
  }
  // 两类拒绝形在上游走日志框架不入结构化结果 → 无钉定错误码
  match @check.ValidateRejection::FormatError("x") {
    @check.ValidateRejection::FormatError(_) =>
      assert_true(
        @check.ValidateRejection::error_code(
          @check.ValidateRejection::FormatError("x"),
        )
        is None,
      )
    _ => ()
  }
  match @check.ValidateRejection::UnknownBase("x", "/s") {
    @check.ValidateRejection::UnknownBase(_, _) =>
      assert_true(
        @check.ValidateRejection::error_code(
          @check.ValidateRejection::UnknownBase("x", "/s"),
        )
        is None,
      )
    _ => ()
  }
  assert_eq(
    @check.ValidateRejection::error_code(
      @check.ValidateRejection::UnknownModelFileType("x", "xwf"),
    ),
    Some(@check.ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE),
  )
}

///|
test "xwf channel-gap 冻结：未注册模型文件类型 → unknown-model-file-type 显式拒绝形（xdsl.md §a 口径）" {
  assert_eq(@check.model_file_type("run.xwf"), "xwf")
  assert_eq(@check.model_file_type("/nop/_vfs/a/b.xdef"), "xdef")
  assert_eq(@check.model_file_type("noext"), "")
  // WI11 F-1 回归向量：两段 dot 语义（oracle StringHelper.fileType body
  // lastIndexOf 两点算法逐向量对齐）。
  assert_eq(@check.model_file_type("a.orm.xml"), "orm.xml")
  assert_eq(
    @check.model_file_type("demo.record-mappings.xml"),
    "record-mappings.xml",
  )
  assert_eq(@check.model_file_type("/nop/_vfs/flow/a.orm.xml"), "orm.xml")
  // ≥3 dot 判别向量（oracle=b.xml = convert 两段 dot 语义同值——WI12 F-1
  // 勘误：convert 并非「首 dot 语义」，其 pos2/pos3 两点算法与本 face 同
  // oracle StringHelper.fileType 语义，≥3 dot 基名恒同值）
  assert_eq(@check.model_file_type("x.a.b.xml"), "b.xml")
  // 单后缀不变 + 目录段 dot 边界
  assert_eq(@check.model_file_type("b.xdef"), "xdef")
  assert_eq(@check.model_file_type("code-semantics.xdef"), "xdef")
  assert_eq(@check.model_file_type("d.x/f"), "")
  // 两段语义边界（oracle pos2==0 分支）
  assert_eq(@check.model_file_type(".xdef"), "xdef")
  // 与 convert_file_type 语义巧合一致面（≤2 dot 基名；nop-record 无依赖
  // 边不可跨模块直引，按面值断言 = convert 冻结行为值——两 face 同 oracle
  // 两段 dot 语义，≤2 dot 基名恒同值）
  assert_eq(
    @check.model_file_type("demo.record-mappings.xml"),
    "record-mappings.xml",
  )
  assert_eq(
    @check.model_file_type("out.record-mappings.yaml"),
    "record-mappings.yaml",
  )
  assert_eq(@check.model_file_type("out.yaml"), "yaml")
  // validate face 集成向量：未注册多段名 → 拒绝面 fileType = 两段后缀
  // （UnknownModelFileType(file, file_type) 的第二元 = validate_channel 内
  // model_file_type(file) 产物；ValidateFileResult 信封只投影 status，故第
  // 二元经同源断言钉定 + 通道拒绝形复验）
  assert_eq(@check.model_file_type("demo.orm.xml"), "orm.xml")
  assert_eq(
    @check.ValidateRejection::error_code(
      @check.ValidateRejection::UnknownModelFileType(
        "demo.orm.xml",
        @check.model_file_type("demo.orm.xml"),
      ),
    ),
    Some(@check.ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE),
  )
  let result = @check.validate_channel(
    files=["demo.orm.xml"],
    registered_types=["xdef", "xlib"],
    load=fn(_file) { @check.ValidateOutcome::OutOk },
  )
  assert_eq(result.exit_code, 1)
  assert_true(result.files[0].status is @check.ValidateFileStatus::StatusFail)
  let result = @check.validate_channel(
    files=["flow.xwf"],
    registered_types=["xdef", "xlib"],
    load=fn(_file) { @check.ValidateOutcome::OutOk },
  )
  assert_eq(result.exit_code, 1)
  assert_true(result.files[0].status is @check.ValidateFileStatus::StatusFail)
  assert_eq(result.summary, "Validation completed: 1 of 1 file(s) failed.")
  // 拒绝码面钉定（CoreErrors.java:382；i18n en:246/zh-CN:340 = 宿主渲染）
  match
    @check.validate_channel(
      files=["flow.xwf"],
      registered_types=["xdef", "xlib"],
      load=fn(_file) { @check.ValidateOutcome::OutOk },
    ).files[0].status {
    @check.ValidateFileStatus::StatusFail => ()
    other => assert_eq("[FAIL]", @check.ValidateFileStatus::to_text(other))
  }
  assert_eq(
    @check.ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE,
    "nop.err.core.component.unknown-model-file-type",
  )
  // 成功装载形态在本通道不可达（xdsl.md §a channel-gap）——本测试族冻结的
  // 仅此拒绝形，不伪装成 DSL 语义失败，不宣称 success-load
}
