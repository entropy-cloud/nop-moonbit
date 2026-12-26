/// porting_verify/test_migration — 07-porting-difficulties/nop-chaos-flux/05-test-migration.md §5
/// [V] 验证包：compileNode 求值 + 静态折叠 + 模板编译容错 + golden 向量 + 断言三件套（最小实现）。
/// 向量溯源：flux-formula template-exec.test.ts / formula-compiler.test.ts 的静态取证向量（V1–V4、E1、F1/F2）。

///|
/// 值域（Value 叶子投影；nullish 双显式变体）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VUndef
  VNum(Double)
  VStr(String)
}

///|
/// 错误分类（evaluator.ts 异常通道 → checked error）
#derive(Eq, Debug)
pub(all) suberror EvalError {
  EUndefinedVar(String)
  EUnpopulatedAccess(String)
}

///|
/// 表达式子集（compileNode 求值向量覆盖面）：字面量/变量/+/??/成员
#derive(Eq, Debug)
pub(all) enum Expr {
  ENum(Double)
  EStr(String)
  EVar(String)
  EAdd(Expr, Expr)
  ECoalesce(Expr, Expr)
  EMember(Expr, String, Bool)
}

///|
/// compileNode 节点模型：static/expression/template 三类 + 静态折叠值
pub(all) enum TplNode {
  NStatic(String)
  NExpr(Expr, Value?)
  NTemplate(Array[TplNode])
}

///|
#derive(Eq, Debug)
pub(all) suberror TestFailed {
  TestFailed(String)
}

///|
#derive(Eq, Debug)
pub(all) suberror ParseErr {
  ParseErr(String)
}

///|
priv struct Lexer {
  src : String
  mut pos : Int32
}

///|
fn Lexer::peek_char(self : Lexer) -> Char? {
  self.src.get_char(self.pos)
}

///|
fn parse_expr_text(text : String) -> Expr raise {
  let lx = Lexer::{ src: text, pos: 0, }
  let e = parse_coalesce(lx)
  if lx.pos < lx.src.length() {
    raise ParseErr("trailing")
  }
  e
}

///|
fn parse_coalesce(lx : Lexer) -> Expr raise {
  let left = parse_add(lx)
  skip_spaces(lx)
  if lx.peek_char() is Some('?') {
    let c1 = lx.src.get_char(lx.pos + 1)
    if c1 is Some('?') {
      lx.pos += 2
      return ECoalesce(left, parse_coalesce(lx))
    }
  }
  left
}

///|
fn skip_spaces(lx : Lexer) -> Unit {
  while lx.pos < lx.src.length() {
    match lx.peek_char() {
      Some(' ') => lx.pos += 1
      _ => break
    }
  }
}

///|
fn parse_add(lx : Lexer) -> Expr raise {
  let mut left = parse_member(lx)
  while true {
    skip_spaces(lx)
    match lx.peek_char() {
      Some('+') => {
        lx.pos += 1
        left = EAdd(left, parse_member(lx))
      }
      _ => break
    }
  }
  left
}

///|
fn parse_member(lx : Lexer) -> Expr raise {
  let mut e = parse_primary(lx)
  while true {
    skip_spaces(lx)
    match lx.peek_char() {
      Some('.') => {
        lx.pos += 1
        skip_spaces(lx)
        let name = parse_ident_text(lx)
        e = EMember(e, name, false)
      }
      Some('?') =>
        if lx.src.get_char(lx.pos + 1) is Some('.') {
          lx.pos += 2
          skip_spaces(lx)
          let name = parse_ident_text(lx)
          e = EMember(e, name, true)
        } else {
          break
        }
      _ => break
    }
  }
  e
}

///|
fn parse_ident_text(lx : Lexer) -> String raise {
  let start = lx.pos
  while lx.pos < lx.src.length() {
    match lx.peek_char() {
      Some(c) =>
        if (c >= 'a' && c <= 'z') ||
          (c >= 'A' && c <= 'Z') ||
          (c >= '0' && c <= '9') ||
          c == '_' {
          lx.pos += 1
        } else {
          break
        }
      None => break
    }
  }
  if lx.pos == start {
    raise ParseErr("ident")
  }
  lx.src[start:lx.pos].to_owned()
}

