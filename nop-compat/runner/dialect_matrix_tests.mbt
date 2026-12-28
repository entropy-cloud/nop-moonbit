/// nop-compat runner core — dialect matrix guard tests (WI1, db-schema-compat).
///
/// 对账守卫（形态对齐 runner ci-report 的矩阵↔registry 一致性检查）：
/// 枚举 pin commit `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 上的
/// - 18 个生产 `.dialect.xml`（nop-dao `_vfs/nop/dao/dialect/`）
/// - 3 个测试 mixin `.dialect.xml`（nop-orm-eql test resources）
/// - 9 个 `selector/*.selector.yaml`
/// 断言与矩阵 21 条 1:1（无悬空名、无缺文件、kind 与冻结 inventory
/// `dialectRegistry` 快照一致、`x:extends` 链与 mixin 列一致）。
/// 全部内联 fixture、零宿主读取、零真实 DB（runner 测试铁律）。
/// 路径/kind/链清单为评审冷启动实测钉定值。

///|
/// 18 个生产方言文件（pin commit 实测枚举）。
let prod_dialect_files : Array[String] = [
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/db2.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/default.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/dm.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/duckdb.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/es.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/geo-support.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/h2.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/h2gis.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/mariadb.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/mssql.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/mysql.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/mysql5.7.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/oracle-reverse.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/oracle.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/postgis.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/postgresql.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/tdengine.dialect.xml",
  "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/window-expr-support.dialect.xml",
]

///|
/// 3 个测试 mixin（nop-orm-eql test resources，pin commit 实测枚举）。
let test_dialect_files : Array[String] = [
  "nop-persistence/nop-orm-eql/src/test/resources/_vfs/nop/dao/dialect/test-interval-literal.dialect.xml",
  "nop-persistence/nop-orm-eql/src/test/resources/_vfs/nop/dao/dialect/test-nulls-features.dialect.xml",
  "nop-persistence/nop-orm-eql/src/test/resources/_vfs/nop/dao/dialect/test-window-features.dialect.xml",
]

///|
/// 9 个 selector（只有 9 个方言有 selector；mysql5.7/postgis/h2gis/tdengine
/// 等 12 个名字无 selector 文件——评审钉定）。
let selector_names : Array[String] = [
  "db2", "dm", "duckdb", "h2", "mariadb", "mssql", "mysql", "oracle", "postgresql",
]

///|
/// 冻结 inventory `nop-builtin-models.json` `dialectRegistry` 21 条
/// name/kind 快照（与已交付清单逐一对照；矩阵 kind 必须与其相等）。
let inventory_dialect_registry : Array[(String, String)] = [
  ("db2", "real-db"),
  ("default", "default-base"),
  ("dm", "real-db"),
  ("duckdb", "real-db"),
  ("es", "special-store"),
  ("geo-support", "capability-mixin"),
  ("h2", "real-db"),
  ("h2gis", "real-db"),
  ("mariadb", "real-db"),
  ("mssql", "real-db"),
  ("mysql", "real-db"),
  ("mysql5.7", "real-db"),
  ("oracle", "real-db"),
  ("oracle-reverse", "reverse-helper"),
  ("postgis", "real-db"),
  ("postgresql", "real-db"),
  ("tdengine", "real-db"),
  ("test-interval-literal", "capability-mixin"),
  ("test-nulls-features", "capability-mixin"),
  ("test-window-features", "capability-mixin"),
  ("window-expr-support", "capability-mixin"),
]

///|
/// 逐文件 `x:extends` 链（pin commit 逐文件实测；矩阵 mixin 列必须与其一致）。
let pinned_extends_chains : Array[(String, Array[String])] = [
  ("db2", ["default", "window-expr-support"]),
  ("default", []),
  ("dm", ["default", "geo-support", "window-expr-support"]),
  ("duckdb", ["postgresql", "geo-support"]),
  ("es", ["default"]),
  ("geo-support", []),
  ("h2", ["default", "window-expr-support"]),
  ("h2gis", ["h2", "geo-support"]),
  ("mariadb", ["mysql"]),
  ("mssql", ["default", "window-expr-support"]),
  ("mysql", ["default", "geo-support", "window-expr-support"]),
  ("mysql5.7", ["mysql"]),
  ("oracle", ["default", "window-expr-support"]),
  ("oracle-reverse", ["oracle"]),
  ("postgis", ["postgresql", "geo-support"]),
  ("postgresql", ["default", "window-expr-support"]),
  ("tdengine", ["default"]),
  ("test-interval-literal", ["h2"]),
  ("test-nulls-features", ["h2"]),
  ("test-window-features", ["h2"]),
  ("window-expr-support", []),
]

