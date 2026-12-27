/// INV-J2 手写递归下降解析器（对齐上游 `JsonPathParser.java`，338 行逐方法
/// 对齐；偏差处均为绑定约束钉定/上游怪癖，README 声明）：
/// - 入口恒 `expect('$')`（缺失 `$` 报 PSyntax）。
/// - `.` → `.*` 通配 / `..` 深扫 / 属性段；`.` 后紧跟 `[`：上游
///   parseProperty→readPropertyName 空名报错，绑定约束②钉定 `.[]` = 通配
///   （经 parse_bracket 承载，`.[*]`/`.['a']` 同理）。
/// - `..` 三形（绑定约束②）：`..name` / `..[...]`（`..['a']`/`..[a]`/`..[*]`）/
///   `..*`（上游读字面名 "*"，钉定 = DeepScan(None) scan-all）；`...` 报错保真。
/// - 括号面：`[]` 空括号 = 通配、`[*]`、`[?(...)]` 谓词、引号属性 `['a']`/
///   `["a"]`（支持 `\` 转义）、下标/切片 `[i]`/`[i:j]`/`[i:]`/`[-i:-j]`、
///   裸属性 `[a]`（上游 readPropertyName 不把 `]` 列为终止符——裸 `[a]`
///   上游实为 `a]` 名 + expect(']') 报错的怪癖/缺陷；绑定约束②钉定裸
///   `[a]` 可用，本包 read_property_name 带 bracket 模式以 `]` 终止）。
/// - 谓词面（绑定约束②）：`?(` expr `)`；expr = term 左结合 `&&`/`||`；
///   term = `@.prop`（裸 `@` → expect('.') 报 PSyntax，保真）+ op + 值；
///   op = `==`/`!=`/`>=`/`>`/`<=`/`<`/`=~`/单 `=`（视同 `==`，上游实态）；
///   值 = 引号 string（`\` 转义）或 `-`/数字（整数/小数 → Double）；
///   bool/null 值 → PUnsupported（degraded）；过滤内空格容忍（上游
///   skipWhitespace 实态）；正则 pattern 限子集（元字符 → PUnsupported，
///   完整 regex 引擎降级声明）。

///|
/// 递归下降解析器状态（上游 `JsonPathParser(path, pos)` 实态）。
priv struct Parser {
  expr : String
  mut pos : Int32
}

///|
/// 解析 JPath 表达式为段序列（不做融合——融合由 `optimize` 承载，
/// 对齐上游 Parser/SegmentOptimizer 两步分工）。
pub fn parse(expr : String) -> Array[Segment] raise ParseIssue {
  let p : Parser = { expr, pos: 0, }
  p.parse_pipeline()
}

///|
fn Parser::parse_pipeline(self : Parser) -> Array[Segment] raise ParseIssue {
  match self.peek() {
    Some('$') => self.pos += 1
    Some(c) => raise PSyntax("expected '$' root, found '\{c}'", self.pos)
    None => raise PSyntax("empty path: expected '$'", self.pos)
  }
  let segs : Array[Segment] = [Root]
  while self.pos < self.expr.length() {
    let c = self.char_at(self.pos)
    if c == '.' {
      self.pos += 1
      match self.peek() {
        Some('.') => {
          self.pos += 1
          self.parse_deep_scan(segs)
        }
        // 绑定约束②：`.[]` = 通配（上游报错，README 声明偏差）
        Some('[') => self.parse_bracket(segs)
        Some('*') => {
          self.pos += 1
          segs.push(WildCard)
        }
        Some(_) | None => self.parse_property(segs)
      }
    } else if c == '[' {
      self.parse_bracket(segs)
    } else {
      raise PSyntax("unexpected character: '\{c}'", self.pos)
    }
  }
  segs
}

///|
fn Parser::parse_property(
  self : Parser,
  segs : Array[Segment],
) -> Unit raise ParseIssue {
  match self.peek() {
    Some('*') => {
      self.pos += 1
      segs.push(WildCard)
    }
    _ => {
      let name = self.read_property_name(false)
      segs.push(Property(name))
    }
  }
}

///|
fn Parser::parse_deep_scan(
  self : Parser,
  segs : Array[Segment],
) -> Unit raise ParseIssue {
  match self.peek() {
    Some('.') => raise PSyntax("unexpected '...' in path", self.pos)
    // 绑定约束②：`..*` = scan-all（上游读字面名 "*"，README 声明偏差）
    Some('*') => {
      self.pos += 1
      segs.push(DeepScan(None))
    }
    Some('[') => {
      self.pos += 1
      self.parse_bracket_deep_scan(segs)
    }
    Some(_) => {
      let name = self.read_property_name(false)
      segs.push(DeepScan(Some(name)))
    }
    None => segs.push(DeepScan(None))
  }
}

