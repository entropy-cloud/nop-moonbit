// CellCoordinateHelper (Closed Adjudication (a)): mirror of upstream
// coordinate/CellCoordinateHelper.java (pin 5b0e96ca). 根据层次坐标获取到
// 符合坐标条件的所有单元格 (L23-26 comment). resolveLayerCoordinate L29-45,
// resolveRowCoordinates L47-103, getRowExpandIndex L105-110,
// getColExpandIndex L112-117, resolveColCoordinates L158-214, resolveCell
// L223-235, resolveCellRange L237-250, resolveAbsoluteCellRange L252-265,
// resolveAllCellsInRowParent L267-283 / ColParent L285-301,
// resolveCellInRowParents L303-317 / ColParents L319-333.

///|
/// Upstream getRowExpandIndex (L105-110): expandType == r → expandIndex,
/// else -1.
pub fn get_row_expand_index(cell : ExpandedCell) -> Int32 {
  match cell.get_expand_type() {
    Some(R) => cell.expand_index
    _ => -1
  }
}

///|
/// Upstream getColExpandIndex (L112-117): expandType == c → expandIndex,
/// else -1.
pub fn get_col_expand_index(cell : ExpandedCell) -> Int32 {
  match cell.get_expand_type() {
    Some(C) => cell.expand_index
    _ => -1
  }
}

///|
/// Upstream resolveLayerCoordinate (L29-45).
pub fn resolve_layer_coordinate(
  cell : ExpandedCell,
  layer_coord : CellLayerCoordinate,
) -> Array[ExpandedCell]? {
  if layer_coord.row_coordinates is None && layer_coord.col_coordinates is None {
    return resolve_cell(cell, layer_coord.cell_name)
  }
  let row_cells = resolve_row_coordinates(
    cell,
    layer_coord.cell_name,
    layer_coord.row_coordinates,
  )
  let col_cells = resolve_col_coordinates(
    cell,
    layer_coord.cell_name,
    layer_coord.col_coordinates,
  )
  match (row_cells, col_cells) {
    (Some(rows), Some(cols)) => Some(intersect_cells(rows, cols))
    (Some(rows), None) => Some(rows)
    (None, Some(cols)) => Some(cols)
    (None, None) => None
  }
}

///|
/// Upstream CollectionHelper.intersection projection: keeps first-list order,
/// membership by cell identity.
fn intersect_cells(
  a : Array[ExpandedCell],
  b : Array[ExpandedCell],
) -> Array[ExpandedCell] {
  let ret : Array[ExpandedCell] = []
  for cell in a {
    if list_contains_cell(b, cell) {
      ret.push(cell)
    }
  }
  ret
}

///|
/// Upstream resolveRowCoordinates (L47-103). Returns None where upstream
/// returns null (坐标解析落空).
fn resolve_row_coordinates(
  cell : ExpandedCell,
  cell_name : String,
  coords : Array[CellCoordinate]?,
) -> Array[ExpandedCell]? {
  let coords = match coords {
    Some(cs) => cs
    None => return None
  }
  if coords.is_empty() {
    return None
  }
  let mut resolved_cell : ExpandedCell? = None
  for coord in coords {
    let cells : Array[ExpandedCell]? = match resolved_cell {
      None => resolve_all_cells_in_row_parent(cell, coord.cell_name)
      Some(rc) =>
        match rc.row_descendants {
          None => None
          Some(descendants) => descendants.get(coord.cell_name)
        }
    }
    // upstream: row path treats null/empty list as resolve-to-null (L62-66)
    let cells = match cells {
      Some(cs) => if cs.is_empty() { None } else { Some(cs) }
      None => None
    }
    let cells = match cells {
      None => return None
      Some(cs) => cs
    }
    let pos = coord.position
    if coord.reverse && pos < 0 {
      let index = cells.length() + pos
      if index >= 0 {
        resolved_cell = Some(cells[index])
      }
    } else if coord.relative {
      // 相对坐标：以最近同名父格的 expandIndex 为基准，pos <= 0
      match cell.get_row_closest(coord.cell_name) {
        None => return None
        Some(parent_cell) => {
          let index = get_row_expand_index(parent_cell)
          if index >= 0 {
            let index = index + pos
            if index >= 0 && index < cells.length() {
              resolved_cell = Some(cells[index])
            }
          }
        }
      }
    } else if pos > 0 && pos <= cells.length() {
      resolved_cell = Some(cells[pos - 1])
    }
    if resolved_cell is None {
      return None
    }
  }
  match resolved_cell {
    None => None
    Some(rc) =>
      match rc.row_descendants {
        None => None
        Some(descendants) => descendants.get(cell_name)
      }
  }
}

