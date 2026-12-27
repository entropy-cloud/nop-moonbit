///|
/// 端到端测试矩阵：最小 xdef fixture → 实例通过/失败用例（check 五族 +
/// std-domain 最小子集 + unknown 策略 + collect-all 点分路径）。
const SCHEMA_URL = "/nop/schema/xdef.xdef"

///|
/// 最小业务 xdef fixture（前缀 xd —— 命名空间绑定注入，无 xdef: 字面）。
fn order_xdef() -> @model.XDefinition raise @parse.XDefError {
  let root = @xml.xnode_from_text(
    text="<order x:schema=\"/nop/schema/orm/orm.xdef\" xmlns:xd=\"/nop/schema/xdef.xdef\"" +
      " xd:check-ns=\"biz\" id=\"!string\" amount=\"int\" flag=\"bool\">" +
      "<item xd:body-type=\"list\" xd:unique-attr=\"sku\" sku=\"!string\" qty=\"int\"/>" +
      "<xd:check-unique id=\"u1\" select=\"item\" prop=\"sku\"/>" +
      "<xd:check-mutex id=\"m1\" select=\"order\" props=\"flag,cash\" atLeastOne=\"true\"/>" +
      "<xd:check-require id=\"q1\" select=\"order\" condition=\"mode=refund\" requiredProps=\"refundAccount\"/>" +
      "<xd:check-ref id=\"r1\" select=\"item\" prop=\"sku\" targetSelect=\"/inv/stock\" targetProp=\"sku\"/>" +
      "<xd:def-type name=\"Amount\" min=\"0\" max=\"100\"/>" +
      "</order>",
  ) catch {
    _ => abort("fixture xml invalid")
  }
  return @parse.parse_definition(root, schema_url=SCHEMA_URL)
}

///|
/// 注入 stub：外部 schema registry（记录装载路径）。
struct StubRegistry {
  loaded : Array[String]
}

///|
pub impl @check.RefSchemaRegistry for StubRegistry with fn load_schema(
  self,
  path~,
) -> @model.XDefinition raise @parse.XDefError {
  self.loaded.push(path)
  // 装载失败面：未知路径归 PRef（上游 ERR_XDEF_UNKNOWN_DEFINITION_REF 面）
  if path == "/missing.xdef" {
    raise @parse.XDefError::PRef("unknown schema <" + path + ">")
  }
  let node = @xml.xnode_from_text(
    text="<other xmlns:xd=\"/nop/schema/xdef.xdef\" name=\"string\"/>",
  ) catch {
    _ => abort("stub xml invalid")
  }
  @parse.parse_definition(node, schema_url=SCHEMA_URL)
}

///|
/// 注入 stub：引用索引（白名单面）。
struct StubRefIndex {
  known : Array[String]
}

///|
pub impl @check.RefIndex for StubRefIndex with fn lookup(
  self,
  target_select~,
  target_prop~,
  key~,
) -> Bool {
  let _ = target_select
  let _ = target_prop
  for k in self.known {
    if k == key {
      return true
    }
  }
  false
}

///|
/// 注入 stub：condition 求值器（condition=="mode=refund" 时读 ctx 标记）。
struct StubCond {
  refund : Bool
}

///|
fn eval_cond(stub : StubCond, c : String) -> Bool {
  if c == "mode=refund" {
    return stub.refund
  }
  false
}

///|
fn stub_ref_index() -> StubRefIndex {
  { known: [], }
}

///|
fn stub_registry() -> StubRegistry {
  { loaded: [], }
}

///|
fn default_domains() -> @check.StdDomainRegistry {
  @check.StdDomainRegistry::new(handlers=[
    @check.StringDomain::new(),
    @check.IntDomain::new(),
    @check.BoolDomain::new(),
  ])
}

///|
fn validate(
  inst~ : String,
  compiled~ : @check.CompiledXDef,
) -> @validate.ValidationCollector raise {
  let c = @validate.ValidationCollector::new()
  let idx : StubRefIndex = { known: ["A1"], }
  let cond : StubCond = { refund: false, }
  @check.validate_instance(
    @xml.xnode_from_text(text=inst),
    compiled,
    collector=c,
    domains=default_domains(),
    refs=idx,
    condition_eval=fn(c) { eval_cond(cond, c) },
  )
  c
}

