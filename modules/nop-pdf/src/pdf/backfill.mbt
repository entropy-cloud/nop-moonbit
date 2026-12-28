// TOC/outline backfill (Closed Adjudication (a)). Upstream citations (pin
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2): toc/OutlineBackfiller.java
// (backfill L40, headingizeFromOutline :70-126 mirror), toc/TocBackfiller.java
// (backfill L55, headingize :128-358 mechanism inventory mirror),
// toc/{BackfillOptions,RoutingDecision,BackfillStats,ReconstructHook}.java.
// StructureSourceRouter (PDDocument) = host (Closed Adjudication (b)); the
// ReconstructHook trait is the injected-hook face only.

///|
/// Upstream toc/BackfillOptions.java (回填选项).
pub(all) struct BackfillOptions {
  mut outline : Array[PdfOutlineEntry]?
  mut toc_depth : Int32
  mut force_scan : Bool
}

///|
pub fn BackfillOptions::new() -> BackfillOptions {
  { outline: None, toc_depth: 0, force_scan: false, }
}

///|
pub fn BackfillOptions::set_outline(
  self : BackfillOptions,
  outline : Array[PdfOutlineEntry]?,
) -> BackfillOptions {
  self.outline = outline
  self
}

///|
pub fn BackfillOptions::set_toc_depth(
  self : BackfillOptions,
  toc_depth : Int32,
) -> BackfillOptions {
  self.toc_depth = toc_depth
  self
}

///|
pub fn BackfillOptions::set_force_scan(
  self : BackfillOptions,
  force_scan : Bool,
) -> BackfillOptions {
  self.force_scan = force_scan
  self
}

///|
/// Upstream toc/BackfillStats.java (回填统计 — v1/v2 并集字段表定版).
pub(all) struct BackfillStats {
  mut outline_entries : Int32
  mut inserted : Int32
  mut replaced : Int32
  mut unmatched : Int32
  mut skipped_no_anchor : Int32
  mut toc_entries : Int32
  mut by_exact : Int32
  mut by_adjacent : Int32
  mut by_page_top : Int32
  mut by_scan : Int32
  mut duplicate_skipped : Int32
  mut depth_filtered : Int32
  mut index_skipped : Int32
  mut example_skipped : Int32
  mut body_h1 : Int32
  mut page_offset : Int32?
  mut toc_pages : Array[Int32]
}

///|
pub fn BackfillStats::new() -> BackfillStats {
  {
    outline_entries: 0,
    inserted: 0,
    replaced: 0,
    unmatched: 0,
    skipped_no_anchor: 0,
    toc_entries: 0,
    by_exact: 0,
    by_adjacent: 0,
    by_page_top: 0,
    by_scan: 0,
    duplicate_skipped: 0,
    depth_filtered: 0,
    index_skipped: 0,
    example_skipped: 0,
    body_h1: 0,
    page_offset: None,
    toc_pages: [],
  }
}

///|
pub fn BackfillStats::get_inserted(self : BackfillStats) -> Int32 {
  self.inserted
}

///|
pub fn BackfillStats::get_replaced(self : BackfillStats) -> Int32 {
  self.replaced
}

///|
pub fn BackfillStats::get_unmatched(self : BackfillStats) -> Int32 {
  self.unmatched
}

///|
pub fn BackfillStats::get_skipped_no_anchor(self : BackfillStats) -> Int32 {
  self.skipped_no_anchor
}

///|
pub fn BackfillStats::get_duplicate_skipped(self : BackfillStats) -> Int32 {
  self.duplicate_skipped
}

///|
pub fn BackfillStats::get_depth_filtered(self : BackfillStats) -> Int32 {
  self.depth_filtered
}

///|
pub fn BackfillStats::get_index_skipped(self : BackfillStats) -> Int32 {
  self.index_skipped
}

///|
pub fn BackfillStats::get_example_skipped(self : BackfillStats) -> Int32 {
  self.example_skipped
}

///|
pub fn BackfillStats::get_by_exact(self : BackfillStats) -> Int32 {
  self.by_exact
}

///|
pub fn BackfillStats::get_by_adjacent(self : BackfillStats) -> Int32 {
  self.by_adjacent
}

///|
pub fn BackfillStats::get_by_scan(self : BackfillStats) -> Int32 {
  self.by_scan
}

///|
pub fn BackfillStats::get_by_page_top(self : BackfillStats) -> Int32 {
  self.by_page_top
}

