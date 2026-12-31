/// nop-dbtool/contract：WI6（db-schema）三层 ORM 全量 schema/DDL 证据链
/// 证据形（162 个内置 orm 族 × 方言；计划
/// docs/plans/nop-db-schema-compat/2026-12-31-aa00-wi6-orm-full-schema-ddl-plan.md；
/// slicing §3.1 三层骨架）。数据向量 = GENERATED 单载体
/// `orm_ddl_vectors.mbt`（OQ2 闭裁：--emit-mbt 形自固定 pin inventory
/// 再生，禁手写转写）；本文件只做证据投影与计数冻结，零 I/O、零引擎冒充。
/// 上游锚（pin `cc59fa9a` checkout READ-ONLY，祖先关系执行前复跑在案）：
/// - oracle 代码路径：`nop-persistence/nop-orm/src/test/java/io/nop/orm/ddl/
///   TestDdlSqlCreator.java`——`DdlSqlCreator.forDialect().createTables(topo,
///   dropFirst)`；上游无 per-ORM 静态 expected-DDL 存档，oracle = 代码路径。
/// - 实名锚：`nop-dao/src/main/resources/_vfs/nop/dao/dialect/` 逐方言实名
///   `.dialect.xml` 字节 sha256（OQ3 闭裁：声明面投影 + 每方言实名逐位锚
///   足够；全量逐位文本对照归 parity WI7 live carrier）。
/// - 闭包守卫口径：`nop-compat/tools/check-orm-closure.mjs` 冻结常量
///   162/82/80/278/64/98（EXPECTED_ORM_COUNT/SRC/BUILD/EDGE_DICT/
///   EDGE_EXTENDS/EDGE_ITEMS；只读消费，守卫本体不在本包）。
///
/// INV-OD1（层 1 对象集闭合）：162 orm 族清单项全枚举（无抽样）× 13
///   real-db 注册方言声明列 = 2106 闭合格逐格显式登记；8 个非 DDL 注册
///   对象行（default-base/special-store/reverse-helper/capability-mixin×4）
///   显式注记，不入闭合列；计数冻结，任一漂移 fail-closed。
/// INV-OD2（闭包口径对账）：check-orm-closure 冻结常量 162/82/80/278/64/98
///   逐位一致对账面；实跑对账由守卫键 `orm-closure`（exit 0）承载，本面
///   携带同值冻结常量 + 偏差响亮 DbToolError（零静默降级）。
/// INV-OD3（层 2 语义投影）：规范化 schema 语义 11 维投影
///   （table/column/type-mapping/length-precision/default/inheritance-order/
///   delta/constraint/index/autoincrement/naming）以 WI2
///   `nop-orm-model/ddl` 交付面为基线（`DdlDialect` faces 逐方言）——
///   每方言 ≥1 实体全维投影 + 每方言实名逐位锚（GENERATED 向量）；
///   词表外方言 fail-closed 响亮。
/// INV-OD4（层 3 顺序/幂等位矩阵）：12 矩阵方言行（WI5 行清单）× 2 维
///   （ddl-order/ddl-idempotency）= 24 格逐格显式登记；非 H2 22 格
///   `not-run(host-unavailable)`（词面同源 wire `MATRIX_NOT_RUN`，
///   byte-identity 断言面）；H2 2 格 = 离线形纯逻辑链投影（零驱动 I/O，
///   不冒充引擎；真实可观察执行 = parity WI7 live CI 载体）。执行缺失
///   宿主逐格登记，无静默省略；越界方言响亮 EUnsupportedOp。
/// INV-OD5（N×162 不抽样）：162 清单项全枚举面（层 1 数据向量）+ 层 3
///   顺序/幂等维不抽样声明（topo 顺序投影 = DdlSqlCreator 代码路径声明
///   面，不逐 ORM 逐位文本比对——OQ3 边界）。

///|
/// INV-OD2：check-orm-closure 冻结常量同值冻结面（偏差 fail-closed）。
pub const ORM_CLOSURE_EXPECTED_ITEM_COUNT : Int32 = 162

///|
pub const ORM_CLOSURE_EXPECTED_SRC_COUNT : Int32 = 82

///|
pub const ORM_CLOSURE_EXPECTED_BUILD_COUNT : Int32 = 80

///|
pub const ORM_CLOSURE_EXPECTED_EDGE_DICT : Int32 = 278

