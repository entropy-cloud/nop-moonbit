/// WI28 原型：Instr enum 指令集。覆盖 WI16 文法子集全集：
/// 常量/变量、四则（除零=Infinity 值）、比较/相等、一元、拼接、条件跳转（短路）、
/// ?? 穿透跳转、成员访问两态、内置函数表（IF 以跳转组实现 lazy）、栈操作、Halt。
///
/// 跳转语义约定：JumpIfFalse/JumpIfTrue/JumpIfNotNullish **弹出**操作数后按
/// 真值决定是否跳转（绝对地址目标）；值返回短路由 Dup 先复制左值实现。

///|
#derive(Eq, Debug)
pub(all) enum Instr {
  PushConst(Value) // 常量入栈（样例不做常量池压缩，Non-Goal）
  LoadVar(String) // 作用域变量读取；未定义 → EUndefinedVar(name)
  OpAdd // 数值相加（Number 提升）
  OpSub // 数值相减
  OpMul // 数值相乘
  OpDiv // 数值相除；除零 = Infinity 值（JS 语义，非错误）
  OpMod // 数值取模（WI16 文法在解析层支持，差分向量 0 条——保留指令完整性）
  OpConcat // JS `+`：任一操作数为 string 时拼接，否则数值相加
  OpEq // ==（customEquals：null/undefined 互等，跨类型 false）
  OpNe // !=
  OpLt // <（string-string 字典序，否则数值）
  OpLte // <=
  OpGt // >
  OpGte // >=
  OpNot // !（truthy 取反）
  OpNeg // 一元负号 -（Number 提升）
  OpPos // 一元 +（Number 提升）
  Dup // 复制栈顶（值返回短路用）
  Pop // 弹出并丢弃（短路丢弃左值副本）
  Jump(Int32) // 无条件跳转（绝对地址）
  JumpIfFalse(Int32) // 弹栈，假值跳转（and 短路 / 三元 / IF 分派）
  JumpIfTrue(Int32) // 弹栈，真值跳转（or 短路路径）
  JumpIfNotNullish(Int32) // 弹栈，非 null/undefined 跳转（?? 穿透）
  LoadMember(String) // a.b：null base → EUnpopulatedAccess(prop)
  LoadMemberSafe(String) // a?.b：null base → VUndef
  Call(String, Int32) // 内置函数表调用（name, argc）；IF 不经此指令（跳转组 lazy）
  Halt // 停机
}
