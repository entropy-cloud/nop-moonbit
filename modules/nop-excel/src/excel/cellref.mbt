// Cell-reference face (Closed Adjudication (a)): A1-style cell references
// parsed/formatted over package-native CellPosition/CellRange structs.
// Upstream citations (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD
// ancestor):
// - nop-format/nop-excel/src/main/java/io/nop/excel/util/ExcelCellRef.java
//   L14/L73 (parse: SheetName!ABString, quoted sheet names, $C$2 and C2
//   forms, optional range).
// - nop-kernel/nop-core/src/main/java/io/nop/core/model/table/
//   utils/CellReferenceHelper.java L38 convertNumToColString (bijective
//   base-26: remainder 0 maps to 26), L71 convertColStringToIndex
//   (leading-$ allowed only), L92 parsePositionABString (col/row split at
//   first digit, single leading $ stripped, trailing $ stripped).
// - nop-kernel/nop-core/src/main/java/io/nop/core/model/table/
//   CellPosition.java (toABString L131 form, MAX_ROWS=1048576, MAX_COLS=65536,
//   NONE) and CellRange.java (fromABString L101 / toABString L116).
// Upstream dependencies io.nop.core CellPosition/CellRange +
// StringHelper/NopException are carried as in-package projections (Closed
// Adjudication (a) closure note); nop-core is not imported (WI11
// declared-unconsumed).

///|
/// Upstream CellPosition.MAX_ROWS = 1024*1024.
pub const MAX_ROWS : Int32 = 1048576

///|
/// Upstream CellPosition.MAX_COLS = 65536.
pub const MAX_COLS : Int32 = 65536

///|
/// Upstream CellPosition.NONE_NAME ("none").
pub const NONE_NAME : String = "none"

///|
/// Package-native projection of upstream io.nop.core.model.table.CellPosition
/// (row/col 0-based; -1 = whole col / whole row; both -1 = NONE).
#derive(Eq, Debug)
pub struct CellPosition {
  row_index : Int32
  col_index : Int32
}

///|
/// Package-native projection of upstream io.nop.core.model.table.CellRange.
#derive(Eq, Debug)
pub struct CellRange {
  first_row_index : Int32
  first_col_index : Int32
  last_row_index : Int32
  last_col_index : Int32
}

///|
/// Package-native projection of upstream io.nop.excel.util.ExcelCellRef
/// (sheet name optional; empty sheet name projected to None per upstream
/// StringHelper.isEmpty normalization).
#derive(Eq, Debug)
pub struct ExcelCellRef {
  sheet_name : String?
  cell_range : CellRange
}

///|
/// Upstream CellPosition.NONE (-1,-1).
pub fn CellPosition::none() -> CellPosition {
  { row_index: -1, col_index: -1, }
}

///|
/// Upstream CellPosition.is_none().
pub fn CellPosition::is_none(self : CellPosition) -> Bool {
  self.row_index == -1 && self.col_index == -1
}

///|
/// Upstream CellPosition.is_whole_row (colIndex < 0).
pub fn CellPosition::is_whole_row(self : CellPosition) -> Bool {
  self.col_index < 0
}

///|
/// Upstream CellPosition.is_whole_col (rowIndex < 0).
pub fn CellPosition::is_whole_col(self : CellPosition) -> Bool {
  self.row_index < 0
}

///|
/// Upstream CellReferenceHelper.convertNumToColString (L38-55): bijective
/// base-26 over 1-based excelColNum, remainder 0 -> 26 ('Z'-anchored).
pub fn index_to_col_letters(col : Int32) -> String {
  let excel_col_num = col + 1
  // upstream StringBuilder.insert(0, ...) prepends; collect then emit reversed
  let chars : Array[Char] = []
  let mut remain = excel_col_num
  while remain > 0 {
    let mut part = remain % 26
    if part == 0 {
      part = 26
    }
    remain = (remain - part) / 26
    chars.push(Int32::unsafe_to_char(part + 64))
  }
  let buf = StringBuilder()
  for i in 0..<chars.length() {
    buf.write_char(chars[chars.length() - 1 - i])
  }
  buf.to_string()
}

