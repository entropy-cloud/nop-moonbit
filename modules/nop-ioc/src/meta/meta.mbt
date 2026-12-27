/// nop-ioc/meta — BeanMeta 显式元数据表 + trait-impl-即-元对象属性读写面（INV-4/5/6）。
/// 上游只读探针（path@commit 钉定，ISS-0045）：
///   /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-kernel/nop-api-core/src/main/java/io/nop/api/core/ioc/IBeanContainer.java
///   nop-kernel/nop-api-core/src/main/java/io/nop/api/core/ioc/StaticBeanContainer.java
///   nop-core-framework/nop-ioc/src/main/java/io/nop/ioc/IocConstants.java
///   nop-core-framework/nop-ioc/src/main/java/io/nop/ioc/api/IBeanScope.java
/// 设计输入（已验证 scratch，原位保留）：examples/prototypes/porting_verify/no_reflection/

///|
/// 属性值建模：复用 scratch §5 最小形状（后续对接 WI 扩展）。
#derive(Eq, Debug)
pub(all) enum PropValue {
  S(String)
  I(Int32)
}

///|
/// 属性元数据：= BeanPropertyModel 的 name/readable/writable 最小面（INV-5/6）。
#derive(Eq, Debug)
pub(all) struct PropMeta {
  name : String
  readable : Bool
  writable : Bool
}

///|
/// 注解种类闭合枚举：= 上游注解族 @Inject/InjectValue/BeanMethod/Description 的
/// 类型级承载（INV-6：按注解类型查询走枚举 match 判定，零字符串解析）。
#derive(Eq, Debug)
pub(all) enum AnnotationKind {
  KInject
  KInjectValue
  KBeanMethod
  KDescription
}

///|
/// 注解信息：= 注解实例的显式结构体字段承载（INV-5：注解携带信息进模型层，不丢失）。
#derive(Eq, Debug)
pub(all) struct AnnotationInfo {
  kind : AnnotationKind
  value : String?
}

///|
/// scope 语义子集：= IocConstants SCOPE_SINGLETON/"singleton" 与
/// SCOPE_PROTOTYPE/"prototype"（上游 scope 实态两值；task/custom scope = 降级）。
#derive(Eq, Debug)
pub(all) enum BeanScope {
  Singleton
  Prototype
}

///|
/// scope 名称：= IocConstants 字符串实态。
pub fn BeanScope::name(self : BeanScope) -> String {
  match self {
    Singleton => "singleton"
    Prototype => "prototype"
  }
}

///|
/// BeanMeta 显式元数据表：= IBeanDefinition 的消费面子集——bean 名/类型标签/
/// 依赖名列表/scope/生命周期钩子名/注解信息全部为结构体字段（INV-5/6；
/// bean XML 模型族 = 后续对接 WI，本结构为装配期纯函数与注解扫描的数据底座）。
#derive(Eq, Debug)
pub(all) struct BeanMeta {
  name : String
  type_tag : String
  deps : Array[String]
  scope : BeanScope
  init_method : String?
  destroy_method : String?
  annotations : Array[AnnotationInfo]
}

///|
/// BeanMeta 构造：必填面直传，可选项显式 None。
pub fn BeanMeta::make(
  name~ : String,
  type_tag~ : String,
  deps~ : Array[String],
  scope~ : BeanScope,
  init_method~ : String? = None,
  destroy_method~ : String? = None,
  annotations~ : Array[AnnotationInfo] = [],
) -> BeanMeta {
  { name, type_tag, deps, scope, init_method, destroy_method, annotations, }
}

///|
/// 按注解类型查询：枚举 match 判定（INV-6 可判定，零字符串解析）。
pub fn BeanMeta::has_annotation(self : BeanMeta, kind : AnnotationKind) -> Bool {
  for ann in self.annotations {
    if ann.kind == kind {
      return true
    }
  }
  false
}

///|
/// 描述注解取值：kind 命中时返回其 value（消费面直读结构体，AnnotationProxy
/// 动态代理不再需要——Evidence §4 结论）。
pub fn BeanMeta::annotation_value(
  self : BeanMeta,
  kind : AnnotationKind,
) -> String? {
  for ann in self.annotations {
    if ann.kind == kind {
      return ann.value
    }
  }
  None
}

///|
/// 错误族：复用 scratch BeanError 形状（INV-1 缺 bean 报错非 null，=
/// StaticBeanContainer.getBean 抛 IllegalArgumentException）并扩展装配期/
/// 消歧/动态桥接变体。
#derive(Eq, Debug)
pub(all) suberror BeanError {
  UnknownBean(name~ : String)
  UnknownProp(bean~ : String, name~ : String)
  MissingDependency(bean~ : String, dep~ : String)
  CycleDetected(cycle~ : String)
  NoCandidate(type_tag~ : String)
  AmbiguousCandidate(type_tag~ : String, candidates~ : Array[String])
  UnsupportedDynValue(desc~ : String)
}

