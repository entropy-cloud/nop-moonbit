// Coordinate face (Closed Adjudication (a)): mirror of upstream
// nop-report/nop-report-core/src/main/java/io/nop/report/core/coordinate/
// CellCoordinate.java:13 / CellLayerCoordinate.java:21 (pin 5b0e96ca,
// HEAD ancestor). Structs + toString(appendTo) semantics verbatim.

///|
/// Upstream CellCoordinate (L13): cellName + reverse/relative + position.
/// cellCoordinate ::= CellName (':' '!'? Position) ?
pub(all) struct CellCoordinate {
  mut cell_name : String
  mut reverse : Bool
  mut relative : Bool
  mut position : Int32
}

///|
/// Upstream CellCoordinate constructor defaults (L13-17).
pub fn CellCoordinate::make() -> CellCoordinate {
  { cell_name: "", reverse: false, relative: false, position: 0, }
}

///|
/// Upstream CellCoordinate.appendTo (L25-38): cellName, then when
/// position != 0 ": "!? (relative ? "+") position".
pub fn CellCoordinate::to_text(self : CellCoordinate) -> String {
  let buf = StringBuilder()
  buf.write_string(self.cell_name)
  if self.position != 0 {
    buf.write_string(":")
    if self.reverse {
      buf.write_string("!")
    }
    if self.relative && self.position > 0 {
      buf.write_string("+")
    }
    buf.write_string(self.position.to_string())
  }
  buf.to_string()
}

///|
/// Upstream CellCoordinate.toString (L19-23).
pub fn CellCoordinate::to_string(self : CellCoordinate) -> String {
  self.to_text()
}

///|
/// Upstream CellLayerCoordinate (L21): 单元格坐标表达式
/// cellLayerCoordinate ::= CellName ('[' cellCoordinates ';' cellCoordinates ']') ?
pub(all) struct CellLayerCoordinate {
  mut cell_name : String
  mut position : Int32
  mut row_coordinates : Array[CellCoordinate]?
  mut col_coordinates : Array[CellCoordinate]?
}

///|
/// Upstream CellLayerCoordinate constructor defaults (L22-25).
pub fn CellLayerCoordinate::make() -> CellLayerCoordinate {
  { cell_name: "", position: 0, row_coordinates: None, col_coordinates: None, }
}

///|
/// Upstream CellLayerCoordinate.hasParent (L27-33).
pub fn CellLayerCoordinate::has_parent(self : CellLayerCoordinate) -> Bool {
  match self.row_coordinates {
    Some(rows) => if rows.length() > 0 { return true }
    None => ()
  }
  match self.col_coordinates {
    Some(cols) => if cols.length() > 0 { return true }
    None => ()
  }
  false
}

///|
/// Upstream CellLayerCoordinate.appendCoordinates (L61-67): comma-joined.
fn append_coordinates(
  buf : StringBuilder,
  coordinates : Array[CellCoordinate],
) -> Unit {
  for i, coord in coordinates {
    if i != 0 {
      buf.write_string(",")
    }
    buf.write_string(coord.to_text())
  }
}

///|
/// Upstream CellLayerCoordinate.toString (L43-59): name + "[rows;cols]".
pub fn CellLayerCoordinate::to_string(self : CellLayerCoordinate) -> String {
  let buf = StringBuilder()
  buf.write_string(self.cell_name)
  if self.row_coordinates is Some(_) || self.col_coordinates is Some(_) {
    buf.write_string("[")
    if self.row_coordinates is Some(rows) {
      append_coordinates(buf, rows)
    }
    if self.col_coordinates is Some(cols) {
      buf.write_string(";")
      append_coordinates(buf, cols)
    }
    buf.write_string("]")
  }
  buf.to_string()
}

///|
/// nop-core CellPosition.toABString projection (0-based internal,
/// 1-based display; bijective base-26 column letters, A=0 —
/// CellReferenceHelper.convertNumToColString semantics).
pub fn position_to_ab_string(row_index : Int32, col_index : Int32) -> String {
  let chars : Array[Char] = []
  let mut remain = col_index + 1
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
  buf.write_string((row_index + 1).to_string())
  buf.to_string()
}
