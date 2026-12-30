/// INV-P3 表达式文本解析器（`${expr}` / 标签属性表达式 → `nop-xlang::Expr`
/// 子集 AST——**解析属本包，求值属 nop-xlang**：缺省 evaluator =
/// `nop-xlang::eval`，不另造迷你求值器，Draft Review 约束④）。
///
/// 子集面（对齐 `nop-xlang::Expr` 变体集）：数字/字符串/true/false/null
/// 字面量、标识符、`a.b` 成员访问、`!` `-` 一元、`+ - * / %`、比较
/// `== != < <= > >=`、`&& ||`、`??`、`?:`、括号。

///|
/// 表达式文本 → nop-xlang Expr；解析失败 → PSyntax（fail-loud）。
pub fn parse_expr_text(text : String) -> @xlang.Expr raise XplError {
  let cs = chars_of(text)
  let p = ExprParser::{ cs, pos: 0, }
  let e = p.parse_ternary()
  p.skip_ws()
  if p.pos < p.cs.length() {
    raise XplError::PSyntax(
      "unexpected trailing input in expression <" + text + ">",
    )
  }
  e
}

///|
/// 递归下降解析器状态（私有可变结构体）。
priv struct ExprParser {
  cs : Array[Char]
  mut pos : Int32
}

///|
/// 优先级链：ternary → coalesce → or → and → equality → compare →
/// additive → multiplicative → unary → primary。
fn ExprParser::parse_ternary(self : ExprParser) -> @xlang.Expr raise XplError {
  let cond = self.parse_coalesce()
  self.skip_ws()
  if self.peek() == Some('?') {
    self.pos = self.pos + 1
    let a = self.parse_ternary()
    self.skip_ws()
    if self.peek() != Some(':') {
      raise XplError::PSyntax("ternary expression missing ':'")
    }
    self.pos = self.pos + 1
    let b = self.parse_ternary()
    return @xlang.ETernary(cond, a, b)
  }
  cond
}

///|
fn ExprParser::parse_coalesce(self : ExprParser) -> @xlang.Expr raise XplError {
  let mut left = self.parse_or()
  while true {
    self.skip_ws()
    if self.peek() == Some('?') && self.peek_at(1) == Some('?') {
      self.pos = self.pos + 2
      let right = self.parse_or()
      left = @xlang.ECoalesce(left, right)
    } else {
      break
    }
  }
  left
}

///|
fn ExprParser::parse_or(self : ExprParser) -> @xlang.Expr raise XplError {
  let mut left = self.parse_and()
  while true {
    self.skip_ws()
    if self.match_op("||") {
      let right = self.parse_and()
      left = @xlang.ELog("||", left, right)
    } else if self.match_word("or") {
      let right = self.parse_and()
      left = @xlang.ELog("||", left, right)
    } else {
      break
    }
  }
  left
}

///|
fn ExprParser::parse_and(self : ExprParser) -> @xlang.Expr raise XplError {
  let mut left = self.parse_equality()
  while true {
    self.skip_ws()
    if self.match_op("&&") {
      let right = self.parse_equality()
      left = @xlang.ELog("&&", left, right)
    } else if self.match_word("and") {
      let right = self.parse_equality()
      left = @xlang.ELog("&&", left, right)
    } else {
      break
    }
  }
  left
}

///|
fn ExprParser::parse_equality(self : ExprParser) -> @xlang.Expr raise XplError {
  let mut left = self.parse_compare()
  while true {
    self.skip_ws()
    if self.match_op("==") {
      left = @xlang.EBin("==", left, self.parse_compare())
    } else if self.match_op("!=") {
      left = @xlang.EBin("!=", left, self.parse_compare())
    } else {
      break
    }
  }
  left
}

///|
fn ExprParser::parse_compare(self : ExprParser) -> @xlang.Expr raise XplError {
  let mut left = self.parse_additive()
  while true {
    self.skip_ws()
    if self.match_op("<=") {
      left = @xlang.EBin("<=", left, self.parse_additive())
    } else if self.match_op(">=") {
      left = @xlang.EBin(">=", left, self.parse_additive())
    } else if self.match_op("<") {
      left = @xlang.EBin("<", left, self.parse_additive())
    } else if self.match_op(">") {
      left = @xlang.EBin(">", left, self.parse_additive())
    } else {
      break
    }
  }
  left
}

