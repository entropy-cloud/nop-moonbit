// Expand engine (Closed Adjudication (a)): the expand semantics ARE here,
// NOT in nop-excel. Mirror of upstream core/engine/expand/ (pin 5b0e96ca):
// TableExpander.java (constructor L26-34, expand L36-59, getCellExpander
// L61-70 XptExpandType r/c dispatch), ICellExpander.java L15-17,
// AbstractCellExpander.java (expand L44-68, runExpandExpr L70-87,
// runExpandExpr0 L89-111, duplicate L121-137, clearCell L175-192,
// initRowParentAndColParent L194-215, addNewCellToParentDescendants
// L220-236, copyCellValue L163-173), CellRowExpander.java, CellColExpander.java,
// CellNullExpander.java. 执行报表展开算法。基本逻辑为从前到后，从上至下逐个
// 执行单元格展开。展开单元格时会先检查它的父格已经被展开 (TableExpander
// L20-22 comment).

///|
/// Upstream ICellExpander.java L15-17 face: expand(cell, processing, xptRt).
/// The processing deque is an Array used per upstream Deque semantics
/// (poll = removeFirst, push = addFirst, add = addLast).
pub(open) trait ICellExpander {
  fn expand(
    Self,
    cell : ExpandedCell,
    processing : Array[ExpandedCell],
    rt : XptRuntime,
  ) -> Unit raise XptFail
  fn remove_cell(Self, cell : ExpandedCell) -> Unit
  fn extend_cells(Self, cell : ExpandedCell, counter : ExpandCounter) -> Unit raise XptFail
  fn duplicate_cell(
    Self,
    cell : ExpandedCell,
    expand_index : Int32,
    expand_value : XptValue,
    processing : Array[ExpandedCell],
    counter : ExpandCounter,
  ) -> Unit raise XptFail
}

///|
/// Upstream AbstractCellExpander.ExpandCounter (L36-42).
pub(all) struct ExpandCounter {
  mut count : Int32
  mut inc_span : Int32
  mut real_inc_span : Int32
  mut min_reuse : Int32
  mut max_reuse : Int32
}

///|
fn expand_counter() -> ExpandCounter {
  {
    count: 0,
    inc_span: 0,
    real_inc_span: 0,
    min_reuse: 2147483647,
    max_reuse: 0,
  }
}

///|
/// Upstream AbstractCellExpander.runExpandExpr0 (L89-111). expandExpr →
/// injected action; 无 expandExpr 无 field → singleton(value) (仅设置
/// expandType); field 无 ds → xptRt.field(field); ds → dataset group =
/// host (core/dataset/ 零转写 → empty).
fn run_expand_expr0(cell : ExpandedCell, rt : XptRuntime) -> Array[XptValue] {
  let model = match cell.model {
    Some(m) => m
    None => return [cell.value]
  }
  rt.set_cell(cell)
  match model.expand_action {
    Some(action) => {
      let value = action(rt)
      return value_to_iterator(value)
    }
    None => ()
  }
  // 如果既没有指定expandExpr，也没有指定field，则本单元格相当于是不展开
  let field = model.field
  if field is None {
    return [cell.value]
  }
  let ds_name = model.ds
  if ds_name is None {
    return value_to_iterator(rt.field(field.unwrap()))
  }
  // DynamicReportDataSet 装配 = 宿主 (Closed Adjudication (b))
  []
}

///|
/// Upstream AbstractCellExpander.runExpandExpr (L70-87): LimitIterator /
/// FillMinIterator projection (expandMaxCount 截断 / expandMinCount 补 null).
fn run_expand_expr(cell : ExpandedCell, rt : XptRuntime) -> Array[XptValue] {
  let items = run_expand_expr0(cell, rt)
  let model = cell.model
  match model {
    None => items
    Some(m) => {
      let mut items = items
      match m.expand_max_count {
        Some(max) =>
          if max >= 0 && items.length() > max {
            let trimmed : Array[XptValue] = []
            for i in 0..<max {
              trimmed.push(items[i])
            }
            items = trimmed
          }
        None => ()
      }
      match m.expand_min_count {
        Some(min) =>
          if min > 0 {
            while items.length() < min {
              items.push(VNull)
            }
          }
        None => ()
      }
      items
    }
  }
}

