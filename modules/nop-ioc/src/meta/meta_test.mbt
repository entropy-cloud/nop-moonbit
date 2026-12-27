/// meta 包测试：trait 元对象属性读写（INV-4）、meta 表查询（INV-5/6）、
/// 错误路径（UnknownProp）。黑盒测试：@meta 限定；fixture 类型本包顶层层内
/// 定义（测试块内不可声明本地类型——WI5 先例）。

///|
/// fixture A：第二静态类型（包外实现 @meta.BeanOps = orphan impl 合法位，
/// trait 或类型任一在本包即可——WI15 先例）。
#derive(Eq, Debug)
struct FixtureBeanA {
  mut label : String
  mut weight : Int32
}

///|
pub impl @meta.BeanOps for FixtureBeanA with fn get_prop(self, name) {
  match name {
    "label" => @meta.PropValue::S(self.label)
    "weight" => @meta.PropValue::I(self.weight)
    _ => raise @meta.BeanError::UnknownProp(bean="FixtureBeanA", name~)
  }
}

///|
pub impl @meta.BeanOps for FixtureBeanA with fn set_prop(self, name, v) {
  match name {
    "label" =>
      match v {
        @meta.PropValue::S(s) => self.label = s
        _ => raise @meta.BeanError::UnknownProp(bean="FixtureBeanA", name~)
      }
    "weight" =>
      match v {
        @meta.PropValue::I(n) => self.weight = n
        _ => raise @meta.BeanError::UnknownProp(bean="FixtureBeanA", name~)
      }
    _ => raise @meta.BeanError::UnknownProp(bean="FixtureBeanA", name~)
  }
}

///|
pub impl @meta.BeanOps for FixtureBeanA with fn prop_meta(_self) {
  [
    { name: "label", readable: true, writable: true, },
    { name: "weight", readable: true, writable: true, },
  ]
}

///|
test "INV-4 属性读写与直接字段访问同构" {
  let bean : FixtureBeanA = { label: "a", weight: 1, }
  @meta.write_prop(bean, "weight", @meta.PropValue::I(5))
  // 写入后直接字段可见 = 同一存储（trait 分派落实为 impl 的 match 分派）
  assert_eq(bean.weight, 5)
  assert_eq(@meta.read_prop(bean, "label"), @meta.PropValue::S("a"))
}

///|
test "INV-4 meta 主包示例 bean 经泛型分派读写" {
  let svc : @meta.UserService = { name: "a", retries: 1, }
  @meta.write_prop(svc, "retries", @meta.PropValue::I(5))
  assert_eq(svc.retries, 5)
  assert_eq(@meta.read_prop(svc, "name"), @meta.PropValue::S("a"))
  let ord : @meta.OrderService = { owner: "nobody", }
  @meta.write_prop(ord, "owner", @meta.PropValue::S("alice"))
  assert_eq(ord.owner, "alice")
}

///|
test "INV-5 meta 表查询（编译期数组常量面）" {
  let svc : @meta.UserService = { name: "x", retries: 0, }
  let metas = @meta.read_meta(svc)
  assert_eq(metas.length(), 2)
  assert_eq(metas[0].name, "name")
  assert_true(metas[0].writable)
  let bean : FixtureBeanA = { label: "y", weight: 0, }
  assert_eq(@meta.read_meta(bean).length(), 2)
}

///|
test "INV-6 注解信息结构体字段承载 + 按种类可判定查询" {
  let meta = @meta.BeanMeta::make(
    name="svc",
    type_tag="UserService",
    deps=[],
    scope=@meta.Singleton,
    annotations=[
      { kind: @meta.KInject, value: None, },
      { kind: @meta.KDescription, value: Some("user bean"), },
    ],
  )
  // 枚举相等判定（AnnotationKind 闭合枚举，零字符串解析）
  assert_true(meta.has_annotation(@meta.KInject))
  assert_false(meta.has_annotation(@meta.KBeanMethod))
  assert_eq(meta.annotation_value(@meta.KDescription), Some("user bean"))
}

///|
test "UnknownProp 报错路径" {
  let svc : @meta.UserService = { name: "a", retries: 1, }
  let outcome : Result[@meta.PropValue, Error] = Ok(
    @meta.read_prop(svc, "nope"),
  ) catch {
    e => Err(e)
  }
  match outcome {
    Err(@meta.BeanError::UnknownProp(name~, ..)) => assert_eq(name, "nope")
    _ => fail("expected UnknownProp")
  }
}

///|
test "scope 名称 = IocConstants 字符串实态" {
  assert_eq(@meta.Singleton.name(), "singleton")
  assert_eq(@meta.Prototype.name(), "prototype")
}