///|
pub const ORM_CLOSURE_EXPECTED_EDGE_EXTENDS : Int32 = 64

///|
pub const ORM_CLOSURE_EXPECTED_EDGE_ITEMS : Int32 = 98

///|
/// INV-OD1：层 1 计数冻结（162 项 × 13 real-db = 2106 格；8 非 DDL 行）。
pub const ORM_CLOSURE_REAL_DB_COUNT : Int32 = 13

///|
pub const ORM_CLOSURE_CELL_COUNT : Int32 = 2106

///|
pub const ORM_NON_DDL_REGISTRY_ROW_COUNT : Int32 = 8

///|
/// INV-OD3：规范化 schema 语义投影 11 维清单。
pub fn orm_projection_dims() -> Array[String] {
  [
    "table", "column", "type-mapping", "length-precision", "default", "inheritance-order",
    "delta", "constraint", "index", "autoincrement", "naming",
  ]
}

///|
/// INV-OD4：层 3 矩阵维清单（DDL 顺序 + 幂等位）。
pub fn ddl_chain_dims() -> Array[String] {
  ["ddl-order", "ddl-idempotency"]
}

///|
/// WI2 ddl face 错误谱系归一助手（OrmModelError → DbToolError
/// EUnsupportedOp 形——本包证据面统一 DbToolError fail-closed 边界）。
fn remdl_ddl(
  f : () -> @ddl.DdlDialect raise @mdl.OrmModelError,
) -> @ddl.DdlDialect raise @meta.DbToolError {
  f() catch {
    _ =>
      raise @meta.DbToolError::EUnsupportedOp(
        "orm-ddl-face: dialect face loud rejection (WI2 closed vocabulary)",
      )
  }
}

///|
fn remdl_model(
  f : () -> @mdl.OrmModel raise @mdl.OrmModelError,
) -> @mdl.OrmModel raise @meta.DbToolError {
  f() catch {
    _ =>
      raise @meta.DbToolError::EUnsupportedOp(
        "orm-ddl-face: dialect face loud rejection (WI2 closed vocabulary)",
      )
  }
}

///|
fn remdl_stmts(
  f : () -> Array[String] raise @mdl.OrmModelError,
) -> Array[String] raise @meta.DbToolError {
  f() catch {
    _ =>
      raise @meta.DbToolError::EUnsupportedOp(
        "orm-ddl-face: dialect face loud rejection (WI2 closed vocabulary)",
      )
  }
}

///|
fn remdl_str(
  f : () -> String raise @mdl.OrmModelError,
) -> String raise @meta.DbToolError {
  f() catch {
    _ =>
      raise @meta.DbToolError::EUnsupportedOp(
        "orm-ddl-face: dialect face loud rejection (WI2 closed vocabulary)",
      )
  }
}

///|
/// real-db 方言名清单（层 1/层 2 单一来源 = GENERATED 实名锚向量的方言
/// 名位；13 real-db，WI2 21 词表 real-db 子集）。
pub fn orm_real_db_dialects() -> Array[String] {
  let names : Array[String] = []
  for row in dialect_realname_anchors() {
    names.push(left_of_pipe(row))
  }
  names
}

///|
/// 162 清单项计数（INV-OD1；漂移 = 响亮）。
pub fn orm_closure_item_count() -> Int32 raise @meta.DbToolError {
  let n = orm_closure_items().length()
  if n != ORM_CLOSURE_EXPECTED_ITEM_COUNT {
    raise @meta.DbToolError::EUnsupportedOp(
      "orm-closure-reconciliation: item count \{n} != \{ORM_CLOSURE_EXPECTED_ITEM_COUNT}",
    )
  }
  n
}

///|
/// 162×13 闭合格计数（INV-OD1；漂移 = 响亮）。
pub fn orm_closure_cell_count() -> Int32 raise @meta.DbToolError {
  let n = orm_closure_cells().length()
  if n != ORM_CLOSURE_CELL_COUNT {
    raise @meta.DbToolError::EUnsupportedOp(
      "orm-closure-reconciliation: cell count \{n} != \{ORM_CLOSURE_CELL_COUNT}",
    )
  }
  n
}

