///|
/// 解析测试：自描述最小 xdef fixture + 前缀语法各形态 + 负例。
/// fixture 前缀用 "xd"（证明不依赖 "xdef:" 字面）+ 自举形态用 "xdef-meta"
/// 重映射（绑定④）。
const SCHEMA_URL = "/nop/schema/xdef.xdef"

///|
fn parse_xml(text : String) -> @xml.XNode raise {
  @xml.xnode_from_text(text~)
}

///|
fn str_of_err(e : @parse.XDefError) -> String {
  match e {
    @parse.PSyntax(m) => "PSyntax(" + m + ")"
    @parse.PRef(m) => "PRef(" + m + ")"
    @parse.PUnsupported(m) => "PUnsupported(" + m + ")"
  }
}

///|
/// 期望 PSyntax 面：其余错误码或未抛错以等值断言失配暴露。
fn expect_syntax(
  msg~ : String,
  f : () -> Unit raise @parse.XDefError,
) -> Unit raise {
  let mut caught : @parse.XDefError? = None
  f() catch {
    err => caught = Some(err)
  }
  match caught {
    Some(@parse.PSyntax(_)) => ()
    Some(other) => assert_eq(str_of_err(other), "PSyntax:" + msg)
    None => assert_eq("<none>", "PSyntax:" + msg)
  }
}

///|
test "最小业务 xdef：命名空间按 xmlns 绑定解析（前缀 xd，非 xdef 字面）" {
  let xdef = @parse.parse_definition(
    parse_xml(
      "<order x:schema=\"/nop/schema/orm/orm.xdef\" xmlns:xd=\"/nop/schema/xdef.xdef\"" +
      " xd:version=\"1.0\" xd:check-ns=\"biz\" xd:prop-ns=\"biz\" xd:default-extends=\"/nop/base.xdef\"" +
      " id=\"!string\" amount=\"int\" flag=\"bool\">" +
      "<item xd:body-type=\"map\" xd:unique-attr=\"sku\" sku=\"!string\"/>" +
      "</order>",
    ),
    schema_url=SCHEMA_URL,
  )
  assert_eq(xdef.xdef_version.unwrap(), "1.0")
  assert_eq(xdef.xdsl_schema.unwrap(), "/nop/schema/orm/orm.xdef")
  assert_eq(xdef.check_ns, ["biz"])
  assert_eq(xdef.prop_ns, ["biz"])
  assert_eq(xdef.default_extends.unwrap(), "/nop/base.xdef")
  assert_eq(xdef.root_node.tag_name, "order")
  // 根业务属性声明：mandatory 前缀派生
  let id = xdef.root_node.get_attr("id").unwrap()
  assert_true(id.is_mandatory())
  assert_eq(id.typ.unwrap().std_domain, "string")
  assert_eq(
    xdef.root_node.get_attr("amount").unwrap().typ.unwrap().std_domain,
    "int",
  )
  // 子节点声明 + body-type 三值之一
  let item = xdef.root_node.children.get("item").unwrap()
  assert_eq(item.body_type.unwrap(), @model.BodyType::Map)
  assert_eq(item.unique_attr.unwrap(), "sku")
}

///|
test "自描述 xdef：根为重映射前缀 unknown-tag（xdef-meta 形态）+ define 收集" {
  let xdef = @parse.parse_definition(
    parse_xml(
      "<xdef-meta:unknown-tag x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef-meta=\"/nop/schema/xdef.xdef\"" +
      " xdef-meta:check-ns=\"xdef\" xdef-meta:version=\"1.0\">" +
      "<xdef-meta:define xdef-meta:name=\"XDefNode\" id=\"~string\" biz-name=\"var-name\">" +
      "<xdef-meta:unknown-tag xdef-meta:ref=\"XDefNode\"/>" +
      "</xdef-meta:define>" +
      "<any-biz-tag some=\"int\"/>" +
      "</xdef-meta:unknown-tag>",
    ),
    schema_url=SCHEMA_URL,
  )
  // 根 = unknown-tag 载体（tag_name 归一 "*"）
  assert_true(xdef.root_node.is_unknown_tag())
  assert_eq(xdef.check_ns, ["xdef"])
  // define 收集 + name 面
  let d = xdef.get_define("XDefNode").unwrap()
  assert_eq(d.get_attr("id").unwrap().typ.unwrap().std_domain, "string")
  // ~deprecated 前缀
  assert_true(d.get_attr("id").unwrap().typ.unwrap().deprecated)
  // define 内嵌 <prefix:unknown-tag> 子级承载 unknown-tag 声明
  assert_true(d.allow_unknown_tag())
  // 业务子节点 any-biz-tag（根级 unknown-tag 下任意业务标签均为子声明）
  assert_true(xdef.root_node.children.get("any-biz-tag") is Some(_))
}

