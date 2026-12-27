/// INV-A1 XPL 模板 AST（本 module 重建模——语义对齐上游 XplCompiler 的
/// 标签/槽位/属性面，非 XplModelParser 产物形态：上游 XplModelParser 实为
/// 编译到生成代码，不保留解释树；探针只读 worktree
/// `nop-entropy-master` HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，
/// ISS-0045 钉）。
///
/// 节点面（Draft Review 约束②）：`NText`（文本段）/ `NInterp`（`${expr}`
/// 插值输出）/ `NTag`（标签调用 = 内置 c: 族任务树）/ `NVerbatim`
/// （`xpl:ignoreTag` 原样输出元素——属性模板 `attr={expr}` 仅在此面出现，
/// 对齐上游 `parseAttrTemplateExpr` 同源属性模板面）。
///
/// 表达式表示 = `nop-xlang::Expr`（表达式文本解析属 parse 包；求值面 =
/// exec 包注入 `ExprEvaluator`，缺省 `nop-xlang::eval`——不另造迷你求值器，
/// Draft Review 约束④）。

///|
/// 表达式域别名（包内 using）：模板内表达式一律 nop-xlang `Expr`。
using @xlang {type Expr}

///|
/// 内置标签面（Draft Review 约束③钉定；上游注册表 =
/// `xpl/tags/InternalTagCompilers.java`——本 module 仅承接执行面子集，
/// c:script/macro:*/c:import/c:include/c:try/c:return/c:throw/c:ast/
/// c:predicate/c:collect/c:iif/c:assign/c:check/c:ignore/c:log/c:while
/// 均为编译器专属面，不落执行面；未知标签 → 显式 `XplError::PUnsupportedTag`）。
pub fn is_builtin_tag(tag : String) -> Bool {
  tag == "c:unit" ||
  tag == "c:for" ||
  tag == "c:if" ||
  tag == "c:choose" ||
  tag == "c:when" ||
  tag == "c:otherwise" ||
  tag == "c:var" ||
  tag == "c:out" ||
  tag == "c:print" ||
  tag == "c:break" ||
  tag == "c:continue"
}

///|
/// XplTagName 拆分面（`XplTagName.parse` 的最小投影：`c:for` →
/// `("c", "for")`；无冒号 → `("default", name)`——上游空 namespace 归一
/// XPL_DEFAULT_NS）。
pub fn parse_tag_name(tag : String) -> (String, String) {
  let mut idx = -1
  for i in 0..<tag.length() {
    if tag.get_char(i) == Some(':') {
      idx = i
      break
    }
  }
  if idx > 0 {
    (tag[0:idx].to_owned(), tag[idx + 1:].to_owned())
  } else {
    ("default", tag)
  }
}

///|
/// 转义模式面（上游 `XLangEscapeMode` 的最小投影：`c:out` 缺省 xml =
/// OutTagCompiler 缺省；none = 原样直出）。
#derive(Eq, Debug)
pub(all) enum EscapeMode {
  EXml
  ENone
}

///|
/// 属性模板段（`parseAttrTemplateExpr` 同源面：属性值内 `{expr}` =
/// 表达式段，其余为文本段）。
#derive(Eq, Debug)
pub(all) enum AttrSeg {
  AText(String)
  AExpr(Expr)
}

///|
/// 模板节点（INV-A1 四面）。
#derive(Eq, Debug)
pub(all) enum XplNode {
  NText(String)
  NInterp(Expr)
  NTag(XplTask)
  NVerbatim(VerbatimElem)
}

///|
/// `xpl:ignoreTag` 原样输出元素（属性模板逐属性段求值 + 标签名原样 + 子树
/// 递归同规则编译）。
#derive(Eq, Debug)
pub(all) struct VerbatimElem {
  tag : String
  attrs : Array[(String, Array[AttrSeg])]
  body : Array[XplNode]
}

///|
/// c:for 任务（属性面 = XplConstants VAR/ITEMS/INDEX/BEGIN/END/STEP 六名；
/// items 与 begin/end 互斥 = ForTagCompiler 校验面；step 缺省 1）。
#derive(Eq, Debug)
pub(all) struct ForTask {
  var_ : String
  index : String?
  items : Expr?
  begin : Expr?
  end : Expr?
  step : Expr?
  body : Array[XplNode]
}

///|
/// c:out 任务（value 表达式或体二选一 = OutTagCompiler 面面：有 value 时
/// 禁止子节点；escape 缺省 xml）。
#derive(Eq, Debug)
pub(all) struct OutTask {
  value : Expr?
  body : Array[XplNode]?
  escape : EscapeMode
}

///|
/// c:choose 的 c:when 臂（test = 必备 test 属性表达式；otherwise = 独立
/// slot 面——ChooseTagCompiler 以 otherwise slot 收尾）。
#derive(Eq, Debug)
pub(all) struct WhenArm {
  cond : Expr
  body : Array[XplNode]
}

///|
/// xpl:slot 声明（`xpl:slot="name"` + `xpl:slotScope="a,b"`；slotType
/// node 最小面——renderer slot 型降级）。执行面：按名查注入 slot 实现并
/// 渲染其体（scope 变量按 slotScope 名绑定）。
#derive(Eq, Debug)
pub(all) struct SlotDecl {
  name : String
  scope_vars : Array[String]
  body : Array[XplNode]
}

///|
/// 标签任务树（内置 c: 族 + slot/xpl:is 动态面）。
#derive(Eq, Debug)
pub(all) enum XplTask {
  TUnit(Array[XplNode])
  TFor(ForTask)
  TIf(Expr, Array[XplNode])
  TChoose(Array[WhenArm], Array[XplNode]?)
  TVar(String, Expr)
  TOut(OutTask)
  TPrint(Array[XplNode])
  TBreak
  TContinue
  TSlotDecl(SlotDecl)
  /// `xpl:is` 动态标签面（ATTR_XPL_IS 属性表达式 → 求值字符串为标签名，
  /// 执行期重派发；原始 XNode 保留供 parse 重入）。XplCompiler:186 同源。
  TDynamic(Expr, @xml.XNode)
}

///|
/// 模板模型 = 节点序列（XplModel 重建模投影）。
#derive(Eq, Debug)
pub(all) struct XplModel {
  nodes : Array[XplNode]
}

///|
pub fn XplModel::of(nodes : Array[XplNode]) -> XplModel {
  { nodes, }
}