///|
fn compile() -> @check.CompiledXDef raise {
  let stub : StubRegistry = { loaded: [], }
  @check.compile(order_xdef(), registry=stub)
}

///|
test "端到端 pass：合法实例零错误" {
  let compiled = compile()
  assert_true(compiled.ready)
  let c = validate(
    inst="<order id=\"A1\" amount=\"3\" flag=\"true\"/>",
    compiled~,
  )
  assert_eq(c.error_count(), 0)
}

///|
test "required 面：mandatory 属性缺失收集（点分路径）" {
  let compiled = compile()
  let c = validate(inst="<order amount=\"1\" flag=\"false\"/>", compiled~)
  assert_eq(c.error_count(), 1)
  assert_eq(c.all_errors()[0].code, "required")
  assert_eq(c.all_errors()[0].path, "order.id")
}

///|
test "std-domain 最小子集：int/bool 值域失败 + string 放行" {
  let compiled = compile()
  let c = validate(
    inst="<order id=\"A1\" amount=\"abc\" flag=\"yes\"/>",
    compiled~,
  )
  assert_eq(c.error_count(), 2)
  assert_eq(c.all_errors()[0].code, "std-domain")
  assert_eq(c.all_errors()[0].path, "order.amount")
  assert_eq(c.all_errors()[1].code, "std-domain")
  assert_eq(c.all_errors()[1].path, "order.flag")
}

///|
test "unknown-attr/tag 策略：未声明且无 unknown 面 → 错误（check-ns 优先）" {
  let compiled = compile()
  let c = validate(
    inst="<order id=\"A1\" amount=\"1\" flag=\"true\" cash=\"x\" extra=\"1\" biz:meta=\"1\"><ghost/></order>",
    compiled~,
  )
  // cash/extra = 未声明业务属性（无 unknown-attr 面）→ unknown-attr；
  // biz:meta = check-ns 前缀必须显式声明；ghost = 未声明子节点 → unknown-tag
  // flag=true + cash 同现 → 文档级 mutex 亦触发（collect-all 全收）
  assert_eq(c.error_count(), 5)
  assert_eq(c.all_errors()[0].code, "unknown-attr")
  assert_eq(c.all_errors()[1].code, "unknown-attr")
  assert_eq(c.all_errors()[2].code, "check-ns-undeclared")
  assert_eq(c.all_errors()[3].code, "unknown-tag")
  assert_eq(c.all_errors()[4].code, "check-mutex")
}

///|
test "check-unique：list body 下同标签兄弟重复 key 收集" {
  let compiled = compile()
  let c = validate(
    inst="<order id=\"A1\" amount=\"1\" flag=\"false\"><item sku=\"A1\"/><item sku=\"A1\"/></order>",
    compiled~,
  )
  // 注入 RefIndex 白名单含 A1 → check-ref 全命中；唯一性两层面各报一次
  // （node 级 unique-attr@order.item.sku + doc 级 check-unique@item.sku）
  assert_eq(c.error_count(), 2)
  assert_eq(c.all_errors()[0].code, "unique-attr")
  assert_eq(c.all_errors()[1].code, "check-unique")
  assert_eq(c.all_errors()[1].path, "item.sku")
}

///|
test "node 级 unique-attr：子声明 unique-attr 重复收集" {
  let compiled = compile()
  let c = validate(
    inst="<order id=\"A1\" amount=\"1\" flag=\"false\"><item sku=\"A1\"/><item sku=\"A1\"/></order>",
    compiled~,
  )
  // node 级 unique-attr（父走查面）与 doc 级 check-unique 同键重复各报一次
  assert_eq(c.error_count(), 2)
  assert_eq(c.all_errors()[0].code, "unique-attr")
  assert_eq(c.all_errors()[1].code, "check-unique")
}