///|
/// Upstream AbstractCellExpander.clearCell (L175-192).
fn clear_cell(cell : ExpandedCell) -> Unit {
  cell.mark_evaluated()
  let descendants = match cell.get_expand_type() {
    Some(C) => cell.col_descendants
    _ => cell.row_descendants
  }
  match descendants {
    None => ()
    Some(map) =>
      for _key, list in map {
        for child in list {
          child.mark_evaluated()
        }
      }
  }
}

///|
/// Upstream AbstractCellExpander.expand (L44-68) driver over the trait face.
pub fn run_cell_expander(
  expander : &ICellExpander,
  cell : ExpandedCell,
  processing : Array[ExpandedCell],
  rt : XptRuntime,
) -> Unit raise XptFail {
  let expand_list = run_expand_expr(cell, rt)
  if expand_list.is_empty() {
    let should_remove = match cell.model {
      Some(m) => m.should_remove_empty
      None => false
    }
    if should_remove {
      expander.remove_cell(cell)
    } else {
      clear_cell(cell)
    }
  } else {
    let value = expand_list[0]
    cell.expand_index = 0
    cell.expand_value = Some(value)
    let counter = duplicate_via(expander, expand_list, cell, processing)
    if counter.inc_span > 0 {
      expander.extend_cells(cell, counter)
    }
  }
  // Upstream HtmlRenderHelper dumpHtml debug branch (L66-67) = 宿主面
}

///|
/// Upstream AbstractCellExpander.duplicate (L121-137): first value already
/// consumed by expand; remaining values duplicate the cell.
fn duplicate_via(
  expander : &ICellExpander,
  expand_list : Array[XptValue],
  cell : ExpandedCell,
  processing : Array[ExpandedCell],
) -> ExpandCounter raise XptFail {
  let counter = expand_counter()
  counter.count = 1
  for i in 1..<expand_list.length() {
    let expand_index = i
    counter.count = counter.count + 1
    let expand_value = expand_list[i]
    expander.duplicate_cell(
      cell, expand_index, expand_value, processing, counter,
    )
  }
  counter
}

///|
/// Upstream AbstractCellExpander.initRowParentAndColParent (L194-215).
fn init_row_parent_and_col_parent(
  cell_map : Map[Int32, (ExpandedCell, ExpandedCell)],
) -> Unit {
  for _key, entry in cell_map {
    let cell = entry.0
    let new_cell = entry.1
    match cell.col_parent {
      Some(col_parent) => {
        let new_parent = match cell_map.get(col_parent.seq) {
          Some(np) => np.1
          None => col_parent
        }
        new_cell.col_parent = Some(new_parent)
      }
      None => ()
    }
    match cell.row_parent {
      Some(row_parent) => {
        let new_parent = match cell_map.get(row_parent.seq) {
          Some(np) => np.1
          None => row_parent
        }
        new_cell.row_parent = Some(new_parent)
      }
      None => ()
    }
  }
}

///|
/// Upstream AbstractCellExpander.addNewCellToParentDescendants (L220-236):
/// 维护新建单元格的父子关系.
fn add_new_cell_to_parent_descendants(
  table : ExpandedTable,
  cell_map : Map[Int32, ExpandedCell],
) -> Unit {
  for _key, new_cell in cell_map {
    table.add_named_cell(new_cell)
    if new_cell.merge_across > 0 || new_cell.merge_down > 0 {
      new_cell.mark_proxy()
    }
    // 新生成的单元格又可能既有rowParent，又有colParent，都需要维护对应的父子关系
    match new_cell.row_parent {
      Some(p) => p.add_row_child(new_cell)
      None => ()
    }
    match new_cell.col_parent {
      Some(p) => p.add_col_child(new_cell)
      None => ()
    }
  }
}

///|
/// Upstream AbstractCellExpander.copyCellValue (L163-173).
fn copy_cell_value(next_cell : ExpandedCell, new_cell : ExpandedCell) -> Unit {
  new_cell.model = next_cell.model
  new_cell.value = next_cell.value
  if !next_cell.is_proxy_cell() {
    new_cell.merge_across = next_cell.merge_across
    new_cell.merge_down = next_cell.merge_down
  }
  new_cell.style_id = next_cell.style_id
  new_cell.row_parent = next_cell.row_parent
  new_cell.col_parent = next_cell.col_parent
}

