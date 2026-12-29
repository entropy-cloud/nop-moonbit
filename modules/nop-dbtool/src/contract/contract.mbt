/// nop-dbtool/contract：外部输出契约投影 + reverse-db 边界 + CLI 命令面投影
/// （WI4 DELTA，Closed Adjudication ③/⑤——wire 裁决：本包只消费已交付 WI2
/// nop-orm-model diff/filter/check 面、WI3 migration 命令面与本 module
/// meta/sync 面，零复制零重做）。上游探针钉（ISS-0045，path@commit 存在且为
/// HEAD 祖先形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2`。
///
/// INV-CO1（diff 外部输出形，Closed Adjudication ⑤）：`diff_ops_external` =
/// WI2 `diff_models_checked`（封闭八操作 + useless 过滤 + type-change 响亮）
/// 直接 wire——外部输出形 = 过滤后的 DiffOp 序列，备注级差异不产输出。
/// INV-CO2（useless-diff 过滤形）：同名列/索引/唯一键仅备注级（comment/
/// displayName）差异 → 外部输出零操作（OrmDbDiffer.isUselessDiff L342
/// 投影——降级消解非拒绝）。
/// INV-CO3（type-change 响亮形，Closed Adjudication ②）：上游 grep
///   typeChange|type-change 零命中——无上游字面输出族；type-change 输出 =
///   响亮语义投影（wire WI2 check_column_changes_loud：precision/scale/
///   nullability/default 四扩展位 + diff_models 既有 std_sql_type/PK 位），
///   绝不静默渲染猜测 ALTER。
/// INV-CO4（unknown-type 降级形，Closed Adjudication ②）：JdbcMetaDiscovery
///   L343-358 逐句投影——native type 未知名 → jdbc std 回退；回退 OTHER/
///   ARRAY/null 且 ignoreUnknownType=true → VARCHAR 降级；ignore=false →
///   OTHER 告警继续（降级投影，非拒绝——与 reverse-db 拒绝面互斥分立）。
/// INV-CO5（sync-DDL 外部输出形）：`sync_ddl_external` = 本 module sync 包
///   `sync_ddl` 零重做 wire（档序/响亮位原样），方言决定引用形态。
/// INV-CO6（零 I/O）：外部输出形只产 DiffOp/SQL 文本数组/确定性文本，打印
///   与 JDBC 连接归宿主（CliDbMigrationGenerateCommand 消费侧 = 宿主）。

///|
/// 探测外部输出形（INV-CO1 族证据，Closed Adjudication ②）：DataBaseMeta
/// 容器 → 确定性 key=value 行文本（product/driver/schemas/tables 四行，
/// 上游 DataBaseMeta.java 字段位投影；宿主打印侧消费形）。
pub fn meta_summary(meta : @meta.DataBaseMeta) -> String {
  let buf = StringBuilder()
  buf.write_string("product=\{meta.product_name} \{meta.product_version}")
  buf.write_string("\ndriver=\{meta.driver_name} \{meta.driver_version}")
  buf.write_string("\nschemas=\{meta.schemas.length()}")
  buf.write_string("\ntables=\{meta.tables.length()}")
  buf.to_string()
}

///|
/// unknown-type 降级投影（INV-CO4）：fallback = 宿主 StdSqlType.fromJdbcType
/// 回退位（JDBC 类型映射 = 宿主）；未知回退（OTHER/ARRAY/空）在
/// ignoreUnknownType=true 时降级 VARCHAR，false 时告警继续原样返回——
/// 永不 raise（降级非拒绝）。
pub fn unknown_type_std(
  fallback_std_type : String,
  ignore_unknown_type : Bool,
) -> String {
  let unknown = fallback_std_type == "" ||
    fallback_std_type == "OTHER" ||
    (ignore_unknown_type && fallback_std_type == "ARRAY")
  if unknown && ignore_unknown_type {
    return "VARCHAR"
  }
  fallback_std_type
}

///|
/// diff 外部输出形（INV-CO1/CO2/CO3）：before → after 过滤后 DiffOp 序列；
/// 备注级差异零输出（CO2），type-change 位响亮 OrmModelError（CO3）。
pub fn diff_ops_external(
  before : @mdl.OrmModel,
  after : @mdl.OrmModel,
) -> Array[@ddl.DiffOp] raise @mdl.OrmModelError {
  @ddl.diff_models_checked(before, after)
}

///|
/// diff SQL 文本外部输出形（INV-CO1）：过滤后操作经 WI3 apply_diff 单操作
/// 面发射（eql 方言引用形态）；受检错误并入 DbToolError 单谱系（EModelFailed
/// ——type-change 响亮位不吞不降）。
pub fn diff_ddl_external(
  before : @mdl.OrmModel,
  after : @mdl.OrmModel,
  dialect : @eql.Dialect,
) -> Array[String] raise @meta.DbToolError {
  let ops = diff_ops_external(before, after) catch {
    err => raise @meta.DbToolError::EModelFailed(cause=err)
  }
  @ddl.apply_diff(ops, dialect) catch {
    err => raise @meta.DbToolError::EModelFailed(cause=err)
  }
}

///|
/// sync-DDL 外部输出形（INV-CO5）：sync 包 `sync_ddl` 零重做 wire——档序
/// （表 add→update→remove）与列 modify 响亮位原样。
pub fn sync_ddl_external(
  before : @mdl.OrmModel,
  after : @mdl.OrmModel,
  dialect : @eql.Dialect,
) -> Array[String] raise @meta.DbToolError {
  @sync.sync_ddl(before, after, dialect)
}
