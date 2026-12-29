/// WI6 语义投影面：EQL 查询语义族 → SQL 形（九族）。
/// 上游语义锚（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，均为实名文件）：
/// 属性导航自动 LEFT JOIN = `nop-persistence/nop-orm/src/main/java/io/nop/orm/sql/GenSqlHelper.java`；
/// 高级 JOIN / VALUES / INTERVAL / 窗口语法 = `nop-persistence/nop-orm-eql/model/antlr/{Eql,DMLStatement,BaseRule}.g4`；
/// SQL 生成核心 / NULLS FIRST-LAST 重写 = `.../eql/sql/AstToSqlGenerator.java` + `NullsOrderRewriter.java`；
/// 日期时间族 = `.../eql/ast/SqlDateTimeLiteral.java`；
/// ROWNUM/limit-offset 方言投影 = `nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/{oracle,h2,dm}.dialect.xml`
/// + `GenSqlHelper` 分页投影。测试 oracle 形 = `TestGenSqlHelper` / `TestEqlParser` / `TestGenSqlHelperNullsOrderGate`。
/// 全部离线（注入 Dialect+Capability+EntityModel 闭包，零 DB）；绑定值只走 `?` 占位符（INV-S6 沿用）。

///|
/// 三方言族：MySql（LIMIT/OFFSET + VALUES ROW 构造器）/ Postgres（OFFSET..FETCH + VALUES 派生表 + NULLS FIRST/LAST）
/// / Oracle（ROWNUM 形 + OFFSET..FETCH 12c+）。与既有 `Dialect` 两族并存，additive 零重做。
#derive(Eq, Debug)
pub(all) enum SqlDialect {
  MySqlD
  PostgresD
  OracleD
}

///|
/// 方言标识符引用：MySql 反引号 / Postgres·Oracle 双引号
pub fn SqlDialect::quote(self : SqlDialect, name : String) -> String {
  match self {
    MySqlD => "`\{name}`"
    PostgresD | OracleD => "\"\{name}\""
  }
}

///|
/// 方言 VALUES 表构造器投影形：派生表（SQL 标准）vs ROW 构造器（MySQL 8）
#derive(Eq, Debug)
pub(all) enum ValuesForm {
  DerivedTable
  RowConstructor
}

///|
/// 方言能力位（离线注入，零 DB 探测）：
/// supports_fetch = OFFSET..FETCH 族；rownum_paging = ROWNUM 分页形；
/// supports_nulls_order = 原生 NULLS FIRST/LAST（否则按 NullsOrderRewriter 语义改写为 `expr IS NULL` 前置键）
#derive(Eq, Debug)
pub(all) struct Capability {
  supports_fetch : Bool
  rownum_paging : Bool
  supports_nulls_order : Bool
  values_form : ValuesForm
}

///|
/// 各方言默认能力位
pub fn Capability::of(d : SqlDialect) -> Capability {
  match d {
    MySqlD =>
      Capability::{
        supports_fetch: false,
        rownum_paging: false,
        supports_nulls_order: false,
        values_form: RowConstructor,
      }
    PostgresD =>
      Capability::{
        supports_fetch: true,
        rownum_paging: false,
        supports_nulls_order: true,
        values_form: DerivedTable,
      }
    OracleD =>
      Capability::{
        supports_fetch: true,
        rownum_paging: true,
        supports_nulls_order: true,
        values_form: DerivedTable,
      }
  }
}

///|
/// 实体模型闭包（离线注入）：实体→表名；（父别名, 关系属性）→ 自动 JOIN 规格（None = 未知关系，fail-closed）
pub(all) struct EntityModel {
  table_of : (String) -> String
  join_of : (String, String) -> JoinSpec?
}

///|
/// 导航自动 JOIN 规格：LEFT JOIN `table alias` ON `alias.child_col` = `parent.parent_col`
/// （GenSqlHelper 属性导航投影形）
#derive(Eq, Debug)
pub(all) struct JoinSpec {
  table : String
  as_name : String
  parent_col : String
  child_col : String
}

