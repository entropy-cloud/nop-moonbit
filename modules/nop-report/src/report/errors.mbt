// XptErrors error face (Closed Adjudication (a)): mirror of upstream
// XptErrors.java:10-38 code strings verbatim (pin 5b0e96ca, HEAD ancestor);
// ErrorCode.define = host → typed carrier per the nop-excel precedent.
// Also XptConstants pure-constant face (XptConstants.java:13) +
// ReportParamErrors / ReportAuthErrors constant faces (仅常量面可取).

///|
/// Upstream XptErrors ARG_* parameter names (L15-37 subset carried by the
/// portable face).
pub const ARG_SHEET_NAME : String = "sheetName"

///|
pub const ARG_CELL_POS : String = "cellPos"

///|
pub const ARG_ROW_PARENT : String = "rowParent"

///|
pub const ARG_COL_PARENT : String = "colParent"

///|
pub const ARG_DS_NAME : String = "dsName"

///|
pub const ARG_EXPR : String = "expr"

///|
pub const ARG_SIZE : String = "size"

///|
pub const ARG_MAX_ROWS : String = "maxRows"

///|
pub const ARG_MAX_DEPTH : String = "maxDepth"

///|
/// Upstream XptErrors error codes (L38-155), strings verbatim.
pub const ERR_XPT_INVALID_ROW_PARENT : String = "nop.err.xpt.invalid-row-parent"

///|
pub const ERR_XPT_INVALID_COL_PARENT : String = "nop.err.xpt.invalid-col-parent"

///|
pub const ERR_XPT_ROW_PARENT_CONTAINS_LOOP : String = "nop.err.xpt.row-parent-contains-loop"

///|
pub const ERR_XPT_COL_PARENT_CONTAINS_LOOP : String = "nop.err.xpt.col-parent-contains-loop"

///|
pub const ERR_XPT_MISSING_VAR_DS : String = "nop.err.xpt.missing-var-ds"

///|
pub const ERR_XPT_MISSING_VAR_CELL : String = "nop.err.xpt.missing-var-cell"

///|
pub const ERR_XPT_UNSUPPORTED_XPT_FILE_TYPE : String = "nop.err.xpt.unsupported-xpt-file-type"

///|
pub const ERR_XPT_UNSUPPORTED_RENDER_TYPE : String = "nop.err.xpt.unsupported-render-type"

///|
pub const ERR_XPT_TEMPLATE_NO_SHEET : String = "nop.err.xpt.template-no-sheet"

///|
pub const ERR_XPT_UNDEFINED_CELL_MODEL_PROP : String = "nop.err.xpt.undefined-cell-model-prop"

///|
pub const ERR_XPT_INVALID_DS_NAME : String = "nop.err.xpt.invalid-ds-name"

///|
pub const ERR_XPT_INVALID_FIELD_NAME : String = "nop.err.xpt.invalid-field-name"

///|
pub const ERR_XPT_INVALID_CELL_RANGE_EXPR : String = "nop.err.xpt.invalid-cell-range-expr"

///|
pub const ERR_XPT_CELL_EXPR_RESULT_NOT_ONE_CELL : String = "nop.err.xpt.cell-expr-result-not-one-cell"

///|
pub const ERR_XPT_CELL_EXPR_NO_DS_NAME : String = "nop.err.xpt.cell-expr-ds-name"

///|
pub const ERR_XPT_UNKNOWN_REPORT_MODEL : String = "nop.err.xpt.unknown-report-model"

///|
pub const ERR_XPT_SUBREPORT_ENGINE_UNAVAILABLE : String = "nop.err.xpt.subreport-engine-unavailable"

///|
pub const ERR_XPT_SUBREPORT_DEPTH_EXCEEDED : String = "nop.err.xpt.subreport-depth-exceeded"

///|
pub const ERR_XPT_SUBREPORT_PARAMS_ERROR : String = "nop.err.xpt.subreport-params-error"

///|
pub const ERR_XPT_COND_STYLE_EXPR_ERROR : String = "nop.err.xpt.cond-style-expr-error"

