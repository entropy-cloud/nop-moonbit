// Closed-face vector tests (Phase 1 Proof): coordinate to_text/format
// vectors + A1 projection, expanded-table layout (insert/remove row/col,
// merge proxy face, layer coordinate), expand engine r/c dispatch (expand
// rows / expand cols / combined row+col / parent-first requeue / empty
// expand clear + shouldRemoveEmpty / expandInplaceCount reuse /
// expandMaxCount clamp), processor callback invocations (two/three row/col),
// expression injection closure (evaluateCell / field / counters / fromScope),
// cell-set executables (range + layer coordinate + filter + toAbsolute),
// and error paths (missing-var-cell, max-expand-rows, error code strings).

///|
/// 受检错误捕获（WI3 偏差③事实族先例：工具链 `try?` 已移除）。
enum Att {
  AOk
  AErr(XptFail)
}

///|
fn attempt(f : () -> Unit raise XptFail) -> Att {
  let r = f() catch { e => return AErr(e) }
  let _ = r
  AOk
}

///|
/// Build a row-major named cell on a table at (row, col) with a model.
fn put_cell(
  table : ExpandedTable,
  row_index : Int32,
  col_index : Int32,
  name : String,
  model : XptCellModel?,
) -> ExpandedCell {
  let cell = table.rows[row_index].get_cell(col_index).unwrap()
  // template cells carry their name through the cell model (upstream
  // ExpandedCell.getName reads model.getName)
  let cell = match model {
    Some(m) => {
      cell.model = Some(m)
      cell
    }
    None =>
      if name != "" {
        let m = XptCellModel::make(name)
        cell.model = Some(m)
        cell
      } else {
        cell
      }
  }
  if name != "" {
    table.add_named_cell(cell)
  }
  cell
}

///|
test "coordinate: CellCoordinate.to_text vectors (L25-38)" {
  let c = CellCoordinate::make()
  c.cell_name = "A"
  assert_eq(c.to_text(), "A")
  c.position = 3
  // position != 0, not reverse, not relative → ":3"
  assert_eq(c.to_text(), "A:3")
  c.relative = true
  // relative + positive → ":​+3"
  assert_eq(c.to_text(), "A:+3")
  c.reverse = true
  assert_eq(c.to_text(), "A:!+3")
  c.position = -2
  // reverse + negative → ":!-2" (no plus for negatives)
  assert_eq(c.to_text(), "A:!-2")
  c.reverse = false
  assert_eq(c.to_text(), "A:-2")
}

///|
test "coordinate: CellLayerCoordinate.to_string grammar (L43-59)" {
  let coord = CellLayerCoordinate::make()
  coord.cell_name = "C"
  assert_eq(coord.to_string(), "C")
  let a = CellCoordinate::make()
  a.cell_name = "A"
  a.position = 1
  let b = CellCoordinate::make()
  b.cell_name = "B"
  b.position = 2
  coord.row_coordinates = Some([a, b])
  assert_eq(coord.to_string(), "C[A:1,B:2]")
  assert_true(coord.has_parent())
  let d = CellCoordinate::make()
  d.cell_name = "D"
  d.position = 1
  coord.col_coordinates = Some([d])
  assert_eq(coord.to_string(), "C[A:1,B:2;D:1]")
  let empty = CellLayerCoordinate::make()
  empty.cell_name = "X"
  empty.row_coordinates = Some([])
  assert_true(!empty.has_parent())
}

///|
test "coordinate: position_to_ab_string 0-based internal / 1-based display" {
  assert_eq(position_to_ab_string(0, 0), "A1")
  assert_eq(position_to_ab_string(0, 25), "Z1")
  assert_eq(position_to_ab_string(0, 26), "AA1")
  assert_eq(position_to_ab_string(1, 27), "AB2")
  assert_eq(position_to_ab_string(10, 702), "AAA11")
}

///|
test "layout: make_empty grid + named cells + assigned indexes" {
  let table = ExpandedTable::make_empty(2, 3)
  assert_eq(table.rows.length(), 2)
  assert_eq(table.cols.length(), 3)
  let a1 = put_cell(table, 0, 0, "A", None)
  let b1 = put_cell(table, 0, 1, "B", None)
  let _ = b1
  assert_true(cell_same(table.get_named_cell("A").unwrap(), a1))
  assert_true(cell_same(table.get_last_named_cell("A").unwrap(), a1))
  assert_true(table.get_named_cell("Z") is None)
  table.assign_row_and_col_indexes()
  assert_eq(table.rows[1].get_row_index(), 1)
  assert_eq(table.cols[2].get_col_index(), 2)
}