///|
/// trait 分派：每种 bean 类型一个 impl（= IClassModel 每类一实例）。
/// 非泛型 trait + Self 方法 + `fn[T : BeanOps]` 泛型自由函数（泛型 trait
/// 声明本工具链 parse error——WI3 偏差①先例；Draft Review 约束④钉定形状）。
pub(open) trait BeanOps {
  fn get_prop(Self, name : String) -> PropValue raise BeanError
  fn set_prop(Self, name : String, v : PropValue) -> Unit raise BeanError
  fn prop_meta(Self) -> Array[PropMeta]
}

///|
/// 示例 bean A：= Java POJO（mut 属性显式可变）。
#derive(Eq, Debug)
pub(all) struct UserService {
  mut name : String
  mut retries : Int32
}

///|
/// 类型级 meta 表：编译期写死（= ClassModelBuilder 生成物）。
fn user_service_meta() -> Array[PropMeta] {
  [
    { name: "name", readable: true, writable: true, },
    { name: "retries", readable: true, writable: true, },
  ]
}

///|
pub impl BeanOps for UserService with fn get_prop(self, name) {
  match name {
    "name" => PropValue::S(self.name)
    "retries" => PropValue::I(self.retries)
    _ => raise BeanError::UnknownProp(bean="UserService", name~)
  }
}

///|
pub impl BeanOps for UserService with fn set_prop(self, name, v) {
  match name {
    "name" =>
      match v {
        PropValue::S(s) => self.name = s
        _ => raise BeanError::UnknownProp(bean="UserService", name~)
      }
    "retries" =>
      match v {
        PropValue::I(n) => self.retries = n
        _ => raise BeanError::UnknownProp(bean="UserService", name~)
      }
    _ => raise BeanError::UnknownProp(bean="UserService", name~)
  }
}

///|
pub impl BeanOps for UserService with fn prop_meta(_self) {
  user_service_meta()
}

///|
/// 示例 bean B：第二静态类型（异构消歧/依赖序装配测试载体）。
#derive(Eq, Debug)
pub(all) struct OrderService {
  mut owner : String
}

///|
fn order_service_meta() -> Array[PropMeta] {
  [{ name: "owner", readable: true, writable: true, }]
}

///|
pub impl BeanOps for OrderService with fn get_prop(self, name) {
  match name {
    "owner" => PropValue::S(self.owner)
    _ => raise BeanError::UnknownProp(bean="OrderService", name~)
  }
}

///|
pub impl BeanOps for OrderService with fn set_prop(self, name, v) {
  match name {
    "owner" =>
      match v {
        PropValue::S(s) => self.owner = s
        _ => raise BeanError::UnknownProp(bean="OrderService", name~)
      }
    _ => raise BeanError::UnknownProp(bean="OrderService", name~)
  }
}

///|
pub impl BeanOps for OrderService with fn prop_meta(_self) {
  order_service_meta()
}

///|
/// 泛型分派：属性读（= BeanTool.getProperty，trait 约束静态落实，INV-4）。
pub fn[T : BeanOps] read_prop(
  bean : T,
  name : String,
) -> PropValue raise BeanError {
  bean.get_prop(name)
}

///|
/// 泛型分派：属性写（INV-4：写入后直接字段可见 = 同一存储）。
pub fn[T : BeanOps] write_prop(
  bean : T,
  name : String,
  v : PropValue,
) -> Unit raise BeanError {
  bean.set_prop(name, v)
}

///|
/// 泛型分派：元表读（非泛型处 trait 方法点调用需限定——guide G6 / PB5a 事实）。
pub fn[T : BeanOps] read_meta(bean : T) -> Array[PropMeta] {
  BeanOps::prop_meta(bean)
}

///|
/// 限定调用面（guide G6：非泛型处 trait 方法用 `Trait::method` 显式形；
/// 兼作跨包消费 impl 的活性锚——registry 泛型实例化点之外的可直调入口）。
pub fn UserService::ops_get(
  self : UserService,
  name : String,
) -> PropValue raise BeanError {
  BeanOps::get_prop(self, name)
}

///|
pub fn UserService::ops_set(
  self : UserService,
  name : String,
  v : PropValue,
) -> Unit raise BeanError {
  BeanOps::set_prop(self, name, v)
}

///|
pub fn OrderService::ops_get(
  self : OrderService,
  name : String,
) -> PropValue raise BeanError {
  BeanOps::get_prop(self, name)
}

///|
pub fn OrderService::ops_set(
  self : OrderService,
  name : String,
  v : PropValue,
) -> Unit raise BeanError {
  BeanOps::set_prop(self, name, v)
}
