// Expanded layout model (Closed Adjudication (a)): mirror of upstream
// model/ExpandedTable.java / ExpandedSheet.java / ExpandedRow.java /
// ExpandedCol.java (pin 5b0e96ca). Rows/cols are managed symmetrically
// (ExpandedTable.java L35-37 comment); the grid is a singly-linked
// right/down cell graph; insert/remove rewires links per the upstream
// algorithm. Named-cell registry + assigned index bookkeeping are carried
// with seq-based identity (MoonBit maps are structural).

///|
/// Upstream ExpandedRow.java:21.
pub(all) struct ExpandedRow {
  mut seq : Int32
  mut model : XptRowModel?
  mut assigned_row_index : Int32
  mut id : String?
  mut style_id : String?
  mut first_cell : ExpandedCell?
  mut table : ExpandedTable?
  mut height : Double?
  mut hidden : Bool
  mut removed : Bool
  mut newly_created : Bool
  mut generator_cell : ExpandedCell?
}

///|
pub fn ExpandedRow::make(table : ExpandedTable) -> ExpandedRow {
  {
    seq: table.next_seq(),
    model: None,
    assigned_row_index: -1,
    id: None,
    style_id: None,
    first_cell: None,
    table: Some(table),
    height: None,
    hidden: false,
    removed: false,
    newly_created: false,
    generator_cell: None,
  }
}

///|
/// Upstream isNewlyCreated / getGeneratorCell (L49-63).
pub fn ExpandedRow::get_row_index(self : ExpandedRow) -> Int32 {
  let table = self.table.unwrap()
  if self.assigned_row_index >= 0 {
    return self.assigned_row_index
  }
  table.row_position(self)
}

///|
/// Upstream getCell (L117-125).
pub fn ExpandedRow::get_cell(
  self : ExpandedRow,
  col_index : Int32,
) -> ExpandedCell? {
  let mut cell = self.first_cell
  let mut i = 0
  while i < col_index {
    match cell {
      None => return None
      Some(c) => cell = c.right
    }
    i = i + 1
  }
  cell
}

///|
/// Upstream getCells (L129-137).
pub fn ExpandedRow::get_cells(self : ExpandedRow) -> Array[ExpandedCell] {
  let ret : Array[ExpandedCell] = []
  let mut cell = self.first_cell
  while cell is Some(c) {
    ret.push(c)
    cell = c.right
  }
  ret
}

///|
/// Upstream forEachCell (L193-199).
pub fn ExpandedRow::for_each_cell(
  self : ExpandedRow,
  action : (ExpandedCell) -> Unit,
) -> Unit {
  let mut cell = self.first_cell
  while cell is Some(c) {
    action(c)
    cell = c.right
  }
}

///|
/// Upstream forEachRealCell (L183-191).
pub fn ExpandedRow::for_each_real_cell(
  self : ExpandedRow,
  action : (ExpandedCell) -> Unit,
) -> Unit {
  let mut cell = self.first_cell
  while cell is Some(c) {
    if !c.is_proxy_cell() {
      action(c)
    }
    cell = c.right
  }
}

///|
/// Upstream getExpandGroup (L262-271).
pub fn ExpandedRow::get_expand_group(self : ExpandedRow) -> String? {
  let mut cell = self.first_cell
  while cell is Some(c) {
    if c.row_parent is Some(p) {
      let buf = StringBuilder()
      buf.write_string("row-")
      buf.write_string(p.get_row_index().to_string())
      return Some(buf.to_string())
    }
    cell = c.right
  }
  None
}

///|
/// Upstream isExpandGroupHeader (L273-285).
pub fn ExpandedRow::is_expand_group_header(self : ExpandedRow) -> Bool {
  match self.table {
    None => false
    Some(table) => {
      let my_index = self.get_row_index()
      let buf = StringBuilder()
      buf.write_string("row-")
      buf.write_string(my_index.to_string())
      let group = buf.to_string()
      for row in table.rows {
        if row.seq != self.seq {
          match row.get_expand_group() {
            Some(g) => if g == group { return true }
            None => ()
          }
        }
      }
      false
    }
  }
}

///|
/// Upstream useNextRowStyle (L297-306).
pub fn ExpandedRow::use_next_row_style(self : ExpandedRow) -> Unit {
  let mut cell = self.first_cell
  while cell is Some(c) {
    if c.down is Some(down) {
      c.style_id = down.style_id
    }
    cell = c.right
  }
}