///|

///|
test "layout: insert/remove empty row rewires column heads" {
  let table = ExpandedTable::make_empty(2, 2)
  let a1 = put_cell(table, 0, 0, "A", None)
  // insert at head: new row becomes row 0, its first cell chains down
  let _new_row = table.insert_empty_row(0)
  assert_eq(table.rows.length(), 3)
  assert_true(
    cell_same(
      table.rows[0].get_cell(0).unwrap().get_real_cell(),
      table.rows[0].get_cell(0).unwrap(),
    ),
  )
  let down_of_new = table.rows[0].first_cell.unwrap().down.unwrap()
  assert_true(cell_same(down_of_new.get_real_cell(), a1))
  table.remove_row(0)
  assert_eq(table.rows.length(), 2)
  assert_true(cell_same(table.rows[0].get_cell(0).unwrap(), a1))
}

///|
test "layout: mark_proxy merge face + isProxyCell/offsets + changeRowSpan" {
  let table = ExpandedTable::make_empty(3, 3)
  let merged = put_cell(table, 0, 0, "M", None)
  merged.merge_down = 1
  merged.merge_across = 1
  merged.mark_proxy()
  let right = merged.right.unwrap()
  let down = merged.down.unwrap()
  assert_true(right.is_proxy_cell())
  assert_true(down.is_proxy_cell())
  assert_eq(right.row_offset, 0)
  assert_eq(right.col_offset, 1)
  assert_eq(down.row_offset, 1)
  assert_eq(down.col_offset, 0)
  assert_true(cell_same(right.get_real_cell(), merged))
  // 移除重复 mark 不在面内：upstream Guard 会拒，port 允许幂等 walk（降级表）
  merged.change_row_span(-1)
  assert_eq(merged.merge_down, 0)
}

///|
test "layout: ExpandedCell layer coordinate face (L112-158)" {
  let table = ExpandedTable::make_empty(2, 2)
  let parent = put_cell(table, 0, 0, "P", None)
  let child = put_cell(table, 1, 0, "Q", None)
  child.row_parent = Some(parent)
  parent.expand_index = 2
  let coord = child.get_layer_coordinate()
  assert_eq(coord.cell_name, "Q")
  match coord.row_coordinates {
    Some(rows) => {
      assert_eq(rows.length(), 1)
      assert_eq(rows[0].cell_name, "P")
      // position = expandIndex + 1
      assert_eq(rows[0].position, 3)
    }
    None => assert_true(false)
  }
  assert_true(coord.col_coordinates is None)
}

///|
test "layout: get_row_closest / roots / expandable parents" {
  let table = ExpandedTable::make_empty(2, 1)
  let root = put_cell(table, 0, 0, "R", None)
  let mid = put_cell(table, 1, 0, "S", None)
  mid.row_parent = Some(root)
  assert_true(cell_same(mid.get_row_closest("R").unwrap(), root))
  assert_true(cell_same(mid.get_row_closest("S").unwrap(), mid))
  assert_true(mid.get_row_closest("Z") is None)
  assert_true(cell_same(mid.get_row_root(), root))
  // expandable parent: root carries an expandType R
  let model = XptCellModel::make("R")
  model.expand_type = Some(R)
  root.model = Some(model)
  assert_true(cell_same(mid.get_expandable_row_parent().unwrap(), root))
  // mid has no col parent chain
  assert_true(mid.get_expandable_col_parent() is None)
  assert_true(cell_same(mid.get_col_root(), mid))
  assert_eq(mid.get_row_parent_expand_index(), root.expand_index)
  assert_eq(mid.get_col_parent_expand_index(), -1)
}

///|
test "layout: isStaticCell / markEvaluated / setRemoved semantics" {
  let table = ExpandedTable::make_empty(1, 1)
  let static_cell = put_cell(table, 0, 0, "S", None)
  assert_true(static_cell.is_static_cell())
  let model = XptCellModel::make("D")
  model.expand_type = Some(R)
  model.value_action = Some(_rt => VInt(1))
  let dynamic = put_cell(table, 0, 0, "D", Some(model))
  assert_true(!dynamic.is_static_cell())
  dynamic.value = VInt(7)
  dynamic.expand_value = Some(VStr("x"))
  dynamic.mark_evaluated()
  assert_true(dynamic.evaluated)
  assert_eq(dynamic.expand_index, 0)
  assert_true(dynamic.value is VNull)
  dynamic.set_removed(true)
  assert_true(dynamic.removed)
  assert_true(dynamic.value is VNull)
  assert_true(dynamic.evaluated)
}

