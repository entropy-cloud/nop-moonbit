// Closed-face vector tests (Phase 1 Proof): geometry primitives (clip /
// quicksort / rectangle / ruling), comparators ordering, horz-line detection
// vectors, toc-line detection vectors (physical / logical / 附件卷 / NaN 守卫),
// backfill flows (v2 outline + v1 toc), stats aggregation, error paths —
// mirroring upstream semantics line-by-line as read at pin 5b0e96ca2489a6df
// 411fd9bd87d782e1d67149e2.

///|
/// Test stub for the ReconstructHook trait face.
struct HookStub {
  unit : Unit
}

///|
fn hook_stub() -> HookStub {
  { unit: (), }
}

///|
impl ReconstructHook for HookStub with fn reconstruct(
  self,
  _total_pages : Int32,
  _front_page_texts : Map[Int32, String],
) -> Array[PdfOutlineEntry] {
  ignore(self.unit)
  let e = PdfOutlineEntry::new()
    .set_title(Some("Rebuilt Heading One"))
    .set_depth_chained(1)
    .set_page_chained(Some(1))
  [e]
}

///|
test "geom: CohenSutherland clip vectors (CohenSutherlandClipping.java L68/L21/L39)" {
  let win = Rectangle::new(0.0, 0.0, 10.0, 10.0)
  let clipper = CohenSutherlandClipping::new(win)
  // fully inside: kept as-is (clip returns true, line unchanged)
  assert_eq(clipper.clip(1.0, 1.0, 5.0, 5.0), Some((1.0, 1.0, 5.0, 5.0)))
  // crossing the left edge: x clamped to xMin, slope preserved
  match clipper.clip(-5.0, 5.0, 5.0, 5.0) {
    Some((x1, y1, x2, y2)) => {
      assert_eq(x1, 0.0)
      assert_eq(y1, 5.0)
      assert_eq(x2, 5.0)
      assert_eq(y2, 5.0)
    }
    None => fail("expected clipped")
  }
  // diagonal crossing window: stale-region swap semantics converge to the
  // in-window segment (slope = 1: left edge (0,5), then top edge (5,10))
  match clipper.clip(-5.0, 0.0, 15.0, 20.0) {
    Some((x1, y1, x2, y2)) => {
      assert_eq(x1, 0.0)
      assert_eq(y1, 5.0)
      assert_eq(x2, 5.0)
      assert_eq(y2, 10.0)
    }
    None => fail("expected clipped")
  }
  // fully outside (same region): false
  assert_eq(clipper.clip(-10.0, -10.0, -5.0, -5.0), None)
  // vertical line crossing bottom
  match clipper.clip(5.0, -5.0, 5.0, 5.0) {
    Some((x1, y1, x2, y2)) => {
      assert_eq(x1, 5.0)
      assert_eq(y1, 0.0)
      assert_eq(x2, 5.0)
      assert_eq(y2, 5.0)
    }
    None => fail("expected clipped")
  }
}

///|
test "geom: QuickSort mirrors PDFBox iterative partition (QuickSort.java L41/L48/L59/L79)" {
  // natural order via comparator
  let a = [5, 3, 9, 1, 3, 7, 0, 5]
  quicksort(a, fn(x, y) { x.compare(y) })
  assert_eq(a, [0, 1, 3, 3, 5, 5, 7, 9])
  // comparator sort (descending) with duplicates
  let b = ["bb", "aa", "cc", "aa"]
  quicksort(b, fn(x, y) { y.compare(x) })
  assert_eq(b, ["cc", "bb", "aa", "aa"])
  // single element / empty / two elements (stack-driven boundaries)
  let c = [42]
  quicksort(c, fn(x, y) { x.compare(y) })
  assert_eq(c, [42])
  let d : Array[Int32] = []
  quicksort(d, fn(x, y) { x.compare(y) })
  assert_eq(d, [])
  let e = [2, 1]
  quicksort(e, fn(x, y) { x.compare(y) })
  assert_eq(e, [1, 2])
}

///|
test "geom: Rectangle overlaps/ratios/ill-defined order (Rectangle.java L19/L32/L57/L73/L94/L163)" {
  let r1 = Rectangle::new(0.0, 0.0, 10.0, 10.0)
  let r2 = Rectangle::new(5.0, 2.0, 10.0, 10.0)
  assert_eq(r1.get_area(), 100.0)
  assert_eq(r1.vertical_overlap(r2), 5.0)
  assert_eq(r1.vertical_overlap_ratio(r2), 0.5)
  assert_eq(r1.horizontal_overlap(r2), 8.0)
  assert_true(r1.vertically_overlaps(r2))
  assert_true(r1.horizontally_overlaps(r2))
  // no overlap
  let r3 = Rectangle::new(0.0, 20.0, 5.0, 5.0)
  assert_eq(r1.horizontal_overlap(r3), 0.0)
  assert_false(r1.horizontally_overlaps(r3))
  // overlap ratio = inter/union = 25/(100+100-25)
  assert_eq(r1.overlap_ratio(r2), 40.0 / 160.0)
  // ill-defined order: vertical overlap ratio 0.5 > 0.4 → x compare;
  // otherwise bottom compare
  let a = Rectangle::new(0.0, 0.0, 10.0, 10.0)
  let b = Rectangle::new(2.0, 5.0, 10.0, 10.0)
  assert_true(Rectangle::ill_defined_compare(a, b) < 0)
  let c = Rectangle::new(20.0, 5.0, 10.0, 10.0)
  // vertical overlap = 0 → bottom compare (10 vs 30)
  assert_true(Rectangle::ill_defined_compare(a, c) < 0)
  // bounding box of two rects
  let bb = Rectangle::bounding_box_of([a, c])
  assert_eq(bb.get_top(), 0.0)
  assert_eq(bb.get_left(), 0.0)
  assert_eq(bb.get_right(), 15.0)
  assert_eq(bb.get_bottom(), 30.0)
  // merge = union projection
  assert_eq(a.merge(c), bb)
}

