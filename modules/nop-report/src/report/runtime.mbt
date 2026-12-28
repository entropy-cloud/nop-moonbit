// Expression-injection face (Closed Adjudication (a)): mirror of upstream
// engine/IXptRuntime.java (:16 IEvalScope / fromScope, :144 evaluateCell)
// and expr/ReportExpressionParser.java (:18 ExprFeatures.ALL) +
// ICellSetExecutable / CellRangeExecutable / CellLayerCoordinateExecutable /
// FilterCellSetExecutable (pin 5b0e96ca). The evaluator is injected as a
// first-class closure per the WI23 precedent (upstream rides the nop-xlang
// expression runtime = host); nop-xlang / nop-core faces are projected
// in-package (declared-unconsumed, Closed Adjudication (c)).

///|
/// Upstream XptConstants.VAR_XPT_RT / VAR_CELL scope variable names.
pub const VAR_XPT_RT : String = "xptRt"

///|
/// nop-core IEvalScope projection (declared-unconsumed semantic face).
pub(all) struct XptEvalScope {
  mut values : Map[String, XptValue]
}

///|
pub fn XptEvalScope::make() -> XptEvalScope {
  { values: {}, }
}

///|
pub fn XptEvalScope::get_value(self : XptEvalScope, name : String) -> XptValue? {
  self.values.get(name)
}

///|
pub fn XptEvalScope::set_value(
  self : XptEvalScope,
  name : String,
  value : XptValue,
) -> Unit {
  self.values.set(name, value)
}

///|
/// Upstream IXptRuntime.fromScope (L33-35): scope VAR_XPT_RT lookup.
pub fn XptRuntime::from_scope(scope : XptEvalScope) -> XptRuntime? {
  match scope.get_value(VAR_XPT_RT) {
    Some(VRuntime(rt)) => Some(rt)
    _ => None
  }
}

///|
/// Upstream IXptRuntime.java:32 face projection. getCell/getRow/getSheet/
/// getTable current-context state + injected evaluator closures
/// (evaluateCell :144, field) + counters (incAndGet/getAndInc/seq) + cache.
pub(all) struct XptRuntime {
  mut cell : ExpandedCell?
  mut row : ExpandedRow?
  mut sheet : ExpandedSheet?
  mut table : ExpandedTable?
  mut scope : XptEvalScope
  /// Upstream evaluateCell (L144) — injected first-class closure (WI23
  /// precedent): the host evaluates valueExpr etc.
  mut evaluate_cell_fn : (ExpandedCell, XptRuntime) -> XptValue
  /// Upstream field(String) — dataset field access, injected.
  mut field_fn : (String, XptRuntime) -> XptValue
  mut counters : Map[String, Int32]
  mut cache : Map[String, XptValue]
}

///|
pub fn XptRuntime::make(
  evaluate_cell_fn : (ExpandedCell, XptRuntime) -> XptValue,
  field_fn : (String, XptRuntime) -> XptValue,
) -> XptRuntime {
  {
    cell: None,
    row: None,
    sheet: None,
    table: None,
    scope: XptEvalScope::make(),
    evaluate_cell_fn,
    field_fn,
    counters: {},
    cache: {},
  }
}

///|
/// Upstream setCell/getCell.
pub fn XptRuntime::set_cell(self : XptRuntime, cell : ExpandedCell) -> Unit {
  self.cell = Some(cell)
  self.row = cell.row
  match cell.get_table() {
    Some(table) => {
      self.table = Some(table)
      self.sheet = table.sheet
    }
    None => ()
  }
}

///|
/// Upstream evaluateCell (L144): delegates to the injected closure.
pub fn XptRuntime::evaluate_cell(
  self : XptRuntime,
  cell : ExpandedCell,
) -> XptValue {
  (self.evaluate_cell_fn)(cell, self)
}

///|
/// Upstream field(String) face.
pub fn XptRuntime::field(self : XptRuntime, name : String) -> XptValue {
  (self.field_fn)(name, self)
}

///|
/// Upstream incAndGet (L184-192): 递增计数器并返回递增前的值.
pub fn XptRuntime::inc_and_get(
  self : XptRuntime,
  name : String,
  delta : Int32,
) -> Int32 {
  let v = match self.counters.get(name) {
    Some(v) => v
    None => 0
  }
  self.counters.set(name, v + delta)
  v
}

///|
/// Upstream getAndInc (L188-194).
pub fn XptRuntime::get_and_inc(
  self : XptRuntime,
  name : String,
  delta : Int32,
) -> Int32 {
  let v = self.inc_and_get(name, delta)
  self.counters.set(name, v + delta)
  v
}

