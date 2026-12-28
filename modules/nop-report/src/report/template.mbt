// Xpt template semantic mirror (Closed Adjudication (a)): upstream the
// Xpt*Model report templates live in nop-format/nop-excel/src/main/java/
// io/nop/excel/model/Xpt*Model.java (XptSheetModel.java:10 imports
// _XptSheetModel) + model/constants/XptExpandType.java (enum r/c) — consumed
// via the delivered modules/nop-excel semantic mirror; nop-report projects
// only what the expand/layout face needs as local structs.

///|
/// Upstream XptExpandType (constants/XptExpandType.java L10-13): enum r, c.
pub(all) enum ExpandType {
  R
  C
}

///|
/// Upstream XptExpandType.r / XptExpandType.c string face.
pub fn ExpandType::to_text(self : ExpandType) -> String {
  match self {
    R => "r"
    C => "c"
  }
}

///|
/// Value face: report cell values / expand values. Upstream uses
/// java.lang.Object + CollectionHelper.toIterator coercion; projected as a
/// closed enum (dataset/report-runtime object graphs = host).
pub(all) enum XptValue {
  VNull
  VBool(Bool)
  VInt(Int32)
  VDouble(Double)
  VStr(String)
  VList(Array[XptValue])
  VRuntime(XptRuntime)
}

///|
/// Display face for tests / dump semantics.
pub fn XptValue::to_text(self : XptValue) -> String {
  match self {
    VNull => "null"
    VBool(b) => b.to_string()
    VInt(i) => i.to_string()
    VDouble(d) => d.to_string()
    VStr(s) => s
    VList(items) => {
      let buf = StringBuilder()
      buf.write_string("[")
      for i, v in items {
        if i != 0 {
          buf.write_string(",")
        }
        buf.write_string(v.to_text())
      }
      buf.write_string("]")
      buf.to_string()
    }
    VRuntime(_) => "<xptRt>"
  }
}

///|
/// Upstream CollectionHelper.toIterator(value, true) projection (used at
/// AbstractCellExpander.valueToIterator L113-115): list → items, null →
/// empty, scalar → singleton.
pub fn value_to_iterator(value : XptValue) -> Array[XptValue] {
  match value {
    VNull => []
    VList(items) => items
    other => [other]
  }
}

///|
/// Upstream XptCellModel semantic mirror: only the fields the portable
/// expand/layout face consumes (name/expandType/expandExpr/valueExpr/field/ds
/// + expand span/offset/inplace/max/min + shouldRemoveEmpty + extendCells
/// maps). expandExpr/valueExpr project as injected closures (the evaluator is
/// injected per the WI23 precedent — upstream IEvalAction invocation).
pub(all) struct XptCellModel {
  mut name : String
  mut expand_type : ExpandType?
  mut expand_action : ((XptRuntime) -> XptValue)?
  mut value_action : ((XptRuntime) -> XptValue)?
  mut field : String?
  mut ds : String?
  mut row_expand_span : Int32
  mut row_expand_offset : Int32
  mut col_expand_span : Int32
  mut col_expand_offset : Int32
  mut expand_inplace_count : Int32?
  mut expand_max_count : Int32?
  mut expand_min_count : Int32?
  mut should_remove_empty : Bool
  mut row_extend_cells : Map[String, Bool]
  mut col_extend_cells : Map[String, Bool]
}

///|
/// Upstream XptCellModel defaults: expandSpan defaults to 1 (getRowExpandSpan
/// model default; expanders read xptModel == null ? 1 : getRowExpandSpan).
pub fn XptCellModel::make(name : String) -> XptCellModel {
  {
    name,
    expand_type: None,
    expand_action: None,
    value_action: None,
    field: None,
    ds: None,
    row_expand_span: 1,
    row_expand_offset: 0,
    col_expand_span: 1,
    col_expand_offset: 0,
    expand_inplace_count: None,
    expand_max_count: None,
    expand_min_count: None,
    should_remove_empty: false,
    row_extend_cells: {},
    col_extend_cells: {},
  }
}

///|
/// Upstream XptRowModel semantic mirror (height/hidden/model face only; the
/// _gen template machinery lives in nop-excel = host side consumption).
pub(all) struct XptRowModel {
  mut height : Double?
  mut hidden : Bool
}

///|
pub fn XptRowModel::make() -> XptRowModel {
  { height: None, hidden: false, }
}

///|
/// Upstream XptSheetModel semantic mirror (name face; expand orchestration =
/// host ExpandedSheetEvaluator).
pub(all) struct XptSheetModel {
  mut name : String?
}

///|
pub fn XptSheetModel::make() -> XptSheetModel {
  { name: None, }
}

///|
/// Upstream ExcelColumnConfig semantic mirror (width/hidden face only).
pub(all) struct XptColumnModel {
  mut width : Double?
  mut hidden : Bool
}

///|
pub fn XptColumnModel::make() -> XptColumnModel {
  { width: None, hidden: false, }
}
