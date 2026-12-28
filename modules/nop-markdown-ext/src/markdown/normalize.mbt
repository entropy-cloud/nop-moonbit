// NormalizeVisitor pure algorithms (INV-MD2..MD5), mirrored line-by-line
// from MarkdownNormalizer.java against the pin commit 5b0e96ca:
// maxBacktickRunLength L152-165, fence length max(3, run+1) L146-149,
// collectUntilUnescapedDollar L210-222, normalizeMathNode L167-207 (incl.
// unpaired-'$' preservation fix comments L180/L188), visit(Text) guard
// L192-198, visit(Heading) L117-138. The AbstractVisitor AST-walk carrier
// is host (Closed Adjudication (b)) — the algorithms are extracted as pure
// functions per Closed Adjudication (a).

///|

///| Segment projection of the normalizeMathNode output chain: literal text

///|
/// runs (appendText, empty skipped) and paired $...$ math spans (MathNode).
#derive(Eq, Debug)
pub enum Segment {
  Text(String)
  Math(String)
}

///|

///|
/// maxBacktickRunLength L152-165: longest continuous '`' run in content.
pub fn max_backtick_run_length(content : String) -> Int32 {
  let mut max = 0
  let mut cur = 0
  for ch in content {
    if ch == '`' {
      cur += 1
      if cur > max {
        max = cur
      }
    } else {
      cur = 0
    }
  }
  max
}

///|

///| visit(FencedCodeBlock) L146-149: fenceLength = max(3, run + 1) — forcing

///| 3 would let a content line containing ``` close the fence early on

///| reparse (irreversible damage); opening AND closing fence lengths are set

///|
/// to the same value upstream (setOpeningFenceLength/setClosingFenceLength).
pub fn math_fence_length(content : String) -> Int32 {
  let run = max_backtick_run_length(content)
  let candidate = run + 1
  if candidate > 3 {
    candidate
  } else {
    3
  }
}

///|

///| index of the first occurrence of `c` at position >= `from`, or -1

///|
/// (Java String.indexOf projection; MoonBit String has no indexOf).
fn index_of_char(s : String, c : Char, from : Int32) -> Int32 {
  let n = s.length()
  let mut i = if from < 0 { 0 } else { from }
  while i < n {
    if char_at(s, i) == c {
      return i
    }
    i += 1
  }
  -1
}

///|

///| visit(Text) guard L192-198: normalize only when a '$' exists

///| (pos >= 0), the literal is long enough past it (len > pos + 2) and a

///| second '$' exists at index > 0 (indexOf('$', pos + 1) > 0). Otherwise

///|
/// the text node is left untouched (super.visit).
pub fn should_normalize_math(literal : String) -> Bool {
  let pos = index_of_char(literal, '$', 0)
  pos >= 0 &&
  literal.length() > pos + 2 &&
  index_of_char(literal, '$', pos + 1) > 0
}

///|

///| collectUntilUnescapedDollar L210-222: collect from `from` into `buf`

///| until an UNESCAPED '$' or the end; return the stop position (the '$'

///| index, or n). A '\\' copies the backslash plus the next char as a pair

///|
/// (advance 2); a trailing lone backslash copies itself and advances 1.
pub fn collect_until_unescaped_dollar(
  s : String,
  from : Int32,
  buf : StringBuilder,
) -> Int32 {
  let n = s.length()
  let mut i = from
  while i < n {
    let c = char_at(s, i)
    if c == '\\' {
      buf.write_char(c)
      if i + 1 < n {
        buf.write_char(char_at(s, i + 1))
        i += 2
      } else {
        i += 1
      }
      continue
    }
    if c == '$' {
      return i
    }
    buf.write_char(c)
    i += 1
  }
  n
}

///|

///| appendText L208-209 projection: empty content adds nothing (upstream

///|
/// returns prev unchanged).
fn append_text(out : Array[Segment], content : String) -> Unit {
  if content != "" {
    out.push(Segment::Text(content))
  }
}

///|

///| normalizeMathNode L167-207 pairing loop, projected onto Segment list:

///| collect text until an unescaped '$', probe for a paired closing '$';

///| none -> the opening '$' is PRESERVED (buf gets '$' + the collected math

///| run, upstream fix comments L180/L188 — the pre-fix code consumed and

///| dropped it) and the loop ends; otherwise flush the pending text (empty

///| skipped), emit Math(math_run), reset buf and continue after the closing

///|
/// '$' (i = close + 1).
pub fn normalize_math_node(literal : String) -> Array[Segment] {
  let out : Array[Segment] = []
  let n = literal.length()
  let mut i = 0
  let mut buf = StringBuilder()
  while i < n {
    i = collect_until_unescaped_dollar(literal, i, buf)
    if i >= n {
      append_text(out, buf.to_string())
      break
    }
    let math = StringBuilder()
    let close = collect_until_unescaped_dollar(literal, i + 1, math)
    if close >= n {
      buf.write_char('$')
      buf.write_string(math.to_string())
      append_text(out, buf.to_string())
      break
    }
    append_text(out, buf.to_string())
    out.push(Segment::Math(math.to_string()))
    buf = StringBuilder()
    i = close + 1
  }
  out
}

///|

///| visit(Heading) L117-138 heading-level stack normalization (INV-MD5):

///| the FIRST heading becomes level 1 (its original level seeds the stack);

///| h1 elsewhere demotes to 2; then relative re-leveling — pop while the

///| stack holds more than one level and the incoming level fits

///|
/// (level <= stack size), push, and the emitted level is the stack size.
pub struct HeadingNormalizer {
  levels : Array[Int32]
  mut first : Bool
}

///|
pub fn HeadingNormalizer::new() -> HeadingNormalizer {
  { levels: [], first: true, }
}

///|

///|
/// Normalize one heading level; returns the normalized level.
pub fn HeadingNormalizer::normalize(
  self : HeadingNormalizer,
  level : Int32,
) -> Int32 {
  if self.first {
    self.levels.push(level)
    self.first = false
    return 1
  }
  let mut lv = level
  if lv == 1 {
    lv = 2
  }
  while self.levels.length() > 1 {
    if lv <= self.levels.length() {
      let _ = self.levels.pop()
    } else {
      break
    }
  }
  self.levels.push(lv)
  self.levels.length()
}