///|
pub fn BackfillStats::get_body_h1(self : BackfillStats) -> Int32 {
  self.body_h1
}

///|
pub fn BackfillStats::get_page_offset(self : BackfillStats) -> Int32? {
  self.page_offset
}

///|
pub fn BackfillStats::get_toc_pages(self : BackfillStats) -> Array[Int32] {
  self.toc_pages
}

///|
pub fn BackfillStats::get_outline_entries(self : BackfillStats) -> Int32 {
  self.outline_entries
}

///|
pub fn BackfillStats::get_toc_entries(self : BackfillStats) -> Int32 {
  self.toc_entries
}

///|
/// Upstream toc/RoutingDecision.java (结构源路由决策 — source + 条目 +
/// corrections 审计轨迹 + crosscheck 告警).
pub(all) struct RoutingDecision {
  source : String
  entries : Array[PdfOutlineEntry]
  toc_lines : Array[TocLine]
  corrections : Array[String]
  crosscheck_warnings : Array[String]
}

///|
/// Upstream RoutingDecision.java L23 constructor.
pub fn RoutingDecision::new(
  source : String,
  entries : Array[PdfOutlineEntry],
  toc_lines : Array[TocLine],
  corrections : Array[String],
  crosscheck_warnings : Array[String],
) -> RoutingDecision {
  { source, entries, toc_lines, corrections, crosscheck_warnings, }
}

///|
pub fn RoutingDecision::get_source(self : RoutingDecision) -> String {
  self.source
}

///|
pub fn RoutingDecision::get_entries(
  self : RoutingDecision,
) -> Array[PdfOutlineEntry] {
  self.entries
}

///|
pub fn RoutingDecision::get_toc_lines(self : RoutingDecision) -> Array[TocLine] {
  self.toc_lines
}

///|
pub fn RoutingDecision::get_corrections(
  self : RoutingDecision,
) -> Array[String] {
  self.corrections
}

///|
pub fn RoutingDecision::get_crosscheck_warnings(
  self : RoutingDecision,
) -> Array[String] {
  self.crosscheck_warnings
}

///|
/// Upstream RoutingDecision.java L53 copyOf (corrections appended; tocLines/
/// crosscheckWarnings carried over).
pub fn RoutingDecision::copy_of(
  d : RoutingDecision,
  new_source : String,
  new_entries : Array[PdfOutlineEntry],
  extra_corrections : Array[String],
) -> RoutingDecision {
  let corrections = Array::from_iter(d.get_corrections().iter())
  for c in extra_corrections {
    corrections.push(c)
  }
  RoutingDecision::new(
    new_source,
    new_entries,
    d.toc_lines,
    corrections,
    d.crosscheck_warnings,
  )
}

///|
/// Upstream toc/ReconstructHook.java (AI 重建钩子 — 使用方注入；nop-pdf 只提供
/// 确定性校验；front-pages 文本 key = 1-based 页号).
pub(open) trait ReconstructHook {
  fn reconstruct(
    Self,
    total_pages : Int32,
    front_page_texts : Map[Int32, String],
  ) -> Array[PdfOutlineEntry]
}

///|
/// Backfiller Result carrier (upstream OutlineBackfiller.Result /
/// TocBackfiller.Result 同形).
pub(all) struct BackfillResult {
  md : String
  stats : BackfillStats
}

///|
pub fn BackfillResult::get_md(self : BackfillResult) -> String {
  self.md
}

///|
pub fn BackfillResult::get_stats(self : BackfillResult) -> BackfillStats {
  self.stats
}

///|
/// md.split("\r?\n", -1) mirror (keep trailing empty segment; lone \r stays).
pub fn split_lines(md : String) -> Array[String] {
  let cs = chars_of(md)
  let lines : Array[String] = []
  let mut seg_start = 0
  let mut i = 0
  let n = cs.length()
  while i < n {
    if cs[i] == '\n' {
      let mut e = i
      if e > seg_start && cs[e - 1] == '\r' {
        e -= 1
      }
      lines.push(string_from_chars(cs, seg_start, e))
      i += 1
      seg_start = i
    } else {
      i += 1
    }
  }
  lines.push(string_from_chars(cs, seg_start, n))
  lines
}

