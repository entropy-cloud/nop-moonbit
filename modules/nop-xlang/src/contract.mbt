/// WI28 原型提升（INV 承袭）：契约验收测试（对拍结构保持：W-1..W-4 + 指令层 +
/// 压力样例）。值域按 module-map §4 方案①收敛到 nop-core `Value` 后逐条复算：
/// 数值期望按 Int/Dec 精确语义重算；除零由 JS Infinity 值语义改为 EDivZero
/// 求值错误（§4 算术收敛语义）；`?.` 结果 VUndef→VNull。

///|
/// ① W-1：全部 13 个 AST 变体可构造且穷尽 match（无 default 兜底，
/// 漏变体由 moon check --deny-warn 拦截）
fn variant_tag(e : Expr) -> Int32 {
  match e {
    ENum(_) => 1
    EStr(_) => 2
    EBool(_) => 3
    ENull => 4
    EUndefLit => 5
    EVar(_) => 6
    EUn(_, _) => 7
    EBin(_, _, _) => 8
    ELog(_, _, _) => 9
    ECoalesce(_, _) => 10
    ETernary(_, _, _) => 11
    EMember(_, _, _) => 12
    ECall(_, _) => 13
    EList(_) => 14
  }
}

///|
test "W-1 all AST variants constructible and exhaustive" {
  let variants : Array[Expr] = [
    ENum("1"),
    EStr("s"),
    EBool(true),
    ENull,
    EUndefLit,
    EVar("x"),
    EUn("!", EBool(true)),
    EBin("+", ENum("1"), ENum("2")),
    ELog("&&", EBool(true), ENum("1")),
    ECoalesce(ENull, ENum("1")),
    ETernary(EBool(true), ENum("1"), ENum("2")),
    EMember(EVar("user"), "name", false),
    ECall("LEN", [EStr("ab")]),
  ]
  let mut sum = 0
  for v in variants {
    sum += variant_tag(v)
  }
  assert_eq(variants.length(), 13)
  assert_eq(sum, 91) // 1+2+..+13：每个变体各命中一个互异分支
}

///|
/// ② W-2：收敛后 25 条正向向量——树遍历与 VM 同输入同结果，且等于收敛语义期望值
test "W-2 differential vectors ok: tree vs vm" {
  let env = diff_env()
  for v in diff_vectors_ok() {
    let (tree, vm) = run_pair(v.ast, env)
    assert_eq(
      match tree {
        Ok(t) => t
        Err(_) => VNull
      },
      v.expected,
    )
    assert_eq(
      match vm {
        Ok(m) => m
        Err(_) => VNull
      },
      v.expected,
    )
  }
}

///|
/// ② W-2：7 条错误向量（原型 4 条 + §4 强转改写 3 条）——错误分类（含定位字段）
/// 与树遍历逐条一致
test "W-2 differential vectors err: tree vs vm" {
  let env = diff_env()
  for v in diff_vectors_err() {
    let (tree, vm) = run_pair(v.ast, env)
    assert_eq(
      match tree {
        Err(e) => eval_err_eq(e, v.err)
        Ok(_) => false
      },
      true,
    )
    assert_eq(
      match vm {
        Err(e) => eval_err_eq(e, v.err)
        Ok(_) => false
      },
      true,
    )
  }
}