///|
fn dialect_matrix_fixture() -> DialectMatrix raise {
  match parse_dialect_matrix(dialect_matrix_text()) {
    Ok(m) => m
    Err(e) => fail("dialect matrix fixture must parse: \{e}")
  }
}

///|
fn stem_of(path : String) -> String {
  // `.dialect.xml` 文件 stem：取最后一个 '/' 之后的文件名（去掉 `.dialect.xml`）。
  let mut last_slash = -1
  for i in 0..<path.length() {
    match path.get_char(i) {
      Some(c) => if c == '/' { last_slash = i }
      None => ()
    }
  }
  let file = path[last_slash + 1:].to_owned()
  file[:file.length() - ".dialect.xml".length()].to_owned()
}

///|
/// 守卫 1：矩阵可解析且恰为 21 条；名字/矩阵序 = 路径 stem 集（双向无悬空）。
test "dialect matrix: 1:1 with the pinned production+test dialect file sets" {
  let matrix = dialect_matrix_fixture()
  assert_eq(matrix.pinned_commit, "5b0e96ca2489a6df411fd9bd87d782e1d67149e2")
  assert_eq(matrix.entries.length(), 21)
  let from_files : Map[String, String] = Map([])
  for f in prod_dialect_files {
    from_files.set(stem_of(f), f)
  }
  for f in test_dialect_files {
    if from_files.contains(stem_of(f)) {
      fail("test mixin collides with a production dialect: \{f}")
    }
    from_files.set(stem_of(f), f)
  }
  assert_eq(from_files.length(), 21)
  // 文件集 → 矩阵（无缺条目）+ 矩阵 → 文件集（无悬空名/无错 sourceFile）。
  for e in matrix.entries {
    match from_files.get(e.name) {
      Some(path) => assert_eq(e.source_file, path)
      None =>
        fail("dangling matrix entry '\{e.name}' has no pinned dialect file")
    }
  }
  for name, _ in from_files {
    let mut found = false
    for e in matrix.entries {
      if e.name == name {
        found = true
        break
      }
    }
    if !found {
      fail("pinned dialect file '\{name}' has no matrix entry")
    }
  }
  // 枚举口径复核：18 生产 + 3 测试 = 21。
  assert_eq(prod_dialect_files.length(), 18)
  assert_eq(test_dialect_files.length(), 3)
}

///|
/// 守卫 2：selector 集 1:1（9 个 selector ↔ 9 个矩阵条目名；其余 12 个名字
/// 无 selector——mysql5.7 经 mysql 族名匹配、postgis/h2gis 经组合、
/// tdengine/default/oracle-reverse/mixin/es 无 selector）。
test "dialect matrix: selectors reconcile 1:1 with matrix names" {
  let matrix = dialect_matrix_fixture()
  let names : Map[String, Unit] = Map([])
  for e in matrix.entries {
    names.set(e.name, ())
  }
  assert_eq(selector_names.length(), 9)
  for s in selector_names {
    if !names.contains(s) {
      fail("selector '\{s}' has no matrix entry")
    }
  }
  let with_selector : Map[String, Unit] = Map([])
  for s in selector_names {
    with_selector.set(s, ())
  }
  let mut without = 0
  for e in matrix.entries {
    if with_selector.contains(e.name) {
      assert_eq(e.kind, "real-db")
    } else {
      without = without + 1
    }
  }
  assert_eq(without, 12)
  // h2 是唯一当前 real-db 载体上已交付可观测 case 的方言（registry case 锚）。
  for e in matrix.entries {
    if e.name == "h2" {
      assert_eq(e.kind, "real-db")
      assert_eq(e.status, DialectNotRun)
    }
  }
}

