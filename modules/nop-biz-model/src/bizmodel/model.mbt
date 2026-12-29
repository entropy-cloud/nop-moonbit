/// BizModel 模型面结构投影。
/// 上游锚：nop-kernel/nop-xdefs/…/biz/xbiz.xdef（116 行，xdef:name="BizModel"，
/// xdef:bean-package="io.nop.biz.model"）+ nop-service-framework/nop-biz/
/// src/main/java/io/nop/biz/model/_gen/_*.java（属性面逐字段）。
/// 布尔缺省语义：xbiz.xdef `!boolean=false` 族（disabled/idempotent/safe/async/
/// bizSequential/mandatory/autoCreateField/publicAccess/bo:triggerStateChange）
/// → 缺省 false（_gen 生成类 boolean 字段初值 false 同构）。
/// 投影级边界（Closed Adjudication ⑤）：本面只投影模型可观察属性/子元素存在性
/// 与类型面；运行时执行（invoke/装饰器链/事务包裹/auth 强制/CrudBiz 语义）
/// = nop-service-runtime-compat WI2 与既有 `modules/nop-biz` 运行时面（零触碰）。

///|
/// action 声明种类（actions 层 xdef:key-attr="name"，kind+name 为合并键；
/// xdef:check-ns="graphql,task,bo" — query/mutation/subscription 投影 graphql 面）。
#derive(Eq, Debug)
pub(all) enum BizActionKind {
  Query
  Mutation
  Subscription
  /// 内部函数，不对外暴露为 graphql 操作（xbiz.xdef L79 注记 verbatim）
  /// ——注册计数，不投影（Closed Adjudication ③）。
  Internal
}

///|
/// auth 声明面（xbiz.xdef L35 `auth xdef:ref="../schema/auth.xdef"`；
/// 实锚 nop-kernel/nop-xdefs/…/_vfs/nop/schema/schema/auth.xdef：
/// roles="csv-set" permissions="multi-csv-set" publicAccess="!boolean=false"
/// skipWhenNoAuth="boolean"）。auth 强制语义=nop-service-runtime-compat WI4
/// （本面只投影声明）。
#derive(Eq, Debug)
pub(all) struct BizAuthModel {
  roles : Array[String]
  permissions : Array[String]
  public_access : Bool
  skip_when_no_auth : Bool
}

///|
/// `<txn transactional="boolean" txnGroup="string" propagation="enum:…"/>`
/// （BizTxnModel；投影级——不执行事务包裹）。
#derive(Eq, Debug)
pub(all) struct BizTxnModel {
  transactional : Bool
  txn_group : String?
  propagation : String?
}

///|
/// `<tcc confirmMethod="var-name" cancelMethod="!var-name"/>`（BizTccModel）。
#derive(Eq, Debug)
pub(all) struct BizTccModel {
  confirm_method : String?
  cancel_method : String
}

///|
/// `<maker-checker tryMethod="var-name" cancelMethod="var-name"/>`
/// （BizMakerCheckerModel）。
#derive(Eq, Debug)
pub(all) struct BizMakerCheckerModel {
  try_method : String?
  cancel_method : String?
}

///|
/// `<cache cacheName="string" cacheKeyExpr="expr"/>`（BizCacheModel；
/// BizCacheEvictModel 同形）。
#derive(Eq, Debug)
pub(all) struct BizCacheModel {
  cache_name : String?
  cache_key_expr : String?
}

///|
/// `<arg name="!var-name" mandatory="!boolean=false" … xdef:unique-attr="name"/>`
/// （BizActionArgModel；action/loader 层 arg xdef:unique-attr="name"）。
#derive(Eq, Debug)
pub(all) struct BizActionArgModel {
  name : String
  mandatory : Bool
  display_name : String?
  arg_type : String?
  graphql_type : String?
  kind : String?
  schema_type : String?
}

///|
/// `<return name="string" mandatory="!boolean=false" type="generic-type"
/// graphql:type="string"/>`（BizReturnModel）。
#derive(Eq, Debug)
pub(all) struct BizReturnModel {
  name : String?
  mandatory : Bool
  return_type : String?
  graphql_type : String?
  schema_type : String?
}

