/// WI9 dict convert face 契约向量：冻结 `cli:convert#dict-yaml-to-xml`
/// case 形内联镜像 [V]（input/expected 逐字节取自
/// nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/）：dict
/// label/locale/valueType + option 序列 bytes-exact（expected sha256
/// 6237e430…；空 description 属性省略 + `x:schema`/`xmlns:x` 后置注入，
/// D-15/D-16 口径）。fileType 负例 + 确定性向量 [V driver §a]。

///|
fn attempt_dict(f : () -> Unit raise DictError) -> DictError? {
  try {
    f()
    None
  } catch {
    e => Some(e)
  }
}

///|
test "dict: frozen dict-yaml-to-xml bytes-exact shape" {
  let text = dict_convert_entry(
    "export-status.dict.yaml", dict_yaml_input, "out.dict.xml",
  )
  assert_eq(text, dict_xml_expected)
  let again = dict_convert_entry(
    "export-status.dict.yaml", dict_yaml_input, "out.dict.xml",
  )
  assert_eq(text, again)
}

///|
test "dict: file type rule + unregistered combos reject (D-16)" {
  assert_eq(dict_file_type("export-status.dict.yaml"), "dict.yaml")
  assert_eq(dict_file_type("out.dict.xml"), "dict.xml")
  assert_eq(dict_file_type("out.json"), "json")
  let err = attempt_dict(fn() raise DictError {
    ignore(
      dict_convert_entry("export-status.dict.yaml", dict_yaml_input, "out.yaml"),
    )
  })
  match err {
    Some(DictError::DUnsupportedTransformation(from, to)) => {
      assert_eq(from, "dict.yaml")
      assert_eq(to, "yaml")
    }
    _ => abort("expected unsupported transformation")
  }
  let err2 = attempt_dict(fn() raise DictError {
    ignore(dict_convert_entry("out.dict.xml", "<dict/>", "out.dict.yaml"))
  })
  match err2 {
    Some(DictError::DUnsupportedTransformation(from, to)) => {
      assert_eq(from, "dict.xml")
      assert_eq(to, "dict.yaml")
    }
    _ => abort("expected declared-unimplemented reverse edge (D-16)")
  }
}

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
