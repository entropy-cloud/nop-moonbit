/// WI28 原型提升（INV 承袭）：WI16 差分向量的 AST 构造面（同一棵树喂给树遍历
/// 与 VM 两台引擎对拍）。向量按 module-map §4 收敛映射表改写为 nop 语义。
///
/// 向量处置总规则落地（§4「改写留痕或删除留痕」，禁止静默删除）——处置块：
/// - 原型 26 条正向向量：23 条改写为收敛后 nop 语义（数值期望按 Int/Dec 精确
///   语义重算、VObj→VMap、?. 结果 VUndef→VNull）；3 条 JS 强转向量
///   （"null + 1"、"\"3\" * \"4\""、"true + 1"）按 §4「强转不存在」改写为
///   EBadOperand 错误向量（移入 diff_vectors_err，非删除）。
/// - 原型 4 条错误向量：全部保留并复核对拍行为（语义不变）。
/// - 删除 0 条；收敛后另补 2 条纯 nop 数值面向量（"2 + 3"、"1.5 + 2"，
///   覆盖 VInt 加法与 dec_parse 小数收敛，不依赖 JS 语义）——不属 JS 依赖
///   向量的改写/删除口径，是收敛数值面的正向覆盖。
/// - 收敛后 25 正向 + 7 错误。
/// - `null == undefined → true`：VUndef 合一后自然成立（VNull == VNull），
///   无需特殊处置；`?.` 成员结果按映射表 VUndef→VNull 改写。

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
/// 收敛环境（§4 映射表）：user 的 VObj(assoc) → VMap；missing 的 VUndef → VNull；
/// 数值绑定 VNum(5.0) → VInt(5)
pub fn diff_env() -> Env {
  let user : Map[String, Value] = Map::from_array([("name", VStr("flux"))])
  Env::from_array([
    ("user", VMap(user)),
    ("missing", VNull),
    ("maybe", VNull),
    ("count", VInt(5L)),
  ])
}

///|
/// 正向向量 25 条（23 改写 + 2 数值面新增，见上方处置块）：数值/拼接/短路/??
/// /比较/相等/三元/成员/变量/内置函数。各条收敛点（§4）随注释标注。
pub fn diff_vectors_ok() -> Array[VecOk] {
  [
    // 数值面收敛：字面量 dec_parse → VInt（原 VNum(Double) 向量逐条重算，§4）
    { src: "1 + 2", ast: EBin("+", ENum("1"), ENum("2")), expected: VInt(3L), },
    // 数值加法走 value_add（Int+Int → VInt，§4 算术收敛语义）
    { src: "2 + 3", ast: EBin("+", ENum("2"), ENum("3")), expected: VInt(5L), },
    // 小数字面量收敛为 VDec（dec_parse，scale=1 → VDec，§4 映射表）
    {
      src: "1.5 + 2",
      ast: EBin("+", ENum("1.5"), ENum("2")),
      expected: VDec(@vae.Dec::{ unscaled: 35L, scale: 1, }),
    },
    // 字符串拼接（拼接分支本地实现，保留；§4 算术收敛语义）
    {
      src: "\"a\" + 1",
      ast: EBin("+", EStr("a"), ENum("1")),
      expected: VStr("a1"),
    },
    {
      src: "1 + \"a\"",
      ast: EBin("+", ENum("1"), EStr("a")),
      expected: VStr("1a"),
    },
    // 短路求值（truthiness 保留声明 §4；返回值语义，非布尔化）
    {
      src: "0 || \"fallback\"",
      ast: ELog("||", ENum("0"), EStr("fallback")),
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
      ast: ELog("&&", EBool(true), ENum("42")),
      expected: VInt(42L),
    },
    // null/undefined 与 ??：VUndef 合一后 EUndefLit 与 ENull 同为 VNull（§4）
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
      ast: ECoalesce(ENum("0"), EStr("d")),
      expected: VInt(0L),
    },
    // 比较与相等（value_compare / value_eq，§4）
    {
      src: "\"a\" < \"b\"",
      ast: EBin("<", EStr("a"), EStr("b")),
      expected: VBool(true),
    },
    {
      src: "2 <= 2",
      ast: EBin("<=", ENum("2"), ENum("2")),
      expected: VBool(true),
    },
    // VUndef→VNull 合一后 null == undefined 自然成立（无需特殊处置，§4）
    {
      src: "null == undefined",
      ast: EBin("==", ENull, EUndefLit),
      expected: VBool(true),
    },
    // 跨类型相等 false（value_eq 语义保留）
    {
      src: "\"1\" == 1",
      ast: EBin("==", EStr("1"), ENum("1")),
      expected: VBool(false),
    },
    {
      src: "1 != 2",
      ast: EBin("!=", ENum("1"), ENum("2")),
      expected: VBool(true),
    },
    // 三元（条件短路）
    {
      src: "1 > 0 ? \"yes\" : \"no\"",
      ast: ETernary(EBin(">", ENum("1"), ENum("0")), EStr("yes"), EStr("no")),
      expected: VStr("yes"),
    },
    // 成员访问（optional 链）：?. 结果按映射表 VUndef→VNull 改写（§4）
    {
      src: "user.name",
      ast: EMember(EVar("user"), "name", false),
      expected: VStr("flux"),
    },
    {
      src: "maybe?.name",
      ast: EMember(EVar("maybe"), "name", true),
      expected: VNull,
    },
    // 作用域变量（VInt 收敛）
    {
      src: "count * 2",
      ast: EBin("*", EVar("count"), ENum("2")),
      expected: VInt(10L),
    },
    // 内置函数（LEN 结果收敛为 VInt，§4）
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
      ast: ECall("SUM", [ENum("1"), ENum("2"), ENum("3")]),
      expected: VInt(6L),
    },
    {
      src: "LEN(\"abcd\")",
      ast: ECall("LEN", [EStr("abcd")]),
      expected: VInt(4L),
    },
  ]
}