///|
test "geom: Ruling normalize/orientation/expand/nearlyIntersects/intersect (Ruling.java L26/L34/L45/L191/L157/L179)" {
  // normalize: 1-degree near-horizontal snap
  let h = Ruling::new(0.0, 10.0, 100.0, 10.5)
  assert_eq(h.get_bottom(), h.get_top())
  // near-vertical snap
  let v = Ruling::new(10.0, 0.0, 10.4, 100.0)
  assert_eq(v.get_right(), v.get_left())
  // true orientations
  assert_true(Ruling::new(10.0, 0.0, 10.0, 100.0).vertical())
  assert_true(Ruling::new(0.0, 10.0, 100.0, 10.0).horizontal())
  assert_true(Ruling::new(0.0, 0.0, 100.0, 100.0).oblique())
  // length
  assert_eq(Ruling::new(0.0, 0.0, 3.0, 4.0).length(), 5.0)
  // perpendicular: vertical vs horizontal
  let rv = Ruling::new(5.0, 0.0, 5.0, 10.0)
  let rh = Ruling::new(0.0, 5.0, 10.0, 5.0)
  assert_true(rv.perpendicular_to(rh))
  // nearlyIntersects: touching segments intersect directly
  assert_true(rv.nearly_intersects(rh))
  // colinear-parallel gap of 2 (within total expand of 2)
  let v1 = Ruling::new(0.0, 0.0, 0.0, 98.0)
  let v2 = Ruling::new(0.0, 100.0, 0.0, 200.0)
  assert_true(v1.nearly_intersects(v2))
  // gap of 3 (expansion 1+1=2) does not reach
  let v3 = Ruling::new(0.0, 103.0, 0.0, 200.0)
  assert_false(v1.nearly_intersects(v3))
  // intersect(clip) via CohenSutherland: crossing ruling clipped to window
  let win = Rectangle::new(0.0, 0.0, 10.0, 10.0)
  let clipped = Ruling::new(-5.0, 5.0, 15.0, 5.0).intersect(win)
  assert_eq(clipped.get_left(), 0.0)
  assert_eq(clipped.get_right(), 10.0)
  // fully-outside ruling returned unchanged
  let outside = Ruling::new(-20.0, 5.0, -10.0, 5.0).intersect(win)
  assert_eq(outside.get_left(), -20.0)
  // cropRulingsToArea keeps only intersecting rulings (clipped)
  let crops = crop_rulings_to_area(
    [Ruling::new(-5.0, 5.0, 15.0, 5.0), Ruling::new(-20.0, 5.0, -10.0, 5.0)],
    win,
  )
  assert_eq(crops.length(), 1)
  assert_eq(crops[0].get_left(), 0.0)
  // expand semantics (oblique → Err)
  assert_eq(rv.expand(2.0), Ok(Ruling::new(5.0, -2.0, 5.0, 12.0)))
  assert_true(Ruling::new(0.0, 0.0, 100.0, 100.0).expand(1.0) is Err(_))
}

///|
test "geom: PageDims + Pair carriers (PageDims.java L16 / Pair.java)" {
  let dims = PageDims::of(1.0, 2.0, 612.0, 792.0)
  assert_eq(dims.get_top(), 1.0)
  assert_eq(dims.get_left(), 2.0)
  assert_eq(dims.get_width(), 612.0)
  assert_eq(dims.get_height(), 792.0)
  let p = Pair::of("a", 3)
  assert_eq(p.left, "a")
  assert_eq(p.right, 3)
  // feq/within epsilon helpers (Utils.java L30/L45)
  assert_true(feq(1.0, 1.009))
  assert_false(feq(1.0, 1.02))
  assert_true(within(10.0, 10.5, 1.0))
  assert_false(within(10.0, 11.5, 1.0))
}

///|
test "cmp: TLBased comparator (TLBasedTextBlockComparator.java L15)" {
  let b1 = TextBlock::new()
  b1.base.view_bounding = Some(Rectangle::new(10.0, 0.0, 5.0, 5.0))
  let b2 = TextBlock::new()
  b2.base.view_bounding = Some(Rectangle::new(10.0, 5.0, 5.0, 5.0))
  let b3 = TextBlock::new()
  b3.base.view_bounding = Some(Rectangle::new(20.0, 0.0, 5.0, 5.0))
  assert_true(tl_based_compare(b1, b2) < 0) // same top, left ordering
  assert_true(tl_based_compare(b3, b1) > 0) // top ordering
  assert_eq(tl_based_compare(b1, b1), 0)
}

