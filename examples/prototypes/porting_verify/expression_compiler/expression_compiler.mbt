/// porting_verify/expression_compiler — 07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md §5
/// [V] 验证包：formula 表达式子集端到端（lexer → RD parser → enum AST → JS 提升求值 → 差分向量）。
/// 缺口（登记于 README）：差分向量以 12 正向 + 4 错误入库（文档记录 26+4；余量按 §4.2 同规则增补即可）。

///|
/// token 类型（= lexer.ts TokenType 投影子集）
#derive(Eq, Debug)
pub(all) enum TokKind {
  TNum
  TStr
  TIdent
  TKw
  TOp
  TPunc
  TEof
}

///|
#derive(Eq, Debug)
pub struct Tok {
  kind : TokKind
  text : String
}

///|
#derive(Eq, Debug)
pub(all) suberror LexError {
  EBadChar(String)
  EUnterminatedString
}

///|
/// 手写单遍 lexer：双字符运算符长优先（?. ?? && || == != <= >= ** =>），
/// 与 lexer.ts 顺序一致；未闭合字符串/非法字符显式 raise
pub fn lex(src : String) -> Array[Tok] raise LexError {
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
      let mut seen_dot = false
      while j < n {
        let d = match src.get_char(j) {
          Some(d) => d
          None => break
        }
        if d >= '0' && d <= '9' {
          j += 1
        } else if d == '.' && !seen_dot {
          seen_dot = true
          j += 1
        } else {
          break
        }
      }
      toks.push({ kind: TNum, text: src[start:j].to_owned(), })
      i = j
      continue
    }
    if c == '"' {
      let mut j = i + 1
      let out = StringBuilder()
      let mut closed = false
      while j < n {
        let d = match src.get_char(j) {
          Some(d) => d
          None => break
        }
        if d == '\\' && j + 1 < n {
          match src.get_char(j + 1) {
            Some('"') => out.write_char('"')
            Some('\\') => out.write_char('\\')
            Some(other) => {
              out.write_char('\\')
              out.write_char(other)
            }
            None => ()
          }
          j += 2
          continue
        }
        if d == '"' {
          closed = true
          j += 1
          break
        }
        out.write_char(d)
        j += 1
      }
      if !closed {
        raise EUnterminatedString
      }
      toks.push({ kind: TStr, text: out.to_string(), })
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
      let kind : TokKind = match text {
        "true" | "false" | "null" | "undefined" => TKw
        _ => TIdent
      }
      toks.push({ kind, text, })
      i = j
      continue
    }
    // 双字符运算符长优先
    let two = if i + 1 < n {
      let c2 = match src.get_char(i + 1) {
        Some(c2) => c2
        None => ' '
      }
      Some(c.to_string() + c2.to_string())
    } else {
      None
    }
    match two {
      Some(t) =>
        match t {
          "?." | "??" | "&&" | "||" | "==" | "!=" | "<=" | ">=" | "**" | "=>" => {
            toks.push({ kind: TOp, text: t, })
            i += 2
            continue
          }
          _ => ()
        }
      None => ()
    }
    match c {
      '+' | '-' | '*' | '/' | '%' | '<' | '>' | '!' => {
        toks.push({ kind: TOp, text: c.to_string(), })
        i += 1
      }
      '(' | ')' | ',' | '?' | ':' | '.' => {
        toks.push({ kind: TPunc, text: c.to_string(), })
        i += 1
      }
      _ => raise EBadChar(c.to_string())
    }
  }
  toks.push({ kind: TEof, text: "", })
  toks
}

///|
/// enum AST（= ast.ts FormulaAstNode 投影，13 变体）
#derive(Eq, Debug)
pub(all) enum Expr {
  ENum(Double)
  EStr(String)
  EBool(Bool)
  ENull
  EUndefLit
  EVar(String)
  EUn(String, Expr)
  EBin(String, Expr, Expr)
  ELog(String, Expr, Expr)
  ECoalesce(Expr, Expr)
  ETernary(Expr, Expr, Expr)
  EMember(Expr, String, Bool)
  ECall(String, Array[Expr])
}

///|
priv struct Parser {
  toks : Array[Tok]
  mut i : Int32
}

