/// WI5 证据测试族（契约形向量）：xmeta 通道接受形（dsl:xmeta 2 case 契约形
/// 内联镜像）/ 继承链 + `_` 前缀 delta base / 拒绝形（违反 xmeta.xdef 声明
/// → FAIL 逐文件 + exit 1）/ delta-missing loud（ERR_XDSL_NOT_FIND_SUPER_NODE）/
/// 校验入口绑定（根 <meta> 形 + PRef）/ graphql:* 声明面投影 + dict 引用
/// 声明面 + 实例携带。

///|
/// 挂载的 xmeta.xdef 契约 fixture（上游 xmeta.xdef 根 <meta> 形镜像：根
/// xdef:ref="schema/obj-schema.xdef" + entityName/primaryKey/keys/props 子
/// 声明族 + graphql:* prop attr 族 + prop 子 <schema dict=...> 引用声明面）。
const XMETA_XDEF_TEXT : String = "<meta xdef:name=\"ObjMetaImpl\" xdef:ref=\"/nop/schema/schema/obj-schema.xdef\" xdef:check-ns=\"graphql,ui,biz,orm\" tagSet=\"tag-set\" displayName=\"string\" modelVersionProp=\"string\" defaultExtends=\"v-path\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n<entityName xdef:value=\"string\"/>\n<primaryKey xdef:value=\"word-set\"/>\n<keys xdef:body-type=\"list\" xdef:key-attr=\"name\"><key name=\"!string\"/></keys>\n<props xdef:body-type=\"list\" xdef:key-attr=\"name\"><prop name=\"!prop-path\" displayName=\"string\" propId=\"int\" mandatory=\"boolean\" queryable=\"boolean\" sortable=\"boolean\" insertable=\"boolean\" updatable=\"boolean\" tagSet=\"tag-set\" graphql:type=\"string\" graphql:dictName=\"string\" graphql:dictValueProp=\"prop-path\"><schema dict=\"string\" type=\"string\" precision=\"int\"/></prop></props>\n</meta>"

///|
/// 挂载的 obj-schema.xdecl fixture（上游 obj-schema.xdef L97-100 graphql:*
/// 属性族镜像——声明面投影输入）。
const OBJ_SCHEMA_XDEF_TEXT : String = "<schema xdef:name=\"ObjSchemaImpl\" xdef:check-ns=\"graphql,ui,biz,orm\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/schema/obj-schema.xdef\" xmlns:graphql=\"graphql\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n<props xdef:body-type=\"list\" xdef:key-attr=\"name\"><prop name=\"!prop-path\" displayName=\"string\" type=\"generic-type\" mandatory=\"boolean\" graphql:mapper=\"string\" graphql:datePattern=\"string\" graphql:type=\"string\" graphql:jsonComponentProp=\"string\" graphql:dictName=\"string\" graphql:dictValueProp=\"prop-path\"><schema dict=\"string\" type=\"generic-type\"/></prop></props>\n</schema>"

///|
/// schema.xdef:30 字典引用声明面 fixture（根 <schema ... dict="string">）。
const SCHEMA_XDEF_TEXT : String = "<schema xdef:name=\"ISchema\" type=\"generic-type\" domain=\"xml-name\" dict=\"string\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"/>"

///|
/// dsl:xmeta#file-record-delta 契约形内联镜像（_NopFileRecord.xmeta delta
/// base 形：x:gen-extends/x:post-extends meta-gen 载体 + keys + props）。
const NOP_FILE_RECORD_BASE : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:graphql=\"graphql\" displayName=\"文件记录\" tagSet=\"gid\">\n<entityName>io.nop.file.dao.entity.NopFileRecord</entityName>\n<primaryKey>fileId</primaryKey>\n<x:gen-extends><meta-gen:DefaultMetaGenExtends xmlns:meta-gen=\"meta-gen\"/></x:gen-extends>\n<x:post-extends><meta-gen:DefaultMetaPostExtends xmlns:meta-gen=\"meta-gen\"/></x:post-extends>\n<keys/>\n<props>\n<prop name=\"fileId\" displayName=\"文件ID\" propId=\"1\" mandatory=\"true\" queryable=\"true\" sortable=\"true\" insertable=\"true\" updatable=\"false\"><schema type=\"java.lang.String\" precision=\"50\"/></prop>\n<prop name=\"fileName\" displayName=\"文件名\" propId=\"2\" queryable=\"true\" sortable=\"true\" insertable=\"true\" updatable=\"true\"><schema type=\"java.lang.String\" precision=\"300\"/></prop>\n</props>\n</meta>"

