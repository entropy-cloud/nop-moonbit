/// INV-V3 条件数据化：内置规则库 over nop-core Value 字段（required/range/min-max
/// length/pattern 子集/enum/custom——对齐 xmeta validate 字段/字典/范围/必填职责的
/// 最小通用面）+ 规则组合 and/or/not + 条件 when 触发（对齐 record-mapping
/// `field.when + mandatory` 语义的通用化：条件数据化，Evidence §4「先硬编码后数据化」
/// 第二步）。pattern 子集 = 字面前缀(^x)/后缀(x$)/全等(^x$)/包含，完整 regex 降级声明
/// （nop-jpath 同款先例：元字符按字面匹配，不构造正则引擎）。

///|
/// 规则面：对单字段 `@value.Value?` 值的校验规则（组合子递归）。bounds 用
/// nop-core Value 承载（VInt/VDec），经 value_compare 跨型数值比较。
pub(all) enum Rule {
  Required
  Min(@value.Value)
  Max(@value.Value)
  MinMax(@value.Value, @value.Value)
  MinLen(Int32)
  MaxLen(Int32)
  MinMaxLen(Int32, Int32)
  PatternLiteral(String)
  PatternPrefix(String)
  PatternSuffix(String)
  PatternFull(String)
  PatternContains(String)
  EnumOf(Array[@value.Value])
  Custom(String, (@value.Value?) -> Bool)
  NotOf(Rule)
  AllOf(Array[Rule])
  AnyOf(Array[Rule])
  When((@value.Value?, Map[String, @value.Value]) -> Bool, Rule)
}

///|
/// pattern 参数是否含正则元字符（锚 ^ $ 剥离后扫描；完整 regex 引擎降级声明的
/// 显式判定面）。命中即意味着该 pattern 以字面语义执行（不构造正则）。
pub fn pattern_has_regex_meta(arg : String) -> Bool {
  let mut body = arg
  if str_starts_with(body, "^") {
    body = str_drop_first(body)
  }
  if str_ends_with(body, "$") {
    body = str_drop_last(body)
  }
  let mut i = 0
  while i < body.length() {
    match body.get_char(i) {
      Some('\\') => return true
      Some('.') => return true
      Some('*') => return true
      Some('+') => return true
      Some('?') => return true
      Some('(') => return true
      Some(')') => return true
      Some('[') => return true
      Some(']') => return true
      Some('{') => return true
      Some('}') => return true
      Some('|') => return true
      Some('^') => return true
      Some('$') => return true
      _ => ()
    }
    i = i + 1
  }
  false
}

///|
/// pattern 子集匹配（regex 降级声明）：`^x` 前缀 / `x$` 后缀 / `^x$` 全等 /
/// 其余包含；元字符按字面参与比较（不构造正则引擎——完整 regex 为降级面）。
pub fn pattern_match(arg : String, s : String) -> Bool {
  if str_starts_with(arg, "^") && str_ends_with(arg, "$") && arg.length() >= 2 {
    let body = str_slice(arg, 1, arg.length() - 1)
    return s == body
  }
  if str_starts_with(arg, "^") {
    return str_starts_with(s, str_drop_first(arg))
  }
  if str_ends_with(arg, "$") {
    return str_ends_with(s, str_drop_last(arg))
  }
  s.contains(arg)
}

