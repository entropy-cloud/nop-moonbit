/// WI28 原型：AST → enum VM。本文件承载 WI16 scratch（_tmp/expression-compiler-scratch/）
/// 的节点集/值域/错误族承袭面（不自行再发明）+ 树遍历求值器（参照实现，W-2 对照物）。

///|
/// enum AST：Expr 变体集承袭 WI16 scratch（ast.ts FormulaAstNode 投影子集）
#derive(Eq, Debug)
pub(all) enum Expr {
  ENum(Double) // Literal(number)
  EStr(String) // Literal(string)
  EBool(Bool) // Literal(true/false)
  ENull // Literal(null)
  EUndefLit // Literal(undefined)——与 null 在求值层以 VUndef/VNull 区分
  EVar(String) // Identifier
  EUn(String, Expr) // UnaryExpression：! - +
  EBin(String, Expr, Expr) // BinaryExpression
  ELog(String, Expr, Expr) // LogicalExpression（&& || and or）
  ECoalesce(Expr, Expr) // NullCoalesceExpression ??
  ETernary(Expr, Expr, Expr) // ConditionalExpression ?:
  EMember(Expr, String, Bool) // MemberExpression(object, property, optional)
  ECall(String, Array[Expr]) // CallExpression（样例收窄：callee 仅限标识符→内置函数）
}

///|
/// 值域：VNull·VUndef·VBool·VNum·VStr·VList·VObj（承袭 WI16 scratch，JS 语义）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VUndef
  VBool(Bool)
  VNum(Double)
  VStr(String)
  VList(Array[Value])
  VObj(Array[(String, Value)]) // 对象/作用域嵌套记录的最小载体
}

///|
/// 求值错误族：与树遍历形态完全对齐（W-4；定位字段保留 = prop 名，W-3）
#derive(Eq, Debug)
pub(all) suberror EvalError {
  EUndefinedVar(String) // evaluator.ts:388-392 onUndefinedVariable 路径
  EUnpopulatedAccess(String) // UnpopulatedScopeAccessError（非 optional 链 null 成员访问）
  EBadCallTarget(String) // 'Call target is not a function'
  EBadOperand(String) // 'Binary ... requires primitive operands'
}

///|
/// 求值环境：作用域变量表（scope.ts EvalContext.resolve 的最小面）
pub(all) struct Env {
  vars : Map[String, Value]
}

///|
pub fn Env::from_array(entries : Array[(String, Value)]) -> Env {
  let m : Map[String, Value] = Map::from_array([])
  for e in entries {
    m.set(e.0, e.1)
  }
  { vars: m, }
}

///|
/// JS truthiness：false/0/""/null/undefined/NaN 为假
fn truthy(v : Value) -> Bool {
  match v {
    VNull | VUndef => false
    VBool(b) => b
    VNum(n) => n != 0.0 && !n.is_nan()
    VStr(s) => s != ""
    VList(_) | VObj(_) => true
  }
}

///|
fn is_ws(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r'
}

///|
fn is_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
/// JS Number(value) 提升规则：Number(null)=0、Number(undefined)=NaN、
/// Number("")=0、非法串 NaN
fn to_num(v : Value) -> Double {
  match v {
    VNull => 0.0
    VUndef => 0.0 / 0.0
    VBool(b) => if b { 1.0 } else { 0.0 }
    VNum(n) => n
    VStr(s) => {
      let t = str_trim(s)
      if t == "" {
        0.0
      } else {
        match parse_double(t) {
          Some(n) => n
          None => 0.0 / 0.0
        }
      }
    }
    VList(_) | VObj(_) => 0.0 / 0.0
  }
}

///|
fn str_trim(s : String) -> String {
  let n = s.length()
  let mut lo = 0
  let mut hi = n
  while lo < hi && is_ws(s.get_char(lo).unwrap()) {
    lo += 1
  }
  while hi > lo && is_ws(s.get_char(hi - 1).unwrap()) {
    hi -= 1
  }
  s[lo:hi].to_owned()
}