///|
test "check-mutex：互斥同现 / atLeastOne 全缺 收集" {
  let compiled = compile()
  let c1 = validate(
    inst="<order id=\"A1\" amount=\"1\" flag=\"true\" cash=\"x\"/>",
    compiled~,
  )
  // cash 未声明 → unknown-attr；flag 与 cash 同现 → 互斥违例
  // （flag 单现 atLeastOne 满足、condition 未触发、无子节点、无 unique 面）
  assert_eq(c1.error_count(), 2)
  assert_eq(c1.all_errors()[0].code, "unknown-attr")
  assert_eq(c1.all_errors()[1].code, "check-mutex")
  // flag=false 且 cash 缺 → atLeastOne 违例
  let c2 = validate(inst="<order id=\"A1\" amount=\"1\"/>", compiled~)
  // flag 属性整体缺失 → atLeastOne 违例（上游 presence = 属性文本非空实态）
  assert_eq(c2.error_count(), 1)
  assert_eq(c2.all_errors()[0].code, "check-mutex")
}

///|
test "check-require：condition 触发时 requiredProps 缺失收集 + 未触发跳过" {
  let compiled = compile()
  // condition 触发（求值器 stub：mode=refund → true）且 refundAccount 缺失
  let c1 = @validate.ValidationCollector::new()
  let idx1 : StubRefIndex = { known: ["A1"], }
  let cond_on : StubCond = { refund: true, }
  @check.validate_instance(
    @xml.xnode_from_text(text="<order id=\"A1\" amount=\"1\" flag=\"false\"/>"),
    compiled,
    collector=c1,
    domains=default_domains(),
    refs=idx1,
    condition_eval=fn(c) { eval_cond(cond_on, c) },
  )
  assert_eq(c1.error_count(), 1)
  assert_eq(c1.all_errors()[0].code, "check-require")
  assert_eq(c1.all_errors()[0].path, "order.refundAccount")
  // condition 未触发（缺省求值器）→ 同实例零 require 面
  let c2 = validate(
    inst="<order id=\"A1\" amount=\"1\" flag=\"false\"/>",
    compiled~,
  )
  assert_eq(c2.error_count(), 0)
}

///|
test "check-ref：注入 RefIndex 未命中收集 + 命中放行" {
  let compiled = compile()
  let c = validate(
    inst="<order id=\"A1\" amount=\"1\" flag=\"false\"><item sku=\"ZZ\"/><item sku=\"A1\"/></order>",
    compiled~,
  )
  let mut ref_errors = 0
  for e in c.all_errors() {
    if e.code == "check-ref" {
      ref_errors = ref_errors + 1
    }
  }
  assert_eq(ref_errors, 1)
}

///|
test "def-type 面：min/max 越界收集（xdef:value 声明值域）" {
  let xdef = @parse.parse_definition(
    @xml.xnode_from_text(
      text="<o xmlns:xd=\"/nop/schema/xdef.xdef\" xd:value=\"def-type[Amount]\">" +
        "<xd:def-type name=\"Amount\" min=\"0\" max=\"100\"/>" +
        "</o>",
    ),
    schema_url=SCHEMA_URL,
  )
  let compiled = @check.compile(xdef, registry=stub_registry())
  let c = @validate.ValidationCollector::new()
  @check.validate_instance(
    @xml.xnode_from_text(text="<o>200</o>"),
    compiled,
    collector=c,
    domains=default_domains(),
    refs=stub_ref_index(),
    condition_eval=fn(_) { true },
  )
  assert_eq(c.error_count(), 1)
  assert_eq(c.all_errors()[0].code, "def-type-max")
  // 下界违例
  let c2 = @validate.ValidationCollector::new()
  @check.validate_instance(
    @xml.xnode_from_text(text="<o>-5</o>"),
    compiled,
    collector=c2,
    domains=default_domains(),
    refs=stub_ref_index(),
    condition_eval=fn(_) { true },
  )
  assert_eq(c2.error_count(), 1)
  assert_eq(c2.all_errors()[0].code, "def-type-min")
}

