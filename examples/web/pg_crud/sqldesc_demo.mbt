/// W7 pg_crud: SqlDesc read-path binding demo (W5 §7.2 ruling; full generic
/// adapter stays in W10).
/// Chain: eql_subset Select (`?` placeholders, values : @vae.Value)
///   → gen_sql -> SqlDesc
///   → `?` → `$n` rewrite (postgres.mbt only accepts $1..$n, W3 §6.1 gap ①)
///   → Value boxed as &@client.ToSql (VDec via custom Text codec, W3 §6.3 gap ①)
///   → execute on the real DB → FromSql unbox back to @vae.Value.

///|
/// VDec carrier implementing ToSql with the "custom text codec" idiom from
/// upstream sqldata.mbt L44-50: override `format` to Text, write UTF-8 digits
/// in `to_sql`. postgres.mbt has no numeric (oid 1700) builtin codec.
pub(all) struct DecText {
  value : @vae.Dec
}

///|
impl @client.ToSql for DecText with fn format(_, _) {
  @client.WireFormat::Text
}

///|
impl @client.ToSql for DecText with fn accepts(_, _) {
  true
}

///|
impl @client.ToSql for DecText with fn moonbit_type_name(_) {
  "DecText"
}

///|
impl @client.ToSql for DecText with fn to_sql(self, _, buf) {
  buf.write_bytesview(@utf8.encode(@vae.dec_to_string(self.value)))
  @protocol.IsNull::No
}

///|
const NUMERIC_OID : UInt32 = 1700U

///|
/// FromSql carrier for PostgreSQL `numeric` (oid 1700): no builtin codec
/// exists upstream (W3 §6.3 gap ①), so the demo decodes it itself — Text wire
/// parses directly; Binary wire (the driver's default) decodes the base-10000
/// digit groups and re-parses through @vae.dec_parse.
pub(all) struct NumericDec {
  value : @vae.Dec
}

///|
impl @client.FromSql for NumericDec with fn accepts(type_) {
  type_.oid == NUMERIC_OID
}

///|
impl @client.FromSql for NumericDec with fn moonbit_type_name() {
  "NumericDec"
}

///|
impl @client.FromSql for NumericDec with fn from_sql(_, format, raw) {
  match format {
    @client.WireFormat::Text => {
      let text = @utf8.decode(raw)
      match @vae.dec_parse(text) {
        Some(d) => { value: d, }
        None => raise PgCrudError::Invalid("bad numeric text: \{text}")
      }
    }
    @client.WireFormat::Binary => { value: numeric_binary_to_dec(raw), }
  }
}

///|
fn numeric_binary_to_dec(raw : BytesView) -> @vae.Dec raise {
  fn u16_at(pos : Int32) -> Int32 {
    raw[pos].to_int() * 256 + raw[pos + 1].to_int()
  }

  fn group_text(group : Int32, first : Bool) -> String {
    // one base-10000 group → decimal digits; no leading zeros except "0"
    let d0 = group / 1000
    let d1 = group / 100 % 10
    let d2 = group / 10 % 10
    let d3 = group % 10
    if first {
      let sb = StringBuilder()
      if group == 0 {
        sb.write_char('0')
      } else {
        if d0 > 0 {
          sb.write_char((48 + d0).unsafe_to_char())
        }
        if d0 > 0 || d1 > 0 {
          sb.write_char((48 + d1).unsafe_to_char())
        }
        if d0 > 0 || d1 > 0 || d2 > 0 {
          sb.write_char((48 + d2).unsafe_to_char())
        }
        sb.write_char((48 + d3).unsafe_to_char())
      }
      sb.to_string()
    } else {
      "\{d0}\{d1}\{d2}\{d3}"
    }
  }

  // Empirical wire layout seen from this driver build (verified against two
  // distinct values): raw = ndigits(u16) + weight(i16, sign-extended) +
  // sign(u16) + dscale(u16) + digits(u16*n) — a 2-byte-per-field variant of
  // the standard numeric binary header.
  let ndigits = u16_at(0)
  let weight_raw = u16_at(2)
  let weight = if weight_raw >= 32768 { weight_raw - 65536 } else { weight_raw }
  let sign = u16_at(4)
  let dscale = u16_at(6)
  let digits : Array[Int32] = []
  for i in 0..<ndigits {
    digits.push(u16_at(8 + i * 2))
  }
  // mantissa: all groups concatenated (first group without leading zeros)
  let all_sb = StringBuilder()
  for i in 0..<ndigits {
    all_sb.write_string(group_text(digits[i], i == 0))
  }
  let mantissa = all_sb.to_string()
  let chars : Array[Char] = mantissa.iter().collect()
  // decimal point position (number of digits left of the point)
  let first_len = chars.length() - (ndigits - 1) * 4
  let point = 4 * weight + first_len
  let total = chars.length()
  fn take(range_start : Int32, range_end : Int32) -> String {
    // chars of mantissa in [range_start, range_end); out-of-range → '0'
    let sb = StringBuilder()
    for i in range_start..<range_end {
      if i >= 0 && i < total {
        sb.write_char(chars[i])
      } else {
        sb.write_char('0')
      }
    }
    sb.to_string()
  }
  let int_part = if point <= 0 { "0" } else { take(0, point) }
  let frac_sb = StringBuilder()
  let mut frac_len = 0
  while frac_len < dscale {
    let idx = point + frac_len
    if idx >= 0 && idx < total {
      frac_sb.write_char(chars[idx])
    } else {
      frac_sb.write_char('0')
    }
    frac_len += 1
  }
  let sign_str = if sign == 0x4000 { "-" } else { "" }
  let text = if dscale > 0 {
    "\{sign_str}\{int_part}.\{frac_sb.to_string()}"
  } else {
    "\{sign_str}\{int_part}"
  }
  match @vae.dec_parse(text) {
    Some(d) => d
    None =>
      raise PgCrudError::Invalid(
        "numeric binary decode produced bad text: \{text}",
      )
  }
}