///|
fn Parser::parse_bracket(
  self : Parser,
  segs : Array[Segment],
) -> Unit raise ParseIssue {
  self.pos += 1 // skip '['
  if self.pos >= self.expr.length() {
    raise PSyntax("unexpected end of path after '['", self.pos)
  }
  let c = self.char_at(self.pos)
  if c == ']' {
    // 空括号 = 数组迭代器（上游实态）
    self.pos += 1
    segs.push(WildCard)
  } else if c == '*' {
    self.pos += 1
    self.expect(']')
    segs.push(WildCard)
  } else if c == '?' {
    self.parse_filter(segs)
  } else if c == '\'' || c == '"' {
    let name = self.read_quoted_string()
    self.expect(']')
    segs.push(Property(name))
  } else if c == '-' || is_digit(c) || c == ':' {
    self.parse_bracket_index_or_slice(segs)
  } else {
    let name = self.read_property_name(true)
    self.expect(']')
    segs.push(Property(name))
  }
}

///|
fn Parser::parse_bracket_deep_scan(
  self : Parser,
  segs : Array[Segment],
) -> Unit raise ParseIssue {
  if self.pos >= self.expr.length() {
    raise PSyntax("unexpected end of path after '..['", self.pos)
  }
  let c = self.char_at(self.pos)
  if c == '*' {
    self.pos += 1
    self.expect(']')
    segs.push(DeepScan(None))
  } else if c == '\'' || c == '"' {
    let name = self.read_quoted_string()
    self.expect(']')
    segs.push(DeepScan(Some(name)))
  } else {
    let name = self.read_property_name(true)
    self.expect(']')
    segs.push(DeepScan(Some(name)))
  }
}

///|
fn Parser::parse_bracket_index_or_slice(
  self : Parser,
  segs : Array[Segment],
) -> Unit raise ParseIssue {
  // 绑定约束①：`[:-n]` 省略 start = 0（上游 parseBracket 不接受 `:` 起始、
  // 落 bare-name 分支报错；冒号切片负索引钉定可用）
  let start = if self.char_at(self.pos) == ':' { 0 } else { self.read_int() }
  if self.peek() == Some(':') {
    self.pos += 1
    // 开放端 = 上游 Integer.MAX_VALUE 哨兵（绑定约束①：end 开放 = MAX）
    let has_end = match self.peek() {
      Some(c) => is_digit(c) || c == '-'
      None => false
    }
    if has_end {
      let end = self.read_int()
      self.expect(']')
      segs.push(RangeSlice(start, end, false))
    } else {
      self.expect(']')
      segs.push(RangeSlice(start, 0, true))
    }
  } else {
    self.expect(']')
    segs.push(ArrayIndex(start, true))
  }
}

///|
fn Parser::parse_filter(
  self : Parser,
  segs : Array[Segment],
) -> Unit raise ParseIssue {
  self.pos += 1 // skip '?'
  self.expect('(')
  let filter = self.parse_filter_expr()
  self.expect(')')
  self.expect(']')
  segs.push(FilterPredicate(filter))
}

///|
fn Parser::parse_filter_expr(self : Parser) -> Filter raise ParseIssue {
  let mut left = self.parse_filter_term()
  while self.pos < self.expr.length() {
    self.skip_whitespace()
    if self.pos + 1 < self.expr.length() &&
      self.char_at(self.pos) == '&' &&
      self.char_at(self.pos + 1) == '&' {
      self.pos += 2
      let right = self.parse_filter_term()
      left = FLogic(left, LAnd, right)
    } else if self.pos + 1 < self.expr.length() &&
      self.char_at(self.pos) == '|' &&
      self.char_at(self.pos + 1) == '|' {
      self.pos += 2
      let right = self.parse_filter_term()
      left = FLogic(left, LOr, right)
    } else {
      break
    }
  }
  left
}

