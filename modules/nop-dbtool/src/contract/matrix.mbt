/// nop-dbtool/contract：real-db 兼容矩阵 + 逐方言 live-schema 对照证据形
/// （WI5 DELTA，Cold-Start Adjudication (b)②③④/(c)/(d)/(e)——既有方言
/// DDL/migration 面零重做：DDL 语义 = WI2 `nop-orm-model/ddl` 封闭 21 词表
/// DDL faces，迁移通道 = WI3 `migration/channel.mbt`，本文件只做声明面
/// 投影与数据向量登记，零 I/O、零引擎冒充）。
/// 上游锚（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，READ-ONLY）：
/// `nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/`
/// 逐文件实名 13 real-db 声明（h2/postgresql/mysql/mariadb/oracle/mssql/db2/
/// duckdb/tdengine/postgis/h2gis/mysql5.7 `.dialect.xml`；`mysql5.7` 双登记
/// 按 WI1 钉定并入 mysql 行、不单独开矩阵行；postgis=postgresql+geo-support
/// mixin、h2gis=h2+geo-support mixin 组合生效——矩阵行标注组合事实）；注册
/// 面 `_vfs/nop/core/registry/dialect.register-model.xml`（fileType=
/// `dialect.xml`，loader `DialectModelLoader`）；选择链
/// `DialectManager.java` L90–114 `getDialectName(Connection)`
/// （productName/version/driver selector 链，无匹配 →
/// `ERR_DAO_NO_DIALECT_FOR_DATASOURCE` 响亮失败）；宿主边界行输入
/// `nop-auth-app application.yaml` `nop.datasource.jdbc-url` 用例 +
/// `jdbc-datasource.credential-type.xml`（username/password；
/// jdbcUrl/driverClassName 留 connectionConfig）。TLS/连接池上游无兼容
/// 契约声明（owner §4.3 连接/线程/池不在兼容范围）→ 矩阵 pool/tls 维 =
/// 宿主边界声明行，非 parity 维。
///
/// INV-CM1（矩阵闭合）：12 方言（WI5 行清单；mysql 行标注 mysql5.7
///   dual-registration）× 7 维（connection/transaction/pool/tls/schema/
///   ddl/migration）= 84 格，逐格显式登记，无静默省略。
/// INV-CM2（not-run 词面）：11 非 H2 方言全 7 维 + H2 pool/tls 2 宿主维
///   = 77 格 `not-run(host-unavailable)`（词面与 WI3 INV-MH3
///   `migrate_channel_status` 一致）；H2 其余 5 维（connection/transaction/
///   schema/ddl/migration）= `run(h2-channel)`（WI3 通道已声明形，可验证
///   登记）。
/// INV-CM3（fail-closed）：任何方言或维度缺失登记 = 响亮 DbToolError
///   （矩阵查询不产猜测值、不降级）。
/// INV-CM4（live-schema 证据形）：逐方言证据向量 = 已交付 DDL faces
///   （`@ddl.ddl_dialect_names` 封闭词表成员判定）声明面投影 + 迁移
///   carrier 判定（wire WI3 `migrate_channel_status`）——11 非 H2 方言 =
///   投影 + not-run 登记；H2 = 离线形（INV-CM6）；真实连接 = 宿主 +
///   parity WI7 live CI 载体，本 WI 消费不反向依赖。
/// INV-CM5（选择链投影）：DialectManager L90–114 selector 链 =
///   productName → 方言名单射 + 无匹配 `ERR_DAO_NO_DIALECT_FOR_DATASOURCE`
///   响亮失败（fail-closed，与 reverse-db 拒绝面同形分立）。
/// INV-CM6（H2 离线形延展）：`h2_offline_evidence_chain` = 延展
///   `migration/channel.mbt` `migrate_h2_chain_steps` 决策面的纯逻辑链
///   投影——不新增真实连接、不冒充 H2 引擎（channel.mbt 头注 Closed
///   Adjudication 不变），MoonBit 侧零驱动 I/O；真实 H2 JDBC 可观察执行
///   归 parity WI7 live CI 载体。

///|
/// not-run 登记词面（INV-CM2：与 WI3 INV-MH3 `migrate_channel_status`
/// 非 H2 分支逐字一致）。
pub const MATRIX_NOT_RUN : String = "not-run(host-unavailable)"

///|
/// H2 通道可验证登记词面（INV-CM2：5 维 = WI3 `cli.migrate.h2` 通道已
/// 声明形；pool/tls 不入此词面）。
pub const MATRIX_RUN_H2 : String = "run(h2-channel)"