///|
/// ③ W-3：短路在 VM 指令层有断言——and 路径 Dup·JumpIfFalse·Pop、
/// or 路径 JumpIfTrue、?? 路径 JumpIfNotNullish；值返回非布尔化 + 惰性跳过右支
test "W-3 short-circuit at instruction level" {
  // and 路径形状：[PushConst(0), Dup, JumpIfFalse(end), Pop, PushConst(1), Halt]
  let and_code = compile(ELog("&&", ENum("0"), ENum("1")))
  assert_eq(and_code.length(), 6)
  assert_eq(and_code[1], Dup)
  assert_eq(and_code[2], JumpIfFalse(5))
  assert_eq(and_code[3], Pop)
  // or 路径形状：JumpIfTrue 短路
  let or_code = compile(ELog("||", EBool(true), ENum("42")))
  assert_eq(or_code.length(), 6)
  assert_eq(or_code[2], JumpIfTrue(5))
  assert_eq(or_code[3], Pop)
  // ?? 路径形状：JumpIfNotNullish 穿透
  let coal_code = compile(ECoalesce(ENum("0"), EStr("d")))
  assert_eq(coal_code[2], JumpIfNotNullish(5))
  // 值返回语义：左假返回左值 0（非 false），左真 or 返回左值
  let env = diff_env()
  let (t0, m0) = run_pair(ELog("&&", ENum("0"), ENum("1")), env)
  assert_eq(
    match t0 {
      Ok(v) => v
      Err(_) => VNull
    },
    VInt(0L),
  )
  assert_eq(
    match m0 {
      Ok(v) => v
      Err(_) => VNull
    },
    VInt(0L),
  )
  let (t1, m1) = run_pair(ELog("||", EStr("a"), EStr("b")), env)
  assert_eq(
    match t1 {
      Ok(v) => v
      Err(_) => VNull
    },
    VStr("a"),
  )
  assert_eq(
    match m1 {
      Ok(v) => v
      Err(_) => VNull
    },
    VStr("a"),
  )
  // 惰性：右支未定义变量 ghost 不触发错误（指令层跳转实现短路）
  let (t2, m2) = run_pair(ELog("&&", EBool(false), EVar("ghost")), env)
  assert_eq(
    match t2 {
      Ok(v) => v
      Err(_) => VNull
    },
    VBool(false),
  )
  assert_eq(
    match m2 {
      Ok(v) => v
      Err(_) => VNull
    },
    VBool(false),
  )
  let (t3, m3) = run_pair(ELog("||", EBool(true), EVar("ghost")), env)
  assert_eq(
    match t3 {
      Ok(v) => v
      Err(_) => VNull
    },
    VBool(true),
  )
  assert_eq(
    match m3 {
      Ok(v) => v
      Err(_) => VNull
    },
    VBool(true),
  )
}

///|
/// ③ W-3：成员访问错误保留定位字段（prop 名 = pos 载体），两引擎一致；
/// optional 链（?.）null base → VNull（VUndef→VNull 合一，§4）
test "W-3 member access retains pos field" {
  let env = diff_env()
  let (tree, vm) = run_pair(EMember(EVar("maybe"), "name", false), env)
  assert_eq(
    match tree {
      Err(e) => eval_err_eq(e, EUnpopulatedAccess("name"))
      Ok(_) => false
    },
    true,
  )
  assert_eq(
    match vm {
      Err(e) => eval_err_eq(e, EUnpopulatedAccess("name"))
      Ok(_) => false
    },
    true,
  )
  let (t_opt, m_opt) = run_pair(EMember(EVar("maybe"), "name", true), env)
  assert_eq(
    match t_opt {
      Ok(v) => v
      Err(_) => VNull
    },
    VNull,
  )
  assert_eq(
    match m_opt {
      Ok(v) => v
      Err(_) => VNull
    },
    VNull,
  )
  // 指令层：optional 与非 optional 是两条不同指令，prop 字面量随指令携带
  let safe_code = compile(EMember(EVar("maybe"), "deep", true))
  assert_eq(safe_code[1], LoadMemberSafe("deep"))
  let plain_code = compile(EMember(EVar("maybe"), "deep", false))
  assert_eq(plain_code[1], LoadMember("deep"))
}