///|
/// NULL 排序取向（NullsOrderRewriter 面）
#derive(Eq, Debug)
pub(all) enum NullsOrder {
  NullsFirst
  NullsLast
}

///|
/// JOIN 类型（Eql.g4/DMLStatement.g4 JOIN 产生式族：INNER/LEFT/RIGHT/FULL/CROSS/LATERAL）
#derive(Eq, Debug)
pub(all) enum JoinKind {
  JInner
  JLeft
  JRight
  JFull
  JCross
  JLeftLateral
  JCrossLateral
}

///|
/// JOIN 右侧源：表 / 子查询 / VALUES 表
#derive(Eq, Debug)
pub(all) enum JoinSource {
  JTable(String, String)
  JSub(SemSelect, String)
  JValues(ValuesTable)
}

///|
/// 显式 JOIN 节点（CROSS/LATERAL 无 ON）
#derive(Eq, Debug)
pub(all) struct JoinNode {
  kind : JoinKind
  source : JoinSource
  on : SemExpr?
}

///|
/// FROM (VALUES ...) 表：别名 + 列名清单 + 行值（值全部走绑定通道）
#derive(Eq, Debug)
pub(all) struct ValuesTable {
  as_name : String
  columns : Array[String]
  rows : Array[Array[@vae.Value]]
}

///|
/// FROM 源：实体 / VALUES 表 / 派生表子查询
#derive(Eq, Debug)
pub(all) enum SemFrom {
  FEntity(String, String)
  FValues(ValuesTable)
  FSub(SemSelect, String)
}

///|
/// 语义表达式（查询语义族九类全部落此闭面）：
/// Path=属性导航路径；Over=窗口/分析函数；Exists/InSub/CmpSub=子查询三形；
/// Interval=INTERVAL 字面量；Current/Extract=日期时间族；Star=COUNT(*) 等元参；RowNum=Oracle ROWNUM
#derive(Eq, Debug)
pub(all) enum SemExpr {
  SPath(Array[String])
  SLit(@vae.Value)
  SStar
  SRowNum
  SFunc(String, Array[SemExpr])
  SOver(String, Array[SemExpr], Array[SemExpr], Array[SemOrder])
  SExists(SemSelect)
  SInSub(SemExpr, SemSelect)
  SCmpSub(SemExpr, CmpOp, SemSelect)
  SInterval(@vae.Value, String)
  SCurrent(String)
  SExtract(String, SemExpr)
  SAnd(SemExpr, SemExpr)
  SOr(SemExpr, SemExpr)
  SNot(SemExpr)
  SCmp(SemExpr, CmpOp, SemExpr)
  SIsNull(SemExpr)
  SIsNotNull(SemExpr)
  SLike(SemExpr, SemExpr)
}

///|
/// 排序项：表达式 + 方向 + NULLS 取向（None = 未指定）
#derive(Eq, Debug)
pub(all) struct SemOrder {
  expr : SemExpr
  desc : Bool
  nulls : NullsOrder?
}

///|
/// SELECT 项：表达式 + 可选别名
#derive(Eq, Debug)
pub(all) struct SemItem {
  expr : SemExpr
  as_name : String?
}

///|
/// 语义 SELECT（既有 `Select` 子集零触碰，additive 并行面）
#derive(Eq, Debug)
pub(all) struct SemSelect {
  distinct : Bool
  columns : Array[SemItem]
  from : SemFrom
  joins : Array[JoinNode]
  where_cond : SemExpr?
  group_by : Array[SemExpr]
  order_by : Array[SemOrder]
  limit : Limit?
}

///|
/// 生成上下文：方言/能力/模型闭包注入 + 共享绑定值与错误收集（fail-closed）
priv struct Ctx {
  d : SqlDialect
  cap : Capability
  model : EntityModel
  values : Array[@vae.Value]
  errs : Array[String]
}

///|
/// 生成失败类型：导航关系未知等 fail-closed 面
#derive(Eq, Debug)
pub(all) struct SemGenError {
  message : String
}

///|
fn quote(c : Ctx, name : String) -> String {
  SqlDialect::quote(c.d, name)
}

