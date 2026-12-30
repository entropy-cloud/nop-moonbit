/// WI9 convert face 契约向量：4 冻结 `cli:convert` case 形内联镜像
/// （inputs/expected 逐字节取自 nop-compat/suite/cases/cli/convert/，
/// suite v1.1.0 digest 65e812b8…）。证据等级：3 成功形 = [V]（产物 text
/// bytes-exact 断言；expected json sha256 双钉由 runner 侧
/// driver_convert_tests.mbt 经 `json_normalized_excluding` 复用比较）；
/// 1 拒绝形 = [V]（errorMessage 精确断言 + 0 产物，driver §c.1 判据）；
/// fileType 解析/未注册组合负例 + 双转确定性 = [V driver §a] /
/// [S StringHelper.fileType]。D-17：字面 FQCN 行 = 外部可观察信封 parity，
/// 非 Java 异常语义。

///|
fn attempt_convert(f : () -> Unit raise ConvertError) -> ConvertError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
test "fileType: first-dot multi-segment suffix rule (StringHelper.fileType projection)" {
  assert_eq(
    convert_file_type("demo.record-mappings.xml"),
    "record-mappings.xml",
  )
  assert_eq(
    convert_file_type("out.record-mappings.yaml"),
    "record-mappings.yaml",
  )
  assert_eq(convert_file_type("out.yaml"), "yaml")
  assert_eq(convert_file_type("out.json"), "json")
  assert_eq(convert_file_type("code-semantics.xdef"), "xdef")
  assert_eq(convert_file_type("noext"), "")
  assert_eq(
    convert_file_type("/a/b/c.record-mappings.xml"),
    "record-mappings.xml",
  )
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
let yaml_expected : String =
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
/// 冻结 `cli:convert#record-mapping-xml-to-yaml` 形镜像 [V]：产物
/// `out.record-mappings.yaml` bytes-exact（expected sha256 41721c58…；
/// camelCase 键 / `false` 默认值显式产出 / `schema: {⏎}` 空 flow 形 /
/// `<_>…</_>` XML 值包裹）。
test "convert: frozen record-mapping-xml-to-yaml bytes-exact shape" {
  let out = convert_entry(
    "demo.record-mappings.xml", xml_input, "out.record-mappings.yaml",
  )
  assert_eq(out.file, "out.record-mappings.yaml")
  assert_eq(out.text, yaml_expected)
}

///|
/// 冻结 `cli:convert#record-mapping-yaml-to-xml` 形镜像 [V]：产物
/// `out.record-mappings.xml` bytes-exact（expected sha256 bd047866…；
/// 声明头 / 属性序 / 属性行 120 列换行 / 一级子元素空行形态）。
test "convert: frozen record-mapping-yaml-to-xml bytes-exact shape" {
  let out = convert_entry(
    "demo.record-mappings.yaml", yaml_expected, "out.record-mappings.xml",
  )
  assert_eq(out.file, "out.record-mappings.xml")
  assert_eq(out.text, xml_expected)
}

///|
/// driver §a 确定性向量 [V]：同输入双转字节级一致。
test "convert: double conversion byte determinism" {
  let a = convert_entry(
    "demo.record-mappings.xml", xml_input, "out.record-mappings.yaml",
  )
  let b = convert_entry(
    "demo.record-mappings.xml", xml_input, "out.record-mappings.yaml",
  )
  assert_eq(a.text, b.text)
  let c = convert_entry(
    "demo.record-mappings.yaml", yaml_expected, "out.record-mappings.xml",
  )
  let d = convert_entry(
    "demo.record-mappings.yaml", yaml_expected, "out.record-mappings.xml",
  )
  assert_eq(c.text, d.text)
}

///|
/// 冻结 `cli:convert#error-unsupported-target-format` 拒绝形镜像 [V]：
/// errorMessage 字面 FQCN 行 + 空产物形（driver §c.1 convert face 可钉）。
test "convert: frozen unsupported-target-format reject shape" {
  let err = attempt_convert(fn() raise ConvertError {
    ignore(
      convert_entry("code-semantics.xdef", "<code-semantics/>", "out.json"),
    )
  })
  match err {
    Some(ConvertError::CUnsupportedTransformation(from, to)) => {
      assert_eq(from, "xdef")
      assert_eq(to, "json")
      assert_eq(
        unsupported_transformation_message(from, to),
        "java.lang.IllegalArgumentException: unsupported transformation from xdef to json",
      )
    }
    _ => abort("expected unsupported transformation")
  }
}

///|
/// 未注册组合负例 [V driver §a]：`out.yaml` 目标 → fileType `yaml` 未注册
/// → unsupported transformation（checks/README 多段后缀注记形）；同类型
/// 往返边 = D-19 declared-unsupported（本 face 未交付，fail-loud）。
test "convert: unregistered and declared-unsupported reject faces" {
  let err = attempt_convert(fn() raise ConvertError {
    ignore(convert_entry("demo.record-mappings.xml", xml_input, "out.yaml"))
  })
  match err {
    Some(ConvertError::CUnsupportedTransformation(from, to)) => {
      assert_eq(from, "record-mappings.xml")
      assert_eq(to, "yaml")
    }
    _ => abort("expected unsupported transformation")
  }
  let err2 = attempt_convert(fn() raise ConvertError {
    ignore(
      convert_entry(
        "demo.record-mappings.xml", xml_input, "out.record-mappings.xml",
      ),
    )
  })
  match err2 {
    Some(ConvertError::CUnsupportedTransformation(_, _)) => ()
    _ => abort("expected declared-unsupported same-type edge (D-19)")
  }
}