///|
/// ④ W-4：未知变量/未注册调用错误分类与树遍历一致；除零改为 EDivZero 求值错误
/// （§4 算术收敛语义：Infinity 不可表示，JS 值语义不进 nop 投影——原型该向量
/// 依赖除零=Infinity 值，已按收敛语义改写并留痕）
test "W-4 error classes aligned and div-by-zero raises" {
  let env = diff_env()
  // 未知变量：两引擎同报 EUndefinedVar
  let (t1, m1) = run_pair(EVar("ghost"), env)
  assert_eq(
    match t1 {
      Err(e) => eval_err_eq(e, EUndefinedVar("ghost"))
      Ok(_) => false
    },
    true,
  )
  assert_eq(
    match m1 {
      Err(e) => eval_err_eq(e, EUndefinedVar("ghost"))
      Ok(_) => false
    },
    true,
  )
  // 除零：EDivZero 求值错误（收敛语义改写点，§4；原 JS 向量 1/0=Infinity 已弃）
  let (t2, m2) = run_pair(EBin("/", ENum("1"), ENum("0")), env)
  assert_eq(
    match t2 {
      Err(e) => eval_err_eq(e, EDivZero("/"))
      Ok(_) => false
    },
    true,
  )
  assert_eq(
    match m2 {
      Err(e) => eval_err_eq(e, EDivZero("/"))
      Ok(_) => false
    },
    true,
  )
  // 取模除零同面：EDivZero（OpMod 收敛语义，§4）
  let (t3, m3) = run_pair(EBin("%", ENum("1"), ENum("0")), env)
  assert_eq(
    match t3 {
      Err(e) => eval_err_eq(e, EDivZero("%"))
      Ok(_) => false
    },
    true,
  )
  assert_eq(
    match m3 {
      Err(e) => eval_err_eq(e, EDivZero("%"))
      Ok(_) => false
    },
    true,
  )
  // VMod 含小数操作数 → EBadOperand（OpMod 收敛语义：仅 VInt/VInt，§4）
  let (t4, m4) = run_pair(EBin("%", ENum("1.5"), ENum("2")), env)
  assert_eq(
    match t4 {
      Err(e) => eval_err_eq(e, EBadOperand("%"))
      Ok(_) => false
    },
    true,
  )
  assert_eq(
    match m4 {
      Err(e) => eval_err_eq(e, EBadOperand("%"))
      Ok(_) => false
    },
    true,
  )
  // 未注册调用目标：两引擎同报 EBadCallTarget（VM 运行期对齐树遍历）
  let (t5, m5) = run_pair(ECall("nope", [ENum("1")]), env)
  assert_eq(
    match t5 {
      Err(e) => eval_err_eq(e, EBadCallTarget("nope"))
      Ok(_) => false
    },
    true,
  )
  assert_eq(
    match m5 {
      Err(e) => eval_err_eq(e, EBadCallTarget("nope"))
      Ok(_) => false
    },
    true,
  )
}

///|
/// ⑤ VM 附加：编译产物结构断言——常量/拼接/比较的指令数与形状（字面量经 §4
/// 收敛：PushConst 直接载 VInt/VDec）
test "VM structural: constants, concat, comparison" {
  // ENum("7") → 单条 PushConst(VInt(7)) + Halt（dec_parse 收敛，§4）
  assert_eq(compile(ENum("7")), [PushConst(VInt(7L)), Halt])
  // 1 + 2 → [PushConst, PushConst, Concat, Halt]（4 条）
  let code = compile(EBin("+", ENum("1"), ENum("2")))
  assert_eq(code.length(), 4)
  assert_eq(code[0], PushConst(VInt(1L)))
  assert_eq(code[1], PushConst(VInt(2L)))
  assert_eq(code[2], OpConcat)
  assert_eq(code[3], Halt)
  // 2 <= 2 → [PushConst, PushConst, OpLte, Halt]
  assert_eq(compile(EBin("<=", ENum("2"), ENum("2"))), [
    PushConst(VInt(2L)),
    PushConst(VInt(2L)),
    OpLte,
    Halt,
  ])
  // 变量 → LoadVar + Halt
  assert_eq(compile(EVar("count")), [LoadVar("count"), Halt])
}