///|
fn join_lines(lines : Array[String]) -> String {
  let buf = StringBuilder()
  for i in 0..<lines.length() {
    if i > 0 {
      buf.write_char('\n')
    }
    buf.write_string(lines[i])
  }
  buf.to_string()
}

///|
fn repeat_hash(level : Int32) -> String {
  let buf = StringBuilder()
  for _ in 0..<level {
    buf.write_char('#')
  }
  buf.to_string()
}

///|
/// Page-block scan record {n, anchorLineIdx}.
pub(all) struct PageAnchor {
  page : Int32
  start : Int32
}

///|
/// Anchor-line scan shared by both backfillers (first `find` hit per line).
fn scan_page_anchors(lines : Array[String]) -> Array[PageAnchor] {
  let pages : Array[PageAnchor] = []
  for i in 0..<lines.length() {
    match find_anchor_page(lines[i]) {
      Some(n) => pages.push({ page: n, start: i, })
      None => ()
    }
  }
  pages
}

///|
/// Page-block end indices: next anchor line, else lines.length.
fn compute_page_ends(
  pages : Array[PageAnchor],
  line_count : Int32,
) -> Array[Int32] {
  let ends : Array[Int32] = []
  for i in 0..<pages.length() {
    ends.push(
      if i + 1 < pages.length() {
        pages[i + 1].start
      } else {
        line_count
      },
    )
  }
  ends
}

///|
/// Pending replacement/insertion record (upstream local record Pending).
pub(all) struct Pending {
  line_index : Int32
  heading : String
}

///|
/// Stable descending sort by line_index (upstream
/// sort(comparingInt(lineIndex).reversed()) — stable Collections.sort).
fn sort_pending_desc(pending : Array[Pending]) -> Unit {
  for i in 1..<pending.length() {
    let key = pending[i]
    let mut j = i - 1
    while j >= 0 && pending[j].line_index < key.line_index {
      pending[j + 1] = pending[j]
      j -= 1
    }
    pending[j + 1] = key
  }
}

///|
/// Upstream OutlineBackfiller.java L40 backfill (v2 outline 驱动回填):
/// 整键相等（非前缀）；窗口=[上一物理页有锚时其锚行+1，否则本页锚行+1，本页块
/// 末)；命中原位升级，未命中插在目标页锚后；层级=depth clamp 1..6；不消费
/// pageEnd；无锚→原样返回+空 stats.
pub fn outline_backfill(
  md : String,
  entries : Array[PdfOutlineEntry],
) -> BackfillResult {
  let stats = BackfillStats::new()
  stats.outline_entries = entries.length()
  let lines = split_lines(md)
  let pages = scan_page_anchors(lines)
  if pages.length() == 0 {
    // 无锚：原样返回（headingize :89-90）
    return { md, stats, }
  }
  let ends = compute_page_ends(pages, lines.length())
  let start_by_page : Map[Int32, Int32] = Map([])
  let end_by_page : Map[Int32, Int32] = Map([])
  for i in 0..<pages.length() {
    start_by_page.set(pages[i].page, pages[i].start)
    end_by_page.set(pages[i].page, ends[i])
  }
  let replacements : Array[Pending] = []
  let insert_pages : Array[Int32] = []
  let insert_at : Map[Int32, Array[String]] = Map([])
  let mut inserted = 0
  let mut replaced = 0
  let mut unmatched = 0
  let mut skipped_no_anchor = 0
  for e in entries {
    let title = clean_title(
      match e.get_title() {
        None => ""
        Some(t) => t
      },
    )
    if title.length() < 3 {
      unmatched += 1
      continue
    }
    let page = e.get_page()
    let start = match page {
      None => None
      Some(p) => start_by_page.get(p)
    }
    match (page, start) {
      (_, None) => {
        skipped_no_anchor += 1
        continue
      }
      (None, _) => {
        skipped_no_anchor += 1
        continue
      }
      (Some(p), Some(s)) => {
        let level = imax(imin(e.get_depth(), 6), 1)
        let heading = repeat_hash(level) + " " + title
        let t_key = keyify(title)
        let mut hit = -1
        // 窗口：目的地页前一物理页有锚时取其锚行+1，否则本页锚行+1；窗口末=本
        // 页块末尾（R2-Major-1 修正语义）
        let prev_page = p - 1
        let prev_start = if prev_page >= 1 {
          start_by_page.get(prev_page)
        } else {
          None
        }
        let win_start = match prev_start {
          Some(ps) => ps + 1
          None => s + 1
        }
        let win_end = match end_by_page.get(p) {
          Some(we) => we
          None => lines.length()
        }
        for i in win_start..<win_end {
          let l = lines[i]
          if strip_java_ws(l).is_empty() || find_anchor_page(l) is Some(_) {
            continue
          }
          if keyify(l) == t_key {
            hit = i
            break
          }
        }
        if hit >= 0 {
          replacements.push({ line_index: hit, heading, })
          replaced += 1
        } else {
          let at = s + 1
          match insert_at.get(at) {
            None => {
              insert_at.set(at, [heading])
              insert_pages.push(at)
            }
            Some(arr) => arr.push(heading)
          }
          inserted += 1
        }
      }
    }
  }
  sort_pending_desc(replacements)
  for r in replacements {
    lines[r.line_index] = r.heading
  }
  // anchors sorted descending, then insert each group at its index
  for i in 1..<insert_pages.length() {
    let key = insert_pages[i]
    let mut j = i - 1
    while j >= 0 && insert_pages[j] < key {
      insert_pages[j + 1] = insert_pages[j]
      j -= 1
    }
    insert_pages[j + 1] = key
  }
  for idx in insert_pages {
    let group = insert_at.get(idx).unwrap()
    for gi in 0..<group.length() {
      lines.insert(idx + gi, group[gi])
    }
  }
  stats.inserted = inserted
  stats.replaced = replaced
  stats.unmatched = unmatched
  stats.skipped_no_anchor = skipped_no_anchor
  { md: join_lines(lines), stats, }
}