///|
/// 错误向量 7 条（收敛后）：原型 4 条保留 + 3 条由 JS 强转正向向量按 §4 改写
/// （强转不存在、非数值操作数 → 求值错误 EBadOperand）。
pub fn diff_vectors_err() -> Array[VecErr] {
  [
    {
      src: "nosuchvar + 1",
      ast: EBin("+", EVar("nosuchvar"), ENum("1")),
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
      ast: ECall("nope", [ENum("1")]),
      err: EBadCallTarget("nope"),
    },
    // 改写（§4）：JS `null + 1 → 1` 依赖 Number 强转，nop 语义下非数值操作数
    // → 求值错误（value_add 返回 None），原正向向量改写为错误向量
    {
      src: "null + 1",
      ast: EBin("+", ENull, ENum("1")),
      err: EBadOperand("non-numeric operand"),
    },
    // 改写（§4）：JS `"3" * "4" → 12` 依赖 Number 强转，OpMul 纯数值指令，
    // 字符串操作数 → EBadOperand
    {
      src: "\"3\" * \"4\"",
      ast: EBin("*", EStr("3"), EStr("4")),
      err: EBadOperand("non-numeric operand"),
    },
    // 改写（§4）：JS `true + 1 → 2` 依赖 Number 强转，→ EBadOperand
    {
      src: "true + 1",
      ast: EBin("+", EBool(true), ENum("1")),
      err: EBadOperand("non-numeric operand"),
    },
  ]
}

///|
/// 深嵌套样例：n 层左结合 Concat 链（⑥ 压力样例）
pub fn deep_concat(levels : Int32) -> Expr {
  let mut e : Expr = ENum("1")
  for _i in 0..<levels {
    e = EBin("+", e, ENum("1"))
  }
  e
}

///|
/// 深嵌套样例：n 层右嵌套三元（cond 全真 → 取最内 consequent）
pub fn deep_ternary(levels : Int32) -> Expr {
  let mut e : Expr = ENum("0")
  for _i in 0..<levels {
    e = ETernary(EBool(true), ENum("1"), e)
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
    (EDivZero(a), EDivZero(b)) => a == b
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
