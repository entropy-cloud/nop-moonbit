// outline pure models (Closed Adjudication (a)). Upstream citations (pin
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2): outline/PdfOutline.java,
// outline/PdfOutlineEntry.java (mutable carrier — mut fields projection),
// outline/PdfOutlineStats.java; PdfOutlineExtractor (PDFBox) and
// PdfOutlineYamlWriter (snakeyaml) = host (Closed Adjudication (b)).

///|
/// Upstream outline/PdfOutlineEntry.java (扁平化 outline 条目; page 为 1-based
/// 物理页，None=解析失败/无目标；pageEnd 仅在 page 非 None 时有值).
pub(all) struct PdfOutlineEntry {
  mut title : String?
  mut depth : Int32
  mut page : Int32?
  mut page_end : Int32?
}

///|
pub fn PdfOutlineEntry::new() -> PdfOutlineEntry {
  { title: None, depth: 0, page: None, page_end: None, }
}

///|
pub fn PdfOutlineEntry::set_title(
  self : PdfOutlineEntry,
  title : String?,
) -> PdfOutlineEntry {
  self.title = title
  self
}

///|
pub fn PdfOutlineEntry::set_depth_chained(
  self : PdfOutlineEntry,
  depth : Int32,
) -> PdfOutlineEntry {
  self.depth = depth
  self
}

///|
pub fn PdfOutlineEntry::set_page_chained(
  self : PdfOutlineEntry,
  page : Int32?,
) -> PdfOutlineEntry {
  self.page = page
  self
}

///|
pub fn PdfOutlineEntry::set_page_end_chained(
  self : PdfOutlineEntry,
  page_end : Int32?,
) -> PdfOutlineEntry {
  self.page_end = page_end
  self
}

///|
pub fn PdfOutlineEntry::set_depth(
  self : PdfOutlineEntry,
  depth : Int32,
) -> PdfOutlineEntry {
  self.depth = depth
  self
}

///|
pub fn PdfOutlineEntry::set_page(self : PdfOutlineEntry, page : Int32?) -> Unit {
  self.page = page
}

///|
pub fn PdfOutlineEntry::set_page_end(
  self : PdfOutlineEntry,
  page_end : Int32?,
) -> Unit {
  self.page_end = page_end
}

///|
pub fn PdfOutlineEntry::get_title(self : PdfOutlineEntry) -> String? {
  self.title
}

///|
/// 1-based 层级.
pub fn PdfOutlineEntry::get_depth(self : PdfOutlineEntry) -> Int32 {
  self.depth
}

///|
pub fn PdfOutlineEntry::get_page(self : PdfOutlineEntry) -> Int32? {
  self.page
}

///|
pub fn PdfOutlineEntry::get_page_end(self : PdfOutlineEntry) -> Int32? {
  self.page_end
}

///|
/// Upstream outline/PdfOutlineStats.java (outline 机械化统计).
pub(all) struct PdfOutlineStats {
  mut entries : Int32
  mut max_depth : Int32
  mut unresolved_pages : Int32
}

///|
pub fn PdfOutlineStats::new() -> PdfOutlineStats {
  { entries: 0, max_depth: 0, unresolved_pages: 0, }
}

///|
pub fn PdfOutlineStats::set_entries(
  self : PdfOutlineStats,
  v : Int32,
) -> PdfOutlineStats {
  self.entries = v
  self
}

///|
pub fn PdfOutlineStats::set_max_depth(
  self : PdfOutlineStats,
  v : Int32,
) -> PdfOutlineStats {
  self.max_depth = v
  self
}

///|
pub fn PdfOutlineStats::set_unresolved_pages(
  self : PdfOutlineStats,
  v : Int32,
) -> PdfOutlineStats {
  self.unresolved_pages = v
  self
}

///|
pub fn PdfOutlineStats::get_entries(self : PdfOutlineStats) -> Int32 {
  self.entries
}

///|
pub fn PdfOutlineStats::get_max_depth(self : PdfOutlineStats) -> Int32 {
  self.max_depth
}

///|
pub fn PdfOutlineStats::get_unresolved_pages(self : PdfOutlineStats) -> Int32 {
  self.unresolved_pages
}

///|
/// Upstream outline/PdfOutline.java (entries 已按规范顺序处理).
pub(all) struct PdfOutline {
  entries : Array[PdfOutlineEntry]
  stats : PdfOutlineStats
}

///|
pub fn PdfOutline::new(
  entries : Array[PdfOutlineEntry],
  stats : PdfOutlineStats,
) -> PdfOutline {
  { entries, stats, }
}

///|
pub fn PdfOutline::get_entries(self : PdfOutline) -> Array[PdfOutlineEntry] {
  self.entries
}

///|
pub fn PdfOutline::get_stats(self : PdfOutline) -> PdfOutlineStats {
  self.stats
}
