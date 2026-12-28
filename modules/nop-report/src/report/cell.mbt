// ExpandedCell (Closed Adjudication (a)): mirror of upstream
// model/ExpandedCell.java (pin 5b0e96ca). 报表展开过程中需要频繁修改行和列，
// 所以采用单向列表形式来维护 (upstream L34-36 comment). Merge/proxy
// (markProxy L242-257), expand state (isExpanded L384-386,
// markEvaluated L289-297, isStaticCell L299-312), parent closest/root
// walk (L562-582, L428-439), expandable parents (L627-645), layer
// coordinate (L112-158), children maps (addRowChild/addColChild L792+).

///|
/// Upstream ExpandedCell.java:37. Cross-cell/row/col/table references are
/// mutable Option fields (upstream object graph); identity is carried by
/// `seq` (table-assigned sequence) because MoonBit Map keys are structural.
pub(all) struct ExpandedCell {
  mut seq : Int32
  mut model : XptCellModel?
  mut id : String?
  mut style_id : String?
  mut value : XptValue
  mut comment : String?
  mut merge_down : Int32
  mut merge_across : Int32
  mut col_offset : Int32
  mut row_offset : Int32
  mut formatted_value : XptValue?
  mut link_url : String?
  mut formula : String?
  mut real_cell : ExpandedCell?
  mut right : ExpandedCell?
  mut down : ExpandedCell?
  mut row_parent : ExpandedCell?
  mut col_parent : ExpandedCell?
  mut row_descendants : Map[String, Array[ExpandedCell]]?
  mut col_descendants : Map[String, Array[ExpandedCell]]?
  mut expand_value : XptValue?
  mut expand_index : Int32
  mut row : ExpandedRow?
  mut col : ExpandedCol?
  mut removed : Bool
  mut evaluated : Bool
  mut ext_values : Map[String, XptValue]?
}

///|
/// Upstream constructor defaults (L38-87).
pub fn ExpandedCell::make() -> ExpandedCell {
  {
    seq: 0,
    model: None,
    id: None,
    style_id: None,
    value: VNull,
    comment: None,
    merge_down: 0,
    merge_across: 0,
    col_offset: 0,
    row_offset: 0,
    formatted_value: None,
    link_url: None,
    formula: None,
    real_cell: None,
    right: None,
    down: None,
    row_parent: None,
    col_parent: None,
    row_descendants: None,
    col_descendants: None,
    expand_value: None,
    expand_index: -1,
    row: None,
    col: None,
    removed: false,
    evaluated: false,
    ext_values: None,
  }
}

///|
/// Upstream getName (L380-382).
pub fn ExpandedCell::name(self : ExpandedCell) -> String? {
  match self.model {
    Some(m) => Some(m.name)
    None => None
  }
}

///|
/// Upstream getName with null projected to "" (map-key face).
pub fn ExpandedCell::name_or_empty(self : ExpandedCell) -> String {
  match self.name() {
    Some(n) => n
    None => ""
  }
}

///|
/// Upstream getExpandType (L388-390).
pub fn ExpandedCell::get_expand_type(self : ExpandedCell) -> ExpandType? {
  match self.model {
    Some(m) => m.expand_type
    None => None
  }
}

///|
/// Upstream isExpanded (L384-386): expandIndex >= 0 || model == null ||
/// expandType == null.
pub fn ExpandedCell::is_expanded(self : ExpandedCell) -> Bool {
  if self.expand_index >= 0 {
    return true
  }
  match self.model {
    None => true
    Some(m) => m.expand_type is None
  }
}

///|
/// Upstream isExpandable (L462-467): model != null && expandType != null.
pub fn ExpandedCell::is_expandable(self : ExpandedCell) -> Bool {
  match self.model {
    None => false
    Some(m) => m.expand_type is Some(_)
  }
}

///|
/// Upstream isProxyCell (L413-415): realCell != null && realCell != this.
pub fn ExpandedCell::is_proxy_cell(self : ExpandedCell) -> Bool {
  match self.real_cell {
    Some(rc) => rc.seq != self.seq
    None => false
  }
}

///|
/// Upstream getRealCell (L534-538): null → self.
pub fn ExpandedCell::get_real_cell(self : ExpandedCell) -> ExpandedCell {
  match self.real_cell {
    Some(rc) => rc
    None => self
  }
}

///|
/// Upstream markProxy (L242-257): 标记 colSpan 和 rowSpan 范围内的所有单元格
/// 的 realCell 为当前单元格。Null-safe grid walk (upstream assumes a complete
/// merge grid; the port tolerates ragged edges — README degradation note).
pub fn ExpandedCell::mark_proxy(self : ExpandedCell) -> Unit {
  let mut cell_opt : ExpandedCell? = Some(self)
  let mut i = 0
  while i <= self.merge_down {
    match cell_opt {
      None => break
      Some(cell) => {
        let mut col_cell : ExpandedCell? = Some(cell)
        let mut j = 0
        while j <= self.merge_across {
          match col_cell {
            None => break
            Some(cc) => {
              cc.real_cell = Some(self)
              cc.row_offset = i
              cc.col_offset = j
              col_cell = cc.right
            }
          }
          j = j + 1
        }
        cell_opt = cell.down
      }
    }
    i = i + 1
  }
}