///|
/// Upstream TableExpander.java:23.
pub(all) struct TableExpander {
  mut processing : Array[ExpandedCell]
}

///|
/// Upstream TableExpander constructor (L26-34): 从前到后、从上至下收集未展开
/// 的 real cell 入队（addLast）。
pub fn TableExpander::make(table : ExpandedTable) -> TableExpander {
  let processing : Array[ExpandedCell] = []
  for row in table.rows {
    row.for_each_real_cell(cell => {
      if !cell.is_expanded() {
        processing.push(cell)
      }
    })
  }
  { processing, }
}

///|
/// Upstream TableExpander.expand (L36-59). Deque semantics: poll =
/// removeFirst; push = addFirst.
pub fn TableExpander::expand(
  self : TableExpander,
  rt : XptRuntime,
) -> Unit raise XptFail {
  while true {
    if self.processing.is_empty() {
      return
    }
    let cell = self.processing.remove(0)
    if cell.removed || cell.is_expanded() {
      continue
    }
    // 展开单元格时会先检查它的父格已经被展开
    match cell.col_parent {
      Some(p) =>
        if !p.is_expanded() {
          self.processing.insert(0, cell)
          self.processing.insert(0, p)
          continue
        }
      None => ()
    }
    match cell.row_parent {
      Some(p) =>
        if !p.is_expanded() {
          self.processing.insert(0, cell)
          self.processing.insert(0, p)
          continue
        }
      None => ()
    }
    let expander = self.get_cell_expander(cell)
    run_cell_expander(expander, cell, self.processing, rt)
  }
}

///|
/// Upstream TableExpander.getCellExpander (L61-70): XptExpandType r/c
/// dispatch (c → CellColExpander, r → CellRowExpander, else
/// CellNullExpander).
pub fn TableExpander::get_cell_expander(
  self : TableExpander,
  cell : ExpandedCell,
) -> &ICellExpander {
  let _ = self
  match cell.get_expand_type() {
    Some(C) => (CellColExpander::{ } : &ICellExpander)
    Some(R) => (CellRowExpander::{ } : &ICellExpander)
    None => (CellNullExpander::{ } : &ICellExpander)
  }
}

///|
/// Upstream CellNullExpander.java:8.
pub(all) struct CellNullExpander {}

///|
pub impl ICellExpander for CellNullExpander with fn expand(
  _self,
  _cell : ExpandedCell,
  _processing : Array[ExpandedCell],
  _rt : XptRuntime,
) -> Unit raise XptFail {
  // Upstream expand (L12-13): no-op.
}

///|
pub impl ICellExpander for CellNullExpander with fn remove_cell(
  _self,
  _cell : ExpandedCell,
) -> Unit {

}

///|
pub impl ICellExpander for CellNullExpander with fn extend_cells(
  _self,
  _cell : ExpandedCell,
  _counter : ExpandCounter,
) -> Unit {

}

///|
pub impl ICellExpander for CellNullExpander with fn duplicate_cell(
  _self,
  _cell : ExpandedCell,
  _expand_index : Int32,
  _expand_value : XptValue,
  _processing : Array[ExpandedCell],
  _counter : ExpandCounter,
) -> Unit {

}

///|
/// Upstream isNeedInsert (CellRowExpander L209-213 / CellColExpander
/// L200-204).
fn is_need_insert(expand_index : Int32, expand_inplace_count : Int32) -> Bool {
  if expand_inplace_count <= 0 {
    return true
  }
  expand_index >= expand_inplace_count
}

///|
/// Upstream CellRowExpander.removeCell (L32-51): 标记单元格被删除，它所有的
/// 子单元格也标记为被删除；展开区域起点与 extendCells/duplicateCell 同语义
/// (+offset, P1-3.6-001)。
fn row_remove_cell(cell : ExpandedCell) -> Unit {
  cell.set_removed(true)
  match cell.row_descendants {
    Some(map) =>
      for _key, list in map {
        for child in list {
          child.set_removed(true)
        }
      }
    None => ()
  }
  let model = cell.model.unwrap()
  let table = cell.get_table().unwrap()
  let start_index = cell.get_row_index() + model.row_expand_offset
  let end_index = start_index + model.row_expand_span
  // 展开范围可能越过表格边界，需要钳制到实际行数
  let mut i = start_index
  while i < end_index && i < table.rows.length() {
    table.rows[i].removed = true
    i = i + 1
  }
}

