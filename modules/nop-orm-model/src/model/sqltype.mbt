/// nop-orm-model/model：stdSqlType↔stdDataType 双向映射面——上游探针钉
/// （path@commit 存在且为 HEAD 祖先形，ISS-0045）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// 下 `nop-kernel/nop-commons/src/main/java/io/nop/commons/type/StdSqlType.java`
/// （28 对 verbatim，裁决②）。两枚举为**本包私有**（裁决②：nop-core 无 StdDataType
/// face，grep 零；`SqlType`/`DataType` 不进包 mbti）。
///
/// INV-M1：正向 `default_data_type(SqlType)` 覆盖 28 对全部成员，无遗漏、无默认
///   分支回退（match 尽举，编译期封闭）。
/// INV-M2：反向 `default_sql_type(DataType)` 非单射（上游 stdTypeMap 一对一落表
///   但 STRING/BYTES/DATABASE 多 sql 源）——反向量 = 回退首对（裁决②），README
///   注记 FLOAT/REAL 非对称（sql FLOAT→data DOUBLE；data FLOAT→sql REAL）。
/// INV-M3：WI9a 别名集仅扩展解析接受集，不改任何既有映射条目（G-3 裁决
///   TEXT→CLOB / BOOL→BOOLEAN / NUMBER→DECIMAL、INT→INTEGER）；WI9b 两
///   LOCAL_TIME_ZONE 枚举成员保留。
/// INV-M4：精度/标度位随对保留——allowPrecision ∈ {CHAR,VARCHAR,DECIMAL,BINARY,
///   VARBINARY}；allowScale 仅 DECIMAL（上游构造参数逐字）。
/// INV-M5：未知类型名解析一律响亮 `OrmModelError::EUnknownType`，绝不静默回退
///   （上游「无静默跳过」语义同构）。

///|
/// 上游 StdSqlType 28 成员的私有投影（成员序 = 上游声明序）
priv enum SqlType {
  SqlBoolean
  SqlTinyInt
  SqlSmallInt
  SqlInteger
  SqlBigInt
  SqlDecimal
  SqlFloat
  SqlReal
  SqlDouble
  SqlNumeric
  SqlDate
  SqlTime
  SqlDateTime
  SqlTimeWithLocalTimeZone
  SqlTimestamp
  SqlTimestampWithLocalTimeZone
  SqlChar
  SqlVarChar
  SqlBinary
  SqlVarBinary
  SqlArray
  SqlOther
  SqlJson
  SqlClob
  SqlBlob
  SqlAny
  SqlGeometry
  SqlUuid
}

///|
/// 上游 StdDataType 成员的私有投影（仅 28 对涉及的目标位）
priv enum DataType {
  DataBoolean
  DataByte
  DataShort
  DataInt
  DataLong
  DataDecimal
  DataDouble
  DataFloat
  DataDate
  DataTime
  DataDateTime
  DataTimestamp
  DataString
  DataBytes
  DataList
  DataAny
  DataGeometry
}

///|
/// 上游 stdSqlType 位（裁决赛 ②28 对 verbatim，源 StdSqlType.java 构造参数序）
fn sql_type_data_type(self : SqlType) -> DataType {
  match self {
    SqlBoolean => DataBoolean
    SqlTinyInt => DataByte
    SqlSmallInt => DataShort
    SqlInteger => DataInt
    SqlBigInt => DataLong
    SqlDecimal => DataDecimal
    SqlFloat => DataDouble
    SqlReal => DataFloat
    SqlDouble => DataDouble
    SqlNumeric => DataDecimal
    SqlDate => DataDate
    SqlTime => DataTime
    SqlDateTime => DataDateTime
    SqlTimeWithLocalTimeZone => DataTime
    SqlTimestamp => DataTimestamp
    SqlTimestampWithLocalTimeZone => DataTimestamp
    SqlChar => DataString
    SqlVarChar => DataString
    SqlBinary => DataBytes
    SqlVarBinary => DataBytes
    SqlArray => DataList
    SqlOther => DataAny
    SqlJson => DataString
    SqlClob => DataString
    SqlBlob => DataBytes
    SqlAny => DataAny
    SqlGeometry => DataGeometry
    SqlUuid => DataString
  }
}