///|
/// Upstream changeColSpan (L931-933).
pub fn ExpandedCell::change_col_span(
  self : ExpandedCell,
  delta : Int32,
) -> Unit {
  self.merge_across = self.merge_across + delta
}

///|
/// Upstream changeRowSpan (L935-937).
pub fn ExpandedCell::change_row_span(
  self : ExpandedCell,
  delta : Int32,
) -> Unit {
  self.merge_down = self.merge_down + delta
}

///|
/// Upstream isStaticCell (L299-312).
pub fn ExpandedCell::is_static_cell(self : ExpandedCell) -> Bool {
  match self.model {
    None => true
    Some(m) =>
      m.expand_type is None &&
      m.expand_action is None &&
      m.value_action is None &&
      m.field is None
  }
}

///|
/// Upstream markEvaluated (L289-297).
pub fn ExpandedCell::mark_evaluated(self : ExpandedCell) -> Unit {
  self.evaluated = true
  self.expand_value = None
  // 通过这个标志来标记已经展开完毕
  self.expand_index = 0
  if !self.is_static_cell() {
    self.value = VNull
  }
}

///|
/// Upstream setRemoved (L367-378): 被删除的单元格，它的值被强制设置为 null.
pub fn ExpandedCell::set_removed(self : ExpandedCell, removed : Bool) -> Unit {
  if removed {
    self.evaluated = true
    self.value = VNull
  }
  self.removed = removed
}

///|
/// Upstream getFormattedValue (L314-318).
pub fn ExpandedCell::get_formatted_value(self : ExpandedCell) -> XptValue {
  match self.formatted_value {
    Some(v) => v
    None => self.value
  }
}

///|
/// Upstream getRowIndex (L281-283).
pub fn ExpandedCell::get_row_index(self : ExpandedCell) -> Int32 {
  match self.row {
    Some(r) => r.get_row_index()
    None => -1
  }
}

///|
/// Upstream getColIndex (L285-287).
pub fn ExpandedCell::get_col_index(self : ExpandedCell) -> Int32 {
  match self.col {
    Some(c) => c.get_col_index()
    None => -1
  }
}

///|
/// Upstream getTable (L418-420).
pub fn ExpandedCell::get_table(self : ExpandedCell) -> ExpandedTable? {
  match self.row {
    Some(r) => r.table
    None => None
  }
}

///|
/// Upstream getRowRoot (L428-432).
pub fn ExpandedCell::get_row_root(self : ExpandedCell) -> ExpandedCell {
  match self.row_parent {
    None => self
    Some(p) => p.get_row_root()
  }
}

///|
/// Upstream getColRoot (L435-439).
pub fn ExpandedCell::get_col_root(self : ExpandedCell) -> ExpandedCell {
  match self.col_parent {
    None => self
    Some(p) => p.get_col_root()
  }
}

///|
/// Upstream getRowParentExpandIndex (L400-404).
pub fn ExpandedCell::get_row_parent_expand_index(self : ExpandedCell) -> Int32 {
  match self.row_parent {
    None => -1
    Some(p) => p.expand_index
  }
}

///|
/// Upstream getColParentExpandIndex (L406-411).
pub fn ExpandedCell::get_col_parent_expand_index(self : ExpandedCell) -> Int32 {
  match self.col_parent {
    None => -1
    Some(p) => p.expand_index
  }
}

///|
/// Upstream getExpandableRowParent (L637-645).
pub fn ExpandedCell::get_expandable_row_parent(
  self : ExpandedCell,
) -> ExpandedCell? {
  let parent = self.row_parent
  match parent {
    None => None
    Some(p) =>
      match p.model {
        None => None
        Some(m) =>
          if m.expand_type is None {
            p.get_expandable_row_parent()
          } else {
            Some(p)
          }
      }
  }
}

///|
/// Upstream getExpandableColParent (L627-635).
pub fn ExpandedCell::get_expandable_col_parent(
  self : ExpandedCell,
) -> ExpandedCell? {
  let parent = self.col_parent
  match parent {
    None => None
    Some(p) =>
      match p.model {
        None => None
        Some(m) =>
          if m.expand_type is None {
            p.get_expandable_col_parent()
          } else {
            Some(p)
          }
      }
  }
}

///|
/// Upstream getRowClosest (L562-571).
pub fn ExpandedCell::get_row_closest(
  self : ExpandedCell,
  cell_name : String,
) -> ExpandedCell? {
  if self.name_or_empty() == cell_name {
    return Some(self)
  }
  match self.row_parent {
    None => None
    Some(p) =>
      if p.name_or_empty() == cell_name {
        Some(p)
      } else {
        p.get_row_closest(cell_name)
      }
  }
}