///|
/// Upstream TocBackfiller.java L46 isNumericPage ("V17" 类字母前缀 NaN 守卫 —
/// Double.parseDouble succeed + !NaN projected to numeric-literal parse;
/// regex-gated ref forms cannot be NaN).
fn is_numeric_page(ref_str : String) -> Bool {
  let cs = chars_of(ref_str)
  let mut i = 0
  if i < cs.length() && (cs[i] == '+' || cs[i] == '-') {
    i += 1
  }
  let d1 = count_digits(cs, i, cs.length())
  i += d1
  if i < cs.length() && cs[i] == '.' {
    i += 1
    let d2 = count_digits(cs, i, cs.length())
    i += d2
  }
  i == cs.length() && d1 >= 1
}

///|
/// headingize :186-189 mirror: ^(?i)(figure|table|fig\.?)\s*\d.* —
/// List of Figures/Tables 索引条目过滤.
fn is_index_entry(title : String) -> Bool {
  let cs = chars_of(title)
  let n = cs.length()
  for word in ["figure", "table", "fig"] {
    let wc = chars_of(word)
    if matches_ci(cs, 0, wc) {
      let mut i = word.length()
      if word == "fig" && i < n && cs[i] == '.' {
        i += 1
      }
      while i < n && is_java_space(cs[i]) {
        i += 1
      }
      if count_digits(cs, i, n) >= 1 {
        return true
      }
    }
  }
  false
}

///|
/// headingize :191-194 mirror ( 示例行过滤):
/// (?i).*\b[a-z0-9_]+\.(csv|txt|json|xml|log|dat)\b.* |
/// (?i)^file\s*name\s*:.* | .*[a-z0-9]+(?:_[a-z0-9]+){2,}.*
fn is_example_line(title : String) -> Bool {
  let cs = chars_of(title)
  let n = cs.length()
  // file-ext token
  let exts = ["csv", "txt", "json", "xml", "log", "dat"]
  let mut i = 0
  while i < n {
    let c = char_lower(cs[i])
    if is_digit_char(c) || (c >= 'a' && c <= 'z') || c == '_' {
      let mut j = i
      while j < n {
        let cj = char_lower(cs[j])
        if is_digit_char(cj) || (cj >= 'a' && cj <= 'z') || cj == '_' {
          j += 1
        } else {
          break
        }
      }
      if j < n && cs[j] == '.' {
        for ext in exts {
          let ec = chars_of(ext)
          if j + 1 + ec.length() <= n && matches_ci(cs, j + 1, ec) {
            let after = j + 1 + ec.length()
            // \b after the ext: end or non-word char
            if after == n || !word_char(char_lower(cs[after])) {
              return true
            }
          }
        }
      }
      i = imax(j, i + 1)
    } else {
      i += 1
    }
  }
  // ^file\s*name\s*:
  let fc = chars_of("file")
  if matches_ci(cs, 0, fc) {
    let mut i = 4
    while i < n && is_java_space(cs[i]) {
      i += 1
    }
    let nc = chars_of("name")
    if matches_ci(cs, i, nc) {
      i += 4
      while i < n && is_java_space(cs[i]) {
        i += 1
      }
      if i < n && cs[i] == ':' {
        return true
      }
    }
  }
  // [a-z0-9]+(?:_[a-z0-9]+){2,} — snake_case with >= 2 underscores
  i = 0
  while i < n {
    let c = char_lower(cs[i])
    if is_digit_char(c) || (c >= 'a' && c <= 'z') {
      let mut j = i
      let mut underscores = 0
      while j < n {
        let cj = char_lower(cs[j])
        if is_digit_char(cj) || (cj >= 'a' && cj <= 'z') {
          j += 1
        } else if cj == '_' {
          // lookahead: needs [a-z0-9] after '_' to continue a group
          if j + 1 < n {
            let cn = char_lower(cs[j + 1])
            if is_digit_char(cn) || (cn >= 'a' && cn <= 'z') {
              underscores += 1
              j += 1
            } else {
              break
            }
          } else {
            break
          }
        } else {
          break
        }
      }
      if underscores >= 2 {
        return true
      }
      i = imax(j, i + 1)
    } else {
      i += 1
    }
  }
  false
}