///|
/// 上游 stdDataType 位反向 = 回退首对（INV-M2；非单射方向确定性钉定）
fn data_type_sql_type(self : DataType) -> SqlType {
  match self {
    DataBoolean => SqlBoolean
    DataByte => SqlTinyInt
    DataShort => SqlSmallInt
    DataInt => SqlInteger
    DataLong => SqlBigInt
    DataDecimal => SqlDecimal
    DataDouble => SqlFloat
    DataFloat => SqlReal
    DataDate => SqlDate
    DataTime => SqlTime
    DataDateTime => SqlDateTime
    DataTimestamp => SqlTimestamp
    DataString => SqlChar
    DataBytes => SqlBinary
    DataList => SqlArray
    DataAny => SqlAny
    DataGeometry => SqlGeometry
  }
}

///|
/// 上游枚举常量名（stdNameMap 键集 = getName() 位，大写规范形）
fn sql_type_name(self : SqlType) -> String {
  match self {
    SqlBoolean => "BOOLEAN"
    SqlTinyInt => "TINYINT"
    SqlSmallInt => "SMALLINT"
    SqlInteger => "INTEGER"
    SqlBigInt => "BIGINT"
    SqlDecimal => "DECIMAL"
    SqlFloat => "FLOAT"
    SqlReal => "REAL"
    SqlDouble => "DOUBLE"
    SqlNumeric => "NUMERIC"
    SqlDate => "DATE"
    SqlTime => "TIME"
    SqlDateTime => "DATETIME"
    SqlTimeWithLocalTimeZone => "TIME_WITH_LOCAL_TIME_ZONE"
    SqlTimestamp => "TIMESTAMP"
    SqlTimestampWithLocalTimeZone => "TIMESTAMP_WITH_LOCAL_TIME_ZONE"
    SqlChar => "CHAR"
    SqlVarChar => "VARCHAR"
    SqlBinary => "BINARY"
    SqlVarBinary => "VARBINARY"
    SqlArray => "ARRAY"
    SqlOther => "OTHER"
    SqlJson => "JSON"
    SqlClob => "CLOB"
    SqlBlob => "BLOB"
    SqlAny => "ANY"
    SqlGeometry => "GEOMETRY"
    SqlUuid => "UUID"
  }
}

///|
fn data_type_name(self : DataType) -> String {
  match self {
    DataBoolean => "BOOLEAN"
    DataByte => "BYTE"
    DataShort => "SHORT"
    DataInt => "INT"
    DataLong => "LONG"
    DataDecimal => "DECIMAL"
    DataDouble => "DOUBLE"
    DataFloat => "FLOAT"
    DataDate => "DATE"
    DataTime => "TIME"
    DataDateTime => "DATETIME"
    DataTimestamp => "TIMESTAMP"
    DataString => "STRING"
    DataBytes => "BYTES"
    DataList => "LIST"
    DataAny => "ANY"
    DataGeometry => "GEOMETRY"
  }
}