///|
/// Upstream getColClosest (L573-582).
pub fn ExpandedCell::get_col_closest(
  self : ExpandedCell,
  cell_name : String,
) -> ExpandedCell? {
  if self.name_or_empty() == cell_name {
    return Some(self)
  }
  match self.col_parent {
    None => None
    Some(p) =>
      if p.name_or_empty() == cell_name {
        Some(p)
      } else {
        p.get_col_closest(cell_name)
      }
  }
}

///|
/// Upstream toCoordinates (L148-158): parents reversed (outermost first),
/// position = expandIndex + 1.
fn coordinates_from_parents(
  parents : Array[ExpandedCell],
) -> Array[CellCoordinate] {
  let ret : Array[CellCoordinate] = []
  let mut i = parents.length() - 1
  while i >= 0 {
    let parent_cell = parents[i]
    let ord = CellCoordinate::make()
    ord.cell_name = parent_cell.name_or_empty()
    ord.position = parent_cell.expand_index + 1
    ret.push(ord)
    i = i - 1
  }
  ret
}

///|
/// Upstream getRowCoordinates (L126-135).
fn row_coordinates(self : ExpandedCell) -> Array[CellCoordinate] {
  let parents : Array[ExpandedCell] = []
  let mut parent = self.row_parent
  while parent is Some(p) {
    parents.push(p)
    parent = p.row_parent
  }
  coordinates_from_parents(parents)
}

///|
/// Upstream getColCoordinates (L137-146).
fn col_coordinates(self : ExpandedCell) -> Array[CellCoordinate] {
  let parents : Array[ExpandedCell] = []
  let mut parent = self.col_parent
  while parent is Some(p) {
    parents.push(p)
    parent = p.col_parent
  }
  coordinates_from_parents(parents)
}

///|
/// Upstream getLayerCoordinate (L112-124).
pub fn ExpandedCell::get_layer_coordinate(
  self : ExpandedCell,
) -> CellLayerCoordinate {
  let coord = CellLayerCoordinate::make()
  coord.cell_name = self.name_or_empty()
  if self.row_parent is Some(_) {
    coord.row_coordinates = Some(row_coordinates(self))
  }
  if self.col_parent is Some(_) {
    coord.col_coordinates = Some(col_coordinates(self))
  }
  coord
}

///|
/// Upstream addToList (L819-828).
fn add_to_list(
  map : Map[String, Array[ExpandedCell]],
  cell : ExpandedCell,
) -> Unit {
  let key = cell.name_or_empty()
  match map.get(key) {
    Some(list) => list.push(cell)
    None => map.set(key, [cell])
  }
}

///|
/// Upstream addRowChild (L792-805): registers self + all row ancestors.
pub fn ExpandedCell::add_row_child(
  self : ExpandedCell,
  cell : ExpandedCell,
) -> Unit {
  if self.row_descendants is None {
    self.row_descendants = Some((Map([]) : Map[String, Array[ExpandedCell]]))
  }
  add_to_list(self.row_descendants.unwrap(), cell)
  let mut p = self.row_parent
  while p is Some(parent) {
    if parent.row_descendants is None {
      parent.row_descendants = Some(
        (Map([]) : Map[String, Array[ExpandedCell]]),
      )
    }
    add_to_list(parent.row_descendants.unwrap(), cell)
    p = parent.row_parent
  }
}

///|
/// Upstream addColChild (L807-819).
pub fn ExpandedCell::add_col_child(
  self : ExpandedCell,
  cell : ExpandedCell,
) -> Unit {
  if self.col_descendants is None {
    self.col_descendants = Some((Map([]) : Map[String, Array[ExpandedCell]]))
  }
  add_to_list(self.col_descendants.unwrap(), cell)
  let mut p = self.col_parent
  while p is Some(parent) {
    if parent.col_descendants is None {
      parent.col_descendants = Some(
        (Map([]) : Map[String, Array[ExpandedCell]]),
      )
    }
    add_to_list(parent.col_descendants.unwrap(), cell)
    p = parent.col_parent
  }
}

///|
/// Identity face for structural-keyed maps/tests: cells compare by seq.
pub fn cell_same(a : ExpandedCell, b : ExpandedCell) -> Bool {
  a.seq == b.seq
}

///|
/// Upstream List.contains identity face over descendant lists.
fn list_contains_cell(cells : Array[ExpandedCell], cell : ExpandedCell) -> Bool {
  for c in cells {
    if cell_same(c, cell) {
      return true
    }
  }
  false
}

///|
/// Upstream toString (L89-92).
pub fn ExpandedCell::to_text(self : ExpandedCell) -> String {
  let buf = StringBuilder()
  buf.write_string("ExpandedCell[name=")
  buf.write_string(self.name_or_empty())
  buf.write_string(",expandIndex=")
  buf.write_string(self.expand_index.to_string())
  buf.write_string("]")
  buf.to_string()
}