///|
/// Upstream visitTwoRow (L201-212).
pub fn ExpandedRow::visit_two_row(
  row1 : ExpandedRow,
  row2 : ExpandedRow,
  processor : &ITwoCellProcessor,
) -> Unit {
  let mut c1 = row1.first_cell
  let mut c2 = row2.first_cell
  let mut index = 0
  while c1 is Some(a) {
    processor.process(a, c2, index)
    index = index + 1
    c1 = a.right
    c2 = match c2 {
      Some(b) => b.right
      None => None
    }
  }
}

///|
/// Upstream visitThreeRow (L214-228).
pub fn ExpandedRow::visit_three_row(
  row1 : ExpandedRow,
  row2 : ExpandedRow,
  row3 : ExpandedRow,
  processor : &IThreeCellProcessor,
) -> Unit {
  let mut c1 = row1.first_cell
  let mut c2 = row2.first_cell
  let mut c3 = row3.first_cell
  let mut index = 0
  while c1 is Some(a) {
    processor.process(a, c2, c3, index)
    index = index + 1
    c1 = a.right
    c2 = match c2 {
      Some(b) => b.right
      None => None
    }
    c3 = match c3 {
      Some(b) => b.right
      None => None
    }
  }
}

///|
/// Upstream ITwoCellProcessor.java face.
pub(open) trait ITwoCellProcessor {
  fn process(Self, c1 : ExpandedCell, c2 : ExpandedCell?, index : Int32) -> Unit
}

///|
/// Upstream IThreeCellProcessor.java face.
pub(open) trait IThreeCellProcessor {
  fn process(
    Self,
    c1 : ExpandedCell,
    c2 : ExpandedCell?,
    c3 : ExpandedCell?,
    index : Int32,
  ) -> Unit
}

///|
/// Upstream ExpandedCol.java:20.
pub(all) struct ExpandedCol {
  mut seq : Int32
  mut col_model : XptColumnModel?
  mut assigned_col_index : Int32
  mut style_id : String?
  mut first_cell : ExpandedCell?
  mut table : ExpandedTable?
  mut removed : Bool
  mut newly_created : Bool
  mut generator_cell : ExpandedCell?
}

///|
pub fn ExpandedCol::make(table : ExpandedTable) -> ExpandedCol {
  {
    seq: table.next_seq(),
    col_model: None,
    assigned_col_index: -1,
    style_id: None,
    first_cell: None,
    table: Some(table),
    removed: false,
    newly_created: false,
    generator_cell: None,
  }
}

///|
/// Upstream getWidth (L68-75) + isHidden (L82-84).
pub fn ExpandedCol::get_width(
  self : ExpandedCol,
  default_width : Double,
) -> Double {
  match self.col_model {
    Some(m) =>
      match m.width {
        Some(w) => w
        None => default_width
      }
    None => default_width
  }
}

///|
pub fn ExpandedCol::is_hidden(self : ExpandedCol) -> Bool {
  match self.col_model {
    Some(m) => m.hidden
    None => false
  }
}

///|
/// Upstream getColIndex (L140-144).
pub fn ExpandedCol::get_col_index(self : ExpandedCol) -> Int32 {
  let table = self.table.unwrap()
  if self.assigned_col_index >= 0 {
    return self.assigned_col_index
  }
  table.col_position(self)
}

///|
/// Upstream getCell (L111-119).
pub fn ExpandedCol::get_cell(
  self : ExpandedCol,
  row_index : Int32,
) -> ExpandedCell? {
  let mut cell = self.first_cell
  let mut i = 0
  while i < row_index {
    match cell {
      None => return None
      Some(c) => cell = c.down
    }
    i = i + 1
  }
  cell
}

///|
/// Upstream forEachCell (L51-57).
pub fn ExpandedCol::for_each_cell(
  self : ExpandedCol,
  action : (ExpandedCell) -> Unit,
) -> Unit {
  let mut cell = self.first_cell
  while cell is Some(c) {
    action(c)
    cell = c.down
  }
}

///|
/// Upstream useNextColStyle (L179-188).
pub fn ExpandedCol::use_next_col_style(self : ExpandedCol) -> Unit {
  let mut cell = self.first_cell
  while cell is Some(c) {
    if c.right is Some(right) {
      c.style_id = right.style_id
    }
    cell = c.down
  }
}

///|
/// Upstream visitTwoCol (L150-161).
pub fn ExpandedCol::visit_two_col(
  col1 : ExpandedCol,
  col2 : ExpandedCol,
  processor : &ITwoCellProcessor,
) -> Unit {
  let mut c1 = col1.first_cell
  let mut c2 = col2.first_cell
  let mut index = 0
  while c1 is Some(a) {
    processor.process(a, c2, index)
    index = index + 1
    c1 = a.down
    c2 = match c2 {
      Some(b) => b.down
      None => None
    }
  }
}

