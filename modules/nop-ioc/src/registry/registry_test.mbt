/// registry 包测试：INV-1~6 逐条（测试名显式标注 INV）。黑盒测试：@registry/@meta/@dyn 限定。

///|
fn ord_fixture(owner : String) -> @meta.OrderService {
  { owner, }
}

///|
/// 测试底座：两个有类型 bean（order 依赖 user）+ 一个动态 bean。
fn user_meta() -> @meta.BeanMeta {
  @meta.BeanMeta::make(
    name="userService",
    type_tag="UserService",
    deps=[],
    scope=@meta.Singleton,
    annotations=[{ kind: @meta.KInject, value: None, }],
  )
}

///|
fn order_meta() -> @meta.BeanMeta {
  @meta.BeanMeta::make(
    name="orderService",
    type_tag="OrderService",
    deps=["userService"],
    scope=@meta.Singleton,
    destroy_method=Some("shutdown"),
  )
}

///|
fn dyn_meta() -> @meta.BeanMeta {
  @meta.BeanMeta::make(
    name="dynBean",
    type_tag="DynModel",
    deps=[],
    scope=@meta.Prototype,
  )
}

///|
fn sample_registry() -> @registry.BeanRegistry raise {
  let svc : @meta.UserService = { name: "default", retries: 3, }
  let reg = @registry.BeanRegistry::new()
  reg.register(
    "userService",
    @registry.BeanRef::Static(@registry.static_bean(svc, user_meta())),
  )
  let ord : @meta.OrderService = { owner: "?", }
  reg.register(
    "orderService",
    @registry.BeanRef::Static(@registry.static_bean(ord, order_meta())),
  )
  let dyn_bean = @dyn.DynBean::from_descriptor(
    name="dynBean",
    descriptor=@dyn.DynDescriptor::make(
      type_tag="DynModel",
      prop_names=["label"],
      scope=@meta.Prototype,
    ),
    initial=Map([("label", @value.VStr("interpreted"))]),
  )
  reg.register("dynBean", @registry.BeanRef::Dyn(dyn_bean))
  reg
}

///|
test "INV-1 按名查找命中" {
  let reg = sample_registry()
  let bean = reg.get("userService")
  assert_eq(bean.get_prop("name"), @meta.PropValue::S("default"))
}

///|
test "INV-1 缺失 bean 报错路径（UnknownBean 非 null）" {
  let reg = sample_registry()
  let outcome : Result[@registry.BeanRef, Error] = Ok(reg.get("nope")) catch {
    e => Err(e)
  }
  match outcome {
    Err(@meta.BeanError::UnknownBean(name~)) => assert_eq(name, "nope")
    _ => fail("expected UnknownBean")
  }
}

///|
test "INV-2 按类型谓词查找（tryGetBeanByType 等价）" {
  let reg = sample_registry()
  let found = reg.try_get_by_type(fn(b) { b.type_tag() == "UserService" })
  assert_true(found is Some(_))
  assert_true(reg.try_get_by_type(fn(_b) { false }) is None)
}

///|
test "INV-2 get_by_type 受检形 + findAutowireCandidate 消歧" {
  let reg = @registry.BeanRegistry::new()
  let svc : @meta.UserService = { name: "a", retries: 0, }
  reg.register(
    "a",
    @registry.BeanRef::Static(@registry.static_bean(svc, user_meta())),
  )
  assert_eq(reg.find_autowire_candidate("UserService"), "a")
  // 无候选
  let outcome1 : Result[String, Error] = Ok(
    reg.find_autowire_candidate("Missing"),
  ) catch {
    e => Err(e)
  }
  match outcome1 {
    Err(@meta.BeanError::NoCandidate(type_tag~)) =>
      assert_eq(type_tag, "Missing")
    _ => fail("expected NoCandidate")
  }
  // 同类型多实现 → AmbiguousCandidate 候选名显式返回
  let svc2 : @meta.UserService = { name: "b", retries: 0, }
  reg.register(
    "b",
    @registry.BeanRef::Static(@registry.static_bean(svc2, user_meta())),
  )
  let outcome2 : Result[String, Error] = Ok(
    reg.find_autowire_candidate("UserService"),
  ) catch {
    e => Err(e)
  }
  match outcome2 {
    Err(@meta.BeanError::AmbiguousCandidate(type_tag~, candidates~)) => {
      assert_eq(type_tag, "UserService")
      assert_eq(candidates.length(), 2)
    }
    _ => fail("expected AmbiguousCandidate")
  }
}