///|
/// 规则满足判定（纯函数面，无 collector）：组合子递归。When 条件不成立 = 满足
/// （条件数据化：条件触发才校验，record-mapping `field.when` 语义）。
pub fn satisfied(
  rule : Rule,
  value : @value.Value?,
  context~ : Map[String, @value.Value],
) -> Bool {
  match rule {
    Required =>
      match value {
        None => false
        Some(@value.VNull) => false
        _ => true
      }
    Min(bound) => num_cmp(value, bound, fn(c) { c >= 0 })
    Max(bound) => num_cmp(value, bound, fn(c) { c <= 0 })
    MinMax(lo, hi) =>
      num_cmp(value, lo, fn(c) { c >= 0 }) &&
      num_cmp(value, hi, fn(c) { c <= 0 })
    MinLen(n) => str_len(value) >= n
    MaxLen(n) => str_len(value) <= n
    MinMaxLen(lo, hi) => str_len(value) >= lo && str_len(value) <= hi
    PatternLiteral(arg) => str_matches(value, fn(s) { s == arg })
    PatternPrefix(arg) =>
      str_matches(value, fn(s) {
        str_starts_with(s, str_strip_prefix_anchor(arg))
      })
    PatternSuffix(arg) =>
      str_matches(value, fn(s) {
        str_ends_with(s, str_strip_suffix_anchor(arg))
      })
    PatternFull(arg) =>
      str_matches(value, fn(s) {
        s == str_strip_prefix_anchor(str_strip_suffix_anchor(arg))
      })
    PatternContains(arg) => str_matches(value, fn(s) { s.contains(arg) })
    EnumOf(values) =>
      match value {
        None => false
        Some(v) => {
          let mut hit = false
          for allowed in values {
            if @value.value_eq(v, allowed) {
              hit = true
            }
          }
          hit
        }
      }
    Custom(_, pred) => pred(value)
    NotOf(inner) => !satisfied(inner, value, context~)
    AllOf(rules) => {
      let mut all = true
      for r in rules {
        if !satisfied(r, value, context~) {
          all = false
        }
      }
      all
    }
    AnyOf(rules) => {
      let mut any = false
      for r in rules {
        if satisfied(r, value, context~) {
          any = true
        }
      }
      any
    }
    When(cond, inner) =>
      if cond(value, context) {
        satisfied(inner, value, context~)
      } else {
        true
      }
  }
}

///|
/// 规则执行：不满足即入 collector（错误码按规则族：required/range/length/pattern/
/// enum/custom/not/any）；fail_fast collector 下首错经 nop-validate/error 桥接 raise。
/// AllOf 逐子规则执行（collect-all 语义：一次收集全部子规则失败）；AnyOf 全不满足
/// 报单条 any 错；When 条件成立才执行内层规则（条件数据化触发）。
pub fn check_rule(
  rule : Rule,
  value : @value.Value?,
  context~ : Map[String, @value.Value],
  path~ : String,
  collector~ : @error.ValidationCollector,
) -> Unit raise @error.ValidateError {
  match rule {
    AllOf(rules) =>
      for r in rules {
        check_rule(r, value, context~, path~, collector~)
      }
    AnyOf(rules) => {
      let mut any = false
      for r in rules {
        if satisfied(r, value, context~) {
          any = true
        }
      }
      if !any {
        collector.add_error({
          code: "any",
          message: "no alternative satisfied at \{path}",
          path,
        })
      }
    }
    When(cond, inner) =>
      if cond(value, context) {
        check_rule(inner, value, context~, path~, collector~)
      }
    NotOf(inner) =>
      if satisfied(inner, value, context~) {
        collector.add_error({
          code: "not",
          message: "negated rule satisfied at \{path}",
          path,
        })
      }
    r =>
      if !satisfied(r, value, context~) {
        collector.add_error({
          code: rule_code(r),
          message: rule_message(r, path),
          path,
        })
      }
  }
}

///|
/// 规则族错误码（结构化错误 code 面，INV-V1 风格）
fn rule_code(rule : Rule) -> String {
  match rule {
    Required => "required"
    Min(_) => "range"
    Max(_) => "range"
    MinMax(_, _) => "range"
    MinLen(_) => "length"
    MaxLen(_) => "length"
    MinMaxLen(_, _) => "length"
    PatternLiteral(_) => "pattern"
    PatternPrefix(_) => "pattern"
    PatternSuffix(_) => "pattern"
    PatternFull(_) => "pattern"
    PatternContains(_) => "pattern"
    EnumOf(_) => "enum"
    Custom(name, _) => "custom.\{name}"
    NotOf(_) => "not"
    AllOf(_) => "all"
    AnyOf(_) => "any"
    When(_, _) => "when"
  }
}