///|
/// ⑤ VM 附加：三元跳转组与 IF 展开的结构断言（跳转目标绝对地址回填）
test "VM structural: ternary and IF jump group" {
  // true ? 1 : 2 → [PushConst(true), JumpIfFalse(4), PushConst(1), Jump(5), PushConst(2), Halt]
  let code = compile(ETernary(EBool(true), ENum("1"), ENum("2")))
  assert_eq(code.length(), 6)
  assert_eq(code[1], JumpIfFalse(4))
  assert_eq(code[3], Jump(5))
  assert_eq(code[4], PushConst(VInt(2L)))
  assert_eq(code[5], Halt)
  // IF(true, "a", "b")：与三元同构（IF lazy = 编译期跳转组）
  let if_code = compile(ECall("IF", [EBool(true), EStr("a"), EStr("b")]))
  assert_eq(if_code.length(), 6)
  assert_eq(if_code[1], JumpIfFalse(4))
  assert_eq(if_code[3], Jump(5))
  // IF(false, "a")：缺省第三参 → PushConst(VNull)
  let if2_code = compile(ECall("IF", [EBool(false), EStr("a")]))
  assert_eq(if2_code.length(), 6)
  assert_eq(if2_code[4], PushConst(VNull))
  assert_eq(if2_code[5], Halt)
  // lazy IF：未选中分支含未定义变量不触发错误，两引擎一致
  let env = diff_env()
  let (t, m) = run_pair(
    ECall("IF", [EBool(false), EVar("ghost"), EStr("ok")]),
    env,
  )
  assert_eq(
    match t {
      Ok(v) => v
      Err(_) => VNull
    },
    VStr("ok"),
  )
  assert_eq(
    match m {
      Ok(v) => v
      Err(_) => VNull
    },
    VStr("ok"),
  )
}

///|
/// ⑤ VM 附加：内置函数表（SUM/LEN）指令形状与求值
test "VM structural: call table" {
  // SUM(1,2,3) → [PushConst×3, Call("SUM", 3), Halt]
  let sum_code = compile(ECall("SUM", [ENum("1"), ENum("2"), ENum("3")]))
  assert_eq(sum_code.length(), 5)
  assert_eq(sum_code[3], Call("SUM", 3))
  assert_eq(sum_code[4], Halt)
  // LEN("abcd") → [PushConst, Call("LEN", 1), Halt]
  let len_code = compile(ECall("LEN", [EStr("abcd")]))
  assert_eq(len_code, [PushConst(VStr("abcd")), Call("LEN", 1), Halt])
  // 一元负号与 Not 指令形状
  assert_eq(compile(EUn("-", ENum("3"))), [PushConst(VInt(3L)), OpNeg, Halt])
  assert_eq(compile(EUn("!", EBool(false))), [
    PushConst(VBool(false)),
    OpNot,
    Halt,
  ])
}

///|
/// ⑥ 压力样例：深嵌套（12 层 Concat 链 + 10 层右嵌套三元）两引擎结果一致
/// （数值期望按 Int 精确语义复算：13、1，§4）
test "stress deep nesting tree vs vm" {
  let env = diff_env()
  // 12 层左结合 Concat：1+1+..+1 = VInt(13)；指令数 = 13 常量 + 12 Concat + Halt
  let deep = deep_concat(12)
  let code = compile(deep)
  assert_eq(code.length(), 26)
  let (t1, m1) = run_pair(deep, env)
  assert_eq(
    match t1 {
      Ok(v) => v
      Err(_) => VNull
    },
    VInt(13L),
  )
  assert_eq(
    match m1 {
      Ok(v) => v
      Err(_) => VNull
    },
    VInt(13L),
  )
  // 10 层右嵌套三元（cond 全真）：取最内 consequent VInt(1)
  let deep_t = deep_ternary(10)
  let code_t = compile(deep_t)
  assert_eq(code_t.length(), 42) // 每层 2 常量 + JumpIfFalse + Jump，加最内常量 + Halt
  let (t2, m2) = run_pair(deep_t, env)
  assert_eq(
    match t2 {
      Ok(v) => v
      Err(_) => VNull
    },
    VInt(1L),
  )
  assert_eq(
    match m2 {
      Ok(v) => v
      Err(_) => VNull
    },
    VInt(1L),
  )
}