///|
test "cmp: YDiffBased comparator tolerance (YDiffBasedTextBlockComparator.java L22)" {
  let b1 = TextBlock::new()
  b1.base.view_bounding = Some(Rectangle::new(10.0, 0.0, 5.0, 5.0))
  let b2 = TextBlock::new()
  b2.base.view_bounding = Some(Rectangle::new(10.5, 5.0, 5.0, 5.0))
  // dy=0.5 within maxYDiff=1 → left compare: b1 < b2
  assert_true(YDiffBasedTextBlockComparator::new().compare(b1, b2) < 0)
  // dy=2 > 1 → y compare
  let b3 = TextBlock::new()
  b3.base.view_bounding = Some(Rectangle::new(12.0, 0.0, 5.0, 5.0))
  assert_true(YDiffBasedTextBlockComparator::new().compare(b1, b3) < 0)
  // custom tolerance: dy=0.5 > max=0.3 → y compare
  assert_true(YDiffBasedTextBlockComparator::of_diff(0.3).compare(b1, b2) < 0)
}

///|
test "cmp: LineBased comparator midline semantics (LineBasedTextBlockComparator.java L43)" {
  let b1 = TextBlock::new()
  b1.base.view_bounding = Some(Rectangle::new(0.0, 0.0, 10.0, 10.0))
  let b2 = TextBlock::new()
  b2.base.view_bounding = Some(Rectangle::new(20.0, 5.0, 10.0, 10.0))
  // b1 mid (5) <= b2 top (20) → -1
  assert_true(line_based_compare(b1, b2) < 0)
  assert_true(line_based_compare(b2, b1) > 0)
  // same band (overlapping midlines) → left compare
  let b3 = TextBlock::new()
  b3.base.view_bounding = Some(Rectangle::new(4.0, 3.0, 10.0, 10.0))
  assert_true(line_based_compare(b1, b3) < 0) // 0+10/2=5 > 4 → same band; left 0<3
}

///|
test "cmp: VOverlap comparator ratio split (VOverlapBasedBlockComparator.java L30)" {
  let b1 = TextBlock::new()
  b1.base.view_bounding = Some(Rectangle::new(0.0, 0.0, 10.0, 10.0))
  // fully disjoint y → direct order
  let below = TextBlock::new()
  below.base.view_bounding = Some(Rectangle::new(30.0, 5.0, 10.0, 10.0))
  assert_true(VOverlapBasedBlockComparator::new().compare(b1, below) < 0)
  // small vertical overlap (2/10 < 0.2 both) → minY compare
  let slight = TextBlock::new()
  slight.base.view_bounding = Some(Rectangle::new(9.0, -3.0, 10.0, 10.0))
  assert_true(VOverlapBasedBlockComparator::new().compare(b1, slight) < 0)
  // strong vertical overlap → x compare (b2 left 5 > b1 left 0)
  let b2 = TextBlock::new()
  b2.base.view_bounding = Some(Rectangle::new(2.0, 5.0, 10.0, 10.0))
  assert_true(VOverlapBasedBlockComparator::new().compare(b1, b2) < 0)
  // custom min ratio: overlap 2/10=0.2 not < 0.1 → x compare branch
  assert_true(
    VOverlapBasedBlockComparator::of_ratio(0.1).compare(b1, slight) > 0,
  )
}