///|
fn Parser::peek(self : Parser) -> Tok {
  self.toks[self.i]
}

///|
fn Parser::eat(self : Parser, text : String) -> Bool {
  if self.peek().text == text && !(self.peek().kind is TEof) {
    if self.i < self.toks.length() - 1 {
      self.i += 1
    }
    true
  } else {
    false
  }
}

///|
fn Parser::expect_punc(self : Parser, text : String) -> Unit raise {
  if !self.eat(text) {
    raise ParseFailure("\{text}")
  }
}

///|
pub fn parse(src : String) -> Expr raise {
  let toks = lex(src)
  let p = Parser::{ toks, i: 0, }
  let e = p.ternary()
  if !(p.peek().kind is TEof) {
    raise ParseFailure("trailing:\{p.peek().text}")
  }
  e
}

///|
#derive(Eq, Debug)
pub(all) suberror ParseFailure {
  ParseFailure(String)
}

///|
fn Parser::ternary(self : Parser) -> Expr raise {
  let cond = self.coalesce()
  if self.eat("?") {
    let t = self.ternary()
    self.expect_punc(":")
    let f = self.ternary()
    return ETernary(cond, t, f)
  }
  cond
}

///|
fn Parser::coalesce(self : Parser) -> Expr raise {
  let mut left = self.logic_or()
  while self.eat("??") {
    left = ECoalesce(left, self.logic_or())
  }
  left
}

///|
fn Parser::logic_or(self : Parser) -> Expr raise {
  let mut left = self.logic_and()
  while self.eat("||") {
    left = ELog("||", left, self.logic_and())
  }
  left
}

///|
fn Parser::logic_and(self : Parser) -> Expr raise {
  let mut left = self.equality()
  while self.eat("&&") {
    left = ELog("&&", left, self.equality())
  }
  left
}

///|
fn Parser::equality(self : Parser) -> Expr raise {
  let mut left = self.relational()
  while true {
    if self.eat("==") {
      left = EBin("==", left, self.relational())
    } else if self.eat("!=") {
      left = EBin("!=", left, self.relational())
    } else {
      break
    }
  }
  left
}

///|
fn Parser::relational(self : Parser) -> Expr raise {
  let mut left = self.additive()
  while true {
    if self.eat("<=") {
      left = EBin("<=", left, self.additive())
    } else if self.eat(">=") {
      left = EBin(">=", left, self.additive())
    } else if self.eat("<") {
      left = EBin("<", left, self.additive())
    } else if self.eat(">") {
      left = EBin(">", left, self.additive())
    } else {
      break
    }
  }
  left
}

///|
fn Parser::additive(self : Parser) -> Expr raise {
  let mut left = self.multiplicative()
  while true {
    if self.eat("+") {
      left = EBin("+", left, self.multiplicative())
    } else if self.eat("-") {
      left = EBin("-", left, self.multiplicative())
    } else {
      break
    }
  }
  left
}

///|
fn Parser::multiplicative(self : Parser) -> Expr raise {
  let mut left = self.unary()
  while true {
    if self.eat("*") {
      left = EBin("*", left, self.unary())
    } else if self.eat("/") {
      left = EBin("/", left, self.unary())
    } else if self.eat("%") {
      left = EBin("%", left, self.unary())
    } else {
      break
    }
  }
  left
}

///|
fn Parser::unary(self : Parser) -> Expr raise {
  if self.eat("-") {
    return EUn("-", self.unary())
  }
  if self.eat("!") {
    return EUn("!", self.unary())
  }
  self.postfix()
}

///|
fn Parser::postfix(self : Parser) -> Expr raise {
  let mut e = self.primary()
  while true {
    if self.eat("?.") {
      match self.peek() {
        { kind: TIdent, text, } => {
          let _ = self.next_tok()
          e = EMember(e, text, true)
        }
        _ => raise ParseFailure("?.name")
      }
    } else if self.peek().text == "." &&
      !(self.peek().kind is TEof) &&
      self.toks[self.i + 1].kind is TIdent {
      let _ = self.eat(".")
      match self.next_tok() {
        { kind: TIdent, text, } => e = EMember(e, text, false)
        _ => raise ParseFailure(".name")
      }
    } else {
      break
    }
  }
  e
}