///|
/// Upstream CellReferenceHelper.convertColStringToIndex (L71-90): empty -> -1;
/// '$' allowed only at position 0; uppercase-insensitive via toUpperCase.
pub fn col_letters_to_index(ref_str : String) -> Int32 {
  if ref_str.is_empty() {
    return -1
  }
  let mut retval = 0
  for i in 0..<ref_str.length() {
    let c = ref_str.get_char(i).unwrap()
    if c == '$' {
      if i == 0 {
        continue
      }
      // upstream throws IllegalArgumentException for a mid-part '$'; the
      // guarded caller (parse_position_ab_string) rejects it earlier —
      // this branch mirrors the throw as an unreachable abort.
      abort("Bad col ref format")
    }
    let up = if c >= 'a' && c <= 'z' {
      Int32::unsafe_to_char(c.to_int() - 32)
    } else {
      c
    }
    retval = retval * 26 + (up.to_int() - 'A'.to_int() + 1)
  }
  retval - 1
}

///|
fn parse_int(s : String) -> Int32? {
  if s.is_empty() {
    return None
  }
  let mut v = 0
  let mut i = 0
  if s.get_char(0) == Some('-') {
    i = 1
    if s.length() == 1 {
      return None
    }
  }
  for j in i..<s.length() {
    let c = s.get_char(j).unwrap()
    let d = c.to_int()
    if d < '0'.to_int() || d > '9'.to_int() {
      return None
    }
    v = v * 10 + (d - '0'.to_int())
  }
  Some(if i == 1 { -v } else { v })
}

///|
fn substring(s : String, begin : Int32, end : Int32) -> String {
  let buf = StringBuilder()
  for i in begin..<end {
    buf.write_char(s.get_char(i).unwrap())
  }
  buf.to_string()
}

///|
/// Upstream CellReferenceHelper.parsePositionABString (L92-125): "none" ->
/// NONE; col part = letters before the first digit ('$' stripped head/tail);
/// row part empty -> rowIndex -1; non-numeric row -> typed failure
/// (upstream ConvertHelper.toInt -> NopException).
pub fn parse_position_ab_string(
  ab_str : String,
) -> Result[CellPosition, ExcelFail] {
  if ab_str.is_empty() {
    return Err(FailInvalidCellRef(ab_str))
  }
  if ab_str == NONE_NAME {
    return Ok(CellPosition::none())
  }
  let mut p = 0
  for i in 0..<ab_str.length() {
    let c = ab_str.get_char(i).unwrap()
    if c >= '0' && c <= '9' {
      break
    }
    p = i + 1
  }
  let mut col_str = substring(ab_str, 0, p)
  let row_str = substring(ab_str, p, ab_str.length())
  if col_str.get_char(0) == Some('$') {
    col_str = substring(col_str, 1, col_str.length())
  }
  if col_str.length() > 0 && col_str.get_char(col_str.length() - 1) == Some('$') {
    col_str = substring(col_str, 0, col_str.length() - 1)
  }
  // guard the upstream mid-'$' IllegalArgumentException as a typed failure
  for i in 0..<col_str.length() {
    if col_str.get_char(i).unwrap() == '$' && i != 0 {
      return Err(FailBadColRef(ab_str))
    }
  }
  let col_index = col_letters_to_index(col_str)
  let row_index = if row_str.is_empty() {
    Ok(-1)
  } else {
    match parse_int(row_str) {
      Some(n) => Ok(n - 1)
      None => Err(FailInvalidCellRef(ab_str))
    }
  }
  let row = match row_index {
    Err(e) => return Err(e)
    Ok(r) => r
  }
  // mirror the upstream CellPosition constructor guards (CellPosition.java
  // L44-53): both-negative -> invalid; row >= MAX_ROWS or col >= MAX_COLS ->
  // invalid (upstream NopException(ERR_TABLE_INVALID_CELL_REF))
  if row < 0 && col_index < 0 {
    return Err(FailInvalidCellRef(ab_str))
  }
  if row >= MAX_ROWS || col_index >= MAX_COLS {
    return Err(FailInvalidCellRef(ab_str))
  }
  Ok({ row_index: row, col_index, })
}

