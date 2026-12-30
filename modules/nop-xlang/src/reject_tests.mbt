/// WI6 显式拒绝面契约向量：已交付子集之外的 XLang 构造 fail-loud，
/// 绝不静默降级（plan Phase 2「XLang 求值面显式拒绝/能力声明」）。
/// 证据等级 [S]：行为以 `expr.mbt` 收敛语义实现为锚（AST 变体集封闭 +
/// EBadOperand/EBadCallTarget 显式分类），不锚 Nop 探针（构造在 MoonBit
/// 解析/求值子集外，无 Nop 对拍 case——channel-gap 口径不变）。

///|
fn reject_env() -> Env {
  Env::from_array([("x", VInt(1L))])
}

///|
/// 断言：已交付子集外的构造求值时恰为指定错误类（fail-loud 无静默值）。
/// 经 `run_pair`（contract.mbt 同款对拍入口）以 Result 数据承载逐分支 match。
fn assert_reject(e : Expr, expect : EvalError) -> Unit raise {
  let (tree, vm) = run_pair(e, reject_env())
  assert_eq(
    match tree {
      Err(actual) => eval_err_eq(actual, expect)
      Ok(_) => false
    },
    true,
  )
  assert_eq(
    match vm {
      Err(actual) => eval_err_eq(actual, expect)
      Ok(_) => false
    },
    true,
  )
}

///|
test "reject: unsupported binary operator fails loud as EBadOperand" {
  // 位运算（<< 等）不在 EBin 收敛分派表内：AST 可构造（EBin 承载任意
  // 运算符文本），但求值面显式拒绝——不静默取 0/不静默跳过。
  assert_reject(
    EBin("<<", ENum("1"), ENum("2")),
    EBadOperand("unsupported binary <<"),
  )
}

///|
test "reject: unknown function call fails loud as EBadCallTarget" {
  // 内置表（IF/SUM/LEN）外一律拒绝——宿主函数调用面未交付，不冒充。
  assert_reject(
    ECall("unknownFnXyz", [ENum("1")]),
    EBadCallTarget("unknownFnXyz"),
  )
}

///|
test "reject: non-numeric arithmetic operand fails loud without JS coercion" {
  // JS Number() 强转不存在（§4 收敛语义）："1" * "2" → EBadOperand。
  assert_reject(
    EBin("*", EStr("1"), EStr("2")),
    EBadOperand("non-numeric operand"),
  )
}

///|
test "reject: unary minus on non-numeric operand fails loud" {
  assert_reject(
    EUn("-", EStr("abc")),
    EBadOperand("unary - requires numeric operand"),
  )
}

///|
test "reject: undefined variable fails loud as EUndefinedVar" {
  // scope-var-is-undefined 形的收敛投影（§10 偏差 D-3）。
  assert_reject(EVar("nope"), EUndefinedVar("nope"))
}

///|
test "reject: non-optional member access on null fails loud" {
  assert_reject(EMember(ENull, "prop", false), EUnpopulatedAccess("prop"))
}
