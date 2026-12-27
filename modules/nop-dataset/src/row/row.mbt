/// INV-R1 row 包（上游探针：IDataRow.java / impl/SingleColumnRow.java /
/// impl/BaseDataRow.java 面，只读于 /Volumes/data2/app/nop-entropy-wt/
/// nop-entropy-master/nop-kernel/nop-dataset）：
///
/// - `Row` trait = IDataRow 契约最小面：按列序取值（getObject）+ 列数 +
///   字段值数组 + detached 标志。值域 = nop-core `Value`（`Object` 万能值的
///   MoonBit 对应物，WI2/WI3 先例）。
/// - `to_map` 对齐 IDataRow.toMap 默认方法（键 = meta 列名，序 = 列序；
///   MoonBit `Map` 无序——键集保真、迭代序为宿主面，README 声明）。
/// - **只读契约**：上游 IDataRow 带 isReadonly/setReadonly + IDataParameters
///   写面（binder/JDBC 交互面 = 宿主降级）——本 module 行不可变（结构体
///   不可变字段），只读面由构造即定表达，无写入 API、无静默写降级
///   （对齐 SingleColumnRow.setObject 只读抛错防假成功的裁决精神）。
/// - `SingleColumnRow` 对齐上游：fieldCount=1、index≠0 返回 null（=VNull）、
///   detached=true、readonly（不可变即只读）。
/// - `get_by_name` 未知列 raise UnknownColumn（对齐 meta.field_index 抛错面）。

///|
/// 行契约（IDataRow 最小面；`pub(open)` 跨包 impl 工具链约束，WI2/WI3 先例）。
pub(open) trait Row {
  /// 按列序取值（上游 getObject(int) 面）；越界由实现自裁决（数组直查）
  fn get_index(Self, index : Int32) -> @value.Value

  /// 列数（上游 getFieldCount 面）
  fn field_count(Self) -> Int32

  /// 字段值数组（上游 getFieldValues 面；序 = 列序）
  fn field_values(Self) -> Array[@value.Value]

  /// 是否脱离后端存储可内存保存（上游 isDetached 面；本 module 实现恒 true
  /// ——eager 全 detached 降级声明）
  fn is_detached(Self) -> Bool
}

///|
/// 按列名取值：解析下标后 `get_index`（上游 IDataRow 经 meta 的取值路径）。
pub fn get_by_name(
  row : &Row,
  meta : @meta.DataSetMeta,
  name : String,
) -> @value.Value raise @meta.DataSetError {
  row.get_index(meta.field_index(name))
}

///|
/// 行 → 名值映射（上游 toMap 默认方法面；键 = meta 列名，重复名列名取
/// meta 列序同名键——Map 语义下后写胜，README 声明本地裁决）。
pub fn to_map(
  row : &Row,
  meta : @meta.DataSetMeta,
) -> Map[String, @value.Value] {
  let m : Map[String, @value.Value] = Map::from_array([])
  for i in 0..<meta.field_count() {
    m[meta.field_name(i)] = row.get_index(i)
  }
  m
}

///|
/// 数组行（eager detached 内存行；值数组为行内唯一承载，序 = 列序）。
#derive(Eq, Debug)
pub(all) struct ArrayRow {
  values : Array[@value.Value]
}

///|
/// 构造数组行； detached 恒 true（eager 全 detached 降级）。
pub fn ArrayRow::of(values : Array[@value.Value]) -> ArrayRow {
  ArrayRow::{ values, }
}

///|
pub impl Row for ArrayRow with fn get_index(self, index) -> @value.Value {
  // 越界返回 VNull（对齐上游 SingleColumnRow 越界面：index!=0 → null；
  // 数组行同语义保持全实现一致，README 声明本地裁决）
  match self.values.get(index) {
    Some(v) => v
    None => @value.VNull
  }
}

///|
pub impl Row for ArrayRow with fn field_count(self) -> Int32 {
  self.values.length()
}

///|
pub impl Row for ArrayRow with fn field_values(self) -> Array[@value.Value] {
  self.values
}

///|
pub impl Row for ArrayRow with fn is_detached(_self) -> Bool {
  true
}

///|
/// 单列行（探针 impl/SingleColumnRow.java：fieldCount=1、index≠0 → null、
/// detached=true、readonly——本形态不可变即只读）。
#derive(Eq, Debug)
pub(all) struct SingleColumnRow {
  value : @value.Value
}

///|
/// 构造单列行
pub fn SingleColumnRow::of(value : @value.Value) -> SingleColumnRow {
  SingleColumnRow::{ value, }
}

///|
pub impl Row for SingleColumnRow with fn get_index(self, index) -> @value.Value {
  if index == 0 {
    self.value
  } else {
    @value.VNull
  }
}

///|
pub impl Row for SingleColumnRow with fn field_count(_self) -> Int32 {
  1
}

///|
pub impl Row for SingleColumnRow with fn field_values(self) -> Array[
  @value.Value,
] {
  [self.value]
}

///|
pub impl Row for SingleColumnRow with fn is_detached(_self) -> Bool {
  true
}