///|
/// Upstream CellRowExpander.extendCells (L54-94).
fn row_extend_cells(cell : ExpandedCell, counter : ExpandCounter) -> Unit {
  let model = cell.model
  let row = cell.row.unwrap()
  let row_index = row.get_row_index()
  let expand_span = match model {
    Some(m) => m.row_expand_span
    None => 1
  }
  let expand_offset = match model {
    Some(m) => m.row_expand_offset
    None => 0
  }
  let table = row.table.unwrap()
  let start_index = row_index + expand_offset
  // 收集需要被扩展的单元格（identity-keyed by seq）
  let need_extends : Map[Int32, ExpandedCell] = Map([])
  for i in 0..<expand_span {
    let r = table.rows[start_index + i]
    r.for_each_cell(c => {
      let real_cell = c.get_real_cell()
      match real_cell.name() {
        Some(name) =>
          if model.unwrap().row_extend_cells.contains(name) {
            need_extends.set(real_cell.seq, real_cell)
          }
        None => ()
      }
    })
  }
  if counter.inc_span == counter.real_inc_span {
    for _key, need_extend in need_extends {
      need_extend.merge_down = need_extend.merge_down + counter.inc_span
      need_extend.mark_proxy()
    }
  } else {
    // 兄弟节点展开导致共享了部分新增列
    for _key, need_extend in need_extends {
      let span = counter.inc_span -
        row_skip_extend_span(table, need_extend, cell, counter)
      need_extend.merge_down = need_extend.merge_down + span
      need_extend.mark_proxy()
    }
  }
}

///|
/// Upstream CellRowExpander.skipExtendSpan (L96-105).
fn row_skip_extend_span(
  table : ExpandedTable,
  need_extend : ExpandedCell,
  cell : ExpandedCell,
  counter : ExpandCounter,
) -> Int32 {
  let mut skip_span = 0
  let mut i = counter.min_reuse
  while i <= counter.max_reuse {
    let row = table.rows[i]
    match row.generator_cell {
      Some(gen) => {
        let gen_matches = match gen.model {
          Some(m) => m.row_extend_cells.contains(need_extend.name_or_empty())
          None => false
        }
        if gen.seq != cell.seq && gen_matches {
          skip_span = skip_span + 1
        }
      }
      None => ()
    }
    i = i + 1
  }
  skip_span
}

///|
/// Upstream CellRowExpander.duplicateCell (L109-161): 行展开时会复制所有的
/// 子单元格，并延展所有与当前单元格处于同一行的父单元格 (L20-22 comment).
fn row_duplicate_cell(
  cell : ExpandedCell,
  expand_index : Int32,
  expand_value : XptValue,
  processing : Array[ExpandedCell],
  counter : ExpandCounter,
) -> Unit raise XptFail {
  let model = cell.model
  let row = cell.row.unwrap()
  let row_index = row.get_row_index()
  let expand_span = match model {
    Some(m) => m.row_expand_span
    None => 1
  }
  let expand_offset = match model {
    Some(m) => m.row_expand_offset
    None => 0
  }
  // 记录复制的单元格所对应的原始单元格
  let cell_map : Map[Int32, (ExpandedCell, ExpandedCell)] = Map([])
  let table = row.table.unwrap()
  let start_index = row_index + expand_offset
  for i in 0..<expand_span {
    let index = start_index + i
    let r = table.rows[index]
    let new_index = index + expand_span * expand_index
    // 如果在模板中预留了一些空间（expandInplaceCount），则会复用这些空间
    let mut need_insert = is_need_insert(
      expand_index,
      match model {
        Some(m) =>
          match m.expand_inplace_count {
            Some(n) => n
            None => -1
          }
        None => -1
      },
    )
    if need_insert {
      need_insert = !row_is_allow_reuse(cell, table, new_index)
      if counter.min_reuse == 2147483647 {
        counter.min_reuse = new_index
      }
      if counter.max_reuse < new_index {
        counter.max_reuse = new_index
      }
      counter.inc_span = counter.inc_span + 1
      if need_insert {
        counter.real_inc_span = counter.real_inc_span + 1
      }
    }
    let new_row = if need_insert {
      table.insert_empty_row(new_index)
    } else {
      table.make_row(new_index)
    }
    if need_insert {
      new_row.newly_created = true
      new_row.generator_cell = Some(cell)
      new_row.height = r.height
      new_row.model = r.model
      new_row.use_next_row_style()
    }
    duplicate_row(
      r, cell, expand_index, expand_value, new_row, cell_map, processing,
    )
  }
  let flat_map : Map[Int32, ExpandedCell] = Map([])
  for _key, entry in cell_map {
    flat_map.set(entry.0.seq, entry.1)
  }
  init_row_parent_and_col_parent(cell_map)
  add_new_cell_to_parent_descendants(table, flat_map)
}