///|
/// 选择链无匹配响应亮错误词面（INV-CM5：DialectManager L90–114
/// `ERR_DAO_NO_DIALECT_FOR_DATASOURCE` 逐字）。
pub const MATRIX_ERR_NO_DIALECT : String = "ERR_DAO_NO_DIALECT_FOR_DATASOURCE"

///|
/// 矩阵方言行清单（INV-CM1：WI5 行 12 方言；mysql5.7 按 WI1 双登记并入
/// mysql 行——上游 13 实名文件、12 矩阵行）。
pub fn matrix_dialects() -> Array[String] {
  [
    "h2", "postgresql", "mysql", "mariadb", "oracle", "mssql", "dm", "db2", "duckdb",
    "tdengine", "postgis", "h2gis",
  ]
}

///|
/// 矩阵能力维清单（INV-CM1：连接/事务/连接池/TLS/schema/DDL/迁移七维；
/// pool/tls = 宿主边界声明维，非 parity 维）。
pub fn matrix_dims() -> Array[String] {
  ["connection", "transaction", "pool", "tls", "schema", "ddl", "migration"]
}

///|
/// H2 可验证维（INV-CM2：5 维 = h2 通道已声明形）。
pub fn h2_verifiable_dims() -> Array[String] {
  ["connection", "transaction", "schema", "ddl", "migration"]
}

///|
/// H2 宿主边界维（INV-CM2：池/TLS 即使 H2 本地可得亦非 MoonBit 侧可验证维
/// ——宿主行登记）。
pub fn h2_host_boundary_dims() -> Array[String] {
  ["pool", "tls"]
}

///|
/// 矩阵单格状态（INV-CM1/CM2/CM3）：方言/维越界 = 响亮 DbToolError；
/// H2 × 5 可验证维 = `run(h2-channel)`，其余（11 方言 × 7 + H2 pool/tls）
/// = `not-run(host-unavailable)`。
pub fn matrix_cell_status(
  dialect : String,
  dim : String,
) -> String raise @meta.DbToolError {
  if !array_contains(matrix_dialects(), dialect) {
    raise @meta.DbToolError::EUnsupportedOp(
      "db-real-matrix: unknown dialect row: \{dialect}",
    )
  }
  if !array_contains(matrix_dims(), dim) {
    raise @meta.DbToolError::EUnsupportedOp(
      "db-real-matrix: unknown dimension: \{dim}",
    )
  }
  if dialect == "h2" && !array_contains(h2_host_boundary_dims(), dim) {
    MATRIX_RUN_H2
  } else {
    MATRIX_NOT_RUN
  }
}

///|
/// 84 格显式登记枚举（INV-CM1：逐格 `dialect/dim=status` 行，无静默省略
/// ——证据 = 数据向量本体）。
pub fn matrix_cells() -> Array[String] raise @meta.DbToolError {
  let rows : Array[String] = []
  for dialect in matrix_dialects() {
    for dim in matrix_dims() {
      rows.push("\{dialect}/\{dim}=\{matrix_cell_status(dialect, dim)}")
    }
  }
  rows
}

///|
/// not-run 格计数（Adjudication (c)/(e)：77 = 11 非 H2 方言 × 7 维显式
/// not-run(host-unavailable) 登记；H2 pool/tls 2 格 = 宿主边界行另行登记，
/// H2 5 格 = run(h2-channel)——5+2+77=84 全谱闭合）。
pub fn matrix_not_run_count() -> Int32 raise @meta.DbToolError {
  let mut n = 0
  for dialect in matrix_dialects() {
    if dialect == "h2" {
      continue
    }
    for dim in matrix_dims() {
      if matrix_cell_status(dialect, dim) == MATRIX_NOT_RUN {
        n = n + 1
      }
    }
  }
  n
}

///|
/// 方言行登记注记（INV-CM1：WI1 mysql5.7 双登记钉定 + postgis/h2gis
/// geo-support mixin 组合事实；其余行零注记）。
pub fn matrix_dialect_note(dialect : String) -> String raise @meta.DbToolError {
  if !array_contains(matrix_dialects(), dialect) {
    raise @meta.DbToolError::EUnsupportedOp(
      "db-real-matrix: unknown dialect row: \{dialect}",
    )
  }
  match dialect {
    "mysql" =>
      // WI1 钉定：mysql5.7.dialect.xml 双登记差异并入 mysql 行（不单独开矩阵行）
      "dual-registration: mysql5.7 folded under mysql per WI1"
    "postgis" =>
      // postgis.dialect.xml extends postgresql.dialect.xml + geo-support mixin
      "geo-support mixin: extends postgresql.dialect.xml + geo-support"
    "h2gis" =>
      // h2gis.dialect.xml extends h2.dialect.xml + geo-support mixin
      "geo-support mixin: extends h2.dialect.xml + geo-support"
    _ => ""
  }
}