///|
test "expand: row dispatch (XptExpandType r) — expand rows per source algorithm" {
  let table = ExpandedTable::make_empty(2, 2)
  let a_model = XptCellModel::make("A")
  a_model.expand_type = Some(R)
  a_model.expand_action = Some(_rt => VList([VInt(1), VInt(2), VInt(3)]))
  let a = put_cell(table, 1, 0, "A", Some(a_model))
  // B is a row descendant of A (copied per duplicateRow)
  let b = put_cell(table, 1, 1, "B", None)
  b.row_parent = Some(a)
  a.row_descendants = Some((Map([]) : Map[String, Array[ExpandedCell]]))
  a.row_descendants.unwrap().set("B", [b])
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let expander = TableExpander::make(table)
  expander.expand(rt)
  // 1 template row + 2 inserted duplicates = 4 rows
  assert_eq(table.rows.length(), 4)
  // named cells: A originals (3) + B copies (3)
  assert_eq(table.get_named_cells("A").unwrap().length(), 3)
  assert_eq(table.get_named_cells("B").unwrap().length(), 3)
  // expand values follow the injected expand list in order
  assert_eq(
    table.get_named_cell("A").unwrap().expand_value.unwrap().to_text(),
    "1",
  )
  assert_eq(
    table.get_last_named_cell("A").unwrap().expand_value.unwrap().to_text(),
    "3",
  )
  assert_eq(table.get_last_named_cell("A").unwrap().expand_index, 2)
  // duplicate carries the row descendant with it
  assert_true(
    table.get_last_named_cell("A").unwrap().right is Some(_) &&
    table.get_named_cells("B").unwrap().length() == 3,
  )
  assert_true(a.is_expanded())
}

///|
test "expand: col dispatch (XptExpandType c) — expand cols per source algorithm" {
  let table = ExpandedTable::make_empty(1, 2)
  let a_model = XptCellModel::make("A")
  a_model.expand_type = Some(C)
  a_model.expand_action = Some(_rt => VList([VStr("x"), VStr("y")]))
  let _a = put_cell(table, 0, 1, "A", Some(a_model))
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let expander = TableExpander::make(table)
  expander.expand(rt)
  // 2 template cols + 1 inserted duplicate = 3 cols
  assert_eq(table.cols.length(), 3)
  assert_eq(table.get_named_cells("A").unwrap().length(), 2)
  assert_eq(
    table.get_last_named_cell("A").unwrap().expand_value.unwrap().to_text(),
    "y",
  )
  assert_eq(table.get_last_named_cell("A").unwrap().expand_index, 1)
}

///|
test "expand: combined row + col expansion with parent-first requeue" {
  let table = ExpandedTable::make_empty(2, 2)
  // row expander on (1,0); col expander on (0,1) whose... col parent is the
  // row-expanded cell below-left? Use rowParent link: col cell A2 has
  // rowParent = A1 (row expander) — TableExpander must expand A1 first.
  let row_model = XptCellModel::make("A1")
  row_model.expand_type = Some(R)
  row_model.expand_action = Some(_rt => VList([VInt(1), VInt(2)]))
  let a1 = put_cell(table, 1, 0, "A1", Some(row_model))
  let col_model = XptCellModel::make("B2")
  col_model.expand_type = Some(C)
  col_model.expand_action = Some(_rt => VList([VStr("p"), VStr("q")]))
  let b2 = put_cell(table, 1, 1, "B2", Some(col_model))
  b2.row_parent = Some(a1)
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let expander = TableExpander::make(table)
  expander.expand(rt)
  // row side: 2 + 1 = 3 rows; col side: 2 + 1 = 3 cols
  assert_eq(table.rows.length(), 3)
  assert_eq(table.cols.length(), 3)
  assert_eq(table.get_named_cells("A1").unwrap().length(), 2)
  assert_eq(table.get_named_cells("B2").unwrap().length(), 2)
  // all expanders finished
  for row in table.rows {
    for cell in row.get_cells() {
      assert_true(cell.is_expanded())
    }
  }
}

