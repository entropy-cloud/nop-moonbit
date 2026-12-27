/// INV-M1 meta 包（上游探针：`nop-kernel/nop-dataset` IDataSetMeta.java /
/// IDataFieldMeta.java / impl/BaseDataSetMeta.java / impl/ProjectDataSetMeta.java /
/// impl/RenameDataFieldMeta.java，只读于
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master）：
///
/// - **类型标签 = StdDataType 名空间子集**（Draft Review 裁决②）：可承载标签
///   钉为上游 `StdDataType`（nop-commons/type/StdDataType.java，探针 grep：
///   BOOLEAN("boolean") / INT("int") / LONG("long") / DOUBLE("double") /
///   DECIMAL("decimal") / STRING("string")）对应的值域子集 `StdType`；其余
///   StdDataType 名（bigint/float/byte/short/date/…）经 `field_meta_from_tag`
///   显式 `UnsupportedFieldType` 降级——不静默接受、不做 Java Class 映射。
/// - **大小写不敏感名索引 = 首注册胜**（裁决②）：`BaseDataSetMeta` 构造器
///   `putIfAbsent`（探针 BaseDataSetMeta.java L44-49）——重复列名索引指向
///   首次注册的下标，列序不受影响。
/// - `project` 对齐 `ProjectDataSetMeta`：投影只含列出的字段，`has_field`
///   不委托源 meta（探针 ProjectDataSetMeta.java hasField 注释——被投影掉的
///   字段不得误判存在）；`field_index` 返回投影内下标。
/// - **MoonBit 侧扩展（非上游保真，README 声明）**：`rename` 取源序原位改名
///   （上游 `projectWithRename` 依赖 LinkedHashMap 迭代序 = 宿主 Map 序，
///   MoonBit `Map` 无序——本地裁决钉定源序 + `Array[(String,String)]` 传参，
///   消除 nondeterminism）；聚合/排序在 src/agg，同为 MoonBit 侧扩展。
/// - 错误域 `DataSetError`（域 suberror，对应上游 DataSetErrors.java 的
///   ERR_DATASET_UNKNOWN_COLUMN 显式分类面 + 本 module 降级/扩展面）。

///|
/// 列类型标签（上游 StdDataType 名空间的可承载子集，裁决②）。
#derive(Eq, Debug)
pub(all) enum StdType {
  TBool
  TInt
  TLong
  TDouble
  TDecimal
  TString
}

///|
/// StdType → StdDataType 名空间标签（探针 StdDataType.java 枚举 text 面）。
pub fn StdType::tag(self : StdType) -> String {
  match self {
    TBool => "boolean"
    TInt => "int"
    TLong => "long"
    TDouble => "double"
    TDecimal => "decimal"
    TString => "string"
  }
}

///|
/// StdDataType 名空间标签 → StdType；子集外标签（bigint/float/date/…）
/// 返回 None（UnsupportedFieldType 降级入口，不静默接受）。
pub fn std_type_from_tag(tag : String) -> StdType? {
  match tag {
    "boolean" => Some(TBool)
    "int" => Some(TInt)
    "long" => Some(TLong)
    "double" => Some(TDouble)
    "decimal" => Some(TDecimal)
    "string" => Some(TString)
    _ => None
  }
}

///|
/// 数据集错误域（上游 DataSetErrors.java 分类面投影 + 本 module 扩展）。
#derive(Eq, Debug)
pub(all) suberror DataSetError {
  /// 上游 ERR_DATASET_UNKNOWN_COLUMN（BaseDataSetMeta.getFieldIndex 抛出面）
  UnknownColumn(String)
  /// StdDataType 子集外标签显式降级（裁决②）
  UnsupportedFieldType(String)
  /// 排序跨型不可比（Draft Review 裁决④；agg 包 raise 面）
  IncomparableColumns(String)
  /// 聚合遇非数值非空值（agg 包 sum 面；本地裁决：显式错误不静默跳过）
  NonNumericAggregate(String)
}

///|
/// 未知列统一诊断载荷
pub fn DataSetError::unknown_column(name : String) -> DataSetError {
  UnknownColumn("unknown column: \{name}")
}

///|
/// 不支持类型标签统一诊断载荷（附标签原文，降级可追溯）
pub fn DataSetError::unsupported_field_type(tag : String) -> DataSetError {
  UnsupportedFieldType(
    "unsupported field type tag (StdDataType subset degradation): \{tag}",
  )
}

///|
/// 字段元数据（列名 + 类型标签；对齐 IDataFieldMeta 的
/// fieldName/stdDataType 最小面——sourceFieldName/ownerEntityName/computed
/// 属上游 record 溯源面，Deferred 到 record-mapping 对接 WI）。
#derive(Eq, Debug)
pub(all) struct FieldMeta {
  name : String
  std_type : StdType
}

///|
/// 按类型标签构造；子集外标签 raise UnsupportedFieldType（裁决②显式降级）。
pub fn FieldMeta::from_tag(
  name : String,
  tag : String,
) -> FieldMeta raise DataSetError {
  match std_type_from_tag(tag) {
    Some(t) => FieldMeta::{ name, std_type: t, }
    None => raise DataSetError::unsupported_field_type(tag)
  }
}