///|
/// Upstream seq(String) face: long counter.
pub fn XptRuntime::seq(self : XptRuntime, name : String) -> Int32 {
  self.get_and_inc(name, 1)
}

///|
/// ReportExpressionParser face (upstream expr/ReportExpressionParser.java):
/// 在 XLang 表达式的基础上增加 CellCoordinate 语法的支持 (L13 comment).
/// setUseEvalException(true) + enableFeatures(ExprFeatures.ALL) (L17-18)
/// projected as a features record; the parser/evaluator engine itself is
/// injected (nop-xlang = host-side semantic consumption).
pub(all) struct ExprFeatures {
  mut use_eval_exception : Bool
  mut allow_cell_coordinate : Bool
  mut allow_cell_range : Bool
  mut allow_filter_cell_set : Bool
}

///|
/// Upstream ExprFeatures.ALL projection (ReportExpressionParser.java:18).
pub fn expr_features_all() -> ExprFeatures {
  {
    use_eval_exception: true,
    allow_cell_coordinate: true,
    allow_cell_range: true,
    allow_filter_cell_set: true,
  }
}

///|
pub(all) struct ReportExpressionParser {
  mut features : ExprFeatures
}

///|
/// Upstream ReportExpressionParser() constructor (L16-19).
pub fn ReportExpressionParser::make() -> ReportExpressionParser {
  { features: expr_features_all(), }
}

///|
/// Upstream ExpandedCellSet face (expr executables return cell sets).
pub(all) struct ExpandedCellSet {
  mut expr : String
  mut cells : Array[ExpandedCell]
}

///|
pub fn ExpandedCellSet::make(
  expr : String,
  cells : Array[ExpandedCell],
) -> ExpandedCellSet {
  { expr, cells, }
}

///|
/// Upstream ExpandedCellSet.filter face (FilterCellSetExecutable.execute
/// L55): predicate keeps truthy cells.
pub fn ExpandedCellSet::filter(
  self : ExpandedCellSet,
  predicate : (ExpandedCell) -> Bool,
) -> ExpandedCellSet {
  let kept : Array[ExpandedCell] = []
  for cell in self.cells {
    if predicate(cell) {
      kept.push(cell)
    }
  }
  ExpandedCellSet::make(self.expr, kept)
}

///|
/// Upstream ICellSetExecutable.java face (L15-21): toAbsolute / getExpr /
/// execute. Projected as a closed enum over the three concrete executables
/// (the ICellSetExecutable interface itself is the enum face).
pub(all) enum ICellSetExecutable {
  Range(CellRangeExecutable)
  LayerCoordinate(CellLayerCoordinateExecutable)
  Filter(FilterCellSetExecutable)
}

///|
/// Upstream ICellSetExecutable.toAbsolute face.
pub fn ICellSetExecutable::to_absolute(
  self : ICellSetExecutable,
) -> ICellSetExecutable {
  match self {
    Range(e) => Range(e.to_absolute())
    LayerCoordinate(e) => LayerCoordinate(e.to_absolute())
    Filter(e) => e.to_absolute_executable()
  }
}

///|
/// Upstream ICellSetExecutable.getExpr face.
pub fn ICellSetExecutable::get_expr(self : ICellSetExecutable) -> String {
  match self {
    Range(e) => e.expr
    LayerCoordinate(e) => e.expr
    Filter(e) => e.expr
  }
}

///|
/// Upstream ICellSetExecutable.execute face (returns Err where upstream
/// throws ERR_XPT_MISSING_VAR_CELL via newError).
pub fn ICellSetExecutable::execute(
  self : ICellSetExecutable,
  rt : XptRuntime,
) -> ExpandedCellSet raise XptFail {
  match self {
    Range(e) => e.execute(rt)
    LayerCoordinate(e) => e.execute(rt)
    Filter(e) => e.execute(rt)
  }
}

///|
/// Upstream CellRangeExecutable.java:26 (expr = cellRange.toABString L34;
/// absolute flag L35; toAbsolute L38-43).
pub(all) struct CellRangeExecutable {
  mut cell_range : CellRange
  mut expr : String
  mut absolute : Bool
}

///|
/// Upstream constructor (L31-36).
pub fn CellRangeExecutable::make(
  cell_range : CellRange,
  absolute : Bool,
) -> CellRangeExecutable {
  { cell_range, expr: cell_range.to_ab_string(), absolute, }
}

///|
/// Upstream toAbsolute (L38-43).
pub fn CellRangeExecutable::to_absolute(
  self : CellRangeExecutable,
) -> CellRangeExecutable {
  if self.absolute {
    return self
  }
  CellRangeExecutable::make(self.cell_range, true)
}

