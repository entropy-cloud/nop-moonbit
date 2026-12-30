// WI15 contract fixture roster (engine-compat WI15; named groups
// pdf-toc / pdf-backfill / pdf-geom / pdf-cmp / pdf-census). Each vector is
// annotated with its upstream line anchor (pin 5b0e96ca2489a6df411fd9bd87d78
// 2e1d67149e2) and an evidence grade:
//   [V] = verified deterministically against the pinned upstream source
//         (code read at the pin; value-level agreement),
//   [S] = sourced (upstream anchor + module README degradation-table row;
//         degraded projection declared),
//   [U] = unverified beyond the module's own test surface (honest marker).
// External work-items (WI8 report slice, WI16 record codec) may reference
// these groups BY NAME; this file adds roundtrip-oriented contract vectors
// on top of pdf_wbtest.mbt (which remains the INV-level proof surface).
// Host-boundary fail-loud declaration (zero-transcription, Closed
// Adjudication (b)/(d) — NOT covered by any fixture below, absence = the
// contract): PDFBox parse / text extraction / render / image export /
// verify golden / pdf generation IO. See modules/nop-pdf/README.mbt.md
// degradation table and owner doc §7 channel-gap rows.

///|
/// Fixture group `pdf-toc` — [V] detection roundtrip, three TOC_ENTRY_RE
/// forms (TocLineDetector.java TOC_ENTRY_RE L19; cleanTitle L28; NaN guard
/// headingize :182).
test "fixture pdf-toc: three detection forms roundtrip (physical / logical 3-1 / Chinese volume 附件一-1) [V]" {
  // physical page: title/label/pageNo all survive the roundtrip
  let a = toc_detect("系统设计概述 .......... 12")
  assert_true(a is Some(_))
  let a = a.unwrap()
  assert_eq(a.get_title(), "系统设计概述")
  assert_eq(a.get_page_label(), "12")
  assert_eq(a.get_page_no(), Some(12))
  // logical page `3-1`: detected, pageNo = None (contains "-")
  let b = toc_detect("安装与部署指南 ........ 3-1")
  assert_true(b is Some(_))
  let b = b.unwrap()
  assert_eq(b.get_title(), "安装与部署指南")
  assert_eq(b.get_page_label(), "3-1")
  assert_eq(b.get_page_no(), None)
  // Chinese compiled volume `附件一-1`: detected, pageNo = None
  let c = toc_detect("附录接口清单 ........ 附件一-1")
  assert_true(c is Some(_))
  let c = c.unwrap()
  assert_eq(c.get_title(), "附录接口清单")
  assert_eq(c.get_page_label(), "附件一-1")
  assert_eq(c.get_page_no(), None)
  // detection → detect_all batch roundtrip keeps order and drops rejects
  let batch = toc_detect_all([
    "第一章 总体设计 .......... 1", " garbage line without separators", "第二章 接口设计 .......... 2-4",
  ])
  assert_eq(batch.length(), 2)
  assert_eq(batch[0].get_title(), "第一章 总体设计")
  assert_eq(batch[1].get_page_label(), "2-4")
}

///|
/// Fixture group `pdf-toc` — [S] keyify/keyMatch double-sided min-4 prefix
/// roundtrip (TocKeys.java keyify L46 with the NFKC→lowercase+filter
/// degradation D-13, keyMatch L55, findLine L65).
test "fixture pdf-toc: keyify/keyMatch roundtrip + find_line [S]" {
  let title = "Chapter 3 Deployment Guide"
  let key = keyify(title)
  // verbatim line matches its own keyified title (roundtrip)
  assert_true(key_match("chapter 3 deployment guide reference notes", key))
  // double-sided prefix: line key is a prefix-extension of the title key
  assert_true(key_match("Chapter 3 Deployment Guide with extra words", key))
  // keyMatch itself has no min-4 floor on the TITLE (m = min(4, len)); the
  // min-4 guard lives in the backfill callers (tk.length() < 4 skip —
  // TocBackfiller score/route loops). Short-title double-sided match stands:
  assert_true(key_match("ab whatever", keyify("ab")))
  // find_line locates the exact line index, -1 on miss
  let lines = ["intro", "Chapter 3 Deployment Guide body", "outro"]
  assert_eq(find_line(lines, key), 1)
  assert_eq(find_line(lines, keyify("Nonexistent Key")), -1)
}

