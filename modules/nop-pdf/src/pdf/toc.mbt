// TOC pure logic (Closed Adjudication (a), TOC 纯逻辑). Upstream citations
// (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2): toc/TocLineDetector.java
// (detect L39 / detectAll L62; TOC_ENTRY_RE L19 headingize.mjs:17 mirror),
// toc/TocLine.java, toc/TocKeys.java (headingize.mjs :13-55 mirror) — the
// Java regex pipeline is hand-written char-level (package is regex-free;
// README degradation table: NFKC keyify step projected to lowercase+filter).

///|
/// Upstream toc/TocLine.java (目录行条目).
pub(all) struct TocLine {
  title : String
  page_label : String
  page_no : Int32?
}

///|
pub fn TocLine::new(
  title : String,
  page_label : String,
  page_no : Int32?,
) -> TocLine {
  { title, page_label, page_no, }
}

///|
pub fn TocLine::get_title(self : TocLine) -> String {
  self.title
}

///|
/// 目录页上的原始页码标签（物理页 "12" / 逻辑页 "3-1" / 中文汇编卷 "附件一-1"）.
pub fn TocLine::get_page_label(self : TocLine) -> String {
  self.page_label
}

///|
/// 物理页号（逻辑页形态无法确定物理页时为 None）.
pub fn TocLine::get_page_no(self : TocLine) -> Int32? {
  self.page_no
}

///|
/// Upstream TocLineDetector.java L28 cleanTitle（headingize :20-22）：剥尾部
/// 空白/点/间隔号/省略号，空白归一.
pub fn clean_title(raw : String) -> String {
  let cs = chars_of(raw)
  // strip trailing [\s.·…]+
  let mut j = cs.length()
  while j > 0 {
    let c = cs[j - 1]
    if is_java_space(c) || c == '.' || c == '·' || c == '…' {
      j -= 1
    } else {
      break
    }
  }
  // collapse \s+ → " " and trim
  let buf = StringBuilder()
  let mut pending_space = false
  for i in 0..<j {
    let c = cs[i]
    if is_java_space(c) {
      pending_space = true
    } else {
      if pending_space && buf.to_string().length() > 0 {
        buf.write_char(' ')
      }
      pending_space = false
      buf.write_char(c)
    }
  }
  let out = buf.to_string()
  strip_java_ws(out)
}

///|
/// TOC_ENTRY_RE L19 mirror: /^(.{3,140}?)[ .]{2,}(([A-Za-z]?\d{1,4}(?:-[A-Za-z]?
/// \d{1,4}[A-Za-z]?)?)|附件[一二三四五六七八九十]+-\d+)\s*\r?$/ — lazy group1
/// (shortest prefix 3..140 that lets the remainder match), separator run ≥2 of
/// [ .], then the page-ref alternation consuming the rest minus trailing \s.
fn match_toc_entry(line : String) -> (String, String)? {
  let cs = chars_of(line)
  let n = cs.length()
  let upper = imin(n, 140)
  if upper < 3 {
    return None
  }
  for t in 3..<=upper {
    // group1 `.` never matches \r or \n (Java default dot semantics)
    let mut bad = false
    for i in 0..<t {
      let c = cs[i]
      if c == '\n' || c == '\r' {
        bad = true
        break
      }
    }
    if bad {
      break
    }
    // [ .]{2,}
    let mut i = t
    let mut seps = 0
    while i < n && (cs[i] == ' ' || cs[i] == '.') {
      seps += 1
      i += 1
    }
    if seps < 2 {
      continue
    }
    // \s*\r?$ — strip trailing \s from the remainder
    let mut e = n
    while e > i && is_java_space(cs[e - 1]) {
      e -= 1
    }
    if e < i {
      continue
    }
    match parse_toc_ref(cs, i, e) {
      Some(ref_str) => return Some((string_from_chars(cs, 0, t), ref_str))
      None => continue
    }
  }
  None
}

