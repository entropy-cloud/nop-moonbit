/// porting_verify/lang_frontend — 07-porting-difficulties/nop-platform/06-language-frontend.md §5
/// [V] 验证包：手写 lexer → RD parser（含错误恢复）→ enum AST → 树遍历求值（最小实现）。

///|
/// token 类型（= ANTLR XLangLexer TokenType 投影）
#derive(Eq, Debug)
pub(all) enum TokKind {
  TInt
  TIdent
  TPlus
  TMinus
  TStar
  TSlash
  TOpenParen
  TCloseParen
  TSemi
  TEof
}

///|
#derive(Eq, Debug)
pub struct Tok {
  kind : TokKind
  text : String
  pos : Int32
}

///|
#derive(Eq, Debug)
pub(all) struct LexError {
  pos : Int32
  ch : Char
}

///|
/// 手写 lexer：非法字符 → 显式 LexError{pos}
pub fn lex(src : String) -> Result[Array[Tok], LexError] {
  let toks : Array[Tok] = []
  let n = src.length()
  let mut i = 0
  while i < n {
    let c = match src.get_char(i) {
      Some(c) => c
      None => break
    }
    if c == ' ' || c == '\t' {
      i += 1
      continue
    }
    if c >= '0' && c <= '9' {
      let start = i
      let mut j = i
      while j < n {
        let d = match src.get_char(j) {
          Some(d) => d
          None => break
        }
        if d >= '0' && d <= '9' {
          j += 1
        } else {
          break
        }
      }
      let text = src[start:j].to_owned()
      toks.push({ kind: TInt, text, pos: start, })
      i = j
      continue
    }
    if (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' {
      let start = i
      let mut j = i
      while j < n {
        let d = match src.get_char(j) {
          Some(d) => d
          None => break
        }
        let ok = (d >= 'a' && d <= 'z') ||
          (d >= 'A' && d <= 'Z') ||
          (d >= '0' && d <= '9') ||
          d == '_'
        if ok {
          j += 1
        } else {
          break
        }
      }
      let text = src[start:j].to_owned()
      toks.push({ kind: TIdent, text, pos: start, })
      i = j
      continue
    }
    let kind : TokKind = match c {
      '+' => TPlus
      '-' => TMinus
      '*' => TStar
      '/' => TSlash
      '(' => TOpenParen
      ')' => TCloseParen
      ';' => TSemi
      _ => return Err({ pos: i, ch: c, })
    }
    toks.push({ kind, text: c.to_string(), pos: i, })
    i += 1
  }
  toks.push({ kind: TEof, text: "", pos: n, })
  Ok(toks)
}

///|
/// enum AST（= XLangAST Java 类层次 → 求值所需最小投影）
#derive(Eq, Debug)
pub(all) enum Expr {
  EInt(Int64)
  EVar(String)
  ENeg(Expr)
  EAdd(Expr, Expr)
  ESub(Expr, Expr)
  EMul(Expr, Expr)
  EDiv(Expr, Expr)
}

///|
#derive(Eq, Debug)
pub struct ParseError {
  pos : Int32
  got : String
  msg : String
}

///|
/// 递归下降 parser：错误记入 errors 不中断；坏语句恢复到同步点 ';'（INV-L4）
priv struct Parser {
  toks : Array[Tok]
  mut i : Int32
  errors : Array[ParseError]
}

///|
pub struct Program {
  stmts : Array[Expr]
  errors : Array[ParseError]
}

///|
fn Parser::peek(self : Parser) -> Tok {
  self.toks[self.i]
}

///|
fn Parser::next(self : Parser) -> Tok {
  let t = self.toks[self.i]
  if self.i < self.toks.length() - 1 {
    self.i += 1
  }
  t
}

///|
fn Parser::recover_to_semi(self : Parser) -> Unit {
  while !(self.peek().kind is TEof) && !(self.peek().kind is TSemi) {
    let _ = self.next()
  }
  if self.peek().kind is TSemi {
    let _ = self.next()
  }
}

///|
/// expr := term (('+'|'-') term)* ；term := unary (('*'|'/') unary)* ；
/// unary := ['-'] primary ；primary := INT | IDENT | '(' expr ')'
fn Parser::expr(self : Parser) -> Expr {
  let mut left = self.term()
  while true {
    let k = self.peek().kind
    if k is TPlus {
      let _ = self.next()
      left = EAdd(left, self.term())
    } else if k is TMinus {
      let _ = self.next()
      left = ESub(left, self.term())
    } else {
      break
    }
  }
  left
}

///|
fn Parser::term(self : Parser) -> Expr {
  let mut left = self.unary()
  while true {
    let k = self.peek().kind
    if k is TStar {
      let _ = self.next()
      left = EMul(left, self.unary())
    } else if k is TSlash {
      let _ = self.next()
      left = EDiv(left, self.unary())
    } else {
      break
    }
  }
  left
}

///|
fn Parser::unary(self : Parser) -> Expr {
  if self.peek().kind is TMinus {
    let _ = self.next()
    return ENeg(self.unary())
  }
  self.primary()
}

///|
fn Parser::primary(self : Parser) -> Expr {
  let t = self.peek()
  if t.kind is TInt {
    let _ = self.next()
    match int64_from_digits(t.text) {
      Some(v) => EInt(v)
      None => EInt(0)
    }
  } else if t.kind is TIdent {
    let _ = self.next()
    EVar(t.text)
  } else if t.kind is TOpenParen {
    let _ = self.next()
    let inner = self.expr()
    if self.peek().kind is TCloseParen {
      let _ = self.next()
    } else {
      self.errors.push({ pos: t.pos, got: t.text, msg: "expected )", })
    }
    inner
  } else {
    // 缺左操作数：记错误，恢复到 ';'
    self.errors.push({ pos: t.pos, got: t.text, msg: "expected primary", })
    self.recover_to_semi()
    EInt(0)
  }
}