///|
/// customEquals 子集：== 与 === 同义；null/undefined 互等；同类型内比较；其余 false
fn value_eq(l : Value, r : Value) -> Bool {
  match (l, r) {
    (VNull, VNull) | (VNull, VUndef) | (VUndef, VNull) | (VUndef, VUndef) =>
      true
    (VBool(a), VBool(b)) => a == b
    (VNum(a), VNum(b)) => a == b
    (VStr(a), VStr(b)) => a == b
    _ => false
  }
}

///|
/// String(value) 投影：任一操作数为 string 时 JS `+` 的拼接语义
fn to_disp(v : Value) -> String {
  match v {
    VNull => "null"
    VUndef => "undefined"
    VBool(b) => if b { "true" } else { "false" }
    VNum(n) => num_to_string(n)
    VStr(s) => s
    VList(_) | VObj(_) => "[object]"
  }
}

///|
/// JS Number→String 投影：整数值不带小数点
fn num_to_string(n : Double) -> String {
  if n == n.floor() && n.abs() < 1.0e15 {
    n.to_int64().to_string()
  } else {
    n.to_string()
  }
}

///|
/// 手写十进制折叠：整部位与小数位分别累加（样例面：无指数形式）
fn parse_double(s : String) -> Double? {
  let mut seen_dot = false
  let mut seen_digit = false
  let mut int_part : Double = 0.0
  let mut frac_part : Double = 0.0
  let mut frac_scale : Double = 1.0
  let mut in_frac = false
  for i in 0..<s.length() {
    let c = s.get_char(i).unwrap()
    if is_digit(c) {
      seen_digit = true
      let d = (c.to_int() - 48).to_double()
      if in_frac {
        frac_scale = frac_scale * 10.0
        frac_part = frac_part * 10.0 + d
      } else {
        int_part = int_part * 10.0 + d
      }
    } else if c == '.' && !seen_dot {
      seen_dot = true
      in_frac = true
    } else {
      return None
    }
  }
  if !seen_digit {
    return None
  }
  Some(int_part + frac_part / frac_scale)
}

///|
/// JS `+` 语义：任一操作数为 string 时拼接，否则数值相加（Concat 指令语义面）
fn js_plus(l : Value, r : Value) -> Value {
  match (l, r) {
    (VStr(_), _) | (_, VStr(_)) => VStr(to_disp(l) + to_disp(r))
    _ => VNum(to_num(l) + to_num(r))
  }
}

///|
/// 比较运算：string-string 字典序，否则数值比较
fn compare_values(op : String, l : Value, r : Value) -> Value {
  match (l, r) {
    (VStr(a), VStr(b)) =>
      VBool(
        match op {
          "<" => a < b
          "<=" => a <= b
          ">" => a > b
          _ => a >= b
        },
      )
    _ => {
      let ln = to_num(l)
      let rn = to_num(r)
      VBool(
        match op {
          "<" => ln < rn
          "<=" => ln <= rn
          ">" => ln > rn
          _ => ln >= rn
        },
      )
    }
  }
}

///|
/// 成员读取：null/undefined base → optional 链 undefined / 非 optional
/// EUnpopulatedAccess（定位字段 = prop 名，W-3）；缺属性/原始类型成员 → undefined
fn member_get(
  base : Value,
  prop : String,
  optional : Bool,
) -> Value raise EvalError {
  match base {
    VNull | VUndef =>
      if optional {
        VUndef
      } else {
        raise EUnpopulatedAccess(prop)
      }
    VObj(entries) => {
      let mut found : Value? = None
      for entry in entries {
        if entry.0 == prop {
          found = Some(entry.1)
          break
        }
      }
      match found {
        Some(v) => v
        None => VUndef
      }
    }
    _ => VUndef
  }
}

