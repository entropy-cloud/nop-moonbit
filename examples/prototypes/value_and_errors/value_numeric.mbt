/// WI26 原型：Value enum + Dec 定点 + 提升表 + 双轨 equals + JSON repr 边界（WI8 方案 §5 落地）。

///|
/// 十进制定点表示：unscaled * 10^-scale（对应 Java BigDecimal 的 unscaledValue + scale）
#derive(Eq, Debug)
pub(all) struct Dec {
  unscaled : Int64
  scale : Int
}

///|
let digit_chars : String = "0123456789"

///|
fn pow10(n : Int) -> Int64 {
  let mut r : Int64 = 1
  for _i in 0..<n {
    r = r * 10
  }
  r
}

///|
/// 解析无小数点/指数的纯整数字符串（可带负号）→ Int64
fn int64_from_digits(s : String) -> Int64? {
  let neg = match s.get_char(0) {
    Some('-') => true
    _ => false
  }
  let start = if neg { 1 } else { 0 }
  let mut v : Int64 = 0
  for i in start..<s.length() {
    match s.get_char(i) {
      Some(c) if c >= '0' && c <= '9' =>
        v = v * 10 + (c.to_int() - 48).to_int64()
      _ => return None
    }
  }
  Some(if neg { -v } else { v })
}

///|
/// 解析十进制字符串（可选负号、可选小数部分；不支持指数形式）→ Dec
pub fn dec_parse(s : String) -> Dec? {
  let mut dot = false
  let mut scale = 0
  let mut digits = ""
  let len = s.length()
  for i in 0..<len {
    match s.get_char(i) {
      Some('.') =>
        if dot {
          return None
        } else {
          dot = true
        }
      Some('-') =>
        if i != 0 {
          return None
        } else {
          digits = digits + "-"
        }
      Some(c) if c >= '0' && c <= '9' => {
        digits = digits + c.to_string()
        if dot {
          scale = scale + 1
        }
      }
      _ => return None
    }
  }
  match int64_from_digits(digits) {
    Some(u) => Some(Dec::{ unscaled: u, scale })
    None => None
  }
}

///|
/// 定点 → 字符串（保留 scale，等价 BigDecimal.toPlainString 的舍入语义面）
pub fn dec_to_string(d : Dec) -> String {
  let neg = d.unscaled < 0L
  let mag = if neg { -d.unscaled } else { d.unscaled }
  let sb = StringBuilder()
  if neg {
    sb.write_char('-')
  }
  if d.scale == 0 {
    sb.write_string(mag.to_string())
  } else {
    let base = pow10(d.scale)
    let int_part = mag / base
    let mut rem = mag % base
    sb.write_string(int_part.to_string())
    sb.write_char('.')
    for j in 0..<d.scale {
      let k = d.scale - j
      let p = pow10(k - 1)
      let digit = (rem / p) % 10
      match digit_chars.get_char(digit.to_int()) {
        Some(c) => sb.write_char(c)
        None => sb.write_char('?')
      }
      rem = rem - digit * p
    }
  }
  sb.to_string()
}

///|
/// 两定点对齐到同一 scale 后的 unscaled 对（不改变数值）
fn dec_aligned(a : Dec, b : Dec) -> (Int64, Int64) {
  if a.scale == b.scale {
    (a.unscaled, b.unscaled)
  } else if a.scale < b.scale {
    (a.unscaled * pow10(b.scale - a.scale), b.unscaled)
  } else {
    (a.unscaled, b.unscaled * pow10(a.scale - b.scale))
  }
}

///|
/// 数值比较：compareTo 语义（scale 不敏感）
pub fn dec_compare(a : Dec, b : Dec) -> Int {
  let (ua, ub) = dec_aligned(a, b)
  if ua < ub {
    -1
  } else if ua > ub {
    1
  } else {
    0
  }
}

///|
/// 加法：scale 取两者较大值
pub fn dec_add(a : Dec, b : Dec) -> Dec {
  let (ua, ub) = dec_aligned(a, b)
  let scale = if a.scale > b.scale { a.scale } else { b.scale }
  Dec::{ unscaled: ua + ub, scale }
}

///|
/// 减法：scale 取两者较大值
pub fn dec_sub(a : Dec, b : Dec) -> Dec {
  let (ua, ub) = dec_aligned(a, b)
  let scale = if a.scale > b.scale { a.scale } else { b.scale }
  Dec::{ unscaled: ua - ub, scale }
}

///|
/// 乘法：scale 为两者之和（BigDecimal.multiply 语义）
pub fn dec_mul(a : Dec, b : Dec) -> Dec {
  Dec::{ unscaled: a.unscaled * b.unscaled, scale: a.scale + b.scale }
}

