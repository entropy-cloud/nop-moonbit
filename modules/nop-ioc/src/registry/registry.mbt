/// nop-ioc/registry — BeanRegistry（Map[String, BeanRef]）三路查找/装配纯函数/
/// scope-生命周期/registry 持有的注解查询（INV-1/2/3/6）。
/// 上游只读探针（path@commit 钉定，ISS-0045）：
///   /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-kernel/nop-api-core/.../ioc/IBeanContainer.java（getBean/getBeanByType/
///     tryGetBeanByType/getBeansOfType/getBeansWithAnnotation/findAutowireCandidate 面）
///   nop-kernel/nop-api-core/.../ioc/StaticBeanContainer.java:54（unknown bean 报错实态）
///   nop-core-framework/nop-ioc/.../IocConstants.java（SCOPE_SINGLETON/SCOPE_PROTOTYPE）
///   nop-core-framework/nop-ioc/.../impl/BeanTopologySorter.java（依赖序装配对照物）

///|
/// 静态 bean：meta 表 + 实例操作对——有类型 bean 经其 `impl BeanOps`（trait 分派
/// 静态落实，INV-4）闭包化后进注册表；注册表边界统一调用面，热路径属性读写仍走
/// 有类型 impl 的 match 分派（可内联为直接字段访问）。
pub struct StaticBean {
  meta : @meta.BeanMeta
  get : (String) -> @meta.PropValue raise @meta.BeanError
  set : (String, @meta.PropValue) -> Unit raise @meta.BeanError
  destroy : (() -> Unit raise @meta.BeanError)?
}

///|
/// 有类型 bean → StaticBean：op 对由泛型约束分派生成（`fn[T : BeanOps]` 自由
/// 函数形——Draft Review 约束④；trait impl 内部即元对象 match 分派）。
pub fn[T : @meta.BeanOps] static_bean(
  bean : T,
  meta : @meta.BeanMeta,
) -> StaticBean {
  {
    meta,
    get: fn(name) raise @meta.BeanError { @meta.BeanOps::get_prop(bean, name) },
    set: fn(name, v) raise @meta.BeanError {
      @meta.BeanOps::set_prop(bean, name, v)
    },
    destroy: None,
  }
}

///|
/// destroy 钩子挂接：显式包装器组合面（生命周期 destroy; 钩子语义子集）。
pub fn StaticBean::with_destroy(
  self : StaticBean,
  hook : () -> Unit raise @meta.BeanError,
) -> StaticBean {
  { ..self, destroy: Some(hook), }
}

///|
/// 动态 bean（解释路线，INV-7）进入注册表的 Dyn 变体：closed enum
/// Static/Dyn 两变体（Draft Review advisory 裁决；新增 bean 形态 = 改 enum，
/// 改点集中——Evidence R-2 开放扩展性取舍声明）。
pub(all) enum BeanRef {
  Static(StaticBean)
  Dyn(@dyn.DynBean)
}

///|
/// 属性读统一面（注册表边界；INV-4 热路径在有类型侧保持静态分派）。
pub fn BeanRef::get_prop(
  self : BeanRef,
  name : String,
) -> @meta.PropValue raise @meta.BeanError {
  match self {
    Static(s) => (s.get)(name)
    Dyn(d) => @dyn.dyn_get_prop(d, name)
  }
}

///|
/// 属性写统一面。
pub fn BeanRef::set_prop(
  self : BeanRef,
  name : String,
  v : @meta.PropValue,
) -> Unit raise @meta.BeanError {
  match self {
    Static(s) => (s.set)(name, v)
    Dyn(d) => @dyn.dyn_set_prop(d, name, v)
  }
}

///|
/// 类型标签：静态 = BeanMeta.type_tag；动态 = 描述符 type_tag（INV-2 谓词底座）。
pub fn BeanRef::type_tag(self : BeanRef) -> String {
  match self {
    Static(s) => s.meta.type_tag
    Dyn(d) => d.descriptor.type_tag
  }
}

///|
/// 注解信息：静态 = meta 表注解字段；动态 = 描述符注解字段（INV-6 扫描底座）。
pub fn BeanRef::annotations(self : BeanRef) -> Array[@meta.AnnotationInfo] {
  match self {
    Static(s) => s.meta.annotations
    Dyn(d) => d.descriptor.annotations
  }
}