///|
fn Parser::next_tok(self : Parser) -> Tok {
  let t = self.toks[self.i]
  if self.i < self.toks.length() - 1 {
    self.i += 1
  }
  t
}

///|
fn Parser::primary(self : Parser) -> Expr raise {
  let t = self.next_tok()
  match t.kind {
    TNum =>
      match parse_double(t.text) {
        Some(d) => ENum(d)
        None => raise ParseFailure("num:\{t.text}")
      }
    TStr => EStr(t.text)
    TKw =>
      match t.text {
        "true" => EBool(true)
        "false" => EBool(false)
        "null" => ENull
        "undefined" => EUndefLit
        _ => raise ParseFailure("kw")
      }
    TIdent =>
      if self.peek().text == "(" && !(self.peek().kind is TEof) {
        let _ = self.eat("(")
        let args : Array[Expr] = []
        if !(self.peek().text == ")") {
          args.push(self.ternary())
          while self.eat(",") {
            args.push(self.ternary())
          }
        }
        self.expect_punc(")")
        ECall(t.text, args)
      } else {
        EVar(t.text)
      }
    TPunc =>
      if t.text == "(" {
        let inner = self.ternary()
        self.expect_punc(")")
        inner
      } else {
        raise ParseFailure("primary:\{t.text}")
      }
    TEof => raise ParseFailure("eof")
    _ => raise ParseFailure("primary:\{t.text}")
  }
}

///|
fn parse_double(s : String) -> Double? {
  if s.length() == 0 {
    return None
  }
  let mut acc = 0.0
  let mut seen_dot = false
  let mut frac = 1.0
  for i in 0..<s.length() {
    let c = match s.get_char(i) {
      Some(c) => c
      None => return None
    }
    if c == '.' {
      if seen_dot {
        return None
      }
      seen_dot = true
      continue
    }
    if c < '0' || c > '9' {
      return None
    }
    if seen_dot {
      frac = frac / 10.0
      acc = acc + (c.to_int() - '0'.to_int()).to_double() * frac
    } else {
      acc = acc * 10.0 + (c.to_int() - '0'.to_int()).to_double()
    }
  }
  Some(acc)
}

///|
/// Value 叶子（null 与 undefined 显式双变体）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VUndef
  VBool(Bool)
  VNum(Double)
  VStr(String)
  VList(Array[Value])
  VObj(Array[(String, Value)])
}

///|
/// 求值错误族（INV-F5 可区分错误）
#derive(Eq, Debug)
pub(all) suberror EvalError {
  EUndefinedVar(String)
  EUnpopulatedAccess(String)
  EBadCallTarget(String)
  EBadOperand(String)
}

///|
pub struct Env {
  vars : Map[String, Value]
}

///|
pub fn Env::of(pairs : Array[(String, Value)]) -> Env {
  let m : Map[String, Value] = Map([])
  for pair in pairs {
    let (k, v) = pair
    m[k] = v
  }
  { vars: m, }
}

///|
/// JS 提升规则单点投影：null→0、undefined→NaN、bool→1/0、串 trim 后 parse
fn to_num(v : Value) -> Double {
  match v {
    VNull => 0.0
    VUndef => 0.0 / 0.0 // Double::NAN 不可作构造器引用（工具链事实）
    VBool(b) => if b { 1.0 } else { 0.0 }
    VNum(d) => d
    VStr(s) =>
      match parse_double(s.trim().to_owned()) {
        Some(d) => d
        None => 0.0 / 0.0
      }
    _ => 0.0 / 0.0
  }
}

///|
fn truthy(v : Value) -> Bool {
  match v {
    VNull | VUndef => false
    VBool(b) => b
    VNum(d) => d != 0.0 && !(d != d)
    VStr(s) => s != ""
    _ => true
  }
}

///|
/// 数感知相等（customEquals 投影）：双空互等，类型内比较
fn value_eq(l : Value, r : Value) -> Bool {
  let nullish = fn(v : Value) {
    match v {
      VNull | VUndef => true
      _ => false
    }
  }
  if nullish(l) && nullish(r) {
    return true
  }
  match (l, r) {
    (VBool(a), VBool(b)) => a == b
    (VNum(a), VNum(b)) => a == b
    (VStr(a), VStr(b)) => a == b
    _ => false
  }
}