///|
fn int64_from_digits(s : String) -> Int64? {
  if s.length() == 0 {
    return None
  }
  let mut acc : Int64 = 0
  for i in 0..<s.length() {
    let c = match s.get_char(i) {
      Some(c) => c
      None => return None
    }
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10L + (c.to_int() - '0'.to_int()).to_int64()
  }
  Some(acc)
}

///|
pub fn parse(toks : Array[Tok]) -> Program {
  let p = Parser::{ toks, i: 0, errors: [], }
  let stmts : Array[Expr] = []
  while !(p.peek().kind is TEof) {
    if p.peek().kind is TSemi {
      let _ = p.next()
      continue
    }
    stmts.push(p.expr())
    if p.peek().kind is TSemi {
      let _ = p.next()
    }
  }
  { stmts, errors: p.errors, }
}

///|
/// 结构化求值错误（suberror 自动提升为 Error，对齐 WI6 显式化契约）
#derive(Eq, Debug)
pub(all) suberror EvalError {
  EDivZero
  EUndefVar(String)
  ELex(Int32, String)
  EParse(Int32, String, String)
}

///|
pub struct Env {
  vars : Map[String, Int64]
}

///|
pub fn Env::of(pairs : Array[(String, Int64)]) -> Env {
  let m : Map[String, Int64] = Map([])
  for pair in pairs {
    let (k, v) = pair
    m[k] = v
  }
  { vars: m, }
}

///|
/// 树遍历求值：match 穷尽性编译期保证（INV-L2），替代 visitor accept 双分派
pub fn eval(e : Expr, env : Env) -> Int64 raise EvalError {
  match e {
    EInt(v) => v
    EVar(name) =>
      match env.vars.get(name) {
        Some(v) => v
        None => raise EUndefVar(name)
      }
    EAdd(a, b) => eval(a, env) + eval(b, env)
    ESub(a, b) => eval(a, env) - eval(b, env)
    EMul(a, b) => eval(a, env) * eval(b, env)
    EDiv(a, b) => {
      let vb = eval(b, env)
      if vb == 0L {
        raise EDivZero
      }
      eval(a, env) / vb
    }
    ENeg(a) => -eval(a, env)
  }
}

///|
/// 端到端：lex → parse → AST → eval
pub fn eval_source(src : String, env : Env) -> Int64 raise EvalError {
  let toks = match lex(src) {
    Ok(toks) => toks
    Err(e) => raise ELex(e.pos, e.ch.to_string())
  }
  let program = parse(toks)
  match program.errors.get(0) {
    Some(e) => raise EParse(e.pos, e.got, e.msg)
    None => ()
  }
  let mut last : Int64 = 0
  for stmt in program.stmts {
    last = eval(stmt, env)
  }
  last
}

///|
test "基本分词（含 EOF 哨兵）" {
  let toks : Array[Tok] = match lex("1 + x2;") {
    Ok(t) => t
    Err(_) => []
  }
  assert_eq(toks.length(), 5)
  assert_eq(toks[0].kind, TInt)
  assert_eq(toks[1].kind, TPlus)
  assert_eq(toks[2].kind, TIdent)
  assert_eq(toks[2].text, "x2")
  assert_eq(toks[4].kind, TEof)
}

///|
test "非法字符词法错误" {
  let outcome = lex("1 @ 2")
  match outcome {
    Err(e) => assert_eq(e.pos, 2)
    Ok(_) => fail("expected LexError")
  }
}

///|
test "优先级与括号：(1+2)*3-4 = 5" {
  let env = Env::of([])
  assert_eq(eval_source("(1+2)*3-4", env), 5L)
  assert_eq(eval_source("1+2*3", env), 7L)
}

///|
test "变量与负号" {
  let env = Env::of([("x", 10L)])
  assert_eq(eval_source("-x + 3", env), -7L)
  assert_eq(eval_source("x * -2", env), -20L)
}

///|
test "除零与未定义变量显式错误" {
  let env = Env::of([])
  let dz : Result[Int64, Error] = Ok(eval_source("1/0", env)) catch {
    e => Err(e)
  }
  assert_true(dz is Err(EvalError::EDivZero))
  let uv : Result[Int64, Error] = Ok(eval_source("nope + 1", env)) catch {
    e => Err(e)
  }
  assert_true(
    match uv {
      Err(EvalError::EUndefVar(name)) => name == "nope"
      _ => false
    },
  )
}

///|
test "错误恢复：坏语句记 1 个错误、恢复到 ';'、后续语句仍求值" {
  let env = Env::of([])
  let toks : Array[Tok] = match lex("1 + 1; * 4; 2 + 3;") {
    Ok(t) => t
    Err(_) => []
  }
  let program = parse(toks)
  assert_eq(program.errors.length(), 1)
  assert_eq(program.stmts.length(), 3)
  assert_eq(eval(program.stmts[0], env), 2L)
  assert_eq(eval(program.stmts[2], env), 5L)
}

///|
test "AST match 穷尽性：7 变体逐一识别" {
  let variants = [
    EInt(1),
    EVar("a"),
    ENeg(EInt(1)),
    EAdd(EInt(1), EInt(2)),
    ESub(EInt(3), EInt(1)),
    EMul(EInt(2), EInt(3)),
    EDiv(EInt(6), EInt(3)),
  ]
  let env = Env::of([("a", 5L)])
  let expected = [1L, 5L, -1L, 3L, 2L, 6L, 2L]
  for i in 0..<variants.length() {
    assert_eq(eval(variants[i], env), expected[i])
  }
}
