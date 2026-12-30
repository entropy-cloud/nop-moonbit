///|
// nop-code/index — WI5 A2 封闭索引模型（Unit/Symbol/Ref/CallEdge）+ A1 XLang
// 表达式适配器（锚 = nop-xpl parse_expr_text 复用；调用层回退适配器见 calladapt.mbt）。

///|
#derive(Eq, Debug)
pub(all) enum SymbolKind {
  CallTarget
  Variable
  Member
  Unit
}

///|
// A2 Unit{ unit_id }：每段待分析表达式文本 = 一个单元；Expr 无源码位置 → 无
// span/行列（显式降级，见 module README 降级表）。
#derive(Eq, Debug)
pub(all) struct CodeUnit {
  unit_id : String
}

///|
// A2 Symbol{ id, kind, name, unit_id }；kind 封闭枚举对齐上游 CodeSymbolKind
// 的最小投影（不映射其枚举值）。
#derive(Eq, Debug)
pub(all) struct Symbol {
  id : String
  kind : SymbolKind
  name : String
  unit_id : String
}

///|
// A2 Ref{ kind, name, unit_id, resolved }：未解析引用 ≈ 上游 CodeUnresolvedRef 面。
#derive(Eq, Debug)
pub(all) struct Ref {
  kind : SymbolKind
  name : String
  unit_id : String
  resolved : Bool
}

///|
// A2 CallEdge{ caller_unit, callee_name, resolved }：resolved = callee_name 命中
// 索引内某单元 id（单元按 id 可调用）。构建期占位 false，finish() 统一重解。
#derive(Eq, Debug)
pub(all) struct CallEdge {
  caller_unit : String
  callee_name : String
  resolved : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct CodeIndex {
  units : Array[CodeUnit]
  symbols : Array[Symbol]
  refs : Array[Ref]
  call_edges : Array[CallEdge]
}

///|
// 错误面：EDuplicateUnit（重复单元 id）/ EUnknownUnit（未知单元 id——入口集或
// 查询引用了不存在的单元）。
#derive(Eq, Debug)
pub(all) suberror CodeError {
  EDuplicateUnit(String)
  EUnknownUnit(String)
}

///|
// IndexBuilder：即建即弃的最小作用域面。Expr（13 构造子封闭集）无 let 类绑定
// 构造 → 变量遮蔽不可行使；全部 EVar 均为自由变量引用（resolved=true，对齐
// nop-xlang eval 的 Env 自由变量语义）。作用域/遮蔽 = 最小面，不建持久 scope 表。
#derive(Debug)
pub(all) struct IndexBuilder {
  units : Array[CodeUnit]
  unit_ids : Map[String, Bool]
  symbols : Array[Symbol]
  refs : Array[Ref]
  call_edges : Array[CallEdge]
  mut next_sym : Int32
}

///|
pub fn IndexBuilder::new() -> IndexBuilder {
  {
    units: [],
    unit_ids: {},
    symbols: [],
    refs: [],
    call_edges: [],
    next_sym: 0,
  }
}

///|
fn IndexBuilder::fresh_id(self : IndexBuilder) -> String {
  let id = "s" + self.next_sym.to_string()
  self.next_sym = self.next_sym + 1
  id
}

///|
fn IndexBuilder::add_symbol(
  self : IndexBuilder,
  kind : SymbolKind,
  name : String,
  unit_id : String,
) -> Unit {
  self.symbols.push({ id: self.fresh_id(), kind, name, unit_id, })
}

///|
// 以解析后的 Expr 登记一个单元。重复单元 id = EDuplicateUnit fail-loud。
pub fn IndexBuilder::add_expr(
  self : IndexBuilder,
  unit_id : String,
  expr : @xlang.Expr,
) -> Unit raise CodeError {
  if self.unit_ids.contains(unit_id) {
    raise CodeError::EDuplicateUnit(unit_id)
  }
  self.unit_ids[unit_id] = true
  self.units.push({ unit_id, })
  self.add_symbol(SymbolKind::Unit, unit_id, unit_id)
  self.walk(unit_id, expr)
}

///|
// A1 适配器入口：XLang 表达式文本 → nop-xpl 解析（调用层回退见 parse_call_expr）
// → 建索引。XplError 透传。
pub fn IndexBuilder::add_unit_text(
  self : IndexBuilder,
  unit_id : String,
  text : String,
) -> Unit raise {
  self.add_expr(unit_id, parse_call_expr(text))
}

///|
// finish：统一重解 call edge 的 resolved（callee_name 命中已登记单元 id）。
pub fn IndexBuilder::finish(self : IndexBuilder) -> CodeIndex {
  let edges : Array[CallEdge] = []
  for e in self.call_edges {
    edges.push({ ..e, resolved: self.unit_ids.contains(e.callee_name), })
  }
  {
    units: self.units,
    symbols: self.symbols,
    refs: self.refs,
    call_edges: edges,
  }
}

///|
pub fn CodeIndex::has_unit(self : CodeIndex, unit_id : String) -> Bool {
  for u in self.units {
    if u.unit_id == unit_id {
      return true
    }
  }
  false
}

///|
fn IndexBuilder::walk(
  self : IndexBuilder,
  unit_id : String,
  expr : @xlang.Expr,
) -> Unit {
  match expr {
    EVar(name) => {
      self.add_symbol(SymbolKind::Variable, name, unit_id)
      self.refs.push({
        kind: SymbolKind::Variable,
        name,
        unit_id,
        resolved: true,
      })
    }
    EMember(obj, name, _safe) => {
      // 源码序：先深入对象链，再登记外层成员。
      self.walk(unit_id, obj)
      self.add_symbol(SymbolKind::Member, name, unit_id)
      // 成员引用无类型信息，恒未解析（≈ 上游 CodeUnresolvedRef 面）。
      self.refs.push({
        kind: SymbolKind::Member,
        name,
        unit_id,
        resolved: false,
      })
    }
    ECall(callee, args) => {
      self.add_symbol(SymbolKind::CallTarget, callee, unit_id)
      self.call_edges.push({
        caller_unit: unit_id,
        callee_name: callee,
        resolved: false,
      })
      for a in args {
        self.walk(unit_id, a)
      }
    }
    EList(items) =>
      for it in items {
        self.walk(unit_id, it)
      }
    EUn(_, a) => self.walk(unit_id, a)
    EBin(_, a, b) => {
      self.walk(unit_id, a)
      self.walk(unit_id, b)
    }
    ELog(_, a, b) => {
      self.walk(unit_id, a)
      self.walk(unit_id, b)
    }
    ECoalesce(a, b) => {
      self.walk(unit_id, a)
      self.walk(unit_id, b)
    }
    ETernary(c, a, b) => {
      self.walk(unit_id, c)
      self.walk(unit_id, a)
      self.walk(unit_id, b)
    }
    ENum(_) | EStr(_) | EBool(_) | ENull | EUndefLit => ()
  }
}
