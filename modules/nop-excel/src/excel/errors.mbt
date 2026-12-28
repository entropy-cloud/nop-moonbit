// ExcelErrors error face (Closed Adjudication (a)): mirror of the upstream
// ErrorCode/suberror face, projected to a typed error enum + code strings.
// Upstream citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD
// ancestor): nop-format/nop-excel/src/main/java/io/nop/excel/ExcelErrors.java
// (160 lines) — ARG_* parameter names + nop.err.excel.* codes for the
// portable closed face; the import-model/validation code bodies ride the
// host-excluded helper families (adjudication (b)) and are carried as code
// strings only.

///|
/// Upstream ExcelErrors.ARG_SHEET_NAME.
pub const ARG_SHEET_NAME : String = "sheetName"

///|
/// Upstream ExcelErrors.ARG_ALLOWED_NAMES.
pub const ARG_ALLOWED_NAMES : String = "allowedNames"

///|
/// Upstream ExcelErrors.ARG_CELL_POS.
pub const ARG_CELL_POS : String = "cellPos"

///|
/// Upstream ExcelErrors.ARG_ROW_NUMBER.
pub const ARG_ROW_NUMBER : String = "rowNumber"

///|
/// Upstream ExcelErrors.ARG_COL_NUMBER.
pub const ARG_COL_NUMBER : String = "colNumber"

///|
/// Upstream ExcelErrors.ARG_FIELD_LABEL.
pub const ARG_FIELD_LABEL : String = "fieldLabel"

///|
/// Upstream ExcelErrors.ARG_NAME_PATTERN.
pub const ARG_NAME_PATTERN : String = "namePattern"

///|
/// Upstream ExcelErrors.ARG_CELL_REF.
pub const ARG_CELL_REF : String = "cellRef"

///|
/// Upstream ExcelErrors.ARG_ERROR_DESC.
pub const ARG_ERROR_DESC : String = "errorDesc"

///|
/// Upstream error-code strings (ExcelErrors.java define(...) first args),
/// closed to the codes whose faces live in this package's surface.
pub const ERR_EXCEL_INVALID_CELL_REF : String = "nop.err.excel.invalid-cell-ref"

///|
pub const ERR_EXCEL_UNKNOWN_SHEET : String = "nop.err.excel.unknown-sheet"

///|
/// Typed error face: cell-reference parse failures carry
/// ERR_EXCEL_INVALID_CELL_REF with the offending ARG_CELL_REF text
/// (ExcelCellRef.java L96-97/L103-104); date-parse failures project the
/// upstream IllegalArgumentException messages.
#derive(Eq, Debug)
pub enum ExcelFail {
  FailInvalidCellRef(String) // ARG_CELL_REF payload
  FailBadColRef(String) // upstream "Bad col ref format" throw
}

///|
/// Upstream ErrorCode id for a typed failure.
pub fn ExcelFail::code(self : ExcelFail) -> String {
  match self {
    FailInvalidCellRef(_) => ERR_EXCEL_INVALID_CELL_REF
    FailBadColRef(_) => ERR_EXCEL_INVALID_CELL_REF
  }
}