///|
fn ExprParser::parse_additive(self : ExprParser) -> @xlang.Expr raise XplError {
  let mut left = self.parse_multiplicative()
  while true {
    self.skip_ws()
    if self.match_op("+") {
      left = @xlang.EBin("+", left, self.parse_multiplicative())
    } else if self.match_op("-") {
      left = @xlang.EBin("-", left, self.parse_multiplicative())
    } else {
      break
    }
  }
  left
}

///|
fn ExprParser::parse_multiplicative(
  self : ExprParser,
) -> @xlang.Expr raise XplError {
  let mut left = self.parse_unary()
  while true {
    self.skip_ws()
    if self.match_op("*") {
      left = @xlang.EBin("*", left, self.parse_unary())
    } else if self.match_op("/") {
      left = @xlang.EBin("/", left, self.parse_unary())
    } else if self.match_op("%") {
      left = @xlang.EBin("%", left, self.parse_unary())
    } else {
      break
    }
  }
  left
}

///|
fn ExprParser::parse_unary(self : ExprParser) -> @xlang.Expr raise XplError {
  self.skip_ws()
  if self.match_op("!") {
    return @xlang.EUn("!", self.parse_unary())
  }
  if self.match_op("-") {
    return @xlang.EUn("-", self.parse_unary())
  }
  self.parse_primary()
}

///|
fn ExprParser::parse_primary(self : ExprParser) -> @xlang.Expr raise XplError {
  self.skip_ws()
  let c = match self.peek() {
    Some(c) => c
    None => raise XplError::PSyntax("expression ends unexpectedly")
  }
  if c == '(' {
    self.pos = self.pos + 1
    let e = self.parse_ternary()
    self.skip_ws()
    if self.peek() != Some(')') {
      raise XplError::PSyntax("missing closing parenthesis")
    }
    self.pos = self.pos + 1
    return e
  }
  if c == '[' {
    // 数组字面量 `[e1, e2, ...]`（WI7 gen 通道面：冻结 tpl-text.xpl
    // `${[1,2]}`；Nop XLangCommon.g4 arrayLiteral 面）→ EList。
    self.pos = self.pos + 1
    let items : Array[@xlang.Expr] = []
    self.skip_ws()
    if self.peek() == Some(']') {
      self.pos = self.pos + 1
      return @xlang.EList(items)
    }
    while true {
      items.push(self.parse_ternary())
      self.skip_ws()
      match self.peek() {
        Some(',') => {
          self.pos = self.pos + 1
          self.skip_ws()
        }
        Some(']') => {
          self.pos = self.pos + 1
          break
        }
        _ => raise XplError::PSyntax("unterminated array literal (missing ']')")
      }
    }
    return @xlang.EList(items)
  }
  if c == '\'' || c == '"' {
    return self.parse_string_lit(c)
  }
  if is_digit(c) {
    return self.parse_number_lit()
  }
  if is_ident_start(c) {
    let word = self.parse_word()
    match word {
      "true" => return @xlang.EBool(true)
      "false" => return @xlang.EBool(false)
      "null" => return @xlang.ENull
      _ => ()
    }
    // 成员链：`a.b.c`（EMember optional=false）+ 调用后缀 `f(args)`
    //（ECall，WI7 gen 通道冻结 case `${unknownFnXyz(1)}` 面）。
    let mut e : @xlang.Expr = @xlang.EVar(word)
    while true {
      self.skip_ws()
      if self.peek() == Some('.') && is_ident_start_or_digit(self.peek_at(1)) {
        self.pos = self.pos + 1
        let name = self.parse_word()
        e = @xlang.EMember(e, name, false)
      } else if self.peek() == Some('(') {
        // 调用后缀：callee 仅限已解析链头标识符（样例收窄口径不变）。
        self.pos = self.pos + 1
        let args : Array[@xlang.Expr] = []
        self.skip_ws()
        if self.peek() == Some(')') {
          self.pos = self.pos + 1
          e = @xlang.ECall(word, args)
          continue
        }
        while true {
          args.push(self.parse_ternary())
          self.skip_ws()
          match self.peek() {
            Some(',') => {
              self.pos = self.pos + 1
              self.skip_ws()
            }
            Some(')') => {
              self.pos = self.pos + 1
              break
            }
            _ =>
              raise XplError::PSyntax(
                "unterminated call argument list (missing ')')",
              )
          }
        }
        e = @xlang.ECall(word, args)
      } else {
        break
      }
    }
    return e
  }
  raise XplError::PSyntax(
    "unexpected character <" + c.to_string() + "> in expression",
  )
}

