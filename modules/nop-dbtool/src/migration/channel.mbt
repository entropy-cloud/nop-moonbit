/// nop-dbtool/migration：`cli.migrate.h2` 通道契约投影（§b.2）——契约 =
/// `nop-compat/suite/drivers/cli/db-migration.md` §b.2。真实建库/INFORMATION_SCHEMA
/// 投影/H2 驱动 = 宿主注入闭包（Closed Adjudication：MoonBit 侧不冒充数据库、
/// 不重造 H2）；本包只投影确定性链条的纯逻辑决策面。
///
/// INV-MH1（确定性链条）：单 step 四段——gen empty→baseline、gen baseline→model、
///   `db-migration migrate --locations /migrations --query-space default`、归一化
///   schema 投影；base 版本 = version 首个点段前缀（"wi14-0.6.0"→"wi14"，
///   MigrationVersionComparator 语义下前缀严格小于扩展版本保证顺序）。
/// INV-MH2（台账排除）：归一化对照排除 `NOP_DB_MIGRATION%` 台账表
///   （HISTORY/CHANGE/MARKER 大小写不敏感前缀匹配）。
/// INV-MH3（其余方言 not-run）：H2 以外真实方言 migrate/plan/validate 可观察
///   case = WI5/WI7 live carrier，词汇 `not-run(host-unavailable)`——本包仅承载
///   carrier 词面判定，不落不可验证 case。

///|
/// base 版本前缀（§b.2 链条第 1 段：首个点段前缀；`wi14-0.6.0` → `wi14`——
/// 首个 `.` 前段 + 剥离段尾 `-<数字>` 连字符尾段）。
pub fn base_version_prefix(version : String) -> String {
  let first_dot = match string_index_of(version, ".") {
    Some(i) => i
    None => version.length()
  }
  let head = string_substring(version, 0, first_dot)
  // 段尾 `-<数字>` 剥离（wi14-0 → wi14；无 `-<数字>` 尾段原样）
  let chars : Array[Char] = []
  for ch in head {
    chars.push(ch)
  }
  let mut dash = -1
  for i in 0..<chars.length() {
    if chars[i] == '-' {
      dash = i
    }
  }
  let mut end = chars.length()
  if dash >= 0 {
    let mut all_digits = true
    for j in (dash + 1)..<chars.length() {
      if chars[j] < '0' || chars[j] > '9' {
        all_digits = false
      }
    }
    if all_digits && dash + 1 < chars.length() {
      end = dash
    }
  }
  let buf = StringBuilder()
  for i in 0..<end {
    buf.write_char(chars[i])
  }
  buf.to_string()
}

///|
/// 台账表判定（INV-MH2）：大小写不敏感 `nop_db_migration` 前缀。
pub fn is_ledger_table(table_name : String) -> Bool {
  string_starts_with(lower_ascii(table_name), "nop_db_migration")
}

///|
fn lower_ascii(s : String) -> String {
  let buf = StringBuilder()
  for ch in s {
    if ch >= 'A' && ch <= 'Z' {
      buf.write_char((ch.to_int() + 32).to_char().unwrap_or(ch))
    } else {
      buf.write_char(ch)
    }
  }
  buf.to_string()
}

///|
/// 归一化 schema 行投影（§b.2 第 4 段闭包形状）：宿主注入两段查询的行集
/// （columns 段 + table_constraints 段，宿主已 ORDER BY、已剥页脚/行尾空白），
/// 本面剔除台账表行并按段拼接确定性文本。行 = 段名 + 制表符拼接列值。
pub fn project_normalized_schema(
  column_rows : Array[Array[String]],
  constraint_rows : Array[Array[String]],
) -> String {
  let buf = StringBuilder()
  buf.write_string("[columns]\n")
  for row in column_rows {
    if row.length() == 0 || is_ledger_table(row[0]) {
      continue
    }
    buf.write_string(join_tabs(row))
    buf.write_char('\n')
  }
  buf.write_string("[table_constraints]\n")
  for row in constraint_rows {
    if row.length() == 0 || is_ledger_table(row[0]) {
      continue
    }
    buf.write_string(join_tabs(row))
    buf.write_char('\n')
  }
  buf.to_string()
}

///|
fn join_tabs(row : Array[String]) -> String {
  let buf = StringBuilder()
  for i, v in row {
    if i > 0 {
      buf.write_char('\t')
    }
    buf.write_string(v)
  }
  buf.to_string()
}

///|
/// migrate 链条 step 计划（§b.2 四段确定性投影：宿主 runner 执行的 step 序与
/// 参数决策面；oracle 文件集 = 两个 migration.xml + schema.txt）。
pub fn migrate_h2_chain_steps(version : String) -> Array[String] {
  let base = base_version_prefix(version)
  [
    "gen-migration empty->baseline migrations/\{base}.migration.xml",
    "gen-migration baseline->model migrations/\{version}.migration.xml",
    "db-migration migrate --locations /migrations --query-space default",
    "normalized-schema INFORMATION_SCHEMA columns+table_constraints exclude NOP_DB_MIGRATION%",
  ]
}

///|
/// 方言 carrier 判定（INV-MH3）：h2 = H2-only 通道内；其余 real-db 方言 =
/// `not-run(host-unavailable)`（WI5/WI7 live carrier 词面）。
pub fn migrate_channel_status(dialect : String) -> String {
  if lower_ascii(dialect) == "h2" {
    "run"
  } else {
    "not-run(host-unavailable)"
  }
}
