// Excel date face (Closed Adjudication (a)): date-pattern recognition +
// serial-date↔civil-date arithmetic with the 1900 leap-bug compatibility
// semantics — a closed subset of the 712-line upstream file (locale/
// timezone-injected conversions excluded per adjudication). Upstream
// citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD ancestor):
// nop-format/nop-excel/src/main/java/io/nop/excel/format/ExcelDateHelper.java
// L39-62 constants + date_ptrn1..5 patterns, L73 getExcelDate face,
// L151 getJavaDate face, L245-263 setCalendar (dayAdjust leap-bug), L280-306
// getJavaCalendar internals, L448-531 isADateFormat (regex pipeline mirrored
// hand-written), L538-561 isInternalDateFormat closed switch, L563-565
// isValidExcelDate, L569-603 absoluteDay/daysInPriorYears, L105-134
// internalGetExcelDate (value>=60 -> value++).

///|
/// Upstream ExcelDateHelper.SECONDS_PER_DAY (L41-45).
pub const SECONDS_PER_DAY : Int32 = 86400

///|
/// Upstream ExcelDateHelper.DAY_MILLISECONDS (L50).
pub const DAY_MILLISECONDS : Int64 = 86400000L

///|
/// Upstream BAD_DATE (L48): getExcelDate failure sentinel.
pub const BAD_DATE : Double = -1.0

///|
fn is_ascii_letter(c : Char) -> Bool {
  let v = c.to_int()
  (v >= 'A'.to_int() && v <= 'Z'.to_int()) ||
  (v >= 'a'.to_int() && v <= 'z'.to_int())
}

///|
/// Upstream date_ptrn4 (L58): elapsed-time patterns "[h]"/"[m]"/"[s]".
fn matches_elapsed_time_pattern(fs : String) -> Bool {
  // ^\[([hH]+|[mM]+|[sS]+)\]$
  if fs.length() < 4 {
    return false
  }
  let first_ok = fs.get_char(0).unwrap() == '['
  let last_ok = fs.get_char(fs.length() - 1).unwrap() == ']'
  if !(first_ok && last_ok) {
    return false
  }
  let inner = substring(fs, 1, fs.length() - 1)
  if inner.is_empty() {
    return false
  }
  let c0 = inner.get_char(0).unwrap()
  if c0 != 'h' && c0 != 'H' && c0 != 'm' && c0 != 'M' && c0 != 's' && c0 != 'S' {
    return false
  }
  for i in 0..<inner.length() {
    if inner.get_char(i).unwrap() != c0 {
      return false
    }
  }
  true
}

///|
fn remove_dbnum_prefix(fs : String) -> String {
  // date_ptrn5 (L61): ^\[DBNum(1|2|3)\] — replaceAll of the anchored prefix.
  if fs.length() >= 8 && substring(fs, 0, 6) == "[DBNum" {
    let c6 = fs.get_char(6).unwrap()
    if (c6 == '1' || c6 == '2' || c6 == '3') && fs.get_char(7).unwrap() == ']' {
      return substring(fs, 8, fs.length())
    }
  }
  fs
}

///|
fn remove_dollar_locale_prefix(fs : String) -> String {
  // date_ptrn1 (L53): ^\[\$\-.*?\] — remove "[ $- ... ]" through the FIRST
  // ']' (Java reluctant quantifier).
  if fs.length() >= 3 && substring(fs, 0, 3) == "[$-" {
    for i in 3..<fs.length() {
      if fs.get_char(i).unwrap() == ']' {
        return substring(fs, i + 1, fs.length())
      }
    }
  }
  fs
}

///|
fn remove_color_prefix(fs : String) -> String {
  // date_ptrn2 (L55): ^\[[a-zA-Z]+\] — remove "[Black]"-style prefix.
  if fs.length() >= 3 && fs.get_char(0).unwrap() == '[' {
    for i in 1..<fs.length() {
      let c = fs.get_char(i).unwrap()
      if c == ']' {
        return substring(fs, i + 1, fs.length())
      }
      if !is_ascii_letter(c) {
        return fs
      }
    }
  }
  fs
}

///|
fn contains_date_letter(fs : String) -> Bool {
  // date_ptrn3a (L57): [yYmMdDhHsS] find.
  for i in 0..<fs.length() {
    let c = fs.get_char(i).unwrap()
    if c == 'y' ||
      c == 'Y' ||
      c == 'm' ||
      c == 'M' ||
      c == 'd' ||
      c == 'D' ||
      c == 'h' ||
      c == 'H' ||
      c == 's' ||
      c == 'S' {
      return true
    }
  }
  false
}

