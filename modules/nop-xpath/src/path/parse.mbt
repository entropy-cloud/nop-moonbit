/// INV-P2 XPath 子集文本解析器（上游对齐：`xpath/parse/XPathSelectorParser`
/// + `XPathExprParser` 子集投影；探针 HEAD
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）。
/// 语法面（钉定子集）：`/` 根、命名子步、`*`、`.`、`..`、`//` 级联、
/// `[i]`、`[@attr]`、`[@attr='v']`、`[expr]`（表达式表示委托
/// nop-xlang::Expr）、`|` 并集、终端算子 `@attr`/`text()`/`value()`/
/// `tag()`。上游 `$name` 命名算子注册表与其余算子（html/innerXml/
/// outerXml 等）= 显式 `POpUnknown`；轴语法 `axis::name` = 显式
/// `PUnsupported`。

///|
/// 解析入口：选择器文本 → XSelector（`|` 并集折叠为 XUnion）。
pub fn parse_selector(text : String) -> XSelector raise XPathError {
  let sc = Scanner::make(text)
  let first = parse_branch(sc)
  let branches : Array[Selector] = [first]
  while sc.cur() == Some('|') {
    sc.next()
    branches.push(parse_branch(sc))
  }
  sc.skip_blank()
  if sc.cur() is Some(_) {
    raise XPathError::PSyntax("trailing input at offset \{sc.pos}")
  }
  if branches.length() == 1 {
    XOne(branches[0])
  } else {
    XUnion(branches)
  }
}

///|
/// 路径解析入口（xt 包模式表消费：pattern 字符串 → XPathPath）。
pub fn parse_path(text : String) -> XPathPath raise XPathError {
  let sc = Scanner::make(text)
  let path = parse_path_body(sc)
  sc.skip_blank()
  if sc.cur() is Some(_) {
    raise XPathError::PSyntax("trailing input at offset \{sc.pos}")
  }
  path
}

///|
/// 单分支：[path][op]（至少一项；op 可单独出现——作用于当前节点）。
fn parse_branch(sc : Scanner) -> Selector raise XPathError {
  sc.skip_blank()
  let is_op_start = match sc.cur() {
    Some('@') => true
    Some(c) => op_word_at(sc, c)
    None => false
  }
  if is_op_start {
    let op = parse_op(sc)
    return { path: empty_path(), op: Some(op), }
  }
  let path = parse_path_body(sc)
  sc.skip_blank()
  let op : Op? = match sc.cur() {
    Some('/') | Some('|') | None => None
    _ => Some(parse_op(sc))
  }
  { path, op, }
}

///|
/// 只有「字 + `()`」形（text()/value()/tag()）才算终端算子起始；
/// 裸名字（如相对路径组件 tag）不作算子。
fn op_word_at(sc : Scanner, _c : Char) -> Bool {
  let save = sc.pos
  let word = parse_word(sc)
  let hit = word.length() > 0 && sc.cur() == Some('(')
  sc.pos = save
  hit
}

///|
/// 终端算子：`@attr` / `text()` / `value()` / `tag()`；其余 → POpUnknown
/// （上游 XPathOperatorRegistry 未注册面 fail-loud 同形）。
fn parse_op(sc : Scanner) -> Op raise XPathError {
  match sc.cur() {
    Some('@') => {
      sc.next()
      let name = parse_name(sc)
      if name.length() == 0 {
        raise XPathError::PSyntax("empty attribute name after '@'")
      }
      OAttr(name)
    }
    _ => {
      let word = parse_word(sc)
      skip_parens(sc)
      match word {
        "text" => OText
        "value" => OValue
        "tag" => OTag
        _ =>
          raise XPathError::POpUnknown("operator not in pinned subset: \{word}")
      }
    }
  }
}

///|
/// 路径体：可选绝对前缀 + 步序列（`//` → SCascade）。
fn parse_path_body(sc : Scanner) -> XPathPath raise XPathError {
  sc.skip_blank()
  let absolute = false
  let steps : Array[Step] = []
  let mut absolute = absolute
  if sc.cur() == Some('/') {
    sc.next()
    absolute = true
    if sc.cur() == Some('/') {
      sc.next()
      steps.push(SCascade)
    }
  }
  if sc.cur() == Some('.') {
    sc.next()
    if sc.cur() == Some('.') {
      sc.next()
      steps.push(SParent)
    } else {
      steps.push(SCurrent)
    }
    if sc.cur() == Some('/') {
      sc.next()
      if sc.cur() == Some('/') {
        sc.next()
        steps.push(SCascade)
      }
    }
  } else if !absolute {
    // 相对裸名/`*` 组件：直接进入组件解析。
    ()
  }
  // 首个名字组件（相对路径 `a/b` 或绝对路径 `/a`；绝对前缀后必须有名）。
  if sc.cur() == Some('/') || sc.cur() == Some('|') || sc.cur() == None {
    if steps.length() == 0 {
      if absolute {
        raise XPathError::PSyntax("missing name after '/'")
      }
      raise XPathError::PSyntax("empty path")
    }
    if sc.cur() == Some('/') {
      raise XPathError::PSyntax("unexpected '/' at offset \{sc.pos}")
    }
    return { absolute, steps, }
  }
  // 根后首组件 = 当前节点标签检查（上游 rootComponent →
  // CurrentTagSelector）；其余组件 = 子步（pathComponent）。
  parse_component(sc, steps, absolute)
  while sc.cur() == Some('/') {
    sc.next()
    if sc.cur() == Some('/') {
      sc.next()
      steps.push(SCascade)
    }
    if sc.cur() == Some('|') || sc.cur() == None {
      break
    }
    parse_component(sc, steps, false)
  }
  { absolute, steps, }
}

