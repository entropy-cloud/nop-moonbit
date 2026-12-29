/// API 模型契约错误面（api.xdef 结构/语义校验投影）。
/// 上游锚（pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，HEAD 7ade1ff65c 祖先亲验）：
///   nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/api.xdef
///   nop-network/nop-rpc/nop-rpc-model/src/main/java/io/nop/rpc/model/
///     （ApiModel.java init()、RpcModelErrors.java 错误码面）
/// xdef 语义映射：`!` 前缀=必需属性；`!type=default`=带缺省的必需类型标注；
/// `xdef:unique-attr`=该层唯一性约束。上游 NopException 错误码体系=宿主，
/// 本面以 fail-closed 变体集合投影（错误可判定、不可静默通过）。

///|
#derive(Eq, Debug)
pub(all) enum ApiModelError {
  /// 必需属性缺失（元素, 属性名）——api.xdef `!attr` 面。
  MissingAttr(String, String)
  /// 必需属性存在但为空串（`!var-name`/`!class-name`/`!generic-type` 非空语义）。
  EmptyAttr(String, String)
  /// 属性类型面不符（元素, 属性名, 期望类型）——如 propId `!int` 非整数。
  BadAttrType(String, String, String)
  /// 唯一性约束违反（层/范围, 重复名）——`xdef:unique-attr` 面。
  DuplicateName(String, String)
  /// 必需 ext 属性缺失（属性名）——api.xdef 不声明 ext:*，
  /// 由 codegen 模板 `templates/api/@init.xrun` 消费，属生成前置存在性面。
  MissingExtAttr(String)
  /// XML 良构解析失败（上游 XmlError 投影为字符串载荷）。
  ParseError(String)
  /// 根元素不是 `<api>`（xdef 根面）。
  BadRoot(String)
}

///|
/// 全绿判定：错误集为空即契约绿（4/4 家族计数用）。
pub fn ApiModelError::is_green(errors : Array[ApiModelError]) -> Bool {
  errors.is_empty()
}