///|
/// 十的幂舍入：按绝对值 HALF_UP（等价 Java RoundingMode.HALF_UP，away from zero）
fn div_half_up(num : Int64, den : Int64) -> Int64 {
  let neg = (num < 0L) != (den < 0L)
  let n = if num < 0L { -num } else { num }
  let d = if den < 0L { -den } else { den }
  let q = n / d
  let r = n % d
  let q2 = if r * 2L >= d { q + 1L } else { q }
  if neg {
    -q2
  } else {
    q2
  }
}

///|
/// 十的幂舍入：按绝对值 HALF_EVEN（等价 Java RoundingMode.HALF_EVEN，银行家舍入：
/// 恰好一半时向相邻偶数取齐）
fn div_half_even(num : Int64, den : Int64) -> Int64 {
  let neg = (num < 0L) != (den < 0L)
  let n = if num < 0L { -num } else { num }
  let d = if den < 0L { -den } else { den }
  let q = n / d
  let r = n % d
  let twice = r * 2L
  let q2 = if twice > d {
    q + 1L
  } else if twice < d {
    q
  } else if q % 2L == 0L {
    q
  } else {
    q + 1L
  }
  if neg {
    -q2
  } else {
    q2
  }
}

///|
/// 除法：结果舍入到目标 scale，HALF_UP（等价 BigDecimal.divide(bd, scale, RoundingMode.HALF_UP)）
pub fn dec_div(a : Dec, b : Dec, scale~ : Int) -> Dec {
  // a/b = a.unscaled * 10^b.scale / (b.unscaled * 10^a.scale)，再放大 10^scale
  let num = a.unscaled * pow10(b.scale) * pow10(scale)
  let den = b.unscaled * pow10(a.scale)
  Dec::{ unscaled: div_half_up(num, den), scale }
}

///|
/// 除法：结果舍入到目标 scale，HALF_EVEN（等价 divide(bd, scale, RoundingMode.HALF_EVEN)）
pub fn dec_div_half_even(a : Dec, b : Dec, scale~ : Int) -> Dec {
  let num = a.unscaled * pow10(b.scale) * pow10(scale)
  let den = b.unscaled * pow10(a.scale)
  Dec::{ unscaled: div_half_even(num, den), scale }
}

///|
/// 统一动态值：Java Object 万能值的 MoonBit 对应物
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int64)
  VDec(Dec)
  VStr(String)
  VList(Array[Value])
  VMap(Map[String, Value])
}

///|
/// 数值类别（MathHelper.getNumericType 的最小投影：INT/LONG 与 BIGDEC 两档）
#derive(Eq, Debug)
pub(all) enum NumKind {
  KInt
  KDec
}

///|
/// 单值数值类别；非数值返回 None
pub fn num_kind(v : Value) -> NumKind? {
  match v {
    VInt(_) => Some(KInt)
    VDec(_) => Some(KDec)
    _ => None
  }
}

///|
/// 二元提升表（对应 MathHelper.getNumericType(t1, t2) 的最小化）：
/// Int+Int → Int；任何一侧是 Dec → Dec；任一侧非数值 → None。
pub fn promote(a : Value, b : Value) -> NumKind? {
  match (num_kind(a), num_kind(b)) {
    (Some(KInt), Some(KInt)) => Some(KInt)
    (Some(_), Some(_)) => Some(KDec)
    _ => None
  }
}

///|
/// Value → Dec（VInt 提升 scale=0；非数值 None）
pub fn to_dec(v : Value) -> Dec? {
  match v {
    VInt(i) => Some(Dec::{ unscaled: i, scale: 0 })
    VDec(d) => Some(d)
    _ => None
  }
}

///|
/// 数值加法（提升后运算；任一侧非数值 → None，对应 Java 侧返回 NaN 的逃逸口）
pub fn value_add(a : Value, b : Value) -> Value? {
  match promote(a, b) {
    Some(KInt) =>
      match (a, b) {
        (VInt(x), VInt(y)) => Some(VInt(x + y))
        _ => None
      }
    Some(KDec) =>
      match (to_dec(a), to_dec(b)) {
        (Some(x), Some(y)) => Some(VDec(dec_add(x, y)))
        _ => None
      }
    None => None
  }
}