///|
fn value_cmp(l : Value, r : Value) -> Int32 raise EvalError {
  match (l, r) {
    (VStr(a), VStr(b)) => if a < b { -1 } else if a > b { 1 } else { 0 }
    _ => {
      let a = to_num(l)
      let b = to_num(r)
      if a != a || b != b {
        raise EBadOperand("nan-compare")
      }
      if a < b {
        -1
      } else if a > b {
        1
      } else {
        0
      }
    }
  }
}

///|
/// 二元运算：串拼接优先/数值提升/相等合并（R1–R5 单点投影）
fn apply_bin(op : String, l : Value, r : Value) -> Value raise EvalError {
  match op {
    "+" =>
      match (l, r) {
        (VStr(a), _) => VStr(a + disp(r))
        (_, VStr(b)) => VStr(disp(l) + b)
        _ => VNum(to_num(l) + to_num(r))
      }
    "-" => VNum(to_num(l) - to_num(r))
    "*" =>
      match (l, r) {
        (VStr(a), VStr(b)) =>
          match (parse_double(a), parse_double(b)) {
            (Some(x), Some(y)) => VNum(x * y)
            _ => VNum(0.0 / 0.0)
          }
        _ => VNum(to_num(l) * to_num(r))
      }
    "/" => VNum(to_num(l) / to_num(r))
    "%" => VNum(to_num(l) % to_num(r))
    "==" => VBool(value_eq(l, r))
    "!=" => VBool(!value_eq(l, r))
    "<" => VBool(value_cmp(l, r) < 0)
    "<=" => VBool(value_cmp(l, r) <= 0)
    ">" => VBool(value_cmp(l, r) > 0)
    ">=" => VBool(value_cmp(l, r) >= 0)
    _ => raise EBadOperand(op)
  }
}

///|
/// 显示投影（字符串语义类：undefined/null 段投影为空串）
fn to_disp(v : Value) -> String {
  match v {
    VNull | VUndef => ""
    VBool(b) => if b { "true" } else { "false" }
    VNum(d) => {
      if d != d {
        return "NaN"
      }
      if d == d.to_int().to_double() {
        "\{d.to_int()}"
      } else {
        "\{d}"
      }
    }
    VStr(s) => s
    _ => "[object]"
  }
}

///|
fn disp(v : Value) -> String {
  to_disp(v)
}

///|
/// 树遍历求值（= evaluator.ts evaluateNode 投影）
pub fn eval(e : Expr, env : Env) -> Value raise EvalError {
  match e {
    ENum(d) => VNum(d)
    EStr(s) => VStr(s)
    EBool(b) => VBool(b)
    ENull => VNull
    EUndefLit => VUndef
    EVar(name) =>
      match env.vars.get(name) {
        Some(v) => v
        None => raise EUndefinedVar(name)
      }
    EUn(op, a) =>
      match op {
        "-" =>
          match eval(a, env) {
            VUndef => VNum(0.0 / 0.0)
            v => VNum(-to_num(v))
          }
        "!" => VBool(!truthy(eval(a, env)))
        _ => raise EBadOperand(op)
      }
    EBin(op, l, r) => {
      let lv = eval(l, env)
      let rv = eval(r, env)
      apply_bin(op, lv, rv)
    }
    ELog(op, l, r) => {
      // 短路返回左值本身（evaluator.ts 第 292-301 行）
      let lv = eval(l, env)
      if op == "&&" {
        if truthy(lv) {
          eval(r, env)
        } else {
          lv
        }
      } else if truthy(lv) {
        lv
      } else {
        eval(r, env)
      }
    }
    ECoalesce(l, r) =>
      match eval(l, env) {
        VNull | VUndef => eval(r, env)
        v => v
      }
    ETernary(t, c, a) =>
      if truthy(eval(t, env)) {
        eval(c, env)
      } else {
        eval(a, env)
      }
    EMember(obj, prop, optional) =>
      match eval(obj, env) {
        VNull | VUndef =>
          if optional {
            VUndef
          } else {
            raise EUnpopulatedAccess(prop)
          }
        VObj(entries) => {
          let mut found : Value? = None
          for entry in entries {
            let (k, v) = entry
            if k == prop {
              found = Some(v)
            }
          }
          match found {
            Some(v) => v
            None => VUndef // 缺属性 → undefined
          }
        }
        _ => VUndef
      }
    ECall(name, args) =>
      match name {
        "IF" =>
          // lazy IF：未选分支不求值（builtins.ts 投影）
          if args.length() == 3 {
            if truthy(eval(args[0], env)) {
              eval(args[1], env)
            } else {
              eval(args[2], env)
            }
          } else {
            raise EBadCallTarget("IF/3")
          }
        "SUM" => {
          let mut acc = 0.0
          for a in args {
            match eval(a, env) {
              VList(xs) =>
                for x in xs {
                  acc = acc + to_num(x)
                }
              v => acc = acc + to_num(v)
            }
          }
          VNum(acc)
        }
        "LEN" =>
          if args.length() == 1 {
            match eval(args[0], env) {
              VStr(s) => VNum(s.length().to_double())
              VList(xs) => VNum(xs.length().to_double())
              _ => VNum(0.0)
            }
          } else {
            raise EBadCallTarget("LEN/1")
          }
        _ => raise EBadCallTarget(name)
      }
  }
}