///|
fn emit_nav(
  c : Ctx,
  nav : Array[String],
  keys : Array[String],
  parent : String,
  rel : String,
) -> Unit {
  let key = "\{parent}.\{rel}"
  if keys.contains(key) {
    return
  }
  keys.push(key)
  match (c.model.join_of)(parent, rel) {
    Some(js) =>
      nav.push(
        "LEFT JOIN \{quote(c, js.table)} \{quote(c, js.as_name)} ON \{quote(c, js.as_name)}.\{quote(c, js.child_col)} = \{quote(c, parent)}.\{quote(c, js.parent_col)}",
      )
    None =>
      c.errs.push("未知导航关系 '\{parent}.\{rel}'（fail-closed）")
  }
}

///|
/// 表达式投影（导航路径在此收集自动 LEFT JOIN）
fn emit_sem_expr(
  c : Ctx,
  e : SemExpr,
  sb : StringBuilder,
  nav : Array[String],
  keys : Array[String],
) -> Unit {
  match e {
    SPath(segs) => {
      // 列引用投影：末段为列名，倒数第二段为其别名（根别名或最后一级 JOIN 别名）——
      // GenSqlHelper 导航形 `alias.column`；单段为裸列
      if segs.length() == 1 {
        sb.write_string(quote(c, segs[0]))
      } else {
        sb.write_string(quote(c, segs[segs.length() - 2]))
        sb.write_string(".")
        sb.write_string(quote(c, segs[segs.length() - 1]))
      }
      // 仅中间段（不含末段列名）按（父别名, 关系）展开 JOIN
      let nav_depth = segs.length() - 1
      let mut i = 1
      while i < nav_depth {
        emit_nav(c, nav, keys, segs[i - 1], segs[i])
        i = i + 1
      }
    }
    SLit(v) => {
      c.values.push(v)
      sb.write_string("?")
    }
    SStar => sb.write_string("*")
    SRowNum => sb.write_string("ROWNUM")
    SFunc(name, args) => {
      sb.write_string(name)
      sb.write_string("(")
      for i, a in args {
        if i > 0 {
          sb.write_string(", ")
        }
        emit_sem_expr(c, a, sb, nav, keys)
      }
      sb.write_string(")")
    }
    SOver(name, args, partition, order) => {
      sb.write_string(name)
      sb.write_string("(")
      for i, a in args {
        if i > 0 {
          sb.write_string(", ")
        }
        emit_sem_expr(c, a, sb, nav, keys)
      }
      sb.write_string(") OVER (")
      if partition.length() > 0 {
        sb.write_string("PARTITION BY ")
        for i, p in partition {
          if i > 0 {
            sb.write_string(", ")
          }
          emit_sem_expr(c, p, sb, nav, keys)
        }
      }
      if order.length() > 0 {
        if partition.length() > 0 {
          sb.write_string(" ")
        }
        sb.write_string("ORDER BY ")
        emit_order_list(c, order, sb, nav, keys)
      }
      sb.write_string(")")
    }
    SExists(sub) => {
      sb.write_string("EXISTS (")
      sb.write_string(emit_select(c, sub, false))
      sb.write_string(")")
    }
    SInSub(lhs, sub) => {
      emit_sem_expr(c, lhs, sb, nav, keys)
      sb.write_string(" IN (")
      sb.write_string(emit_select(c, sub, false))
      sb.write_string(")")
    }
    SCmpSub(lhs, op, sub) => {
      emit_sem_expr(c, lhs, sb, nav, keys)
      sb.write_string(" ")
      sb.write_string(cmp_op_text(op))
      sb.write_string(" (")
      sb.write_string(emit_select(c, sub, false))
      sb.write_string(")")
    }
    SInterval(v, unit) => {
      sb.write_string("INTERVAL ? ")
      sb.write_string(unit)
      c.values.push(v)
    }
    SCurrent(name) => sb.write_string(name)
    SExtract(unit, e) => {
      sb.write_string("EXTRACT(\{unit} FROM ")
      emit_sem_expr(c, e, sb, nav, keys)
      sb.write_string(")")
    }
    SAnd(l, r) => {
      emit_sem_expr(c, l, sb, nav, keys)
      sb.write_string(" AND ")
      emit_sem_expr(c, r, sb, nav, keys)
    }
    SOr(l, r) => {
      sb.write_string("(")
      emit_sem_expr(c, l, sb, nav, keys)
      sb.write_string(" OR ")
      emit_sem_expr(c, r, sb, nav, keys)
      sb.write_string(")")
    }
    SNot(e) => {
      sb.write_string("NOT (")
      emit_sem_expr(c, e, sb, nav, keys)
      sb.write_string(")")
    }
    SCmp(l, op, r) => {
      emit_sem_expr(c, l, sb, nav, keys)
      sb.write_string(" ")
      sb.write_string(cmp_op_text(op))
      sb.write_string(" ")
      emit_sem_expr(c, r, sb, nav, keys)
    }
    SIsNull(e) => {
      emit_sem_expr(c, e, sb, nav, keys)
      sb.write_string(" IS NULL")
    }
    SIsNotNull(e) => {
      emit_sem_expr(c, e, sb, nav, keys)
      sb.write_string(" IS NOT NULL")
    }
    SLike(l, r) => {
      emit_sem_expr(c, l, sb, nav, keys)
      sb.write_string(" LIKE ")
      emit_sem_expr(c, r, sb, nav, keys)
    }
  }
}