///|
test "前缀语法各形态：~/!/&/# 任意序 + [domain] + :options + =default 各值型" {
  // 四前缀 + domain + options + 整数默认值
  let a = @parse.parse_type_decl("~!#&int[1-10]:strict=5")
  assert_true(a.deprecated && a.mandatory && a.allow_cp_expr && a.internal)
  assert_eq(a.std_domain, "int")
  assert_eq(a.domain.unwrap(), "1-10")
  assert_eq(a.options.unwrap(), "strict")
  assert_eq(a.default_value.unwrap(), @value.VInt(5L))
  // 前缀换序（上游 tryConsume 循环任序）
  let b = @parse.parse_type_decl("!~boolean")
  assert_true(b.mandatory && b.deprecated)
  assert_eq(b.std_domain, "boolean")
  // 字符串默认值（带空白引号 / 裸词）
  assert_eq(
    @parse.parse_type_decl("string=\"hello world\"").default_value.unwrap(),
    @value.VStr("hello world"),
  )
  assert_eq(
    @parse.parse_type_decl("string=abc").default_value.unwrap(),
    @value.VStr("abc"),
  )
  // null / bool 默认值
  assert_eq(
    @parse.parse_type_decl("int=null").default_value.unwrap(),
    @value.VNull,
  )
  assert_eq(
    @parse.parse_type_decl("bool=true").default_value.unwrap(),
    @value.VBool(true),
  )
  // @attr: 默认属性名族
  let c = @parse.parse_type_decl("def-type=@attr:name,label")
  assert_eq(c.default_attr_names, ["name", "label"])
  // 小数默认值（VDec 十进值面）
  assert_eq(
    @parse.parse_type_decl("number=1.5").default_value.unwrap(),
    @value.VDec(@value.dec_parse("1.5").unwrap()),
  )
}

///|
test "负例：无 xmlns 绑定 → PSyntax（绑定④ fail-loud）" {
  let node = parse_xml("<order id=\"string\"/>")
  expect_syntax(msg="no binding", fn() raise @parse.XDefError {
    let _ = @parse.parse_definition(node, schema_url=SCHEMA_URL)
  })
}

///|
test "负例：body-type 越界值（element/value/none 非 BodyType 三值）" {
  let node = parse_xml(
    "<o xmlns:xd=\"/nop/schema/xdef.xdef\"><i xd:body-type=\"element\"/></o>",
  )
  expect_syntax(msg="body-type", fn() raise @parse.XDefError {
    let _ = @parse.parse_definition(node, schema_url=SCHEMA_URL)
  })
}

///|
test "负例：default-override 越界值（8 值之外）" {
  let node = parse_xml(
    "<o xmlns:xd=\"/nop/schema/xdef.xdef\"><i xd:default-override=\"merge-only\"/></o>",
  )
  expect_syntax(msg="override", fn() raise @parse.XDefError {
    let _ = @parse.parse_definition(node, schema_url=SCHEMA_URL)
  })
}

///|
test "负例：类型声明语法残缺（空 std domain / 缺 ] / 尾随输入 / 坏默认值）" {
  expect_syntax(msg="empty domain", fn() raise @parse.XDefError {
    let _ = @parse.parse_type_decl("!")
  })
  expect_syntax(msg="missing ]", fn() raise @parse.XDefError {
    let _ = @parse.parse_type_decl("int[1")
  })
  expect_syntax(msg="trailing", fn() raise @parse.XDefError {
    let _ = @parse.parse_type_decl("int x")
  })
  expect_syntax(msg="bad default", fn() raise @parse.XDefError {
    let _ = @parse.parse_type_decl("int=1x")
  })
}

///|
test "负例：重复业务子声明 → PSyntax（上游 ERR_XDEF_DUPLICATE_CHILD 面）" {
  let node = parse_xml(
    "<o xmlns:xd=\"/nop/schema/xdef.xdef\"><i name=\"string\"/><i age=\"int\"/></o>",
  )
  expect_syntax(msg="dup child", fn() raise @parse.XDefError {
    let _ = @parse.parse_definition(node, schema_url=SCHEMA_URL)
  })
}

///|
test "负例：check 规则缺 id / scope 越界" {
  let node = parse_xml(
    "<o xmlns:xd=\"/nop/schema/xdef.xdef\"><xd:check-mutex select=\"i\" props=\"a,b\"/></o>",
  )
  expect_syntax(msg="no id", fn() raise @parse.XDefError {
    let _ = @parse.parse_definition(node, schema_url=SCHEMA_URL)
  })
  let node2 = parse_xml(
    "<o xmlns:xd=\"/nop/schema/xdef.xdef\"><xd:check-unique id=\"u\" select=\"i\" xd:scope=\"everything\"/></o>",
  )
  expect_syntax(msg="bad scope", fn() raise @parse.XDefError {
    let _ = @parse.parse_definition(node2, schema_url=SCHEMA_URL)
  })
}

