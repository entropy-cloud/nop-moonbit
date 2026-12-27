/// INV-J9 JsonAccessor 抽象薄层（对齐上游 `JsonAccessor.java` 接口 +
/// `NopJsonAccessor.java` Value 实态）：
/// - **读面**（本期执行面，`get_property`/`has_property`/`property_names`/
///   `is_map`/`is_array`/`size_of`/`get_array_item`/`get_type_name`——上游
///   九方法读面；缺属性返回 None 对齐上游 null 返回契约）。
/// - **写面 = 显式降级**（绑定约束② + 非目标：上游写路径执行面 confined
///   to `JsonAccessor.setProperty`/`setArrayItem` 两点；trait 默认实现抛
///   `JPathError::UnsupportedFeature`，宿主未来 WI 可覆写注入——Deferred
///   注入式）。
/// - `ValueAccessor`：对 `@value.Value` 树的缺省实现（上游 NopJsonAccessor
///   的 Map/Collection 分派实态：VMap = map-like、VList = array-like）。
/// - 执行器（exec 包）直接遍历 Value；本 trait 是 parity 缝（上游
///   JsonPathExecutor 持 JsonAccessor 的架构面在单态 Value 域退化为
///   直接遍历），读写点分离声明即在此。

///|
/// 抽象属性访问器（上游 `JsonAccessor.java` 面形态；读/写点分离，
/// 写面默认降级拒绝）。
pub(open) trait JsonAccessor {
  /// Get a property value; missing → None（上游 null 契约）
  fn get_property(Self, @value.Value, String) -> @value.Value?
  /// Set a property value（上游写点①；本 module 交付面 = ValueAccessor 降级拒绝，
  /// 宿主后续 WI 可注入真实写实现）
  fn set_property(Self, @value.Value, String, @value.Value) -> Unit raise @exec.JPathError
  /// Named property 存在性（VNull 值视为不存在——Java null ≡ VNull 域映射）
  fn has_property(Self, @value.Value, String) -> Bool
  /// 全部属性名（插入序）
  fn property_names(Self, @value.Value) -> Array[String]
  /// map-like 判定（上游 isMap：Map/DynamicObject/bean → 本域 VMap）
  fn is_map(Self, @value.Value) -> Bool
  /// array-like 判定（上游 isArray：Collection/array → 本域 VList）
  fn is_array(Self, @value.Value) -> Bool
  /// 容器大小（上游 size）
  fn size_of(Self, @value.Value) -> Int32
  /// Get an array element（越界/非数组 → None，上游 null 契约）
  fn get_array_item(Self, @value.Value, Int32) -> @value.Value?
  /// Set an array element（上游写点②；本 module 交付面 = 降级拒绝）
  fn set_array_item(Self, @value.Value, Int32, @value.Value) -> Unit raise @exec.JPathError
  /// 类型名（上游 getTypeName，错误消息面）
  fn get_type_name(Self, @value.Value) -> String
}

///|
/// `@value.Value` 树的缺省访问器（上游 `NopJsonAccessor.INSTANCE` 面）。
/// 单变体枚举承载零状态单例（struct 零字段构造面不可用，工具链实测）。
pub(all) enum ValueAccessor {
  ValueAccessor
}

///|
pub fn ValueAccessor::new() -> ValueAccessor {
  ValueAccessor
}

///|
pub impl JsonAccessor for ValueAccessor with fn get_property(
  _self,
  target,
  prop,
) -> @value.Value? {
  match target {
    VMap(m) =>
      match m.get(prop) {
        Some(VNull) | None => None
        Some(x) => Some(x)
      }
    _ => None
  }
}

///|
pub impl JsonAccessor for ValueAccessor with fn has_property(
  _self,
  target,
  prop,
) -> Bool {
  match target {
    VMap(m) =>
      match m.get(prop) {
        Some(VNull) | None => false
        Some(_) => true
      }
    _ => false
  }
}

///|
pub impl JsonAccessor for ValueAccessor with fn property_names(_self, target) -> Array[
  String,
] {
  match target {
    VMap(m) => {
      let out : Array[String] = []
      for k in m.keys() {
        out.push(k)
      }
      out
    }
    _ => []
  }
}

///|
pub impl JsonAccessor for ValueAccessor with fn is_map(_self, target) -> Bool {
  match target {
    VMap(_) => true
    _ => false
  }
}

///|
pub impl JsonAccessor for ValueAccessor with fn is_array(_self, target) -> Bool {
  match target {
    VList(_) => true
    _ => false
  }
}

///|
pub impl JsonAccessor for ValueAccessor with fn size_of(_self, target) -> Int32 {
  match target {
    VList(items) => items.length()
    VMap(m) => m.length()
    _ => 0
  }
}

///|
pub impl JsonAccessor for ValueAccessor with fn get_array_item(
  _self,
  target,
  index,
) -> @value.Value? {
  match target {
    VList(items) => items.get(index)
    _ => None
  }
}

///|
pub impl JsonAccessor for ValueAccessor with fn get_type_name(_self, target) -> String {
  value_type_name(target)
}

///|
pub impl JsonAccessor for ValueAccessor with fn set_property(
  _self,
  _target,
  _prop,
  _value,
) -> Unit raise @exec.JPathError {
  raise @exec.JPathError::UnsupportedFeature(
    "jpath write face degraded (upstream write confined to JsonAccessor.setProperty/setArrayItem; deferred)",
  )
}

///|
pub impl JsonAccessor for ValueAccessor with fn set_array_item(
  _self,
  _target,
  _index,
  _value,
) -> Unit raise @exec.JPathError {
  raise @exec.JPathError::UnsupportedFeature(
    "jpath write face degraded (upstream write confined to JsonAccessor.setProperty/setArrayItem; deferred)",
  )
}

///|
/// 类型名面（上游 getTypeName；`ERR_JQ_NOT_ARRAY/NOT_OBJECT` 消息载荷）。
pub fn value_type_name(v : @value.Value) -> String {
  match v {
    VNull => "null"
    VBool(_) => "bool"
    VInt(_) => "int"
    VDec(_) => "decimal"
    VStr(_) => "string"
    VList(_) => "array"
    VMap(_) => "object"
  }
}

///|
/// 严格数组访问（上游 `ERR_JQ_NOT_ARRAY`/`ERR_JQ_INDEX_OUT_OF_BOUNDS`
/// 错误面的重指向——非数组/越界 → `JPathError::TypeMismatch`）。
pub fn require_array(
  v : @value.Value,
) -> Array[@value.Value] raise @exec.JPathError {
  match v {
    VList(items) => items
    _ =>
      raise @exec.TypeMismatch("expected array but got \{value_type_name(v)}")
  }
}

///|
/// 严格对象访问（上游 `ERR_JQ_NOT_OBJECT` 错误面重指向）。
pub fn require_object(
  v : @value.Value,
) -> Map[String, @value.Value] raise @exec.JPathError {
  match v {
    VMap(m) => m
    _ =>
      raise @exec.TypeMismatch("expected object but got \{value_type_name(v)}")
  }
}

///|
/// 严格下标访问（上游 `ERR_JQ_INDEX_OUT_OF_BOUNDS` 错误面重指向）。
pub fn item_at(
  v : @value.Value,
  index : Int32,
) -> @value.Value raise @exec.JPathError {
  let items = require_array(v)
  if index < 0 || index >= items.length() {
    raise @exec.TypeMismatch("array index out of bounds: \{index}")
  }
  items[index]
}
