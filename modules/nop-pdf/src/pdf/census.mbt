// census aggregation models (Closed Adjudication (a), census 聚合). Upstream
// citations (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2): census/
// DocumentStats.java (L15-21 聚合字段面), census/ImageCensusEntry.java —
// ImageCensus.java 本体 PDFBox 绑定 = host (Closed Adjudication (b)).

///|
/// Upstream census/DocumentStats.java (文档机械化统计，供保真对账).
pub(all) struct DocumentStats {
  mut pages : Int32
  mut chars : Int32
  mut fffd_count : Int32
  mut heading_count : Int32
  mut table_rows : Int32
  mut table_cols : Int32
  mut image_count : Int32
}

///|
pub fn DocumentStats::new() -> DocumentStats {
  {
    pages: 0,
    chars: 0,
    fffd_count: 0,
    heading_count: 0,
    table_rows: 0,
    table_cols: 0,
    image_count: 0,
  }
}

///|
pub fn DocumentStats::set_pages(self : DocumentStats, v : Int32) -> Unit {
  self.pages = v
}

///|
pub fn DocumentStats::set_chars(self : DocumentStats, v : Int32) -> Unit {
  self.chars = v
}

///|
pub fn DocumentStats::set_fffd_count(self : DocumentStats, v : Int32) -> Unit {
  self.fffd_count = v
}

///|
pub fn DocumentStats::set_heading_count(
  self : DocumentStats,
  v : Int32,
) -> Unit {
  self.heading_count = v
}

///|
pub fn DocumentStats::set_table_rows(self : DocumentStats, v : Int32) -> Unit {
  self.table_rows = v
}

///|
pub fn DocumentStats::set_table_cols(self : DocumentStats, v : Int32) -> Unit {
  self.table_cols = v
}

///|
pub fn DocumentStats::set_image_count(self : DocumentStats, v : Int32) -> Unit {
  self.image_count = v
}

///|
pub fn DocumentStats::get_pages(self : DocumentStats) -> Int32 {
  self.pages
}

///|
pub fn DocumentStats::get_chars(self : DocumentStats) -> Int32 {
  self.chars
}

///|
pub fn DocumentStats::get_fffd_count(self : DocumentStats) -> Int32 {
  self.fffd_count
}

///|
pub fn DocumentStats::get_heading_count(self : DocumentStats) -> Int32 {
  self.heading_count
}

///|
pub fn DocumentStats::get_table_rows(self : DocumentStats) -> Int32 {
  self.table_rows
}

///|
pub fn DocumentStats::get_table_cols(self : DocumentStats) -> Int32 {
  self.table_cols
}

///|
pub fn DocumentStats::get_image_count(self : DocumentStats) -> Int32 {
  self.image_count
}

///|
/// Package-native census aggregation (portable-face carrier: upstream
/// aggregation accumulators are filled by the host ImageCensus walker; the
/// merge/accumulate arithmetic face is portable).
pub fn DocumentStats::accumulate(
  self : DocumentStats,
  chars~ : Int32 = 0,
  fffd_count~ : Int32 = 0,
  heading_count~ : Int32 = 0,
  table_rows~ : Int32 = 0,
  table_cols~ : Int32 = 0,
  image_count~ : Int32 = 0,
  pages~ : Int32 = 0,
) -> Unit {
  self.pages += pages
  self.chars += chars
  self.fffd_count += fffd_count
  self.heading_count += heading_count
  self.table_rows += table_rows
  self.table_cols += table_cols
  self.image_count += image_count
}

///|
/// Upstream census/ImageCensusEntry.java (逐页图片清单条目，final 载体).
pub(all) struct ImageCensusEntry {
  seq : Int32
  file : String
  page : Int32
  width : Int32
  height : Int32
  size_kb : Int64
  area_px : Int32
  keep : Bool
  repeated : Bool
}

///|
/// Upstream ImageCensusEntry.java L17 constructor (arg order verbatim).
pub fn ImageCensusEntry::new(
  seq : Int32,
  file : String,
  page : Int32,
  width : Int32,
  height : Int32,
  size_kb : Int64,
  area_px : Int32,
  keep : Bool,
  repeated : Bool,
) -> ImageCensusEntry {
  { seq, file, page, width, height, size_kb, area_px, keep, repeated, }
}

///|
pub fn ImageCensusEntry::get_seq(self : ImageCensusEntry) -> Int32 {
  self.seq
}

///|
pub fn ImageCensusEntry::get_file(self : ImageCensusEntry) -> String {
  self.file
}

///|
pub fn ImageCensusEntry::get_page(self : ImageCensusEntry) -> Int32 {
  self.page
}

///|
pub fn ImageCensusEntry::get_width(self : ImageCensusEntry) -> Int32 {
  self.width
}

///|
pub fn ImageCensusEntry::get_height(self : ImageCensusEntry) -> Int32 {
  self.height
}

///|
pub fn ImageCensusEntry::get_size_kb(self : ImageCensusEntry) -> Int64 {
  self.size_kb
}

///|
pub fn ImageCensusEntry::get_area_px(self : ImageCensusEntry) -> Int32 {
  self.area_px
}

///|
pub fn ImageCensusEntry::is_keep(self : ImageCensusEntry) -> Bool {
  self.keep
}

///|
pub fn ImageCensusEntry::is_repeated(self : ImageCensusEntry) -> Bool {
  self.repeated
}