///|
/// Upstream visitThreeCol (L163-177).
pub fn ExpandedCol::visit_three_col(
  col1 : ExpandedCol,
  col2 : ExpandedCol,
  col3 : ExpandedCol,
  processor : &IThreeCellProcessor,
) -> Unit {
  let mut c1 = col1.first_cell
  let mut c2 = col2.first_cell
  let mut c3 = col3.first_cell
  let mut index = 0
  while c1 is Some(a) {
    processor.process(a, c2, c3, index)
    index = index + 1
    c1 = a.down
    c2 = match c2 {
      Some(b) => b.down
      None => None
    }
    c3 = match c3 {
      Some(b) => b.down
      None => None
    }
  }
}

///|
/// Upstream ExpandedSheet.java:23 (name/model/table face; page setup /
/// images / charts / validations / protection = host renderer face).
pub(all) struct ExpandedSheet {
  mut model : XptSheetModel?
  mut name : String?
  mut table : ExpandedTable
}

///|
/// Upstream ExpandedSheet(XptSheetModel, ExpandedTable) (L38-42).
pub fn ExpandedSheet::make(
  model : XptSheetModel?,
  table : ExpandedTable,
) -> ExpandedSheet {
  let sheet = { model, name: None, table, }
  table.sheet = Some(sheet)
  sheet
}

///|
/// Upstream ExpandedTable.java:38.
pub(all) struct ExpandedTable {
  mut rows : Array[ExpandedRow]
  mut cols : Array[ExpandedCol]
  mut sheet : ExpandedSheet?
  mut id : String?
  mut style_id : String?
  mut named_cells : Map[String, Array[ExpandedCell]]
  /// NopReportCoreConfigs.CFG_MAX_EXPAND_ROWS projection (L318-333): 全局
  /// 展开行数上限（fail-fast 防 OOM）; 0 = unlimited.
  mut max_expand_rows : Int32
  mut seq_counter : Int32
}

///|
pub fn ExpandedTable::make() -> ExpandedTable {
  {
    rows: [],
    cols: [],
    sheet: None,
    id: None,
    style_id: None,
    named_cells: Map([]),
    max_expand_rows: 0,
    seq_counter: 0,
  }
}

///|
/// Sequence bookkeeping (identity carrier for structural-keyed maps).
pub fn ExpandedTable::next_seq(self : ExpandedTable) -> Int32 {
  self.seq_counter = self.seq_counter + 1
  self.seq_counter
}

///|
/// Upstream initEmptyTable (L102-111) + ExpandedTable(rowCount, colCount)
/// (L51-53).
pub fn ExpandedTable::make_empty(
  row_count : Int32,
  col_count : Int32,
) -> ExpandedTable raise XptFail {
  let table = ExpandedTable::make()
  for _i in 0..<col_count {
    let col = ExpandedCol::make(table)
    table.cols.push(col)
  }
  for i in 0..<row_count {
    let _ = table.insert_empty_row(i)
  }
  table
}

///|
/// Upstream row identity position (getRowIndex fallback
/// table.getRows().indexOf(this) L287-291).
pub fn ExpandedTable::row_position(
  self : ExpandedTable,
  row : ExpandedRow,
) -> Int32 {
  for i, r in self.rows {
    if r.seq == row.seq {
      return i
    }
  }
  -1
}

///|
/// Upstream col identity position (getColIndex fallback L140-144).
pub fn ExpandedTable::col_position(
  self : ExpandedTable,
  col : ExpandedCol,
) -> Int32 {
  for i, c in self.cols {
    if c.seq == col.seq {
      return i
    }
  }
  -1
}

///|
/// Upstream assignRowIndexAndColIndex (L90-100).
pub fn ExpandedTable::assign_row_and_col_indexes(self : ExpandedTable) -> Unit {
  for i, row in self.rows {
    row.assigned_row_index = i
  }
  for i, col in self.cols {
    col.assigned_col_index = i
  }
}

///|
/// Upstream addNamedCell (L175-178).
pub fn ExpandedTable::add_named_cell(
  self : ExpandedTable,
  cell : ExpandedCell,
) -> Unit {
  let name = cell.name_or_empty()
  match self.named_cells.get(name) {
    Some(list) => list.push(cell)
    None => self.named_cells.set(name, [cell])
  }
}

///|
/// Upstream getNamedCells (L180-182).
pub fn ExpandedTable::get_named_cells(
  self : ExpandedTable,
  cell_name : String,
) -> Array[ExpandedCell]? {
  self.named_cells.get(cell_name)
}