///|
/// 守卫 3：kind 与冻结 inventory dialectRegistry 快照逐一相等（21↔21）。
test "dialect matrix: kinds match the frozen inventory dialectRegistry snapshot" {
  let matrix = dialect_matrix_fixture()
  assert_eq(inventory_dialect_registry.length(), 21)
  let by_name : Map[String, DialectMatrixEntry] = Map([])
  for e in matrix.entries {
    by_name.set(e.name, e)
  }
  for pair in inventory_dialect_registry {
    match by_name.get(pair.0) {
      Some(e) => assert_eq(e.kind, pair.1)
      None => fail("inventory dialect '\{pair.0}' missing from matrix")
    }
  }
  for e in matrix.entries {
    let mut found = false
    for pair in inventory_dialect_registry {
      if pair.0 == e.name {
        found = true
        break
      }
    }
    if !found {
      fail("matrix entry '\{e.name}' is not in the inventory snapshot")
    }
  }
}

///|
/// 守卫 4：`x:extends` 链 ↔ mixin 列一致（逐文件实测链 = 矩阵 extends）。
test "dialect matrix: extends chains match the pinned per-file mixin columns" {
  let matrix = dialect_matrix_fixture()
  assert_eq(pinned_extends_chains.length(), 21)
  let by_name : Map[String, DialectMatrixEntry] = Map([])
  for e in matrix.entries {
    by_name.set(e.name, e)
  }
  for pair in pinned_extends_chains {
    match by_name.get(pair.0) {
      Some(e) => {
        let chain = pair.1
        assert_eq(e.extends.length(), chain.length())
        for i, p in chain {
          assert_eq(e.extends[i], p)
        }
      }
      None => fail("pinned chain name '\{pair.0}' missing from matrix")
    }
  }
}

///|
/// 守卫 5：mysql / mysql5.7 双登记差异全部落在可枚举字段。
test "dialect matrix: mysql vs mysql5.7 dual-registration deltas are enumerable" {
  let matrix = dialect_matrix_fixture()
  let by_name : Map[String, DialectMatrixEntry] = Map([])
  for e in matrix.entries {
    by_name.set(e.name, e)
  }
  let mysql = match by_name.get("mysql") {
    Some(e) => e
    None => fail("mysql entry missing")
  }
  let mysql57 = match by_name.get("mysql5.7") {
    Some(e) => e
    None => fail("mysql5.7 entry missing")
  }
  assert_eq(mysql.kind, "real-db")
  assert_eq(mysql57.kind, "real-db")
  assert_eq(mysql.extends, ["default", "geo-support", "window-expr-support"])
  assert_eq(mysql57.extends, ["mysql"])
  assert_eq(mysql.capability_bits.get("supportLateral"), Some("true"))
  assert_eq(mysql57.capability_bits.get("supportLateral"), Some("false"))
  assert_eq(mysql.capability_bits.get("supportDdlTransaction"), Some("false"))
  assert_eq(mysql57.capability_bits.get("supportDdlTransaction"), Some("false"))
  // 5.7 经覆盖逐个 remove 的 10 个窗口函数（rank..cume_dist）。
  assert_eq(mysql57.dead_flags.length(), 10)
  let expected_dead : Array[String] = [
    "rank", "dense_rank", "row_number", "lead", "lag", "first_value", "last_value",
    "nth_value", "percent_rank", "cume_dist",
  ]
  for f in expected_dead {
    if !mysql57.dead_flags.contains(f) {
      fail("mysql5.7 deadFlags missing window fn '\{f}'")
    }
  }
}