///|
/// Upstream CellPosition.toABString(rowIndex, colIndex, rowAbs, colAbs)
/// (L131-155): none -> "none"; $ before letters when colAbs, $ before row
/// number when rowAbs.
pub fn position_to_ab_string(
  row_index : Int32,
  col_index : Int32,
  row_abs : Bool,
  col_abs : Bool,
) -> String {
  if row_index == -1 && col_index == -1 {
    return NONE_NAME
  }
  let buf = StringBuilder()
  if col_index >= 0 {
    if col_abs {
      buf.write_char('$')
    }
    buf.write_string(index_to_col_letters(col_index))
  }
  if row_index >= 0 {
    if row_abs {
      buf.write_char('$')
    }
    buf.write_string((row_index + 1).to_string())
  }
  buf.to_string()
}

///|
/// Upstream CellPosition.toABString() default (relative).
pub fn CellPosition::to_ab_string(self : CellPosition) -> String {
  position_to_ab_string(self.row_index, self.col_index, false, false)
}

///|
/// Upstream CellPosition.toRCString(rowIndex, colIndex) (L125-136): none
/// pair -> NONE_RC_NAME projection; whole col -> "C"+(c+1); whole row ->
/// "R"+(r+1); else "R(r+1)C(c+1)".
pub fn position_to_rc_string(row_index : Int32, col_index : Int32) -> String {
  if row_index < 0 {
    if row_index == -1 && col_index == -1 {
      return "R-1C-1"
    }
    return "C" + (col_index + 1).to_string()
  }
  if col_index < 0 {
    return "R" + (row_index + 1).to_string()
  }
  "R" + (row_index + 1).to_string() + "C" + (col_index + 1).to_string()
}

///|
/// Upstream CellRange.fromABString (CellRange.java L101-113): "A1" single
/// position or "A1:B2" pair (each half via parse_position_ab_string).
pub fn CellRange::from_ab_string(str : String) -> Result[CellRange, ExcelFail] {
  if str.is_empty() {
    return Err(FailInvalidCellRef(str))
  }
  let mut sep = -1
  for i in 0..<str.length() {
    if str.get_char(i).unwrap() == ':' {
      sep = i
      break
    }
  }
  if sep < 0 {
    match parse_position_ab_string(str) {
      Err(e) => Err(e)
      Ok(pos) =>
        if pos.is_none() {
          Err(FailInvalidCellRef(str))
        } else {
          Ok({
            first_row_index: pos.row_index,
            first_col_index: pos.col_index,
            last_row_index: pos.row_index,
            last_col_index: pos.col_index,
          })
        }
    }
  } else {
    let first = parse_position_ab_string(substring(str, 0, sep))
    let last = parse_position_ab_string(substring(str, sep + 1, str.length()))
    match (first, last) {
      (Ok(f), Ok(l)) =>
        if f.is_none() || l.is_none() {
          Err(FailInvalidCellRef(str))
        } else {
          Ok({
            first_row_index: f.row_index,
            first_col_index: f.col_index,
            last_row_index: l.row_index,
            last_col_index: l.col_index,
          })
        }
      _ => Err(FailInvalidCellRef(str))
    }
  }
}

///|
/// Upstream CellRange.toABString (CellRange.java L116-125).
pub fn CellRange::to_ab_string(
  self : CellRange,
  row_abs : Bool,
  col_abs : Bool,
) -> String {
  let first = position_to_ab_string(
    self.first_row_index,
    self.first_col_index,
    row_abs,
    col_abs,
  )
  let last = position_to_ab_string(
    self.last_row_index,
    self.last_col_index,
    row_abs,
    col_abs,
  )
  if first == last {
    first
  } else {
    first + ":" + last
  }
}

///|
/// Upstream CellRange.toABString() default (relative).
pub fn CellRange::to_ab_string_rel(self : CellRange) -> String {
  self.to_ab_string(false, false)
}

///|
/// Upstream CellRange.changeSize (grow from first cell).
pub fn CellRange::change_size(
  self : CellRange,
  row_size : Int32,
  col_size : Int32,
) -> CellRange {
  {
    ..self,
    last_row_index: self.first_row_index + row_size - 1,
    last_col_index: self.first_col_index + col_size - 1,
  }
}

