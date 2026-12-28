/// nop-jq syntax 包：封闭子集文法 AST + 错误面（INV-Q1）。
/// 语义源 = 公开 jq 1.7.1 规范（manual）；上游 nop-tools/nop-jq *Node 家族仅结构参照，零 Java 转写。

///|
/// 封闭 AST：未列入的 jq 构造 = 显式降级（module README 降级表）。
pub(all) enum Node {
  NIdentity
  NField(Node, String)
  NIndex(Node, Node)
  NIterate(Node)
  NSlice(Node, Node?, Node?)
  NOptional(Node)
  NComma(Node, Node)
  NPipe(Node, Node)
  NLiteral(@value.Value)
  NArray(Node?)
  NObject(Array[ObjEntry])
  NBinop(Binop, Node, Node)
  NAnd(Node, Node)
  NOr(Node, Node)
  NNeg(Node)
  NIf(Array[(Node, Node)], Node?)
  NAlt(Node, Node)
  NVar(String)
  NAsBind(Node, String, Node)
  NDef(String, Array[String], Node, Node)
  NReduce(Node, String, Node, Node)
  NForeach(Node, String, Node, Node, Node?)
  NCall(String, Array[Node])
}

///|
/// 对象构造条目（`{k:v}` / `{"k":v}` / `{$x}` / `{(e):v}` / `{(e)}`）
pub(all) enum ObjEntry {
  OKey(String, Node)
  OVar(String)
  OExprKey(Node, Node?)
}

///|
/// 二元运算（jq 全序比较 + 算术）
pub(all) enum Binop {
  BEq
  BNe
  BLt
  BLe
  BGt
  BGe
  BAdd
  BSub
  BMul
  BDiv
  BMod
}

///|
/// jq 错误面：解析期 EParse；求值期 EUnknownBuiltin/EArity/EUserError/ETypeMismatch/EUnknown。
/// `?` 与 `//` 捕获全部 JqError（jq `?` 语义：任何错误 → 无输出）。
pub(all) suberror JqError {
  EParse(msg~ : String, pos~ : Int32)
  EUnknownBuiltin(name~ : String)
  EArity(name~ : String, got~ : Int32)
  EUserError(value~ : @value.Value)
  ETypeMismatch(msg~ : String)
  EUnknown(msg~ : String)
}