///|
/// 数值比较：数值按提升后 compareTo；字符串按字典序；不可比 → None
pub fn value_compare(a : Value, b : Value) -> Int? {
  match (a, b) {
    (VStr(x), VStr(y)) => Some(if x < y { -1 } else if x > y { 1 } else { 0 })
    _ =>
      match promote(a, b) {
        Some(KInt) =>
          match (a, b) {
            (VInt(x), VInt(y)) => Some(if x < y { -1 } else if x > y { 1 } else { 0 })
            _ => None
          }
        Some(KDec) =>
          match (to_dec(a), to_dec(b)) {
            (Some(x), Some(y)) => Some(dec_compare(x, y))
            _ => None
          }
        None => None
      }
  }
}

///|
/// 数值感知相等（对应 MathHelper.eq 的语义面：走 compareTo，scale 不敏感）。
/// 注意与 derive 的结构化 Eq（VDec 逐字段比，scale 敏感）区分——这正是
/// Java BigDecimal.equals 含 scale 陷阱的显式建模。
pub fn value_eq(a : Value, b : Value) -> Bool {
  match (a, b) {
    (VNull, VNull) => true
    (VBool(x), VBool(y)) => x == y
    (VStr(x), VStr(y)) => x == y
    (VInt(x), VInt(y)) => x == y
    _ =>
      match (to_dec(a), to_dec(b)) {
        (Some(x), Some(y)) => dec_compare(x, y) == 0
        _ => false
      }
  }
}

///|
/// Value → Json（序列化边界）：
/// - VInt 以 repr 输出精确整数文本（不受 2^53 double 精度损失影响）
/// - VDec 以 repr 输出精确定点文本（scale 保留）
pub fn Value::to_json(self : Value) -> Json {
  match self {
    VNull => Json::null()
    VBool(b) => Json::boolean(b)
    VInt(i) => Json::number(i.to_double(), repr=i.to_string())
    VDec(d) => Json::number(dec_to_double(d), repr=dec_to_string(d))
    VStr(s) => Json::string(s)
    VList(xs) => {
      let out : Array[Json] = []
      for x in xs {
        out.push(x.to_json())
      }
      Json::array(out)
    }
    VMap(m) => {
      let out : Map[String, Json] = Map([])
      for k, v in m {
        out[k] = v.to_json()
      }
      Json::object(out)
    }
  }
}

///|
fn dec_to_double(d : Dec) -> Double {
  (d.unscaled.to_double()) / (pow10(d.scale).to_double())
}

///|
/// 纯数字文本（可能含小数点/指数）→ Value
fn number_from_text(s : String, d : Double) -> Value {
  let has_frac = {
    let mut found = false
    for i in 0..<s.length() {
      match s.get_char(i) {
        Some('.') | Some('e') | Some('E') => found = true
        _ => ()
      }
    }
    found
  }
  if has_frac {
    match dec_parse(s) {
      Some(dec) => VDec(dec)
      None => VDec(Dec::{ unscaled: (d * 1000000.0).to_int64(), scale: 6 })
    }
  } else {
    match int64_from_digits(s) {
      Some(i) => VInt(i)
      None => VInt(d.to_int64())
    }
  }
}

///|
/// Json → Value（反序列化边界）：数值按 repr 文本精确解析（preserve_number_repr）
pub fn value_from_json(j : Json) -> Value {
  match j {
    Json::Null => VNull
    Json::True => VBool(true)
    Json::False => VBool(false)
    Json::Number(d, repr~) =>
      match repr {
        Some(s) => number_from_text(s, d)
        None => number_from_text(Json::number(d).stringify(), d)
      }
    Json::String(s) => VStr(s)
    Json::Array(xs) => {
      let out : Array[Value] = []
      for x in xs {
        out.push(value_from_json(x))
      }
      VList(out)
    }
    Json::Object(m) => {
      let out : Map[String, Value] = Map([])
      for k, v in m {
        out[k] = value_from_json(v)
      }
      VMap(out)
    }
  }
}

///|
/// JSON 文本 → Value → JSON 文本 完整往返
pub fn json_round_trip(text : String) -> String raise Error {
  value_from_json(@json.parse(text, preserve_number_repr=true)).to_json().stringify()
}

///|
test "dec 定点解析与字符串往返（100 组含负数/多位小数/前导零）" {
  // 40 组两位小数：0.00, 0.01, ..., 3.09
  for i in 0..<40 {
    let s = "\{i / 10}.\{i % 10}\{i % 10}"
    let d = dec_parse(s).unwrap()
    assert_eq(dec_to_string(d), s)
    assert_eq(d.scale, 2)
  }
  // 30 组负数一位小数：-0.1 ... -3.0（-0.0 规范化为 0.0，不入负数组）
  for i in 1..<31 {
    let s = "-\{i / 10}.\{i % 10}"
    let d = dec_parse(s).unwrap()
    assert_eq(dec_to_string(d), s)
    assert_eq(d.scale, 1)
  }
  // 30 组前导零三位小数：0.000...0.009、0.010...0.029
  for i in 0..<30 {
    let s = if i < 10 { "0.00\{i}" } else { "0.0\{i}" }
    let d = dec_parse(s).unwrap()
    assert_eq(dec_to_string(d), s)
    assert_eq(d.scale, 3)
  }
  assert_eq(dec_to_string(dec_parse("123.45").unwrap()), "123.45")
  assert_eq(dec_to_string(dec_parse("-0.5").unwrap()), "-0.5")
  assert_eq(dec_to_string(Dec::{ unscaled: 1500, scale: 2 }), "15.00")
}