///|
fn Parser::parse_filter_term(self : Parser) -> Filter raise ParseIssue {
  self.skip_whitespace()
  self.expect('@')
  // 裸 `@` 在此被拒绝（绑定约束②：操作数仅 @.prop，上游 expect('.') 保真）
  self.expect('.')
  let prop = self.read_property_name(false)
  self.skip_whitespace()
  if self.pos + 1 < self.expr.length() &&
    self.char_at(self.pos) == '=' &&
    self.char_at(self.pos + 1) == '=' {
    self.pos += 2
    let value = self.parse_filter_value()
    return FCmp(prop, CEq, value)
  }
  if self.pos + 1 < self.expr.length() &&
    self.char_at(self.pos) == '!' &&
    self.char_at(self.pos + 1) == '=' {
    self.pos += 2
    let value = self.parse_filter_value()
    return FCmp(prop, CNe, value)
  }
  if self.pos < self.expr.length() && self.char_at(self.pos) == '>' {
    self.pos += 1
    if self.pos < self.expr.length() && self.char_at(self.pos) == '=' {
      self.pos += 1
      let value = self.parse_filter_value()
      return FCmp(prop, CGe, value)
    }
    let value = self.parse_filter_value()
    return FCmp(prop, CGt, value)
  }
  if self.pos < self.expr.length() && self.char_at(self.pos) == '<' {
    self.pos += 1
    if self.pos < self.expr.length() && self.char_at(self.pos) == '=' {
      self.pos += 1
      let value = self.parse_filter_value()
      return FCmp(prop, CLe, value)
    }
    let value = self.parse_filter_value()
    return FCmp(prop, CLt, value)
  }
  if self.pos < self.expr.length() && self.char_at(self.pos) == '=' {
    self.pos += 1
    if self.pos < self.expr.length() && self.char_at(self.pos) == '~' {
      self.pos += 1
      self.skip_whitespace()
      let regex = self.parse_filter_string()
      check_regex_subset(regex, self.pos)
      return FRegex(prop, regex)
    }
    // 单 `=` 视同 `==`（上游实态）
    let value = self.parse_filter_value()
    return FCmp(prop, CEq, value)
  }
  raise PSyntax("unexpected operator in filter", self.pos)
}

///|
fn Parser::parse_filter_value(self : Parser) -> FilterValue raise ParseIssue {
  self.skip_whitespace()
  match self.peek() {
    Some('\'') | Some('"') => FStr(self.parse_filter_string())
    Some(c) =>
      if c == '-' || is_digit(c) {
        FNum(self.parse_filter_number())
      } else {
        // 绑定约束②：值仅 string|number（bool/null degraded）
        raise PUnsupported(
          "filter value must be string or number (bool/null degraded)",
          self.pos,
        )
      }
    None =>
      raise PUnsupported(
        "filter value must be string or number (bool/null degraded)",
        self.pos,
      )
  }
}

///|
fn Parser::parse_filter_string(self : Parser) -> String raise ParseIssue {
  match self.peek() {
    Some(quote) => {
      self.pos += 1
      let sb = StringBuilder()
      let mut done = false
      while self.pos < self.expr.length() {
        let c = self.char_at(self.pos)
        if c == quote {
          self.pos += 1
          done = true
          break
        }
        if c == '\\' && self.pos + 1 < self.expr.length() {
          self.pos += 1
          sb.write_char(self.char_at(self.pos))
        } else {
          sb.write_char(c)
        }
        self.pos += 1
      }
      if !done {
        raise PSyntax("unterminated string in filter", self.pos)
      }
      sb.to_string()
    }
    None => raise PSyntax("unterminated string in filter", self.pos)
  }
}

///|
fn Parser::parse_filter_number(self : Parser) -> Double raise ParseIssue {
  let start = self.pos
  let mut neg = false
  if self.pos < self.expr.length() && self.char_at(self.pos) == '-' {
    neg = true
    self.pos += 1
  }
  let mut int_part : Int64 = 0L
  while self.pos < self.expr.length() && is_digit(self.char_at(self.pos)) {
    int_part = int_part * 10L +
      (self.char_at(self.pos).to_int() - 48).to_int64()
    self.pos += 1
  }
  if self.pos == start || (self.pos == start + 1 && neg) {
    raise PSyntax("expected number in filter", self.pos)
  }
  let mut frac : Int64 = 0L
  let mut frac_digits = 0
  if self.pos < self.expr.length() && self.char_at(self.pos) == '.' {
    self.pos += 1
    let fstart = self.pos
    while self.pos < self.expr.length() && is_digit(self.char_at(self.pos)) {
      if frac_digits < 15 {
        frac = frac * 10L + (self.char_at(self.pos).to_int() - 48).to_int64()
        frac_digits += 1
      }
      self.pos += 1
    }
    if self.pos == fstart {
      raise PSyntax("expected digits after '.' in filter number", self.pos)
    }
  }
  let mut divisor = 1.0
  for _ in 0..<frac_digits {
    divisor = divisor * 10.0
  }
  let v = int_part.to_double() + frac.to_double() / divisor
  if neg {
    -v
  } else {
    v
  }
}