///|
test "check 族五表 + def-type 解析（文档级约束全字段面）" {
  let xdef = @parse.parse_definition(
    parse_xml(
      "<o xmlns:xd=\"/nop/schema/xdef.xdef\">" +
      "<xd:check-unique id=\"u1\" select=\"order/item\" prop=\"sku\" xd:scope=\"siblings\" errorCode=\"E-DUP\"/>" +
      "<xd:check-ref id=\"r1\" select=\"order/item\" prop=\"owner\" targetSelect=\"/users/user\" targetProp=\"id\" keyProp=\"ownerId\" disallowSelf=\"true\"/>" +
      "<xd:check-mutex id=\"m1\" select=\"order\" props=\"a,b\" atLeastOne=\"true\"/>" +
      "<xd:check-require id=\"q1\" select=\"order\" condition=\"@mode\" requiredProps=\"refundAccount\" forbiddenProps=\"cash\"/>" +
      "<xd:def-type name=\"Amount\" min=\"0\" max=\"100\" minItems=\"1\" maxItems=\"9\" minLength=\"2\" maxLength=\"8\" pattern=\"^A\" dict=\"amount-dict\"/>" +
      "</o>",
    ),
    schema_url=SCHEMA_URL,
  )
  assert_eq(xdef.check_uniques.length(), 1)
  let u = xdef.check_uniques[0]
  assert_eq(u.id, "u1")
  assert_eq(u.scope, @model.CheckScope::ScopeSiblings)
  assert_eq(u.prop.unwrap(), "sku")
  assert_eq(u.error_code.unwrap(), "E-DUP")
  assert_eq(xdef.check_refs.length(), 1)
  let r = xdef.check_refs[0]
  assert_eq(r.target_select.unwrap(), "/users/user")
  assert_eq(r.target_prop.unwrap(), "id")
  assert_eq(r.key_prop.unwrap(), "ownerId")
  assert_true(r.disallow_self)
  assert_eq(xdef.check_mutexs.length(), 1)
  assert_eq(xdef.check_mutexs[0].props, ["a", "b"])
  assert_true(xdef.check_mutexs[0].at_least_one)
  assert_eq(xdef.check_requires.length(), 1)
  assert_eq(xdef.check_requires[0].condition.unwrap(), "@mode")
  assert_eq(xdef.check_requires[0].required_props, ["refundAccount"])
  assert_eq(xdef.check_requires[0].forbidden_props, ["cash"])
  assert_eq(xdef.def_types.length(), 1)
  let t = xdef.def_types[0]
  assert_eq(t.name, "Amount")
  assert_eq(t.min.unwrap(), 0.0)
  assert_eq(t.max.unwrap(), 100.0)
  assert_eq(t.min_items.unwrap(), 1)
  assert_eq(t.max_length.unwrap(), 8)
  assert_eq(t.pattern.unwrap(), "^A")
  assert_eq(t.dict.unwrap(), "amount-dict")
}

///|
test "refSchemas 收集：外部路径入集、本地 #Name 不入集（XDefRefResolver 面）" {
  let xdef = @parse.parse_definition(
    parse_xml(
      "<o xmlns:xd=\"/nop/schema/xdef.xdef\">" +
      "<ext xd:ref=\"/nop/schema/other.xdef#Item\"/>" +
      "<local xd:ref=\"XDefNode\"/>" +
      "</o>",
    ),
    schema_url=SCHEMA_URL,
  )
  assert_eq(xdef.all_ref_schemas, ["/nop/schema/other.xdef#Item"])
  let xdef2 = @parse.parse_definition(
    parse_xml(
      "<o xmlns:xd=\"/nop/schema/xdef.xdef\"><ext xd:ref=\"/nop/schema/other.xdef\"/></o>",
    ),
    schema_url=SCHEMA_URL,
  )
  assert_eq(xdef2.all_ref_schemas, ["/nop/schema/other.xdef"])
}

///|
test "unknown-attr 声明承载 + xdef:value 叶子声明（解析面）" {
  let xdef = @parse.parse_definition(
    parse_xml(
      "<o xmlns:xd=\"/nop/schema/xdef.xdef\" xd:unknown-attr=\"!meta-string\" xd:value=\"string\"/>",
    ),
    schema_url=SCHEMA_URL,
  )
  let ua = xdef.root_node.unknown_attr.unwrap()
  assert_eq(ua.std_domain, "meta-string")
  assert_true(ua.mandatory)
  assert_eq(xdef.root_node.value_decl.unwrap().std_domain, "string")
}