///|
/// scope：静态 = meta 表 scope 字段；动态 = 描述符 scope 字段（IocConstants 子集）。
pub fn BeanRef::scope(self : BeanRef) -> @meta.BeanScope {
  match self {
    Static(s) => s.meta.scope
    Dyn(d) => d.descriptor.scope
  }
}

///|
/// 注册表：= IBeanContainer 查找面的显式承载（INV-1/2/6）。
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
/// INV-1 按名查找：命中返回引用、缺失显式 `BeanError::UnknownBean`（非 null，
/// = StaticBeanContainer.getBean:54 抛 IllegalArgumentException 语义）。
pub fn BeanRegistry::get(
  self : BeanRegistry,
  name : String,
) -> BeanRef raise @meta.BeanError {
  match self.by_name.get(name) {
    Some(bean) => bean
    None => raise @meta.BeanError::UnknownBean(name~)
  }
}

///|
/// INV-2 按类型谓词查找：= tryGetBeanByType(clazz)（首个命中；无候选 None）。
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
/// INV-2 按类型谓词查找（受检形）：= getBeanByType(clazz)——无候选
/// NoCandidate、多候选 AmbiguousCandidate（findAutowireCandidate 消歧入口）。
pub fn BeanRegistry::get_by_type(
  self : BeanRegistry,
  matcher : (BeanRef) -> Bool,
) -> BeanRef raise @meta.BeanError {
  let hits : Array[BeanRef] = []
  for _, bean in self.by_name {
    if matcher(bean) {
      hits.push(bean)
    }
  }
  match hits.length() {
    0 => raise @meta.BeanError::NoCandidate(type_tag="?")
    1 => hits[0]
    _ => {
      let tags : Array[String] = []
      for b in hits {
        tags.push(b.type_tag())
      }
      raise @meta.BeanError::AmbiguousCandidate(type_tag="?", candidates=tags)
    }
  }
}

///|
/// INV-2 findAutowireCandidate 等价面：按类型标签收集候选名；0 → NoCandidate、
/// 多候选 → AmbiguousCandidate（候选名显式返回供注入裁决）、唯一 → 候选名。
pub fn BeanRegistry::find_autowire_candidate(
  self : BeanRegistry,
  type_tag : String,
) -> String raise @meta.BeanError {
  let names : Array[String] = []
  for name, bean in self.by_name {
    if bean.type_tag() == type_tag {
      names.push(name)
    }
  }
  match names.length() {
    0 => raise @meta.BeanError::NoCandidate(type_tag~)
    1 => names[0]
    _ => raise @meta.BeanError::AmbiguousCandidate(type_tag~, candidates=names)
  }
}

///|
/// INV-6 按注解查询（registry 持有面，Draft Review 约束②）：meta 表扫描
/// getBeansWithAnnotation 等价——按 AnnotationKind 枚举 match 判定（零字符串
/// 解析），返回命中 bean 名列表。
pub fn BeanRegistry::get_beans_with_annotation(
  self : BeanRegistry,
  kind : @meta.AnnotationKind,
) -> Array[String] {
  let names : Array[String] = []
  for name, bean in self.by_name {
    let mut hit = false
    for ann in bean.annotations() {
      if ann.kind == kind {
        hit = true
      }
    }
    if hit {
      names.push(name)
    }
  }
  names
}

///|
/// scope 查询：= IBeanContainer.getBeanScope 子集（静态/动态两变体 scope 字段；
/// 完整 getBeanScope 字符串面 = 降级行，见 module README）。
pub fn BeanRegistry::scope_of(
  self : BeanRegistry,
  name : String,
) -> @meta.BeanScope raise @meta.BeanError {
  self.get(name).scope()
}