///|
/// Upstream resolveColCoordinates (L158-214). Col path treats null list as
/// resolve-to-null but tolerates empty (L173 differs from row path L62).
fn resolve_col_coordinates(
  cell : ExpandedCell,
  cell_name : String,
  coords : Array[CellCoordinate]?,
) -> Array[ExpandedCell]? {
  let coords = match coords {
    Some(cs) => cs
    None => return None
  }
  if coords.is_empty() {
    return None
  }
  let mut resolved_cell : ExpandedCell? = None
  for coord in coords {
    let cells : Array[ExpandedCell]? = match resolved_cell {
      None => resolve_all_cells_in_col_parent(cell, coord.cell_name)
      Some(rc) =>
        match rc.col_descendants {
          None => None
          Some(descendants) => descendants.get(coord.cell_name)
        }
    }
    let cells = match cells {
      None => return None
      Some(cs) => cs
    }
    let pos = coord.position
    if coord.reverse && pos < 0 {
      let index = cells.length() + pos
      if index >= 0 {
        resolved_cell = Some(cells[index])
      }
    } else if coord.relative {
      match cell.get_col_closest(coord.cell_name) {
        None => return None
        Some(parent_cell) => {
          let index = get_col_expand_index(parent_cell)
          if index >= 0 {
            let index = index + pos
            if index >= 0 && index < cells.length() {
              resolved_cell = Some(cells[index])
            }
          }
        }
      }
    } else if pos > 0 && pos <= cells.length() {
      resolved_cell = Some(cells[pos - 1])
    }
    if resolved_cell is None {
      return None
    }
  }
  match resolved_cell {
    None => None
    Some(rc) =>
      match rc.col_descendants {
        None => None
        Some(descendants) => descendants.get(cell_name)
      }
  }
}

///|
/// Upstream resolveCell (L223-235): 以 cell 的当前位置为基准，查找名称为
/// 指定 cellName 的最近的父格或者兄弟子格。
pub fn resolve_cell(
  cell : ExpandedCell,
  cell_name : String,
) -> Array[ExpandedCell]? {
  let row_cells = resolve_cell_in_row_parents(cell, cell_name)
  let col_cells = resolve_cell_in_col_parents(cell, cell_name)
  match (row_cells, col_cells) {
    (Some(rows), Some(cols)) => Some(intersect_cells(rows, cols))
    (Some(rows), None) => Some(rows)
    (None, Some(cols)) => Some(cols)
    (None, None) =>
      match cell.get_table() {
        Some(table) => table.get_named_cells(cell_name)
        None => None
      }
  }
}

///|
/// Upstream resolveCellRange (L237-250).
pub fn resolve_cell_range(
  cell : ExpandedCell,
  range : CellRange,
) -> Array[ExpandedCell] {
  let ret : Array[ExpandedCell] = []
  for i = range.first_row_index; i <= range.last_row_index; i = i + 1 {
    for j = range.first_col_index; j <= range.last_col_index; j = j + 1 {
      let cell_name = position_to_ab_string(i, j)
      match resolve_cell(cell, cell_name) {
        Some(cells) =>
          for c in cells {
            ret.push(c)
          }
        None => ()
      }
    }
  }
  ret
}

///|
/// Upstream resolveAbsoluteCellRange (L252-265).
pub fn resolve_absolute_cell_range(
  cell : ExpandedCell,
  range : CellRange,
) -> Array[ExpandedCell] {
  let ret : Array[ExpandedCell] = []
  for i = range.first_row_index; i <= range.last_row_index; i = i + 1 {
    for j = range.first_col_index; j <= range.last_col_index; j = j + 1 {
      let cell_name = position_to_ab_string(i, j)
      match cell.get_table() {
        Some(table) =>
          match table.get_named_cells(cell_name) {
            Some(cells) =>
              for c in cells {
                ret.push(c)
              }
            None => ()
          }
        None => ()
      }
    }
  }
  ret
}

