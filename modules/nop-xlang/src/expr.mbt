/// WI28 原型提升（INV 承袭）：AST → enum VM，值域收敛 nop-core `Value`。
/// 节点集/错误族承袭 WI16 scratch 的投影面（不自行再发明）+ 树遍历求值器
/// （参照实现，W-2 对照物）。
/// 值域收敛注记（module-map §4 方案①，INV-L6）：本地 `Value` 定义已删除，
/// 绑定值/运算结果统一为 `@vae.Value`；JS `VUndef` 合一进 `VNull`、
/// `VObj(assoc)` → `VMap`、`VNum(Double)` → `VInt`/`VDec`（字面量 `dec_parse`）；
/// JS truthiness 规则原样保留（§4 truthiness 保留声明）；算术按 §4 算术收敛
/// 语义声明：拼接分支本地实现，数值分支走 `value_add`/`dec_*`，非数值操作数
/// → 求值错误（不做 JS `Number()` 强转），除零 → `EDivZero`（Infinity 不可表示）。

///|
/// 值域别名（包内 using）：`Value`/`Dec` 即 `@vae.Value`/`@vae.Dec`，
/// 不私定第二套值表示（§4 方案①收敛的唯一值域）。
using @vae {type Value}

///|
/// enum AST：Expr 变体集承袭 WI16 scratch（ast.ts FormulaAstNode 投影子集）。
/// ENum 承载数字字面量文本：求值面按 §4 映射表经 dec_parse 收敛为
/// `VInt`（无小数点）/`VDec`（带小数点），不再经 JS double。
#derive(Eq, Debug)
pub(all) enum Expr {
  ENum(String) // Literal(number)——字面量文本，dec_parse 收敛
  EStr(String) // Literal(string)
  EBool(Bool) // Literal(true/false)
  ENull // Literal(null)
  EUndefLit // Literal(undefined)——VUndef 合一后求值层即 VNull（§4 映射表）
  EVar(String) // Identifier
  EUn(String, Expr) // UnaryExpression：! - +
  EBin(String, Expr, Expr) // BinaryExpression
  ELog(String, Expr, Expr) // LogicalExpression（&& || and or）
  ECoalesce(Expr, Expr) // NullCoalesceExpression ??
  ETernary(Expr, Expr, Expr) // ConditionalExpression ?:
  EMember(Expr, String, Bool) // MemberExpression(object, property, optional)
  ECall(String, Array[Expr]) // CallExpression（样例收窄：callee 仅限标识符→内置函数）
  EList(Array[Expr]) // ArrayLiteral `[...]`（WI7 gen 通道面：冻结 tpl-text.xpl `${[1,2]}`——求值收敛 VList）
}