///|
/// 守卫 6：mixin 组合裁决——geo/window 三父同构、postgis/h2gis 组合、
/// duckdb remove ST_*、oracle 显式不含 geo-support、default 唯一空 extends
/// 生产基座。
test "dialect matrix: geo/window mixin composition adjudications hold" {
  let matrix = dialect_matrix_fixture()
  let by_name : Map[String, DialectMatrixEntry] = Map([])
  for e in matrix.entries {
    by_name.set(e.name, e)
  }
  let get = (n : String) => {
    match by_name.get(n) {
      Some(e) => e
      None => fail("\{n} entry missing")
    }
  }
  // mysql / dm 同构三父：default + geo-support + window-expr-support。
  assert_eq(get("dm").extends, ["default", "geo-support", "window-expr-support"])
  // postgis = postgresql + geo-support；h2gis = h2 + geo-support。
  assert_eq(get("postgis").extends, ["postgresql", "geo-support"])
  assert_eq(get("h2gis").extends, ["h2", "geo-support"])
  // duckdb = postgresql + geo-support 但显式 remove 全部 ST_* 空间函数（25 个）。
  let duckdb = get("duckdb")
  assert_eq(duckdb.extends, ["postgresql", "geo-support"])
  assert_eq(duckdb.dead_flags.length(), 25)
  for f in duckdb.dead_flags {
    if !f.has_prefix("st_") {
      fail("duckdb deadFlag '\{f}' is not an ST_* spatial function")
    }
  }
  // oracle 显式声明 geo-support 不在其继承面（extends 无 geo-support），
  // geometryTypeHandler 由 oracle 文件自行声明。
  let oracle_extends = get("oracle").extends
  for p in oracle_extends {
    if p == "geo-support" {
      fail("oracle must not inherit geo-support")
    }
  }
  // default 是唯一 x:extends 为空的生产基座。
  assert_eq(get("default").extends, [])
  assert_eq(get("default").kind, "default-base")
  // 5 个 capability-mixin（生产 2 + 测试 3）：生产 mixin 无 extends，
  // 测试 mixin 单父 h2。
  let mut mixins = 0
  for e in matrix.entries {
    if e.kind == "capability-mixin" {
      mixins = mixins + 1
      if e.name == "geo-support" || e.name == "window-expr-support" {
        assert_eq(e.extends, [])
      } else {
        assert_eq(e.extends, ["h2"])
      }
    }
  }
  assert_eq(mixins, 5)
}

///|
/// 守卫 7：es special-store out-of-DDL-scope carrier + oracle-reverse
/// reverse-helper carrier。
test "dialect matrix: es and oracle-reverse carry adjudicated non-DDL carriers" {
  let matrix = dialect_matrix_fixture()
  let by_name : Map[String, DialectMatrixEntry] = Map([])
  for e in matrix.entries {
    by_name.set(e.name, e)
  }
  let es = match by_name.get("es") {
    Some(e) => e
    None => fail("es entry missing")
  }
  assert_eq(es.kind, "special-store")
  assert_eq(es.carrier, "out-of-ddl-scope:es")
  assert_eq(es.status, DialectSupport)
  assert_eq(es.extends, ["default"])
  let rev = match by_name.get("oracle-reverse") {
    Some(e) => e
    None => fail("oracle-reverse entry missing")
  }
  assert_eq(rev.kind, "reverse-helper")
  assert_eq(rev.carrier, "reverse-helper:oracle-reverse")
  assert_eq(rev.extends, ["oracle"])
  // carrier 唯一（21 条 ↔ 21 carrier）。
  let carriers : Map[String, Unit] = Map([])
  for e in matrix.entries {
    carriers.set(e.carrier, ())
  }
  assert_eq(carriers.length(), 21)
}