///|
/// 规则族人读消息
fn rule_message(rule : Rule, path : String) -> String {
  match rule {
    Required => "missing value at \{path}"
    Min(_) => "value at \{path} below minimum"
    Max(_) => "value at \{path} above maximum"
    MinMax(_, _) => "value at \{path} out of range"
    MinLen(n) => "length of \{path} must be >= \{n}"
    MaxLen(n) => "length of \{path} must be <= \{n}"
    MinMaxLen(lo, hi) => "length of \{path} must be within [\{lo}, \{hi}]"
    PatternLiteral(arg) => "value at \{path} must equal \{arg}"
    PatternPrefix(arg) => "value at \{path} must start with \{arg}"
    PatternSuffix(arg) => "value at \{path} must end with \{arg}"
    PatternFull(arg) => "value at \{path} must match \{arg}"
    PatternContains(arg) => "value at \{path} must contain \{arg}"
    EnumOf(_) => "value at \{path} not in enum"
    Custom(name, _) => "custom rule \{name} failed at \{path}"
    NotOf(_) => "negated rule satisfied at \{path}"
    AllOf(_) => "all-combinator failed at \{path}"
    AnyOf(_) => "no alternative satisfied at \{path}"
    When(_, _) => "conditional rule failed at \{path}"
  }
}

///|
/// 数值比较谓词：value_compare 跨型（VInt/VDec）比较；不可比（None）= 不满足
/// （显式判定，不静默放行）。
fn num_cmp(
  value : @value.Value?,
  bound : @value.Value,
  ok : (Int32) -> Bool,
) -> Bool {
  let v = match value {
    Some(v) => v
    None => return false
  }
  match @value.value_compare(v, bound) {
    Some(c) => ok(c)
    None => false
  }
}

///|
/// 字符串长度面（非 VStr = 0，长度规则对非字符串值不满足）
fn str_len(value : @value.Value?) -> Int32 {
  match value {
    Some(@value.VStr(s)) => s.length()
    _ => 0
  }
}

///|
fn str_matches(value : @value.Value?, pred : (String) -> Bool) -> Bool {
  match value {
    Some(@value.VStr(s)) => pred(s)
    _ => false
  }
}

///|
/// 前缀判定（码点逐字符比较；本工具链 `String::starts_with` deprecated 面，
/// nop-jpath exec 同款自承载）
fn str_starts_with(s : String, prefix : String) -> Bool {
  if prefix.length() > s.length() {
    return false
  }
  let mut i = 0
  while i < prefix.length() {
    match str_char_eq_at(s, i, prefix, i) {
      true => ()
      false => return false
    }
    i = i + 1
  }
  true
}

///|
/// 后缀判定
fn str_ends_with(s : String, suffix : String) -> Bool {
  let n = suffix.length()
  let off = s.length() - n
  if off < 0 {
    return false
  }
  let mut i = 0
  while i < n {
    match str_char_eq_at(s, off + i, suffix, i) {
      true => ()
      false => return false
    }
    i = i + 1
  }
  true
}

///|
/// 位置字符相等（双串双位置比较；单字符提取后判等）
fn str_char_eq_at(a : String, ai : Int32, b : String, bi : Int32) -> Bool {
  match a.get_char(ai) {
    Some(ca) =>
      match b.get_char(bi) {
        Some(cb) => ca == cb
        None => false
      }
    None => false
  }
}

///|
/// 剥离 pattern 前缀锚 ^（无锚原样返回）
fn str_strip_prefix_anchor(arg : String) -> String {
  if str_starts_with(arg, "^") {
    str_drop_first(arg)
  } else {
    arg
  }
}

///|
/// 剥离 pattern 后缀锚 $（无锚原样返回）
fn str_strip_suffix_anchor(arg : String) -> String {
  if str_ends_with(arg, "$") {
    str_drop_last(arg)
  } else {
    arg
  }
}

///|
/// 去首字符（锚剥离用；ASCII 锚 ^/$ 单字节安全）
fn str_drop_first(s : String) -> String {
  let mut out = ""
  let mut i = 1
  while i < s.length() {
    match s.get_char(i) {
      Some(c) => out = out + c.to_string()
      None => ()
    }
    i = i + 1
  }
  out
}

///|
/// 去尾字符
fn str_drop_last(s : String) -> String {
  str_slice(s, 0, s.length() - 1)
}

///|
/// [start, end) 切片（按字符位置）
fn str_slice(s : String, start : Int32, end_ : Int32) -> String {
  let mut out = ""
  let mut i = start
  while i < end_ {
    match s.get_char(i) {
      Some(c) => out = out + c.to_string()
      None => ()
    }
    i = i + 1
  }
  out
}