///|
test "expand: getCellExpander r/c/null dispatch face (TableExpander L61-70)" {
  let table = ExpandedTable::make_empty(1, 1)
  let expander = TableExpander::make(table)
  let r_model = XptCellModel::make("r")
  r_model.expand_type = Some(R)
  let c_model = XptCellModel::make("c")
  c_model.expand_type = Some(C)
  let plain = put_cell(table, 0, 0, "plain", None)
  let rc = put_cell(table, 0, 0, "r", Some(r_model))
  let cc = put_cell(table, 0, 0, "c", Some(c_model))
  // dispatch is observable through the expand side effects checked above;
  // here we verify the null-expander no-op face via expand of a static cell
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let proc : Array[String] = []
  expander.get_cell_expander(plain).expand(plain, [], rt)
  expander.get_cell_expander(rc).remove_cell(rc)
  expander.get_cell_expander(cc).remove_cell(cc)
  let _ = proc
  assert_true(plain.is_expanded())
  assert_true(rc.removed)
  assert_true(cc.removed)
}

///|
test "expand: empty expand list clears (markEvaluated) or removes (shouldRemoveEmpty)" {
  let table = ExpandedTable::make_empty(1, 2)
  let clear_model = XptCellModel::make("C1")
  clear_model.expand_type = Some(R)
  clear_model.expand_action = Some(_rt => VList([]))
  let c1 = put_cell(table, 0, 0, "C1", Some(clear_model))
  let rm_model = XptCellModel::make("C2")
  rm_model.expand_type = Some(R)
  rm_model.expand_action = Some(_rt => VList([]))
  rm_model.should_remove_empty = true
  let c2 = put_cell(table, 0, 1, "C2", Some(rm_model))
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let expander = TableExpander::make(table)
  expander.expand(rt)
  assert_true(c1.evaluated)
  assert_eq(c1.expand_index, 0)
  assert_true(!c1.removed)
  assert_true(c2.removed)
}

///|
test "expand: expandMinCount fills nulls / expandMaxCount clamps (L70-87)" {
  let table = ExpandedTable::make_empty(1, 2)
  let min_model = XptCellModel::make("F1")
  min_model.expand_type = Some(R)
  min_model.expand_action = Some(_rt => VList([VInt(1)]))
  min_model.expand_min_count = Some(3)
  let _f1 = put_cell(table, 0, 0, "F1", Some(min_model))
  let max_model = XptCellModel::make("F2")
  max_model.expand_type = Some(R)
  max_model.expand_action = Some(_rt => {
    VList([VInt(1), VInt(2), VInt(3), VInt(4)])
  })
  max_model.expand_max_count = Some(2)
  let _f2 = put_cell(table, 0, 1, "F2", Some(max_model))
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let expander = TableExpander::make(table)
  expander.expand(rt)
  // F1: min 3 → 3 named cells (fill nulls)
  assert_eq(table.get_named_cells("F1").unwrap().length(), 3)
  assert_eq(
    table.get_last_named_cell("F1").unwrap().expand_value.unwrap().to_text(),
    "null",
  )
  // F2: max 2 → 2 named cells
  assert_eq(table.get_named_cells("F2").unwrap().length(), 2)
}

///|
test "expand: expandInplaceCount reuses in-place rows before inserting" {
  // 4 template rows: 1 expand-row + 3 reserve rows (expandInplaceCount=2
  // spans rows 1..2 relative to the expand row's span of 1... mirror the
  // upstream duplicate semantics: newIndex = index + span*expandIndex).
  let table = ExpandedTable::make_empty(4, 1)
  let model = XptCellModel::make("A")
  model.expand_type = Some(R)
  model.expand_action = Some(_rt => VList([VInt(1), VInt(2), VInt(3), VInt(4)]))
  model.expand_inplace_count = Some(2)
  let _a = put_cell(table, 0, 0, "A", Some(model))
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let expander = TableExpander::make(table)
  expander.expand(rt)
  // expandIndex 0/1 reuse reserve rows; 2/3 insert → 6 rows total
  assert_eq(table.rows.length(), 6)
  assert_eq(table.get_named_cells("A").unwrap().length(), 4)
  // reserve rows are reused (not newly-created); the two inserts land at
  // template rows 2 and 3 (newIndex = index + span * expandIndex)
  assert_true(!table.rows[0].newly_created)
  assert_true(!table.rows[1].newly_created)
  assert_true(table.rows[2].newly_created)
  assert_true(table.rows[3].newly_created)
  assert_true(!table.rows[4].newly_created)
  assert_eq(table.rows[2].generator_cell.unwrap().name_or_empty(), "A")
}