///|
/// BizActionModel 全形（xbiz.xdef L30-70 `<query>` xdef:name="BizActionModel"；
/// mutation L72 / subscription L74 / action L79 经 `xdef:ref="BizActionModel"`
/// 共享同一属性面；mutation 另带 `bo:triggerStateChange="!boolean=false"`）。
#derive(Eq, Debug)
pub(all) struct BizActionModel {
  kind : BizActionKind
  name : String
  display_name : String?
  executor : String?
  biz_sequential : Bool
  task_name : String?
  timeout : Int32?
  disabled : Bool
  idempotent : Bool
  safe : Bool
  is_async : Bool
  args_normalizer : String?
  /// `bo:triggerStateChange` 面（mutation 声明 `!boolean=false`；语料 1 项 ="true"：
  /// nop-sys state-machine publish/unpublish）。
  bo_trigger_state_change : Bool
  auth : BizAuthModel?
  txn : BizTxnModel?
  tcc : BizTccModel?
  maker_checker : BizMakerCheckerModel?
  cache : BizCacheModel?
  cache_evicts : Array[BizCacheModel]
  args : Array[BizActionArgModel]
  return_model : BizReturnModel?
  source : String?
}

///|
/// `<loader name="!string" disabled="!boolean=false" autoCreateField="!boolean=false"
/// argsNormalizer="bean-name"/>`（BizLoaderModel；xbiz.xdef L82-98）。
#derive(Eq, Debug)
pub(all) struct BizLoaderModel {
  name : String
  disabled : Bool
  auto_create_field : Bool
  args_normalizer : String?
  auth : BizAuthModel?
  cache : BizCacheModel?
  args : Array[BizActionArgModel]
  return_model : BizReturnModel?
  source : String?
}

///|
/// `<interceptor name="!string" order="!int=100" forAnnotations="class-name-set"
/// forMethods="word-set"/>`（BizInterceptorModel；声明面，不执行拦截链）。
#derive(Eq, Debug)
pub(all) struct BizInterceptorModel {
  name : String
  order : Int32
  for_annotations : Array[String]
  for_methods : Array[String]
  source : String?
}

///|
/// `<observe id="!string" from="!string" eventPattern="!string"/>`
/// （BizObserveModel；声明面，不订阅 EventBus）。
#derive(Eq, Debug)
pub(all) struct BizObserveModel {
  id : String
  from : String
  event_pattern : String
  source : String?
}

///|
/// 根 `<biz>` 模型面（BizModel.java/_gen/_BizModel.java：
/// wfName/metaDir/implements/disabledActions/inheritActions/actions/loaders/
/// interceptors/state-machine/observes）。
#derive(Eq, Debug)
pub(all) struct BizModelFace {
  x_schema : String?
  /// 根 `x:extends`（wire-only 解析见 parse.mbt；语料 230 项）。
  x_extends : String?
  wf_name : String?
  meta_dir : String?
  tag_set : Array[String]
  /// `graphql:base` csv-set 面（xbiz.xdef L9-13 根声明 graphql:base="csv-set"；
  /// 语料 4 根携带，如 "crud"）。
  graphql_base : Array[String]
  implements : Array[String]
  /// word-set 面（xbiz.xdef L16-20；强制禁用/白名单继承的 action 名集合）。
  disabled_actions : Array[String]
  inherit_actions : Array[String]
  actions : Array[BizActionModel]
  loaders : Array[BizLoaderModel]
  interceptors : Array[BizInterceptorModel]
  observes : Array[BizObserveModel]
  has_state_machine : Bool
  /// `x:gen-extends`/`x:post-extends` 声明面在场（语料 224/225 项；含
  /// biz-gen:DefaultBizGenExtends/DefaultBizPostExtends 与 bo: 内置动作声明；
  /// wire-only 记录，不重复合并器）。
  has_gen_extends : Bool
  has_post_extends : Bool
  /// gen/post 面内 `bo:` 内置动作声明元素计数（bo:DoFindPage 族；语料 4+1）。
  bo_builtin_decls : Int32
}

///|
/// xdef:default-extends face：xbiz.xdef 根声明
/// `xdef:default-extends="/nop/core/defaults/default.xbiz"`，该资源全仓不存在；
/// 上游语义=nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xdef/impl/
/// XDefinition.java:70-75 缺资源 ignore（nop.xdef.ignore-unknown-default-extends），
/// 语料零项解析它——钉为可观察事实，不发明文件（Closed Adjudication ③）。
pub const XBI_DEF_DEFAULT_EXTENDS : String = "/nop/core/defaults/default.xbiz"

///|
#derive(Eq, Debug)
pub(all) enum DefaultExtendsFace {
  /// 资源在盘可解析（本仓语料 VFS 恒否）。
  Resolved(String)
  /// 缺资源 ignore（XDefinition.java:70-75 可观察语义）。
  Ignored(String)
}