///|
/// Upstream getNamedCell (L184-187): first or null.
pub fn ExpandedTable::get_named_cell(
  self : ExpandedTable,
  cell_name : String,
) -> ExpandedCell? {
  match self.named_cells.get(cell_name) {
    Some(list) => if list.length() > 0 { Some(list[0]) } else { None }
    None => None
  }
}

///|
/// Upstream getLastNamedCell (L189-194).
pub fn ExpandedTable::get_last_named_cell(
  self : ExpandedTable,
  cell_name : String,
) -> ExpandedCell? {
  match self.named_cells.get(cell_name) {
    Some(list) =>
      if list.length() > 0 {
        Some(list[list.length() - 1])
      } else {
        None
      }
    None => None
  }
}

///|
/// Upstream checkMaxExpandRows (L322-333): fail-fast 防 OOM.
pub fn ExpandedTable::check_max_expand_rows(
  self : ExpandedTable,
) -> Unit raise XptFail {
  let max = self.max_expand_rows
  if max <= 0 {
    return
  }
  if self.rows.length() >= max {
    let sheet_name = match self.sheet {
      Some(s) => s.name
      None => None
    }
    raise MaxExpandRowsExceeded(sheet_name, max)
  }
}

///|
/// Upstream makeRow (L335-345).
pub fn ExpandedTable::make_row(
  self : ExpandedTable,
  index : Int32,
) -> ExpandedRow raise XptFail {
  if index < self.rows.length() {
    return self.rows[index]
  }
  let mut row = self.rows[0]
  for i = self.rows.length(); i <= index; i = i + 1 {
    row = self.insert_empty_row(i)
  }
  row
}

///|
/// Upstream makeCol (L347-357).
pub fn ExpandedTable::make_col(
  self : ExpandedTable,
  index : Int32,
) -> ExpandedCol {
  if index < self.cols.length() {
    return self.cols[index]
  }
  let mut col = self.cols[0]
  for i = self.cols.length(); i <= index; i = i + 1 {
    col = self.insert_empty_col(i)
  }
  col
}

///|
/// Upstream newRow (L425-442): builds the right-linked cell chain.
fn new_row(table : ExpandedTable) -> ExpandedRow {
  let row = ExpandedRow::make(table)
  let mut prev_cell : ExpandedCell? = None
  for _i, _col in table.cols {
    let cell = ExpandedCell::make()
    cell.seq = table.next_seq()
    cell.row = Some(row)
    match prev_cell {
      None => {
        prev_cell = Some(cell)
        row.first_cell = Some(cell)
      }
      Some(p) => {
        p.right = Some(cell)
        prev_cell = Some(cell)
      }
    }
  }
  row
}

///|
/// Upstream newCol (L444-461): builds the down-linked cell chain.
fn new_col(table : ExpandedTable) -> ExpandedCol {
  let col = ExpandedCol::make(table)
  let mut prev_cell : ExpandedCell? = None
  for _i, _row in table.rows {
    let cell = ExpandedCell::make()
    cell.seq = table.next_seq()
    cell.col = Some(col)
    match prev_cell {
      None => {
        prev_cell = Some(cell)
        col.first_cell = Some(cell)
      }
      Some(p) => {
        p.down = Some(cell)
        prev_cell = Some(cell)
      }
    }
  }
  col
}

///|
/// Upstream insertEmptyRow (L362-392).
pub fn ExpandedTable::insert_empty_row(
  self : ExpandedTable,
  index : Int32,
) -> ExpandedRow raise XptFail {
  self.check_max_expand_rows()
  let row = new_row(self)
  if index == 0 {
    let mut cell_opt = row.first_cell
    for _i, col in self.cols {
      match cell_opt {
        None => break
        Some(cell) => {
          cell.down = col.first_cell
          cell.col = Some(col)
          col.first_cell = Some(cell)
          cell_opt = cell.right
        }
      }
    }
    self.rows.insert(0, row)
  } else {
    let prev_row = self.rows[index - 1]
    self.rows.insert(index, row)
    let mut prev_cell = prev_row.first_cell
    let mut cell = row.first_cell
    while prev_cell is Some(pc) {
      match cell {
        Some(c) => {
          c.down = pc.down
          pc.down = Some(c)
          c.col = pc.col
          cell = c.right
        }
        None => break
      }
      prev_cell = pc.right
    }
  }
  row
}