///|
/// INV-OD2：闭包口径对账（actual 六元组 vs 冻结常量逐位一致；任一偏差
/// 响亮 DbToolError——check-orm-closure 口径同值面，实跑由守卫键承载）。
pub fn orm_closure_reconciliation(
  actual_items : Int32,
  actual_src : Int32,
  actual_build : Int32,
  actual_edge_dict : Int32,
  actual_edge_extends : Int32,
  actual_edge_items : Int32,
) -> Unit raise @meta.DbToolError {
  let pairs : Array[(Int32, Int32, String)] = [
    (actual_items, ORM_CLOSURE_EXPECTED_ITEM_COUNT, "item"),
    (actual_src, ORM_CLOSURE_EXPECTED_SRC_COUNT, "src"),
    (actual_build, ORM_CLOSURE_EXPECTED_BUILD_COUNT, "build"),
    (actual_edge_dict, ORM_CLOSURE_EXPECTED_EDGE_DICT, "edge-dict"),
    (actual_edge_extends, ORM_CLOSURE_EXPECTED_EDGE_EXTENDS, "edge-extends"),
    (actual_edge_items, ORM_CLOSURE_EXPECTED_EDGE_ITEMS, "edge-items"),
  ]
  for pair in pairs {
    if pair.0 != pair.1 {
      raise @meta.DbToolError::EUnsupportedOp(
        "orm-closure-reconciliation: \{pair.2} \{pair.0} != \{pair.1}",
      )
    }
  }
}

///|
/// 非 DDL 注册对象行注记（INV-OD1：es/oracle-reverse/5 mixin 等 8 行显式
/// 注记；未知名响亮）。
pub fn orm_non_ddl_registry_row(
  name : String,
) -> String raise @meta.DbToolError {
  for row in orm_non_ddl_registry_rows() {
    if left_of_pipe(row) == name {
      return "object-row=\{row} annotation=non-ddl(no object-set closure column)"
    }
  }
  raise @meta.DbToolError::EUnsupportedOp(
    "orm-non-ddl-registry: unknown registry name: \{name}",
  )
}

///|
/// 逐方言实名逐位锚（INV-OD3：GENERATED 向量查找；词表外或非 real-db
/// 响亮 EUnsupportedOp）。
pub fn dialect_realname_anchor(
  dialect : String,
) -> String raise @meta.DbToolError {
  for row in dialect_realname_anchors() {
    if left_of_pipe(row) == dialect {
      return row
    }
  }
  raise @meta.DbToolError::EUnsupportedOp(
    "orm-ddl-anchor: no real-name anchor for dialect: \{dialect}",
  )
}

///|
/// 投影夹具：两实体容器（Dept 父表 + User 子表 ToOne 关联；User 携带
/// 类型/长度精度/默认值/唯一键/索引/整数单 PK 全维点位——WI2 ddl 夹具
/// 同形扩展）。
fn orm_projection_fixture() -> @mdl.OrmModel raise @mdl.OrmModelError {
  let model = @mdl.OrmModel::new()
  let dept = @mdl.OrmEntityModel::new("Dept", "sys_dept")
  let dept_id = @mdl.OrmColumnModel::new("id", "BIGINT")
  dept_id.primary = true
  dept_id.mandatory = true
  dept.add_column(dept_id)
  model.add_entity(dept)
  let user = @mdl.OrmEntityModel::new("User", "sys_user")
  let id = @mdl.OrmColumnModel::new("id", "BIGINT")
  id.primary = true
  id.mandatory = true
  user.add_column(id)
  let name_col = @mdl.OrmColumnModel::new("name", "VARCHAR")
  name_col.precision = Some(50)
  user.add_column(name_col)
  let amount = @mdl.OrmColumnModel::new("amount", "DECIMAL")
  amount.precision = Some(12)
  amount.scale = Some(2)
  user.add_column(amount)
  let status = @mdl.OrmColumnModel::new("status", "VARCHAR")
  status.precision = Some(1)
  user.add_column({ ..status, default_value: Some(@vae.VStr("A")), })
  // 注：UUID/DATETIME 类型点位不入建表夹具列集（WI2 db2 等 default-base
  // 最小投影响亮扩展位）——type-mapping 维逐点位独立探测（响亮位如实登记）。
  let created = @mdl.OrmColumnModel::new("created_at", "DATETIME")
  user.add_column(created)
  user.add_unique_key({
    name: "uk_user_id",
    columns: ["id"],
    constraint: "uk_user_id",
    comment: "",
    display_name: "",
    tag_set: [],
  })
  user.add_index({
    name: "idx_user_name",
    columns: [{ name: "name", desc: true, }],
    unique: false,
    index_type: "",
    comment: "",
    display_name: "",
  })
  user.add_relation(
    ToOne({
      name: "dept",
      ref_entity_name: "Dept",
      ref_prop_name: "dept_id",
      join: Some({
        left_prop: "dept_id",
        left_value: "",
        right_prop: "id",
        right_value: "",
      }),
      embedded: false,
      cascade_delete: false,
      auto_cascade_delete: false,
      queryable: true,
      max_batch_load_size: None,
      comment: "",
      display_name: "",
      tag_set: [],
      not_gen_code: false,
      one_to_one: false,
      constraint: "fk_user_dept",
    }),
  )
  model.add_entity(user)
  model
}