///|
pub const ERR_XPT_MAX_EXPAND_ROWS_EXCEEDED : String = "nop.err.xpt.max-expand-rows-exceeded"

///|
pub const ERR_XPT_INVALID_IMAGE_DATA : String = "nop.err.xpt.invalid-image-data"

///|
pub const ERR_XPT_NOT_SUPPORT_EXPR_IN_FORMULA : String = "nop.err.xpt.not-support-expr-in-formula"

///|
pub const ERR_XPT_INVALID_EXCEL_FORMULA : String = "nop.err.xpt.invalid-excel-formula"

///|
pub const ERR_XPT_EXCEL_READ_ROW_COUNT_EXCEED_LIMIT : String = "nop.err.xpt.excel-read-row-count-exceed-limit"

///|
/// Typed error carrier (upstream NopException(ErrorCode) projection; the
/// ErrorCode.define registry = host).
pub(all) suberror XptFail {
  /// Upstream ERR_XPT_MISSING_VAR_CELL (XptErrors.java L62-64; newError
  /// call sites in CellRangeExecutable L62/L66 + CellLayerCoordinateExecutable
  /// L63/L67).
  MissingVarCell
  /// Upstream ERR_XPT_MISSING_VAR_DS (L58-60): 数据集[{dsName}]不存在.
  MissingVarDs(String)
  /// Upstream ERR_XPT_MAX_EXPAND_ROWS_EXCEEDED (L135-138): 展开行数超过上限.
  MaxExpandRowsExceeded(String?, Int32)
}

///|
/// Upstream ErrorCode id face for a typed failure.
pub fn XptFail::code(self : XptFail) -> String {
  match self {
    MissingVarCell => ERR_XPT_MISSING_VAR_CELL
    MissingVarDs(_) => ERR_XPT_MISSING_VAR_DS
    MaxExpandRowsExceeded(_, _) => ERR_XPT_MAX_EXPAND_ROWS_EXCEEDED
  }
}

///|
/// Upstream XptConstants (L13+): variable names consumed by the portable
/// face (VAR_CELL row variable face + loop var names).
pub const VAR_CELL : String = "cell"

///|
pub const VAR_ROW : String = "row"

///|
pub const VAR_SHEET : String = "sheet"

///|
pub const VAR_TABLE : String = "table"

///|
pub const VAR_XPT_RENDER_TYPE : String = "xptRenderType"

///|
pub const VAR_SUBREPORT_DEPTH : String = "xptSubreportDepth"

///|
pub const MODEL_TYPE_XPT : String = "xpt"

///|
pub const FILE_TYPE_XPT_XML : String = "xpt.xml"

///|
pub const FILE_TYPE_XPT_XLSX : String = "xpt.xlsx"

///|
pub const STD_DOMAIN_REPORT_EXPR : String = "report-expr"

///|
/// Upstream XptConstants.KEY_SUM / KEY_ALL_SUM / KEY_RANK / KEY_ACCSUM.
pub const KEY_SUM : String = "SUM"

///|
pub const KEY_ALL_SUM : String = "ALL_SUM"

///|
pub const KEY_RANK : String = "RANK"

///|
pub const KEY_ACCSUM : String = "ACCSUM"

///|
/// Upstream XptConstants.DEFAULT_WIDTH (L93).
pub const DEFAULT_WIDTH : Double = 8.5

///|
/// Upstream ReportParamErrors code strings (仅常量面可取, Closed
/// Adjudication (a) 尾注).
pub const ERR_REPORT_PARAM_MISSING_REQUIRED : String = "nop.err.report.param.missing-required"

///|
pub const ERR_REPORT_PARAM_UNKNOWN : String = "nop.err.report.param.unknown"

///|
pub const ERR_REPORT_PARAM_TYPE_ERROR : String = "nop.err.report.param.type-error"

///|
/// Upstream ReportAuthErrors code strings (仅常量面可取, Closed
/// Adjudication (a) 尾注).
pub const ERR_REPORT_AUTH_REPORT_DENIED : String = "nop.err.report.auth.report-denied"

///|
pub const ERR_REPORT_AUTH_DATASOURCE_DENIED : String = "nop.err.report.auth.datasource-denied"