///|
/// 排序清单投影：NULLS 取向两族——原生 `NULLS FIRST/LAST`（Postgres/Oracle），
/// 或 NullsOrderRewriter 改写形：前置 `expr IS NULL` 键（MySql 无原生支持时）
fn emit_order_list(
  c : Ctx,
  orders : Array[SemOrder],
  sb : StringBuilder,
  nav : Array[String],
  keys : Array[String],
) -> Unit {
  for i, o in orders {
    if i > 0 {
      sb.write_string(", ")
    }
    // 模拟键前置（仅当无原生 NULLS 支持且显式指定取向，NullsOrderRewriter 改写语义）
    let mut emulate : NullsOrder? = None
    match o.nulls {
      Some(n) => if c.cap.supports_nulls_order == false { emulate = Some(n) }
      None => ()
    }
    match emulate {
      Some(n) => {
        // `expr IS NOT NULL` 改写键：NullsLast → DESC（非 NULL 先行，NULL 殿后），NullsFirst → ASC
        let esb = StringBuilder()
        emit_sem_expr(c, SIsNotNull(o.expr), esb, nav, keys)
        sb.write_string(esb.to_string())
        sb.write_string(
          match n {
            NullsLast => " DESC"
            NullsFirst => " ASC"
          },
        )
        sb.write_string(", ")
      }
      None => ()
    }
    emit_sem_expr(c, o.expr, sb, nav, keys)
    sb.write_string(if o.desc { " DESC" } else { " ASC" })
    match o.nulls {
      Some(n) =>
        if c.cap.supports_nulls_order {
          sb.write_string(
            match n {
              NullsFirst => " NULLS FIRST"
              NullsLast => " NULLS LAST"
            },
          )
        }
      None => ()
    }
  }
}

///|
fn emit_order(
  c : Ctx,
  orders : Array[SemOrder],
  sb : StringBuilder,
  nav : Array[String],
  keys : Array[String],
) -> Unit {
  sb.write_string(" ORDER BY ")
  emit_order_list(c, orders, sb, nav, keys)
}

///|
fn emit_values_table(c : Ctx, vt : ValuesTable, sb : StringBuilder) -> Unit {
  sb.write_string("(VALUES ")
  for i, row in vt.rows {
    if i > 0 {
      sb.write_string(", ")
    }
    if c.cap.values_form is RowConstructor {
      sb.write_string("ROW(")
    } else {
      sb.write_string("(")
    }
    for j, v in row {
      if j > 0 {
        sb.write_string(", ")
      }
      c.values.push(v)
      sb.write_string("?")
    }
    sb.write_string(")")
  }
  sb.write_string(") ")
  sb.write_string(quote(c, vt.as_name))
  sb.write_string("(")
  for i, col in vt.columns {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(quote(c, col))
  }
  sb.write_string(")")
}