///|
test "定点四则运算与对齐" {
  let a = dec_parse("1.50").unwrap()
  let b = dec_parse("2.25").unwrap()
  assert_eq(dec_to_string(dec_add(a, b)), "3.75")
  assert_eq(dec_to_string(dec_sub(b, a)), "0.75")
  assert_eq(dec_to_string(dec_mul(a, b)), "3.3750")
  // scale 不同的对齐加法
  let c = dec_parse("1").unwrap()
  assert_eq(dec_to_string(dec_add(a, c)), "2.50")
  assert_eq(dec_compare(dec_parse("1.0").unwrap(), dec_parse("1.00").unwrap()), 0)
}

///|
test "除法 HALF_UP 舍入（含负数 away-from-zero）" {
  let ten = dec_parse("10").unwrap()
  let three = dec_parse("3").unwrap()
  assert_eq(dec_to_string(dec_div(ten, three, scale=4)), "3.3333")
  let one = dec_parse("1").unwrap()
  let eight = dec_parse("8").unwrap()
  assert_eq(dec_to_string(dec_div(one, eight, scale=2)), "0.13")
  let neg_one = dec_parse("-1").unwrap()
  assert_eq(dec_to_string(dec_div(neg_one, eight, scale=2)), "-0.13")
}

///|
test "HALF_EVEN 银行家舍入差分 vs HALF_UP" {
  let one = dec_parse("1").unwrap()
  let eight = dec_parse("8").unwrap()
  // 0.125：HALF_UP → 0.13（away from zero），HALF_EVEN → 0.12（向偶数 2 取齐）
  assert_eq(dec_to_string(dec_div(one, eight, scale=2)), "0.13")
  assert_eq(dec_to_string(dec_div_half_even(one, eight, scale=2)), "0.12")
  // 2.5 → scale 0：HALF_UP → 3，HALF_EVEN → 2
  let five = dec_parse("5").unwrap()
  let two = dec_parse("2").unwrap()
  assert_eq(dec_to_string(dec_div(five, two, scale=0)), "3")
  assert_eq(dec_to_string(dec_div_half_even(five, two, scale=0)), "2")
  // 4.5 → scale 0：HALF_UP → 5，HALF_EVEN → 4
  let nine = dec_parse("9").unwrap()
  assert_eq(dec_to_string(dec_div(nine, two, scale=0)), "5")
  assert_eq(dec_to_string(dec_div_half_even(nine, two, scale=0)), "4")
  // 负数对称：-0.125 → HALF_UP -0.13 / HALF_EVEN -0.12（对称 away/to from zero）
  let neg_one = dec_parse("-1").unwrap()
  assert_eq(dec_to_string(dec_div(neg_one, eight, scale=2)), "-0.13")
  assert_eq(dec_to_string(dec_div_half_even(neg_one, eight, scale=2)), "-0.12")
  // 非半点两者一致：0.124 → 均为 0.12；0.126 → 均为 0.13
  let one_two_four = dec_parse("0.124").unwrap()
  let one = dec_parse("1").unwrap()
  assert_eq(dec_to_string(dec_div(one_two_four, one, scale=2)), "0.12")
  assert_eq(dec_to_string(dec_div_half_even(one_two_four, one, scale=2)), "0.12")
  let one_two_six = dec_parse("0.126").unwrap()
  assert_eq(dec_to_string(dec_div(one_two_six, one, scale=2)), "0.13")
  assert_eq(dec_to_string(dec_div_half_even(one_two_six, one, scale=2)), "0.13")
}