///|
/// INV-3 装配纯函数：依赖序构造——按 meta.deps 拓扑排序，被依赖 bean 先构造，
/// 依赖它的 bean 后构造，再注册（顺序显式可见、可测试；未知依赖 →
/// MissingDependency、环 → CycleDetected，均 fail-loud）。factory 按
/// 依赖序逐个调用，构造顺序由调用方记录断言。
pub fn BeanRegistry::assemble(
  defs : Array[@meta.BeanMeta],
  factory : (@meta.BeanMeta) -> StaticBean raise @meta.BeanError,
) -> BeanRegistry raise @meta.BeanError {
  let reg = BeanRegistry::new()
  let built : Map[String, Unit] = Map([])
  let in_progress : Array[String] = []
  fn visit(def : @meta.BeanMeta) raise @meta.BeanError {
    if built.contains(def.name) {
      return
    }
    for n in in_progress {
      if n == def.name {
        let cycle = in_progress.join(" -> ") + " -> " + def.name
        raise @meta.BeanError::CycleDetected(cycle~)
      }
    }
    in_progress.push(def.name)
    for dep in def.deps {
      let dep_def : @meta.BeanMeta? = {
        let mut found = None
        for d in defs {
          if d.name == dep {
            found = Some(d)
          }
        }
        found
      }
      match dep_def {
        Some(dd) => visit(dd)
        None =>
          if !reg.by_name.contains(dep) {
            raise @meta.BeanError::MissingDependency(bean=def.name, dep~)
          }
      }
    }
    let bean = factory(def)
    reg.register(def.name, BeanRef::Static(bean))
    built[def.name] = ()
    let _ = in_progress.pop()
  }
  for def in defs {
    visit(def)
  }
  reg
}

///|
/// 生命周期 destroy：逆注册序执行 destroy 钩子（= 容器 stop 时
/// destroy-method 逆序回调子集），返回执行数；无钩子 bean 跳过。
pub fn BeanRegistry::destroy_all(self : BeanRegistry) -> Int32 {
  let names : Array[String] = []
  for name, _ in self.by_name {
    names.push(name)
  }
  let mut ran : Int32 = 0
  let mut i = names.length() - 1
  while i >= 0 {
    match self.by_name.get(names[i]) {
      Some(Static(s)) =>
        match s.destroy {
          Some(hook) => {
            hook() catch {
              _ => ()
            }
            ran = ran + 1
          }
          None => ()
        }
      _ => ()
    }
    i = i - 1
  }
  ran
}

///|
/// 样例装配（= scratch build_registry 形状的注册表侧复用，Evidence §4/§5；
/// 亦为主代码侧异构构造演示：静态双类型 + 原型 scope 动态 bean + destroy 钩子）。
pub fn build_sample_registry() -> BeanRegistry raise @meta.BeanError {
  let reg = BeanRegistry::new()
  let svc : @meta.UserService = { name: "default", retries: 3, }
  // trait impl 显式限定调用（impl 活性钉定——guide G6 非泛型处限定调用形）
  let _smoke1 : @meta.PropValue = @meta.BeanOps::get_prop(svc, "name")
  reg.register(
    "userService",
    BeanRef::Static(
      static_bean(
        svc,
        @meta.BeanMeta::make(
          name="userService",
          type_tag="UserService",
          deps=[],
          scope=@meta.Singleton,
          annotations=[
            { kind: @meta.KInject, value: None, },
            { kind: @meta.KBeanMethod, value: None, },
          ],
        ),
      ),
    ),
  )
  let ord : @meta.OrderService = { owner: "?", }
  let _smoke2 : @meta.PropValue = @meta.BeanOps::get_prop(ord, "owner")
  reg.register(
    "orderService",
    BeanRef::Static(
      static_bean(
        ord,
        @meta.BeanMeta::make(
          name="orderService",
          type_tag="OrderService",
          deps=["userService"],
          scope=@meta.Singleton,
          destroy_method=Some("shutdown"),
          annotations=[{ kind: @meta.KDescription, value: Some("order bean"), }],
        ),
      ).with_destroy(fn() {
        // destroy 钩子演示：标记销毁（生命周期 destroy-method 语义子集）
      }),
    ),
  )
  let dyn_bean = @dyn.DynBean::from_descriptor(
    name="dynBean",
    descriptor=@dyn.DynDescriptor::make(
      type_tag="DynModel",
      prop_names=["label"],
      scope=@meta.Prototype,
      annotations=[{ kind: @meta.KInjectValue, value: Some("label"), }],
    ),
    initial=Map([("label", @value.VStr("interpreted"))]),
  )
  reg.register("dynBean", BeanRef::Dyn(dyn_bean))
  reg
}