///|
test "expand: max-expand-rows fail-fast (ExpandedTable L322-333)" {
  let table = ExpandedTable::make_empty(2, 1)
  table.max_expand_rows = 3
  let model = XptCellModel::make("A")
  model.expand_type = Some(R)
  model.expand_action = Some(_rt => VList([VInt(1), VInt(2), VInt(3)]))
  let _a = put_cell(table, 1, 0, "A", Some(model))
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let expander = TableExpander::make(table)
  match
    attempt(() => {
      let _ = expander.expand(rt)
    }) {
    AErr(f) => {
      assert_eq(f.code(), ERR_XPT_MAX_EXPAND_ROWS_EXCEEDED)
      match f {
        MaxExpandRowsExceeded(sheet_name, max) => {
          assert_eq(max, 3)
          assert_true(sheet_name is None)
        }
        _ => assert_true(false)
      }
    }
    AOk(_) => assert_true(false)
  }
}

///|
test "processor: visitTwoRow / visitThreeRow callbacks with index" {
  let table = ExpandedTable::make_empty(3, 3)
  let row1 = table.rows[0]
  let row2 = table.rows[1]
  let row3 = table.rows[2]
  // two-row counter processor
  let visited : Array[Int32] = []
  let p1 : &ITwoCellProcessor = TwoCounter::{ log: visited, }
  ExpandedRow::visit_two_row(row1, row2, p1)
  assert_eq(visited.length(), 3)
  assert_eq(visited[2], 2)
  // three-row counter processor
  let visited3 : Array[Int32] = []
  let p2 : &IThreeCellProcessor = ThreeCounter::{ log: visited3, }
  ExpandedRow::visit_three_row(row1, row2, row3, p2)
  assert_eq(visited3.length(), 3)
  // column faces
  let visited_c : Array[Int32] = []
  let p3 : &ITwoCellProcessor = TwoCounter::{ log: visited_c, }
  ExpandedCol::visit_two_col(table.cols[0], table.cols[1], p3)
  assert_eq(visited_c.length(), 3)
  let visited_c3 : Array[Int32] = []
  let p4 : &IThreeCellProcessor = ThreeCounter::{ log: visited_c3, }
  ExpandedCol::visit_three_col(table.cols[0], table.cols[1], table.cols[2], p4)
  assert_eq(visited_c3.length(), 3)
}

///|
struct TwoCounter {
  log : Array[Int32]
}

///|
impl ITwoCellProcessor for TwoCounter with fn process(
  self,
  _c1 : ExpandedCell,
  _c2 : ExpandedCell?,
  index : Int32,
) -> Unit {
  self.log.push(index)
}

///|
struct ThreeCounter {
  log : Array[Int32]
}

///|
impl IThreeCellProcessor for ThreeCounter with fn process(
  self,
  _c1 : ExpandedCell,
  _c2 : ExpandedCell?,
  _c3 : ExpandedCell?,
  index : Int32,
) -> Unit {
  self.log.push(index)
}

///|
test "runtime: expression injection closure — evaluateCell + counters + scope" {
  let evaluated : Array[String] = []
  let rt = XptRuntime::make(
    (cell, _rt) => {
      evaluated.push(cell.name_or_empty())
      VInt(cell.expand_index)
    },
    (name, _rt) => VStr("field:" + name),
  )
  let table = ExpandedTable::make_empty(1, 2)
  let a1 = put_cell(table, 0, 0, "A1", None)
  let b1 = put_cell(table, 0, 1, "B1", None)
  rt.set_cell(a1)
  assert_true(cell_same(rt.cell.unwrap(), a1))
  assert_eq(rt.row.unwrap().seq, table.rows[0].seq)
  assert_eq(rt.evaluate_cell(b1).to_text(), "-1")
  assert_eq(rt.evaluate_cell(a1).to_text(), "-1")
  assert_eq(evaluated, ["B1", "A1"])
  // dataset field access through the injected closure
  assert_eq(rt.field("name").to_text(), "field:name")
  // counter faces: incAndGet 返回递增前的值
  assert_eq(rt.inc_and_get("cnt", 1), 0)
  assert_eq(rt.inc_and_get("cnt", 2), 1)
  assert_eq(rt.get_and_inc("cnt", 1), 3)
  assert_eq(rt.seq("rowSeq"), 0)
  assert_eq(rt.seq("rowSeq"), 1)
  // scope face: fromScope round trip (IXptRuntime L33-35)
  let scope = rt.scope
  assert_true(XptRuntime::from_scope(scope) is None)
  scope.set_value(VAR_XPT_RT, VRuntime(rt))
  assert_true(XptRuntime::from_scope(scope) is Some(_))
}

