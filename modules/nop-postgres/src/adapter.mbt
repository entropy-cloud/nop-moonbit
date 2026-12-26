/// W17 nop-postgres: Value 装箱/解箱 + SqlDesc 执行链（自 graphql_exec/
/// adapter.mbt 提升；pg_crud/sqldesc_demo.mbt 的同名 box_value 去重取一份，
/// unbox_to_value 取舍见下）。

///|
/// VNull/VBool/VInt/VStr/VDec 逐个装箱为 &ToSql（W7 box_value 同款）；
/// VList/VMap 装箱显式不支持（缺口②③裁决，见 10 文档裁决表）。
pub fn box_value(v : @value.Value) -> &@client.ToSql raise {
  match v {
    @value.VNull => {
      let none : String? = None
      none as &@client.ToSql
    }
    @value.VBool(b) => b as &@client.ToSql
    @value.VInt(i) => i as &@client.ToSql
    @value.VStr(s) => s as &@client.ToSql
    @value.VDec(d) => DecText::{ value: d, } as &@client.ToSql
    @value.VList(_) =>
      raise PgAdapterError::Invalid(
        "VList boxing unsupported (W3 §6.3 gap ②, W10 裁决)",
      )
    @value.VMap(_) =>
      raise PgAdapterError::Invalid(
        "VMap boxing unsupported (W3 §6.3 gap ③, W10 裁决)",
      )
  }
}

///|
pub fn box_args(values : Array[@value.Value]) -> Array[&@client.ToSql] raise {
  let boxed : Array[&@client.ToSql] = []
  for v in values {
    boxed.push(box_value(v))
  }
  boxed
}

///|
/// 通用 `?`→`$n` 重写（缺口①实现）：单引号 SQL 字符串字面量内跳过
/// （防御性；SqlDesc gen_sql 恒产出 `?` 占位符、值永不进文本 INV-S6）。
/// 取代 pg_crud/sqldesc_demo.mbt 演示层的 qmarks_to_dollars（同名功能，
/// §2 清单未列，不进发布面）。
pub fn rewrite_placeholders(sql : String) -> String {
  let sb = StringBuilder()
  let mut n = 0
  let mut in_string = false
  for _, ch in sql {
    if ch == '\'' {
      in_string = !in_string
    }
    if ch == '?' && !in_string {
      n += 1
      sb.write_string("$\{n}")
    } else {
      sb.write_char(ch)
    }
  }
  sb.to_string()
}

///|
/// SqlDesc 读路径通用适配：Select → gen_sql(Postgres) → `?`→`$n` → Value 装箱
/// → 真库查询 → 按 shape（每列期望变体）解箱回 @value.Value（缺口①全链）。
pub async fn query_sqldesc(
  c : &@pgpool.GenericClient,
  sel : @eql.Select,
  shape : Array[@value.Value],
) -> Array[Array[@value.Value]] {
  let desc = @eql.gen_sql(sel, @eql.Dialect::Postgres)
  let rows = c.query_all(
    rewrite_placeholders(desc.sql),
    params=box_args(desc.values),
  )
  let out : Array[Array[@value.Value]] = []
  for row in rows {
    out.push(unbox_row(row, shape))
  }
  out
}

///|
/// 按 shape 解箱一行：列 i 的期望变体只取构造子形状（VInt→Int64 等）；
/// NULL → VNull；VList/VMap 形状不支持（缺口②③同上）。
/// 取舍注记：pg_crud/sqldesc_demo.mbt 的 unbox_to_value（单列解箱）不进
/// 发布面——它与 unbox_row 同语义（NULL→VNull、变体形状分发、VList/VMap
/// 拒绝），单列场景由 unbox_row(row, [expect]) 的长度 1 shape 覆盖；两份
/// Row 入口只保留一份（§2 清单列 unbox_row）。
pub fn unbox_row(
  row : @client.Row,
  shape : Array[@value.Value],
) -> Array[@value.Value] raise {
  let out : Array[@value.Value] = []
  let mut col : Int32 = 0
  for expect in shape {
    if row.get_raw(col) is None {
      out.push(@value.VNull)
      col = col + 1
      continue
    }
    match expect {
      @value.VBool(_) => out.push(@value.VBool(row.get(col)))
      @value.VInt(_) => out.push(@value.VInt(row.get(col)))
      @value.VStr(_) => out.push(@value.VStr(row.get(col)))
      @value.VDec(_) => {
        let nd : NumericDec = row.get(col)
        out.push(@value.VDec(nd.value))
      }
      @value.VNull => out.push(@value.VNull)
      @value.VList(_) | @value.VMap(_) =>
        raise PgAdapterError::Invalid(
          "VList/VMap unboxing unsupported (W3 §6.3 gaps ②③)",
        )
    }
    col = col + 1
  }
  out
}

///|
/// 参数化写路径（INSERT/UPDATE/DELETE 超出 eql_subset Select 子集，W4 §4.2
/// 边界：走原生 SQL 文本 + Value 绑定，值永不进文本）。
pub async fn exec_values(
  c : &@pgpool.GenericClient,
  sql : String,
  values : Array[@value.Value],
) -> UInt64 {
  // 写路径同样过通用 `?`→`$n` 适配（postgres.mbt 只认 $1..$n）
  c.execute(rewrite_placeholders(sql), params=box_args(values))
}
