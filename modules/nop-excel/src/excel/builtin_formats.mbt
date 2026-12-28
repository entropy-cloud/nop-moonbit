// Builtin number-format face (Closed Adjudication (a)): the builtin format
// id↔format-string closed table. Upstream citation (pin
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD ancestor):
// nop-format/nop-excel/src/main/java/io/nop/excel/format/BuiltinFormats.java
// L64 FIRST_USER_DEFINED_FORMAT_INDEX, L68-79 _formats table, L111
// getBuiltinFormat(int) (out-of-range -> null), L125 getBuiltinFormat(String)
// ("TEXT"/"text" alias -> "@"; miss -> -1).

///|
/// Upstream BuiltinFormats.FIRST_USER_DEFINED_FORMAT_INDEX = 164 (L64).
pub const FIRST_USER_DEFINED_FORMAT_INDEX : Int32 = 164

///|
/// Upstream _formats table verbatim (L68-79), index = builtin format id.
/// Rows "reserved-0x17".."reserved-0x24" mirror the upstream placeholder
/// entries for the international/undocumented block.
let builtin_format_table : Array[String] = [
  "General", "0", "0.00", "#,##0", "#,##0.00", "\"$\"#,##0_);(\"$\"#,##0)", "\"$\"#,##0_);[Red](\"$\"#,##0)",
  "\"$\"#,##0.00_);(\"$\"#,##0.00)", "\"$\"#,##0.00_);[Red](\"$\"#,##0.00)", "0%",
  "0.00%", "0.00E+00", "# ?/?", "# ??/??", "m/d/yy", "d-mmm-yy", "d-mmm", "mmm-yy",
  "h:mm AM/PM", "h:mm:ss AM/PM", "h:mm", "h:mm:ss", "m/d/yy h:mm", "reserved-0x17",
  "reserved-0x18", "reserved-0x19", "reserved-0x1A", "reserved-0x1B", "reserved-0x1C",
  "reserved-0x1D", "reserved-0x1E", "reserved-0x1F", "reserved-0x20", "reserved-0x21",
  "reserved-0x22", "reserved-0x23", "reserved-0x24", "#,##0_);(#,##0)", "#,##0_);[Red](#,##0)",
  "#,##0.00_);(#,##0.00)", "#,##0.00_);[Red](#,##0.00)", "_(* #,##0_);_(* (#,##0);_(* \"-\"_);_(@_)",
  "_(\"$\"* #,##0_);_(\"$\"* (#,##0);_(\"$\"* \"-\"_);_(@_)", "_(* #,##0.00_);_(* (#,##0.00);_(* \"-\"??_);_(@_)",
  "_(\"$\"* #,##0.00_);_(\"$\"* (#,##0.00);_(\"$\"* \"-\"??_);_(@_)", "mm:ss", "[h]:mm:ss",
  "mm:ss.0", "##0.0E+0", "@",
]

///|
/// Upstream BuiltinFormats.getAll (L86-88).
pub fn builtin_formats_all() -> Array[String] {
  builtin_format_table.copy()
}

///|
/// Upstream BuiltinFormats.getBuiltinFormat(int) (L111-116): out-of-range ->
/// None (upstream null).
pub fn get_builtin_format(index : Int32) -> String? {
  if index < 0 || index >= builtin_format_table.length() {
    return None
  }
  Some(builtin_format_table[index])
}

///|
/// Upstream BuiltinFormats.getBuiltinFormat(String) (L125-133):
/// case-insensitive "TEXT" alias -> "@"; miss -> -1.
pub fn get_builtin_format_index(fmt : String) -> Int32 {
  let norm = if equals_ignore_case(fmt, "TEXT") { "@" } else { fmt }
  for i in 0..<builtin_format_table.length() {
    if builtin_format_table[i] == norm {
      return i
    }
  }
  -1
}

///|
fn equals_ignore_case(a : String, b : String) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for i in 0..<a.length() {
    let ca = a.get_char(i).unwrap()
    let cb = b.get_char(i).unwrap()
    if to_upper_char(ca) != to_upper_char(cb) {
      return false
    }
  }
  true
}

///|
fn to_upper_char(c : Char) -> Char {
  let v = c.to_int()
  if v >= 'a'.to_int() && v <= 'z'.to_int() {
    Int32::unsafe_to_char(v - 32)
  } else {
    c
  }
}