///|
/// Upstream CellRowExpander.isAllowReuse (L163-174): 同一个父节点的兄弟节点
/// 可以复用展开行.
fn row_is_allow_reuse(
  cell : ExpandedCell,
  table : ExpandedTable,
  index : Int32,
) -> Bool {
  if index >= table.rows.length() {
    return false
  }
  let row = table.rows[index]
  if row.newly_created {
    let a = cell.get_expandable_row_parent()
    match row.generator_cell {
      Some(gen) => {
        let b = gen.get_expandable_row_parent()
        match (a, b) {
          (Some(pa), Some(pb)) => pa.seq == pb.seq
          _ => false
        }
      }
      None => false
    }
  } else {
    false
  }
}

///|
/// Upstream CellRowExpander.duplicateRow (L178-207): 如果是待复制单元格或者
/// 其子单元格，则复制，否则延展。
fn duplicate_row(
  row : ExpandedRow,
  cell : ExpandedCell,
  expand_index : Int32,
  expand_value : XptValue,
  new_row : ExpandedRow,
  cell_map : Map[Int32, (ExpandedCell, ExpandedCell)],
  processing : Array[ExpandedCell],
) -> Unit {
  new_row.model = row.model
  let mut next_cell = row.first_cell
  let mut new_cell = new_row.first_cell
  while next_cell is Some(nc) {
    match new_cell {
      Some(ncc) => {
        if cell_same(nc, cell) {
          copy_cell_value(nc, ncc)
          ncc.expand_index = expand_index
          ncc.expand_value = Some(expand_value)
          cell_map.set(nc.seq, (nc, ncc))
        } else {
          match cell.row_descendants {
            Some(descendants) =>
              match descendants.get(nc.name_or_empty()) {
                Some(cells) =>
                  if list_contains_cell(cells, nc) {
                    copy_cell_value(nc, ncc)
                    cell_map.set(nc.seq, (nc, ncc))
                    if ncc.is_expandable() {
                      processing.push(ncc)
                    }
                  } else {
                    ncc.style_id = nc.style_id
                  }
                None => ncc.style_id = nc.style_id
              }
            None => ncc.style_id = nc.style_id
          }
        }
        new_cell = ncc.right
      }
      None => break
    }
    next_cell = nc.right
  }
}

///|
/// Upstream CellRowExpander.java:23.
pub(all) struct CellRowExpander {}

///|
pub impl ICellExpander for CellRowExpander with fn expand(
  self,
  cell : ExpandedCell,
  processing : Array[ExpandedCell],
  rt : XptRuntime,
) -> Unit raise XptFail {
  run_cell_expander(self, cell, processing, rt)
}

///|
pub impl ICellExpander for CellRowExpander with fn remove_cell(
  _self,
  cell : ExpandedCell,
) -> Unit {
  row_remove_cell(cell)
}

///|
pub impl ICellExpander for CellRowExpander with fn extend_cells(
  _self,
  cell : ExpandedCell,
  counter : ExpandCounter,
) -> Unit {
  row_extend_cells(cell, counter)
}

///|
pub impl ICellExpander for CellRowExpander with fn duplicate_cell(
  _self,
  cell : ExpandedCell,
  expand_index : Int32,
  expand_value : XptValue,
  processing : Array[ExpandedCell],
  counter : ExpandCounter,
) -> Unit raise XptFail {
  row_duplicate_cell(cell, expand_index, expand_value, processing, counter)
}