///|
/// 逐方言 live-schema 对照证据形（INV-CM4）：已交付 DDL faces 声明面投影
/// ——封闭词表成员判定（`@ddl.ddl_dialect_names`，WI2 21 词表含 13
/// real-db）+ 迁移 carrier wire（WI3 `migrate_channel_status`）+ 方言注记；
/// 词表外方言 = fail-closed（零 I/O——真实连接证据归宿主 + parity WI7）。
pub fn live_schema_evidence_shape(
  dialect : String,
) -> Array[String] raise @meta.DbToolError {
  if !array_contains(matrix_dialects(), dialect) {
    raise @meta.DbToolError::EUnsupportedOp(
      "db-real-matrix: unknown dialect row: \{dialect}",
    )
  }
  if !array_contains(@ddl.ddl_dialect_names(), dialect) {
    raise @meta.DbToolError::EUnsupportedOp(
      "db-real-matrix: dialect missing from WI2 DDL face vocabulary: \{dialect}",
    )
  }
  let note = matrix_dialect_note(dialect)
  let note_line = if note == "" { "note=none" } else { "note=\{note}" }
  [
    "dialect=\{dialect}",
    "ddl-face=@ddl.ddl_dialect(\{dialect}) (WI2 closed vocabulary)",
    "migration-carrier=\{@mig.migrate_channel_status(dialect)}",
    note_line,
    "evidence=declaration-projection(no-io; live=host/parity-WI7)",
  ]
}

///|
/// 选择链 productName 清单（INV-CM5：12 矩阵方言逐方言声明实名 productName
/// ——上游 `.dialect.xml`/selector 声明面投影）。
pub fn dialect_selector_product_names() -> Array[String] {
  [
    "H2", "PostgreSQL", "MySQL", "MariaDB", "Oracle", "Microsoft SQL Server", "DM DBMS",
    "DB2", "DuckDB", "TDengine", "PostGIS", "H2GIS",
  ]
}

///|
/// 选择链投影（INV-CM5）：productName → 方言行；无匹配 = 响亮
/// `ERR_DAO_NO_DIALECT_FOR_DATASOURCE`（DialectManager L90–114 fail-loud
/// 逐位——不猜测、不降级默认方言）。
pub fn dialect_for_product(
  product_name : String,
) -> String raise @meta.DbToolError {
  let dialects = matrix_dialects()
  let products = dialect_selector_product_names()
  for i in 0..<products.length() {
    if products[i] == product_name {
      return dialects[i]
    }
  }
  raise @meta.DbToolError::EUnsupportedOp(
    "\{MATRIX_ERR_NO_DIALECT}: productName=\{product_name}",
  )
}

///|
/// 宿主边界行（Adjudication (c)⑤：TLS/连接池/OAuth 形宿主登记——上游无
/// 兼容契约声明，连接/线程/池不在兼容范围；OAuth 形 = credential
/// jdbc-datasource username/password + connectionConfig 宿主位）。
pub fn host_boundary_rows() -> Array[String] {
  [
    "pool=host-boundary(not-run: no upstream compat contract, owner §4.3)", "tls=host-boundary(not-run: no upstream compat contract, owner §4.3)",
    "oauth=host-boundary(analog: credential jdbc-datasource username/password; jdbcUrl/driverClassName=connectionConfig)",
  ]
}

///|
/// H2 离线形证据链（INV-CM6）：wire WI3 `migrate_h2_chain_steps` 决策面
/// 纯逻辑延展——逐 step 投影证据行 + base 版本前缀 + 纯逻辑/零驱动 I/O
/// 标注；不冒充 H2 引擎，真实执行 = parity WI7 live CI 载体。
pub fn h2_offline_evidence_chain(version : String) -> Array[String] {
  let steps = @mig.migrate_h2_chain_steps(version)
  let out : Array[String] = [
    "chain=h2-offline(pure-logic; zero-driver-io; live=parity-WI7)",
    "base=\{@mig.base_version_prefix(version)}",
  ]
  for i, step in steps {
    out.push("step=\{i + 1} \{step} evidence=declaration-projection")
  }
  out
}

///|
fn array_contains(list : Array[String], value : String) -> Bool {
  for item in list {
    if item == value {
      return true
    }
  }
  false
}

///|