///|
fn Parser::read_property_name(
  self : Parser,
  bracket : Bool,
) -> String raise ParseIssue {
  let sb = StringBuilder()
  let mut read_any = false
  while self.pos < self.expr.length() {
    let c = self.char_at(self.pos)
    if c == '.' || c == '[' || c == ')' || c == ' ' || c == '\t' {
      break
    }
    // bracket 模式下 `]` 为终止符（绑定约束②裸 `[a]`；上游 readPropertyName
    // 未列 `]`，README 声明偏差）
    if bracket && c == ']' {
      break
    }
    sb.write_char(c)
    read_any = true
    self.pos += 1
  }
  if !read_any {
    raise PSyntax("expected property name", self.pos)
  }
  sb.to_string()
}

///|
fn Parser::read_quoted_string(self : Parser) -> String raise ParseIssue {
  match self.peek() {
    Some(quote) => {
      self.pos += 1
      let sb = StringBuilder()
      let mut done = false
      while self.pos < self.expr.length() {
        let c = self.char_at(self.pos)
        if c == quote {
          self.pos += 1
          done = true
          break
        }
        if c == '\\' && self.pos + 1 < self.expr.length() {
          self.pos += 1
          sb.write_char(self.char_at(self.pos))
        } else {
          sb.write_char(c)
        }
        self.pos += 1
      }
      if !done {
        raise PSyntax("unterminated string", self.pos)
      }
      sb.to_string()
    }
    None => raise PSyntax("unterminated string", self.pos)
  }
}

///|
fn Parser::read_int(self : Parser) -> Int32 raise ParseIssue {
  let start = self.pos
  let mut neg = false
  if self.pos < self.expr.length() && self.char_at(self.pos) == '-' {
    neg = true
    self.pos += 1
  }
  let mut v = 0
  while self.pos < self.expr.length() && is_digit(self.char_at(self.pos)) {
    v = v * 10 + (self.char_at(self.pos).to_int() - 48)
    self.pos += 1
  }
  if self.pos == start || (self.pos == start + 1 && neg) {
    raise PSyntax("expected integer", self.pos)
  }
  if neg {
    -v
  } else {
    v
  }
}

///|
fn Parser::skip_whitespace(self : Parser) -> Unit {
  while self.pos < self.expr.length() && is_whitespace(self.char_at(self.pos)) {
    self.pos += 1
  }
}

///|
fn Parser::expect(self : Parser, expected : Char) -> Unit raise ParseIssue {
  if self.pos >= self.expr.length() {
    raise PSyntax(
      "expected '\{expected}' at position \{self.pos}, end of path",
      self.pos,
    )
  }
  let found = self.char_at(self.pos)
  if found != expected {
    raise PSyntax(
      "expected '\{expected}' at position \{self.pos}, found '\{found}'",
      self.pos,
    )
  }
  self.pos += 1
}

///|
fn Parser::peek(self : Parser) -> Char? {
  if self.pos < self.expr.length() {
    Some(self.char_at(self.pos))
  } else {
    None
  }
}

///|
/// UTF-16 码元读取（上游 path.charAt(pos) 面）。
fn Parser::char_at(self : Parser, i : Int32) -> Char {
  self.expr.get_char(i).unwrap()
}

///|
fn is_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
fn is_whitespace(c : Char) -> Bool {
  c == ' ' || c == '\t'
}

/// 正则子集校验（绑定约束② + 降级声明：字面/前缀 `^..`/后缀 `..$`/包含匹配；
/// 其余正则元字符 → PUnsupported——完整 regex 引擎降级）。

///|
fn check_regex_subset(pattern : String, pos : Int32) -> Unit raise ParseIssue {
  let mut body = pattern
  if body.length() > 0 && body.get_char(0).unwrap() == '^' {
    body = drop_first(body)
  }
  if body.length() > 0 && body.get_char(body.length() - 1).unwrap() == '$' {
    body = drop_last(body)
  }
  for i in 0..<body.length() {
    let c = body.get_char(i).unwrap()
    if c == '\\' ||
      c == '.' ||
      c == '*' ||
      c == '+' ||
      c == '?' ||
      c == '(' ||
      c == ')' ||
      c == '[' ||
      c == ']' ||
      c == '{' ||
      c == '}' ||
      c == '|' ||
      c == '^' ||
      c == '$' {
      raise PUnsupported(
        "regex engine degraded: pattern uses unsupported metacharacters (subset: literal/prefix ^/suffix $/contains)",
        pos,
      )
    }
  }
}

///|
fn drop_first(s : String) -> String {
  let sb = StringBuilder()
  for i in 1..<s.length() {
    sb.write_char(s.get_char(i).unwrap())
  }
  sb.to_string()
}

///|
fn drop_last(s : String) -> String {
  let sb = StringBuilder()
  for i in 0..<(s.length() - 1) {
    sb.write_char(s.get_char(i).unwrap())
  }
  sb.to_string()
}