///|
/// Upstream ExcelCellRef.safeSheetName (ExcelCellRef.java L40-52): empty ->
/// "''"; safe word -> bare; else single quotes with internal quotes doubled.
pub fn safe_sheet_name(sheet_name : String) -> String {
  if sheet_name.is_empty() {
    return "''"
  }
  if is_safe_word_string(sheet_name) {
    return sheet_name
  }
  let buf = StringBuilder()
  buf.write_char('\'')
  for i in 0..<sheet_name.length() {
    let c = sheet_name.get_char(i).unwrap()
    if c == '\'' {
      buf.write_string("''")
    } else {
      buf.write_char(c)
    }
  }
  buf.write_char('\'')
  buf.to_string()
}

///|
/// Upstream StringHelper.isSafeWordString projection: [A-Za-z0-9_$]+ with a
/// non-digit head (conservative word form).
fn is_safe_word_string(s : String) -> Bool {
  if s.is_empty() {
    return false
  }
  let head = s.get_char(0).unwrap().to_int()
  let head_ok = (head >= 'A'.to_int() && head <= 'Z'.to_int()) ||
    (head >= 'a'.to_int() && head <= 'z'.to_int()) ||
    head == '_'.to_int()
  if !head_ok {
    return false
  }
  for i in 0..<s.length() {
    let v = s.get_char(i).unwrap().to_int()
    let ok = (v >= 'A'.to_int() && v <= 'Z'.to_int()) ||
      (v >= 'a'.to_int() && v <= 'z'.to_int()) ||
      (v >= '0'.to_int() && v <= '9'.to_int()) ||
      v == '_'.to_int() ||
      v == '$'.to_int()
    if !ok {
      return false
    }
  }
  true
}

///|
/// Upstream ExcelCellRef.toString (ExcelCellRef.java L23-27): bare range or
/// safeSheetName!ABString.
pub fn ExcelCellRef::to_ref_string(self : ExcelCellRef) -> String {
  match self.sheet_name {
    None => self.cell_range.to_ab_string_rel()
    Some(name) =>
      safe_sheet_name(name) + "!" + self.cell_range.to_ab_string_rel()
  }
}

///|
/// Upstream ExcelCellRef.parse (ExcelCellRef.java L73-108): null/empty ->
/// error face projection (upstream returns null; typed Result carries the
/// closed failure); "none" -> error; optional quoted SheetName! prefix;
/// range half via CellRange.fromABString; empty unquoted sheet -> error.
pub fn parse_cell_ref(text : String) -> Result[ExcelCellRef, ExcelFail] {
  if text.is_empty() || text == NONE_NAME {
    return Err(FailInvalidCellRef(text))
  }
  let mut sheet_name : String? = None
  let mut cell_ref_str = text
  let mut exclamation_pos = -1
  for i in 0..<text.length() {
    if text.get_char(i).unwrap() == '!' {
      exclamation_pos = i
      break
    }
  }
  if exclamation_pos >= 0 {
    let mut name = substring(text, 0, exclamation_pos)
    cell_ref_str = substring(text, exclamation_pos + 1, text.length())
    if name.length() >= 2 &&
      name.get_char(0) == Some('\'') &&
      name.get_char(name.length() - 1) == Some('\'') {
      // strip outer quotes, un-double inner quotes (L91-93)
      let inner = substring(name, 1, name.length() - 1)
      let buf = StringBuilder()
      let mut k = 0
      while k < inner.length() {
        let c = inner.get_char(k).unwrap()
        if c == '\'' &&
          k + 1 < inner.length() &&
          inner.get_char(k + 1).unwrap() == '\'' {
          buf.write_char('\'')
          k = k + 2
        } else {
          buf.write_char(c)
          k = k + 1
        }
      }
      name = buf.to_string()
    }
    if name.is_empty() {
      return Err(FailInvalidCellRef(cell_ref_str))
    }
    sheet_name = Some(name)
  }
  match CellRange::from_ab_string(cell_ref_str) {
    Err(_) => Err(FailInvalidCellRef(cell_ref_str))
    Ok(range) => Ok({ sheet_name, cell_range: range, })
  }
}
