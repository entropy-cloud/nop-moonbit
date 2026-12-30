// PDF pure-logic bounded subset — package README (INV + upstream citations).
// See module README for the closed adjudication map and the fidelity/
// degradation table. Zero import (Closed Adjudication (c): upstream closed
// face's only nop-side imports are PdfErrors.java L3 (io.nop.api.core) and
// TextlineBlock.java L4 (io.nop.commons MutableString, projected to the
// builtin string-builder face); this package imports only
// moonbitlang/core/math for atan2/PI — the declared nop-core dep is consumed
// nowhere — WI11 「声明未消费」 registration).

// INV-P1: TOC entry detection mirrors TocLineDetector.java TOC_ENTRY_RE L19
// (headingize.mjs:17) hand-written: lazy group1 (shortest 3..140 prefix that
// lets the remainder match, `.` never consumes \r/\n), separator run ≥2 of
// [ .], then the strict whole-tail page-ref alternation ([A-Za-z]?\d{1,4}
// (-[A-Za-z]?\d{1,4}[A-Za-z]?)?) | (附件[一二三四五六七八九十]+-\d+); trailing
// \s*\r? stripped. cleanTitle L28 (strip trailing [\s.·…]+, collapse \s+,
// trim); title < 3 → dropped; logical refs (contain "-") → pageNo None;
// non-numeric ref ("V17"/"12a") → whole entry dropped (NaN 守卫, headingize
// :182).
// INV-P2: TocKeys face mirrors TocKeys.java: ANCHOR_RE L14
// (<a id="pdf-page-(\d+)"></a> find), H1_RE L16 / BODY_H1_RE L17 /
// SOURCE_HEADING_LIKE_RE L19 (case-insensitive), keyify L46 (NFKC step
// degraded to lowercase+filter per README table), keyMatch L55 (double-sided
// prefix, min length 4), findLine L65 (index or -1), titleLevel L29 (two
// tiers).
// INV-P3: v2 outline backfill mirrors OutlineBackfiller.java backfill L40:
// no anchors → md verbatim + empty stats; exact-key (non-prefix) in-page hit
// → in-place replacement with window = [prev anchored page's anchor line +1,
// else this page's anchor line +1, this page block end) (R2-Major-1); miss →
// insert after the page anchor (insertion order preserved, pages applied in
// descending index order); depth clamp 1..6; pageEnd never consumed;
// title < 3 → unmatched, unanchored page → skippedNoAnchor.
// INV-P4: v1 toc backfill mirrors TocBackfiller.java backfill L55: isTocPage
// ≥3 hits gate; first toc page must be within front 20%; band extends while
// page gap ≤ maxGap 3; <3 entries → give up (stats kept); Figure/Table/fig.
// index filter (:186-189), example filter (.dat sample / "file name:" /
// snake_case ≥2 underscores, :191-194); tocDepth filter via numericDepth
// (regex `^(\d+(?:\.\d+)*)\s` needs the trailing whitespace preserved in the
// lazy group1 — "1.1 Deep"-style truncated group1 falls back to the indent
// criterion, baseIndent from numDepth==1 rows) — all mirrored; pageOffset
// scan off 2..40 with the four-way adoption criteria (:229-270, integerized
// JS judgments); main loop = exact (target page block) / adjacent (±1 page)
// / monotonic scan (logical refs & forceScan; scanFrom advances; key-equal
// first, prefix fallback extra ≤ 12; source-heading-like lines skipped);
// claimed/usedLines dedup (same line+same key → duplicateSkipped); page-top
// fallback never for scan misses (honest unmatched); every hit INSERTS the
// heading before the matched line (original kept); BODY_H1 pass upgrades
// "Chapter 1"-form lines to "# ..." (:351-355).
// INV-P5: geometry primitives mirror tabula geometry only:
// CohenSutherlandClipping clip L39 with the stale-region scratch-point
// semantics (boundary point replaces the probed side; totally outside →
// None); QuickSort L41/L48/L59/L79 iterative explicit-stack partition with
// middle pivot + end-1 swap; Rectangle L19 ill-defined order (vertical
// overlap ratio > 0.4 → x compare — isLtrDominant==−1 branch unreachable
// since L49 returns 0), overlaps/ratios/bounding box; Ruling normalize
// within(angle, {0,180,90,270}, 1) snaps, orientation faces,
// nearlyIntersects L153/157 (direct intersection → perpendicular 2px /
// colinear-parallel 1px expand probes), intersect via clipping; PageDims/
// Pair verbatim carriers; feq/within epsilon helpers (Utils.java L30/L45).
// INV-P6: extract Block family mirrors struct/*.java: BlockBase
// (pageNo/pageBlockIndex/viewBounding, increateViewBounding L60 union),
// TextBlock (charBlocks lazy list), TextlineBlock (isEmpty L36,
// normalizedInput L40 trim cache — MutableString face degraded to builtin
// strings), TableBlock (simplify L51 keeps xpoints, clears ypoints;
// containsCellBlock/resetCellBlockIndex row-major renumber; BaseTable/ICell
// degraded to a dense cell grid), ResourcePage simplify L51 (phrase/char →
// empty, tables simplify, reference-less images dropped), sorted blocks
// stable y-ascending merge (Collections.sort mirror), resetAllBlockIndex
// L186, findBlockByIndex L234 (incl. cell blocks), first/last table,
// findFirstTableAfterText (regex branch = injected predicate); BlockFilters
// L8 col-count bounds; HorzLineDetector detect L85 with L22-42 defaults and
// the five-level exclusion chain + independence check; ILineDetector/
// ITocDetector trait faces.
// INV-P7: comparators mirror cmp/*.java compare functions exactly: TLBased
// L15 (top then left), YDiffBased L22 (|dy| ≤ maxYDiff=1 → left), LineBased
// L43 (midline banding then left), VOverlap L30 (y-disjoint → direct; both
// overlap ratios < min 0.2 → minY; else minX; y-axis fix comment L39
// mirrored).
// INV-P8: carriers — outline models (PdfOutline/Entry/Stats, entry mutable
// page/pageEnd, None = unresolved), toc backfill models
// (BackfillOptions/BackfillStats v1∪v2 field table/RoutingDecision copyOf
// corrections-append semantics/ReconstructHook trait with Self receiver),
// census (DocumentStats L15-21 field face + package-native accumulate
// arithmetic; ImageCensusEntry L17 constructor arg order verbatim), errors
// (PdfErrors ARG_* / 8 ERR_* code strings verbatim + typed PdfFail carrier,
// ErrorCode.define mechanism = host).

