/// porting_verify/no_reflection — 07-porting-difficulties/nop-platform/02-no-reflection.md §5
/// [V] 验证包：反射替代 = trait 分派 + 编译期 meta 表 + 显式 registry（最小实现）。

///|
/// 属性值建模（最小化；完整版接 Value enum）
#derive(Eq, Debug)
pub enum PropValue {
  S(String)
  I(Int32)
}

///|
/// 属性元数据：= BeanPropertyModel 的 name/readable/writable 最小面（INV-5/6）
#derive(Eq, Debug)
pub struct PropMeta {
  name : String
  readable : Bool
  writable : Bool
}

///|
/// 缺 bean / 属性不存在：= StaticBeanContainer.getBean 抛 IllegalArgumentException（INV-1）
#derive(Eq, Debug)
pub suberror BeanError {
  UnknownBean(name~ : String)
  UnknownProp(bean~ : String, name~ : String)
}

///|
/// trait 分派：每种 bean 类型一个 impl（= IClassModel 每类一实例）
pub trait BeanOps {
  fn get_prop(Self, name : String) -> PropValue raise BeanError
  fn set_prop(Self, name : String, v : PropValue) -> Unit raise BeanError
  fn prop_meta(Self) -> Array[PropMeta]
}

///|
/// 示例 bean：= Java POJO
#derive(Eq, Debug)
pub struct UserService {
  mut name : String
  mut retries : Int32
}

///|
/// 类型级 meta 表：编译期写死（= ClassModelBuilder 生成物）
fn user_service_meta() -> Array[PropMeta] {
  [
    { name: "name", readable: true, writable: true, },
    { name: "retries", readable: true, writable: true, },
  ]
}

///|
/// impl = 该类型反射模型的手写/生成实例（产出可由 codegen/derive 宏生成）
impl BeanOps for UserService with fn get_prop(self, name) {
  match name {
    "name" => PropValue::S(self.name)
    "retries" => PropValue::I(self.retries)
    _ => raise BeanError::UnknownProp(bean="UserService", name~)
  }
}

///|
impl BeanOps for UserService with fn set_prop(self, name, v) {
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
impl BeanOps for UserService with fn prop_meta(_self) {
  user_service_meta()
}

///|
/// 异构 bean 装箱（保持分派同构）：装箱值自身实现 BeanOps，注册表调用面同构
#derive(Eq, Debug)
pub enum BeanRef {
  UserService(UserService)
}

///|
impl BeanOps for BeanRef with fn get_prop(self, name) {
  match self {
    UserService(b) => read_prop(b, name)
  }
}

///|
impl BeanOps for BeanRef with fn set_prop(self, name, v) {
  match self {
    UserService(b) => write_prop(b, name, v)
  }
}

///|
impl BeanOps for BeanRef with fn prop_meta(self) {
  match self {
    UserService(b) => BeanOps::prop_meta(b)
  }
}

///|
/// 注册表：编译期/装配期构造的显式 registry（= IBeanContainer 查找面，INV-1/2）
#derive(Eq, Debug)
pub struct BeanRegistry {
  by_name : Map[String, BeanRef]
}

///|
pub fn BeanRegistry::new() -> BeanRegistry {
  { by_name: Map([]), }
}

///|
pub fn BeanRegistry::register(
  self : BeanRegistry,
  name : String,
  bean : BeanRef,
) -> Unit {
  self.by_name[name] = bean
}

///|
pub fn BeanRegistry::get(
  self : BeanRegistry,
  name : String,
) -> BeanRef raise BeanError {
  match self.by_name.get(name) {
    Some(bean) => bean
    None => raise BeanError::UnknownBean(name~)
  }
}

///|
/// 按类型查找（= tryGetBeanByType(clazz) + findAutowireCandidate 消歧入口，INV-2）
pub fn BeanRegistry::try_get_by_type(
  self : BeanRegistry,
  matcher : (BeanRef) -> Bool,
) -> BeanRef? {
  for _, bean in self.by_name {
    if matcher(bean) {
      return Some(bean)
    }
  }
  None
}

///|
/// 泛型分派：属性读（= BeanTool.getProperty，trait 约束静态落实，INV-4）
pub fn[T : BeanOps] read_prop(
  bean : T,
  name : String,
) -> PropValue raise BeanError {
  bean.get_prop(name)
}

///|
/// 泛型分派：属性写（INV-4）
pub fn[T : BeanOps] write_prop(
  bean : T,
  name : String,
  v : PropValue,
) -> Unit raise BeanError {
  bean.set_prop(name, v)
}

///|
/// 装配期构造：= bean XML 解析后逐条注册（构造注入顺序显式可见，INV-3）
pub fn build_registry() -> BeanRegistry {
  let reg = BeanRegistry::new()
  let svc = { name: "default", retries: 3, }
  reg.register("userService", BeanRef::UserService(svc))
  reg
}

///|
test "registry 按名查找" {
  let reg = build_registry()
  let bean = reg.get("userService")
  assert_eq(read_prop_to_option(bean, "name"), Some(PropValue::S("default")))
}

///|
test "缺失 bean 报错路径" {
  let reg = build_registry()
  let outcome : Result[BeanRef, Error] = try reg.get("nope") catch {
    err => Err(err)
  } noraise {
    b => Ok(b)
  }
  match outcome {
    Err(BeanError::UnknownBean(name~)) => assert_eq(name, "nope")
    _ => fail("expected UnknownBean")
  }
}

///|
test "属性可写回并读回" {
  let reg = build_registry()
  let bean = reg.get("userService")
  write_prop(bean, "retries", PropValue::I(9)) catch {
    _e => fail("unexpected error")
  }
  assert_eq(read_prop_to_option(bean, "retries"), Some(PropValue::I(9)))
}

///|
test "属性元数据表可读" {
  let reg = build_registry()
  let bean = reg.get("userService")
  let metas = BeanOps::prop_meta(bean)
  assert_eq(metas.length(), 2)
  assert_eq(metas[0].name, "name")
  assert_true(metas[0].writable)
}

///|
test "不存在属性报错路径" {
  let reg = build_registry()
  let bean = reg.get("userService")
  let outcome : Result[PropValue, Error] = Ok(try_get_prop(bean, "nope")) catch {
    e => Err(e)
  }
  match outcome {
    Err(BeanError::UnknownProp(name~, ..)) => assert_eq(name, "nope")
    _ => fail("expected UnknownProp")
  }
}

///|
test "按类型查找命中唯一 bean" {
  let reg = build_registry()
  let found = reg.try_get_by_type(fn(b) {
    match b {
      BeanRef::UserService(_) => true
    }
  })
  assert_true(found is Some(_))
  assert_true(reg.try_get_by_type(fn(_b) { false }) is None)
}

///|
fn[T : BeanOps] read_prop_to_option(bean : T, name : String) -> PropValue? {
  let r : Result[PropValue, Error] = Ok(read_prop(bean, name)) catch {
    _ => Err(BeanError::UnknownProp(bean="?", name~))
  }
  match r {
    Ok(v) => Some(v)
    Err(_) => None
  }
}

///|
fn[T : BeanOps] try_get_prop(bean : T, name : String) -> PropValue raise Error {
  bean.get_prop(name)
}