///|
/// 端到端便捷入口
pub fn eval_source(src : String, env : Env) -> Value raise EvalError {
  let e = parse(src) catch {
    parse_error => raise EBadCallTarget("parse:\{parse_error}")
  }
  eval(e, env)
}

///|
/// 差分向量（表驱动，同输入→同输出机械比对）
pub(all) struct VecOk {
  src : String
  expected : Value
  note : String
}

///|
pub(all) struct VecErr {
  src : String
  err : EvalError
}

///|
/// 错误向量（INV-F5 可区分错误；`nil.name` 需配合 nil=VNull 作用域）
pub fn diff_vectors_ok() -> Array[VecOk] {
  [
    { src: "1+2*3", expected: VNum(7.0), note: "优先级", },
    { src: "10-4-3", expected: VNum(3.0), note: "左结合", },
    { src: "\"3\"*\"4\"", expected: VNum(12.0), note: "串数值提升", },
    { src: "true+1", expected: VNum(2.0), note: "bool 提升", },
    { src: "0&&1", expected: VNum(0.0), note: "短路返回左值", },
    { src: "\"a\"||\"b\"", expected: VStr("a"), note: "短路返回左值", },
    { src: "null==undefined", expected: VBool(true), note: "双空互等", },
    { src: "0??\"d\"", expected: VNum(0.0), note: "coalesce", },
    { src: "1>0", expected: VBool(true), note: "数值比较", },
    {
      src: "IF(false, ghost, \"lazy-ok\")",
      expected: VStr("lazy-ok"),
      note: "lazy IF",
    },
    { src: "SUM(1,2,3)", expected: VNum(6.0), note: "内置 SUM", },
    { src: "LEN(\"abcd\")", expected: VNum(4.0), note: "内置 LEN", },
  ]
}

///|
/// 错误向量（INV-F5 可区分错误）
pub fn diff_vectors_err() -> Array[VecErr] {
  [
    { src: "missing + 1", err: EUndefinedVar("missing"), },
    { src: "maybe.name", err: EUndefinedVar("maybe"), },
    { src: "nil.name", err: EUnpopulatedAccess("name"), },
    { src: "NOPE(1)", err: EBadCallTarget("NOPE"), },
    { src: "1 < \"a\"", err: EBadOperand("nan-compare"), },
  ]
}

///|
/// 表驱动比对：全部正向向量与预期一致
test "差分向量：12 条正向全过" {
  let env = Env::of([])
  for v in diff_vectors_ok() {
    let got = eval_source(v.src, env) catch { _ => VUndef }
    assert_eq(got, v.expected)
  }
}

///|
/// 表驱动比对：错误向量可区分命中
test "差分向量：错误路径可区分" {
  let env = Env::of([("nil", VNull)])
  for v in diff_vectors_err() {
    let outcome : Result[Value, EvalError] = Ok(eval_source(v.src, env)) catch {
      e => Err(e)
    }
    match outcome {
      Err(got) => assert_eq(got, v.err)
      Ok(_) => fail("expected raise: \{v.src}")
    }
  }
}

