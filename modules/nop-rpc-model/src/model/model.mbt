/// ApiModel 模型面结构投影。
/// 上游锚：nop-kernel/nop-xdefs/…/api.xdef（xdef:name Api*Model 全族，
/// xdef:bean-package="io.nop.rpc.model"）+ nop-network/nop-rpc/nop-rpc-model/
/// src/main/java/io/nop/rpc/model/_gen/_Api*.java（属性面逐字段）。
/// 布尔缺省语义：api.xdef `!boolean=false` → mandatory/mutation/streamRequest/
/// streamResponse 缺省 false（_gen 生成类 boolean 字段初值 false 同构）。

///|
/// `<option name="!string" value="!any"/>`（ApiOptionModel；xdef:unique-attr="name"）。
#derive(Eq, Debug)
pub(all) struct ApiOptionModel {
  name : String
  value : String
}

///|
/// `<import from="!string" as="var-name" public="boolean"/>`
/// （ApiImportModel；xdef:unique-attr="from"）。
#derive(Eq, Debug)
pub(all) struct ApiImportModel {
  from : String
  as_name : String?
  is_public : Bool
}

///|
/// `<domain name="!string" …/>`（ApiDomainModel；domains 层 xdef:key-attr="name"）。
#derive(Eq, Debug)
pub(all) struct ApiDomainModel {
  name : String
  display_name : String?
  std_domain : String?
  std_sql_type : String?
  std_data_type : String?
  precision : Int32?
  scale : Int32?
}

///|
/// `<dict name="!string" xdef:ref="/nop/schema/orm/dict.xdef"/>`
/// （dicts 层 xdef:key-attr="name"；dict 体=宿主 orm/dict.xdef 引擎）。
#derive(Eq, Debug)
pub(all) struct ApiDictModel {
  name : String
}

///|
/// `<field name="!string" mandatory="!boolean=false" propId="!int" …/>`
/// （ApiMessageFieldModel；message 层 field xdef:unique-attr="name"；
/// _gen/_ApiMessageFieldModel.java：binaryScalarType/defaultValue 属性面）。
#derive(Eq, Debug)
pub(all) struct ApiMessageFieldModel {
  name : String
  mandatory : Bool
  prop_id : Int32
  display_name : String?
  tag_set : String?
  binary_scalar_type : String?
  default_value : String?
  /// `<schema …/>` 子元素（xdef:ref schema.xdef；本面只取 type 属性投影）。
  schema_type : String?
  options : Array[ApiOptionModel]
}

///|
/// `<message name="!class-name" … baseClass="generic-type" interfaces="generic-type-list"/>`
/// （ApiMessageModel；messages 层 xdef:key-attr="name" + xdef:unique-attr="name"，
/// api.xdef 注记：消息类名在整个 API 定义范围内唯一）。
#derive(Eq, Debug)
pub(all) struct ApiMessageModel {
  name : String
  display_name : String?
  tag_set : String?
  base_class : String?
  interfaces : String?
  fields : Array[ApiMessageFieldModel]
  options : Array[ApiOptionModel]
}

///|
/// `<method name="!var-name" streamRequest="!boolean=false" streamResponse="!boolean=false"
/// requestMessage="class-name" responseMessage="!generic-type" mutation="!boolean=false"/>`
/// （ApiMethodModel；service 层 method xdef:unique-attr="name"；
/// responseMessage 必需——`!generic-type`，requestMessage 可选）。
#derive(Eq, Debug)
pub(all) struct ApiMethodModel {
  name : String
  display_name : String?
  tag_set : String?
  stream_request : Bool
  stream_response : Bool
  request_message : String?
  response_message : String
  mutation : Bool
  options : Array[ApiOptionModel]
}

///|
/// `<service name="!var-name" className="!class-name" tagSet="word-set"/>`
/// （ApiServiceModel；services 层 xdef:key-attr="name" + xdef:unique-attr="name"）。
#derive(Eq, Debug)
pub(all) struct ApiServiceModel {
  name : String
  class_name : String
  display_name : String?
  tag_set : String?
  methods : Array[ApiMethodModel]
  options : Array[ApiOptionModel]
}