///|
fn ExprParser::parse_string_lit(
  self : ExprParser,
  quote : Char,
) -> @xlang.Expr raise XplError {
  self.pos = self.pos + 1
  let sb = StringBuilder()
  while true {
    if self.pos >= self.cs.length() {
      raise XplError::PSyntax("unterminated string literal")
    }
    let c = self.cs[self.pos]
    if c == quote {
      self.pos = self.pos + 1
      break
    }
    if c == '\\' && self.pos + 1 < self.cs.length() {
      let n = self.cs[self.pos + 1]
      match n {
        'n' => sb.write_char('\n')
        't' => sb.write_char('\t')
        _ => sb.write_char(n)
      }
      self.pos = self.pos + 2
    } else {
      sb.write_char(c)
      self.pos = self.pos + 1
    }
  }
  @xlang.EStr(sb.to_string())
}

///|
fn ExprParser::parse_number_lit(self : ExprParser) -> @xlang.Expr {
  let start = self.pos
  while self.pos < self.cs.length() && is_digit(self.cs[self.pos]) {
    self.pos = self.pos + 1
  }
  if self.pos < self.cs.length() && self.cs[self.pos] == '.' {
    self.pos = self.pos + 1
    while self.pos < self.cs.length() && is_digit(self.cs[self.pos]) {
      self.pos = self.pos + 1
    }
  }
  @xlang.ENum(slice_str(self.cs, start, self.pos))
}

///|
fn ExprParser::parse_word(self : ExprParser) -> String raise XplError {
  let start = self.pos
  if !(self.pos < self.cs.length() && is_ident_start(self.cs[self.pos])) {
    raise XplError::PSyntax("expected identifier")
  }
  while self.pos < self.cs.length() &&
        is_ident_start_or_digit(Some(self.cs[self.pos])) {
    self.pos = self.pos + 1
  }
  slice_str(self.cs, start, self.pos)
}

///|
fn ExprParser::skip_ws(self : ExprParser) -> Unit {
  while self.pos < self.cs.length() && is_space(self.cs[self.pos]) {
    self.pos = self.pos + 1
  }
}

///|
fn ExprParser::peek(self : ExprParser) -> Char? {
  if self.pos < self.cs.length() {
    Some(self.cs[self.pos])
  } else {
    None
  }
}

///|
fn ExprParser::peek_at(self : ExprParser, off : Int32) -> Char? {
  if self.pos + off < self.cs.length() {
    Some(self.cs[self.pos + off])
  } else {
    None
  }
}

///|
fn ExprParser::match_op(self : ExprParser, op : String) -> Bool {
  self.skip_ws()
  let oc = chars_of(op)
  if self.pos + oc.length() > self.cs.length() {
    return false
  }
  for i in 0..<oc.length() {
    if self.cs[self.pos + i] != oc[i] {
      return false
    }
  }
  self.pos = self.pos + oc.length()
  true
}

///|
/// 词面（`and`/`or`）匹配：整词 + 词后非标识符字符。
fn ExprParser::match_word(self : ExprParser, w : String) -> Bool {
  self.skip_ws()
  let start = self.pos
  if !self.match_op(w) {
    return false
  }
  if self.pos < self.cs.length() &&
    is_ident_start_or_digit(Some(self.cs[self.pos])) {
    self.pos = start
    return false
  }
  true
}

///|
fn is_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
fn is_ident_start(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
}

///|
fn is_ident_start_or_digit(c : Char?) -> Bool {
  match c {
    Some(c) => is_ident_start(c) || is_digit(c)
    None => false
  }
}
