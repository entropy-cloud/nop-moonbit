/// W17 nop-postgres: SqlDesc → postgres 适配层（W3 §6 六缺口裁决落地，逐条见
/// docs/moonbit-guide/08-web-frameworks/10-graphql-exec.md 裁决表）。
/// ① 占位符：通用 `?`→`$n` 重写在本包【实现】（rewrite_placeholders +
///    query_sqldesc/exec_values），postgres.mbt 只认 $1..$n（W3 §1.4）。
/// ② numeric codec：DecText/NumericDec 双向 carrier【实现】（自 W7 pg_crud
///    sqldesc_demo.mbt 移植：Text codec 惯用法 + numeric Binary 解码）。
/// ⑥ 事务边界：压 with_transaction（属应用层 executor，nop-graphql-exec）。
/// 本文件 = numeric/Dec codec 面（自 graphql_exec/adapter.mbt 拆出）。

///|
const NUMERIC_OID : UInt32 = 1700U

///|
/// VDec 出口 ToSql carrier：postgres.mbt 无 numeric(oid 1700) 内建 codec
/// （W3 §6.3 缺口①），按上游 sqldata.mbt「custom text codec」惯用法实现。
pub(all) struct DecText {
  value : @value.Dec
}

///|
pub impl @client.ToSql for DecText with fn format(_, _) {
  @client.WireFormat::Text
}

///|
pub impl @client.ToSql for DecText with fn accepts(_, _) {
  true
}

///|
pub impl @client.ToSql for DecText with fn moonbit_type_name(_) {
  "DecText"
}

///|
pub impl @client.ToSql for DecText with fn to_sql(self, _, buf) {
  buf.write_bytesview(@utf8.encode(@value.dec_to_string(self.value)))
  @protocol.IsNull::No
}

///|
/// numeric(oid 1700) FromSql carrier：Text wire 直接文本解析；Binary wire
/// （driver 默认）按 base-10000 位组解码（自 W7 pg_crud 移植，实测 wire
/// 布局 ndigits(u16)+weight(i16)+sign(u16)+dscale(u16)+digits(u16*n)）。
pub(all) struct NumericDec {
  value : @value.Dec
}

///|
pub impl @client.FromSql for NumericDec with fn accepts(type_) {
  type_.oid == NUMERIC_OID
}

///|
pub impl @client.FromSql for NumericDec with fn moonbit_type_name() {
  "NumericDec"
}

///|
pub impl @client.FromSql for NumericDec with fn from_sql(_, format, raw) {
  match format {
    @client.WireFormat::Text => {
      let text = @utf8.decode(raw)
      match @value.dec_parse(text) {
        Some(d) => { value: d, }
        None => raise PgAdapterError::Invalid("bad numeric text: \{text}")
      }
    }
    @client.WireFormat::Binary => { value: numeric_binary_to_dec(raw), }
  }
}

///|
fn numeric_binary_to_dec(raw : BytesView) -> @value.Dec raise {
  fn u16_at(pos : Int32) -> Int32 {
    raw[pos].to_int() * 256 + raw[pos + 1].to_int()
  }

  fn group_text(group : Int32, first : Bool) -> String {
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
  let ndigits = u16_at(0)
  let weight_raw = u16_at(2)
  let weight = if weight_raw >= 32768 { weight_raw - 65536 } else { weight_raw }
  let sign = u16_at(4)
  let dscale = u16_at(6)
  let digits : Array[Int32] = []
  for i in 0..<ndigits {
    digits.push(u16_at(8 + i * 2))
  }
  let all_sb = StringBuilder()
  for i in 0..<ndigits {
    all_sb.write_string(group_text(digits[i], i == 0))
  }
  let mantissa = all_sb.to_string()
  let chars : Array[Char] = mantissa.iter().collect()
  let first_len = chars.length() - (ndigits - 1) * 4
  let point = 4 * weight + first_len
  let total = chars.length()
  fn take(range_start : Int32, range_end : Int32) -> String {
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
  match @value.dec_parse(text) {
    Some(d) => d
    None =>
      raise PgAdapterError::Invalid(
        "numeric binary decode produced bad text: \{text}",
      )
  }
}

///|
/// Double → scale-2 Dec（createUser balance 入参 Float 字面量经 GValue
/// VFloat 双精度到达，四舍五入收窄到 scale 2；出口侧 VDec 保定点精度）。
pub fn double_to_dec2(d : Double) -> @value.Dec {
  let scaled = d * 100.0 + (if d >= 0.0 { 0.5 } else { -0.5 })
  @value.Dec::{ unscaled: scaled.to_int64(), scale: 2, }
}
