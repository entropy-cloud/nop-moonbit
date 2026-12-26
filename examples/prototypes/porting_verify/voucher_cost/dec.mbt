/// porting_verify/voucher_cost — Dec 定点最小子集（WI8/WI19 语义，取自 examples/prototypes/value_and_errors）。

///|
/// 十进制定点表示：unscaled * 10^-scale（对应 Java BigDecimal 的 unscaledValue + scale）
#derive(Eq, Debug)
pub(all) struct Dec {
  unscaled : Int64
  scale : Int32
}

///|
fn pow10(n : Int32) -> Int64 {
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
      Some('.') => if dot { return None } else { dot = true }
      Some('-') => if i != 0 { return None } else { digits = digits + "-" }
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
    Some(u) => Some(Dec::{ unscaled: u, scale, })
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
      let digit = rem / p % 10
      let chars = "0123456789"
      match chars.get_char(digit.to_int()) {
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
pub fn dec_compare(a : Dec, b : Dec) -> Int32 {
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
  Dec::{ unscaled: ua + ub, scale, }
}

///|
/// 减法：scale 取两者较大值
pub fn dec_sub(a : Dec, b : Dec) -> Dec {
  let (ua, ub) = dec_aligned(a, b)
  let scale = if a.scale > b.scale { a.scale } else { b.scale }
  Dec::{ unscaled: ua - ub, scale, }
}

///|
/// 乘法：scale 为两者之和（BigDecimal.multiply 语义）
pub fn dec_mul(a : Dec, b : Dec) -> Dec {
  Dec::{ unscaled: a.unscaled * b.unscaled, scale: a.scale + b.scale, }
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
pub fn dec_div(a : Dec, b : Dec, scale~ : Int32) -> Dec {
  // a/b = a.unscaled * 10^b.scale / (b.unscaled * 10^a.scale)，再放大 10^scale
  let num = a.unscaled * pow10(b.scale) * pow10(scale)
  let den = b.unscaled * pow10(a.scale)
  Dec::{ unscaled: div_half_up(num, den), scale, }
}

///|
/// 除法：结果舍入到目标 scale，HALF_EVEN（等价 divide(bd, scale, RoundingMode.HALF_EVEN)）
pub fn dec_div_half_even(a : Dec, b : Dec, scale~ : Int32) -> Dec {
  let num = a.unscaled * pow10(b.scale) * pow10(scale)
  let den = b.unscaled * pow10(a.scale)
  Dec::{ unscaled: div_half_even(num, den), scale, }
}