///|
/// 守卫 8：词汇/不变量的负例——support 带 notRun、not-run 缺 reason、
/// 悬空 extends、重复 carrier、未知 kind 都是 parse 层 typed Err。
test "dialect matrix: vocabulary violations are typed parse errors" {
  let bad_no_reason =
    #|{"schema":"nop-compat-dialect-matrix/1","pinnedCommit":"5b0e96ca2489a6df411fd9bd87d782e1d67149e2","productionDir":"p","testDir":"t","selectorDir":"s","entries":[{"name":"db2","kind":"real-db","carrier":"c1","status":"not-run","extends":[],"capabilityBits":{},"declaredBits":{},"deadFlags":[],"sourceFile":"a.dialect.xml"},{"name":"default","kind":"default-base","carrier":"c2","status":"support","extends":[],"capabilityBits":{},"declaredBits":{},"deadFlags":[],"sourceFile":"b.dialect.xml"}]}
  match parse_dialect_matrix(bad_no_reason) {
    Err(e) => assert_eq(e.contains("'not-run' requires 'notRun'"), true)
    Ok(_) => fail("not-run without reason must be an Err")
  }
  let bad_support_reason =
    #|{"schema":"nop-compat-dialect-matrix/1","pinnedCommit":"5b0e96ca2489a6df411fd9bd87d782e1d67149e2","productionDir":"p","testDir":"t","selectorDir":"s","entries":[{"name":"default","kind":"default-base","carrier":"c2","status":"support","notRun":"host-unavailable","extends":[],"capabilityBits":{},"declaredBits":{},"deadFlags":[],"sourceFile":"b.dialect.xml"}]}
  match parse_dialect_matrix(bad_support_reason) {
    Err(e) => assert_eq(e.contains("'support' must not carry 'notRun'"), true)
    Ok(_) => fail("support with a reason must be an Err")
  }
  let bad_dangling =
    #|{"schema":"nop-compat-dialect-matrix/1","pinnedCommit":"5b0e96ca2489a6df411fd9bd87d782e1d67149e2","productionDir":"p","testDir":"t","selectorDir":"s","entries":[{"name":"default","kind":"default-base","carrier":"c2","status":"support","extends":["ghost"],"capabilityBits":{},"declaredBits":{},"deadFlags":[],"sourceFile":"b.dialect.xml"}]}
  match parse_dialect_matrix(bad_dangling) {
    Err(e) => assert_eq(e.contains("extends target 'ghost'"), true)
    Ok(_) => fail("dangling extends must be an Err")
  }
  let bad_kind =
    #|{"schema":"nop-compat-dialect-matrix/1","pinnedCommit":"5b0e96ca2489a6df411fd9bd87d782e1d67149e2","productionDir":"p","testDir":"t","selectorDir":"s","entries":[{"name":"default","kind":"mystery","carrier":"c2","status":"support","extends":[],"capabilityBits":{},"declaredBits":{},"deadFlags":[],"sourceFile":"b.dialect.xml"}]}
  match parse_dialect_matrix(bad_kind) {
    Err(e) => assert_eq(e.contains("'kind'"), true)
    Ok(_) => fail("unknown kind must be an Err")
  }
  let bad_realdb_support =
    #|{"schema":"nop-compat-dialect-matrix/1","pinnedCommit":"5b0e96ca2489a6df411fd9bd87d782e1d67149e2","productionDir":"p","testDir":"t","selectorDir":"s","entries":[{"name":"db2","kind":"real-db","carrier":"c1","status":"support","extends":[],"capabilityBits":{},"declaredBits":{},"deadFlags":[],"sourceFile":"a.dialect.xml"}]}
  match parse_dialect_matrix(bad_realdb_support) {
    Err(e) => assert_eq(e.contains("not-run(host-unavailable)"), true)
    Ok(_) => fail("real-db support row must be an Err in WI1")
  }
}

///|
/// 守卫 9：pin commit 与目录三元组钉定 + 状态词汇可读回。
test "dialect matrix: pinned dirs and status vocabulary round-trip" {
  let matrix = dialect_matrix_fixture()
  assert_eq(
    matrix.production_dir,
    "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect",
  )
  assert_eq(
    matrix.test_dir,
    "nop-persistence/nop-orm-eql/src/test/resources/_vfs/nop/dao/dialect",
  )
  assert_eq(
    matrix.selector_dir,
    "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/selector",
  )
  for e in matrix.entries {
    if e.status == DialectNotRun {
      assert_eq(e.not_run, Some("host-unavailable"))
    } else {
      assert_eq(e.not_run, None)
      assert_eq(dialect_status_to_string(e.status), "support")
    }
    if !e.source_file.has_suffix(".dialect.xml") {
      fail("sourceFile '\{e.source_file}' is not a .dialect.xml path")
    }
  }
  let mut real_db = 0
  for e in matrix.entries {
    if e.kind == "real-db" {
      real_db = real_db + 1
    }
  }
  assert_eq(real_db, 13)
}