///|
test "blocks: ResourcePage simplify (ResourcePage.java L51) + HorzLineDetector vectors (L85)" {
  let page = ResourcePage::new()
  page.page_no = 1
  page.page_view_bounding = Some(Rectangle::new(0.0, 0.0, 612.0, 792.0))
  // separator candidate: top band, wide, thin
  let sep = ShapeBlock::new()
  sep.base.view_bounding = Some(Rectangle::new(45.0, 30.0, 560.0, 2.0))
  // small square in range (aspect + width fail)
  let sq = ShapeBlock::new()
  sq.base.view_bounding = Some(Rectangle::new(40.0, 40.0, 50.0, 40.0))
  // out-of-range band (below 25% of page height)
  let low = ShapeBlock::new()
  low.base.view_bounding = Some(Rectangle::new(300.0, 50.0, 560.0, 2.0))
  page.shape_blocks = [sep, sq, low]
  // table overlapping the separator → excluded from candidates
  let table = TableBlock::new()
  table.base.view_bounding = Some(Rectangle::new(40.0, 20.0, 100.0, 30.0))
  // table2 far away → does not exclude anything
  let table2 = TableBlock::new()
  table2.base.view_bounding = Some(Rectangle::new(500.0, 700.0, 50.0, 20.0))
  page.tables = [table, table2]
  // image without reference + phrase/char blocks for simplify
  let img_keep = ImageBlock::new()
  img_keep.reference = Some({ name: "img1", })
  let img_drop = ImageBlock::new()
  page.image_blocks = [img_keep, img_drop]
  page.phrase_blocks = [TextBlock::new()]
  page.char_blocks = [TextBlock::new(), TextBlock::new()]
  let t1 = TableBlock::new()
  t1.ypoints = Some([1.0, 2.0, 3.0])
  page.tables.push(t1)
  page.simplify()
  // phrase/char emptied, unreferenced image dropped, table ypoints cleared,
  // shapeBlocks kept
  assert_eq(page.phrase_blocks.length(), 0)
  assert_eq(page.char_blocks.length(), 0)
  assert_eq(page.image_blocks.length(), 1)
  assert_eq(page.image_blocks[0].reference.unwrap().name, "img1")
  assert_true(t1.ypoints is None)
  assert_eq(page.shape_blocks.length(), 3)
  // detector: sep now intersects table → excluded; nothing else qualifies
  // (sq fails aspect/width, low out of range)
  let det = HorzLineDetector::new()
  assert_eq(det.detect(page).length(), 0)
  // fresh page without the table: sep qualifies as an independent line
  let page2 = ResourcePage::new()
  page2.page_view_bounding = Some(Rectangle::new(0.0, 0.0, 612.0, 792.0))
  let sep2 = ShapeBlock::new()
  sep2.base.view_bounding = Some(Rectangle::new(30.0, 50.0, 560.0, 2.0))
  let sep2b = ShapeBlock::new()
  sep2b.base.view_bounding = Some(Rectangle::new(26.0, 50.0, 560.0, 2.0))
  page2.shape_blocks = [sep2, sep2b, sq, low]
  page2.tables = [table2]
  let lines = det.detect(page2)
  // both wide rules qualify; sorted by minY ascending; each intersects the
  // other → neither is independent? no: sep2 (y30) and sep2b (y26) overlap in
  // x-range but not y-rect... rects (50,30,560x2) vs (50,26,560x2) intersect
  // only if strict overlap — 26..28 vs 30..32 → no intersect → both kept
  assert_eq(lines.length(), 2)
  assert_eq(lines[0].base.view_bounding.unwrap().get_top(), 26.0)
  assert_eq(lines[1].base.view_bounding.unwrap().get_top(), 30.0)
  // desc_order switches the comparator key to maxY (still ascending — the
  // upstream desc comparator is the same ascending form keyed on maxY)
  let det_desc = HorzLineDetector::new()
  det_desc.desc_order = true
  let lines_desc = det_desc.detect(page2)
  assert_eq(lines_desc.length(), 2)
  assert_eq(lines_desc[0].base.view_bounding.unwrap().get_top(), 26.0)
  assert_eq(lines_desc[1].base.view_bounding.unwrap().get_top(), 30.0)
  // filter_table predicate (BlockFilters.java L8)
  let t3 = TableBlock::new()
  assert_true(filter_table(0, 0)(t3)) // unbounded
  assert_false(filter_table(1, 0)(t3)) // empty table has 0 columns
  let t4 = TableBlock::new()
  t4.add_cell(0, 0, TableCellBlock::new(0, 0, 1, 1))
  t4.add_cell(0, 1, TableCellBlock::new(0, 1, 1, 1))
  assert_true(filter_table(2, 2)(t4))
  assert_false(filter_table(0, 1)(t4))
}

///|
test "blocks: block index reset + find (ResourcePage.java L186/L234, TableBlock.java L148/L168)" {
  let page = ResourcePage::new()
  page.page_no = 2
  let line = TextlineBlock::new()
  line.content = Some("hello")
  line.base.view_bounding = Some(Rectangle::new(0.0, 10.0, 100.0, 10.0))
  page.textlines = [line]
  let table = TableBlock::new()
  table.base.view_bounding = Some(Rectangle::new(0.0, 30.0, 100.0, 40.0))
  let c1 = TableCellBlock::new(0, 0, 1, 1)
  let c2 = TableCellBlock::new(0, 1, 1, 1)
  table.add_cell(0, 0, c1)
  table.add_cell(0, 1, c2)
  page.tables = [table]
  let img = ImageBlock::new()
  img.reference = Some({ name: "i", })
  img.base.view_bounding = Some(Rectangle::new(0.0, 80.0, 10.0, 10.0))
  page.image_blocks = [img]
  page.reset_all_block_index()
  // y order: line(10) < table(30) < img(80); table gets 2, cells 3..4
  assert_eq(line.base.page_block_index, 1)
  assert_eq(line.base.page_no, 2)
  assert_eq(table.base.page_block_index, 2)
  assert_eq(c1.base.page_block_index, 3)
  assert_eq(c2.base.page_block_index, 4)
  assert_eq(img.base.page_block_index, 5)
  assert_true(table.contains_cell_block(3))
  assert_false(table.contains_cell_block(1))
  // find by index across blocks and cells
  match page.find_block_by_index(1) {
    Some(PLine(b)) => assert_eq(b.base.page_block_index, 1)
    _ => fail("expected line")
  }
  match page.find_block_by_index(4) {
    Some(PCell(cell)) => assert_eq(cell.base.page_block_index, 4)
    _ => fail("expected cell")
  }
  assert_true(page.find_block_by_index(99) is None)
  // first/last table
  match page.find_first_table() {
    Some(t) => assert_eq(t.base.page_block_index, 2)
    None => fail("expected table")
  }
  match page.find_last_table() {
    Some(t) => assert_eq(t.base.page_block_index, 2)
    None => fail("expected table")
  }
  // normalized input face (TextlineBlock.java L36/L40; MutableString → trim)
  assert_false(line.is_empty())
  let blank = TextlineBlock::new()
  blank.content = Some("   ")
  assert_true(blank.is_empty())
  assert_eq(blank.get_normalized_input(), Some(""))
  let ws = TextlineBlock::new()
  ws.content = Some("  padded text  ")
  assert_eq(ws.get_normalized_input(), Some("padded text"))
}

