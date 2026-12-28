// NormalizingReader (upstream parse/NormalizingReader.java, 132L) + the
// AbstractParser shared scanning face (upstream parse/AbstractParser.java,
// 475L). The Reader/InputStream plumbing is JDK host — projected onto an
// in-memory string source with identical lazy read() semantics.

///|
/// NormalizingReader: line breaks \n, \r, \r\n are all reported as \n; tracks
/// line (1-based) and column (0-based, reset at each line break) exactly as
/// upstream read() L85-115 (incl. the nextChar pushback slot).
pub struct NormalizingReader {
  src : String
  mut pos : Int32
  /// upstream `nextChar` pushback slot; -1 = empty/EOF.
  mut next_char : Int32
  mut line : Int32
  mut column : Int32
}

///|
pub fn NormalizingReader::make(src : String) -> NormalizingReader {
  { src, pos: 0, next_char: -1, line: 1, column: 0, }
}

///|
pub fn NormalizingReader::get_line(self : NormalizingReader) -> Int32 {
  self.line
}

///|
pub fn NormalizingReader::get_column(self : NormalizingReader) -> Int32 {
  self.column
}

///|
fn NormalizingReader::raw_read(self : NormalizingReader) -> Int32 {
  match self.src.get_char(self.pos) {
    Some(ch) => {
      self.pos = self.pos + 1
      ch.to_int()
    }
    None => -1
  }
}

///|
/// Upstream read() L85: pushback branch updates line/column for the popped
/// char; raw \r consumes the following char, folds \r\n -> \n and pushes a
/// non-\n follow char back; \r and \n both reset column/advance line.
pub fn NormalizingReader::read(self : NormalizingReader) -> Int32 {
  let result = self.next_char
  if result != -1 {
    self.next_char = -1
    if result == 13 {
      self.column = 0
      self.line = self.line + 1
    } else {
      self.column = self.column + 1
    }
    return result
  }
  let result = self.raw_read()
  if result == 13 {
    self.column = 0
    self.line = self.line + 1
    let c = self.raw_read()
    if c == 10 {
      return 10
    }
    self.next_char = c
    return 10
  }
  if result == 10 {
    self.column = 0
    self.line = self.line + 1
  }
  result
}

///|
/// AbstractParser scanning state: the current character + the normalizing
/// reader (upstream fields L45/L50).
priv struct SvgParseState {
  reader : NormalizingReader
  mut current : Int32
}

///|
fn SvgParseState::make(src : String) -> SvgParseState {
  { reader: NormalizingReader::make(src), current: -1, }
}

///|
/// AbstractParser.parse L57: initialize on the normalizing reader.
fn SvgParseState::init(self : SvgParseState) -> Unit {
  self.current = self.reader.read()
}

///|
fn SvgParseState::advance(self : SvgParseState) -> Unit {
  self.current = self.reader.read()
}

///|
/// AbstractParser.skipSpaces L122: 0x20/0x09/0x0D/0x0A.
fn SvgParseState::skip_spaces(self : SvgParseState) -> Unit {
  while ({
          let c = self.current
          c == 0x20 || c == 0x09 || c == 0x0D || c == 0x0A
        }) {
    self.advance()
  }
}

///|
/// AbstractParser.skipCommaSpaces L141: ws* (',' ws*)?.
fn SvgParseState::skip_comma_spaces(self : SvgParseState) -> Unit {
  while ({
          let c = self.current
          c == 0x20 || c == 0x09 || c == 0x0D || c == 0x0A
        }) {
    self.advance()
  }
  if self.current == ','.to_int() {
    while ({
            self.advance()
            let c = self.current
            c == 0x20 || c == 0x09 || c == 0x0D || c == 0x0A
          }) {

    }
  }
}

///|
/// SVGPathParser.skipCommaSpaces2 L932: ws* (',' ws*)? — returns whether a
/// comma was consumed; the boolean drives implicit command repetition
/// (a coordinate pair may only be repeated after a separator).
fn SvgParseState::skip_comma_spaces2(self : SvgParseState) -> Bool {
  while ({
          let c = self.current
          c == 0x20 || c == 0x09 || c == 0x0D || c == 0x0A
        }) {
    self.advance()
  }
  if self.current != ','.to_int() {
    return false
  }
  while ({
          self.advance()
          let c = self.current
          c == 0x20 || c == 0x09 || c == 0x0D || c == 0x0A
        }) {

  }
  true
}