///|
fn is_date_pattern_body(fs : String) -> Bool {
  // date_ptrn3b (L59-60): ^[\[\]yYmMdDhHsS\-T/年月日,. :"\\]+0*[ampAMP/]*$
  let n = fs.length()
  if n == 0 {
    return false
  }
  let mut i = 0
  while i < n {
    let c = fs.get_char(i).unwrap()
    if c == 'y' ||
      c == 'Y' ||
      c == 'm' ||
      c == 'M' ||
      c == 'd' ||
      c == 'D' ||
      c == 'h' ||
      c == 'H' ||
      c == 's' ||
      c == 'S' ||
      c == '[' ||
      c == ']' ||
      c == '-' ||
      c == 'T' ||
      c == '/' ||
      c == '年' ||
      c == '月' ||
      c == '日' ||
      c == ',' ||
      c == '.' ||
      c == ' ' ||
      c == ':' ||
      c == '"' ||
      c == '\\' {
      i = i + 1
    } else {
      break
    }
  }
  if i == 0 {
    return false
  }
  // 0* — literal '0' run
  while i < n && fs.get_char(i).unwrap() == '0' {
    i = i + 1
  }
  // [ampAMP/]* to end
  while i < n {
    let c = fs.get_char(i).unwrap()
    if c == 'a' ||
      c == 'p' ||
      c == 'm' ||
      c == 'A' ||
      c == 'P' ||
      c == 'M' ||
      c == '/' {
      i = i + 1
    } else {
      return false
    }
  }
  true
}

///|
/// Upstream isInternalDateFormat (L538-561): builtin ids 0x0e-0x16 and
/// 0x2d-0x2f.
pub fn is_internal_date_format(format : Int32) -> Bool {
  match format {
    0x0e
    | 0x0f
    | 0x10
    | 0x11
    | 0x12
    | 0x13
    | 0x14
    | 0x15
    | 0x16
    | 0x2d
    | 0x2e
    | 0x2f => true
    _ => false
  }
}

///|
/// Upstream isADateFormat(String) (L438-441): empty -> false; builtin lookup
/// then the full check.
pub fn is_a_date_format_str(format_string : String) -> Bool {
  if format_string.is_empty() {
    return false
  }
  is_a_date_format(get_builtin_format_index(format_string), format_string)
}

///|
/// Upstream isADateFormat(int, String) (L448-531) — regex pipeline mirrored
/// hand-written (escape stripping, ";@" duplet skip, [h]/[m]/[s] short
/// circuit, [DBNum]/[$-]/[color] prefix removal, first ';' split, date-letter
/// requirement, closed charset match).
pub fn is_a_date_format(format_index : Int32, format_string : String) -> Bool {
  if is_internal_date_format(format_index) {
    return true
  }
  if format_string.is_empty() {
    return false
  }
  let fs_src = format_string
  let n = fs_src.length()
  let buf = StringBuilder()
  let mut i = 0
  while i < n {
    let c = fs_src.get_char(i).unwrap()
    if i < n - 1 {
      let nc = fs_src.get_char(i + 1).unwrap()
      if c == '\\' {
        if nc == '-' || nc == ',' || nc == '.' || nc == ' ' || nc == '\\' {
          // skip current '\' and continue to the next char (L480-490)
          i = i + 1
          continue
        }
      } else if c == ';' && nc == '@' {
        // skip ";@" duplets (L491-494)
        i = i + 2
        continue
      }
    }
    buf.write_char(c)
    i = i + 1
  }
  let mut fs = buf.to_string()
  // short-circuit elapsed time (L499-503)
  if matches_elapsed_time_pattern(fs) {
    return true
  }
  fs = remove_dbnum_prefix(fs)
  fs = remove_dollar_locale_prefix(fs)
  fs = remove_color_prefix(fs)
  // first ';' split when 0 < idx < len-1 (L509-512)
  let mut separator_index = -1
  for k in 0..<fs.length() {
    if fs.get_char(k).unwrap() == ';' {
      separator_index = k
      break
    }
  }
  if separator_index > 0 && separator_index < fs.length() - 1 {
    fs = substring(fs, 0, separator_index)
  }
  if !contains_date_letter(fs) {
    return false
  }
  is_date_pattern_body(fs)
}

///|
/// Upstream isValidExcelDate (L563-565): value > -Double.MIN_VALUE. For the
/// serial-date subset (negative serials only arise as BAD_DATE) this is
/// projected to `value >= 0.0`; the literal negated-min-subnormal comparison
/// is noted in the module README degradation table.
pub fn is_valid_excel_date(value : Double) -> Bool {
  value >= 0.0
}