///|
/// 名解析（含 WI9a 别名集，INV-M3）；未知名响亮 EUnknownType（INV-M5）
fn parse_sql_type(name : String) -> SqlType raise OrmModelError {
  match name {
    "BOOLEAN" | "BOOL" => SqlBoolean
    "TINYINT" => SqlTinyInt
    "SMALLINT" => SqlSmallInt
    "INTEGER" | "INT" => SqlInteger
    "BIGINT" => SqlBigInt
    "DECIMAL" | "NUMBER" => SqlDecimal
    "FLOAT" => SqlFloat
    "REAL" => SqlReal
    "DOUBLE" => SqlDouble
    "NUMERIC" => SqlNumeric
    "DATE" => SqlDate
    "TIME" => SqlTime
    "DATETIME" => SqlDateTime
    "TIME_WITH_LOCAL_TIME_ZONE" => SqlTimeWithLocalTimeZone
    "TIMESTAMP" => SqlTimestamp
    "TIMESTAMP_WITH_LOCAL_TIME_ZONE" => SqlTimestampWithLocalTimeZone
    "CHAR" => SqlChar
    "VARCHAR" => SqlVarChar
    "BINARY" => SqlBinary
    "VARBINARY" => SqlVarBinary
    "ARRAY" => SqlArray
    "OTHER" => SqlOther
    "JSON" => SqlJson
    "CLOB" | "TEXT" => SqlClob
    "BLOB" => SqlBlob
    "ANY" => SqlAny
    "GEOMETRY" => SqlGeometry
    "UUID" => SqlUuid
    _ => raise OrmModelError::EUnknownType(name)
  }
}

///|
fn parse_data_type(name : String) -> DataType raise OrmModelError {
  match name {
    "BOOLEAN" => DataBoolean
    "BYTE" => DataByte
    "SHORT" => DataShort
    "INT" => DataInt
    "LONG" => DataLong
    "DECIMAL" => DataDecimal
    "DOUBLE" => DataDouble
    "FLOAT" => DataFloat
    "DATE" => DataDate
    "TIME" => DataTime
    "DATETIME" => DataDateTime
    "TIMESTAMP" => DataTimestamp
    "STRING" => DataString
    "BYTES" => DataBytes
    "LIST" => DataList
    "ANY" => DataAny
    "GEOMETRY" => DataGeometry
    _ => raise OrmModelError::EUnknownType(name)
  }
}

///|
/// 精度位（INV-M4）：上游构造参数 allowPrecision 逐字
fn sql_type_allow_precision(self : SqlType) -> Bool {
  match self {
    SqlDecimal | SqlChar | SqlVarChar | SqlBinary | SqlVarBinary => true
    _ => false
  }
}

///|
/// 标度位（INV-M4）：仅 DECIMAL（上游构造参数 allowScale 逐字）
fn sql_type_allow_scale(self : SqlType) -> Bool {
  match self {
    SqlDecimal => true
    _ => false
  }
}

///|
/// 规范名解析：别名（WI9a）折叠为大写规范枚举名；未知名响亮报错（INV-M5）。
pub fn resolve_sql_type(name : String) -> String raise OrmModelError {
  sql_type_name(parse_sql_type(name))
}

///|
/// 正向映射的字符串入口：canonical stdSqlType 名 → default stdDataType 名
/// （28 对 + 别名集；INV-M1/M3）
pub fn default_data_type_name(sql_type : String) -> String raise OrmModelError {
  data_type_name(sql_type_data_type(parse_sql_type(sql_type)))
}

///|
/// 反向映射的字符串入口：stdDataType 名 → default stdSqlType 名（回退首对，
/// INV-M2）
pub fn default_sql_type_name(data_type : String) -> String raise OrmModelError {
  sql_type_name(data_type_sql_type(parse_data_type(data_type)))
}

///|
/// 精度位字符串入口（INV-M4）；未知名响亮报错
pub fn allow_precision(sql_type : String) -> Bool raise OrmModelError {
  sql_type_allow_precision(parse_sql_type(sql_type))
}

///|
/// 标度位字符串入口（INV-M4）；未知名响亮报错
pub fn allow_scale(sql_type : String) -> Bool raise OrmModelError {
  sql_type_allow_scale(parse_sql_type(sql_type))
}

///|
/// EUnsupportedOp 构造位（跨包消费的单一构造点：DDL/diff 的响亮不支持路径，
/// INV-D2/D3；构造本体落本包以保持错误面封闭）
pub fn OrmModelError::unsupported(msg : String) -> OrmModelError {
  EUnsupportedOp(msg)
}