///|
/// The page-ref alternation: ([A-Za-z]?\d{1,4}(-[A-Za-z]?\d{1,4}[A-Za-z]?)?) |
/// (附件[一二三四五六七八九十]+-\d+) — must consume cs[lo..hi) exactly.
fn parse_toc_ref(cs : Array[Char], lo : Int32, hi : Int32) -> String? {
  let n = hi - lo
  if n <= 0 {
    return None
  }
  // alt 2: 附件[一二三四五六七八九十]+-\d+
  if cs[lo] == '附' && lo + 1 < hi && cs[lo + 1] == '件' {
    let mut i = lo + 2
    let mut cjk = 0
    while i < hi && is_cjk_numeral(cs[i]) {
      i += 1
      cjk += 1
    }
    if cjk == 0 || i >= hi || cs[i] != '-' {
      return None
    }
    i += 1
    let ds = count_digits(cs, i, hi)
    if ds == 0 || i + ds != hi {
      return None
    }
    return Some(string_from_chars(cs, lo, hi))
  }
  // alt 1: [A-Za-z]? \d{1,4} ( -[A-Za-z]?\d{1,4}[A-Za-z]? )?
  let mut i = lo
  if i < hi && is_ascii_letter(cs[i]) {
    i += 1
  }
  let d1 = count_digits_bounded(cs, i, hi, 4)
  if d1 < 1 {
    return None
  }
  i += d1
  if i == hi {
    return Some(string_from_chars(cs, lo, hi))
  }
  if cs[i] == '-' {
    i += 1
    if i < hi && is_ascii_letter(cs[i]) {
      i += 1
    }
    let d2 = count_digits_bounded(cs, i, hi, 4)
    if d2 < 1 {
      return None
    }
    i += d2
    if i < hi && is_ascii_letter(cs[i]) {
      i += 1
    }
    if i == hi {
      return Some(string_from_chars(cs, lo, hi))
    }
    return None
  }
  if i < hi && is_ascii_letter(cs[i]) {
    i += 1
  }
  if i == hi {
    Some(string_from_chars(cs, lo, hi))
  } else {
    None
  }
}

///|
fn is_cjk_numeral(c : Char) -> Bool {
  c == '一' ||
  c == '二' ||
  c == '三' ||
  c == '四' ||
  c == '五' ||
  c == '六' ||
  c == '七' ||
  c == '八' ||
  c == '九' ||
  c == '十'
}

///|
fn is_ascii_letter(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
}