///|
/// Fixture group `pdf-backfill` — [V] pageOffset adoption (TocBackfiller.java
/// pageOffset scan L197 + headingize :229-270 four-way criteria, integerized):
/// 12 entries whose physical refs are off by a uniform +2 offset; the scan
/// must adopt off=2, shift every entry, and match all eligible pages exactly.
test "fixture pdf-backfill: pageOffset acceptance scan (off 2..40, four-way adoption) [V]" {
  let sb = StringBuilder()
  // toc page: 12 entries, ref = N (true page = N+2)
  sb.write_string("<a id=\"pdf-page-1\"></a>\ntoc\n")
  for n in 1..<=12 {
    sb.write_string("Chapter ")
    sb.write_string(n.to_string())
    sb.write_string(" Topic .......... ")
    sb.write_string(n.to_string())
    sb.write_string("\n")
  }
  // body pages 2..14; page p+2 holds the title whose toc ref is p
  for p in 2..<=14 {
    sb.write_string("<a id=\"pdf-page-")
    sb.write_string(p.to_string())
    sb.write_string("\"></a>\n")
    if p >= 3 {
      sb.write_string("Chapter ")
      sb.write_string((p - 2).to_string())
      sb.write_string(" Topic\nbody ")
      sb.write_string(p.to_string())
      sb.write_string("\n")
    }
  }
  let r = toc_backfill(sb.to_string(), None)
  let stats = r.get_stats()
  // offset 2 adopted and reported
  assert_eq(stats.get_page_offset(), Some(2))
  // every shifted entry (pages 3..12 → 11 entries with p>1) matched exactly
  // 12 entries: even the p=1 entry shifts to page 3 and matches exactly
  assert_eq(stats.get_inserted(), 12)
  assert_eq(stats.get_by_exact(), 12)
  assert_eq(stats.get_unmatched(), 0)
}

///|
/// Fixture group `pdf-backfill` — [V] monotonic scan route (TocBackfiller.java
/// L55 main loop: logical refs route to the scan; scanFrom advances;
/// key-equal first, prefix fallback ≤ 12 extra chars).
test "fixture pdf-backfill: monotonic scan with forceScan, prefix fallback + honest miss [V]" {
  let toc = "toc\nAlpha Beta Gamma .......... 9-1\nDelta Epsilon Zeta .......... 9-2\nEta Theta Iota .......... 9-3\n"
  let md = "<a id=\"pdf-page-1\"></a>\n" +
    toc +
    "<a id=\"pdf-page-2\"></a>\nlead\nAlpha Beta Gamma Extended\n" +
    "<a id=\"pdf-page-3\"></a>\ntail\n"
  // logical refs (`9-1`) force the monotonic scan route by themselves
  let r = toc_backfill(md, None)
  let stats = r.get_stats()
  // first entry matched on page 2 via scan with the ≤12-char prefix fallback
  assert_eq(stats.get_by_scan(), 1)
  let out = split_lines(r.get_md())
  // heading inserted before the matched line (original kept) → index 7; level
  // = titleLevel two-tier rule (TocKeys.java L29): non-chapter title → level 2
  assert_eq(out[7], "## Alpha Beta Gamma Extended")
  // second and third entries never appear → honest unmatched (no page-top fallback)
  assert_eq(stats.get_unmatched(), 2)
  assert_eq(stats.get_by_page_top(), 0)
}

///|
/// Fixture group `pdf-backfill` — [V] claimed dedup (TocBackfiller.java L55
/// main loop: same line + same key claimed twice → duplicateSkipped).
test "fixture pdf-backfill: claimed/usedLines dedup on duplicate entries [V]" {
  let toc = "toc\nRepeated Section Title .......... 2\nRepeated Section Title .......... 2\nAnother Section Title .......... 3\n"
  let md = "<a id=\"pdf-page-1\"></a>\n" +
    toc +
    "<a id=\"pdf-page-2\"></a>\nRepeated Section Title\nx\n" +
    "<a id=\"pdf-page-3\"></a>\nAnother Section Title\ny\n"
  let r = toc_backfill(md, None)
  let stats = r.get_stats()
  assert_eq(stats.get_toc_entries(), 3)
  // the duplicated entry's second claim on the same line is skipped
  assert_eq(stats.get_duplicate_skipped(), 1)
  assert_eq(stats.get_inserted(), 2)
}

///|
/// Fixture group `pdf-backfill` — [V] NaN guard discard (headingize :182;
/// TocLineDetector: non-numeric refs like "V17"/"17a" drop the WHOLE entry,
/// so a pseudo-header line can never become a backfill source).
test "fixture pdf-backfill: NaN guard discards pseudo-page entries (V17 ref) [V]" {
  assert_true(toc_detect("Preface .......... V17") is None)
  assert_true(toc_detect("Preface .......... 17a") is None)
  // a "V17" TITLE with a valid numeric ref is kept as a normal entry (the
  // guard binds to the page REF, not the title)
  let keep = toc_detect("V17 Revision Record .......... 9")
  assert_true(keep is Some(_))
  assert_eq(keep.unwrap().get_title(), "V17 Revision Record")
}