///|
/// Proleptic-Gregorian day arithmetic (days since 1970-01-01), Howard
/// Hinnant's civil_from_days/days_from_civil algorithm — the carrier for the
/// upstream java.util.Calendar lenient normalization face (Jan-60 style
/// overflow and 1900-Feb-29 roll-forward land identically under plain day
/// arithmetic).
fn days_from_civil(y : Int32, m : Int32, d : Int32) -> Int32 {
  let yy = if m <= 2 { y - 1 } else { y }
  let era = (if yy >= 0 { yy } else { yy - 399 }) / 400
  let yoe = yy - era * 400
  let mp = (m + 9) % 12
  let doy = (153 * mp + 2) / 5 + d - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146097 + doe - 719468
}

///|
fn civil_from_days(z : Int32) -> (Int32, Int32, Int32) {
  let z2 = z + 719468
  let era = (if z2 >= 0 { z2 } else { z2 - 146096 }) / 146097
  let doe = z2 - era * 146097
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let y = yoe + era * 400
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp = (5 * doy + 2) / 153
  let d = doy - (153 * mp + 2) / 5 + 1
  let m = if mp < 10 { mp + 3 } else { mp - 9 }
  let y2 = if m <= 2 { y + 1 } else { y }
  (y2, m, d)
}

///|
/// Whole-day part of an Excel serial to a civil (y, m, d) date — upstream
/// setCalendar (L245-263) + getJavaCalendar (L280-306) projected: 1900
/// windowing, dayAdjust=-1, overridden to 0 when wholeDays < 61 (Excel
/// thinks 2/29/1900 exists); 1904 windowing uses startYear 1904 with
/// dayAdjust=+1. Java lenient Calendar normalization is carried by plain
/// day arithmetic (serial 60 -> 1900-03-01 per upstream comment L251-253).
pub fn serial_whole_days_to_ymd(
  whole_days : Int32,
  use1904windowing : Bool,
) -> (Int32, Int32, Int32) {
  let start_year = if use1904windowing { 1904 } else { 1900 }
  let day_adjust = if use1904windowing {
    1
  } else if whole_days < 61 {
    0
  } else {
    -1
  }
  let jan1 = days_from_civil(start_year, 1, 1)
  civil_from_days(jan1 + whole_days + day_adjust - 1)
}

///|
/// Upstream daysInPriorYears (L580-602): 365*(yr-base) + (yr-1)/4 -
/// (yr-1)/100 + (yr-1)/400 - 460; year-below-base -> error (projected:
/// BAD_DATE carrier returned by excel_serial_from_ymd).
fn days_in_prior_years(yr : Int32, use1904windowing : Bool) -> Int32 {
  let base = if use1904windowing { 1904 } else { 1900 }
  let yr1 = yr - 1
  let leap_days = yr1 / 4 - yr1 / 100 + yr1 / 400 - 460
  365 * (yr - base) + leap_days
}

///|
/// Civil (y, m, d) (+ optional fraction of day) to an Excel serial — upstream
/// internalGetExcelDate (L105-134): pre-1900 (pre-1904) -> BAD_DATE; value =
/// absoluteDay + fraction; value >= 60 -> value++ (the 1900 leap-bug
/// compatibility); 1904 windowing -> value--.
pub fn excel_serial_from_ymd(
  year : Int32,
  month : Int32,
  day : Int32,
  fraction_of_day : Double,
  use1904windowing : Bool,
) -> Double {
  let base = if use1904windowing { 1904 } else { 1900 }
  if year < base {
    return BAD_DATE
  }
  let doy = days_from_civil(year, month, day) - days_from_civil(year, 1, 1) + 1
  let absolute_day = doy + days_in_prior_years(year, use1904windowing)
  let mut value = fraction_of_day + absolute_day.to_double()
  if !use1904windowing && value >= 60.0 {
    value = value + 1.0
  } else if use1904windowing {
    value = value - 1.0
  }
  value
}

///|
/// Upstream getJavaCalendar (L280-306) whole-day + millisecond split,
/// projected to (year, month, day, milliseconds_in_day); invalid serial ->
/// None (upstream null). Note: milliseconds round via `+0.5` truncation
/// (L347-348).
pub fn excel_serial_to_datetime(
  date : Double,
  use1904windowing : Bool,
) -> (Int32, Int32, Int32, Int32)? {
  if !is_valid_excel_date(date) {
    return None
  }
  let whole_days = date.floor().to_int()
  let millis_in_day = ((date - whole_days.to_double()) *
  DAY_MILLISECONDS.to_double() +
  0.5).to_int()
  let (y, m, d) = serial_whole_days_to_ymd(whole_days, use1904windowing)
  Some((y, m, d, millis_in_day))
}
