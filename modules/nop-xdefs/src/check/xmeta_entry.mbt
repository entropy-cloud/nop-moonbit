/// xmeta 校验入口绑定（WI5——上游实名锚：xmeta 走通用 xdsl-loader 注册装载、
/// 无独立 XMetaLoader/XMetaModel 类名：`nop-kernel/nop-xlang/src/main/java/io/
/// nop/xlang/initialize/RegisterModelDiscovery.java:166` + `XLangCoreInitializer
/// .java:76`（注册形 `<xdsl-loader fileType="xmeta" schemaPath="/nop/schema/
/// xmeta.xdef"/>`，`nop-runner/nop-cli-core/_dump/nop-app/nop/main/registry/
/// app.registry.xml:225`）；校验形 = xmeta.xdef 根 `<meta>` 节点
/// （`xdef:ref="schema/obj-schema.xdef"`）——探针 HEAD
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045 钉）。
/// MoonBit 形 = `.xmeta` 文件类型 → 挂载的 xmeta.xdef 契约 → WI3 既有
/// compile/validate_instance 面（wire-only，零重建）：根标签非 `<meta>` =
/// loud root-tag 拒绝（WI3 先例形），装载缺失 = PRef 显式拒绝。

///|
/// xdsl-loader 注册 fileType（上游 RegisterModelDiscovery.java:166 注册形
/// `fileType="xmeta"` 字面）。
pub const XMETA_FILE_TYPE : String = "xmeta"

///|
/// xdsl-loader 注册 schemaPath（上游 app.registry.xml:225 逐字面）。
pub const XMETA_SCHEMA_PATH : String = "/nop/schema/xmeta.xdef"

///|
/// xmeta 契约编译（xdsl-loader 注册链投影：按注册 schemaPath 经注入
/// registry 装载 xmeta.xdef → WI3 compile 引用解析排程——根 `xdef:ref=
/// "schema/obj-schema.xdef"` 外部引用在 compile 内解析，未挂载 = PRef）。
pub fn xmeta_schema_compiled(
  registry~ : &RefSchemaRegistry,
) -> CompiledXDef raise @parse.XDefError {
  let def = RefSchemaRegistry::load_schema(registry, path=XMETA_SCHEMA_PATH)
  compile(def, registry~)
}

///|
/// `.xmeta` 文档校验入口（上游 xdsl-loader 装载后按 schema 校验的 MoonBit
/// 声明面）：根标签必须为 `<meta>`（xmeta.xdef 根节点形；非 meta 根 = loud
/// root-tag 违规，不入走查），命中 → WI3 既有 validate_instance 全走查
/// （结构/属性/值域/check 族，collect-all 经注入 collector）。
pub fn validate_xmeta_document(
  doc : @xml.XNode,
  compiled~ : CompiledXDef,
  collector~ : @validate.ValidationCollector,
  domains~ : StdDomainRegistry,
  refs~ : &RefIndex,
  condition_eval~ : (String) -> Bool,
) -> Unit raise @validate.ValidateError {
  let tag_ok = match doc {
    @xml.Elem(elem) => elem.tag == "meta"
    @xml.Text(_) => false
  }
  if tag_ok {
    validate_instance(
      doc,
      compiled,
      collector~,
      domains~,
      refs~,
      condition_eval~,
    )
  } else {
    add_error(
      { compiled, collector, domains, refs, condition_eval, },
      path="",
      code="root-tag",
      message="xmeta root must be <meta> (xmeta.xdef root node form)",
    )
  }
}