///|
fn word_char(c : Char) -> Bool {
  is_digit_char(c) ||
  (c >= 'a' && c <= 'z') ||
  (c >= 'A' && c <= 'Z') ||
  c == '_'
}

///|
/// ^(\d+(?:\.\d+)*)\s mirror on the trimmed raw title → segment count (0 =
/// no match).
fn numeric_depth(trimmed : String) -> Int32 {
  let cs = chars_of(trimmed)
  let n = cs.length()
  let mut i = 0
  if i >= n || !is_digit_char(cs[i]) {
    return 0
  }
  let mut segs = 1
  while i < n && is_digit_char(cs[i]) {
    i += 1
  }
  while i < n && cs[i] == '.' && i + 1 < n && is_digit_char(cs[i + 1]) {
    segs += 1
    i += 1
    while i < n && is_digit_char(cs[i]) {
      i += 1
    }
  }
  if i < n && is_java_space(cs[i]) {
    segs
  } else {
    0
  }
}

///|
/// Upstream TocBackfiller.java L55 backfill (v1 toc 驱动回填): isTocPage(≥3)/
/// front-20% 门/目录带 maxGap=3/条目<3 放弃/NaN 守卫/Figure-Table-样例过滤/
/// tocDepth 深度过滤/pageOffset 扫描（off 2..40 四重采纳判据）/逻辑页单调扫描
/// （scanFrom+extra≤12）/claimed-usedLines 去重/SOURCE_HEADING_LIKE 守卫/页顶
/// 兜底/BODY_H1 pass.
pub fn toc_backfill(md : String, opts : BackfillOptions?) -> BackfillResult {
  let force_scan = match opts {
    None => false
    Some(o) => o.force_scan
  }
  let toc_depth_opt = match opts {
    None => 0
    Some(o) => o.toc_depth
  }
  let stats = BackfillStats::new()
  let lines = split_lines(md)
  let pages = scan_page_anchors(lines)
  if pages.length() == 0 {
    return { md, stats, }
  }
  let page_ends = compute_page_ends(pages, lines.length())
  let start_by_page : Map[Int32, Int32] = Map([])
  let end_by_page : Map[Int32, Int32] = Map([])
  for i in 0..<pages.length() {
    start_by_page.set(pages[i].page, pages[i].start)
    end_by_page.set(pages[i].page, page_ends[i])
  }
  // isTocPage：页内 TOC 条目命中 ≥3（cleanTitle 长度 ≥3）
  fn is_toc_page(idx : Int32) -> Bool {
    let mut hits = 0
    for i in (pages[idx].start + 1)..<page_ends[idx] {
      match toc_detect(lines[i]) {
        Some(t) => if t.get_title().length() >= 3 { hits += 1 }
        None => ()
      }
    }
    hits >= 3
  }

  // 目录区 = 首目录页起间隔 ≤3 的连续带；首目录页须在前 20% 内
  let mut first_toc_idx = -1
  for i in 0..<pages.length() {
    if is_toc_page(i) {
      first_toc_idx = i
      break
    }
  }
  if first_toc_idx < 0 ||
    first_toc_idx.to_double() > pages.length().to_double() * 0.2 {
    return { md, stats, }
  }
  let max_gap = 3
  let toc_page_idx : Array[Int32] = [first_toc_idx]
  let mut j = first_toc_idx + 1
  while j < pages.length() {
    if pages[j].page - pages[toc_page_idx[toc_page_idx.length() - 1]].page >
      max_gap {
      break
    }
    if is_toc_page(j) {
      toc_page_idx.push(j)
    }
    j += 1
  }
  let last_toc_page = pages[toc_page_idx[toc_page_idx.length() - 1]].page

  // 条目抽取（全部过滤器直译）
  let mut index_skipped = 0
  let mut example_skipped = 0
  let raw_entries : Array[PdfOutlineEntry] = []
  let raw_logical : Array[String?] = []
  let raw_num_depth : Array[Int32] = []
  let raw_indent : Array[Int32] = []
  for idx in toc_page_idx {
    for i in (pages[idx].start + 1)..<page_ends[idx] {
      let t = match toc_detect(lines[i]) {
        None => continue
        Some(t) => t
      }
      let title = t.get_title()
      if title.length() < 3 {
        continue
      }
      let raw = raw_title_of(lines[i])
      let raw_cs = chars_of(raw)
      let mut lead = 0
      while lead < raw_cs.length() && is_java_space(raw_cs[lead]) {
        lead += 1
      }
      let trimmed = string_from_chars(raw_cs, lead, raw_cs.length())
      let num_depth = numeric_depth(trimmed)
      let indent = raw_cs.length() - lead
      let ref_str = t.get_page_label()
      let logical = contains_dash(ref_str)
      // NaN 守卫已在 TocLineDetector 落地（伪页码条目整条丢弃）
      if !logical && !is_numeric_page(ref_str) {
        continue
      }
      // List of Figures/Tables 索引条目过滤（headingize :186-189）
      if is_index_entry(title) {
        index_skipped += 1
        continue
      }
      // 示例行过滤（headingize :191-194）
      if is_example_line(title) {
        example_skipped += 1
        continue
      }
      let entry = PdfOutlineEntry::new().set_title(Some(title))
      entry.set_page(if logical { None } else { parse_plain_int(ref_str) })
      ignore(entry)
      raw_entries.push(entry)
      raw_logical.push(if logical { Some(ref_str) } else { None })
      raw_num_depth.push(num_depth)
      raw_indent.push(indent)
    }
  }

  // tocDepth 深度过滤（headingize :197-208）
  let toc_depth = toc_depth_opt
  let mut entries = raw_entries
  let mut ent_logical = raw_logical
  let mut depth_filtered = 0
  if toc_depth > 0 && raw_entries.length() > 0 {
    let mut base_indent = 0
    let mut has_base = false
    for i in 0..<raw_entries.length() {
      if raw_num_depth[i] == 1 {
        base_indent = if has_base {
          imin(base_indent, raw_indent[i])
        } else {
          raw_indent[i]
        }
        has_base = true
      }
    }
    let filtered : Array[PdfOutlineEntry] = []
    let filtered_logical : Array[String?] = []
    for i in 0..<raw_entries.length() {
      let depth = if raw_num_depth[i] > 0 {
        raw_num_depth[i]
      } else if raw_indent[i] > base_indent + 1 {
        2
      } else {
        1
      }
      if depth > toc_depth {
        depth_filtered += 1
        continue
      }
      filtered.push(raw_entries[i])
      filtered_logical.push(raw_logical[i])
    }
    entries = filtered
    ent_logical = filtered_logical
  }
  stats.toc_entries = raw_entries.length()
  stats.depth_filtered = depth_filtered
  stats.index_skipped = index_skipped
  stats.example_skipped = example_skipped
  for idx in toc_page_idx {
    stats.toc_pages.push(pages[idx].page)
  }
  if entries.length() < 3 {
    return { md, stats, }
  }

  // pageOffset 扫描（headingize :229-270）：无条件尝试、四重采纳判据
  if !force_scan {
    let base = score_with_offset(
      0, entries, ent_logical, last_toc_page, start_by_page, end_by_page, lines,
    )
    let mut best_off = 0
    let mut best_score = base
    for off in 2..<=40 {
      let s = score_with_offset(
        off, entries, ent_logical, last_toc_page, start_by_page, end_by_page, lines,
      )
      if s > best_score {
        best_score = s
        best_off = off
      }
    }
    if best_off != 0 &&
      best_score >= 10 &&
      best_score.to_double() >= base.to_double() * 1.2 {
      let mut second = 0
      for off in 2..<=40 {
        if off != best_off {
          second = imax(
            second,
            score_with_offset(
              off, entries, ent_logical, last_toc_page, start_by_page, end_by_page,
              lines,
            ),
          )
        }
      }
      let mut eligible = 0
      for i in 0..<entries.length() {
        match entries[i].get_page() {
          Some(p) => if p > last_toc_page { eligible += 1 }
          None => ()
        }
      }
      // JS 判据整数化：bestScore >= max(second*1.5, 10) 且 >= eligible*0.5
      if best_score * 2 >= second * 3 &&
        best_score >= 10 &&
        best_score * 2 >= eligible {
        for i in 0..<entries.length() {
          match entries[i].get_page() {
            Some(p) => {
              entries[i].set_page(Some(p + best_off))
              ignore(entries[i])
            }
            None => ()
          }
        }
        stats.page_offset = Some(best_off)
      }
    }
  }

  // 主循环：claimed/usedLines 去重 + 扫描/相邻/兜底
  let used_lines : Map[Int32, Bool] = Map([])
  let claimed : Map[String, Int32] = Map([])
  let scan_from_cell = [page_ends[toc_page_idx[toc_page_idx.length() - 1]]]
  let pending : Array[Pending] = []

  for ei in 0..<entries.length() {
    let e = entries[ei]
    let logical = ent_logical[ei]
    let e_page = e.get_page()
    if !force_scan {
      match e_page {
        Some(p) =>
          if p <= last_toc_page {
            continue // 指向目录区自身：跳过
          }
        None => ()
      }
    }
    let key = keyify(
      match e.get_title() {
        None => ""
        Some(t) => t
      },
    )
    if key.length() < 4 {
      stats.unmatched += 1
      continue
    }
    let mut abs = -1
    let mut how = ""
    if logical is Some(_) || force_scan {
      // 单调扫描：整行键相等优先；fallback=完整键前缀且 extra≤12
      let title_key = keyify(
        match e.get_title() {
          None => ""
          Some(t) => t
        },
      )
      let mut fallback = -1
      for i in scan_from_cell[0]..<lines.length() {
        let t = strip_java_ws(lines[i])
        if is_source_heading_like(t) {
          continue
        }
        let k = keyify(t)
        if k == title_key {
          abs = i
          how = "scan"
          break
        }
        if fallback < 0 &&
          has_prefix_str(k, title_key) &&
          k.length() - title_key.length() <= 12 {
          fallback = i
        }
      }
      if abs < 0 && fallback >= 0 {
        abs = fallback
        how = "scan"
      }
      if abs >= 0 {
        scan_from_cell[0] = abs + 1
      }
    } else {
      let target_start = match e_page {
        Some(p) =>
          match start_by_page.get(p) {
            None => {
              stats.unmatched += 1
              continue
            }
            Some(s) => s
          }
        None => continue
      }
      let target_end = match e_page {
        Some(p) =>
          match end_by_page.get(p) {
            Some(e2) => e2
            None => lines.length()
          }
        None => continue
      }
      let cand_start = [
        target_start,
        match e_page {
          Some(p) =>
            match start_by_page.get(p + 1) {
              Some(v) => v
              None => -1
            }
          None => -1
        },
        match e_page {
          Some(p) =>
            match start_by_page.get(p - 1) {
              Some(v) => v
              None => -1
            }
          None => -1
        },
      ]
      let cand_end = [
        target_end,
        match e_page {
          Some(p) =>
            match end_by_page.get(p + 1) {
              Some(v) => v
              None => -1
            }
          None => -1
        },
        match e_page {
          Some(p) =>
            match end_by_page.get(p - 1) {
              Some(v) => v
              None => -1
            }
          None => -1
        },
      ]
      let mut c = 0
      while c < 3 && abs < 0 {
        if cand_start[c] < 0 {
          c += 1
          continue
        }
        let slice : Array[String] = []
        for i in (cand_start[c] + 1)..<cand_end[c] {
          slice.push(lines[i])
        }
        let rel = find_line(slice, key)
        if rel >= 0 {
          abs = cand_start[c] + 1 + rel
          how = if c == 0 { "exact" } else { "adjacent" }
        }
        c += 1
      }
    }
    if abs >= 0 {
      if used_lines.get(abs) is Some(_) {
        let dup = match claimed.get(key) {
          Some(v) => v == abs
          None => false
        }
        if dup {
          stats.duplicate_skipped += 1
          continue
        }
        stats.unmatched += 1
        continue
      }
      used_lines.set(abs, true)
      claimed.set(key, abs)
      let level = title_level(
        match e.get_title() {
          None => ""
          Some(t) => t
        },
      )
      pending.push({
        line_index: abs,
        heading: repeat_hash(level) + " " + strip_java_ws(lines[abs]),
      })
      stats.inserted += 1
      if how == "exact" {
        stats.by_exact += 1
      } else if how == "adjacent" {
        stats.by_adjacent += 1
      } else {
        stats.by_scan += 1
      }
    } else if logical is Some(_) || force_scan {
      // 扫描未命中：诚实 unmatched，绝不退回页码兜底
      stats.unmatched += 1
    } else {
      let target_start = match e_page {
        Some(p) =>
          match start_by_page.get(p) {
            Some(s) => s
            None => continue
          }
        None => continue
      }
      let target_end = match e_page {
        Some(p) =>
          match end_by_page.get(p) {
            Some(e2) => e2
            None => lines.length()
          }
        None => continue
      }
      let mut at = target_start + 1
      while at < target_end &&
            (
              strip_java_ws(lines[at]).is_empty() ||
              is_source_heading_like(strip_java_ws(lines[at]))
            ) {
        at += 1
      }
      if at >= target_end {
        at = imin(target_start + 1, target_end - 1)
      }
      if is_source_heading_like(strip_java_ws(lines[at])) {
        stats.unmatched += 1
        continue
      }
      let title_text = match e.get_title() {
        None => ""
        Some(t) => t
      }
      pending.push({
        line_index: at,
        heading: repeat_hash(title_level(title_text)) + " " + title_text,
      })
      stats.inserted += 1
      stats.by_page_top += 1
    }
  }

  sort_pending_desc(pending)
  for it in pending {
    lines.insert(it.line_index, it.heading)
  }

  // BODY_H1 pass（headingize :351-355）
  let mut body_h1 = 0
  for i in 0..<lines.length() {
    let trimmed = strip_java_ws(lines[i])
    if is_body_h1(trimmed) {
      lines[i] = "# " + trimmed
      body_h1 += 1
    }
  }
  stats.body_h1 = body_h1

  { md: join_lines(lines), stats, }
}