///|
/// 单组件：名字/`*` + 可选谓词组；轴语法 `name::` 显式不支持。
fn parse_component(
  sc : Scanner,
  steps : Array[Step],
  as_tag_check : Bool,
) -> Unit raise XPathError {
  // `..`/`.` 组件（相对步中间出现，如 /root/b/../c）。
  if sc.cur() == Some('.') {
    sc.next()
    if sc.cur() == Some('.') {
      sc.next()
      steps.push(SParent)
    } else {
      steps.push(SCurrent)
    }
    return
  }
  let mut name = "*"
  if sc.cur() == Some('*') {
    sc.next()
  } else {
    name = parse_name(sc)
    if name.length() == 0 {
      raise XPathError::PSyntax("expected name at offset \{sc.pos}")
    }
    if sc.cur() == Some(':') {
      raise XPathError::PUnsupported("axis step not supported: \{name}")
    }
  }
  let preds : Array[Pred] = []
  while sc.cur() == Some('[') {
    sc.next()
    preds.push(parse_pred(sc))
    if sc.cur() != Some(']') {
      raise XPathError::PSyntax("expected ']' at offset \{sc.pos}")
    }
    sc.next()
  }
  if as_tag_check {
    steps.push(STag(name, preds))
  } else {
    steps.push(SChild(name, preds))
  }
}

///|
/// 谓词：数字下标 / `@attr` 存在与相等 / 其余 = 表达式文本委托
/// nop-xlang::Expr（parse_expr_text 子集投影）。
fn parse_pred(sc : Scanner) -> Pred raise XPathError {
  sc.skip_blank()
  match sc.cur() {
    Some(c) => {
      if c >= '0' && c <= '9' {
        let n = parse_int(sc)
        sc.skip_blank()
        return PIndex(n)
      }
      if c == '@' {
        sc.next()
        let name = parse_name(sc)
        sc.skip_blank()
        if sc.cur() == Some('=') {
          sc.next()
          sc.skip_blank()
          let v = parse_quoted(sc)
          sc.skip_blank()
          return PAttrEq(name, v)
        }
        return PAttrExists(name)
      }
      let text = read_until_close(sc)
      PExpr(parse_expr_text(text))
    }
    None => raise XPathError::PSyntax("unexpected end in predicate")
  }
}

///|
/// 表达式文本子集解析 → nop-xlang::Expr（表示委托 nop-xlang；文本
/// 语法面 = 字面量/变量/一元比较/括号；完整 xlang 文法 = xlang 编译器
/// 面，Deferred）。表达式文本无嵌套 `[`——谓词内层 `[` 即 PSyntax。
pub fn parse_expr_text(text : String) -> @xlang.Expr raise XPathError {
  let sc = Scanner::make(text)
  let e = parse_expr_atom(sc)
  sc.skip_blank()
  // 二元比较：atom (op atom)?
  let op = match sc.cur() {
    Some('=') => {
      sc.next()
      if sc.cur() == Some('=') {
        sc.next()
        Some("==")
      } else {
        raise XPathError::PSyntax("bare '=' not supported; use '=='")
      }
    }
    Some('!') => {
      sc.next()
      if sc.cur() == Some('=') {
        sc.next()
        Some("!=")
      } else {
        raise XPathError::PSyntax("unexpected '!'")
      }
    }
    Some('<') => {
      sc.next()
      if sc.cur() == Some('=') {
        sc.next()
        Some("<=")
      } else {
        Some("<")
      }
    }
    Some('>') => {
      sc.next()
      if sc.cur() == Some('=') {
        sc.next()
        Some(">=")
      } else {
        Some(">")
      }
    }
    _ => None
  }
  match op {
    Some(o) => {
      sc.skip_blank()
      let r = parse_expr_atom(sc)
      sc.skip_blank()
      if sc.cur() is Some(_) {
        raise XPathError::PSyntax("trailing input in predicate expr")
      }
      @xlang.EBin(o, e, r)
    }
    None => {
      if sc.cur() is Some(_) {
        raise XPathError::PSyntax("trailing input in predicate expr")
      }
      e
    }
  }
}

