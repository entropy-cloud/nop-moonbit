/// WI28 原型：WI16 差分向量（26 正向 + 4 错误）的 AST 构造面。
/// 向量与 WI16 scratch `diff_vectors_ok`/`diff_vectors_err` 一一对应（src 仅作
/// 对照标注，求值走直接构造的 AST——同一棵树喂给树遍历与 VM 两台引擎对拍）。

///|
pub(all) struct VecOk {
  src : String
  ast : Expr
  expected : Value
}

///|
pub(all) struct VecErr {
  src : String
  ast : Expr
  err : EvalError
}

///|
pub fn diff_env() -> Env {
  Env::from_array([
    ("user", VObj([("name", VStr("flux"))])),
    ("missing", VUndef),
    ("maybe", VNull),
    ("count", VNum(5.0)),
  ])
}

///|
/// 正向向量 26 条：数值提升/拼接/短路/??/比较/相等/三元/成员/变量/内置函数
pub fn diff_vectors_ok() -> Array[VecOk] {
  [
    // 数值提升（Number 强转规则）
    { src: "1 + 2", ast: EBin("+", ENum(1.0), ENum(2.0)), expected: VNum(3.0), },
    { src: "null + 1", ast: EBin("+", ENull, ENum(1.0)), expected: VNum(1.0), },
    {
      src: "\"3\" * \"4\"",
      ast: EBin("*", EStr("3"), EStr("4")),
      expected: VNum(12.0),
    },
    {
      src: "true + 1",
      ast: EBin("+", EBool(true), ENum(1.0)),
      expected: VNum(2.0),
    },
    // 字符串拼接（任一操作数为 string）
    {
      src: "\"a\" + 1",
      ast: EBin("+", EStr("a"), ENum(1.0)),
      expected: VStr("a1"),
    },
    {
      src: "1 + \"a\"",
      ast: EBin("+", ENum(1.0), EStr("a")),
      expected: VStr("1a"),
    },
    // 短路求值（返回值语义，非布尔化）
    {
      src: "0 || \"fallback\"",
      ast: ELog("||", ENum(0.0), EStr("fallback")),
      expected: VStr("fallback"),
    },
    {
      src: "\"x\" && \"y\"",
      ast: ELog("&&", EStr("x"), EStr("y")),
      expected: VStr("y"),
    },
    {
      src: "false or \"via-or\"",
      ast: ELog("||", EBool(false), EStr("via-or")),
      expected: VStr("via-or"),
    },
    {
      src: "true and 42",
      ast: ELog("&&", EBool(true), ENum(42.0)),
      expected: VNum(42.0),
    },
    // null/undefined 与 ??
    {
      src: "null ?? \"d\"",
      ast: ECoalesce(ENull, EStr("d")),
      expected: VStr("d"),
    },
    {
      src: "undefined ?? \"d\"",
      ast: ECoalesce(EUndefLit, EStr("d")),
      expected: VStr("d"),
    },
    {
      src: "0 ?? \"d\"",
      ast: ECoalesce(ENum(0.0), EStr("d")),
      expected: VNum(0.0),
    },
    // 比较与相等
    {
      src: "\"a\" < \"b\"",
      ast: EBin("<", EStr("a"), EStr("b")),
      expected: VBool(true),
    },
    {
      src: "2 <= 2",
      ast: EBin("<=", ENum(2.0), ENum(2.0)),
      expected: VBool(true),
    },
    {
      src: "null == undefined",
      ast: EBin("==", ENull, EUndefLit),
      expected: VBool(true),
    },
    {
      src: "\"1\" == 1",
      ast: EBin("==", EStr("1"), ENum(1.0)),
      expected: VBool(false),
    },
    {
      src: "1 != 2",
      ast: EBin("!=", ENum(1.0), ENum(2.0)),
      expected: VBool(true),
    },
    // 三元（条件短路）
    {
      src: "1 > 0 ? \"yes\" : \"no\"",
      ast: ETernary(EBin(">", ENum(1.0), ENum(0.0)), EStr("yes"), EStr("no")),
      expected: VStr("yes"),
    },
    // 成员访问（optional 链）
    {
      src: "user.name",
      ast: EMember(EVar("user"), "name", false),
      expected: VStr("flux"),
    },
    {
      src: "maybe?.name",
      ast: EMember(EVar("maybe"), "name", true),
      expected: VUndef,
    },
    // 作用域变量
    {
      src: "count * 2",
      ast: EBin("*", EVar("count"), ENum(2.0)),
      expected: VNum(10.0),
    },
    // 内置函数
    {
      src: "IF(true, \"a\", \"b\")",
      ast: ECall("IF", [EBool(true), EStr("a"), EStr("b")]),
      expected: VStr("a"),
    },
    {
      src: "IF(false, \"a\")",
      ast: ECall("IF", [EBool(false), EStr("a")]),
      expected: VNull,
    },
    {
      src: "SUM(1, 2, 3)",
      ast: ECall("SUM", [ENum(1.0), ENum(2.0), ENum(3.0)]),
      expected: VNum(6.0),
    },
    {
      src: "LEN(\"abcd\")",
      ast: ECall("LEN", [EStr("abcd")]),
      expected: VNum(4.0),
    },
  ]
}

