/// WI28 原型提升（INV 承袭）：编译器 AST → Array[Instr]。跳转目标为绝对地址，
/// 先占位后回填（patch_jump）；除零按 §4 收敛语义走运行期 EDivZero 错误路径
/// （编译期不拒编，两引擎同错）；未知调用目标不拒编，留给运行期与树遍历对齐
/// （Call(name, argc) → EBadCallTarget）。

///|
/// AST → 指令序列（末尾恒为 Halt）
pub fn compile(e : Expr) -> Array[Instr] raise EvalError {
  let code : Array[Instr] = []
  emit(e, code)
  code.push(Halt)
  code
}

///|
fn patch_jump(code : Array[Instr], at : Int32, to : Int32) -> Unit {
  code[at] = match code[at] {
    Jump(_) => Jump(to)
    JumpIfFalse(_) => JumpIfFalse(to)
    JumpIfTrue(_) => JumpIfTrue(to)
    JumpIfNotNullish(_) => JumpIfNotNullish(to)
    other => other
  }
}

///|
fn emit(e : Expr, code : Array[Instr]) -> Unit raise EvalError {
  match e {
    // 数字字面量在编译期即按 §4 映射表收敛（dec_parse → VInt/VDec）
    ENum(s) => code.push(PushConst(num_literal(s)))
    EStr(s) => code.push(PushConst(VStr(s)))
    EBool(b) => code.push(PushConst(VBool(b)))
    ENull => code.push(PushConst(VNull))
    EUndefLit => code.push(PushConst(VNull)) // VUndef→VNull 合一（§4）
    EVar(name) => code.push(LoadVar(name))
    EUn(op, a) => {
      emit(a, code)
      match op {
        "!" => code.push(OpNot)
        "-" => code.push(OpNeg)
        "+" => code.push(OpPos)
        _ => raise EBadOperand("unsupported unary " + op)
      }
    }
    EBin(op, l, r) => {
      emit(l, code)
      emit(r, code)
      match op {
        // `+` 编译为 Concat（收敛拼接语义面，§4）；Add 保留为纯数值加法指令
        "+" => code.push(OpConcat)
        "-" => code.push(OpSub)
        "*" => code.push(OpMul)
        "/" => code.push(OpDiv)
        "%" => code.push(OpMod)
        "==" | "===" => code.push(OpEq)
        "!=" | "!==" => code.push(OpNe)
        "<" => code.push(OpLt)
        "<=" => code.push(OpLte)
        ">" => code.push(OpGt)
        ">=" => code.push(OpGte)
        _ => raise EBadOperand("unsupported binary " + op)
      }
    }
    ELog(op, l, r) => {
      // 值返回短路：Dup 保留左值，条件跳转成立则跳过 Pop+右支
      // && → JumpIfFalse（左假短路），|| → JumpIfTrue（左真短路 or 路径）
      emit(l, code)
      code.push(Dup)
      let jpos = code.length()
      code.push(if op == "&&" { JumpIfFalse(0) } else { JumpIfTrue(0) })
      code.push(Pop)
      emit(r, code)
      patch_jump(code, jpos, code.length())
    }
    ECoalesce(l, r) => {
      // ??：左值非 nullish（即非 VNull，§4）时短路返回左值
      emit(l, code)
      code.push(Dup)
      let jpos = code.length()
      code.push(JumpIfNotNullish(0))
      code.push(Pop)
      emit(r, code)
      patch_jump(code, jpos, code.length())
    }
    ETernary(t, c, a) => {
      // 三元跳转组：JumpIfFalse 选分支，跳转已弹掉测试值，无残留
      emit(t, code)
      let jelse = code.length()
      code.push(JumpIfFalse(0))
      emit(c, code)
      let jend = code.length()
      code.push(Jump(0))
      patch_jump(code, jelse, code.length())
      emit(a, code)
      patch_jump(code, jend, code.length())
    }
    EMember(obj, prop, optional) => {
      emit(obj, code)
      if optional {
        code.push(LoadMemberSafe(prop))
      } else {
        code.push(LoadMember(prop))
      }
    }
    ECall(name, args) =>
      // 内置函数表：IF 展开为三元跳转组（lazy，未选中分支不产生指令求值）；
      // SUM/LEN/未知目标统一走 Call(name, argc)，错误分类在运行期与树遍历对齐
      match lookup_builtin(name) {
        Some(BIf) => {
          if args.length() < 2 {
            raise EBadCallTarget("IF requires 2+ arguments")
          }
          emit(args[0], code)
          let jelse = code.length()
          code.push(JumpIfFalse(0))
          emit(args[1], code)
          let jend = code.length()
          code.push(Jump(0))
          patch_jump(code, jelse, code.length())
          if args.length() >= 3 {
            emit(args[2], code)
          } else {
            code.push(PushConst(VNull))
          }
          patch_jump(code, jend, code.length())
        }
        _ => {
          for a in args {
            emit(a, code)
          }
          code.push(Call(name, args.length()))
        }
      }
    EList(items) => {
      // 数组字面量：逐元素求值入栈 → BuildList 收敛 VList（WI7）
      for it in items {
        emit(it, code)
      }
      code.push(BuildList(items.length()))
    }
  }
}