///|
test "词法：非法字符与未闭合串显式 raise" {
  let bad_char : Result[Array[Tok], Error] = Ok(lex("1 @ 2")) catch {
    e => Err(e)
  }
  assert_true(bad_char is Err(_))
  let unterminated : Result[Array[Tok], Error] = Ok(lex("\"oops")) catch {
    e => Err(e)
  }
  assert_true(unterminated is Err(_))
}

///|
test "优先级与结合性" {
  let env = Env::of([])
  assert_eq(eval_source("1+2*3", env), VNum(7.0))
  assert_eq(eval_source("10-4-3", env), VNum(3.0))
  // 三元右嵌套：a ? b : (c ? d : e)
  let env2 = Env::of([
    ("a", VBool(false)),
    ("c", VBool(true)),
    ("d", VStr("D")),
    ("e", VStr("E")),
  ])
  assert_eq(eval_source("a ? \"B\" : c ? d : e", env2), VStr("D"))
}

///|
test "数值提升：null+1 / \"3\"*\"4\" / true+1 / 1/0 / -undefined" {
  let env = Env::of([])
  assert_eq(eval_source("null+1", env), VNum(1.0))
  assert_eq(eval_source("\"3\"*\"4\"", env), VNum(12.0))
  assert_eq(eval_source("true+1", env), VNum(2.0))
  let inf = eval_source("1/0", env)
  assert_eq(inf, VNum(1.0 / 0.0))
  assert_eq(eval_source("1/0 > 0", env), VBool(true))
  // -undefined 是 NaN，NaN != 0
  assert_eq(eval_source("-undefined + 0 != 0", env), VBool(true))
}

///|
test "短路返回左值" {
  let env = Env::of([])
  assert_eq(eval_source("0&&1", env), VNum(0.0))
  assert_eq(eval_source("\"a\"||\"b\"", env), VStr("a"))
  assert_eq(eval_source("false||\"b\"", env), VStr("b"))
}

///|
test "双空语义" {
  let env = Env::of([])
  assert_eq(eval_source("null==undefined", env), VBool(true))
  assert_eq(eval_source("0??\"d\"", env), VNum(0.0))
  assert_eq(eval_source("undefined??\"d\"", env), VStr("d"))
}

///|
test "成员访问：optional 链、未 populated 抛错、缺属性 undefined" {
  let env = Env::of([("maybe", VObj([("name", VStr("n1"))])), ("nil", VNull)])
  assert_eq(eval_source("maybe?.name", env), VStr("n1"))
  assert_eq(eval_source("nil?.name", env), VUndef)
  assert_eq(eval_source("maybe.missing", env), VUndef)
  let outcome : Result[Value, EvalError] = Ok(eval_source("nil.name", env)) catch {
    e => Err(e)
  }
  assert_true(outcome is Err(_))
}

///|
test "作用域变量与未定义变量" {
  let env = Env::of([("count", VNum(3.0))])
  assert_eq(eval_source("count + 1", env), VNum(4.0))
  let outcome : Result[Value, EvalError] = Ok(eval_source("ghost + 1", env)) catch {
    e => Err(e)
  }
  match outcome {
    Err(EUndefinedVar(name)) => assert_eq(name, "ghost")
    _ => fail("expected EUndefinedVar")
  }
}

///|
test "内置函数含 lazy IF" {
  let env = Env::of([])
  // ghost 未定义也不报错：未选分支不求值
  assert_eq(eval_source("IF(false, ghost, \"lazy-ok\")", env), VStr("lazy-ok"))
  assert_eq(eval_source("IF(true, \"yes\", ghost)", env), VStr("yes"))
  assert_eq(eval_source("SUM(1, 2, 3)", env), VNum(6.0))
  assert_eq(eval_source("LEN(\"abcd\")", env), VNum(4.0))
}

///|
test "解析/词法错误穿透入口" {
  let p1 : Result[Value, Error] = Ok(eval_source("1 +", Env::of([]))) catch {
    e => Err(e)
  }
  assert_true(p1 is Err(_))
  let p2 : Result[Value, Error] = Ok(eval_source("\"unterminated", Env::of([]))) catch {
    e => Err(e)
  }
  assert_true(p2 is Err(_))
}