///|
/// Upstream execute (L59-77): resolve relative/absolute cell range,
/// evaluateCell each, return the cell set. Missing xptRt/cell →
/// ERR_XPT_MISSING_VAR_CELL.
pub fn CellRangeExecutable::execute(
  self : CellRangeExecutable,
  rt : XptRuntime,
) -> ExpandedCellSet raise XptFail {
  let cell = match rt.cell {
    Some(c) => c
    None => raise MissingVarCell
  }
  let cells = if self.absolute {
    resolve_absolute_cell_range(cell, self.cell_range)
  } else {
    resolve_cell_range(cell, self.cell_range)
  }
  for layer_cell in cells {
    let _ = rt.evaluate_cell(layer_cell)
  }
  ExpandedCellSet::make(self.expr, cells)
}

///|
/// Upstream CellLayerCoordinateExecutable.java:27 (expr = layerCoordinate
/// toString L35; execute L60-79: absolute → table named cells of own name,
/// relative → resolveLayerCoordinate, null → empty list).
pub(all) struct CellLayerCoordinateExecutable {
  mut layer_coordinate : CellLayerCoordinate
  mut expr : String
  mut absolute : Bool
}

///|
/// Upstream constructor (L32-37).
pub fn CellLayerCoordinateExecutable::make(
  layer_coordinate : CellLayerCoordinate,
  absolute : Bool,
) -> CellLayerCoordinateExecutable {
  { layer_coordinate, expr: layer_coordinate.to_string(), absolute, }
}

///|
/// Upstream toAbsolute (L44-48).
pub fn CellLayerCoordinateExecutable::to_absolute(
  self : CellLayerCoordinateExecutable,
) -> CellLayerCoordinateExecutable {
  if self.absolute {
    return self
  }
  CellLayerCoordinateExecutable::make(self.layer_coordinate, true)
}

///|
/// Upstream execute (L60-79).
pub fn CellLayerCoordinateExecutable::execute(
  self : CellLayerCoordinateExecutable,
  rt : XptRuntime,
) -> ExpandedCellSet raise XptFail {
  let cell = match rt.cell {
    Some(c) => c
    None => raise MissingVarCell
  }
  let cells : Array[ExpandedCell] = if self.absolute {
    match cell.get_table() {
      Some(table) =>
        match table.get_named_cells(cell.name_or_empty()) {
          Some(cs) => cs
          None => []
        }
      None => []
    }
  } else {
    match resolve_layer_coordinate(cell, self.layer_coordinate) {
      Some(cs) => cs
      None => []
    }
  }
  for layer_cell in cells {
    let _ = rt.evaluate_cell(layer_cell)
  }
  ExpandedCellSet::make(self.expr, cells)
}

///|
/// Upstream FilterCellSetExecutable.java:19 (expr + executable + predicate
/// IEvalFunction; predicate projected as an injected closure —
/// ConvertHelper.toTruthy face).
pub(all) struct FilterCellSetExecutable {
  mut expr : String
  mut executable : ICellSetExecutable
  mut predicate : (ExpandedCell, XptRuntime) -> Bool
}

///|
/// Upstream toAbsolute (L32-38): wraps the absolute inner executable.
pub fn FilterCellSetExecutable::to_absolute_executable(
  self : FilterCellSetExecutable,
) -> ICellSetExecutable {
  let abs_expr = self.executable.to_absolute()
  let same = match (abs_expr, self.executable) {
    (Range(a), Range(b)) =>
      a.cell_range.first_row_index == b.cell_range.first_row_index &&
      a.cell_range.first_col_index == b.cell_range.first_col_index &&
      a.cell_range.last_row_index == b.cell_range.last_row_index &&
      a.cell_range.last_col_index == b.cell_range.last_col_index &&
      a.absolute == b.absolute &&
      a.expr == b.expr
    (LayerCoordinate(a), LayerCoordinate(b)) =>
      a.expr == b.expr && a.absolute == b.absolute
    (Filter(a), Filter(b)) => a.expr == b.expr
    _ => false
  }
  if same {
    return Filter(self)
  }
  Filter({ expr: self.expr, executable: abs_expr, predicate: self.predicate, })
}

///|
/// Upstream execute (L51-56): null inner set → empty set with expr;
/// otherwise filter by truthy predicate.
pub fn FilterCellSetExecutable::execute(
  self : FilterCellSetExecutable,
  rt : XptRuntime,
) -> ExpandedCellSet raise XptFail {
  let cell_set = self.executable.execute(rt)
  let kept : Array[ExpandedCell] = []
  for cell in cell_set.cells {
    if (self.predicate)(cell, rt) {
      kept.push(cell)
    }
  }
  ExpandedCellSet::make(self.expr, kept)
}