///|
test "提升表 9×9 全格差分" {
  // 9 个代表性值覆盖全部 7 个 Value 变体（int/dec 各取两档）
  let grid : Array[Value] = [
    VNull,
    VBool(true),
    VInt(2L),
    VInt(7L),
    VDec(dec_parse("1.5").unwrap()),
    VDec(dec_parse("0.5").unwrap()),
    VStr("x"),
    VList([]),
    VMap(Map([])),
  ]
  for i in 0..<grid.length() {
    for j in 0..<grid.length() {
      let expected = match (num_kind(grid[i]), num_kind(grid[j])) {
        (Some(KInt), Some(KInt)) => Some(KInt)
        (Some(_), Some(_)) => Some(KDec)
        _ => None
      }
      assert_eq(promote(grid[i], grid[j]), expected)
    }
  }
  // 关键格点显式断言（对应 Java MathHelper.getNumericType 差分表）
  assert_eq(promote(VInt(2L), VInt(3L)), Some(KInt))
  assert_eq(promote(VInt(2L), VDec(dec_parse("0.5").unwrap())), Some(KDec))
  assert_eq(promote(VDec(dec_parse("0.5").unwrap()), VInt(2L)), Some(KDec))
  assert_eq(promote(VNull, VInt(2L)), None)
  assert_eq(promote(VBool(true), VDec(dec_parse("0.5").unwrap())), None)
  assert_eq(promote(VList([]), VList([])), None)
  // 提升后运算
  assert_eq(value_add(VInt(2L), VInt(3L)), Some(VInt(5L)))
  assert_eq(
    value_add(VInt(2L), VDec(dec_parse("0.5").unwrap())),
    Some(VDec(dec_parse("2.5").unwrap())),
  )
}

///|
test "非数值逃逸口断言" {
  assert_eq(promote(VStr("x"), VInt(1L)), None)
  assert_eq(promote(VNull, VNull), None)
  assert_eq(promote(VBool(true), VStr("1")), None)
  assert_eq(value_add(VStr("x"), VInt(1L)), None)
  assert_eq(value_add(VNull, VInt(1L)), None)
  assert_eq(value_compare(VBool(true), VInt(1L)), None)
  assert_eq(to_dec(VStr("1.0")), None)
  assert_eq(to_dec(VNull), None)
  // 逃逸口为显式 None，而非静默 NaN
  assert_eq(value_eq(VStr("1"), VInt(1L)), false)
}

///|
test "equals-with-scale 陷阱显式测试" {
  let a : Value = VDec(dec_parse("1.0").unwrap())
  let b : Value = VDec(dec_parse("1.00").unwrap())
  // 结构化 Eq（= Java BigDecimal.equals）：scale 参与，判定不等
  assert_false(a == b)
  // 数值感知相等（= MathHelper.eq 走 compareTo）：scale 不敏感
  assert_true(value_eq(a, b))
  assert_true(value_eq(VInt(1L), a))
  assert_false(value_eq(VStr("1"), a))
}

///|
test "JSON 往返：值 → JSON 文本 → 值 恒等" {
  let m : Map[String, Value] = Map([])
  m["price"] = VDec(dec_parse("100.50").unwrap())
  m["qty"] = VInt(3L)
  let v : Value = VMap(m)
  let text = v.to_json().stringify()
  assert_eq(text, "{\"price\":100.50,\"qty\":3}")
  assert_eq(json_round_trip(text), text)
  assert_eq(value_from_json(@json.parse(text, preserve_number_repr=true)), v)
  // 列表与混合值
  let lst : Value = VList([VNull, VBool(true), VStr("x"), VInt(42L)])
  assert_eq(json_round_trip(lst.to_json().stringify()), "[null,true,\"x\",42]")
}

///|
test "scale 保留输出与长整型精确输出（2^53+1 repr）" {
  // repr 保证 JSON 数字文本不走 double 精度
  let big : Value = VInt(9007199254740993L) // 2^53 + 1
  let text = big.to_json().stringify()
  assert_eq(text, "9007199254740993")
  assert_eq(value_from_json(@json.parse(text, preserve_number_repr=true)), big)
  let d : Value = VDec(Dec::{ unscaled: 100, scale: 2 })
  assert_eq(d.to_json().stringify(), "1.00")
}

///|
test "Value 全变体构造与 match 穷尽" {
  let variants : Array[Value] = [
    VNull,
    VBool(false),
    VInt(1L),
    VDec(dec_parse("2.5").unwrap()),
    VStr("s"),
    VList([VInt(1L)]),
    VMap(Map([])),
  ]
  // 穷尽 match：每个变体计数 1（编译期穷尽性 + 运行期逐一命中）
  let mut seen = 0
  let mut kind = ""
  for v in variants {
    seen = seen + 1
    match v {
      VNull => kind = "null"
      VBool(_) => kind = "bool"
      VInt(_) => kind = "int"
      VDec(_) => kind = "dec"
      VStr(_) => kind = "str"
      VList(_) => kind = "list"
      VMap(_) => kind = "map"
    }
    assert_true(kind != "")
  }
  assert_eq(seen, 7)
}
