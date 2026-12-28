// Font-width face (Closed Adjudication (a)): registered-font width lookup —
// ExcelFont/ExcelFontKey dependency closed into a key struct projection.
// Upstream citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD
// ancestor): nop-format/nop-excel/src/main/java/io/nop/excel/util/
// ExcelFontWidth.java L22 register / L26 getWidth (miss ->
// UnitsHelper.DEFAULT_CHARACTER_WIDTH_IN_PT = 6.5).

///|
/// Package-native projection of upstream ExcelFontKey (fontName, fontSize,
/// fontFamily).
#derive(Eq, Debug)
pub struct ExcelFontKey {
  font_name : String
  font_size : Double
  font_family : String
}

///|
/// Registry face: upstream ConcurrentHashMap projection (bounded closed
/// registry; registration is a module-level pure-table operation here).
#derive(Eq, Debug)
struct FontWidthEntry {
  key : ExcelFontKey
  mut width : Double
}

///|
#derive(Debug)
pub struct ExcelFontWidthTable {
  priv entries : Array[FontWidthEntry]
}

///|
/// Upstream ExcelFontWidth.register (L22-24).
pub fn ExcelFontWidthTable::register(
  self : ExcelFontWidthTable,
  font_name : String,
  font_size : Double,
  font_family : String,
  width : Double,
) -> Unit {
  let key = { font_name, font_size, font_family, }
  for i in 0..<self.entries.length() {
    if self.entries[i].key == key {
      self.entries[i].width = width
      return
    }
  }
  self.entries.push({ key, width, })
}

///|
/// Upstream ExcelFontWidth.getWidth (L26-29): hit -> width; miss ->
/// DEFAULT_CHARACTER_WIDTH_IN_PT (6.5).
pub fn ExcelFontWidthTable::get_width(
  self : ExcelFontWidthTable,
  font_name : String,
  font_size : Double,
  font_family : String,
) -> Double {
  let key = { font_name, font_size, font_family, }
  for i in 0..<self.entries.length() {
    if self.entries[i].key == key {
      return self.entries[i].width
    }
  }
  DEFAULT_CHARACTER_WIDTH_IN_PT
}

///|
/// Upstream static-map face projection: module-level default table.
pub fn default_font_width_table() -> ExcelFontWidthTable {
  { entries: [], }
}