///|
/// dsl:xmeta#file-record-extends 契约形内联镜像（NopFileRecord.xmeta：
/// `x:extends="_NopFileRecord.xmeta"` 同目录相对 base）。
const NOP_FILE_RECORD_DELTA : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopFileRecord.xmeta\">\n<props/>\n</meta>"

///|
/// 拒绝形 fixture：fileId <schema precision="abc"> 违反声明 int 值域。
const NOP_FILE_RECORD_BAD_PRECISION : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" displayName=\"文件记录\" tagSet=\"gid\">\n<entityName>io.nop.file.dao.entity.NopFileRecord</entityName>\n<primaryKey>fileId</primaryKey>\n<keys/>\n<props>\n<prop name=\"fileId\" displayName=\"文件ID\" propId=\"1\" mandatory=\"true\" queryable=\"true\" sortable=\"true\" insertable=\"true\" updatable=\"false\"><schema type=\"java.lang.String\" precision=\"abc\"/></prop>\n</props>\n</meta>"

///|
/// delta-missing fixture：`x:extends` 指向缺失 base 文件。
const NOP_FILE_RECORD_MISSING_BASE : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_Missing.xmeta\">\n<props/>\n</meta>"

///|
/// schema base 三元组（VfsSchemaRegistry base 层挂载闭包）。
fn schema_base() -> Array[(String, String)] {
  [
    ("/nop/schema/xmeta.xdef", XMETA_XDEF_TEXT),
    ("/nop/schema/schema/obj-schema.xdef", OBJ_SCHEMA_XDEF_TEXT),
    ("/nop/schema/schema/schema.xdef", SCHEMA_XDEF_TEXT),
  ]
}

///|
/// case 语料挂载（file-record-extends / file-record-delta 同目录形）。
fn case_files(extra~ : Array[(String, String)] = []) -> Array[(String, String)] {
  let dir = "_vfs/nop/file/model/NopFileRecord/"
  let out : Array[(String, String)] = [
    (dir + "_NopFileRecord.xmeta", NOP_FILE_RECORD_BASE),
    (dir + "NopFileRecord.xmeta", NOP_FILE_RECORD_DELTA),
  ]
  for e in extra {
    out.push(e)
  }
  out
}

///|
fn parse_xml(text : String) -> @xml.XNode raise {
  @xml.xnode_from_text(text~)
}