///|
fn join_kind_text(k : JoinKind) -> String {
  match k {
    JInner => "INNER JOIN"
    JLeft => "LEFT JOIN"
    JRight => "RIGHT JOIN"
    JFull => "FULL JOIN"
    JCross => "CROSS JOIN"
    JLeftLateral => "LEFT JOIN LATERAL"
    JCrossLateral => "CROSS JOIN LATERAL"
  }
}

///|
fn emit_join_source(c : Ctx, s : JoinSource, sb : StringBuilder) -> Unit {
  match s {
    JTable(name, al) => {
      sb.write_string(quote(c, name))
      if al != "" {
        sb.write_string(" ")
        sb.write_string(quote(c, al))
      }
    }
    JSub(sel, al) => {
      sb.write_string("(")
      sb.write_string(emit_select(c, sel, false))
      sb.write_string(") ")
      sb.write_string(quote(c, al))
    }
    JValues(vt) => emit_values_table(c, vt, sb)
  }
}

///|
/// SELECT 投影。top=true 时方允许 ROWNUM 分页包装（子查询不包装，upstream 分页只作用最外层）
fn emit_select(c : Ctx, q : SemSelect, top : Bool) -> String {
  let sb = StringBuilder()
  let nav : Array[String] = []
  let keys : Array[String] = []
  sb.write_string("SELECT ")
  if q.distinct {
    sb.write_string("DISTINCT ")
  }
  for i, item in q.columns {
    if i > 0 {
      sb.write_string(", ")
    }
    emit_sem_expr(c, item.expr, sb, nav, keys)
    match item.as_name {
      Some(a) => {
        sb.write_string(" AS ")
        sb.write_string(quote(c, a))
      }
      None => ()
    }
  }
  sb.write_string(" FROM ")
  match q.from {
    FEntity(entity, al) => {
      sb.write_string(quote(c, (c.model.table_of)(entity)))
      if al != "" {
        sb.write_string(" ")
        sb.write_string(quote(c, al))
      }
    }
    FValues(vt) => emit_values_table(c, vt, sb)
    FSub(sel, al) => {
      sb.write_string("(")
      sb.write_string(emit_select(c, sel, false))
      sb.write_string(") ")
      sb.write_string(quote(c, al))
    }
  }
  // 导航自动 LEFT JOIN（列/条件投影时收集，GenSqlHelper 语义：追加于 FROM 之后）
  for j in nav {
    sb.write_string(" ")
    sb.write_string(j)
  }
  // 显式 JOIN 族
  for j in q.joins {
    sb.write_string(" ")
    sb.write_string(join_kind_text(j.kind))
    sb.write_string(" ")
    emit_join_source(c, j.source, sb)
    match j.on {
      Some(on) => {
        sb.write_string(" ON ")
        emit_sem_expr(c, on, sb, nav, keys)
      }
      None => ()
    }
  }
  // WHERE（Oracle ROWNUM 单层分页注入点）
  match q.where_cond {
    Some(w) => {
      sb.write_string(" WHERE ")
      emit_sem_expr(c, w, sb, nav, keys)
    }
    None => ()
  }
  let mut rownum_limit : Limit? = None
  match q.limit {
    Some(l) =>
      if top && c.cap.rownum_paging && l.offset == 0 {
        rownum_limit = Some(l)
      }
    None => ()
  }
  match rownum_limit {
    Some(l) => {
      match q.where_cond {
        Some(_) => sb.write_string(" AND ROWNUM <= ?")
        None => sb.write_string(" WHERE ROWNUM <= ?")
      }
      c.values.push(@vae.VInt(l.limit.to_int64()))
    }
    None => ()
  }
  if q.group_by.length() > 0 {
    sb.write_string(" GROUP BY ")
    for i, g in q.group_by {
      if i > 0 {
        sb.write_string(", ")
      }
      emit_sem_expr(c, g, sb, nav, keys)
    }
  }
  if q.order_by.length() > 0 {
    emit_order(c, q.order_by, sb, nav, keys)
  }
  // 分尾缀三族：Oracle ROWNUM（互斥地覆盖尾缀）/ OFFSET..FETCH / LIMIT..OFFSET
  let mut rownum_matched = false
  match rownum_limit {
    Some(_) => rownum_matched = true
    None => ()
  }
  let mut wrap_limit : Limit? = None
  match q.limit {
    Some(l) =>
      if top && c.cap.rownum_paging && l.offset > 0 {
        wrap_limit = Some(l)
      }
    None => ()
  }
  match wrap_limit {
    Some(l) => {
      // Oracle 形三层包装（GenSqlHelper oracle 分页投影）：
      // SELECT * FROM (SELECT t_.*, ROWNUM AS _rn FROM (inner) t_ WHERE ROWNUM <= ?) WHERE _rn > ?
      let inner = sb.to_string()
      let osb = StringBuilder()
      osb.write_string(
        "SELECT * FROM (SELECT t_.*, ROWNUM AS _rn FROM (\{inner}) t_ WHERE ROWNUM <= ?) WHERE _rn > ?",
      )
      c.values.push(@vae.VInt((l.offset + l.limit).to_int64()))
      c.values.push(@vae.VInt(l.offset.to_int64()))
      return osb.to_string()
    }
    None => ()
  }
  if rownum_matched == false {
    match q.limit {
      Some(l) =>
        if c.cap.supports_fetch {
          if l.offset > 0 {
            sb.write_string(" OFFSET ")
            sb.write_string(l.offset.to_string())
            sb.write_string(" ROWS")
          }
          sb.write_string(" FETCH FIRST ")
          sb.write_string(l.limit.to_string())
          sb.write_string(" ROWS ONLY")
        } else {
          sb.write_string(" LIMIT ")
          sb.write_string(l.limit.to_string())
          if l.offset > 0 {
            sb.write_string(" OFFSET ")
            sb.write_string(l.offset.to_string())
          }
        }
      None => ()
    }
  }
  sb.to_string()
}