///|
/// 错误路径向量 4 条：未定义变量 / null·undefined 成员访问（非 optional）/ 未注册调用
pub fn diff_vectors_err() -> Array[VecErr] {
  [
    {
      src: "nosuchvar + 1",
      ast: EBin("+", EVar("nosuchvar"), ENum(1.0)),
      err: EUndefinedVar("nosuchvar"),
    },
    {
      src: "maybe.name",
      ast: EMember(EVar("maybe"), "name", false),
      err: EUnpopulatedAccess("name"),
    },
    {
      src: "missing.deep",
      ast: EMember(EVar("missing"), "deep", false),
      err: EUnpopulatedAccess("deep"),
    },
    {
      src: "nope(1)",
      ast: ECall("nope", [ENum(1.0)]),
      err: EBadCallTarget("nope"),
    },
  ]
}

///|
/// 深嵌套样例：n 层左结合 Concat 链（⑥ 压力样例）
pub fn deep_concat(levels : Int32) -> Expr {
  let mut e : Expr = ENum(1.0)
  for _i in 0..<levels {
    e = EBin("+", e, ENum(1.0))
  }
  e
}

///|
/// 深嵌套样例：n 层右嵌套三元（cond 全真 → 取最内 consequent）
pub fn deep_ternary(levels : Int32) -> Expr {
  let mut e : Expr = ENum(0.0)
  for _i in 0..<levels {
    e = ETernary(EBool(true), ENum(1.0), e)
  }
  e
}

///|
/// EvalError（suberror 提升 Error 后）的结构化判等：逐变体比对（含定位字段）
pub fn eval_err_eq(got : Error, want : EvalError) -> Bool {
  match (got, want) {
    (EUndefinedVar(a), EUndefinedVar(b)) => a == b
    (EUnpopulatedAccess(a), EUnpopulatedAccess(b)) => a == b
    (EBadCallTarget(a), EBadCallTarget(b)) => a == b
    (EBadOperand(a), EBadOperand(b)) => a == b
    _ => false
  }
}

///|
/// 双引擎对拍入口：同一 AST → 树遍历结果 与 VM 结果（compile + exec）同向返回
pub fn run_pair(
  ast : Expr,
  env : Env,
) -> (Result[Value, Error], Result[Value, Error]) {
  let tree : Result[Value, Error] = Ok(eval(ast, env)) catch { e => Err(e) }
  let vm : Result[Value, Error] = Ok(exec(compile(ast), env)) catch {
    e => Err(e)
  }
  (tree, vm)
}