///|
/// AbstractParser.parseFloat L383: hand-rolled float scanner — sign, integer
/// part (zero-run fast path), optional fraction (exponent adjust only while
/// the 9-digit mantissa window is open), optional exponent (max 3 digits).
/// All fallthrough cases of the upstream switch are mirrored by the explicit
/// branches below.
fn SvgParseState::parse_float(self : SvgParseState) -> Double raise SvgError {
  let mut mant = 0
  let mut mant_dig = 0
  let mut mant_pos = true
  let mut mant_read = false
  let exp = 0
  let exp_dig = 0
  let mut exp_adj = 0
  let exp_pos = true
  let dot = '.'.to_int()
  let zero = '0'.to_int()
  let nine = '9'.to_int()
  if self.current == '-'.to_int() {
    mant_pos = false
    self.advance()
  } else if self.current == '+'.to_int() {
    self.advance()
  }
  // m1: integer part.
  if self.current == dot {
    // '.' leading — proceed straight to the fraction part.
  } else if self.current >= zero && self.current <= nine {
    mant_read = true
    if self.current == zero {
      // upstream case '0': consume the zero run; a 1-9 digit continues into
      // the digit loop, '.'/'e'/'E' jumps to the fraction/exponent part,
      // anything else terminates the number as 0.
      let mut done = false
      let mut to_fraction = false
      while !done {
        self.advance()
        let c = self.current
        if c >= '1'.to_int() && c <= nine {
          done = true
        } else if c == dot || c == 'e'.to_int() || c == 'E'.to_int() {
          done = true
          to_fraction = true
        } else {
          return 0.0
        }
      }
      if to_fraction {
        // fall into the fraction part with `current` already advanced.
        let r = self.parse_float_fraction(
          mant, mant_dig, mant_pos, mant_read, exp, exp_dig, exp_adj, exp_pos,
        )
        return r
      }
    }
    // digit loop (upstream case '1'..'9' fallthrough).
    let mut cont = true
    while cont {
      if mant_dig < 9 {
        mant_dig = mant_dig + 1
        mant = mant * 10 + (self.current - zero)
      } else {
        exp_adj = exp_adj + 1
      }
      self.advance()
      let c = self.current
      cont = c >= zero && c <= nine
    }
  } else {
    // upstream default: reportUnexpectedCharacterError
    raise EUnexpectedChar(
      line=self.reader.get_line(),
      col=self.reader.get_column(),
      cur=self.current,
    )
  }
  let r = self.parse_float_fraction(
    mant, mant_dig, mant_pos, mant_read, exp, exp_dig, exp_adj, exp_pos,
  )
  r
}

///|
/// The fraction + exponent part of AbstractParser.parseFloat (upstream m2/en
/// blocks). Carries the integer-part state.
fn SvgParseState::parse_float_fraction(
  self : SvgParseState,
  mant0 : Int32,
  mant_dig0 : Int32,
  mant_pos0 : Bool,
  mant_read0 : Bool,
  exp0 : Int32,
  exp_dig0 : Int32,
  exp_adj0 : Int32,
  exp_pos0 : Bool,
) -> Double raise SvgError {
  let mut mant = mant0
  let mut mant_dig = mant_dig0
  let mant_pos = mant_pos0
  let mant_read = mant_read0
  let exp = exp0
  let exp_dig = exp_dig0
  let mut exp_adj = exp_adj0
  let exp_pos = exp_pos0
  let dot = '.'.to_int()
  let zero = '0'.to_int()
  let nine = '9'.to_int()
  if self.current == dot {
    self.advance()
    if self.current >= zero && self.current <= nine {
      // upstream case '0' with mantDig == 0: consume the fraction zero run,
      // decrementing expAdj per zero.
      if self.current == zero && mant_dig == 0 {
        let mut done = false
        let mut to_digits = false
        let mut stop = false
        while !done {
          self.advance()
          exp_adj = exp_adj - 1
          let c = self.current
          if c >= '1'.to_int() && c <= nine {
            done = true
            to_digits = true
          } else {
            if !mant_read {
              return 0.0
            }
            done = true
            stop = true
          }
        }
        if stop {
          let r = self.parse_float_exponent(
            mant, mant_dig, mant_pos, exp, exp_dig, exp_adj, exp_pos,
          )
          return r
        }
        if to_digits {
          // digit loop with expAdj-- per accepted digit.
          let mut cont = true
          while cont {
            if mant_dig < 9 {
              mant_dig = mant_dig + 1
              mant = mant * 10 + (self.current - zero)
              exp_adj = exp_adj - 1
            }
            self.advance()
            let c = self.current
            cont = c >= zero && c <= nine
          }
          let r = self.parse_float_exponent(
            mant, mant_dig, mant_pos, exp, exp_dig, exp_adj, exp_pos,
          )
          return r
        }
      }
      let mut cont = true
      while cont {
        if mant_dig < 9 {
          mant_dig = mant_dig + 1
          mant = mant * 10 + (self.current - zero)
          exp_adj = exp_adj - 1
        }
        self.advance()
        let c = self.current
        cont = c >= zero && c <= nine
      }
    } else {
      // upstream default/'e'/'E' branch: needs mantRead.
      if !mant_read {
        raise EUnexpectedChar(
          line=self.reader.get_line(),
          col=self.reader.get_column(),
          cur=self.current,
        )
      }
      let r = self.parse_float_exponent(
        mant, mant_dig, mant_pos, exp, exp_dig, exp_adj, exp_pos,
      )
      return r
    }
  }
  let r = self.parse_float_exponent(
    mant, mant_dig, mant_pos, exp, exp_dig, exp_adj, exp_pos,
  )
  r
}