///|
fn parse_primary(lx : Lexer) -> Expr raise {
  skip_spaces(lx)
  match lx.peek_char() {
    Some('"') => {
      lx.pos += 1
      let start = lx.pos
      while lx.pos < lx.src.length() {
        match lx.peek_char() {
          Some('"') => {
            let s = lx.src[start:lx.pos].to_owned()
            lx.pos += 1
            return EStr(s)
          }
          _ => lx.pos += 1
        }
      }
      raise ParseErr("unterminated")
    }
    Some(c) =>
      if c >= '0' && c <= '9' {
        let start = lx.pos
        let mut seen_dot = false
        while lx.pos < lx.src.length() {
          match lx.peek_char() {
            Some(d) =>
              if d >= '0' && d <= '9' {
                lx.pos += 1
              } else if d == '.' && !seen_dot {
                seen_dot = true
                lx.pos += 1
              } else {
                break
              }
            None => break
          }
        }
        match parse_double(lx.src[start:lx.pos].to_owned()) {
          Some(d) => ENum(d)
          None => raise ParseErr("num")
        }
      } else if (c >= 'a' && c <= 'z') ||
        (c >= 'A' && c <= 'Z') ||
        c == '_' ||
        c == '$' {
        EVar(parse_ident_text(lx))
      } else {
        raise ParseErr("primary")
      }
    None => raise ParseErr("eof")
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
/// 静态折叠：常数表达式在编译期折叠为值（≙ static-eval）
fn try_fold(e : Expr) -> Value? {
  match e {
    ENum(d) => Some(VNum(d))
    EStr(s) => Some(VStr(s))
    EAdd(l, r) =>
      match (try_fold(l), try_fold(r)) {
        (Some(VNum(a)), Some(VNum(b))) => Some(VNum(a + b))
        (Some(VStr(a)), Some(VStr(b))) => Some(VStr(a + b))
        _ => None
      }
    _ => None
  }
}

///|
/// compile_template：不抛错，失败回显 NStatic(src)
pub fn compile_template(src : String) -> TplNode {
  let nodes : Array[TplNode] = []
  let mut text_start = 0
  let mut i = 0
  let n = src.length()
  let mut ok = true
  while i < n {
    let c = src.get_char(i)
    if c == Some('$') && src.get_char(i + 1) == Some('{') {
      if i > text_start {
        nodes.push(NStatic(src[text_start:i].to_owned()))
      }
      let mut j = i + 2
      while j < n && src.get_char(j) != Some('}') {
        j += 1
      }
      if j >= n {
        ok = false // F1/F2：未闭合 → 编译失败降级
        break
      }
      let expr_text = src[i + 2:j].to_owned()
      match (Ok(parse_expr_text(expr_text)) catch { e => Err(e) }) {
        Ok(e) =>
          match try_fold(e) {
            Some(v) => nodes.push(NExpr(e, Some(v)))
            None => nodes.push(NExpr(e, None))
          }
        Err(_) => {
          ok = false
          break
        }
      }
      i = j + 1
      text_start = i
    } else {
      i += 1
    }
  }
  if !ok {
    return NStatic(src)
  }
  if text_start < n {
    nodes.push(NStatic(src[text_start:n].to_owned()))
  }
  if nodes.length() == 1 {
    match nodes[0] {
      NStatic(t) => return NStatic(t)
      NExpr(e, f) => return NExpr(e, f)
      NTemplate(_) => ()
    }
  }
  NTemplate(nodes)
}

///|
pub struct ScopeItem {
  name : String
  value : Value
}

///|
pub struct Env {
  vars : Map[String, Value]
}

///|
pub fn Env::of(items : Array[ScopeItem]) -> Env {
  let m : Map[String, Value] = Map([])
  for it in items {
    m[it.name] = it.value
  }
  { vars: m, }
}

///|
/// 字符串语义投影：undefined/null 段投影为空串（V2 偏差标注落点）
pub fn to_disp(v : Value) -> String {
  match v {
    VNull | VUndef => ""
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
  }
}

///|
/// eval_node：NStatic → VStr；NExpr → 求值；NTemplate → to_disp 拼接
pub fn eval_node(n : TplNode, env : Env) -> Value raise EvalError {
  match n {
    NStatic(t) => VStr(t)
    NExpr(e, _) => eval_expr(e, env)
    NTemplate(parts) => {
      let out = StringBuilder()
      for p in parts {
        out.write_string(to_disp(eval_node(p, env)))
      }
      VStr(out.to_string())
    }
  }
}

///|
pub fn eval_expr(e : Expr, env : Env) -> Value raise EvalError {
  match e {
    ENum(d) => VNum(d)
    EStr(s) => VStr(s)
    EVar(name) =>
      // 模板求值语义：未定义变量投影 VUndef（渲染为空串；`??` 兜底可达）
      match env.vars.get(name) {
        Some(v) => v
        None => VUndef
      }
    EAdd(l, r) => {
      let lv = eval_expr(l, env)
      let rv = eval_expr(r, env)
      match (lv, rv) {
        (VNum(a), VNum(b)) => VNum(a + b)
        (VStr(a), VStr(b)) => VStr(a + b)
        _ => raise EUndefinedVar("+")
      }
    }
    ECoalesce(l, r) =>
      match eval_expr(l, env) {
        VNull | VUndef => eval_expr(r, env)
        v => v
      }
    EMember(obj, prop, optional) =>
      match eval_expr(obj, env) {
        VNull | VUndef =>
          if optional {
            VUndef
          } else {
            raise EUnpopulatedAccess(prop)
          }
        _ => VUndef // 值域无对象变体：非 nullish 值的成员访问投影 undefined
      }
  }
}

///|
/// golden 向量（{ src, scope, expected, note }；note = 三类偏差标注落点）
pub(all) struct VecOk {
  src : String
  scope : Array[ScopeItem]
  expected : Value
  note : String
}

///|
pub(all) struct VecErr {
  src : String
  scope : Array[ScopeItem]
  err : EvalError
  note : String
}

///|
/// 4 条正向（含 1 条字符串语义类标注）
pub fn golden_vectors_ok() -> Array[VecOk] {
  [
    {
      src: "逾期${count}",
      scope: [{ name: "count", value: VNum(3.0), }],
      expected: VStr("逾期3"),
      note: "",
    },
    {
      src: "逾期${missing}",
      scope: [],
      expected: VStr("逾期"),
      note: "字符串语义类：undefined/null 段投影为空串（to_disp 单点投影）",
    },
    { src: "${1 + 2}", scope: [], expected: VNum(3.0), note: "静态折叠", },
    {
      src: "${missing ?? 0}",
      scope: [],
      expected: VNum(0.0),
      note: "coalesce",
    },
  ]
}

///|
/// 1 条错误分类类标注
pub fn golden_vectors_err() -> Array[VecErr] {
  [
    {
      src: "${missing.other}",
      scope: [],
      err: EUnpopulatedAccess("other"),
      note: "错误分类类：TS 抛 UnpopulatedScopeAccessError → checked error",
    },
  ]
}

///|
/// 2 条编译回显（容错面）
pub fn golden_vectors_fallback() -> Array[String] {
  ["逾期${missing", "逾期${pressure.items[0].count"]
}

///|
/// 断言三件套（≙ .toBe/.toEqual / .not.toBe / .toThrow / 分类 .toThrow）
pub fn[T : Eq] eq(actual : T, expected : T) -> Unit raise {
  if !(actual == expected) {
    raise ParseErr("assert_eq failed")
  }
}

///|
pub fn[T : Eq] not_eq(actual : T, expected : T) -> Unit raise {
  if actual == expected {
    raise ParseErr("assert_not_eq failed")
  }
}

///|
pub fn throws(f : () -> Value raise EvalError) -> Unit {
  let outcome : Result[Value, EvalError] = Ok(f()) catch { _ => return }
  let _ = outcome
  abort("expected throw")
}

///|
/// 分类 .toThrow：匹配 EUnpopulatedAccess(prop)，错误构造不符即失败
pub fn throws_unpopulated(
  f : () -> Value raise EvalError,
  prop : String,
) -> Unit raise {
  let outcome : Result[Value, EvalError] = Ok(f()) catch {
    e =>
      match e {
        EvalError::EUnpopulatedAccess(p) =>
          if p == prop {
            return
          } else {
            raise ParseErr("wrong prop")
          }
        _ => raise ParseErr("wrong error kind")
      }
  }
  let _ = outcome
  raise ParseErr("no throw")
}

///|
/// 数值表示类偏差工具：NaN 禁直等，比对走谓词
pub fn is_nan_value(v : Value) -> Bool {
  match v {
    VNum(d) => d != d
    _ => false
  }
}

///|
test "V1：模板插值求值" {
  let node = compile_template("逾期${count}")
  let v = eval_node(node, Env::of([{ name: "count", value: VNum(3.0), }])) catch {
    _ => VUndef
  }
  eq(v, VStr("逾期3"))
}

///|
test "V2：nullish 段渲染为空串（字符串语义类）" {
  let node = compile_template("逾期${missing}")
  let v = eval_node(node, Env::of([])) catch { _ => VUndef }
  eq(v, VStr("逾期"))
}

///|
test "V3：常量表达式静态折叠" {
  match compile_template("${1 + 2}") {
    NExpr(_, Some(VNum(d))) => eq(VNum(d), VNum(3.0))
    _ => raise ParseErr("expected folded")
  }
  let v = eval_node(compile_template("${1 + 2}"), Env::of([])) catch {
    _ => VUndef
  }
  eq(v, VNum(3.0))
}

///|
test "V4：?? 兜底" {
  let v = eval_node(compile_template("${missing ?? 0}"), Env::of([])) catch {
    _ => VUndef
  }
  eq(v, VNum(0.0))
}

///|
test "E1：未 populated 成员访问分类抛错（错误分类类）" {
  let node = compile_template("${missing.other}")
  throws_unpopulated(
    fn() raise EvalError { eval_node(node, Env::of([])) },
    "other",
  )
}

///|
test "F1/F2：未闭合模板编译失败降级 static 回显（容错面）" {
  for src in golden_vectors_fallback() {
    match compile_template(src) {
      NStatic(t) => eq(t, src)
      _ => raise ParseErr("expected static fallback")
    }
  }
}

///|
test "数值偏差：NaN 比对走谓词，禁直等" {
  let nan = VNum(0.0 / 0.0)
  not_eq(nan, nan) // NaN != NaN
  assert_true(is_nan_value(nan))
}

///|
test "字符串偏差：to_disp 单点投影" {
  eq(to_disp(VUndef), "")
  eq(to_disp(VNull), "")
  eq(to_disp(VNum(3.0)), "3")
}
