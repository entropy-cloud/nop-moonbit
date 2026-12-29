/// BizModel 模型契约错误面（xbiz.xdef 结构/语义校验投影）。
/// 上游锚（pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，HEAD 7ade1ff65c 祖先亲验）：
///   nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/biz/xbiz.xdef（116 行）
///   nop-service-framework/nop-biz/src/main/java/io/nop/biz/model/
///     （BizModel/BizActionModel/BizLoaderModel/BizActionArgModel/BizReturnModel/
///      BizTxnModel/BizTccModel/BizMakerCheckerModel/BizCacheModel/
///      BizCacheEvictModel/BizInterceptorModel/BizObserveModel/BizSubscribeModel
///      + `_gen/_*` 头注 verbatim「generate from /nop/schema/biz/xbiz.xdef」）
/// xdef 语义映射：`!` 前缀=必需属性；`!type=default`=带缺省的必需类型标注；
/// `xdef:unique-attr`=该层唯一性约束；`xdef:ref`=共享子定义面（BizActionModel）。
/// 上游 NopException 错误码体系=宿主，本面以 fail-closed 变体集合投影
/// （错误可判定、不可静默通过）。

///|
#derive(Eq, Debug)
pub(all) enum BizModelError {
  /// 必需属性缺失（元素, 属性名）——xbiz.xdef `!attr` 面
  /// （action/loader/arg `name`、tcc `cancelMethod`、observe `id/from/eventPattern`）。
  MissingAttr(String, String)
  /// 必需属性存在但为空串（`!string`/`!var-name` 非空语义）。
  EmptyAttr(String, String)
  /// 属性类型面不符（元素, 属性名, 期望类型）——`!boolean=false` 族收
  /// true/false、`!int` 收十进制整数。
  BadAttrType(String, String, String)
  /// 唯一性约束违反（层/范围, 重复名）——`xdef:unique-attr` 面
  /// （arg.name 逐 action/loader；key-attr=kind+name）。
  DuplicateName(String, String)
  /// XML 良构解析失败（上游 XmlError 投影为字符串载荷）。
  ParseError(String)
  /// 根元素不是 `<biz>`（xdef 根面）。
  BadRoot(String)
  /// `x:extends` 目标未解析（fail-closed：相对 sibling 碎片/绝对路径/super 基座）。
  UnresolvedExtends(String)
}

///|
/// 全绿判定：错误集为空即契约绿（912/912 闭包计数用）。
pub fn BizModelError::is_green(errors : Array[BizModelError]) -> Bool {
  errors.is_empty()
}