///|
/// 内置函数小表（IF lazy + SUM + LEN）
pub(all) enum Builtin {
  BIf
  BSum
  BLen
}

///|
fn lookup_builtin(name : String) -> Builtin? {
  match name {
    "IF" => Some(BIf)
    "SUM" => Some(BSum)
    "LEN" => Some(BLen)
    _ => None
  }
}

///|
/// 树遍历求值（参照实现，W-2 对照物）：与 evaluator.ts 语义子集一一对应
pub fn eval(e : Expr, env : Env) -> Value raise EvalError {
  match e {
    ENum(n) => VNum(n)
    EStr(s) => VStr(s)
    EBool(b) => VBool(b)
    ENull => VNull
    EUndefLit => VUndef
    EVar(name) =>
      match env.vars.get(name) {
        Some(v) => v
        None => raise EUndefinedVar(name)
      }
    EUn(op, a) => {
      let v = eval(a, env)
      match op {
        "!" => VBool(!truthy(v))
        "-" => VNum(-to_num(v))
        "+" => VNum(to_num(v))
        _ => raise EBadOperand("unsupported unary " + op)
      }
    }
    EBin(op, l, r) => {
      // 二元运算两侧都先求值（无短路）——短路只属于 Logical / 三元 / ?? / IF
      let lv = eval(l, env)
      let rv = eval(r, env)
      apply_bin(op, lv, rv)
    }
    ELog(op, l, r) => {
      // 短路求值：&& 左假返回左值，|| 左真返回左值（值返回语义，非布尔化）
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
    ECoalesce(l, r) => {
      // left ?? right：null/undefined 穿透
      let lv = eval(l, env)
      match lv {
        VNull | VUndef => eval(r, env)
        _ => lv
      }
    }
    ETernary(t, c, a) =>
      if truthy(eval(t, env)) {
        eval(c, env)
      } else {
        eval(a, env)
      }
    EMember(obj, prop, optional) => member_get(eval(obj, env), prop, optional)
    ECall(name, args) =>
      // 内置函数分派（IF lazy：未选中分支不求值）
      match lookup_builtin(name) {
        Some(BIf) => {
          if args.length() < 2 {
            raise EBadCallTarget("IF requires 2+ arguments")
          }
          if truthy(eval(args[0], env)) {
            eval(args[1], env)
          } else if args.length() >= 3 {
            eval(args[2], env)
          } else {
            VNull
          }
        }
        Some(BSum) => {
          let mut acc : Double = 0.0
          for a in args {
            let v = eval(a, env)
            match v {
              VList(items) =>
                for it in items {
                  acc = acc + to_num(it)
                }
              _ => acc = acc + to_num(v)
            }
          }
          VNum(acc)
        }
        Some(BLen) => {
          let v = eval(args[0], env)
          VNum(to_disp(v).length().to_double())
        }
        None => raise EBadCallTarget(name)
      }
  }
}

///|
fn apply_bin(op : String, l : Value, r : Value) -> Value raise EvalError {
  match (l, r) {
    (VList(_), _) | (_, VList(_)) | (VObj(_), _) | (_, VObj(_)) =>
      match op {
        "==" | "===" => return VBool(value_eq(l, r))
        "!=" | "!==" => return VBool(!value_eq(l, r))
        _ => raise EBadOperand(op)
      }
    _ => ()
  }
  match op {
    "+" => js_plus(l, r)
    "-" => VNum(to_num(l) - to_num(r))
    "*" => VNum(to_num(l) * to_num(r))
    "/" => VNum(to_num(l) / to_num(r)) // JS 语义：1/0=Infinity，无除零错误
    "%" => VNum(to_num(l) % to_num(r))
    "<" | "<=" | ">" | ">=" => compare_values(op, l, r)
    "==" | "===" => VBool(value_eq(l, r))
    "!=" | "!==" => VBool(!value_eq(l, r))
    _ => raise EBadOperand("unsupported binary " + op)
  }
}