///|
/// Delta 展开（INV-OD3 delta 维）：before/after 两模型 diff_models +
/// apply_diff_dialect 逐方言发射（WI2 diff 封闭操作面）。
fn orm_delta_projection(dialect : String) -> String raise @meta.DbToolError {
  remdl_str(fn() raise @mdl.OrmModelError {
    let d = @ddl.ddl_dialect(dialect)
    let before = @mdl.OrmModel::new()
    let t1 = @mdl.OrmEntityModel::new("T", "t_t")
    let c1 = @mdl.OrmColumnModel::new("id", "BIGINT")
    c1.primary = true
    c1.mandatory = true
    t1.add_column(c1)
    before.add_entity(t1)
    let after = @mdl.OrmModel::new()
    let t2 = @mdl.OrmEntityModel::new("T", "t_t")
    let c2 = @mdl.OrmColumnModel::new("id", "BIGINT")
    c2.primary = true
    c2.mandatory = true
    t2.add_column(c2)
    t2.add_column(@mdl.OrmColumnModel::new("extra", "VARCHAR"))
    after.add_entity(t2)
    let ops = @ddl.diff_models(before, after)
    let emitted = @ddl.apply_diff_dialect(ops, d)
    "\{ops.length()} ops -> \{emitted.length()} stmts"
  })
}

///|
/// INV-OD3：逐方言规范化 schema 语义投影（11 维逐维证据行；词表外方言
/// 响亮；每方言 ≥1 实体全维投影；声明面投影零 I/O——全量逐位文本对照
/// 归 parity WI7 live carrier，OQ3 边界）。
pub fn orm_schema_projection(
  dialect : String,
) -> Array[String] raise @meta.DbToolError {
  if !array_contains(orm_real_db_dialects(), dialect) {
    raise @meta.DbToolError::EUnsupportedOp(
      "orm-schema-projection: out-of-scope dialect: \{dialect}",
    )
  }
  let _ = dialect_realname_anchor(dialect)
  let model = remdl_model(orm_projection_fixture)
  let user = model.find_entity("User").unwrap()
  // 词表外 = WI2 响亮（双闸）
  let d = remdl_ddl(fn() raise @mdl.OrmModelError { @ddl.ddl_dialect(dialect) })
  let stmts = remdl_stmts(fn() raise @mdl.OrmModelError {
    @ddl.create_table_dialect(model, user, d)
  })
  let mut all = ""
  for s in stmts {
    all = all + " " + s
  }
  let create = stmts[0]
  let ident = remdl_str(fn() raise @mdl.OrmModelError {
    d.identity_column_def(user.find_column("id").unwrap())
  }) catch {
    _ => "identity-unsupported(loud)"
  }
  let type_points : Array[String] = []
  for t in ["UUID", "DATETIME", "BLOB"] {
    let native = remdl_str(fn() raise @mdl.OrmModelError {
      let col = @mdl.OrmColumnModel::new("p", t)
      d.native_type(col)
    }) catch {
      _ => "loud"
    }
    type_points.push("\{t}=\{native}")
  }
  [
    "table=create-present=\{create.contains("CREATE TABLE ")} quoted=\{d.quote_ident(user.table_name)} evidence=declaration-projection",
    "column=stmts \{stmts.length()} over \{user.columns.length()} columns evidence=declaration-projection",
    "type-mapping=\{type_points.join(";")} evidence=declaration-projection",
    "length-precision=VARCHAR(50)/DECIMAL(12,2)=\{all.contains("50") && all.contains("12") && all.contains("2")} evidence=declaration-projection",
    "default=status default 'A' projected=\{create.contains("A")} evidence=declaration-projection",
    "inheritance-order=create_tables_dialect declaration-topo Dept->User (\{model.entities.length()} entities; upstream code-path DdlSqlCreator.forDialect().createTables(topo, dropFirst)) evidence=declaration-projection",
    "delta=\{orm_delta_projection(dialect)} evidence=declaration-projection",
    "constraint=pk-unique-fk=\{all.contains("PRIMARY KEY") && all.contains("UNIQUE") && all.contains("FOREIGN KEY")} evidence=declaration-projection",
    "index=\{all.contains("CREATE INDEX")} evidence=declaration-projection",
    "autoincrement=\{ident} evidence=declaration-projection",
    "naming=quote_ident(name)=\{d.quote_ident("name")} evidence=declaration-projection",
  ]
}