///|
fn elem_of(node : @xml.XNode) -> @xml.XElem {
  match node {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
}

///|
/// 找直接子元素（按标签）。
fn find_child(elem : @xml.XElem, tag : String) -> @xml.XElem? {
  for child in elem.children {
    match child {
      @xml.Elem(ce) => if ce.tag == tag { return Some(ce) }
      @xml.Text(_) => ()
    }
  }
  None
}

///|
/// 找 prop 实例子元素（实例携带测试输入）。
fn find_prop(elem : @xml.XElem, name : String) -> @xml.XElem? {
  for child in elem.children {
    match child {
      @xml.Elem(ce) =>
        if ce.tag == "prop" {
          if ce.attrs.get("name") == Some(name) {
            return Some(ce)
          }
        }
      @xml.Text(_) => ()
    }
  }
  None
}

///|
/// 通道接受形 1：dsl:xmeta#file-record-delta 契约形——delta base 单文件
/// validate（`{exitCode, files:[{file,status}], summary}` 信封，All passed）。
test "xmeta 通道：delta case 接受形（_NopFileRecord.xmeta 单文件 [OK] 信封）" {
  let dir = "_vfs/nop/file/model/NopFileRecord/"
  let r = @xmeta.xmeta_validate_channel(
    files=[dir + "_NopFileRecord.xmeta"],
    schema_base=schema_base(),
    case_files=case_files(),
  ) catch {
    _ => abort("channel setup failed")
  }
  assert_eq(r.result.exit_code, 0)
  assert_eq(r.result.files.length(), 1)
  assert_eq(r.result.files[0].file, dir + "_NopFileRecord.xmeta")
  assert_true(r.result.files[0].status is @check.StatusOk)
  assert_eq(r.result.summary, "Validation completed: All 1 file(s) passed.")
  assert_eq(r.rejections.length(), 0)
}

///|
/// 通道接受形 2：dsl:xmeta#file-record-extends 契约形——继承链双文件全
/// [OK]；并直断 resolve_extends_vfs 链结果：delta `<props/>` 与 base props
/// 合并（fileId prop 自 base 承接）。
test "xmeta 通道：extends case 继承链（_ 前缀同目录相对 base → 双文件全 OK）" {
  let dir = "_vfs/nop/file/model/NopFileRecord/"
  let r = @xmeta.xmeta_validate_channel(
    files=[dir + "NopFileRecord.xmeta", dir + "_NopFileRecord.xmeta"],
    schema_base=schema_base(),
    case_files=case_files(),
  ) catch {
    _ => abort("channel setup failed")
  }
  // 接受形零拒绝旁路（loud 消息面旁路为空）
  assert_eq(r.rejections.length(), 0)
  assert_eq(r.result.exit_code, 0)
  assert_eq(r.result.files.length(), 2)
  assert_eq(r.result.files[0].file, dir + "NopFileRecord.xmeta")
  assert_true(r.result.files[0].status is @check.StatusOk)
  assert_eq(r.result.files[1].file, dir + "_NopFileRecord.xmeta")
  assert_true(r.result.files[1].status is @check.StatusOk)
  assert_eq(r.result.summary, "Validation completed: All 2 file(s) passed.")
  // 继承链直断：delta 文件解析 → resolve_extends_vfs（同目录相对 base）→
  // 合并结果含 base 的 fileId/fileName props 与 base 的 entityName/primaryKey
  let loader_vfs = @vfs.LayeredVfs::new()
  let loader = @delta.DeltaVfsLoader::new(loader_vfs, tenant="chain")
  for entry in case_files() {
    @delta.DeltaVfsLoader::mount_base(loader, @xmeta.vpath(entry.0), entry.1) catch {
      _ => abort("mount")
    }
  }
  let delta_node = @delta.DeltaVfsLoader::load_xnode(
    loader,
    "/" + dir + "NopFileRecord.xmeta",
  ) catch {
    _ => abort("load")
  }
  let chain_load : (String) -> @xml.XNode raise @parse.XDefError = fn(
    path,
  ) raise @parse.XDefError {
    let bn = @delta.DeltaVfsLoader::load_xnode(loader, path)
    match bn {
      @xml.Elem(be) => @xml.Elem(@xmeta.detach_gen_carriers(be))
      other => other
    }
  }
  let merged = @delta.resolve_extends(
    delta_node,
    chain_load,
    current_path="/" + dir,
  ) catch {
    e =>
      abort(
        match e {
          @parse.PSyntax(m) => "PS:" + m
          @parse.PRef(m) => "REF:" + m
          @parse.PUnsupported(m) => "UNS:" + m
        },
      )
  }
  let merged_elem = elem_of(merged)
  // 结果剥离 x:extends（WI4 面契约）+ base 内容承接
  // WI4 面契约：结果剥离 x:extends（其余 attr 原样保留）
  assert_true(merged_elem.attrs.get("x:extends") is None)
  let props_elem = match find_child(merged_elem, "props") {
    Some(p) => p
    None => abort("props missing")
  }
  assert_true(find_prop(props_elem, "fileId") is Some(_))
  assert_true(find_prop(props_elem, "fileName") is Some(_))
}

///|
/// 拒绝形（证据向量）：违反 xmeta.xdef 声明的文件 → [FAIL] 逐文件 + exit 1
/// + K of N failed summary（多文件混合 OK+FAIL 形）。
test "xmeta 通道：拒绝形（precision 违反 int 值域 → FAIL 逐文件 + exit 1）" {
  let dir = "_vfs/nop/file/model/NopFileRecord/"
  let bad = (dir + "Bad.xmeta", NOP_FILE_RECORD_BAD_PRECISION)
  let r = @xmeta.xmeta_validate_channel(
    files=[dir + "Bad.xmeta", dir + "_NopFileRecord.xmeta"],
    schema_base=schema_base(),
    case_files=case_files(extra=[bad]),
  ) catch {
    _ => abort("channel setup failed")
  }
  assert_eq(r.result.exit_code, 1)
  assert_true(r.result.files[0].status is @check.StatusFail)
  assert_true(r.result.files[1].status is @check.StatusOk)
  assert_eq(r.result.summary, "Validation completed: 1 of 2 file(s) failed.")
  // loud 旁路：首违规 = std-domain 值域拒绝
  assert_true(r.rejections.length() > 0)
  let mut has_domain = false
  for pair in r.rejections {
    if pair.1.contains("std-domain") {
      has_domain = true
    }
  }
  assert_true(has_domain)
}

///|
/// delta-missing loud（证据向量）：`x:extends` 指向缺失 base 文件 → loud
/// ERR_XDSL_NOT_FIND_SUPER_NODE 族拒绝（WI4 面 wire 复用）+ 通道 [FAIL]。
test "xmeta 通道：delta-missing loud（ERR_XDSL_NOT_FIND_SUPER_NODE + [FAIL]）" {
  let dir = "_vfs/nop/file/model/NopFileRecord/"
  let missing = (dir + "Missing.xmeta", NOP_FILE_RECORD_MISSING_BASE)
  let r = @xmeta.xmeta_validate_channel(
    files=[dir + "Missing.xmeta"],
    schema_base=schema_base(),
    case_files=case_files(extra=[missing]),
  ) catch {
    _ => abort("channel setup failed")
  }
  assert_eq(r.result.exit_code, 1)
  assert_true(r.result.files[0].status is @check.StatusFail)
  assert_eq(r.result.summary, "Validation completed: 1 of 1 file(s) failed.")
  let mut loud = false
  for pair in r.rejections {
    if pair.1.contains("ERR_XDSL_NOT_FIND_SUPER_NODE") {
      loud = true
    }
  }
  assert_true(loud)
}

///|
/// 校验入口绑定：根 <meta> 形接受（collect-all 零违规）+ 非 meta 根 loud
/// root-tag 拒绝。
test "xmeta 校验入口绑定：根 <meta> 形接受 + 非 meta 根 loud root-tag" {
  let registry = @check.VfsSchemaRegistry::new(base=schema_base()) catch {
    _ => abort("base mount invalid")
  }
  let compiled = @check.xmeta_schema_compiled(registry~) catch {
    _ => abort("xmeta.xdef compile failed")
  }
  // compile 已解析根 xdef:ref="schema/obj-schema.xdef" 外部引用
  assert_true(compiled.ready)
  assert_true(
    compiled.external_schemas.get("/nop/schema/schema/obj-schema.xdef")
    is Some(_),
  )
  let doc = parse_xml(NOP_FILE_RECORD_BASE) catch {
    _ => abort("fixture invalid")
  }
  let doc = match doc {
    @xml.Elem(e) => @xml.Elem(@xmeta.strip_xdsl_face(e))
    other => other
  }
  let domains = @check.StdDomainRegistry::new(handlers=[
    @check.StringDomain::new(),
    @check.IntDomain::new(),
    @check.BoolDomain::new(),
  ])
  let collector = @validate.ValidationCollector::new()
  @check.validate_xmeta_document(
    doc,
    compiled~,
    collector~,
    domains~,
    refs=@xmeta.empty_ref_index(),
    condition_eval=fn(_) { true },
  ) catch {
    _ => abort("validate raised")
  }
  assert_eq(collector.all_errors().length(), 0)
  // 非 meta 根 = loud root-tag
  let bad_root = parse_xml("<not-meta/>") catch {
    _ => abort("fixture invalid")
  }
  let collector2 = @validate.ValidationCollector::new()
  @check.validate_xmeta_document(
    bad_root,
    compiled~,
    collector=collector2,
    domains~,
    refs=@xmeta.empty_ref_index(),
    condition_eval=fn(_) { true },
  ) catch {
    _ => abort("validate raised")
  }
  let codes : Array[String] = []
  for e in collector2.all_errors() {
    codes.push(e.code)
  }
  assert_eq(codes, ["root-tag"])
}

///|
/// 校验入口绑定拒绝面：xmeta.xdef 未挂载 → PRef loud（xdsl-loader 注册链
/// 缺 schema 的显式拒绝形）。
test "xmeta 校验入口绑定：xmeta.xdef 未挂载 → PRef loud" {
  let registry = @check.VfsSchemaRegistry::new(base=[]) catch {
    _ => abort("base mount invalid")
  }
  let mut caught : @parse.XDefError? = None
  try {
    let _ = @check.xmeta_schema_compiled(registry~)
  } catch {
    e => caught = Some(e)
  }
  match caught {
    Some(@parse.PRef(_)) => ()
    _ => abort("PRef expected")
  }
}

///|
/// graphql:* 声明面投影（obj-schema.xdef L97-100 属性族 parse-and-carry）。
test "graphql 声明面投影：obj-schema prop 面 graphql:* 逐 attr 携带" {
  let node = parse_xml(OBJ_SCHEMA_XDEF_TEXT) catch {
    _ => abort("fixture invalid")
  }
  let def = @parse.parse_definition(
    node,
    schema_url="/nop/schema/schema/obj-schema.xdef",
  )
  let face = @xmeta.graphql_decl_face(def)
  let mut mapper = ""
  let mut date_pattern = ""
  let mut gtype = ""
  let mut json_component = ""
  let mut dict_name = ""
  let mut dict_value_prop = ""
  for a in face {
    if a.name == "graphql:mapper" {
      mapper = a.decl
    }
    if a.name == "graphql:datePattern" {
      date_pattern = a.decl
    }
    if a.name == "graphql:type" {
      gtype = a.decl
    }
    if a.name == "graphql:jsonComponentProp" {
      json_component = a.decl
    }
    if a.name == "graphql:dictName" {
      dict_name = a.decl
    }
    if a.name == "graphql:dictValueProp" {
      dict_value_prop = a.decl
    }
  }
  assert_eq(face.length(), 6)
  assert_eq(mapper, "string")
  assert_eq(date_pattern, "string")
  assert_eq(gtype, "string")
  assert_eq(json_component, "string")
  assert_eq(dict_name, "string")
  assert_eq(dict_value_prop, "prop-path")
}

///|
/// 字典引用声明面投影（schema.xdef:30 面 `dict="string"`）。
test "dict 声明面投影：schema.xdef:30 dict attr 携带" {
  let node = parse_xml(SCHEMA_XDEF_TEXT) catch { _ => abort("fixture invalid") }
  let def = @parse.parse_definition(node, schema_url="/nop/schema/xdef.xdef")
  assert_eq(@xmeta.dict_decl_face(def), Some("string"))
  // 无 dict 声明的定义 → None（未声明不虚构）
  let node2 = parse_xml(OBJ_SCHEMA_XDEF_TEXT) catch {
    _ => abort("fixture invalid")
  }
  let def2 = @parse.parse_definition(
    node2,
    schema_url="/nop/schema/schema/obj-schema.xdef",
  )
  assert_true(@xmeta.dict_decl_face(def2) is None)
}

///|
/// 实例携带：prop graphql:dictName/dictValueProp + 子 <schema dict> 引用
/// （模型侧声明投影，投影-only）。
test "模型侧 carry：实例 prop graphql:* 元数据 + dict 引用投影" {
  let text = "<prop name=\"delFlag\" graphql:dictName=\"Demo.dict\" graphql:dictValueProp=\"label\" graphql:type=\"Int\"><schema dict=\"Demo.dict\" type=\"java.lang.Byte\"/></prop>"
  let elem = elem_of(parse_xml(text) catch { _ => abort("fixture invalid") })
  let meta = @xmeta.carry_graphql_props(elem)
  assert_eq(meta.dict_name, Some("Demo.dict"))
  assert_eq(meta.dict_value_prop, Some("label"))
  assert_eq(meta.gtype, Some("Int"))
  assert_true(meta.mapper is None)
  assert_true(meta.date_pattern is None)
  assert_true(meta.json_component_prop is None)
  assert_eq(@xmeta.carry_dict_ref(elem), Some("Demo.dict"))
  // 无 graphql:*/dict 声明的 prop → 全 None（不虚构）
  let plain = elem_of(
    parse_xml("<prop name=\"fileId\"/>") catch {
      _ => abort("fixture invalid")
    },
  )
  let empty_meta = @xmeta.carry_graphql_props(plain)
  assert_true(empty_meta.dict_name is None)
  assert_true(@xmeta.carry_dict_ref(plain) is None)
}