///|
/// Upstream insertEmptyCol (L394-423).
pub fn ExpandedTable::insert_empty_col(
  self : ExpandedTable,
  index : Int32,
) -> ExpandedCol {
  let col = new_col(self)
  if index == 0 {
    let mut cell_opt = col.first_cell
    for _i, row in self.rows {
      match cell_opt {
        None => break
        Some(cell) => {
          cell.down = row.first_cell
          cell.row = Some(row)
          row.first_cell = Some(cell)
          cell_opt = cell.down
        }
      }
    }
    self.cols.insert(0, col)
  } else {
    let prev_col = self.cols[index - 1]
    self.cols.insert(index, col)
    let mut prev_cell = prev_col.first_cell
    let mut cell = col.first_cell
    while prev_cell is Some(pc) {
      match cell {
        Some(c) => {
          c.right = pc.right
          pc.right = Some(c)
          c.row = pc.row
          cell = c.down
        }
        None => break
      }
      prev_cell = pc.down
    }
  }
  col
}

///|
/// Upstream removeRow (L463-505).
pub fn ExpandedTable::remove_row(
  self : ExpandedTable,
  row_index : Int32,
) -> Unit {
  let row = self.rows.remove(row_index)
  let prev_row = if row_index == 0 {
    None
  } else {
    Some(self.rows[row_index - 1])
  }
  let mut prev_cell = match prev_row {
    Some(pr) => pr.first_cell
    None => None
  }
  let mut cell = row.first_cell
  let mut prev_real_cell : ExpandedCell? = None
  while cell is Some(c) {
    let real_cell = c.get_real_cell()
    if c.is_proxy_cell() {
      if !same_opt_cell(c.real_cell, prev_real_cell) {
        real_cell.change_row_span(-1)
      }
      prev_real_cell = c.real_cell
    } else {
      real_cell.change_row_span(-1)
      prev_real_cell = Some(c)
      // 删除了左上角的单元格，但是单元格占据多行
      match c.down {
        Some(down_cell) =>
          if cell_same(down_cell.get_real_cell(), c) {
            down_cell.real_cell = None
            down_cell.value = c.value
            down_cell.style_id = c.style_id
            down_cell.formatted_value = c.formatted_value
            down_cell.row_parent = c.row_parent
            down_cell.col_parent = c.col_parent
            down_cell.merge_down = c.merge_down
            down_cell.merge_across = c.merge_across
            down_cell.mark_proxy()
          }
        None => ()
      }
    }
    if prev_cell is Some(pc) {
      pc.down = c.down
      // prevCell walk mirrors upstream prevCell.getRight()
      prev_cell = pc.right
    } else {
      match c.col {
        Some(col) => col.first_cell = c.down
        None => ()
      }
    }
    cell = c.right
  }
}

///|
/// Upstream removeCol (L507-549).
pub fn ExpandedTable::remove_col(
  self : ExpandedTable,
  col_index : Int32,
) -> Unit {
  let col = self.cols.remove(col_index)
  let prev_col = if col_index == 0 {
    None
  } else {
    Some(self.cols[col_index - 1])
  }
  let mut prev_cell = match prev_col {
    Some(pc) => pc.first_cell
    None => None
  }
  let mut cell = col.first_cell
  let mut prev_real_cell : ExpandedCell? = None
  while cell is Some(c) {
    let real_cell = c.get_real_cell()
    if c.is_proxy_cell() {
      if !same_opt_cell(c.real_cell, prev_real_cell) {
        real_cell.change_col_span(-1)
      }
      prev_real_cell = c.real_cell
    } else {
      real_cell.change_col_span(-1)
      prev_real_cell = Some(c)
      // 删除了左上角的单元格，但是单元格占据多列
      match c.right {
        Some(right_cell) =>
          if cell_same(right_cell.get_real_cell(), c) {
            right_cell.real_cell = None
            right_cell.value = c.value
            right_cell.style_id = c.style_id
            right_cell.formatted_value = c.formatted_value
            right_cell.row_parent = c.row_parent
            right_cell.col_parent = c.col_parent
            right_cell.merge_down = c.merge_down
            right_cell.merge_across = c.merge_across
            right_cell.mark_proxy()
          }
        None => ()
      }
    }
    if prev_cell is Some(pc) {
      pc.right = c.right
      prev_cell = pc.down
    } else {
      match c.row {
        Some(row) => row.first_cell = c.right
        None => ()
      }
    }
    cell = c.down
  }
}

///|
fn same_opt_cell(a : ExpandedCell?, b : ExpandedCell?) -> Bool {
  match (a, b) {
    (Some(x), Some(y)) => cell_same(x, y)
    (None, None) => true
    _ => false
  }
}