///|
/// INV-OD4：层 3 单格状态（12 矩阵方言行 × ddl-order/ddl-idempotency）；
/// 词面同源 wire `MATRIX_NOT_RUN`/`MATRIX_RUN_H2`（byte-identity 断言面
/// ——WI3 INV-MH3/WI5 matrix 同一常量，零转写副本）；越界方言响亮。
pub fn ddl_chain_cell_status(
  dialect : String,
  dim : String,
) -> String raise @meta.DbToolError {
  if !array_contains(matrix_dialects(), dialect) {
    raise @meta.DbToolError::EUnsupportedOp(
      "orm-ddl-chain: out-of-scope dialect: \{dialect}",
    )
  }
  if !array_contains(ddl_chain_dims(), dim) {
    raise @meta.DbToolError::EUnsupportedOp(
      "orm-ddl-chain: unknown dimension: \{dim}",
    )
  }
  if dialect == "h2" {
    MATRIX_RUN_H2
  } else {
    MATRIX_NOT_RUN
  }
}

///|
/// INV-OD4：24 格显式登记枚举（逐格 `dialect/dim=status`；无静默省略）。
pub fn ddl_chain_cells() -> Array[String] raise @meta.DbToolError {
  let rows : Array[String] = []
  for dialect in matrix_dialects() {
    for dim in ddl_chain_dims() {
      rows.push("\{dialect}/\{dim}=\{ddl_chain_cell_status(dialect, dim)}")
    }
  }
  rows
}

///|
/// INV-OD4：not-run 格计数（22 = 11 非 H2 方言 × 2 维）。
pub fn ddl_chain_not_run_count() -> Int32 raise @meta.DbToolError {
  let mut n = 0
  for dialect in matrix_dialects() {
    if dialect == "h2" {
      continue
    }
    for dim in ddl_chain_dims() {
      if ddl_chain_cell_status(dialect, dim) == MATRIX_NOT_RUN {
        n = n + 1
      }
    }
  }
  n
}

///|
/// INV-OD4：H2 离线形纯逻辑链投影（零驱动 I/O、不冒充引擎）：幂等删表
/// 位 + 声明序建表族 + WI5 `h2_offline_evidence_chain` 延展行；真实可
/// 观察执行 = parity WI7 live CI 载体。
pub fn h2_ddl_chain_projection() -> Array[String] raise @meta.DbToolError {
  let d = remdl_ddl(fn() raise @mdl.OrmModelError { @ddl.ddl_dialect("h2") })
  let model = remdl_model(orm_projection_fixture)
  let stmts = remdl_stmts(fn() raise @mdl.OrmModelError {
    @ddl.create_tables_dialect(model, d)
  })
  let drop_dept = remdl_str(fn() raise @mdl.OrmModelError {
    @ddl.drop_table_if_exists("sys_dept", d)
  })
  let drop_user = remdl_str(fn() raise @mdl.OrmModelError {
    @ddl.drop_table_if_exists("sys_user", d)
  })
  [
    "chain=h2-ddl-offline(pure-logic; zero-driver-io; live=parity-WI7)",
    "idempotency=\{drop_dept};\{drop_user}",
    "order=create_tables_dialect declaration-topo \{stmts.length()} stmts (\{model.entities.length()} entities)",
    "extension=\{h2_offline_evidence_chain("1.4.200").join(" | ")}",
  ]
}

///|
/// 行首段助手（GENERATED 行 `name|rest` 形；零正则依赖）。
fn left_of_pipe(row : String) -> String {
  match row.split("|").next() {
    Some(prefix) => prefix.to_owned()
    None => row
  }
}