// Contract fixture roster (WI15; engine-compat): `pdf_contract_fixtures_wbtest.mbt`
// named groups, each vector with upstream line anchor + [V]/[S]/[U] grade,
// referenceable BY NAME from WI8/WI16:
// - pdf-toc: TOC_ENTRY_RE three-form detection roundtrip (physical /
//   logical `3-1` / Chinese volume `附件一-1`) [V] (TocLineDetector.java L19);
//   keyify/keyMatch double-sided prefix roundtrip + find_line [S]
//   (TocKeys.java L46/L55/L65; NFKC degradation D-13).
// - pdf-backfill: pageOffset acceptance scan off 2..40 four-way adoption [V]
//   (TocBackfiller.java L197 + headingize :229-270); monotonic scan route
//   (logical refs, prefix fallback ≤ 12, honest unmatched, no page-top
//   fallback) [V] (L55); claimed/usedLines dedup [V]; NaN guard "V17" ref
//   whole-entry discard [V] (headingize :182).
// - pdf-geom: Rectangle ill-defined order + Ruling normalize roundtrip [V]
//   (Rectangle.java L19/L32; Ruling.java L34); CohenSutherlandClipping
//   stale-region semantics (boundary point replaces probed side; totally
//   outside → None; MINIMUM_DELTA) [V] (CohenSutherlandClipping.java L21/L68).
// - pdf-cmp: four comparators ordering roundtrip (antisymmetry + total order)
//   [V] (cmp/*.java L15/L22/L24/L30).
// - pdf-census: DocumentStats accumulate + ImageCensusEntry arg-order
//   roundtrip [V] (DocumentStats.java L15-21; ImageCensusEntry.java L17).
// - pdf-host-boundary: fail-loud declaration — PDFBox parse / text
//   extraction / render / image export / verify golden / pdf generation IO
//   are HOST (Closed Adjudication (b)/(d), zero transcription; the boundary
//   is an absence, not an API).