///|
test "body type 面：union 超一子节点 + map 重复子标签 收集" {
  let xdef = @parse.parse_definition(
    @xml.xnode_from_text(
      text="<o xmlns:xd=\"/nop/schema/xdef.xdef\">" +
        "<u xd:body-type=\"union\"><a/><b/></u>" +
        "<m xd:body-type=\"map\"><x v=\"int\"/></m>" +
        "</o>",
    ),
    schema_url=SCHEMA_URL,
  )
  let compiled = @check.compile(xdef, registry=stub_registry())
  let c = @validate.ValidationCollector::new()
  @check.validate_instance(
    @xml.xnode_from_text(
      text="<o><u><a/><b/></u><m><x v=\"1\"/><x v=\"2\"/></m></o>",
    ),
    compiled,
    collector=c,
    domains=default_domains(),
    refs=stub_ref_index(),
    condition_eval=fn(_) { true },
  )
  assert_eq(c.error_count(), 2)
  assert_eq(c.all_errors()[0].code, "union-cardinality")
  assert_eq(c.all_errors()[0].path, "o.u")
  assert_eq(c.all_errors()[1].code, "map-duplicate-child")
  assert_eq(c.all_errors()[1].path, "o.m.x")
}

///|
test "compile：本地引用命中放行 + 未命中 PRef + 外部路径经注入 registry 装载" {
  let xdef_local = @parse.parse_definition(
    @xml.xnode_from_text(
      text="<o xmlns:xd=\"/nop/schema/xdef.xdef\">" +
        "<xd:define xd:name=\"Item\" sku=\"string\"/>" +
        "<i xd:ref=\"Item\"/>" +
        "</o>",
    ),
    schema_url=SCHEMA_URL,
  )
  let stub : StubRegistry = { loaded: [], }
  let compiled = @check.compile(xdef_local, registry=stub)
  assert_true(compiled.ready)
  assert_eq(compiled.external_schemas.length(), 0)
  // 本地未命中 → PRef
  let xdef_bad = @parse.parse_definition(
    @xml.xnode_from_text(
      text="<o xmlns:xd=\"/nop/schema/xdef.xdef\"><i xd:ref=\"Missing\"/></o>",
    ),
    schema_url=SCHEMA_URL,
  )
  let mut caught : @parse.XDefError? = None
  try {
    let _ = @check.compile(xdef_bad, registry=stub)
  } catch {
    e => caught = Some(e)
  }
  assert_true(caught is Some(@parse.PRef(_)))
  // 外部路径 → registry 装载记录
  let xdef_ext = @parse.parse_definition(
    @xml.xnode_from_text(
      text="<o xmlns:xd=\"/nop/schema/xdef.xdef\"><i xd:ref=\"/nop/schema/other.xdef#Item\"/></o>",
    ),
    schema_url=SCHEMA_URL,
  )
  let compiled_ext = @check.compile(xdef_ext, registry=stub)
  assert_eq(compiled_ext.external_schemas.length(), 1)
  assert_true(compiled_ext.def.is_ref_to("/nop/schema/other.xdef#Item"))
}

///|
test "compile：registry 装载失败 → PRef 归一" {
  let xdef = @parse.parse_definition(
    @xml.xnode_from_text(
      text="<o xmlns:xd=\"/nop/schema/xdef.xdef\"><i xd:ref=\"/missing.xdef\"/></o>",
    ),
    schema_url=SCHEMA_URL,
  )
  let mut caught : @parse.XDefError? = None
  try {
    let _ = @check.compile(xdef, registry=stub_registry())
  } catch {
    e => caught = Some(e)
  }
  match caught {
    Some(@parse.PRef(_)) => ()
    other => assert_eq("@PRef", str_of(other))
  }
}

///|
fn str_of(e : @parse.XDefError?) -> String {
  match e {
    Some(@parse.PRef(_)) => "@PRef"
    Some(@parse.PSyntax(_)) => "@PSyntax"
    Some(@parse.PUnsupported(_)) => "@PUnsupported"
    None => "none"
  }
}

///|
test "collect-all：多族错误一次收集 + 错误结构三字段面" {
  let compiled = compile()
  let c = validate(
    inst="<order amount=\"xyz\" flag=\"no\"><ghost bad=\"1\"/></order>",
    compiled~,
  )
  assert_true(c.error_count() >= 4)
  for e in c.all_errors() {
    assert_true(e.path != "" || e.code == "root-tag")
    assert_true(e.message != "")
  }
  assert_eq(c.error_count(), c.all_errors().length())
  assert_true(c.has_errors())
  assert_false(c.is_fail_fast())
}