///|
/// 语义投影入口：EQL 语义 AST → SQL 形（绑定值只走 `?`，INV-S6 沿用）。
/// 导航关系未知等情形 fail-closed（Err，不产出半截 SQL 静默通过）。
pub fn gen_sem_sql(
  q : SemSelect,
  d : SqlDialect,
  cap : Capability,
  model : EntityModel,
) -> Result[SqlDesc, SemGenError] {
  let c = Ctx::{ d, cap, model, values: [], errs: [], }
  let sql = emit_select(c, q, true)
  if c.errs.length() > 0 {
    Err(SemGenError::{ message: c.errs[0], })
  } else {
    Ok(SqlDesc::{ sql, values: c.values, })
  }
}

///|
/// NULL 三值逻辑（3VL）面：TRUE/FALSE/UNKNOWN 三态与 NOT/AND/OR 真值表
/// （SQL-92 三值谓词语义；`x = NULL` 等比较谓词求 UNKNOWN，AND/OR/NOT 按 3VL 传播）
#derive(Eq, Debug)
pub(all) enum Triage {
  TTrue
  TFalse
  TUnknown
}

///|
pub fn triage_not(t : Triage) -> Triage {
  match t {
    TTrue => TFalse
    TFalse => TTrue
    TUnknown => TUnknown
  }
}

///|
pub fn triage_and(a : Triage, b : Triage) -> Triage {
  match a {
    TFalse => TFalse
    TTrue =>
      match b {
        TFalse => TFalse
        TTrue => TTrue
        TUnknown => TUnknown
      }
    TUnknown =>
      match b {
        TFalse => TFalse
        _ => TUnknown
      }
  }
}

///|
pub fn triage_or(a : Triage, b : Triage) -> Triage {
  match a {
    TTrue => TTrue
    TFalse =>
      match b {
        TFalse => TFalse
        TTrue => TTrue
        TUnknown => TUnknown
      }
    TUnknown =>
      match b {
        TTrue => TTrue
        _ => TUnknown
      }
  }
}