///|
test "toc: TocLineDetector vectors (TocLineDetector.java L39/L62 — physical/logical/附件卷/NaN 守卫)" {
  // physical page
  let t1 = toc_detect("引言部分 ........ 12")
  assert_true(t1 is Some(_))
  let t1 = t1.unwrap()
  assert_eq(t1.get_title(), "引言部分")
  assert_eq(t1.get_page_label(), "12")
  assert_eq(t1.get_page_no(), Some(12))
  // lazy group1 with in-title space and dot separators
  let t2 = toc_detect("A.1 Overview of the system design . . . . 132")
  assert_true(t2 is Some(_))
  let t2 = t2.unwrap()
  assert_eq(t2.get_title(), "A.1 Overview of the system design")
  assert_eq(t2.get_page_no(), Some(132))
  // logical page form 3-1 → page unknown
  let t3 = toc_detect("安装指南 ............ 3-1")
  assert_true(t3 is Some(_))
  let t3 = t3.unwrap()
  assert_eq(t3.get_page_label(), "3-1")
  assert_eq(t3.get_page_no(), None)
  // 中文汇编卷 附件一-1
  let t4 = toc_detect("附录表格清单 ........ 附件一-1")
  assert_true(t4 is Some(_))
  let t4 = t4.unwrap()
  assert_eq(t4.get_page_label(), "附件一-1")
  assert_eq(t4.get_page_no(), None)
  // NaN 守卫: letter-prefixed pseudo page (header "V17" style) dropped
  assert_true(toc_detect("Preface .......... V17") is None)
  // letter suffix pseudo page dropped
  assert_true(toc_detect("Preface .......... 17a") is None)
  // cleanTitle < 3 → dropped
  assert_true(toc_detect("ab .......... 12") is None)
  // separator run < 2 → no match
  assert_true(toc_detect("abc 12") is None)
  // page number > 4 digits → no match (\d{1,4})
  assert_true(toc_detect("title ........ 12345") is None)
  // trailing \r tolerated; trailing whitespace stripped
  let t5 = toc_detect("总结陈词 .... 30  \r")
  assert_true(t5 is Some(_))
  assert_eq(t5.unwrap().get_page_no(), Some(30))
  // cleanTitle: trailing dots/中点/省略号 stripped, whitespace collapsed
  assert_eq(clean_title("Intro . · …  "), "Intro")
  assert_eq(clean_title("a  b\t c"), "a b c")
  // isTocEntry mirrors detect-without-extraction
  assert_true(is_toc_entry("引言 ........ 12"))
  assert_false(is_toc_entry("plain line"))
  // detectAll keeps order, drops non-entries
  let all = toc_detect_all([
    "引言部分 ........ 12", "not an entry", "总结陈词 .......... 30",
  ])
  assert_eq(all.length(), 2)
  assert_eq(all[0].get_title(), "引言部分")
  assert_eq(all[1].get_title(), "总结陈词")
  // rawTitleOf mirror (TocBackfiller.java L356)
  assert_eq(raw_title_of("  Indented title ......... 5"), "  Indented title")
  assert_eq(raw_title_of("no match"), "no match")
}

///|
test "toc: TocKeys face (TocKeys.java L14-L71)" {
  // anchor find
  assert_eq(find_anchor_page("<a id=\"pdf-page-17\"></a>"), Some(17))
  assert_eq(find_anchor_page("text <a id=\"pdf-page-3\"></a> tail"), Some(3))
  assert_true(find_anchor_page("no anchor") is None)
  assert_true(find_anchor_page("<a id=\"pdf-page-x\"></a>") is None)
  // titleLevel 两档
  assert_eq(title_level("Chapter 1 Introduction"), 1)
  assert_eq(title_level("APPENDIX 2 details"), 1)
  assert_eq(title_level("Part 3 Systems"), 1)
  assert_eq(title_level("1.1 Overview"), 2)
  assert_eq(title_level("Notes"), 2)
  // body H1 full-line form
  assert_true(is_body_h1("Chapter 1"))
  assert_true(is_body_h1("Appendix a"))
  assert_true(is_body_h1("PART 2"))
  assert_true(is_body_h1("Chapter 1\r"))
  assert_false(is_body_h1("Chapter 1 Introduction"))
  assert_false(is_body_h1("chapter"))
  // source heading like
  assert_true(is_source_heading_like("# Title"))
  assert_true(is_source_heading_like("###### Deep"))
  assert_false(is_source_heading_like("#nospace"))
  assert_false(is_source_heading_like("plain"))
  // keyify: lowercase + keep [a-z0-9CJK] (NFKC fold = degradation)
  assert_eq(keyify("Hello, World! 123"), "helloworld123")
  assert_eq(keyify("第1章 引言"), "第1章引言")
  // keyMatch double-sided prefix, min length 4
  assert_true(key_match("引言与概述正文", keyify("引言与概述")))
  assert_true(key_match("Introduction to systems", keyify("Introduction")))
  assert_false(key_match("abc", keyify("abcdef")))
  assert_false(key_match("完", keyify("完全不同")))
  // findLine index or -1
  assert_eq(
    find_line(
      ["preface", "引言与概述正文", "other"],
      keyify("引言与概述"),
    ),
    1,
  )
  assert_eq(find_line(["nothing"], keyify("zzzz")), -1)
  assert_eq(find_line(["a", "b"], keyify("b")), 1)
}

