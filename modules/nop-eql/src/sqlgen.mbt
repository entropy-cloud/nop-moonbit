/// WI27 原型：AST → SqlDesc 生成器 + 方言分派（W-1 / W-2）。
/// 全参数化：绑定值只进 values 数组，SQL 文本仅含 `?` 占位符（INV-S6）。

///|
/// 方言：两族分页（LIMIT/OFFSET 与 OFFSET..FETCH）+ 标识符引用差异
#derive(Eq, Debug)
pub(all) enum Dialect {
  MySql
  Postgres
}

///|
/// 标识符引用差异：MySql 反引号 / Postgres 双引号
pub fn Dialect::quote_ident(self : Dialect, name : String) -> String {
  match self {
    MySql => "`\{name}`"
    Postgres => "\"\{name}\""
  }
}

///|
fn cmp_op_text(op : CmpOp) -> String {
  match op {
    CmpEq => "="
    CmpNe => "<>"
    CmpLt => "<"
    CmpLe => "<="
    CmpGt => ">"
    CmpGe => ">="
  }
}

///|
/// 字面量 → 占位符 + 绑定值（值永不进文本）
fn emit_value(values : Array[@vae.Value], v : @vae.Value) -> Unit {
  values.push(v)
}

///|
fn emit_expr(
  sb : StringBuilder,
  values : Array[@vae.Value],
  d : Dialect,
  e : Expr,
) -> Unit {
  match e {
    Expr::Col(name) => sb.write_string(Dialect::quote_ident(d, name))
    Expr::Lit(v) => {
      emit_value(values, v)
      sb.write_string("?")
    }
  }
}

///|
fn emit_cond(
  sb : StringBuilder,
  values : Array[@vae.Value],
  d : Dialect,
  c : Cond,
) -> Unit {
  match c {
    Cond::Compare(lhs, op, rhs) => {
      emit_expr(sb, values, d, lhs)
      sb.write_string(" ")
      sb.write_string(cmp_op_text(op))
      sb.write_string(" ")
      emit_expr(sb, values, d, rhs)
    }
    Cond::And(l, r) => {
      emit_cond(sb, values, d, l)
      sb.write_string(" AND ")
      emit_cond(sb, values, d, r)
    }
    Cond::Or(l, r) => {
      sb.write_string("(")
      emit_cond(sb, values, d, l)
      sb.write_string(" OR ")
      emit_cond(sb, values, d, r)
      sb.write_string(")")
    }
    Cond::In(e, items) => {
      emit_expr(sb, values, d, e)
      sb.write_string(" IN (")
      for i, v in items {
        if i > 0 {
          sb.write_string(", ")
        }
        emit_value(values, v)
        sb.write_string("?")
      }
      sb.write_string(")")
    }
    Cond::IsNull(e) => {
      emit_expr(sb, values, d, e)
      sb.write_string(" IS NULL")
    }
    Cond::IsNotNull(e) => {
      emit_expr(sb, values, d, e)
      sb.write_string(" IS NOT NULL")
    }
    Cond::Like(e, pattern) => {
      emit_expr(sb, values, d, e)
      sb.write_string(" LIKE ")
      emit_expr(sb, values, d, pattern)
    }
  }
}

///|
/// W-2：分页两族——MySql `LIMIT n OFFSET m`；Postgres `OFFSET m ROWS FETCH FIRST n ROWS ONLY`
fn emit_pagination(sb : StringBuilder, d : Dialect, l : Limit) -> Unit {
  match d {
    MySql => {
      sb.write_string(" LIMIT ")
      sb.write_string(l.limit.to_string())
      if l.offset > 0 {
        sb.write_string(" OFFSET ")
        sb.write_string(l.offset.to_string())
      }
    }
    Postgres => {
      if l.offset > 0 {
        sb.write_string(" OFFSET ")
        sb.write_string(l.offset.to_string())
        sb.write_string(" ROWS")
      }
      sb.write_string(" FETCH FIRST ")
      sb.write_string(l.limit.to_string())
      sb.write_string(" ROWS ONLY")
    }
  }
}

///|
/// 生成 SqlDesc：同一 AST 经同一方言生成结果确定（W-3 往返确定性的前提）
pub fn gen_sql(sel : Select, d : Dialect) -> SqlDesc {
  let sb = StringBuilder()
  let values : Array[@vae.Value] = []
  sb.write_string("SELECT ")
  if sel.distinct {
    sb.write_string("DISTINCT ")
  }
  for i, c in sel.columns {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(Dialect::quote_ident(d, c))
  }
  sb.write_string(" FROM ")
  sb.write_string(Dialect::quote_ident(d, sel.entity))
  match sel.where_cond {
    Some(c) => {
      sb.write_string(" WHERE ")
      emit_cond(sb, values, d, c)
    }
    None => ()
  }
  if sel.order_by.length() > 0 {
    sb.write_string(" ORDER BY ")
    for i, o in sel.order_by {
      if i > 0 {
        sb.write_string(", ")
      }
      sb.write_string(Dialect::quote_ident(d, o.col))
      if o.desc {
        sb.write_string(" DESC")
      } else {
        sb.write_string(" ASC")
      }
    }
  }
  match sel.limit {
    Some(l) => emit_pagination(sb, d, l)
    None => ()
  }
  SqlDesc::{ sql: sb.to_string(), values, }
}