///|
pub fn is_digit_char(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
fn count_digits(cs : Array[Char], lo : Int32, hi : Int32) -> Int32 {
  let mut i = lo
  while i < hi && is_digit_char(cs[i]) {
    i += 1
  }
  i - lo
}

///|
fn count_digits_bounded(
  cs : Array[Char],
  lo : Int32,
  hi : Int32,
  cap : Int32,
) -> Int32 {
  let mut i = lo
  let mut k = 0
  while i < hi && k < cap && is_digit_char(cs[i]) {
    i += 1
    k += 1
  }
  k
}

///|
/// Plain digit-run int parse (None on non-digit or empty).
fn parse_int_digits(s : String) -> Int32? {
  let cs = chars_of(s)
  if cs.length() == 0 {
    return None
  }
  let mut v = 0
  for c in cs {
    if !is_digit_char(c) {
      return None
    }
    v = v * 10 + (c.to_int() - 48)
  }
  Some(v)
}

///|
/// Upstream TocLineDetector.java L32 isTocEntry.
pub fn is_toc_entry(line : String) -> Bool {
  match_toc_entry(line) is Some(_)
}

///|
/// Upstream TocLineDetector.java L39 detect: 检测一行目录条目；非目录行返回
/// None. NaN 守卫（headingize :182）：字母前缀伪页码（页眉 "V17" 类）条目整条
/// 丢弃；逻辑页形态（含 "-"）物理页未知 → None.
pub fn toc_detect(line : String) -> TocLine? {
  match match_toc_entry(line) {
    None => None
    Some((raw_title, ref_str)) => {
      let title = clean_title(raw_title)
      if title.length() < 3 {
        return None
      }
      let page_no : Int32? = if contains_dash(ref_str) {
        // 逻辑页形态（`3-1` / `附件一-1`）：物理页未知
        None
      } else {
        // NaN 守卫：非纯数字（如 "V17"/"12a"）→ 整条丢弃
        match parse_int_digits(ref_str) {
          Some(v) => Some(v)
          None => return None
        }
      }
      Some(TocLine::new(title, ref_str, page_no))
    }
  }
}

///|
fn contains_dash(s : String) -> Bool {
  for ch in s {
    if ch == '-' {
      return true
    }
  }
  false
}

///|
/// Upstream TocLineDetector.java L62 detectAll.
pub fn toc_detect_all(lines : Array[String]) -> Array[TocLine] {
  let ret : Array[TocLine] = []
  for line in lines {
    match toc_detect(line) {
      Some(t) => ret.push(t)
      None => ()
    }
  }
  ret
}

///|
/// rawTitleOf mirror (TocBackfiller.java L356): the TOC_ENTRY_RE group(1) of
/// a detected line (lazy-shortest prefix), or the line itself.
pub fn raw_title_of(line : String) -> String {
  match match_toc_entry(line) {
    Some((raw, _)) => raw
    None => line
  }
}

///|
/// Upstream toc/TocKeys.java ANCHOR_RE L14: <a id="pdf-page-(\d+)"></a> —
/// find (first occurrence) mirror; returns the captured page number.
pub fn find_anchor_page(line : String) -> Int32? {
  let prefix = "<a id=\"pdf-page-"
  let suffix = "\"></a>"
  let cs = chars_of(line)
  let n = cs.length()
  let pc = chars_of(prefix)
  let sc = chars_of(suffix)
  if n < pc.length() {
    return None
  }
  for i in 0..<=(n - pc.length()) {
    let mut ok = true
    for k in 0..<pc.length() {
      if cs[i + k] != pc[k] {
        ok = false
        break
      }
    }
    if !ok {
      continue
    }
    let j = i + pc.length()
    let ds = count_digits(cs, j, n)
    if ds == 0 {
      continue
    }
    let e = j + ds
    if e + sc.length() > n {
      continue
    }
    let mut ok2 = true
    for k in 0..<sc.length() {
      if cs[e + k] != sc[k] {
        ok2 = false
        break
      }
    }
    if !ok2 {
      continue
    }
    return parse_int_digits(string_from_chars(cs, j, e))
  }
  None
}

///|
/// Upstream TocKeys.java H1_RE L16: ^(chapter|appendix|part)\s+\d+ (find ==
/// anchored-prefix), CASE_INSENSITIVE.
pub fn is_h1_title(title : String) -> Bool {
  let cs = chars_of(strip_java_ws(title))
  let n = cs.length()
  for word in ["chapter", "appendix", "part"] {
    let wc = chars_of(word)
    if matches_ci(cs, 0, wc) {
      let mut i = word.length()
      let mut sp = 0
      while i < n && is_java_space(cs[i]) {
        i += 1
        sp += 1
      }
      if sp == 0 {
        continue
      }
      let d = count_digits(cs, i, n)
      if d >= 1 {
        return true
      }
    }
  }
  false
}

///|
fn matches_ci(cs : Array[Char], at : Int32, word : Array[Char]) -> Bool {
  if at + word.length() > cs.length() {
    return false
  }
  for k in 0..<word.length() {
    if char_lower(cs[at + k]) != word[k] {
      return false
    }
  }
  true
}

///|
fn char_lower(c : Char) -> Char {
  if c >= 'A' && c <= 'Z' {
    (c.to_int() + 32).unsafe_to_char()
  } else {
    c
  }
}

///|
/// Upstream TocKeys.java BODY_H1_RE L17: ^(chapter\s+\d+|appendix\s+[a-z]|part
/// \s+\d+)\s*\r?$ full-match (CASE_INSENSITIVE).
pub fn is_body_h1(trimmed_line : String) -> Bool {
  let cs = chars_of(trimmed_line)
  // strip trailing \s*\r?$ tail
  let mut e = cs.length()
  while e > 0 && is_java_space(cs[e - 1]) {
    e -= 1
  }
  for kind in ["chapter", "part"] {
    let word = chars_of(kind)
    if matches_ci(cs, 0, word) {
      let mut i = kind.length()
      let mut sp = 0
      while i < e && is_java_space(cs[i]) {
        i += 1
        sp += 1
      }
      if sp == 0 {
        continue
      }
      let d = count_digits(cs, i, e)
      if d >= 1 && i + d == e {
        return true
      }
    }
  }
  let word = chars_of("appendix")
  if matches_ci(cs, 0, word) {
    let mut i = 8
    let mut sp = 0
    while i < e && is_java_space(cs[i]) {
      i += 1
      sp += 1
    }
    if sp >= 1 && i < e && is_ascii_letter(cs[i]) && i + 1 == e {
      // [a-z] single letter, case-insensitive
      return true
    }
  }
  false
}

///|
/// Upstream TocKeys.java SOURCE_HEADING_LIKE_RE L19: ^#{1,6}\s+\S.
pub fn is_source_heading_like(trimmed_line : String) -> Bool {
  let cs = chars_of(trimmed_line)
  let mut h = 0
  while h < cs.length() && h < 6 && cs[h] == '#' {
    h += 1
  }
  if h == 0 {
    return false
  }
  let mut i = h
  let mut sp = 0
  while i < cs.length() && is_java_space(cs[i]) {
    i += 1
    sp += 1
  }
  sp >= 1 && i < cs.length()
}

///|
/// Upstream TocKeys.java keyify L46: NFKC → lowercase(ROOT) → 保留
/// [a-z0-9\u4e00-\u9fff]. NFKC decomposition is projected to lowercase+filter
/// (README degradation table; full-width/NFKC folds = host-side preprocessing).
pub fn keyify(s : String) -> String {
  let buf = StringBuilder()
  for ch in s {
    let lo = char_lower(ch)
    let cp = lo.to_int()
    if (lo >= 'a' && lo <= 'z') ||
      (lo >= '0' && lo <= '9') ||
      (cp >= 0x4E00 && cp <= 0x9FFF) {
      buf.write_char(lo)
    }
  }
  buf.to_string()
}

///|
/// Upstream TocKeys.java keyMatch L55: 双向前缀，min 长度 4.
pub fn key_match(line_text : String, title_key : String) -> Bool {
  let k = keyify(line_text)
  let m = imin(4, title_key.length())
  if k.length() < m {
    return false
  }
  has_prefix_str(k, title_key) || has_prefix_str(title_key, k)
}

///|
fn has_prefix_str(s : String, prefix : String) -> Bool {
  let a = chars_of(s)
  let b = chars_of(prefix)
  if b.length() > a.length() {
    return false
  }
  for k in 0..<b.length() {
    if a[k] != b[k] {
      return false
    }
  }
  true
}

///|
fn str_contains(s : String, needle : String) -> Bool {
  let a = chars_of(s)
  let b = chars_of(needle)
  if b.length() == 0 {
    return true
  }
  if b.length() > a.length() {
    return false
  }
  for i in 0..<=(a.length() - b.length()) {
    let mut ok = true
    for k in 0..<b.length() {
      if a[i + k] != b[k] {
        ok = false
        break
      }
    }
    if ok {
      return true
    }
  }
  false
}

///|
fn substring(cs : Array[Char], lo : Int32, hi : Int32) -> String {
  string_from_chars(cs, lo, hi)
}

///|
/// Upstream TocKeys.java titleLevel L29 (headingize :29-32 两档).
pub fn title_level(title : String) -> Int32 {
  if is_h1_title(title) {
    return 1
  }
  2
}

///|
/// Upstream TocKeys.java findLine L65: 返回行号或 -1.
pub fn find_line(lines : Array[String], title_key : String) -> Int32 {
  for i in 0..<lines.length() {
    if key_match(lines[i], title_key) {
      return i
    }
  }
  -1
}

///|
/// Re-exported for the backfill package-internal use (TocKeys face).
pub fn toc_slice_find_line(slice : Array[String], title_key : String) -> Int32 {
  find_line(slice, title_key)
}

///|
pub fn str_has_prefix(s : String, prefix : String) -> Bool {
  has_prefix_str(s, prefix)
}

///|
pub fn str_contains_sub(s : String, needle : String) -> Bool {
  str_contains(s, needle)
}

///|
pub fn str_sub(cs : Array[Char], lo : Int32, hi : Int32) -> String {
  substring(cs, lo, hi)
}

///|
pub fn parse_plain_int(s : String) -> Int32? {
  parse_int_digits(s)
}