///|
test "backfill: OutlineBackfiller (OutlineBackfiller.java L40) — no-anchor pass-through + replace + insert + stats" {
  // no anchors → md unchanged, empty stats except outlineEntries
  let r0 = outline_backfill("# Doc\nplain text\n", [
    PdfOutlineEntry::new()
    .set_title(Some("Some long title here"))
    .set_depth_chained(1)
    .set_page_chained(Some(1)),
  ])
  assert_eq(r0.get_md(), "# Doc\nplain text\n")
  assert_eq(r0.get_stats().get_outline_entries(), 1)
  assert_eq(r0.get_stats().get_replaced(), 0)
  // anchored page 1: exact-key line upgraded in place; new heading inserted
  // after the anchor of page 2 (no in-page hit)
  let md = "intro\n<a id=\"pdf-page-1\"></a>\nChapter 1 Introduction\nbody\n<a id=\"pdf-page-2\"></a>\ncontent\n"
  let e1 = PdfOutlineEntry::new()
    .set_title(Some("Chapter 1 Introduction"))
    .set_depth_chained(1)
    .set_page_chained(Some(1))
  let e2 = PdfOutlineEntry::new()
    .set_title(Some("Second Chapter Heading"))
    .set_depth_chained(2)
    .set_page_chained(Some(2))
  let r = outline_backfill(md, [e1, e2])
  let out_lines = split_lines(r.get_md())
  // line 2 ("Chapter 1 Introduction") replaced by "# Chapter 1 Introduction"
  assert_eq(out_lines[2], "# Chapter 1 Introduction")
  assert_eq(r.get_stats().get_replaced(), 1)
  // e2 inserted at page-2 anchor + 1 with level clamp 2
  assert_eq(out_lines[5], "## Second Chapter Heading")
  assert_eq(r.get_stats().get_inserted(), 1)
  assert_eq(r.get_stats().get_unmatched(), 0)
  assert_eq(r.get_stats().get_skipped_no_anchor(), 0)
  // short title → unmatched; unknown page → skippedNoAnchor; depth clamped 1..6
  let r2 = outline_backfill(md, [
    PdfOutlineEntry::new()
    .set_title(Some("ab"))
    .set_depth_chained(1)
    .set_page_chained(Some(1)),
    PdfOutlineEntry::new()
    .set_title(Some("Valid Title Here"))
    .set_depth_chained(9)
    .set_page_chained(Some(99)),
    PdfOutlineEntry::new()
    .set_title(Some("No Page Given Here"))
    .set_depth_chained(1)
    .set_page_chained(None),
  ])
  assert_eq(r2.get_stats().get_unmatched(), 1)
  assert_eq(r2.get_stats().get_skipped_no_anchor(), 2)
  // window: prev-page anchor +1 used when previous page is anchored — heading
  // found at the bottom of page 1 block is upgraded for a page-2 entry
  let md3 = "<a id=\"pdf-page-1\"></a>\nfiller\nChapter 2 Next\n<a id=\"pdf-page-2\"></a>\nbody2\n"
  let e3 = PdfOutlineEntry::new()
    .set_title(Some("Chapter 2 Next"))
    .set_depth_chained(1)
    .set_page_chained(Some(2))
  let r3 = outline_backfill(md3, [e3])
  let out3 = split_lines(r3.get_md())
  assert_eq(out3[2], "# Chapter 2 Next")
  assert_eq(r3.get_stats().get_replaced(), 1)
  assert_eq(r3.get_stats().get_inserted(), 0)
}

///|
test "backfill: RoutingDecision + ReconstructHook + BackfillOptions faces (toc/*.java pure models)" {
  let d = RoutingDecision::new(
    "outline",
    [PdfOutlineEntry::new().set_title(Some("T one"))],
    [],
    ["fix1"],
    ["warn1"],
  )
  assert_eq(d.get_source(), "outline")
  assert_eq(d.get_corrections(), ["fix1"])
  assert_eq(d.get_crosscheck_warnings(), ["warn1"])
  let d2 = RoutingDecision::copy_of(d, "toc-regex", [], ["fix2"])
  assert_eq(d2.get_source(), "toc-regex")
  assert_eq(d2.get_corrections(), ["fix1", "fix2"])
  assert_eq(d2.get_crosscheck_warnings(), ["warn1"])
  // tocLines carried over
  let d3 = RoutingDecision::new(
    "toc-regex",
    [],
    [TocLine::new("Tt", "5", Some(5))],
    [],
    [],
  )
  let d4 = RoutingDecision::copy_of(d3, "ai-reconstruct", [], [])
  assert_eq(d4.get_toc_lines().length(), 1)
  // ReconstructHook trait face: injected hook, deterministic validation is the
  // router's job (host); here the stub hook returns entries verbatim
  let got = run_reconstruct(
    hook_stub(),
    10,
    Map::from_array([(1, "page one text"), (2, "page two text")]),
  )
  assert_eq(got.length(), 1)
  assert_eq(got[0].get_title(), Some("Rebuilt Heading One"))
  // BackfillOptions fluent face
  let opts = BackfillOptions::new()
    .set_toc_depth(2)
    .set_force_scan(true)
    .set_outline(Some([PdfOutlineEntry::new()]))
  assert_eq(opts.toc_depth, 2)
  assert_true(opts.force_scan)
  assert_eq(opts.outline.unwrap().length(), 1)
}

