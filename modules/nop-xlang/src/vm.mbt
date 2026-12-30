/// WI28 原型提升（INV 承袭）：VM 解释循环（pc + 栈 + 作用域变量表）。与树遍历
/// eval 共享同一套收敛语义辅助（truthy/plus_values/dec_pair/value_eq/
/// value_compare/member_get/内置表），保证 W-2/W-4 的错误分类与值语义逐位一致。
/// 值域收敛注记（module-map §4 方案①）：算术按 §4 收敛语义声明——数值分支走
/// value_add/dec_*，非数值操作数 → EBadOperand（无 JS 强转），除零 → EDivZero。

///|
fn stack_top(stack : Array[Value]) -> Value {
  stack[stack.length() - 1]
}

///|
fn stack_pop(stack : Array[Value]) -> Value {
  let v = stack[stack.length() - 1]
  let _ = stack.pop()
  v
}

///|
fn stack_popn(stack : Array[Value], n : Int32) -> Array[Value] {
  let args : Array[Value] = []
  let mut i = n
  while i > 0 {
    args.push(stack_pop(stack))
    i -= 1
  }
  // 弹出序为栈序（逆参数序），翻转为调用参数序
  let mut lo = 0
  let mut hi = args.length() - 1
  while lo < hi {
    let t = args[lo]
    args[lo] = args[hi]
    args[hi] = t
    lo += 1
    hi -= 1
  }
  args
}

///|
/// 算术指令收敛语义（§4，与树遍历 apply_bin 同面）：
/// OpAdd 纯数值 value_add；OpSub/OpMul 经 dec_pair 走 dec_sub/dec_mul；
/// OpDiv 除零 → EDivZero、Int 截断除、含 Dec → dec_div(scale=12)；
/// OpMod 仅 VInt/VInt → 截断余，除零 → EDivZero，其余 → EBadOperand。
fn arith(op : Instr, l : Value, r : Value) -> Value raise EvalError {
  match op {
    OpAdd =>
      match @vae.value_add(l, r) {
        Some(v) => v
        None => raise EBadOperand("non-numeric operand")
      }
    OpSub => {
      let (a, b) = dec_pair(l, r)
      dec_to_value(@vae.dec_sub(a, b))
    }
    OpMul => {
      let (a, b) = dec_pair(l, r)
      dec_to_value(@vae.dec_mul(a, b))
    }
    OpDiv =>
      if is_zero_v(r) {
        raise EDivZero("/")
      } else {
        match (l, r) {
          (VInt(x), VInt(y)) => VInt(x / y)
          _ => {
            let (a, b) = dec_pair(l, r)
            VDec(@vae.dec_div(a, b, scale=12))
          }
        }
      }
    _ =>
      // OpMod
      match (l, r) {
        (VInt(x), VInt(y)) =>
          if y == 0L {
            raise EDivZero("%")
          } else {
            VInt(x % y)
          }
        _ => raise EBadOperand("%")
      }
  }
}

///|
/// 内置函数表运行期分派（IF 已在编译期展开为跳转组，不经此处）
fn call_builtin(name : String, args : Array[Value]) -> Value raise EvalError {
  match name {
    "SUM" => sum_values(args)
    "LEN" =>
      if args.length() < 1 {
        raise EBadCallTarget("LEN requires 1 argument")
      } else {
        VInt(to_disp(args[0]).length().to_int64())
      }
    _ => raise EBadCallTarget(name)
  }
}

///|
/// VM 解释循环：pc 指向当前指令，栈承载操作数，env 为作用域变量表。
/// 编译产物以 Halt 结尾，停机时栈顶即表达式结果值。
pub fn exec(code : Array[Instr], env : Env) -> Value raise EvalError {
  let stack : Array[Value] = []
  let mut pc = 0
  let mut running = true
  let mut result : Value = VNull
  while running {
    let ins = code[pc]
    let mut next = pc + 1
    match ins {
      PushConst(v) => stack.push(v)
      LoadVar(name) =>
        match env.vars.get(name) {
          Some(v) => stack.push(v)
          None => raise EUndefinedVar(name)
        }
      OpAdd | OpSub | OpMul | OpDiv | OpMod => {
        let r = stack_pop(stack)
        let l = stack_pop(stack)
        stack.push(arith(ins, l, r))
      }
      OpConcat => {
        let r = stack_pop(stack)
        let l = stack_pop(stack)
        stack.push(plus_values(l, r))
      }
      OpEq => {
        let r = stack_pop(stack)
        let l = stack_pop(stack)
        stack.push(VBool(@vae.value_eq(l, r)))
      }
      OpNe => {
        let r = stack_pop(stack)
        let l = stack_pop(stack)
        stack.push(VBool(!@vae.value_eq(l, r)))
      }
      OpLt | OpLte | OpGt | OpGte => {
        let r = stack_pop(stack)
        let l = stack_pop(stack)
        // 比较走 value_compare；None（不可比）→ EBadOperand（§4）
        match @vae.value_compare(l, r) {
          Some(c) =>
            stack.push(
              VBool(
                match cmp_op(ins) {
                  "<" => c < 0
                  "<=" => c <= 0
                  ">" => c > 0
                  _ => c >= 0
                },
              ),
            )
          None => raise EBadOperand(cmp_op(ins))
        }
      }
      OpNot => stack.push(VBool(!truthy(stack_pop(stack))))
      OpNeg =>
        match stack_pop(stack) {
          VInt(i) => stack.push(VInt(-i))
          VDec(d) =>
            stack.push(
              VDec(@vae.Dec::{ unscaled: -d.unscaled, scale: d.scale, }),
            )
          _ => raise EBadOperand("unary - requires numeric operand")
        }
      OpPos =>
        match stack_pop(stack) {
          VInt(_) | VDec(_) => ()
          _ => raise EBadOperand("unary + requires numeric operand")
        }
      Dup => stack.push(stack_top(stack))
      Pop => {
        let _ = stack_pop(stack)
      }
      Jump(t) => next = t
      JumpIfFalse(t) => if !truthy(stack_pop(stack)) { next = t }
      JumpIfTrue(t) => if truthy(stack_pop(stack)) { next = t }
      JumpIfNotNullish(t) => {
        // nullish 即 VNull（VUndef 已合一，§4）：穿透继续 Pop + 右支
        let v = stack_pop(stack)
        match v {
          VNull => ()
          _ => {
            stack.push(v)
            next = t
          }
        }
      }
      LoadMember(prop) => {
        let base = stack_pop(stack)
        stack.push(member_get(base, prop, false))
      }
      LoadMemberSafe(prop) => {
        let base = stack_pop(stack)
        stack.push(member_get(base, prop, true))
      }
      Call(name, argc) => {
        let args = stack_popn(stack, argc)
        stack.push(call_builtin(name, args))
      }
      BuildList(argc) => {
        // 弹出序为栈序（逆元素序），翻转为源码元素序（stack_popn 同构）
        let items = stack_popn(stack, argc)
        stack.push(VList(items))
      }
      Halt => {
        result = stack_pop(stack)
        running = false
      }
    }
    pc = next
  }
  result
}

///|
fn cmp_op(ins : Instr) -> String {
  match ins {
    OpLt => "<"
    OpLte => "<="
    OpGt => ">"
    _ => ">="
  }
}