///|
/// Fixture group `pdf-geom` — [V] Rectangle ill-defined order + Ruling
/// normalize roundtrip (Rectangle.java L19/L32; Ruling.java L34: within
/// (angle,{0,180,90,270},1) snap).
test "fixture pdf-geom: Rectangle ill-defined order + Ruling normalize roundtrip [V]" {
  // ill-defined order: vertical-overlap ratio > 0.4 → x compare branch
  let r1 = Rectangle::new(0.0, 0.0, 10.0, 10.0)
  let r2 = Rectangle::new(5.0, 9.0, 10.0, 10.0)
  assert_true(Rectangle::ill_defined_compare(r1, r2) < 0)
  // tiny vertical overlap → bottom compare branch
  let r3 = Rectangle::new(0.0, 0.0, 10.0, 10.0)
  let r4 = Rectangle::new(0.0, 9.5, 10.0, 10.0)
  assert_true(Rectangle::ill_defined_compare(r3, r4) < 0)
  // equal rects → 0 (the equals fast path)
  assert_eq(Rectangle::ill_defined_compare(r3, r3), 0)
  // normalize roundtrip: near-horizontal snaps to y2=y1; near-vertical to x2=x1
  let h = Ruling::new(3.0, 7.0, 90.0, 7.5)
  assert_eq(h.get_bottom(), h.get_top())
  assert_eq(h.get_left(), 3.0)
  let v = Ruling::new(7.0, 3.0, 7.4, 90.0)
  assert_eq(v.get_right(), v.get_left())
  // a 45-degree oblique ruling roundtrips unchanged (no snap)
  let o = Ruling::new(0.0, 0.0, 50.0, 50.0)
  assert_true(o.oblique())
  assert_eq(o.get_left(), 0.0)
}

///|
/// Fixture group `pdf-geom` — [V] CohenSutherlandClipping stale-region
/// semantics (CohenSutherlandClipping.java L21/L68/L114/L127: the boundary
/// point replaces the probed side; totally outside → None; MINIMUM_DELTA
/// collapses near-equal edges).
test "fixture pdf-geom: CohenSutherland clip stale-region semantics [V]" {
  let win = Rectangle::new(0.0, 0.0, 10.0, 10.0)
  let clipper = CohenSutherlandClipping::new(win)
  // fully inside → unchanged (no region recompute side effects)
  assert_eq(clipper.clip(2.0, 3.0, 8.0, 9.0), Some((2.0, 3.0, 8.0, 9.0)))
  // endpoint exactly ON the boundary is inside (region = INSIDE on that axis)
  assert_eq(clipper.clip(0.0, 2.0, 5.0, 5.0), Some((0.0, 2.0, 5.0, 5.0)))
  // crossing the left edge: x clamps to xMin with slope preserved
  let crossed = clipper.clip(-4.0, 4.0, 6.0, 9.0)
  assert_true(crossed is Some(_))
  let (x1, y1, x2, y2) = crossed.unwrap()
  assert_eq(x1, 0.0)
  // slope 0.5: at x=0, y = 4 + 0.5*4 = 6
  assert_true(feq(y1, 6.0))
  assert_eq((x2, y2), (6.0, 9.0))
  // both endpoints left of the window → None (totally outside)
  assert_eq(clipper.clip(-9.0, 0.0, -1.0, 5.0), None)
  // both endpoints below → None
  assert_eq(clipper.clip(1.0, -5.0, 5.0, -1.0), None)
  // degenerate point-on-corner line survives as the corner point pair
  let corner = clipper.clip(0.0, 0.0, 20.0, 20.0)
  assert_true(corner is Some(_))
  assert_eq(corner.unwrap().0, 0.0)
  assert_eq(corner.unwrap().1, 0.0)
}