///|
test "backfill: TocBackfiller (TocBackfiller.java L55) — detection band + page-top insert + BODY_H1 + guards" {
  // no anchors → unchanged
  let r0 = toc_backfill("plain md\n", None)
  assert_eq(r0.get_md(), "plain md\n")
  assert_eq(r0.get_stats().get_toc_entries(), 0)
  // toc page (>=3 entries) within first 20%; entries point past the toc;
  // page bodies have the title lines verbatim
  let toc_page1 = "toc\nChapter 1 Alpha .......... 2\nChapter 2 Beta .......... 3\nChapter 3 Gamma .......... 4\nfigure 1 x .......... 2\nsample_file_name.dat .......... 3\nV17 .......... 9\n"
  let md = "<a id=\"pdf-page-1\"></a>\n" +
    toc_page1 +
    "<a id=\"pdf-page-2\"></a>\nChapter 1 Alpha\nalpha body\n<a id=\"pdf-page-3\"></a>\nChapter 2 Beta\nbeta body\n<a id=\"pdf-page-4\"></a>\nChapter 3 Gamma\ngamma body\nChapter 1\n"
  let r = toc_backfill(md, None)
  let stats = r.get_stats()
  // 6 regex hits: Alpha/Beta/Gamma valid + figure(index skip) +
  // sample(example skip) + V17(kept — here V17 is the TITLE, ref=9)
  assert_eq(stats.get_toc_entries(), 4)
  assert_eq(stats.get_index_skipped(), 1)
  assert_eq(stats.get_example_skipped(), 1)
  assert_eq(stats.get_toc_pages(), [1])
  // each entry matched its page-body line in place (exact route)
  let out = split_lines(r.get_md())
  assert_eq(out[9], "# Chapter 1 Alpha")
  assert_eq(out[13], "# Chapter 2 Beta")
  assert_eq(out[17], "# Chapter 3 Gamma")
  assert_eq(stats.get_inserted(), 3)
  assert_eq(stats.get_by_exact(), 3)
  assert_eq(stats.get_by_page_top(), 0)
  // the V17-titled entry keyifies to length 3 < 4 → unmatched
  assert_eq(stats.get_unmatched(), 1)
  // BODY_H1 pass upgrades the trailing "Chapter 1" body line
  assert_eq(stats.get_body_h1(), 1)
  assert_eq(out[out.length() - 2], "# Chapter 1")
  // tocDepth filter: indented sub-entries (lazy group1 keeps leading spaces →
  // indent 4 > baseIndent+1 → depth 2) dropped at tocDepth=1; top-level
  // numbered entries keep numDepth via the trailing-space form "1 One "
  let toc2 = "toc\n1 One .......... 2\n    1.1 Deep .......... 2\n    1.2 Deep2 .......... 2\n2 Two .......... 3\n"
  let md2 = "<a id=\"pdf-page-1\"></a>\n" +
    toc2 +
    "<a id=\"pdf-page-2\"></a>\n1 One\nx\n<a id=\"pdf-page-3\"></a>\n2 Two\ny\n"
  let r2 = toc_backfill(md2, Some(BackfillOptions::new().set_toc_depth(1)))
  assert_eq(r2.get_stats().get_toc_entries(), 4)
  assert_eq(r2.get_stats().get_depth_filtered(), 2)
  // fewer than 3 toc hits → page is not a toc page → give up before
  // extraction (upstream isTocPage(≥3) gate)
  let toc3 = "toc\nOnly One Entry .......... 2\nSecond Entry .......... 3\n"
  let md3 = "<a id=\"pdf-page-1\"></a>\n" +
    toc3 +
    "<a id=\"pdf-page-2\"></a>\nbody\n"
  let r3 = toc_backfill(md3, None)
  assert_eq(r3.get_md(), md3)
  assert_eq(r3.get_stats().get_toc_entries(), 0)
  assert_eq(r3.get_stats().get_inserted(), 0)
  // scan route: logical pages force monotonic scan; miss → honest unmatched
  let toc4 = "toc\nChapter Ten X .......... 10-1\nChapter Ten Y .......... 10-2\nChapter Ten Z .......... 10-3\n"
  let md4 = "<a id=\"pdf-page-1\"></a>\n" +
    toc4 +
    "<a id=\"pdf-page-2\"></a>\nbody text\nChapter Ten Y here\nmore\n"
  let r4 = toc_backfill(md4, None)
  // Y hits via key-prefix fallback (extra 4 ≤ 12); X and Z miss honestly
  assert_eq(r4.get_stats().get_unmatched(), 2)
  assert_eq(r4.get_stats().get_by_scan(), 1)
}