///|
/// Mutable scanFrom cell (upstream local variable mutated across entries).
pub(all) struct ScanCell {
  mut value : Int32
}

///|
/// Upstream TocBackfiller.java L361 scoreWithOffset.
fn score_with_offset(
  off : Int32,
  entries : Array[PdfOutlineEntry],
  ent_logical : Array[String?],
  last_toc_page : Int32,
  start_by_page : Map[Int32, Int32],
  end_by_page : Map[Int32, Int32],
  lines : Array[String],
) -> Int32 {
  ignore(ent_logical)
  let mut n = 0
  for i in 0..<entries.length() {
    let e = entries[i]
    let p = match e.get_page() {
      None => continue
      Some(p) => p
    }
    if p <= last_toc_page {
      continue
    }
    let tk = keyify(
      match e.get_title() {
        None => ""
        Some(t) => t
      },
    )
    if tk.length() < 4 {
      continue
    }
    let start = match start_by_page.get(p + off) {
      None => continue
      Some(s) => s
    }
    let end = match end_by_page.get(p + off) {
      Some(e2) => e2
      None => lines.length()
    }
    let slice : Array[String] = []
    for i2 in (start + 1)..<end {
      slice.push(lines[i2])
    }
    if find_line(slice, tk) >= 0 {
      n += 1
    }
  }
  n
}

///|
/// ReconstructHook invocation face (generic dispatch; the deterministic
/// validation of hook output rides the host router — Closed Adjudication (b)).
pub fn[T : ReconstructHook] run_reconstruct(
  hook : T,
  total_pages : Int32,
  front_page_texts : Map[Int32, String],
) -> Array[PdfOutlineEntry] {
  hook.reconstruct(total_pages, front_page_texts)
}
