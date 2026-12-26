/// WI28 原型：VM 解释循环（pc + 栈 + 作用域变量表）。与树遍历 eval 共享同一套
/// 语义辅助（truthy/to_num/value_eq/compare_values/member_get/内置表），
/// 保证 W-2/W-4 的错误分类与值语义逐位一致。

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
fn arith(op : Instr, l : Value, r : Value) -> Value {
  let ln = to_num(l)
  let rn = to_num(r)
  match op {
    OpAdd => VNum(ln + rn)
    OpSub => VNum(ln - rn)
    OpMul => VNum(ln * rn)
    OpDiv => VNum(ln / rn) // JS 语义：除零 = Infinity 值，非错误
    _ => VNum(ln % rn)
  }
}

///|
/// 内置函数表运行期分派（IF 已在编译期展开为跳转组，不经此处）
fn call_builtin(name : String, args : Array[Value]) -> Value raise EvalError {
  match name {
    "SUM" => {
      let mut acc : Double = 0.0
      for v in args {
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
    "LEN" =>
      if args.length() < 1 {
        raise EBadCallTarget("LEN requires 1 argument")
      } else {
        VNum(to_disp(args[0]).length().to_double())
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
        stack.push(js_plus(l, r))
      }
      OpEq => {
        let r = stack_pop(stack)
        let l = stack_pop(stack)
        stack.push(VBool(value_eq(l, r)))
      }
      OpNe => {
        let r = stack_pop(stack)
        let l = stack_pop(stack)
        stack.push(VBool(!value_eq(l, r)))
      }
      OpLt | OpLte | OpGt | OpGte => {
        let r = stack_pop(stack)
        let l = stack_pop(stack)
        stack.push(compare_values(cmp_op(ins), l, r))
      }
      OpNot => stack.push(VBool(!truthy(stack_pop(stack))))
      OpNeg => stack.push(VNum(-to_num(stack_pop(stack))))
      OpPos => stack.push(VNum(to_num(stack_pop(stack))))
      Dup => stack.push(stack_top(stack))
      Pop => {
        let _ = stack_pop(stack)
      }
      Jump(t) => next = t
      JumpIfFalse(t) => if !truthy(stack_pop(stack)) { next = t }
      JumpIfTrue(t) => if truthy(stack_pop(stack)) { next = t }
      JumpIfNotNullish(t) => {
        let v = stack_pop(stack)
        match v {
          VNull | VUndef => () // 穿透：继续 Pop + 右支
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