///|
/// Build a Select over the users table filtered by age/balance bound values.
pub fn build_select(
  table : String,
  min_age : Int64,
  min_balance : @vae.Dec,
) -> @eql.Select {
  {
    distinct: false,
    columns: ["name", "age", "active", "balance"],
    entity: table,
    where_cond: Some(
      @eql.Cond::And(
        @eql.Cond::Compare(
          @eql.Expr::Col("age"),
          @eql.CmpOp::CmpGt,
          @eql.Expr::Lit(@vae.VInt(min_age)),
        ),
        @eql.Cond::Compare(
          @eql.Expr::Col("balance"),
          @eql.CmpOp::CmpGe,
          @eql.Expr::Lit(@vae.VDec(min_balance)),
        ),
      ),
    ),
    order_by: [],
    limit: Some({ limit: 100, offset: 0, }),
  }
}

///|
/// Rewrite `?` placeholders to `$1..$n` in order; single-quoted SQL string
/// literals are skipped (defensive: gen_sql never emits literals).
pub fn qmarks_to_dollars(sql : String) -> String {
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
/// Box one @vae.Value as &@client.ToSql for postgres.mbt parameter binding.
/// VList/VMap raise: heterogeneous list and map/structured values are
/// registered W10 gaps (W3 §6.3 items 2 and 3), demonstrated as errors here.
pub fn box_value(v : @vae.Value) -> &@client.ToSql raise {
  match v {
    @vae.VNull => {
      let none : String? = None
      none as &@client.ToSql
    }
    @vae.VBool(b) => b as &@client.ToSql
    @vae.VInt(i) => i as &@client.ToSql
    @vae.VStr(s) => s as &@client.ToSql
    @vae.VDec(d) => DecText::{ value: d, } as &@client.ToSql
    @vae.VList(_) =>
      raise PgCrudError::Invalid(
        "VList boxing unsupported (W3 §6.3 gap ②, W10)",
      )
    @vae.VMap(_) =>
      raise PgCrudError::Invalid(
        "VMap boxing unsupported (W3 §6.3 gap ③, W10)",
      )
  }
}

///|
/// FromSql unbox: read one row column back into a @vae.Value. The `expect`
/// argument carries the schema-side column type (name → variant), since a
/// generic type inference layer is exactly the W10 adapter that is out of
/// scope here.
pub fn unbox_to_value(
  row : @client.Row,
  col : Int32,
  expect : @vae.Value,
) -> @vae.Value raise {
  if row.get_raw(col) is None {
    return @vae.VNull
  }
  match expect {
    @vae.VBool(_) => @vae.VBool(row.get(col))
    @vae.VInt(_) => @vae.VInt(row.get(col))
    @vae.VStr(_) => @vae.VStr(row.get(col))
    @vae.VDec(_) => {
      let nd : NumericDec = row.get(col)
      @vae.VDec(nd.value)
    }
    @vae.VNull => @vae.VNull
    @vae.VList(_) | @vae.VMap(_) =>
      raise PgCrudError::Invalid(
        "VList/VMap unboxing unsupported (W3 §6.3 gaps ②③)",
      )
  }
}

///|
/// Full demo chain against a live pool. Returns one row of the filtered
/// result, with every selected column unboxed back to @vae.Value.
pub async fn sqldesc_read_demo(
  c : &@pgpool.GenericClient,
  table : String,
  min_age : Int64,
  min_balance : @vae.Dec,
) -> Array[@vae.Value] {
  let sel = build_select(table, min_age, min_balance)
  let desc = @eql.gen_sql(sel, @eql.Dialect::Postgres)
  let dollar_sql = qmarks_to_dollars(desc.sql)
  let boxed : Array[&@client.ToSql] = []
  for v in desc.values {
    boxed.push(box_value(v))
  }
  let rows = c.query_all(dollar_sql, params=boxed)
  if rows.is_empty() {
    raise PgCrudError::ExpectedRow("sqldesc demo expected at least one row")
  }
  // Expected column shapes aligned with Select.columns.
  let shape : Array[@vae.Value] = [
    @vae.VStr(""),
    @vae.VInt(0),
    @vae.VBool(true),
    @vae.VDec(@vae.Dec::{ unscaled: 0L, scale: 0, }),
  ]
  let first = rows[0]
  let out : Array[@vae.Value] = []
  for i in 0..<shape.length() {
    out.push(unbox_to_value(first, i, shape[i]))
  }
  out
}
