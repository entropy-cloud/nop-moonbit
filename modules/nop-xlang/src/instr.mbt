/// WI28 原型提升（INV 承袭）：Instr enum 指令集。覆盖 WI16 文法子集全集：
/// 常量/变量、收敛四则（除零 → EDivZero 求值错误，§4）、比较/相等、一元、
/// 拼接、条件跳转（短路）、?? 穿透跳转、成员访问两态、内置函数表
/// （IF 以跳转组实现 lazy）、栈操作、Halt。
/// 值域收敛注记（module-map §4 方案①）：PushConst 载 `@vae.Value`。
///
/// 跳转语义约定：JumpIfFalse/JumpIfTrue/JumpIfNotNullish **弹出**操作数后按
/// 真值决定是否跳转（绝对地址目标）；值返回短路由 Dup 先复制左值实现。

///|
#derive(Eq, Debug)
pub(all) enum Instr {
  PushConst(Value) // 常量入栈（样例不做常量池压缩，Non-Goal）
  LoadVar(String) // 作用域变量读取；未定义 → EUndefinedVar(name)
  OpAdd // 纯数值相加（value_add；非数值 → EBadOperand，§4）
  OpSub // 数值相减（dec_sub；非数值 → EBadOperand，§4）
  OpMul // 数值相乘（dec_mul；非数值 → EBadOperand，§4）
  OpDiv // 数值相除；除零 → EDivZero（§4：Infinity 不可表示，非 JS 值语义）
  OpMod // 数值取模（VInt/VInt → VInt 截断余；除零 → EDivZero，§4）
  OpConcat // 收敛 `+`：任一操作数为 VStr → 本地拼接分支，否则数值 value_add（§4）
  OpEq // ==（value_eq；VUndef 合一后 null==undefined 自然成立）
  OpNe // !=
  OpLt // <（value_compare：string-string 字典序，数值提升比较）
  OpLte // <=
  OpGt // >
  OpGte // >=
  OpNot // !（truthy 取反，truthiness 保留声明 §4）
  OpNeg // 一元负号 -（仅数值操作数，§4）
  OpPos // 一元 +（仅数值操作数，§4）
  Dup // 复制栈顶（值返回短路用）
  Pop // 弹出并丢弃（短路丢弃左值副本）
  Jump(Int32) // 无条件跳转（绝对地址）
  JumpIfFalse(Int32) // 弹栈，假值跳转（and 短路 / 三元 / IF 分派）
  JumpIfTrue(Int32) // 弹栈，真值跳转（or 短路路径）
  JumpIfNotNullish(Int32) // 弹栈，非 nullish（即 VNull，§4）跳转（?? 穿透）
  LoadMember(String) // a.b：null base → EUnpopulatedAccess(prop)
  LoadMemberSafe(String) // a?.b：null base → VNull（VUndef 合一，§4）
  Call(String, Int32) // 内置函数表调用（name, argc）；IF 不经此指令（跳转组 lazy）
  BuildList(Int32) // 数组字面量收集（WI7 gen 通道面：弹出 n 个元素 → VList）
  Halt // 停机
}
