///|
/// Test helper: set `text` at a `/outputs/0/...`-style pointer (single
/// index path, test-surface only).
fn json_set_text(root : Json, text : String, pointer : String) -> Json {
  match root {
    Json::Object(m) => {
      if pointer == "/outputs/0/text" {
        let outs = match m.get("outputs") {
          Some(Json::Array(items)) => items
          _ => abort("expected outputs array")
        }
        if outs.length() != 1 {
          abort("expected single output")
        }
        match outs[0] {
          Json::Object(e) => e.set("text", Json::string(text))
          _ => abort("expected output object")
        }
      }
      root
    }
    _ => abort("expected envelope object")
  }
}

/// WI9 `cli:convert` adapter 契约向量：4 冻结 case 形内联镜像（inputs/
/// expected 逐字节取自 nop-compat/suite/cases/cli/convert/，suite v1.1.0
/// digest 65e812b8…），信封对照经 runner core `json_normalized_excluding`
/// 复用（零比较器重实现），sha256 钉值与冻结 expected 一致。证据等级：
/// 3 成功形 = [V]；1 拒绝形 = [V]（D-17：字面 FQCN 行 = 外部可观察信封
/// parity，非 Java 异常语义）；负例（params 形缺口 / 拒绝信封形）+
/// envelope 形断言 = [V driver §b] / [U 标注项]。