///|
/// Upstream CellColExpander.removeCell (L29-48).
fn col_remove_cell(cell : ExpandedCell) -> Unit {
  cell.set_removed(true)
  match cell.col_descendants {
    Some(map) =>
      for _key, list in map {
        for child in list {
          child.set_removed(true)
        }
      }
    None => ()
  }
  let model = cell.model.unwrap()
  let table = cell.get_table().unwrap()
  let start_index = cell.get_col_index() + model.col_expand_offset
  let end_index = start_index + model.col_expand_span
  // 展开范围可能越过表格边界，需要钳制到实际列数
  let mut i = start_index
  while i < end_index && i < table.cols.length() {
    table.cols[i].removed = true
    i = i + 1
  }
}

///|
/// Upstream CellColExpander.extendCells (L51-91).
fn col_extend_cells(cell : ExpandedCell, counter : ExpandCounter) -> Unit {
  let model = cell.model
  let col = cell.col.unwrap()
  let col_index = col.get_col_index()
  let expand_span = match model {
    Some(m) => m.col_expand_span
    None => 1
  }
  let expand_offset = match model {
    Some(m) => m.col_expand_offset
    None => 0
  }
  let table = col.table.unwrap()
  let start_index = col_index + expand_offset
  let need_extends : Map[Int32, ExpandedCell] = Map([])
  for i in 0..<expand_span {
    let c = table.cols[start_index + i]
    c.for_each_cell(cc => {
      let real_cell = cc.get_real_cell()
      match real_cell.name() {
        Some(name) =>
          if model.unwrap().col_extend_cells.contains(name) {
            need_extends.set(real_cell.seq, real_cell)
          }
        None => ()
      }
    })
  }
  if counter.inc_span == counter.real_inc_span {
    for _key, need_extend in need_extends {
      need_extend.merge_across = need_extend.merge_across + counter.inc_span
      need_extend.mark_proxy()
    }
  } else {
    // 兄弟节点展开导致共享了部分新增列
    for _key, need_extend in need_extends {
      let span = counter.inc_span -
        col_skip_extend_span(table, need_extend, cell, counter)
      need_extend.merge_across = need_extend.merge_across + span
      need_extend.mark_proxy()
    }
  }
}

///|
/// Upstream CellColExpander.skipExtendSpan (L93-102).
fn col_skip_extend_span(
  table : ExpandedTable,
  need_extend : ExpandedCell,
  cell : ExpandedCell,
  counter : ExpandCounter,
) -> Int32 {
  let mut skip_span = 0
  let mut i = counter.min_reuse
  while i <= counter.max_reuse {
    let col = table.cols[i]
    match col.generator_cell {
      Some(gen) => {
        let gen_matches = match gen.model {
          Some(m) => m.col_extend_cells.contains(need_extend.name_or_empty())
          None => false
        }
        if gen.seq != cell.seq && gen_matches {
          skip_span = skip_span + 1
        }
      }
      None => ()
    }
    i = i + 1
  }
  skip_span
}

///|
/// Upstream CellColExpander.duplicateCell (L105-153).
fn col_duplicate_cell(
  cell : ExpandedCell,
  expand_index : Int32,
  expand_value : XptValue,
  processing : Array[ExpandedCell],
  counter : ExpandCounter,
) -> Unit {
  let model = cell.model
  let col = cell.col.unwrap()
  let col_index = col.get_col_index()
  let expand_span = match model {
    Some(m) => m.col_expand_span
    None => 1
  }
  let expand_offset = match model {
    Some(m) => m.col_expand_offset
    None => 0
  }
  let cell_map : Map[Int32, (ExpandedCell, ExpandedCell)] = Map([])
  let table = col.table.unwrap()
  let start_index = col_index + expand_offset
  for i in 0..<expand_span {
    let index = start_index + i
    let r = table.cols[index]
    let new_index = index + expand_span * expand_index
    let mut need_insert = is_need_insert(
      expand_index,
      match model {
        Some(m) =>
          match m.expand_inplace_count {
            Some(n) => n
            None => -1
          }
        None => -1
      },
    )
    if need_insert {
      need_insert = !col_is_allow_reuse(cell, table, new_index)
      if !need_insert {
        if counter.min_reuse == 2147483647 {
          counter.min_reuse = new_index
        }
        if counter.max_reuse < new_index {
          counter.max_reuse = new_index
        }
      }
      counter.inc_span = counter.inc_span + 1
      if need_insert {
        counter.real_inc_span = counter.real_inc_span + 1
      }
    }
    let new_col = if need_insert {
      table.insert_empty_col(new_index)
    } else {
      table.make_col(new_index)
    }
    if need_insert {
      new_col.newly_created = true
      new_col.generator_cell = Some(cell)
      new_col.col_model = col.col_model
      new_col.use_next_col_style()
    }
    duplicate_col(
      r, cell, expand_index, expand_value, new_col, cell_map, processing,
    )
  }
  let flat_map : Map[Int32, ExpandedCell] = Map([])
  for _key, entry in cell_map {
    flat_map.set(entry.0.seq, entry.1)
  }
  init_row_parent_and_col_parent(cell_map)
  add_new_cell_to_parent_descendants(table, flat_map)
}