///|
test "INV-3 装配纯函数依赖序构造" {
  // 故意乱序传入：order 依赖 user → user 必须先构造
  let order : Array[String] = []
  let reg = @registry.BeanRegistry::assemble(
    [order_meta(), user_meta(), dyn_meta()],
    fn(def) {
      let svc : @meta.UserService = { name: "d", retries: 0, }
      let ord : @meta.OrderService = { owner: "wire-me", }
      let sb = if def.type_tag == "UserService" {
        @registry.static_bean(svc, def)
      } else {
        @registry.static_bean(ord, def)
      }
      order.push(def.name)
      sb
    },
  )
  assert_eq(order, ["userService", "orderService", "dynBean"])
  // 装配产物可查找
  assert_true(reg.get("orderService") is @registry.BeanRef::Static(_))
}

///|
test "INV-3 装配环 fail-loud CycleDetected" {
  let m1 = @meta.BeanMeta::make(
    name="a",
    type_tag="T1",
    deps=["b"],
    scope=@meta.Singleton,
  )
  let m2 = @meta.BeanMeta::make(
    name="b",
    type_tag="T2",
    deps=["a"],
    scope=@meta.Singleton,
  )
  let outcome : Result[@registry.BeanRegistry, Error] = Ok(
    @registry.BeanRegistry::assemble([m1, m2], fn(def) {
      let svc : @meta.UserService = { name: "x", retries: 0, }
      @registry.static_bean(svc, def)
    }),
  ) catch {
    e => Err(e)
  }
  match outcome {
    Err(@meta.BeanError::CycleDetected(cycle~)) =>
      assert_true(cycle.contains("a -> b") || cycle.contains("b -> a"))
    _ => fail("expected CycleDetected")
  }
}

///|
test "INV-3 装配未知依赖 fail-loud MissingDependency" {
  let m1 = @meta.BeanMeta::make(
    name="a",
    type_tag="T1",
    deps=["ghost"],
    scope=@meta.Singleton,
  )
  let outcome : Result[@registry.BeanRegistry, Error] = Ok(
    @registry.BeanRegistry::assemble([m1], fn(def) {
      let svc : @meta.UserService = { name: "x", retries: 0, }
      @registry.static_bean(svc, def)
    }),
  ) catch {
    e => Err(e)
  }
  match outcome {
    Err(@meta.BeanError::MissingDependency(bean~, dep~)) => {
      assert_eq(bean, "a")
      assert_eq(dep, "ghost")
    }
    _ => fail("expected MissingDependency")
  }
}

///|
test "INV-6 按注解查询 = registry meta 表扫描（getBeansWithAnnotation 等价）" {
  let reg = sample_registry()
  let hits = reg.get_beans_with_annotation(@meta.KInject)
  assert_eq(hits, ["userService"])
  assert_eq(reg.get_beans_with_annotation(@meta.KBeanMethod).length(), 0)
}

///|
test "scope/生命周期：Singleton/Prototype 字段 + destroy 逆序钩子" {
  let svc : @meta.UserService = { name: "s", retries: 0, }
  let sb = @registry.static_bean(svc, user_meta())
  let destroyed : Array[String] = []
  let sb2 = sb.with_destroy(fn() { destroyed.push("userService") })
  let reg = @registry.BeanRegistry::new()
  reg.register("userService", @registry.BeanRef::Static(sb2))
  reg.register(
    "orderService",
    @registry.BeanRef::Static(
      @registry.static_bean(ord_fixture("o"), order_meta()),
    ),
  )
  reg.register(
    "dynBean",
    @registry.BeanRef::Dyn(
      @dyn.DynBean::from_descriptor(
        name="dynBean",
        descriptor=@dyn.DynDescriptor::make(
          type_tag="DynModel",
          prop_names=[],
          scope=@meta.Prototype,
        ),
        initial=Map([]),
      ),
    ),
  )
  // scope 字段面（IocConstants 子集语义）
  assert_true(reg.scope_of("userService") is @meta.Singleton)
  assert_true(reg.scope_of("dynBean") is @meta.Prototype)
  // destroy 钩子执行一次、无钩子 bean 跳过
  assert_eq(reg.destroy_all(), 1)
  assert_eq(destroyed, ["userService"])
}

///|
test "INV-7 端到端：静态 registry 与动态 bean 协同（同 BeanOps 调用面）" {
  let reg = sample_registry()
  // 动态 bean 经注册表同面读写
  let dyn_ref = reg.get("dynBean")
  assert_eq(dyn_ref.get_prop("label"), @meta.PropValue::S("interpreted"))
  dyn_ref.set_prop("label", @meta.PropValue::S("rewritten"))
  assert_eq(dyn_ref.get_prop("label"), @meta.PropValue::S("rewritten"))
  // 跨静态/动态同型谓词
  assert_eq(
    reg.try_get_by_type(fn(b) { b.type_tag() == "DynModel" }) is Some(_),
    true,
  )
  // BeanRef 类型标签/scope 双变体统一读取
  assert_eq(reg.get("userService").type_tag(), "UserService")
  assert_eq(reg.get("dynBean").type_tag(), "DynModel")
}