///|
/// 表达式原子：带引号字符串 / 数字 / 名字（true/false/null 关键字 /
/// 变量引用）/ 括号。
fn parse_expr_atom(sc : Scanner) -> @xlang.Expr raise XPathError {
  sc.skip_blank()
  match sc.cur() {
    None => raise XPathError::PSyntax("unexpected end in expr")
    Some('\'') | Some('"') => {
      let s = parse_quoted(sc)
      @xlang.EStr(s)
    }
    Some(c) => {
      if c >= '0' && c <= '9' {
        let digits = StringBuilder()
        while cur_is_digit(sc) {
          digits.write_char(sc.cur().unwrap())
          sc.next()
        }
        if sc.cur() == Some('.') {
          digits.write_char('.')
          sc.next()
          while cur_is_digit(sc) {
            digits.write_char(sc.cur().unwrap())
            sc.next()
          }
        }
        return @xlang.ENum(digits.to_string())
      }
      if c == '(' {
        sc.next()
        let inner = parse_expr_atom(sc)
        sc.skip_blank()
        if sc.cur() != Some(')') {
          raise XPathError::PSyntax("expected ')' in expr")
        }
        sc.next()
        return inner
      }
      let word = parse_word(sc)
      match word {
        "true" => @xlang.EBool(true)
        "false" => @xlang.EBool(false)
        "null" => @xlang.ENull
        _ => @xlang.EVar(word)
      }
    }
  }
}

///|
fn parse_quoted(sc : Scanner) -> String raise XPathError {
  match sc.cur() {
    Some(q) => {
      if q != '\'' && q != '"' {
        raise XPathError::PSyntax("expected quote at offset \{sc.pos}")
      }
      sc.next()
      let buf = StringBuilder()
      while cur_not(sc, q) {
        buf.write_char(sc.cur().unwrap())
        sc.next()
      }
      if sc.cur() != Some(q) {
        raise XPathError::PSyntax("unclosed quote")
      }
      sc.next()
      buf.to_string()
    }
    None => raise XPathError::PSyntax("expected quote at end")
  }
}

///|
fn parse_int(sc : Scanner) -> Int32 raise XPathError {
  let mut n = 0
  let mut any = false
  while cur_is_digit(sc) {
    let c = sc.cur().unwrap()
    n = n * 10 + (c.to_int() - '0'.to_int())
    any = true
    sc.next()
  }
  if !any {
    raise XPathError::PSyntax("expected integer at offset \{sc.pos}")
  }
  n
}

///|
fn parse_name(sc : Scanner) -> String {
  let buf = StringBuilder()
  while cur_is_name(sc) {
    buf.write_char(sc.cur().unwrap())
    sc.next()
  }
  buf.to_string()
}

///|
fn parse_word(sc : Scanner) -> String {
  let buf = StringBuilder()
  while cur_is_word(sc) {
    buf.write_char(sc.cur().unwrap())
    sc.next()
  }
  buf.to_string()
}

///|
fn skip_parens(sc : Scanner) -> Unit raise XPathError {
  if sc.cur() == Some('(') {
    sc.next()
    if sc.cur() != Some(')') {
      raise XPathError::PSyntax("expected ')' after operator word")
    }
    sc.next()
  }
}

///|
fn read_until_close(sc : Scanner) -> String raise XPathError {
  let buf = StringBuilder()
  while cur_not(sc, ']') {
    if sc.cur() == Some('[') {
      raise XPathError::PSyntax("nested '[' in predicate expr")
    }
    buf.write_char(sc.cur().unwrap())
    sc.next()
  }
  buf.to_string()
}

///|
/// 字符扫描器（TextScanner 子集投影）。
priv struct Scanner {
  chars : Array[Char]
  mut pos : Int32
}

///|
fn Scanner::make(text : String) -> Scanner {
  let chars : Array[Char] = []
  for c in text {
    chars.push(c)
  }
  { chars, pos: 0, }
}

///|
fn Scanner::cur(self : Scanner) -> Char? {
  if self.pos < self.chars.length() {
    Some(self.chars[self.pos])
  } else {
    None
  }
}

///|
fn Scanner::next(self : Scanner) -> Unit {
  if self.pos < self.chars.length() {
    self.pos = self.pos + 1
  }
}

///|
fn Scanner::skip_blank(self : Scanner) -> Unit {
  while cur_is_blank_sc(self) {
    self.next()
  }
}

///|
fn cur_is_digit(sc : Scanner) -> Bool {
  match sc.cur() {
    Some(c) => c >= '0' && c <= '9'
    None => false
  }
}

///|
fn cur_not(sc : Scanner, q : Char) -> Bool {
  match sc.cur() {
    Some(c) => c != q
    None => false
  }
}

///|
fn cur_is_name(sc : Scanner) -> Bool {
  match sc.cur() {
    Some(c) =>
      (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      (c >= '0' && c <= '9') ||
      c == '-' ||
      c == '_' ||
      c == '.'
    None => false
  }
}

///|
fn cur_is_word(sc : Scanner) -> Bool {
  match sc.cur() {
    Some(c) =>
      (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      (c >= '0' && c <= '9') ||
      c == '_' ||
      c == '-'
    None => false
  }
}

///|
fn cur_is_blank_sc(sc : Scanner) -> Bool {
  match sc.cur() {
    Some(c) => c == ' ' || c == '\t'
    None => false
  }
}
