// Math-fence predicates (INV-MD1), mirrored line-by-line from
// MathBlockParser.java checkOpener L76-82 / tryClosing L84-87 and
// Factory.tryStart L60-73 against the pin commit 5b0e96ca. Host-excluded
// with zero transcription (Closed Adjudication (b)): AbstractBlockParser /
// BlockContinue / tryContinue / addLine / closeBlock and the SourceLine
// carrier stay in commonmark.

///|

///|
/// org.commonmark.internal.util.Parsing.CODE_BLOCK_INDENT
pub const CODE_BLOCK_INDENT : Int32 = 4

///|

///| char_at(s, idx) — String indexing returns Char? in MoonBit; scan

///|
/// projection (nop-config precedent).
fn char_at(s : String, idx : Int32) -> Char {
  let mut i = 0
  for ch in s {
    if i == idx {
      return ch
    }
    i += 1
  }
  '\u{0000}'
}

///|

///| Characters.skip('$', line, index, line.length()) - index — count the

///|
/// consecutive '$' starting at `from`.
fn skip_dollar(line : String, from : Int32) -> Int32 {
  let n = line.length()
  let mut i = from
  while i < n && char_at(line, i) == '$' {
    i += 1
  }
  i
}

///|

///| Java String.trim() strips chars <= ' ' (control + space); trimmed

///|
/// equality projection.
fn trimmed_is(line : String, t : String) -> Bool {
  let n = line.length()
  let mut i = 0
  let mut j = n
  while i < j && char_at(line, i) <= ' ' {
    i += 1
  }
  while j > i && char_at(line, j - 1) <= ' ' {
    j -= 1
  }
  if j - i != t.length() {
    return false
  }
  for k in 0..<t.length() {
    if char_at(line, i + k) != char_at(t, k) {
      return false
    }
  }
  true
}

///|

///| checkOpener L76-82: count = skip('$', line, index); the fence opens iff

///|
/// count == 2 && line.trim() == "$$".
pub fn is_math_fence_open(line : String, index : Int32) -> Bool {
  let count = skip_dollar(line, index) - index
  count == 2 && trimmed_is(line, "$$")
}

///|

///| tryClosing L84-87: identical body to checkOpener (count == 2 &&

///| trim == "$$"); kept as a separate named face mirroring the upstream

///|
/// method split (opening vs closing fence of the same block).
pub fn is_math_fence_close(line : String, index : Int32) -> Bool {
  let count = skip_dollar(line, index) - index
  count == 2 && trimmed_is(line, "$$")
}

///|

///| Factory.tryStart L60-73: indent >= CODE_BLOCK_INDENT -> none (typed

///| rejection Err(EFenceOverIndent), INV-MD7); otherwise the fence opens iff

///|
/// checkOpener(line, nextNonSpace) matches.
pub fn try_start(
  indent : Int32,
  line : String,
  next_non_space : Int32,
) -> Result[Bool, MarkdownError] {
  if indent >= CODE_BLOCK_INDENT {
    return Err(EFenceOverIndent)
  }
  Ok(is_math_fence_open(line, next_non_space))
}