///|
/// 求值错误族：与树遍历形态完全对齐（W-4；定位字段保留 = prop 名，W-3）。
/// EDivZero 为 §4 算术收敛语义新增：除零 → 求值错误（JS Infinity 不进 nop 投影）。
#derive(Eq, Debug)
pub(all) suberror EvalError {
  EUndefinedVar(String) // evaluator.ts:388-392 onUndefinedVariable 路径
  EUnpopulatedAccess(String) // UnpopulatedScopeAccessError（非 optional 链 null 成员访问）
  EBadCallTarget(String) // 'Call target is not a function'
  EBadOperand(String) // 'Binary ... requires primitive operands'（含非数值算术/除零外的非法操作数）
  EDivZero(String) // §4：除零 → 求值错误，Infinity 不可表示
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
/// JS truthiness 保留声明（§4）：false/数值零/""/null 为假，列表/映射为真；
/// 收敛的是值的表示与运算结果类型，不是分支判定语义。
fn truthy(v : Value) -> Bool {
  match v {
    VNull => false
    VBool(b) => b
    VInt(i) => i != 0L
    VDec(d) => d.unscaled != 0L
    VStr(s) => s != ""
    VList(_) | VMap(_) => true
  }
}

///|
/// 数字字面量收敛（§4 映射表）：dec_parse → 无小数点 VInt / 带小数点 VDec；
/// 非法字面量 → 求值错误（JS double 溢出/精度面不进 nop 投影）
fn num_literal(s : String) -> Value raise EvalError {
  match @vae.dec_parse(s) {
    Some(d) => if d.scale == 0 { VInt(d.unscaled) } else { VDec(d) }
    None => raise EBadOperand("bad number literal " + s)
  }
}

///|
/// 字符串投影（拼接分支载体，§4 算术收敛语义）：收敛值域各变体的显示文本
fn to_disp(v : Value) -> String {
  match v {
    VNull => "null"
    VBool(b) => if b { "true" } else { "false" }
    VInt(i) => i.to_string()
    VDec(d) => @vae.dec_to_string(d)
    VStr(s) => s
    VList(_) | VMap(_) => "[object]"
  }
}

///|
/// Dec 结果投影回值域（§4）：scale=0 → VInt，否则 VDec
fn dec_to_value(d : @vae.Dec) -> Value {
  if d.scale == 0 {
    VInt(d.unscaled)
  } else {
    VDec(d)
  }
}

///|
/// 数值操作数对（§4 算术收敛语义）：任一侧非数值 → EBadOperand（无 JS 强转）
fn dec_pair(l : Value, r : Value) -> (@vae.Dec, @vae.Dec) raise EvalError {
  match (@vae.to_dec(l), @vae.to_dec(r)) {
    (Some(a), Some(b)) => (a, b)
    _ => raise EBadOperand("non-numeric operand")
  }
}

///|
/// 除零判定（§4）：VInt(0) 或 unscaled=0 的 VDec
fn is_zero_v(v : Value) -> Bool {
  match v {
    VInt(i) => i == 0L
    VDec(d) => d.unscaled == 0L
    _ => false
  }
}

///|
/// 收敛 `+` 语义（OpConcat/OpAdd 共用载体，§4）：任一操作数为 VStr → 拼接分支
/// 本地实现；否则数值分支走 value_add，None（非数值操作数）→ EBadOperand
fn plus_values(l : Value, r : Value) -> Value raise EvalError {
  match (l, r) {
    (VStr(_), _) | (_, VStr(_)) => VStr(to_disp(l) + to_disp(r))
    _ =>
      match @vae.value_add(l, r) {
        Some(v) => v
        None => raise EBadOperand("non-numeric operand")
      }
  }
}

///|
/// 成员读取（§4 映射表）：VNull base → optional 链 VNull / 非 optional
/// EUnpopulatedAccess（定位字段 = prop 名，W-3）；缺属性/原始类型成员 → VNull
/// （JS undefined 缺属性结果经 VUndef→VNull 合一投影）
fn member_get(
  base : Value,
  prop : String,
  optional : Bool,
) -> Value raise EvalError {
  match base {
    VNull => if optional { VNull } else { raise EUnpopulatedAccess(prop) }
    VMap(m) =>
      match m.get(prop) {
        Some(v) => v
        None => VNull
      }
    _ => VNull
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
/// SUM 数值折叠（§4）：VInt(0) 起步走 value_add，非数值元素 → EBadOperand
fn sum_values(items : Array[Value]) -> Value raise EvalError {
  let mut acc : Value = VInt(0L)
  for it in items {
    match @vae.value_add(acc, it) {
      Some(v) => acc = v
      None => raise EBadOperand("SUM requires numeric operands")
    }
  }
  acc
}

///|
/// 树遍历求值（参照实现，W-2 对照物）：与收敛后 nop 值语义一一对应
pub fn eval(e : Expr, env : Env) -> Value raise EvalError {
  match e {
    ENum(s) => num_literal(s)
    EStr(s) => VStr(s)
    EBool(b) => VBool(b)
    ENull => VNull
    EUndefLit => VNull // §4 映射表：VUndef→VNull 合一
    EVar(name) =>
      match env.vars.get(name) {
        Some(v) => v
        None => raise EUndefinedVar(name)
      }
    EUn(op, a) => {
      let v = eval(a, env)
      match op {
        "!" => VBool(!truthy(v))
        "-" =>
          // §4 一元语义：仅数值操作数，定点取负
          match v {
            VInt(i) => VInt(-i)
            VDec(d) =>
              VDec(@vae.Dec::{ unscaled: -d.unscaled, scale: d.scale, })
            _ => raise EBadOperand("unary - requires numeric operand")
          }
        "+" =>
          match @vae.to_dec(v) {
            Some(_) => v
            None => raise EBadOperand("unary + requires numeric operand")
          }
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
      // left ?? right：nullish 即 VNull（VUndef 已合一，§4）
      let lv = eval(l, env)
      match lv {
        VNull => eval(r, env)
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
          // 列表参数展平后数值折叠（§4：非数值 → 求值错误，无 JS 强转）
          let flat : Array[Value] = []
          for a in args {
            match eval(a, env) {
              VList(items) =>
                for it in items {
                  flat.push(it)
                }
              v => flat.push(v)
            }
          }
          sum_values(flat)
        }
        Some(BLen) => {
          let v = eval(args[0], env)
          VInt(to_disp(v).length().to_int64())
        }
        None => raise EBadCallTarget(name)
      }
    EList(items) => {
      // 数组字面量 → VList（WI7：元素逐项求值；嵌套 list 经递归自然收敛）。
      let vals : Array[@vae.Value] = []
      for it in items {
        vals.push(eval(it, env))
      }
      VList(vals)
    }
  }
}

///|
/// 二元运算收敛语义分派（§4 算术收敛语义声明）
fn apply_bin(op : String, l : Value, r : Value) -> Value raise EvalError {
  match (l, r) {
    (VList(_), _) | (_, VList(_)) | (VMap(_), _) | (_, VMap(_)) =>
      match op {
        "==" | "===" => return VBool(@vae.value_eq(l, r))
        "!=" | "!==" => return VBool(!@vae.value_eq(l, r))
        _ => raise EBadOperand(op)
      }
    _ => ()
  }
  match op {
    "+" => plus_values(l, r)
    "-" => {
      let (a, b) = dec_pair(l, r)
      dec_to_value(@vae.dec_sub(a, b))
    }
    "*" => {
      let (a, b) = dec_pair(l, r)
      dec_to_value(@vae.dec_mul(a, b))
    }
    "/" =>
      // §4：除零 → EDivZero（Infinity 不可表示）；Int 截断除，含 Dec → dec_div
      if is_zero_v(r) {
        raise EDivZero(op)
      } else {
        match (l, r) {
          (VInt(x), VInt(y)) => VInt(x / y)
          _ => {
            let (a, b) = dec_pair(l, r)
            VDec(@vae.dec_div(a, b, scale=12))
          }
        }
      }
    "%" =>
      // §4：两侧 VInt → 截断取余；除零 → EDivZero；含 VDec/非数值 → EBadOperand
      match (l, r) {
        (VInt(x), VInt(y)) =>
          if y == 0L {
            raise EDivZero(op)
          } else {
            VInt(x % y)
          }
        _ => raise EBadOperand(op)
      }
    "<" | "<=" | ">" | ">=" =>
      // 比较走 value_compare（string-string 字典序为其自身语义）；None → 错误
      match @vae.value_compare(l, r) {
        Some(c) =>
          VBool(
            match op {
              "<" => c < 0
              "<=" => c <= 0
              ">" => c > 0
              _ => c >= 0
            },
          )
        None => raise EBadOperand(op)
      }
    "==" | "===" => VBool(@vae.value_eq(l, r))
    "!=" | "!==" => VBool(!@vae.value_eq(l, r))
    _ => raise EBadOperand("unsupported binary " + op)
  }
}