///|
test "census: DocumentStats aggregation + ImageCensusEntry (DocumentStats.java L15-21 / ImageCensusEntry.java)" {
  let stats = DocumentStats::new()
  assert_eq(stats.get_pages(), 0)
  stats.set_pages(3)
  stats.set_chars(1200)
  stats.set_fffd_count(2)
  stats.set_heading_count(7)
  stats.set_table_rows(12)
  stats.set_table_cols(4)
  stats.set_image_count(5)
  assert_eq(stats.get_pages(), 3)
  assert_eq(stats.get_chars(), 1200)
  assert_eq(stats.get_fffd_count(), 2)
  assert_eq(stats.get_heading_count(), 7)
  assert_eq(stats.get_table_rows(), 12)
  assert_eq(stats.get_table_cols(), 4)
  assert_eq(stats.get_image_count(), 5)
  // per-page accumulate arithmetic face (portable aggregation carrier)
  stats.accumulate(
    chars=100,
    fffd_count=1,
    heading_count=2,
    table_rows=3,
    table_cols=4,
    image_count=1,
    pages=1,
  )
  stats.accumulate(chars=50, pages=1)
  assert_eq(stats.get_chars(), 1350)
  assert_eq(stats.get_fffd_count(), 3)
  assert_eq(stats.get_heading_count(), 9)
  assert_eq(stats.get_table_rows(), 15)
  assert_eq(stats.get_table_cols(), 8)
  assert_eq(stats.get_image_count(), 6)
  assert_eq(stats.get_pages(), 5)
  // ImageCensusEntry constructor arg order verbatim (seq/file/page/w/h/sizeKb/
  // areaPx/keep/repeated)
  let e = ImageCensusEntry::new(
    1, "p1-img0.png", 1, 640, 480, 120L, 307200, true, false,
  )
  assert_eq(e.get_seq(), 1)
  assert_eq(e.get_file(), "p1-img0.png")
  assert_eq(e.get_page(), 1)
  assert_eq(e.get_width(), 640)
  assert_eq(e.get_height(), 480)
  assert_eq(e.get_size_kb(), 120L)
  assert_eq(e.get_area_px(), 307200)
  assert_true(e.is_keep())
  assert_false(e.is_repeated())
}

///|
test "outline: PdfOutline/Entry/Stats carriers (outline/*.java)" {
  let stats = PdfOutlineStats::new()
    .set_entries(2)
    .set_max_depth(3)
    .set_unresolved_pages(1)
  assert_eq(stats.get_entries(), 2)
  assert_eq(stats.get_max_depth(), 3)
  assert_eq(stats.get_unresolved_pages(), 1)
  let e = PdfOutlineEntry::new()
  assert_eq(e.get_title(), None)
  assert_eq(e.get_page(), None)
  assert_eq(e.get_page_end(), None)
  let e2 = e
    .set_title(Some("Intro"))
    .set_depth_chained(1)
    .set_page_chained(Some(4))
    .set_page_end_chained(Some(9))
  let e = e2
  assert_eq(e2.get_title(), Some("Intro"))
  assert_eq(e2.get_depth(), 1)
  assert_eq(e2.get_page(), Some(4))
  assert_eq(e2.get_page_end(), Some(9))
  // PdfOutline carries entries + stats verbatim
  let outline = PdfOutline::new([e], stats)
  assert_eq(outline.get_entries().length(), 1)
  assert_eq(outline.get_stats().get_max_depth(), 3)
}

///|
test "errors: PdfErrors code face + typed PdfFail (core/PdfErrors.java L10)" {
  // ARG_* names verbatim
  assert_eq(ARG_PAGE, "page")
  assert_eq(ARG_PAGE_COUNT, "pageCount")
  assert_eq(ARG_MAX_PAGES, "maxPages")
  assert_eq(ARG_TEXT_SAMPLE, "textSample")
  assert_eq(ARG_FAILED_CHAR, "failedChar")
  assert_eq(ARG_FFFD_COUNT, "fffdCount")
  // define(...) first args verbatim
  assert_eq(ERR_PDF_PAGE_OUT_OF_RANGE, "nop.err.pdf.page-out-of-range")
  assert_eq(ERR_PDF_CJK_REQUIRES_FONT, "nop.err.pdf.cjk-requires-font")
  assert_eq(ERR_PDF_TEXT_NOT_ENCODABLE, "nop.err.pdf.text-not-encodable")
  assert_eq(ERR_PDF_IMAGE_INVALID, "nop.err.pdf.image-invalid")
  assert_eq(ERR_PDF_SCANNED_PAGE, "nop.err.pdf.scanned-page")
  assert_eq(ERR_PDF_GARBLED_TEXT, "nop.err.pdf.garbled-text")
  assert_eq(ERR_PDF_PAGE_EXTRACT_IO, "nop.err.pdf.page-extract-io")
  assert_eq(ERR_PDF_PAGE_COUNT_EXCEEDED, "nop.err.pdf.page-count-exceeded")
  // typed carrier code() mapping, all 8 codes
  assert_eq(FailPageOutOfRange(99, 10).code(), "nop.err.pdf.page-out-of-range")
  assert_eq(
    FailCjkRequiresFont("中", "样").code(),
    "nop.err.pdf.cjk-requires-font",
  )
  assert_eq(
    FailTextNotEncodable("é", "sam").code(),
    "nop.err.pdf.text-not-encodable",
  )
  assert_eq(FailImageInvalid.code(), "nop.err.pdf.image-invalid")
  assert_eq(FailScannedPage(3).code(), "nop.err.pdf.scanned-page")
  assert_eq(FailGarbledText(3, 42).code(), "nop.err.pdf.garbled-text")
  assert_eq(FailPageExtractIo(3, "io").code(), "nop.err.pdf.page-extract-io")
  assert_eq(
    FailPageCountExceeded(20, 10).code(),
    "nop.err.pdf.page-count-exceeded",
  )
}