///|
pub fn default_extends_face(resource_exists : Bool) -> DefaultExtendsFace {
  if resource_exists {
    DefaultExtendsFace::Resolved(XBI_DEF_DEFAULT_EXTENDS)
  } else {
    DefaultExtendsFace::Ignored(XBI_DEF_DEFAULT_EXTENDS)
  }
}

///|
/// xbiz.xdef 根 `xdef:check-ns` 面verbatim（graphql,task,bo 三命名空间校验声明）。
pub const XDEF_CHECK_NS : String = "graphql,task,bo"

///|
/// csv-set / word-set 面：逗号分隔、去空白、丢空段（graphql:base/
/// disabledActions/inheritActions/auth roles 同一扫描形）。
pub fn csv_set(s : String) -> Array[String] {
  let out : Array[String] = []
  for part in s.split(",") {
    let v = trim_ws(part.to_owned())
    if !v.is_empty() {
      out.push(v)
    }
  }
  out
}

///|
/// 逐字符空白 trim（本投影内自足，不引宿主面）。
pub fn trim_ws(s : String) -> String {
  let n = s.char_length()
  let mut a = 0
  let mut b = n
  while a < b {
    match s.get_char(a) {
      Some(c) if c == ' ' || c == '\t' || c == '\n' || c == '\r' => a = a + 1
      _ => break
    }
  }
  while b > a {
    match s.get_char(b - 1) {
      Some(c) if c == ' ' || c == '\t' || c == '\n' || c == '\r' => b = b - 1
      _ => break
    }
  }
  let buf = StringBuilder()
  for i in a..<b {
    match s.get_char(i) {
      Some(c) => buf.write_char(c)
      None => ()
    }
  }
  buf.to_string()
}

///|
/// GraphQL 操作面投影（method→operation 同形，Closed Adjudication ③）：
/// query/subscription 投影查询型操作、mutation 投影变更型操作；
/// 内部 `action`（xbiz.xdef L79「内部函数，不对外暴露为graphql操作」）
/// 不投影——仅注册计数 internal_registered。
#derive(Eq, Debug)
pub(all) struct BizGraphQLOperation {
  name : String
  /// auth 声明面投影：publicAccess=true（声明公开）或无 auth 声明。
  auth_declared : Bool
  auth_public : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct BizGraphQLFace {
  queries : Array[BizGraphQLOperation]
  mutations : Array[BizGraphQLOperation]
  subscriptions : Array[BizGraphQLOperation]
  /// 内部 action 注册计数（registered-not-projected）。
  internal_registered : Int32
}

///|
fn op_of(a : BizActionModel) -> BizGraphQLOperation {
  let auth = a.auth
  {
    name: a.name,
    auth_declared: auth is Some(_),
    auth_public: match auth {
      Some(x) => x.public_access
      None => false
    },
  }
}

///|
pub fn BizModelFace::graphql_face(self : BizModelFace) -> BizGraphQLFace {
  let queries : Array[BizGraphQLOperation] = []
  let mutations : Array[BizGraphQLOperation] = []
  let subs : Array[BizGraphQLOperation] = []
  let mut internal = 0
  for a in self.actions {
    match a.kind {
      BizActionKind::Query => queries.push(op_of(a))
      BizActionKind::Mutation => mutations.push(op_of(a))
      BizActionKind::Subscription => subs.push(op_of(a))
      BizActionKind::Internal => internal = internal + 1
    }
  }
  { queries, mutations, subscriptions: subs, internal_registered: internal, }
}

///|
/// 内置动作族 bo: 声明面（bo:triggerStateChange + gen/post 面内 bo:DoFindPage
/// 族声明元素）：投影级，状态机执行语义=engine 族 carrier。
#derive(Eq, Debug)
pub(all) struct BizBuiltinActionFace {
  /// 任一 mutation 携带 bo:triggerStateChange=true。
  has_trigger_state_change : Bool
  /// gen/post 面内 bo: 内置动作声明元素总数。
  builtin_decl_count : Int32
}

///|
pub fn BizModelFace::builtin_action_face(
  self : BizModelFace,
) -> BizBuiltinActionFace {
  let mut trig = false
  for a in self.actions {
    if a.kind is Mutation && a.bo_trigger_state_change {
      trig = true
    }
  }
  { has_trigger_state_change: trig, builtin_decl_count: self.bo_builtin_decls, }
}