///|
test "cli.convert: frozen record-mapping-xml-to-yaml envelope mirror" {
  let files : Map[String, String] = Map::from_array([
    ("input/demo.record-mappings.xml", xml_input),
  ])
  let params : Json = @json.parse("{\"to\":\"out.record-mappings.yaml\"}")
  let out = match
    dispatch(convert_driver(), {
      surface: "cli",
      feature: "convert",
      action: "cli.convert",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  // text 注入：expected JSON 以 text:null 占位再经 json_set_text 注入
  // 冻结 bytes（sha256 钉值断言独立成立），比较经 json_normalized_excluding
  // 复用。
  let expected_with_text = json_set_text(
    @json.parse(
      "{\"exitCode\":0,\"errorMessage\":null,\"errorCodes\":[],\"outputs\":[{\"file\":\"out.record-mappings.yaml\",\"sha256\":\"41721c5832152c9b7e6f3a85822f4519bf994cea97235e368f145738e01a55a2\",\"text\":null}]}",
    ),
    yaml_input,
    "/outputs/0/text",
  )
  match json_normalized_excluding(out.body, expected_with_text, []) {
    Ok(true) => ()
    Ok(false) => abort("frozen record-mapping-xml-to-yaml envelope mismatch")
    Err(e) => abort("comparator error: \{e}")
  }
  assert_json_str(
    out.body,
    "/outputs/0/sha256",
    "41721c5832152c9b7e6f3a85822f4519bf994cea97235e368f145738e01a55a2",
  )
}

///|
test "cli.convert: frozen record-mapping-yaml-to-xml envelope mirror" {
  let files : Map[String, String] = Map::from_array([
    ("input/demo.record-mappings.yaml", yaml_input),
  ])
  let params : Json = @json.parse("{\"to\":\"out.record-mappings.xml\"}")
  let out = match
    dispatch(convert_driver(), {
      surface: "cli",
      feature: "convert",
      action: "cli.convert",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let expected_with_text = json_set_text(
    @json.parse(
      "{\"exitCode\":0,\"errorMessage\":null,\"errorCodes\":[],\"outputs\":[{\"file\":\"out.record-mappings.xml\",\"sha256\":\"bd0478660107182edbc60dfcb4cdf6744a86f9b7cf7c5860142319be6a6873fb\",\"text\":null}]}",
    ),
    xml_expected,
    "/outputs/0/text",
  )
  match json_normalized_excluding(out.body, expected_with_text, []) {
    Ok(true) => ()
    Ok(false) => abort("frozen record-mapping-yaml-to-xml envelope mismatch")
    Err(e) => abort("comparator error: \{e}")
  }
  assert_json_str(
    out.body,
    "/outputs/0/sha256",
    "bd0478660107182edbc60dfcb4cdf6744a86f9b7cf7c5860142319be6a6873fb",
  )
}

///|
test "cli.convert: frozen dict-yaml-to-xml envelope mirror" {
  let files : Map[String, String] = Map::from_array([
    ("input/export-status.dict.yaml", dict_yaml_input),
  ])
  let params : Json = @json.parse("{\"to\":\"out.dict.xml\"}")
  let out = match
    dispatch(convert_driver(), {
      surface: "cli",
      feature: "convert",
      action: "cli.convert",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let expected_with_text = json_set_text(
    @json.parse(
      "{\"exitCode\":0,\"errorMessage\":null,\"errorCodes\":[],\"outputs\":[{\"file\":\"out.dict.xml\",\"sha256\":\"6237e43077830ae8df4649dba2e6f8d22fae2637ff8fa05bb1f51e688e783861\",\"text\":null}]}",
    ),
    dict_xml_expected,
    "/outputs/0/text",
  )
  match json_normalized_excluding(out.body, expected_with_text, []) {
    Ok(true) => ()
    Ok(false) => abort("frozen dict-yaml-to-xml envelope mismatch")
    Err(e) => abort("comparator error: \{e}")
  }
  assert_json_str(
    out.body,
    "/outputs/0/sha256",
    "6237e43077830ae8df4649dba2e6f8d22fae2637ff8fa05bb1f51e688e783861",
  )
}

///|
test "cli.convert: frozen unsupported-target-format reject mirror" {
  let files : Map[String, String] = Map::from_array([
    ("input/code-semantics.xdef", "<code-semantics/>"),
  ])
  let params : Json = @json.parse("{\"to\":\"out.json\"}")
  let out = match
    dispatch(convert_driver(), {
      surface: "cli",
      feature: "convert",
      action: "cli.convert",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let expected : Json = @json.parse(
    "{\"exitCode\":1,\"errorMessage\":\"java.lang.IllegalArgumentException: unsupported transformation from xdef to json\",\"errorCodes\":[],\"outputs\":[]}",
  )
  match json_normalized_excluding(out.body, expected, []) {
    Ok(true) => ()
    Ok(false) => abort("frozen unsupported-target-format envelope mismatch")
    Err(e) => abort("comparator error: \{e}")
  }
}

///|
/// 负例：entry 缺省/歧义 = typed Err（never silent pick）[U request-shape
/// gap]；双转确定性经 adapter 信封 sha256 一致断言 [V driver §a]。
test "cli.convert: request-shape negatives + determinism" {
  let files : Map[String, String] = Map::from_array([
    ("input/a.record-mappings.xml", "<definitions/>"),
    ("input/b.record-mappings.xml", "<definitions/>"),
  ])
  let params : Json = @json.parse("{\"to\":\"out.record-mappings.yaml\"}")
  let r = dispatch(convert_driver(), {
    surface: "cli",
    feature: "convert",
    action: "cli.convert",
    params,
    files,
  })
  match r {
    Err(_) => ()
    Ok(_) => abort("expected ambiguous-entry typed Err")
  }
  let files1 : Map[String, String] = Map::from_array([
    ("input/demo.record-mappings.xml", xml_input),
  ])
  let p1 : Json = @json.parse("{\"to\":\"out.record-mappings.yaml\"}")
  let o1 = match
    dispatch(convert_driver(), {
      surface: "cli",
      feature: "convert",
      action: "cli.convert",
      params: p1,
      files: files1,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let o2 = match
    dispatch(convert_driver(), {
      surface: "cli",
      feature: "convert",
      action: "cli.convert",
      params: p1,
      files: files1,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  assert_eq(o1.body, o2.body)
  let out1 = match
    dispatch(convert_driver(), {
      surface: "cli",
      feature: "convert",
      action: "cli.convert",
      params: @json.parse("{\"to\":\"out.record-mappings.xml\"}"),
      files: Map::from_array([("input/demo.record-mappings.yaml", yaml_input)]),
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let out2 = match
    dispatch(convert_driver(), {
      surface: "cli",
      feature: "convert",
      action: "cli.convert",
      params: @json.parse("{\"to\":\"out.record-mappings.xml\"}"),
      files: Map::from_array([("input/demo.record-mappings.yaml", yaml_input)]),
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  assert_eq(out1.body, out2.body)
}

///|
let xml_input : String =
  #|<definitions x:schema="/nop/schema/record/record-mappings.xdef" xmlns:x="/nop/schema/xdsl.xdef" x:dump="true">
  #|
  #|    <x:post-extends>
  #|        <record-mapping-gen:GenReverseMappings
  #|                xpl:lib="/nop/record/xlib/record-mapping-gen.xlib"/>
  #|    </x:post-extends>
  #|
  #|    <mapping name="Type1_to_Type2">
  #|        <fields>
  #|            <field from="field1" mandatory="true" name="base.name1">
  #|                <schema stdDomain="xml-name"/>
  #|            </field>
  #|            <field from="sub.field2" mandatory="true" name="ext.name2">
  #|                <schema/>
  #|            </field>
  #|            <field defaultValue="123" from="sub.field3" mandatory="true" name="ext.name3" type="Integer">
  #|                <schema/>
  #|            </field>
  #|            <field from="field4" name="name4">
  #|                <schema/>
  #|            </field>
  #|            <field from="listB" itemMapping="Item_to_Test" name="listA">
  #|                <schema/>
  #|            </field>
  #|            <field from="mapB" itemMapping="Item_to_Test" name="mapA">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldTest">
  #|        <patternFields>
  #|            <patternField id="user_age_pattern" fromPattern="user_age" to="age"/>
  #|            <patternField id="user_name_pattern" fromPattern="user_{name}" to="name"/>
  #|            <patternField id="item_code_pattern" fromPattern="item_{code}" to="code"/>
  #|            <patternField id="data_field_pattern" fromPattern="data_{field}" to="${field}"/>
  #|            <patternField id="ignore_pattern" fromPattern="temp_*" ignore="true"/>
  #|            <patternField id="default_pattern" fromPattern="*" to="anyField"/>
  #|        </patternFields>
  #|    </mapping>
  #|    
  #|    <!-- Test for to expression evaluation with variable interpolation -->
  #|    <mapping name="PatternFieldTestWithToExpression">
  #|        <patternFields>
  #|            <patternField id="user_prop_pattern" fromPattern="user.{prop}" to="${prop}"/>
  #|        </patternFields>
  #|    </mapping>
  #|    
  #|    <!-- Test for nested object mapping -->
  #|    <mapping name="PatternFieldTestWithNested">
  #|        <patternFields>
  #|            <patternField id="nested_pattern" fromPattern="{field}" to="user.${field}">
  #|            </patternField>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldTestWithWhen">
  #|        <patternFields>
  #|            <patternField id="when_pattern" fromPattern="data_{field}" to="${field}">
  #|                <when><![CDATA[source[sourceFieldName] != null]]></when>
  #|            </patternField>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldTestWithVirtual">
  #|        <patternFields>
  #|            <patternField id="total_virtual" to="${'total'}">
  #|                <computeExpr>source.amount * source.price</computeExpr>
  #|            </patternField>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="Item_to_Test">
  #|        <fields>
  #|            <field from="c" mandatory="true" name="a">
  #|                <schema/>
  #|            </field>
  #|            <field from="d" mandatory="true" name="b">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="ItemPass_to_Test">
  #|        <fields>
  #|            <field from="c" name="c">
  #|                <schema/>
  #|            </field>
  #|            <field from="d" name="d">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="DictFieldTest">
  #|        <fields>
  #|            <field from="status" name="status">
  #|                <schema dict="test-status"/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="FlattenToTest">
  #|        <fields>
  #|            <field from="listB" flattenTo="true" itemMapping="Item_to_Test" name="listA">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="FlattenRoundTripTest">
  #|        <fields>
  #|            <field from="items" flattenFrom="true" flattenTo="true" itemMapping="ItemPass_to_Test" name="items">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="NewItemExprTest">
  #|        <fields>
  #|            <field from="items" itemMapping="EmptyItemMapping" name="items">
  #|                <schema/>
  #|                <newItemExpr>target != null</newItemExpr>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="EmptyItemMapping">
  #|        <fields/>
  #|    </mapping>
  #|
  #|    <mapping name="IgnoreWhenEmptyNestedTest">
  #|        <fields>
  #|            <field from="nested" ignoreWhenEmpty="true" mapping="NestedMapping" name="nested">
  #|                <schema/>
  #|            </field>
  #|            <field from="mandatoryNested" ignoreWhenEmpty="true" mandatory="true" mapping="NestedMapping" name="mandatoryNested">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="NestedMapping">
  #|        <fields>
  #|            <field from="x" name="x">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdWhenFalseTest">
  #|        <fields>
  #|            <field from="name" mandatory="true" name="name">
  #|                <schema/>
  #|            </field>
  #|            <field from="status" mandatory="true" name="status">
  #|                <schema/>
  #|                <when>false</when>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdNullFieldTest">
  #|        <fields>
  #|            <field from="name" mandatory="true" name="name">
  #|                <schema/>
  #|            </field>
  #|            <field from="desc" name="desc">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdIgnoreUnknownTest">
  #|        <fields>
  #|            <field from="name" mandatory="true" name="name">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdIgnoreUnknownTestLoose" ignoreUnknownFields="true">
  #|        <fields>
  #|            <field from="name" mandatory="true" name="name">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldDefaultTest">
  #|        <patternFields>
  #|            <patternField defaultValue="0" fromPattern="user_age" id="user_age_pattern_default" to="age" type="Integer"/>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternWithPathFieldTest">
  #|        <fields>
  #|            <field from="sub.field2" mandatory="true" name="ext.name2">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|        <patternFields>
  #|            <patternField fromPattern="sub*" id="sub_pattern" to="anyField"/>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="RevGenTestSource_to_RevGenTestTarget">
  #|        <fields>
  #|            <field from="flatIn" flattenFrom="true" itemMapping="ItemPass_to_Test" name="flatOut">
  #|                <schema/>
  #|            </field>
  #|            <field defaultValue="123" from="plain" keyProp="name" name="mapped" type="Integer" varName="v" virtual="true">
  #|                <schema/>
  #|            </field>
  #|            <field flattenTo="true" from="deep" itemMapping="ItemPass_to_Test" name="deepOut">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdSectionSetTest">
  #|        <fields>
  #|            <field from="items" itemMapping="ItemPass_to_Test" name="items">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|</definitions>
  #|

///|
let yaml_input : String =
  #|xmlns:x: /nop/schema/xdsl.xdef
  #|mappings:
  #|- name: Type1_to_Type2
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: field1
  #|    mandatory: true
  #|    name: base.name1
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema:
  #|      stdDomain: xml-name
  #|  - from: sub.field2
  #|    mandatory: true
  #|    name: ext.name2
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - defaultValue: '123'
  #|    from: sub.field3
  #|    mandatory: true
  #|    name: ext.name3
  #|    type: Integer
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - from: field4
  #|    name: name4
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - from: listB
  #|    itemMapping: Item_to_Test
  #|    name: listA
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - from: mapB
  #|    itemMapping: Item_to_Test
  #|    name: mapA
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: PatternFieldTest
  #|  ignoreUnknownFields: false
  #|  patternFields:
  #|  - id: user_age_pattern
  #|    fromPattern: user_age
  #|    to: age
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|  - id: user_name_pattern
  #|    fromPattern: user_{name}
  #|    to: name
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|  - id: item_code_pattern
  #|    fromPattern: item_{code}
  #|    to: code
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|  - id: data_field_pattern
  #|    fromPattern: data_{field}
  #|    to: ${field}
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|  - id: ignore_pattern
  #|    fromPattern: temp_*
  #|    ignore: true
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|  - id: default_pattern
  #|    fromPattern: '*'
  #|    to: anyField
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|- name: PatternFieldTestWithToExpression
  #|  ignoreUnknownFields: false
  #|  patternFields:
  #|  - id: user_prop_pattern
  #|    fromPattern: user.{prop}
  #|    to: ${prop}
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|- name: PatternFieldTestWithNested
  #|  ignoreUnknownFields: false
  #|  patternFields:
  #|  - id: nested_pattern
  #|    fromPattern: '{field}'
  #|    to: user.${field}
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|- name: PatternFieldTestWithWhen
  #|  ignoreUnknownFields: false
  #|  patternFields:
  #|  - id: when_pattern
  #|    fromPattern: data_{field}
  #|    to: ${field}
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    when: <_><![CDATA[source[sourceFieldName] != null]]></_>
  #|- name: PatternFieldTestWithVirtual
  #|  ignoreUnknownFields: false
  #|  patternFields:
  #|  - id: total_virtual
  #|    to: ${'total'}
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    computeExpr: <_>source.amount * source.price</_>
  #|- name: Item_to_Test
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: c
  #|    mandatory: true
  #|    name: a
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - from: d
  #|    mandatory: true
  #|    name: b
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: ItemPass_to_Test
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: c
  #|    name: c
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - from: d
  #|    name: d
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: DictFieldTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: status
  #|    name: status
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema:
  #|      dict: test-status
  #|- name: FlattenToTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: listB
  #|    flattenTo: true
  #|    itemMapping: Item_to_Test
  #|    name: listA
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: FlattenRoundTripTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: items
  #|    flattenFrom: true
  #|    flattenTo: true
  #|    itemMapping: ItemPass_to_Test
  #|    name: items
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: NewItemExprTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: items
  #|    itemMapping: EmptyItemMapping
  #|    name: items
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|    newItemExpr: <_>target != null</_>
  #|- name: EmptyItemMapping
  #|  ignoreUnknownFields: false
  #|  fields: [
  #|    ]
  #|- name: IgnoreWhenEmptyNestedTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: nested
  #|    ignoreWhenEmpty: true
  #|    mapping: NestedMapping
  #|    name: nested
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - from: mandatoryNested
  #|    ignoreWhenEmpty: true
  #|    mandatory: true
  #|    mapping: NestedMapping
  #|    name: mandatoryNested
  #|    virtual: false
  #|    optional: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: NestedMapping
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: x
  #|    name: x
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: MdWhenFalseTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: name
  #|    mandatory: true
  #|    name: name
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - from: status
  #|    mandatory: true
  #|    name: status
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|    when: <_>false</_>
  #|- name: MdNullFieldTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: name
  #|    mandatory: true
  #|    name: name
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - from: desc
  #|    name: desc
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: MdIgnoreUnknownTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: name
  #|    mandatory: true
  #|    name: name
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: MdIgnoreUnknownTestLoose
  #|  ignoreUnknownFields: true
  #|  fields:
  #|  - from: name
  #|    mandatory: true
  #|    name: name
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: PatternFieldDefaultTest
  #|  ignoreUnknownFields: false
  #|  patternFields:
  #|  - defaultValue: '0'
  #|    fromPattern: user_age
  #|    id: user_age_pattern_default
  #|    to: age
  #|    type: Integer
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|- name: PatternWithPathFieldTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: sub.field2
  #|    mandatory: true
  #|    name: ext.name2
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  patternFields:
  #|  - fromPattern: sub*
  #|    id: sub_pattern
  #|    to: anyField
  #|    ignore: false
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|- name: RevGenTestSource_to_RevGenTestTarget
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: flatIn
  #|    flattenFrom: true
  #|    itemMapping: ItemPass_to_Test
  #|    name: flatOut
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - defaultValue: '123'
  #|    from: plain
  #|    keyProp: name
  #|    name: mapped
  #|    type: Integer
  #|    varName: v
  #|    virtual: true
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - flattenTo: true
  #|    from: deep
  #|    itemMapping: ItemPass_to_Test
  #|    name: deepOut
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: MdSectionSetTest
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - from: items
  #|    itemMapping: ItemPass_to_Test
  #|    name: items
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: Type2_to_Type1
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - name: field1
  #|    mandatory: true
  #|    from: base.name1
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema:
  #|      stdDomain: xml-name
  #|  - name: sub.field2
  #|    mandatory: true
  #|    from: ext.name2
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - name: sub.field3
  #|    type: Integer
  #|    mandatory: true
  #|    from: ext.name3
  #|    defaultValue: '123'
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - name: field4
  #|    from: name4
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - name: listB
  #|    from: listA
  #|    itemMapping: Test_to_Item
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - name: mapB
  #|    from: mapA
  #|    itemMapping: Test_to_Item
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: Test_to_Item
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - name: c
  #|    mandatory: true
  #|    from: a
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - name: d
  #|    mandatory: true
  #|    from: b
  #|    virtual: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: Test_to_ItemPass
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - name: c
  #|    from: c
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - name: d
  #|    from: d
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|- name: RevGenTestTarget_to_RevGenTestSource
  #|  ignoreUnknownFields: false
  #|  fields:
  #|  - name: flatIn
  #|    from: flatOut
  #|    itemMapping: Test_to_ItemPass
  #|    flattenTo: true
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - name: plain
  #|    type: Integer
  #|    from: mapped
  #|    defaultValue: '123'
  #|    varName: v
  #|    virtual: true
  #|    keyProp: name
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenFrom: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|  - name: deep
  #|    from: deepOut
  #|    itemMapping: Test_to_ItemPass
  #|    flattenFrom: true
  #|    virtual: false
  #|    mandatory: false
  #|    optional: false
  #|    ignoreWhenEmpty: false
  #|    flattenTo: false
  #|    disableFromPropPath: false
  #|    disableToPropPath: false
  #|    schema: {
  #|      }
  #|

///|
let xml_expected : String =
  #|<?xml version="1.0" encoding="UTF-8" ?>
  #|<definitions x:schema="/nop/schema/record/record-mappings.xdef" xmlns:x="/nop/schema/xdsl.xdef">
  #|
  #|    <mapping name="Type1_to_Type2">
  #|        <fields>
  #|            <field from="field1" mandatory="true" name="base.name1">
  #|                <schema stdDomain="xml-name"/>
  #|            </field>
  #|            <field from="sub.field2" mandatory="true" name="ext.name2">
  #|                <schema/>
  #|            </field>
  #|            <field defaultValue="123" from="sub.field3" mandatory="true" name="ext.name3" type="Integer">
  #|                <schema/>
  #|            </field>
  #|            <field from="field4" name="name4">
  #|                <schema/>
  #|            </field>
  #|            <field from="listB" itemMapping="Item_to_Test" name="listA">
  #|                <schema/>
  #|            </field>
  #|            <field from="mapB" itemMapping="Item_to_Test" name="mapA">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldTest">
  #|        <patternFields>
  #|            <patternField id="user_age_pattern" fromPattern="user_age" to="age"/>
  #|            <patternField id="user_name_pattern" fromPattern="user_{name}" to="name"/>
  #|            <patternField id="item_code_pattern" fromPattern="item_{code}" to="code"/>
  #|            <patternField id="data_field_pattern" fromPattern="data_{field}" to="${field}"/>
  #|            <patternField id="ignore_pattern" fromPattern="temp_*" ignore="true"/>
  #|            <patternField id="default_pattern" fromPattern="*" to="anyField"/>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldTestWithToExpression">
  #|        <patternFields>
  #|            <patternField id="user_prop_pattern" fromPattern="user.{prop}" to="${prop}"/>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldTestWithNested">
  #|        <patternFields>
  #|            <patternField id="nested_pattern" fromPattern="{field}" to="user.${field}"/>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldTestWithWhen">
  #|        <patternFields>
  #|            <patternField id="when_pattern" fromPattern="data_{field}" to="${field}">
  #|                <when><![CDATA[source[sourceFieldName] != null]]></when>
  #|            </patternField>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldTestWithVirtual">
  #|        <patternFields>
  #|            <patternField id="total_virtual" to="${'total'}">
  #|                <computeExpr>source.amount * source.price</computeExpr>
  #|            </patternField>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="Item_to_Test">
  #|        <fields>
  #|            <field from="c" mandatory="true" name="a">
  #|                <schema/>
  #|            </field>
  #|            <field from="d" mandatory="true" name="b">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="ItemPass_to_Test">
  #|        <fields>
  #|            <field from="c" name="c">
  #|                <schema/>
  #|            </field>
  #|            <field from="d" name="d">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="DictFieldTest">
  #|        <fields>
  #|            <field from="status" name="status">
  #|                <schema dict="test-status"/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="FlattenToTest">
  #|        <fields>
  #|            <field from="listB" flattenTo="true" itemMapping="Item_to_Test" name="listA">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="FlattenRoundTripTest">
  #|        <fields>
  #|            <field from="items" flattenFrom="true" flattenTo="true" itemMapping="ItemPass_to_Test" name="items">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="NewItemExprTest">
  #|        <fields>
  #|            <field from="items" itemMapping="EmptyItemMapping" name="items">
  #|                <schema/>
  #|                <newItemExpr>target != null</newItemExpr>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="EmptyItemMapping"/>
  #|
  #|    <mapping name="IgnoreWhenEmptyNestedTest">
  #|        <fields>
  #|            <field from="nested" ignoreWhenEmpty="true" mapping="NestedMapping" name="nested">
  #|                <schema/>
  #|            </field>
  #|            <field from="mandatoryNested" ignoreWhenEmpty="true" mandatory="true" mapping="NestedMapping"
  #|                   name="mandatoryNested">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="NestedMapping">
  #|        <fields>
  #|            <field from="x" name="x">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdWhenFalseTest">
  #|        <fields>
  #|            <field from="name" mandatory="true" name="name">
  #|                <schema/>
  #|            </field>
  #|            <field from="status" mandatory="true" name="status">
  #|                <schema/>
  #|                <when>false</when>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdNullFieldTest">
  #|        <fields>
  #|            <field from="name" mandatory="true" name="name">
  #|                <schema/>
  #|            </field>
  #|            <field from="desc" name="desc">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdIgnoreUnknownTest">
  #|        <fields>
  #|            <field from="name" mandatory="true" name="name">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdIgnoreUnknownTestLoose" ignoreUnknownFields="true">
  #|        <fields>
  #|            <field from="name" mandatory="true" name="name">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternFieldDefaultTest">
  #|        <patternFields>
  #|            <patternField defaultValue="0" fromPattern="user_age" id="user_age_pattern_default" to="age" type="Integer"/>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="PatternWithPathFieldTest">
  #|        <fields>
  #|            <field from="sub.field2" mandatory="true" name="ext.name2">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|        <patternFields>
  #|            <patternField fromPattern="sub*" id="sub_pattern" to="anyField"/>
  #|        </patternFields>
  #|    </mapping>
  #|
  #|    <mapping name="RevGenTestSource_to_RevGenTestTarget">
  #|        <fields>
  #|            <field from="flatIn" flattenFrom="true" itemMapping="ItemPass_to_Test" name="flatOut">
  #|                <schema/>
  #|            </field>
  #|            <field defaultValue="123" from="plain" keyProp="name" name="mapped" type="Integer" varName="v"
  #|                   virtual="true">
  #|                <schema/>
  #|            </field>
  #|            <field flattenTo="true" from="deep" itemMapping="ItemPass_to_Test" name="deepOut">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="MdSectionSetTest">
  #|        <fields>
  #|            <field from="items" itemMapping="ItemPass_to_Test" name="items">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="Type2_to_Type1">
  #|        <fields>
  #|            <field name="field1" mandatory="true" from="base.name1">
  #|                <schema stdDomain="xml-name"/>
  #|            </field>
  #|            <field name="sub.field2" mandatory="true" from="ext.name2">
  #|                <schema/>
  #|            </field>
  #|            <field name="sub.field3" type="Integer" mandatory="true" from="ext.name3" defaultValue="123">
  #|                <schema/>
  #|            </field>
  #|            <field name="field4" from="name4">
  #|                <schema/>
  #|            </field>
  #|            <field name="listB" from="listA" itemMapping="Test_to_Item">
  #|                <schema/>
  #|            </field>
  #|            <field name="mapB" from="mapA" itemMapping="Test_to_Item">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="Test_to_Item">
  #|        <fields>
  #|            <field name="c" mandatory="true" from="a">
  #|                <schema/>
  #|            </field>
  #|            <field name="d" mandatory="true" from="b">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="Test_to_ItemPass">
  #|        <fields>
  #|            <field name="c" from="c">
  #|                <schema/>
  #|            </field>
  #|            <field name="d" from="d">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|
  #|    <mapping name="RevGenTestTarget_to_RevGenTestSource">
  #|        <fields>
  #|            <field name="flatIn" from="flatOut" itemMapping="Test_to_ItemPass" flattenTo="true">
  #|                <schema/>
  #|            </field>
  #|            <field name="plain" type="Integer" from="mapped" defaultValue="123" varName="v" virtual="true"
  #|                   keyProp="name">
  #|                <schema/>
  #|            </field>
  #|            <field name="deep" from="deepOut" itemMapping="Test_to_ItemPass" flattenFrom="true">
  #|                <schema/>
  #|            </field>
  #|        </fields>
  #|    </mapping>
  #|</definitions>

///|
let dict_yaml_input : String =
  #|# __XGEN_FORCE_OVERRIDE__
  #|label: 导出任务状态
  #|locale: zh-CN
  #|valueType: int
  #|description: 
  #|options:
  #|
  #|  - label: 待执行
  #|    value: 0
  #|    description: 
  #|  
  #|  - label: 执行中
  #|    value: 10
  #|    description: 
  #|  
  #|  - label: 成功
  #|    value: 20
  #|    description: 
  #|  
  #|  - label: 失败
  #|    value: 30
  #|    description: 
  #|  
  #|  - label: 已取消
  #|    value: 40
  #|    description: 
  #|

///|
let dict_xml_expected : String =
  #|<?xml version="1.0" encoding="UTF-8" ?>
  #|<dict label="导出任务状态" locale="zh-CN" valueType="int" x:schema="/nop/schema/orm/dict.xdef" xmlns:x="/nop/schema/xdsl.xdef">
  #|
  #|    <option label="待执行" value="0"/>
  #|
  #|    <option label="执行中" value="10"/>
  #|
  #|    <option label="成功" value="20"/>
  #|
  #|    <option label="失败" value="30"/>
  #|
  #|    <option label="已取消" value="40"/>
  #|</dict>