///|
/// Upstream CellColExpander.isAllowReuse (L155-166).
fn col_is_allow_reuse(
  cell : ExpandedCell,
  table : ExpandedTable,
  index : Int32,
) -> Bool {
  if index >= table.cols.length() {
    return false
  }
  let col = table.cols[index]
  if col.newly_created {
    let a = cell.get_expandable_col_parent()
    match col.generator_cell {
      Some(gen) => {
        let b = gen.get_expandable_col_parent()
        match (a, b) {
          (Some(pa), Some(pb)) => pa.seq == pb.seq
          _ => false
        }
      }
      None => false
    }
  } else {
    false
  }
}

///|
/// Upstream CellColExpander.duplicateCol (L169-198).
fn duplicate_col(
  col : ExpandedCol,
  cell : ExpandedCell,
  expand_index : Int32,
  expand_value : XptValue,
  new_col : ExpandedCol,
  cell_map : Map[Int32, (ExpandedCell, ExpandedCell)],
  processing : Array[ExpandedCell],
) -> Unit {
  new_col.col_model = col.col_model
  let mut next_cell = col.first_cell
  let mut new_cell = new_col.first_cell
  while next_cell is Some(nc) {
    match new_cell {
      Some(ncc) => {
        if cell_same(nc, cell) {
          copy_cell_value(nc, ncc)
          ncc.expand_index = expand_index
          ncc.expand_value = Some(expand_value)
          cell_map.set(nc.seq, (nc, ncc))
        } else {
          match cell.col_descendants {
            Some(descendants) =>
              match descendants.get(nc.name_or_empty()) {
                Some(cells) =>
                  if list_contains_cell(cells, nc) {
                    copy_cell_value(nc, ncc)
                    cell_map.set(nc.seq, (nc, ncc))
                    if ncc.is_expandable() {
                      processing.push(ncc)
                    }
                  } else {
                    ncc.style_id = nc.style_id
                  }
                None => ncc.style_id = nc.style_id
              }
            None => ncc.style_id = nc.style_id
          }
        }
        new_cell = ncc.down
      }
      None => break
    }
    next_cell = nc.down
  }
}

///|
/// Upstream CellColExpander.java:20.
pub(all) struct CellColExpander {}

///|
pub impl ICellExpander for CellColExpander with fn expand(
  self,
  cell : ExpandedCell,
  processing : Array[ExpandedCell],
  rt : XptRuntime,
) -> Unit raise XptFail {
  run_cell_expander(self, cell, processing, rt)
}

///|
pub impl ICellExpander for CellColExpander with fn remove_cell(
  _self,
  cell : ExpandedCell,
) -> Unit {
  col_remove_cell(cell)
}

///|
pub impl ICellExpander for CellColExpander with fn extend_cells(
  _self,
  cell : ExpandedCell,
  counter : ExpandCounter,
) -> Unit {
  col_extend_cells(cell, counter)
}

///|
pub impl ICellExpander for CellColExpander with fn duplicate_cell(
  _self,
  cell : ExpandedCell,
  expand_index : Int32,
  expand_value : XptValue,
  processing : Array[ExpandedCell],
  counter : ExpandCounter,
) -> Unit {
  col_duplicate_cell(cell, expand_index, expand_value, processing, counter)
}
