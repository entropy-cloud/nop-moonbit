/// WI13 F-2 判别向量：`xlib_reverse_mapping_name` 真 split==2 语义
/// （oracle record-mapping-gen.xlib:31-39 inline JS 逐字节对齐——JS split
/// 空侧计入，退化反向名按 oracle 生成；`a_to_b_to_c` 多分隔符 → None）。
/// 生成级：双分隔符名模型经 GenReverseMappings 循环后无反向 mapping 追加
/// （计数断言）。

///|
test "xlib_reverse_mapping_name: true split==2 semantics discriminator vectors" {
  // 不变面（单分隔符主形态，冻结语义零漂移）
  assert_eq(xlib_reverse_mapping_name("x_to_y"), Some("y_to_x"))
  assert_eq(xlib_reverse_mapping_name("Type1_to_Type2"), Some("Type2_to_Type1"))
  // 多分隔符 → None（parts.length==3，oracle 返回 null 不生成）
  assert_eq(xlib_reverse_mapping_name("a_to_b_to_c"), None)
  // 无分隔符 / 空名 → None
  assert_eq(xlib_reverse_mapping_name("plain"), None)
  assert_eq(xlib_reverse_mapping_name(""), None)
  // oracle 边界真值：空侧计入，退化反向名按 oracle 字节生成（WI13
  // ruling 14 勘误——非跳过）
  assert_eq(xlib_reverse_mapping_name("_to_a"), Some("a_to_"))
  assert_eq(xlib_reverse_mapping_name("a_to_"), Some("_to_a"))
  assert_eq(xlib_reverse_mapping_name("_to_"), Some("_to_"))
}

///|
test "GenReverseMappings: double-separator name generates no reverse mapping" {
  let xml =
    #|<definitions x:schema="/nop/schema/record/record-mappings.xdef" xmlns:x="/nop/schema/xdsl.xdef" x:dump="true">
    #|    <x:post-extends>
    #|        <record-mapping-gen:GenReverseMappings
    #|                xpl:lib="/nop/record/xlib/record-mapping-gen.xlib"/>
    #|    </x:post-extends>
    #|    <mapping name="a_to_b_to_c">
    #|        <fields>
    #|            <field from="f1" name="t1"/>
    #|        </fields>
    #|    </mapping>
    #|    <mapping name="x_to_y">
    #|        <fields>
    #|            <field from="f1" name="t1"/>
    #|        </fields>
    #|    </mapping>
    #|</definitions>
    #|
  let model = record_model_from_xml(oelem_from_text(xml))
  let names : Array[String] = []
  for child in model.children {
    match child {
      MChild::MList("mappings", ms) =>
        for m in ms {
          match prop_of(m, "name") {
            Some(nm) => names.push(nm)
            None => ()
          }
        }
      _ => ()
    }
  }
  // a_to_b_to_c（无反向）+ x_to_y + y_to_x（自动生成）= 3；b_to_c_to_a
  // 等双分隔符反向名绝不追加（oracle split==2 语义字节对齐）
  assert_eq(names.length(), 3)
  assert_true(contains_str(names, "a_to_b_to_c"))
  assert_true(contains_str(names, "x_to_y"))
  assert_true(contains_str(names, "y_to_x"))
  assert_true(!contains_str(names, "b_to_c_to_a"))
}