///|
test "runtime: ReportExpressionParser face = useEvalException + ExprFeatures.ALL" {
  let parser = ReportExpressionParser::make()
  // L17-18: setUseEvalException(true) + enableFeatures(ExprFeatures.ALL)
  assert_true(parser.features.use_eval_exception)
  assert_true(parser.features.allow_cell_coordinate)
  assert_true(parser.features.allow_cell_range)
  assert_true(parser.features.allow_filter_cell_set)
}

///|
test "expr: CellRangeExecutable evaluates via injected closure + expr face" {
  let table = ExpandedTable::make_empty(1, 2)
  let a1 = put_cell(table, 0, 0, "A1", None)
  let b1 = put_cell(table, 0, 1, "B1", None)
  let evaluated : Array[String] = []
  let rt = XptRuntime::make(
    (cell, _rt) => {
      evaluated.push(cell.name_or_empty())
      VNull
    },
    (_name, _rt) => VNull,
  )
  rt.set_cell(a1)
  let range = CellRange::make(0, 0, 0, 1)
  let exec : ICellSetExecutable = Range(CellRangeExecutable::make(range, false))
  assert_eq(exec.get_expr(), "A1:B1")
  let cell_set = exec.execute(rt)
  assert_eq(cell_set.cells.length(), 2)
  assert_eq(evaluated, ["A1", "B1"])
  // toAbsolute face keeps the same expr, flips the flag
  let abs = exec.to_absolute()
  assert_eq(abs.get_expr(), "A1:B1")
  match abs {
    Range(inner) => assert_true(inner.absolute)
    _ => assert_true(false)
  }
  let _ = b1
}

///|
test "expr: absolute range resolves registry directly (L68-70)" {
  let table = ExpandedTable::make_empty(1, 2)
  let a1 = put_cell(table, 0, 0, "A1", None)
  let _b1 = put_cell(table, 0, 1, "B1", None)
  // relative range from a cell without parents falls to the named registry
  // anyway; absolute flag picks resolveAbsoluteCellRange — same registry
  // face here, distinguished by not consulting parents.
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  rt.set_cell(a1)
  let range = CellRange::make(0, 0, 0, 1)
  let exec : ICellSetExecutable = Range(CellRangeExecutable::make(range, true))
  let cell_set = exec.execute(rt)
  assert_eq(cell_set.cells.length(), 2)
}

///|
test "expr: missing xptRt cell → ERR_XPT_MISSING_VAR_CELL (L62/L66)" {
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let range = CellRange::make(0, 0, 0, 0)
  let exec : ICellSetExecutable = Range(CellRangeExecutable::make(range, false))
  let layer = CellLayerCoordinateExecutable::make(
    CellLayerCoordinate::make(),
    false,
  )
  let exec2 : ICellSetExecutable = LayerCoordinate(layer)
  for subject in [exec, exec2] {
    match
      attempt(() => {
        let _ = subject.execute(rt)
      }) {
      AErr(f) => assert_eq(f.code(), ERR_XPT_MISSING_VAR_CELL)
      AOk(_) => assert_true(false)
    }
  }
}