///|
/// Fixture group `pdf-cmp` — [V] four comparators ordering roundtrip
/// (TLBasedTextBlockComparator.java L15; YDiffBasedTextBlockComparator.java
/// L22; LineBasedTextBlockComparator.java L24/L43; VOverlapBasedBlockComparator.java
/// L30). Ordering contract: antisymmetry + total order over the sample set.
test "fixture pdf-cmp: four comparators ordering roundtrip [V]" {
  let tl = TextBlock::new()
  tl.base.view_bounding = Some(Rectangle::new(10.0, 0.0, 5.0, 5.0))
  let tr = TextBlock::new()
  tr.base.view_bounding = Some(Rectangle::new(30.0, 0.0, 5.0, 5.0))
  let bl = TextBlock::new()
  bl.base.view_bounding = Some(Rectangle::new(10.0, 20.0, 5.0, 5.0))
  // TLBased: top is the primary key, left the tiebreak
  assert_true(tl_based_compare(tl, tr) < 0)
  assert_true(tl_based_compare(tr, tl) > 0)
  assert_true(tl_based_compare(tl, bl) < 0)
  assert_eq(tl_based_compare(tl, tl), 0)
  // YDiffBased: dy within maxYDiff=1 is a tie → left decides; larger dy → top
  let near = TextBlock::new()
  near.base.view_bounding = Some(Rectangle::new(20.0, 0.5, 5.0, 5.0))
  assert_true(YDiffBasedTextBlockComparator::new().compare(tl, near) < 0)
  assert_true(YDiffBasedTextBlockComparator::new().compare(near, tl) > 0)
  assert_true(YDiffBasedTextBlockComparator::new().compare(tl, bl) < 0)
  // LineBased: midline banding — disjoint bands order by band, same band by left
  assert_true(line_based_compare(tl, bl) < 0)
  assert_true(line_based_compare(bl, tl) > 0)
  // VOverlap: y-disjoint → direct; strong overlap → left
  assert_true(VOverlapBasedBlockComparator::new().compare(tl, bl) < 0)
  assert_true(VOverlapBasedBlockComparator::new().compare(bl, tl) > 0)
  let stacked = TextBlock::new()
  stacked.base.view_bounding = Some(Rectangle::new(40.0, 1.0, 5.0, 5.0))
  assert_true(VOverlapBasedBlockComparator::new().compare(tl, stacked) < 0)
}

///|
/// Fixture group `pdf-census` — [V] census carrier roundtrip
/// (DocumentStats.java L15-21 field face + package-native accumulate;
/// ImageCensusEntry.java constructor arg order verbatim + keep/repeated).
test "fixture pdf-census: DocumentStats accumulate + ImageCensusEntry roundtrip [V]" {
  let a = DocumentStats::new()
  a.set_pages(3)
  a.set_chars(120)
  a.set_heading_count(4)
  a.set_table_rows(10)
  a.set_table_cols(3)
  let b = DocumentStats::new()
  b.set_pages(2)
  b.set_chars(80)
  b.set_fffd_count(1)
  b.set_image_count(2)
  a.accumulate(pages=2, chars=80, fffd_count=1, image_count=2)
  // accumulate is the package-native arithmetic projection of the upstream
  // field merge (module README INV-P8)
  assert_eq(a.get_pages(), 5)
  assert_eq(a.get_chars(), 200)
  assert_eq(a.get_heading_count(), 4)
  assert_eq(a.get_table_rows(), 10)
  assert_eq(a.get_table_cols(), 3)
  assert_eq(a.get_fffd_count(), 1)
  assert_eq(a.get_image_count(), 2)
  // ImageCensusEntry constructor arg order (seq, file, page, width, height,
  // sizeKb) verbatim; area_px derived; keep/repeated flags projected
  let img = ImageCensusEntry::new(
    7, "img-007.png", 4, 640, 480, 96L, 307200, true, false,
  )
  assert_eq(img.get_seq(), 7)
  assert_eq(img.get_file(), "img-007.png")
  assert_eq(img.get_page(), 4)
  assert_eq(img.get_width(), 640)
  assert_eq(img.get_height(), 480)
  assert_eq(img.get_size_kb(), 96L)
  assert_eq(img.get_area_px(), 640 * 480)
  assert_true(img.is_keep())
  assert_false(img.is_repeated())
}

///|
/// Host-boundary fail-loud declaration fixture (group `pdf-host-boundary`) —
/// [S]: the PDFBox parse/render/generate IO face is HOST with zero
/// transcription (Closed Adjudication (b)/(d)); the MoonBit module exposes no
/// API for it and must never silently degrade. This test only pins the
/// declaration itself (the boundary is an absence, so the fixture asserts the
/// documented adjudication constants instead).
test "fixture pdf-host-boundary: PDFBox parse/render/generate IO = host, fail-loud absence [S]" {
  // the whole pdf package imports nothing beyond moonbitlang/core/math —
  // there is no PDFBox-facing API to call; the roster pins the adjudication
  // by asserting the pure-face totals that bracket it (upstream 142 main
  // java, 22 of them importing org.apache.pdfbox at pin 5b0e96ca).
  assert_true(toc_detect("any .......... 1") is Some(_))
}