///|
/// Upstream resolveAllCellsInRowParent (L267-283).
fn resolve_all_cells_in_row_parent(
  cell : ExpandedCell,
  cell_name : String,
) -> Array[ExpandedCell]? {
  let parent = cell.row_parent
  match parent {
    None =>
      match cell.get_table() {
        Some(table) => table.get_named_cells(cell_name)
        None => None
      }
    Some(p) =>
      if cell_name == cell.name_or_empty() {
        match cell.get_expand_type() {
          Some(R) =>
            match p.row_descendants {
              None => None
              Some(descendants) => descendants.get(cell_name)
            }
          _ => Some([cell])
        }
      } else {
        resolve_all_cells_in_row_parent(p, cell_name)
      }
  }
}

///|
/// Upstream resolveAllCellsInColParent (L285-301).
fn resolve_all_cells_in_col_parent(
  cell : ExpandedCell,
  cell_name : String,
) -> Array[ExpandedCell]? {
  let parent = cell.col_parent
  match parent {
    None =>
      match cell.get_table() {
        Some(table) => table.get_named_cells(cell_name)
        None => None
      }
    Some(p) =>
      if cell_name == cell.name_or_empty() {
        match cell.get_expand_type() {
          Some(C) =>
            match p.col_descendants {
              None => None
              Some(descendants) => descendants.get(cell_name)
            }
          _ => Some([cell])
        }
      } else {
        resolve_all_cells_in_col_parent(p, cell_name)
      }
  }
}

///|
/// Upstream resolveCellInRowParents (L303-317).
fn resolve_cell_in_row_parents(
  cell : ExpandedCell,
  cell_name : String,
) -> Array[ExpandedCell]? {
  let row_parent = cell.row_parent
  match row_parent {
    None => None
    Some(p) => {
      if p.name_or_empty() == cell_name {
        return Some([p])
      }
      match p.row_descendants {
        Some(descendants) =>
          match descendants.get(cell_name) {
            Some(cells) => Some(cells)
            None => resolve_cell_in_row_parents(p, cell_name)
          }
        None => resolve_cell_in_row_parents(p, cell_name)
      }
    }
  }
}

///|
/// Upstream resolveCellInColParents (L319-333).
fn resolve_cell_in_col_parents(
  cell : ExpandedCell,
  cell_name : String,
) -> Array[ExpandedCell]? {
  let col_parent = cell.col_parent
  match col_parent {
    None => None
    Some(p) => {
      if p.name_or_empty() == cell_name {
        return Some([p])
      }
      match p.col_descendants {
        Some(descendants) =>
          match descendants.get(cell_name) {
            Some(cells) => Some(cells)
            None => resolve_cell_in_col_parents(p, cell_name)
          }
        None => resolve_cell_in_col_parents(p, cell_name)
      }
    }
  }
}

///|
/// nop-core CellRange projection (consumed by the cell-set executables and
/// range resolution; upstream io.nop.core.model.table.CellRange).
pub(all) struct CellRange {
  mut first_row_index : Int32
  mut first_col_index : Int32
  mut last_row_index : Int32
  mut last_col_index : Int32
}

///|
pub fn CellRange::make(
  first_row_index : Int32,
  first_col_index : Int32,
  last_row_index : Int32,
  last_col_index : Int32,
) -> CellRange {
  { first_row_index, first_col_index, last_row_index, last_col_index, }
}

///|
/// Upstream CellRange.toABString face: "A1:B3" form.
pub fn CellRange::to_ab_string(self : CellRange) -> String {
  let buf = StringBuilder()
  buf.write_string(
    position_to_ab_string(self.first_row_index, self.first_col_index),
  )
  buf.write_string(":")
  buf.write_string(
    position_to_ab_string(self.last_row_index, self.last_col_index),
  )
  buf.to_string()
}
