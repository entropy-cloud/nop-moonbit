// extract/struct Block family + BlockFilters + HorzLineDetector (Closed
// Adjudication (a), 文本行/表格判定几何). Upstream citations (pin
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2): extract/struct/{Block,TextBlock,
// TextlineBlock,ShapeBlock,TableBlock,TableCellBlock,ParagraphBlock,ImageBlock,
// ResourcePage}.java, extract/BlockFilters.java, extract/parser/
// HorzLineDetector.java, extract/{ILineDetector,ITocDetector}.java.
// Java inheritance (Block base) is projected to a shared BlockBase struct
// embedded per block type; parser/processor/export pipelines and the
// ResourceDocument/TocTable host-typed remainder = host (Closed Adjudication
// (b)).

///|
/// Upstream extract/struct/Block.java (common block face: pageNo/pageBlockIndex/
/// viewBounding; increateViewBounding L60 = union projection).
pub(all) struct BlockBase {
  mut page_no : Int32
  mut page_block_index : Int32
  mut view_bounding : Rectangle?
}

///|
pub fn BlockBase::new() -> BlockBase {
  { page_no: 0, page_block_index: -1, view_bounding: None, }
}

///|
/// Upstream Block.java L60 increateViewBounding (null → copy, else union).
pub fn BlockBase::increate_view_bounding(
  self : BlockBase,
  rect : Rectangle,
) -> Unit {
  match self.view_bounding {
    None => self.view_bounding = Some(rect)
    Some(b) => self.view_bounding = Some(b.merge(rect))
  }
}

///|
/// Upstream extract/struct/TextBlock.java (text + viewFontSize + charBlocks).
pub(all) struct TextBlock {
  base : BlockBase
  mut text : String?
  mut view_font_size : Double
  mut char_blocks : Array[TextBlock]?
}

///|
pub fn TextBlock::new() -> TextBlock {
  {
    base: BlockBase::new(),
    text: None,
    view_font_size: 0.0,
    char_blocks: None,
  }
}

///|
/// Upstream TextBlock.java L59 addCharBlock (lazy list init).
pub fn TextBlock::add_char_block(self : TextBlock, block : TextBlock) -> Unit {
  match self.char_blocks {
    None => self.char_blocks = Some([block])
    Some(arr) => arr.push(block)
  }
}

///|
/// Upstream extract/struct/TextlineBlock.java (content + fontSize;
/// MutableString normalizedInput L4/L40 projected to trimmed string face —
/// io.nop.commons MutableString = nop-core string-tool face, Closed
/// Adjudication (c)).
pub(all) struct TextlineBlock {
  base : BlockBase
  mut content : String?
  mut font_size : Int32
  mut normalized_input : String?
}

///|
pub fn TextlineBlock::new() -> TextlineBlock {
  {
    base: BlockBase::new(),
    content: None,
    font_size: 0,
    normalized_input: None,
  }
}

///|
/// Upstream TextlineBlock.java L36 isEmpty.
pub fn TextlineBlock::is_empty(self : TextlineBlock) -> Bool {
  match self.content {
    None => true
    Some(c) => strip_java_ws(c).is_empty()
  }
}

///|
/// Upstream TextlineBlock.java L40 getNormalizedInput (null/empty → None;
/// lazy trim cache).
pub fn TextlineBlock::get_normalized_input(self : TextlineBlock) -> String? {
  match self.content {
    None => None
    Some(c) =>
      if c.length() <= 0 {
        None
      } else {
        match self.normalized_input {
          None => {
            let t = strip_java_ws(c)
            self.normalized_input = Some(t)
            Some(t)
          }
          Some(n) => Some(n)
        }
      }
  }
}

///|
/// Java String.stripLeading for the \s charset.
pub fn strip_java_ws(s : String) -> String {
  let cs = chars_of(s)
  let mut i = 0
  let n = cs.length()
  while i < n && is_java_space(cs[i]) {
    i += 1
  }
  let mut j = n
  while j > i && is_java_space(cs[j - 1]) {
    j -= 1
  }
  string_from_chars(cs, i, j)
}

///|
/// Upstream extract/struct/ShapeBlock.java (geometry-only block).
pub(all) struct ShapeBlock {
  base : BlockBase
}

///|
pub fn ShapeBlock::new() -> ShapeBlock {
  { base: BlockBase::new(), }
}

///|
/// Upstream extract/struct/TableCellBlock.java (rowIndex/colIndex/rowSpan/
/// colSpan/content; io.nop.core ICell interface face = host model surface —
/// cloned as plain struct here, Closed Adjudication (b) model-bound remainder).
pub(all) struct TableCellBlock {
  base : BlockBase
  mut row_index : Int32
  mut col_index : Int32
  mut row_span : Int32
  mut col_span : Int32
  mut content : String?
}

///|
/// Upstream TableCellBlock.java L32 constructor (default spans 1).
pub fn TableCellBlock::new(
  row : Int32,
  col : Int32,
  row_span : Int32,
  col_span : Int32,
) -> TableCellBlock {
  {
    base: BlockBase::new(),
    row_index: row,
    col_index: col,
    row_span,
    col_span,
    content: None,
  }
}

///|
/// Upstream TableBlock.java L143 containsCellBlock.
pub fn TableCellBlock::merge_down(self : TableCellBlock) -> Int32 {
  self.row_span - 1
}

///|
/// Upstream extract/struct/TableBlock.java (xpoints/ypoints/merged/
/// endingPageNo/min-max cell block index + cell grid; BaseTable/ICellView
/// nop-core model = host face projected to a dense cell grid, README
/// degradation table).
pub(all) struct TableBlock {
  base : BlockBase
  mut xpoints : Array[Double]?
  mut ypoints : Array[Double]?
  mut cells : Array[Array[TableCellBlock?]]?
  mut merged : Bool
  mut ending_page_no : Int32
  mut min_cell_block_index : Int32
  mut max_cell_block_index : Int32
}

///|
pub fn TableBlock::new() -> TableBlock {
  {
    base: BlockBase::new(),
    xpoints: None,
    ypoints: None,
    cells: None,
    merged: false,
    ending_page_no: -1,
    min_cell_block_index: -1,
    max_cell_block_index: -1,
  }
}

///|
/// Upstream TableBlock.java L76/L80 getRowCount/getColCount (BaseTable face).
pub fn TableBlock::get_row_count(self : TableBlock) -> Int32 {
  match self.cells {
    None => 0
    Some(rows) => rows.length()
  }
}

///|
pub fn TableBlock::get_col_count(self : TableBlock) -> Int32 {
  let mut n = 0
  match self.cells {
    None => ()
    Some(rows) =>
      for row in rows {
        n = imax(n, row.length())
      }
  }
  n
}

///|
/// Upstream TableBlock.java L135 getCell.
pub fn TableBlock::get_cell(
  self : TableBlock,
  row_idx : Int32,
  col_idx : Int32,
) -> TableCellBlock? {
  match self.cells {
    None => None
    Some(rows) =>
      if row_idx >= 0 && row_idx < rows.length() {
        let row = rows[row_idx]
        if col_idx >= 0 && col_idx < row.length() {
          row[col_idx]
        } else {
          None
        }
      } else {
        None
      }
  }
}

///|
/// Upstream TableBlock.java L140 addCell (BaseTable.setCell growth projection).
pub fn TableBlock::add_cell(
  self : TableBlock,
  row_idx : Int32,
  col_idx : Int32,
  cell : TableCellBlock,
) -> Unit {
  match self.cells {
    None => self.cells = Some([])
    Some(_) => ()
  }
  let rows = self.cells.unwrap()
  while rows.length() <= row_idx {
    rows.push([])
  }
  let row = rows[row_idx]
  while row.length() <= col_idx {
    row.push(None)
  }
  row[col_idx] = Some(cell)
}

///|
/// Upstream TableBlock.java L51 simplify (保留 xpoints 用于表格合并; ypoints
/// cleared).
pub fn TableBlock::simplify(self : TableBlock) -> Unit {
  self.ypoints = None
}

///|
/// Upstream TableBlock.java L144 containsCellBlock.
pub fn TableBlock::contains_cell_block(
  self : TableBlock,
  index : Int32,
) -> Bool {
  self.min_cell_block_index <= index && index <= self.max_cell_block_index
}

///|
/// Upstream TableBlock.java L148 resetCellBlockIndex (row-major renumber).
pub fn TableBlock::reset_cell_block_index(
  self : TableBlock,
  index : Int32,
) -> Int32 {
  let mut idx = index
  self.min_cell_block_index = idx
  for i in 0..<self.get_row_count() {
    for j in 0..<self.get_col_count() {
      match self.get_cell(i, j) {
        Some(cell) => {
          cell.base.page_block_index = idx
          cell.base.page_no = self.base.page_no
          idx += 1
        }
        None => ()
      }
    }
  }
  self.max_cell_block_index = idx - 1
  idx
}

///|
/// Upstream TableBlock.java L168 getCellBlockByIndex.
pub fn TableBlock::get_cell_block_by_index(
  self : TableBlock,
  index : Int32,
) -> TableCellBlock? {
  for i in 0..<self.get_row_count() {
    for j in 0..<self.get_col_count() {
      match self.get_cell(i, j) {
        Some(cell) =>
          if cell.base.page_block_index == index {
            return Some(cell)
          }
        None => ()
      }
    }
  }
  None
}

///|
/// Upstream extract/struct/ParagraphBlock.java (empty paragraph block).
pub(all) struct ParagraphBlock {
  base : BlockBase
}

///|
pub fn ParagraphBlock::new() -> ParagraphBlock {
  { base: BlockBase::new(), }
}

///|
/// Upstream ImageBlock reference face (IResourceImageHandler.
/// IResourceImageReference = host interface projected to a name marker).
pub(all) struct ImageReference {
  name : String
}

///|
/// Upstream extract/struct/ImageBlock.java (width/height/reference).
pub(all) struct ImageBlock {
  base : BlockBase
  mut width : Int32
  mut height : Int32
  mut reference : ImageReference?
}

///|
pub fn ImageBlock::new() -> ImageBlock {
  { base: BlockBase::new(), width: 0, height: 0, reference: None, }
}

///|
/// Heterogeneous sorted-block view of a page (ResourcePage._getSortedBlocks
/// merges textlines/tables/images; typed sum projection of the upstream
/// Block polymorphism).
pub(all) enum PageBlock {
  PText(TextBlock)
  PLine(TextlineBlock)
  PTable(TableBlock)
  PImage(ImageBlock)
  PCell(TableCellBlock)
}

///|
fn PageBlock::min_y(self : PageBlock) -> Double {
  let r = match self {
    PText(b) => b.base.view_bounding
    PLine(b) => b.base.view_bounding
    PTable(b) => b.base.view_bounding
    PImage(b) => b.base.view_bounding
    PCell(b) => b.base.view_bounding
  }
  match r {
    Some(rect) => rect.get_top()
    None => 0.0
  }
}

///|
fn PageBlock::set_page_block_index(
  self : PageBlock,
  index : Int32,
  page_no : Int32,
) -> Unit {
  match self {
    PText(b) => {
      b.base.page_block_index = index
      b.base.page_no = page_no
    }
    PLine(b) => {
      b.base.page_block_index = index
      b.base.page_no = page_no
    }
    PTable(b) => {
      b.base.page_block_index = index
      b.base.page_no = page_no
    }
    PImage(b) => {
      b.base.page_block_index = index
      b.base.page_no = page_no
    }
    PCell(b) => {
      b.base.page_block_index = index
      b.base.page_no = page_no
    }
  }
}

///|
/// Upstream extract/struct/ResourcePage.java (page block carriers).
pub(all) struct ResourcePage {
  mut page_no : Int32
  mut display_page_no : Int32
  mut page_header : Array[BlockBase]?
  mut page_footer : Array[BlockBase]?
  mut all_text_content : String?
  mut page_view_bounding : Rectangle?
  mut phrase_blocks : Array[TextBlock]
  mut char_blocks : Array[TextBlock]
  mut shape_blocks : Array[ShapeBlock]
  mut textlines : Array[TextlineBlock]
  mut image_blocks : Array[ImageBlock]
  mut tables : Array[TableBlock]
}

///|
pub fn ResourcePage::new() -> ResourcePage {
  {
    page_no: 0,
    display_page_no: 0,
    page_header: None,
    page_footer: None,
    all_text_content: None,
    page_view_bounding: None,
    phrase_blocks: [],
    char_blocks: [],
    shape_blocks: [],
    textlines: [],
    image_blocks: [],
    tables: [],
  }
}

///|
/// Upstream ResourcePage.java L51 simplify: phrase/char blocks → empty,
/// tables simplify (保留 shapeBlock), image blocks without reference removed.
pub fn ResourcePage::simplify(self : ResourcePage) -> Unit {
  self.phrase_blocks = []
  self.char_blocks = []
  for table in self.tables {
    table.simplify()
  }
  let kept : Array[ImageBlock] = []
  for img in self.image_blocks {
    match img.reference {
      Some(_) => kept.push(img)
      None => ()
    }
  }
  self.image_blocks = kept
}

///|
/// Upstream ResourcePage.java L201 _getSortedBlocks (stable y-ascending merge
/// of textlines/tables/images, Collections.sort mirror).
pub fn ResourcePage::get_sorted_blocks(self : ResourcePage) -> Array[PageBlock] {
  let blocks : Array[PageBlock] = []
  for b in self.textlines {
    blocks.push(PLine(b))
  }
  for b in self.tables {
    blocks.push(PTable(b))
  }
  for b in self.image_blocks {
    blocks.push(PImage(b))
  }
  stable_sort_by_y(blocks)
  blocks
}

///|
fn stable_sort_by_y(blocks : Array[PageBlock]) -> Unit {
  // insertion sort — mirrors Collections.sort stability on the
  // MinY-ascending comparator (ties keep insertion order)
  for i in 1..<blocks.length() {
    let key = blocks[i]
    let mut j = i - 1
    while j >= 0 && blocks[j].min_y() > key.min_y() {
      blocks[j + 1] = blocks[j]
      j -= 1
    }
    blocks[j + 1] = key
  }
}

///|
/// Upstream ResourcePage.java L186 resetAllBlockIndex (table cell renumber).
pub fn ResourcePage::reset_all_block_index(self : ResourcePage) -> Unit {
  let mut index = 1
  for block in self.get_sorted_blocks() {
    block.set_page_block_index(index, self.page_no)
    index += 1
    match block {
      PTable(table) => index = table.reset_cell_block_index(index)
      _ => ()
    }
  }
}

///|
/// Upstream ResourcePage.java L234 findBlockByIndex (page block + cell blocks;
/// typed sum returns the block whose base index matches; cell hits project to
/// the owning table's cell).
pub fn ResourcePage::find_block_by_index(
  self : ResourcePage,
  index : Int32,
) -> PageBlock? {
  for block in self.get_sorted_blocks() {
    let base = match block {
      PText(b) => Some(b.base)
      PLine(b) => Some(b.base)
      PTable(b) => Some(b.base)
      PImage(b) => Some(b.base)
      PCell(b) => Some(b.base)
    }
    match base {
      Some(b) => if b.page_block_index == index { return Some(block) }
      None => ()
    }
    match block {
      PTable(table) =>
        if table.contains_cell_block(index) {
          match table.get_cell_block_by_index(index) {
            Some(cell) => return Some(PCell(cell))
            None => ()
          }
        }
      _ => ()
    }
  }
  None
}

///|
/// Upstream ResourcePage.java L254/L275 findFirstTable/findLastTable.
pub fn ResourcePage::find_first_table(self : ResourcePage) -> TableBlock? {
  for block in self.get_sorted_blocks() {
    match block {
      PTable(t) => return Some(t)
      _ => ()
    }
  }
  None
}

///|
pub fn ResourcePage::find_last_table(self : ResourcePage) -> TableBlock? {
  let blocks = self.get_sorted_blocks()
  let mut i = blocks.length() - 1
  while i >= 0 {
    match blocks[i] {
      PTable(t) => return Some(t)
      _ => ()
    }
    i -= 1
  }
  None
}

///|
/// Upstream ResourcePage.java L338 findFirstTableAfterText (exactly=true →
/// equality, else regex — regex branch projected to a caller-supplied
/// predicate to keep the package regex-free; README degradation table).
pub fn ResourcePage::find_first_table_after_text(
  self : ResourcePage,
  text_pattern : String,
  pred : (String, String) -> Bool,
) -> TableBlock? {
  let mut text_found = false
  for block in self.get_sorted_blocks() {
    match block {
      PLine(line) =>
        if !text_found {
          match line.content {
            None => ()
            Some(c) =>
              if pred(strip_java_ws(c), text_pattern) {
                text_found = true
              }
          }
        }
      PTable(_) =>
        if text_found {
          match block {
            PTable(t) => return Some(t)
            _ => ()
          }
        }
      _ => ()
    }
  }
  None
}

///|
/// Upstream extract/BlockFilters.java L8 filterTable (col-count bounds
/// predicate; 0 = unbounded).
pub fn filter_table(min_col : Int32, max_col : Int32) -> (TableBlock) -> Bool {
  fn(table : TableBlock) -> Bool {
    if min_col > 0 && table.get_col_count() < min_col {
      return false
    }
    if max_col > 0 && table.get_col_count() > max_col {
      return false
    }
    true
  }
}

///|
/// Upstream extract/ILineDetector.java (特殊用途线条检测接口) — trait face.
pub(open) trait ILineDetector {
  fn detect_lines(ResourcePage) -> Array[ShapeBlock]
}

///|
/// Upstream extract/ITocDetector.java (目录检测接口) — trait face; the
/// ResourceDocument/TocTable payload types are host-bound (Closed Adjudication
/// (b)), so the face is projected to the portable text-line input.
pub(open) trait ITocDetector {
  fn detect_toc(Array[String]) -> Array[TocLine]
}

///|
/// Upstream extract/parser/HorzLineDetector.java (水平分割线检测程序):
/// range/min-width/aspect config + detect L85.
pub(all) struct HorzLineDetector {
  mut range_top : Double
  mut range_bottom : Double
  mut min_width_percent : Double
  mut min_len_to_width_ratio : Double
  mut desc_order : Bool
}

///|
/// Upstream HorzLineDetector.java L22-42 defaults.
pub fn HorzLineDetector::new() -> HorzLineDetector {
  {
    range_top: 0.0,
    range_bottom: 0.25,
    min_width_percent: 0.70,
    min_len_to_width_ratio: 20.0,
    desc_order: false,
  }
}

///|
/// Upstream HorzLineDetector.java L85 detect: page shapes → separator lines
/// (independent candidates only).
pub fn HorzLineDetector::detect(
  self : HorzLineDetector,
  page : ResourcePage,
) -> Array[ShapeBlock] {
  let lines : Array[ShapeBlock] = []
  self.detect_lines_into(page, lines)
  lines
}

///|
/// Upstream HorzLineDetector.java L99 detectlines.
fn HorzLineDetector::detect_lines_into(
  self : HorzLineDetector,
  page : ResourcePage,
  lines : Array[ShapeBlock],
) -> Unit {
  // upstream clears the receiver list first
  lines.clear()
  let bounding = match page.page_view_bounding {
    Some(b) => b
    None => Rectangle::new(0.0, 0.0, 0.0, 0.0)
  }
  let vw = bounding.width
  let vh = bounding.height
  let miny = self.range_top * vh
  let maxy = self.range_bottom * vh
  let shapes_in_range : Array[ShapeBlock] = []
  let candidates : Array[(ShapeBlock, Int32)] = []
  for shape in page.shape_blocks {
    let rect = shape.base.view_bounding
    match rect {
      None => continue
      Some(rect) => if rect.is_empty() { continue }
    }
    let rect = rect.unwrap()
    // 排除有效区域之外的
    if rect.get_top() > maxy || rect.get_bottom() < miny {
      continue
    }
    let in_range_idx = shapes_in_range.length()
    shapes_in_range.push(shape)
    // 排除与表格有交集的
    if self.check_intersect_tables(shape, page.tables) {
      continue
    }
    // 排除长宽比不服的
    if rect.width < self.min_len_to_width_ratio * rect.height {
      continue
    }
    // 排除长度不够的
    if rect.width < self.min_width_percent * vw {
      continue
    }
    candidates.push((shape, in_range_idx))
  }
  self.sort_candidates(candidates)
  // 查找独立的线条
  for candidate in candidates {
    let (shape, in_range_idx) = candidate
    let intersects = self.check_intersect_shapes(
      shape, in_range_idx, shapes_in_range,
    )
    if !intersects {
      lines.push(shape)
    }
  }
}

///|
/// Upstream HorzLineDetector.java L172 checkIntersectTables.
fn HorzLineDetector::check_intersect_tables(
  self : HorzLineDetector,
  shape : ShapeBlock,
  tables : Array[TableBlock],
) -> Bool {
  ignore(self)
  let rect = shape.base.view_bounding
  match rect {
    None => return false
    Some(rect) => if rect.is_empty() { return false }
  }
  let rect = rect.unwrap()
  for table in tables {
    match table.base.view_bounding {
      None => continue
      Some(rc) => if rc.is_empty() { continue }
    }
    let rc = table.base.view_bounding.unwrap()
    if rc.intersects(rect) {
      return true
    }
  }
  false
}

///|
/// Upstream HorzLineDetector.java L197 checkIntersectShapes (identity
/// exclusion by object identity — projected to index identity).
fn HorzLineDetector::check_intersect_shapes(
  self : HorzLineDetector,
  shape : ShapeBlock,
  self_idx : Int32,
  shapes : Array[ShapeBlock],
) -> Bool {
  ignore(self)
  let rect = shape.base.view_bounding
  match rect {
    None => return false
    Some(_) => ()
  }
  let rect = rect.unwrap()
  for i in 0..<shapes.length() {
    if i == self_idx {
      // identity projection: the shape itself (upstream `shp == shape`)
      continue
    }
    let shp = shapes[i]
    if shp.base.view_bounding is None {
      continue
    }
    let rc = shp.base.view_bounding.unwrap()
    if rc.is_empty() {
      continue
    }
    if rect.intersects(rc) {
      return true
    }
  }
  false
}

///|
/// Upstream HorzLineDetector.java L224 sortCandiates (desc → maxY compare,
/// else minY compare; identity equal → 0).
fn HorzLineDetector::sort_candidates(
  self : HorzLineDetector,
  candidates : Array[(ShapeBlock, Int32)],
) -> Unit {
  // insertion sort (stable; upstream Collections.sort)
  for i in 1..<candidates.length() {
    let key = candidates[i]
    let mut j = i - 1
    while j >= 0 && self.cmp_candidate(candidates[j].0, key.0) > 0 {
      candidates[j + 1] = candidates[j]
      j -= 1
    }
    candidates[j + 1] = key
  }
}

///|
fn HorzLineDetector::cmp_candidate(
  self : HorzLineDetector,
  b1 : ShapeBlock,
  b2 : ShapeBlock,
) -> Int32 {
  let y1 = match b1.base.view_bounding {
    Some(r) => if self.desc_order { r.get_bottom() } else { r.get_top() }
    None => 0.0
  }
  let y2 = match b2.base.view_bounding {
    Some(r) => if self.desc_order { r.get_bottom() } else { r.get_top() }
    None => 0.0
  }
  y1.compare(y2)
}