///|
test "expr: FilterCellSetExecutable filters truthy + wraps absolute inner" {
  let table = ExpandedTable::make_empty(1, 2)
  let _a1 = put_cell(table, 0, 0, "A1", None)
  let _b1 = put_cell(table, 0, 1, "B1", None)
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  rt.set_cell(table.rows[0].get_cell(0).unwrap())
  let range = CellRange::make(0, 0, 0, 1)
  let inner : ICellSetExecutable = Range(
    CellRangeExecutable::make(range, false),
  )
  // keep only the second cell (index 1) — truthy predicate face
  let filtered : FilterCellSetExecutable = {
    expr: "A1:B1[idx=2]",
    executable: inner,
    predicate: (cell, _rt) => cell.get_col_index() == 1,
  }
  let exec : ICellSetExecutable = Filter(filtered)
  let cell_set = exec.execute(rt)
  assert_eq(cell_set.cells.length(), 1)
  assert_eq(cell_set.cells[0].name_or_empty(), "B1")
  // toAbsolute: relative inner becomes absolute, outer wraps it
  let abs = exec.to_absolute()
  match abs {
    Filter(inner_abs) =>
      match inner_abs.executable {
        Range(range_abs) => assert_true(range_abs.absolute)
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
  // absolute inner → to_absolute returns the same wrapper
  let abs2 = exec.to_absolute()
  match abs2 {
    Filter(f2) => assert_eq(f2.expr, "A1:B1[idx=2]")
    _ => assert_true(false)
  }
}

///|
test "expr: ExpandedCellSet.filter face" {
  let table = ExpandedTable::make_empty(1, 3)
  let cells = [
    put_cell(table, 0, 0, "A", None),
    put_cell(table, 0, 1, "B", None),
    put_cell(table, 0, 2, "C", None),
  ]
  let cell_set = ExpandedCellSet::make("A:C", cells)
  let filtered = cell_set.filter(cell => cell.get_col_index() != 1)
  assert_eq(filtered.cells.length(), 2)
  assert_eq(filtered.expr, "A:C")
}

///|
test "helper: resolveCell falls to named registry + parent walks (L223-235)" {
  let table = ExpandedTable::make_empty(2, 1)
  let p = put_cell(table, 0, 0, "P", None)
  let q = put_cell(table, 1, 0, "Q", None)
  q.row_parent = Some(p)
  // resolveCell(Q-cell, "P") → row parent walk hits [P]
  let found = resolve_cell(q, "P")
  assert_true(found is Some(_))
  assert_eq(found.unwrap().length(), 1)
  assert_true(cell_same(found.unwrap()[0], p))
  // resolveCell(Q-cell, "Z") → falls to table named registry (empty)
  assert_true(resolve_cell(q, "Z") is None)
}

///|
test "helper: resolve_layer_coordinate absolute + relative row coords (L47-103)" {
  let table = ExpandedTable::make_empty(3, 1)
  let p0 = put_cell(table, 0, 0, "P", None)
  p0.expand_index = 0
  let p1 = put_cell(table, 1, 0, "P", None)
  p1.expand_index = 1
  let child = put_cell(table, 2, 0, "C", None)
  child.row_parent = Some(p0)
  // P1 exposes its row descendants so the final descendants lookup succeeds
  p1.row_descendants = Some((Map([]) : Map[String, Array[ExpandedCell]]))
  p1.row_descendants.unwrap().set("C", [child])
  // layer coordinate C[P:2]: absolute position 2 → cells[P][1] = P1
  let coord = CellLayerCoordinate::make()
  coord.cell_name = "C"
  let pc = CellCoordinate::make()
  pc.cell_name = "P"
  pc.position = 2
  coord.row_coordinates = Some([pc])
  let resolved = resolve_layer_coordinate(child, coord)
  assert_true(resolved is Some(_))
  assert_eq(resolved.unwrap().length(), 1)
  assert_true(cell_same(resolved.unwrap()[0], child))
  // relative coordinate: closest P of child is P0 (expandIndex 0), pos=-1
  // → index -1 <0 → resolvedCell stays None → resolve-to-null (L83-89)
  let pc_rel = CellCoordinate::make()
  pc_rel.cell_name = "P"
  pc_rel.relative = true
  pc_rel.position = -1
  coord.row_coordinates = Some([pc_rel])
  assert_true(resolve_layer_coordinate(child, coord) is None)
  // out-of-range absolute position → resolve-to-null (L91-94)
  let pc_far = CellCoordinate::make()
  pc_far.cell_name = "P"
  pc_far.position = 3
  coord.row_coordinates = Some([pc_far])
  assert_true(resolve_layer_coordinate(child, coord) is None)
}

///|
test "errors: XptErrors code strings verbatim (XptErrors.java L10-38)" {
  assert_eq(ARG_SHEET_NAME, "sheetName")
  assert_eq(ARG_CELL_POS, "cellPos")
  assert_eq(ARG_ROW_PARENT, "rowParent")
  assert_eq(ARG_COL_PARENT, "colParent")
  assert_eq(ERR_XPT_INVALID_ROW_PARENT, "nop.err.xpt.invalid-row-parent")
  assert_eq(ERR_XPT_INVALID_COL_PARENT, "nop.err.xpt.invalid-col-parent")
  assert_eq(
    ERR_XPT_ROW_PARENT_CONTAINS_LOOP,
    "nop.err.xpt.row-parent-contains-loop",
  )
  assert_eq(
    ERR_XPT_COL_PARENT_CONTAINS_LOOP,
    "nop.err.xpt.col-parent-contains-loop",
  )
  assert_eq(ERR_XPT_MISSING_VAR_DS, "nop.err.xpt.missing-var-ds")
  assert_eq(ERR_XPT_MISSING_VAR_CELL, "nop.err.xpt.missing-var-cell")
  assert_eq(
    ERR_XPT_MAX_EXPAND_ROWS_EXCEEDED,
    "nop.err.xpt.max-expand-rows-exceeded",
  )
  assert_eq(
    ERR_XPT_CELL_EXPR_RESULT_NOT_ONE_CELL,
    "nop.err.xpt.cell-expr-result-not-one-cell",
  )
  // typed carrier face
  assert_eq(MissingVarCell.code(), ERR_XPT_MISSING_VAR_CELL)
  match
    (MissingVarDs("ds1").code(), MaxExpandRowsExceeded(Some("s"), 5).code()) {
    (a, b) => {
      assert_eq(a, ERR_XPT_MISSING_VAR_DS)
      assert_eq(b, ERR_XPT_MAX_EXPAND_ROWS_EXCEEDED)
    }
  }
}

///|
test "errors: param/auth constant faces verbatim" {
  assert_eq(
    ERR_REPORT_PARAM_MISSING_REQUIRED,
    "nop.err.report.param.missing-required",
  )
  assert_eq(ERR_REPORT_PARAM_UNKNOWN, "nop.err.report.param.unknown")
  assert_eq(ERR_REPORT_PARAM_TYPE_ERROR, "nop.err.report.param.type-error")
  assert_eq(ERR_REPORT_AUTH_REPORT_DENIED, "nop.err.report.auth.report-denied")
  assert_eq(
    ERR_REPORT_AUTH_DATASOURCE_DENIED,
    "nop.err.report.auth.datasource-denied",
  )
}

///|
test "constants: XptConstants face verbatim (XptConstants.java L13+)" {
  assert_eq(VAR_CELL, "cell")
  assert_eq(VAR_ROW, "row")
  assert_eq(VAR_SHEET, "sheet")
  assert_eq(VAR_TABLE, "table")
  assert_eq(VAR_XPT_RT, "xptRt")
  assert_eq(MODEL_TYPE_XPT, "xpt")
  assert_eq(FILE_TYPE_XPT_XML, "xpt.xml")
  assert_eq(FILE_TYPE_XPT_XLSX, "xpt.xlsx")
  assert_eq(STD_DOMAIN_REPORT_EXPR, "report-expr")
  assert_eq(KEY_SUM, "SUM")
  assert_eq(KEY_ALL_SUM, "ALL_SUM")
  assert_eq(KEY_RANK, "RANK")
  assert_eq(KEY_ACCSUM, "ACCSUM")
  assert_eq(DEFAULT_WIDTH, 8.5)
}

///|
test "template: XptExpandType r/c face + value_to_iterator coercion" {
  assert_eq(R.to_text(), "r")
  assert_eq(C.to_text(), "c")
  assert_eq(value_to_iterator(VNull).length(), 0)
  assert_eq(value_to_iterator(VInt(3))[0].to_text(), "3")
  assert_eq(value_to_iterator(VList([VInt(1), VInt(2)])).length(), 2)
  let model = XptCellModel::make("A")
  assert_eq(model.row_expand_span, 1)
  assert_eq(model.col_expand_span, 1)
  assert_true(model.expand_type is None)
}

///|
test "layout: remove_row merges spanning cell downward (upstream L481-493)" {
  let table = ExpandedTable::make_empty(3, 1)
  let merged = put_cell(table, 0, 0, "M", None)
  merged.merge_down = 1
  merged.value = VInt(42)
  merged.merge_down = 1
  merged.mark_proxy()
  // remove the first row: the left-top cell spans 2 rows; the proxy below
  // inherits value/merge and becomes the real cell head (L481-493 branch)
  table.remove_row(0)
  assert_eq(table.rows.length(), 2)
  let head = table.rows[0].first_cell.unwrap().get_real_cell()
  assert_eq(head.value.to_text(), "42")
  assert_true(head.merge_down >= 0)
}

///|
test "runtime: ExpandedRow expanded-group faces (ExpandedRow L262-285)" {
  let table = ExpandedTable::make_empty(2, 1)
  let parent = put_cell(table, 0, 0, "P", None)
  let child = put_cell(table, 1, 0, "Q", None)
  child.row_parent = Some(parent)
  assert_eq(table.rows[1].get_expand_group(), Some("row-0"))
  // row 0 is the group header: row 1's expandGroup == "row-0"
  assert_true(table.rows[0].is_expand_group_header())
  assert_true(!table.rows[1].is_expand_group_header())
  assert_true(table.rows[0].get_expand_group() is None)
}