///|
/// `<api apiPackageName="package-name" …/>` 根面（ApiModel.java/_gen/_ApiModel.java：
/// apiPackageName/dicts/domains/imports/messages/options/services）。
#derive(Eq, Debug)
pub(all) struct ApiModel {
  api_package_name : String?
  description : String?
  imports : Array[ApiImportModel]
  options : Array[ApiOptionModel]
  domains : Array[ApiDomainModel]
  dicts : Array[ApiDictModel]
  messages : Array[ApiMessageModel]
  services : Array[ApiServiceModel]
}

///|
/// 必需 ext 属性面：api.xdef **不声明** ext:*；八个属性由 codegen 模板消费
/// （nop-kernel/nop-codegen/…/templates/api/@init.xrun + crud-api/@init.xrun +
/// codegen/xlib/gen.xlib），是生成的前置存在性面。语料实锚：
///   nop-wf/nop-wf-api/…/nop/wf/model/nop-wf.api.xml
///   nop-rule/nop-rule-api/…/nop/rule/model/nop-rule.api.xml
/// （本 family 全部 2 个唯一 relPath，8 属性逐字在场）。
#derive(Eq, Debug)
pub(all) struct ApiExtAttrs {
  ext_app_name : String
  ext_service_module_name : String
  ext_service_package_name : String
  ext_api_module_name : String
  ext_maven_group_id : String
  ext_maven_artifact_id : String
  ext_maven_version : String
  ext_platform_version : String
}

///|
/// 必需 ext 属性名 verbatim（RpcModelConstants.EXT_PROTO_VERSION="ext:protoVersion"
/// 同前缀约定面；本表=templates/api/@init.xrun 消费的 8 属性）。
pub fn required_ext_attr_names() -> Array[String] {
  [
    "ext:appName", "ext:serviceModuleName", "ext:servicePackageName", "ext:apiModuleName",
    "ext:mavenGroupId", "ext:mavenArtifactId", "ext:mavenVersion", "ext:platformVersion",
  ]
}

///|
/// 对外生成操作契约投影面（method→operation）：
/// 下游消费实证 nop-ai/nop-ai-coder/…/ApiModelToJava.java、
/// nop-service-framework/nop-graphql/nop-graphql-grpc/…/GraphQLToApiModel.java。
/// typed RPC 运行时调用契约=nop-api-compat WI8（本面只投影模型可观察属性）。
#derive(Eq, Debug)
pub(all) struct ApiOperationFace {
  service_name : String
  method_name : String
  request_message : String?
  response_message : String
  mutation : Bool
  stream_request : Bool
  stream_response : Bool
}

///|
/// 全模型方法→操作面投影（service×method 文档序）。
pub fn ApiModel::operation_faces(self : ApiModel) -> Array[ApiOperationFace] {
  let out : Array[ApiOperationFace] = []
  for svc in self.services {
    for m in svc.methods {
      out.push({
        service_name: svc.name,
        method_name: m.name,
        request_message: m.request_message,
        response_message: m.response_message,
        mutation: m.mutation,
        stream_request: m.stream_request,
        stream_response: m.stream_response,
      })
    }
  }
  out
}

///|
/// Delta/继承投影契约面（声明面，不重复合并器）：
/// api.xml 是 xdef 模型，走 xdsl `x:extends`/`_vfs/_delta` 合并；
/// 合并器已交付=`modules/nop-delta`（本 module 消费其先例，不重写）。
/// 语料头 `<!--__XGEN_FORCE_OVERRIDE__-->` 为 xgen 强制覆盖标记（实证在 2/2 语料）。
#derive(Eq, Debug)
pub(all) struct ApiDeltaFace {
  /// 根 `x:schema` 属性值（语料="/nop/schema/api.xdef"）。
  x_schema : String?
  /// 文本头部 __XGEN_FORCE_OVERRIDE__ 标记在场。
  force_override_marker : Bool
  /// 根 `x:extends` 属性值（Delta 定制文件承载；两个内置语料均无——内置模型是源头模型）。
  x_extends : String?
}

///|
pub const FORCE_OVERRIDE_MARKER : String = "__XGEN_FORCE_OVERRIDE__"

///|
pub fn ApiDeltaFace::of(
  x_schema : String?,
  x_extends : String?,
  text : String,
) -> ApiDeltaFace {
  {
    x_schema,
    x_extends,
    force_override_marker: text.contains(FORCE_OVERRIDE_MARKER),
  }
}