///|
/// The exponent part (upstream 'e'/'E' switch + en block).
fn SvgParseState::parse_float_exponent(
  self : SvgParseState,
  mant : Int32,
  _mant_dig : Int32,
  mant_pos : Bool,
  exp0 : Int32,
  exp_dig0 : Int32,
  exp_adj : Int32,
  exp_pos0 : Bool,
) -> Double raise SvgError {
  let mut exp = exp0
  let mut exp_dig = exp_dig0
  let mut exp_pos = exp_pos0
  let zero = '0'.to_int()
  let nine = '9'.to_int()
  if self.current == 'e'.to_int() || self.current == 'E'.to_int() {
    self.advance()
    if self.current == '-'.to_int() {
      exp_pos = false
      self.advance()
    } else if self.current == '+'.to_int() {
      self.advance()
    }
    if self.current < zero || self.current > nine {
      raise EUnexpectedChar(
        line=self.reader.get_line(),
        col=self.reader.get_column(),
        cur=self.current,
      )
    }
    // upstream case '0': consume the leading zero run first.
    if self.current == zero {
      let mut done = false
      let mut to_digits = false
      while !done {
        self.advance()
        let c = self.current
        if c >= '1'.to_int() && c <= nine {
          done = true
          to_digits = true
        } else {
          done = true
        }
      }
      if to_digits {
        let mut cont = true
        while cont {
          if exp_dig < 3 {
            exp_dig = exp_dig + 1
            exp = exp * 10 + (self.current - zero)
          }
          self.advance()
          let c = self.current
          cont = c >= zero && c <= nine
        }
      }
    } else {
      let mut cont = true
      while cont {
        if exp_dig < 3 {
          exp_dig = exp_dig + 1
          exp = exp * 10 + (self.current - zero)
        }
        self.advance()
        let c = self.current
        cont = c >= zero && c <= nine
      }
    }
  }
  if !exp_pos {
    exp = -exp
  }
  exp = exp + exp_adj
  let mant2 = if mant_pos { mant } else { -mant }
  build_float(mant2, exp)
}

///|
/// AbstractParser.buildFloat L456: clamp + mantissa/exponent composition with
/// the pow10 double table (Math.pow(10, i) mirror) and the mant >= 2^26
/// round-up.
pub fn build_float(mant : Int32, exp : Int32) -> Double {
  if exp < -125 || mant == 0 {
    return 0.0
  }
  if exp >= 128 {
    return if mant > 0 { 1.0 / 0.0 } else { -1.0 / 0.0 }
  }
  if exp == 0 {
    return mant.to_double()
  }
  let mut m = mant.to_double()
  if mant >= 1 << 26 {
    m = m + 1.0 // round up trailing bits if they will be dropped.
  }
  if exp > 0 {
    m * pow10(exp)
  } else {
    m / pow10(-exp)
  }
}

///|
/// The upstream pow10 double table (Math.pow(10, i), i in 0..127).
fn pow10(n : Int32) -> Double {
  let mut r = 1.0
  let mut i = 0
  while i < n {
    r = r * 10.0
    i = i + 1
  }
  r
}
