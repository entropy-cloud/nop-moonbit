/// nop-ioc/dyn — Value 化动态 bean 解释路线最小面（INV-7）：运行期描述符 →
/// 模型对象 → 经 nop-core Value 解释存取。用户自定义模型走数据驱动路线，
/// 不要求用户类型参与编译期生成（Evidence §4 两路线分工之解释侧）。
/// 上游只读探针（path@commit 钉定，ISS-0045）：
///   /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/IObjMeta.java
///     （第 27 行：XML/JSON 元描述 → 运行期模型对象的数据驱动对照物）

///|
/// 运行期描述符：= xmeta 元描述的运行期等价物（类型标签/属性名白名单/scope/
/// 注解信息——注解仍为显式结构体字段，INV-5/6 对解释路线同样成立）。
#derive(Eq, Debug)
pub struct DynDescriptor {
  type_tag : String
  prop_names : Array[String]
  scope : @meta.BeanScope
  annotations : Array[@meta.AnnotationInfo]
}

///|
pub fn DynDescriptor::make(
  type_tag~ : String,
  prop_names~ : Array[String],
  scope~ : @meta.BeanScope = @meta.Singleton,
  annotations~ : Array[@meta.AnnotationInfo] = [],
) -> DynDescriptor {
  { type_tag, prop_names, scope, annotations, }
}

///|
/// 动态 bean 模型对象：描述符 + Value 属性表（解释存取，零编译期用户类型）。
#derive(Eq, Debug)
pub struct DynBean {
  name : String
  descriptor : DynDescriptor
  props : Map[String, @value.Value]
}

///|
/// 描述符 → 模型对象：初始值按描述符属性名白名单校验（越名 fail-loud
/// UnknownProp），未提供的属性落 VNull。
pub fn DynBean::from_descriptor(
  name~ : String,
  descriptor~ : DynDescriptor,
  initial~ : Map[String, @value.Value],
) -> DynBean raise @meta.BeanError {
  for key, _ in initial {
    let mut known = false
    for p in descriptor.prop_names {
      if p == key {
        known = true
      }
    }
    if !known {
      raise @meta.BeanError::UnknownProp(bean=name, name=key)
    }
  }
  let props : Map[String, @value.Value] = Map([])
  for p in descriptor.prop_names {
    props[p] = initial.get(p).unwrap_or(@value.VNull)
  }
  { name, descriptor, props, }
}

///|
/// 解释读：属性名在描述符白名单内 → Value；越名 → UnknownProp。
pub fn DynBean::get(
  self : DynBean,
  name : String,
) -> @value.Value raise @meta.BeanError {
  match self.props.get(name) {
    Some(v) => v
    None => raise @meta.BeanError::UnknownProp(bean=self.name, name~)
  }
}

///|
/// 解释写：属性名在描述符白名单内 → 覆写；越名 → UnknownProp（fail-loud）。
pub fn DynBean::set(
  self : DynBean,
  name : String,
  v : @value.Value,
) -> Unit raise @meta.BeanError {
  let mut known = false
  for p in self.descriptor.prop_names {
    if p == name {
      known = true
    }
  }
  if !known {
    raise @meta.BeanError::UnknownProp(bean=self.name, name~)
  }
  self.props[name] = v
}

///|
/// Value → @meta.PropValue 桥：VStr 直映、VInt 32 位域内映射；其余显式
/// UnsupportedDynValue（最小面，不做宽转换）。
pub fn dyn_value_to_prop(
  v : @value.Value,
) -> @meta.PropValue raise @meta.BeanError {
  match v {
    @value.VStr(s) => @meta.PropValue::S(s)
    @value.VInt(n) =>
      if n >= -2147483648L && n <= 2147483647L {
        @meta.PropValue::I(n.to_int())
      } else {
        raise @meta.BeanError::UnsupportedDynValue(
          desc="VInt out of Int32 range",
        )
      }
    _ =>
      raise @meta.BeanError::UnsupportedDynValue(
        desc="only VStr/VInt bridgeable",
      )
  }
}

///|
/// @meta.PropValue → Value 桥。
pub fn dyn_prop_to_value(p : @meta.PropValue) -> @value.Value {
  match p {
    @meta.PropValue::S(s) => @value.VStr(s)
    @meta.PropValue::I(n) => @value.VInt(n.to_int64())
  }
}

///|
/// 解释路线桥接读：DynBean → @meta.PropValue（注册表 Dyn 变体调用面）。
pub fn dyn_get_prop(
  bean : DynBean,
  name : String,
) -> @meta.PropValue raise @meta.BeanError {
  dyn_value_to_prop(bean.get(name))
}

///|
/// 解释路线桥接写。
pub fn dyn_set_prop(
  bean : DynBean,
  name : String,
  v : @meta.PropValue,
) -> Unit raise @meta.BeanError {
  bean.set(name, dyn_prop_to_value(v))
}

///|
/// 解释路线元表：描述符属性名全可读可写（数据驱动模型无读写限制标注 =
/// 上游 IObjMeta 数据驱动实态；限制面 = 降级行）。
pub fn dyn_prop_meta(bean : DynBean) -> Array[@meta.PropMeta] {
  let metas : Array[@meta.PropMeta] = []
  for p in bean.descriptor.prop_names {
    metas.push({ name: p, readable: true, writable: true, })
  }
  metas
}

///|
/// impl = 该动态模型的解释元对象（与静态侧 BeanOps 同一调用面，端到端协同）。
pub impl @meta.BeanOps for DynBean with fn get_prop(self, name) {
  dyn_get_prop(self, name)
}

///|
pub impl @meta.BeanOps for DynBean with fn set_prop(self, name, v) {
  dyn_set_prop(self, name, v)
}

///|
pub impl @meta.BeanOps for DynBean with fn prop_meta(self) {
  dyn_prop_meta(self)
}