///|
/// 按已解析 StdType 构造（程序内构造面，无降级路径）
pub fn FieldMeta::of(name : String, std_type : StdType) -> FieldMeta {
  FieldMeta::{ name, std_type, }
}

///|
/// 数据集元数据（列名/列序/类型标签 + 大小写不敏感名索引；对齐
/// IDataSetMeta 最小面：isCaseInsensitive/getFieldCount/getFieldName/
/// getFieldIndex/hasField/getFieldStdType；header/trailer 元、
/// getFieldOwnerEntityName 属上游 record 面，Deferred）。
#derive(Eq, Debug)
pub(all) struct DataSetMeta {
  /// 列序（含重复名时全列保留，对齐 BaseDataSetMeta fieldMetas 列表面）
  fields : Array[FieldMeta]
  case_insensitive : Bool
}

///|
/// 构造并建立名索引：大小写不敏感时键取小写；**首注册胜**（裁决②，
/// 对齐 BaseDataSetMeta putIfAbsent）——重复名索引指向首次出现下标。
pub fn DataSetMeta::build(
  fields : Array[FieldMeta],
  case_insensitive~ : Bool = false,
) -> DataSetMeta {
  DataSetMeta::{ fields, case_insensitive, }
}

///|
/// 名 → 下标解析（首注册胜；大小写不敏感时键小写化）。
/// 未命中返回 None（`field_index` 以 raise 表达上游抛错面）。
pub fn DataSetMeta::lookup_index(self : DataSetMeta, name : String) -> Int32? {
  let key = if self.case_insensitive { name.to_lower() } else { name }
  let mut found : Int32? = None
  for i in 0..<self.fields.length() {
    let fname = if self.case_insensitive {
      self.fields[i].name.to_lower()
    } else {
      self.fields[i].name
    }
    match found {
      Some(_) => ()
      None => if fname == key { found = Some(i) }
    }
  }
  found
}

///|
/// 列名 → 下标；未知列 raise UnknownColumn（对齐上游 getFieldIndex 抛错面）。
pub fn DataSetMeta::field_index(
  self : DataSetMeta,
  name : String,
) -> Int32 raise DataSetError {
  match self.lookup_index(name) {
    Some(i) => i
    None => raise DataSetError::unknown_column(name)
  }
}

///|
/// 列名是否存在（hasField 面；重复名按首注册胜语义命中）
pub fn DataSetMeta::has_field(self : DataSetMeta, name : String) -> Bool {
  self.lookup_index(name) is Some(_)
}

///|
/// 列数（下标从 0 开始，上游 getFieldCount 面）
pub fn DataSetMeta::field_count(self : DataSetMeta) -> Int32 {
  self.fields.length()
}

///|
/// 按下标取列名（上游 getFieldName 面；越界 panic 面 = 数组直查）
pub fn DataSetMeta::field_name(self : DataSetMeta, index : Int32) -> String {
  self.fields[index].name
}

///|
/// 按下标取列类型（上游 getFieldStdType 面）
pub fn DataSetMeta::std_type(self : DataSetMeta, index : Int32) -> StdType {
  self.fields[index].std_type
}

///|
/// 投影（对齐 ProjectDataSetMeta）：只含列出的字段、序为列出序、
/// 继承大小写不敏感性；未知列 raise UnknownColumn（对齐
/// buildFieldIndexes 经 getFieldIndex 抛错）。
pub fn DataSetMeta::project(
  self : DataSetMeta,
  names : Array[String],
) -> DataSetMeta raise DataSetError {
  let kept : Array[FieldMeta] = []
  for name in names {
    kept.push(self.fields[self.field_index(name)])
  }
  DataSetMeta::build(kept, case_insensitive=self.case_insensitive)
}

///|
/// 改名（MoonBit 侧扩展，README 声明非上游保真）：`pairs` 为
/// （新名， 旧名）数组；结果保持**源列序**，被点名的列原位改名，未点名
/// 列原样保留。上游 `rename`/`projectWithRename` 的列序由 LinkedHashMap
/// 迭代序决定（宿主 Map 序），MoonBit Map 无序——本地钉定源序消解。
/// 旧名不存在 raise UnknownColumn。
pub fn DataSetMeta::rename(
  self : DataSetMeta,
  pairs : Array[(String, String)],
) -> DataSetMeta raise DataSetError {
  let renames : Array[(Int32, String)] = []
  for pair in pairs {
    let (new_name, old_name) = pair
    renames.push((self.field_index(old_name), new_name))
  }
  let fields : Array[FieldMeta] = []
  for f in self.fields {
    fields.push(f)
  }
  for pair in renames {
    let (idx, new_name) = pair
    let old = fields[idx]
    fields[idx] = FieldMeta::of(new_name, old.std_type)
  }
  DataSetMeta::build(fields, case_insensitive=self.case_insensitive)
}
