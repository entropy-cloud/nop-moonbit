// SVGTransformParser (upstream parse/SVGTransformParser.java, 471L; zero
// io.nop import) + the TransformListHandler callback face (upstream
// parse/TransformListHandler.java L29, default methods -> trait) + the
// TransformCollector handler mirroring SVGTransform accumulation.
//
// Faithful upstream quirk (SVGTransformParser.java L227/L317/L375): the
// single-form branches `case ')': handler.rotate(theta); return;` do NOT
// consume the ')', so the doParse loop reads it next, hits the default case
// and raises ERR_SVG_PARSE_UNEXPECTED_CHAR. Upstream therefore FAILS on
// `rotate(90)` / `translate(5)` / `scale(2)` single forms — mirrored here
// exactly (see module README key findings).

///|
/// TransformListHandler.java L29 — transform parse events. Upstream default
/// methods become required trait methods (caller-facing contract).
pub(open) trait TransformListHandler {
  fn start_transform_list(self : Self) -> Unit
  fn end_transform_list(self : Self) -> Unit
  fn matrix(
    self : Self,
    a : Double,
    b : Double,
    c : Double,
    d : Double,
    e : Double,
    f : Double,
  ) -> Unit
  fn rotate(self : Self, theta : Double) -> Unit
  fn rotate_about(self : Self, theta : Double, cx : Double, cy : Double) -> Unit
  fn translate(self : Self, tx : Double) -> Unit
  fn translate_xy(self : Self, tx : Double, ty : Double) -> Unit
  fn scale(self : Self, sx : Double) -> Unit
  fn scale_xy(self : Self, sx : Double, sy : Double) -> Unit
  fn skew_x(self : Self, skx : Double) -> Unit
  fn skew_y(self : Self, sky : Double) -> Unit
}

///|
/// SVGTransform handler mirror: accumulates parsed transforms by
/// concatenation into a Matrix (AWT AffineTransform carrier = host projection,
/// Closed Adjudication (a)).
pub struct TransformCollector {
  mut matrix : Matrix
}

///|
pub fn TransformCollector::make() -> TransformCollector {
  { matrix: Matrix::identity(), }
}

///|
fn TransformCollector::concat(self : TransformCollector, m : Matrix) -> Unit {
  self.matrix = self.matrix.concatenate(m)
}

///|
/// SVGTransform.parse L65 mirror: parse and accumulate into a Matrix.
pub fn parse_transform(s : String) -> Matrix raise SvgError {
  let th = TransformCollector::make()
  parse_transform_to(s, th)
  th.matrix
}

///|
/// Parse a transform attribute value, driving the handler events.
pub fn parse_transform_to(
  s : String,
  handler : &TransformListHandler,
) -> Unit raise SvgError {
  let st = SvgParseState::make(s)
  // upstream doParse seeds `current` at its loop head — the single read.
  transform_do_parse(st, handler)
}

///|
fn transform_do_parse(
  st : SvgParseState,
  handler : &TransformListHandler,
) -> Unit raise SvgError {
  handler.start_transform_list()
  while true {
    st.advance()
    let c = st.current
    if c == -1 {
      break
    }
    if c == 0x0D || c == 0x0A || c == 0x20 || c == 0x09 || c == ','.to_int() {
      continue
    }
    if c == 'm'.to_int() {
      parse_matrix(st, handler)
    } else if c == 'r'.to_int() {
      parse_rotate(st, handler)
    } else if c == 't'.to_int() {
      parse_translate(st, handler)
    } else if c == 's'.to_int() {
      st.advance()
      if st.current == 'c'.to_int() {
        parse_scale(st, handler)
      } else if st.current == 'k'.to_int() {
        parse_skew(st, handler)
      } else {
        report_unexpected_char(st)
        skip_transform(st)
      }
    } else {
      report_unexpected_char(st)
      skip_transform(st)
    }
  }
  st.skip_spaces()
  if st.current != -1 {
    raise ETransformNotEnd(
      line=st.reader.get_line(),
      col=st.reader.get_column(),
      cur=st.current,
    )
  }
  handler.end_transform_list()
}

///|
/// AbstractParser error helpers.
fn report_unexpected_char(st : SvgParseState) -> Unit raise SvgError {
  raise EUnexpectedChar(
    line=st.reader.get_line(),
    col=st.reader.get_column(),
    cur=st.current,
  )
}

///|
fn report_expected_char(
  st : SvgParseState,
  expected : Int32,
) -> Unit raise SvgError {
  raise EExpectedChar(
    line=st.reader.get_line(),
    col=st.reader.get_column(),
    expected~,
    cur=st.current,
  )
}

///|
/// SVGTransformParser.skipTransform L448: skip until ')' (or EOF).
fn skip_transform(st : SvgParseState) -> Unit {
  while true {
    st.advance()
    if st.current == ')'.to_int() || st.current == -1 {
      break
    }
  }
}

///|
/// Expect a literal char (given as charcode); on mismatch report +
/// skipTransform + return false (mirrors each upstream
/// `if (current != X) { report; skipTransform; return; }` word_ok).
fn expect_char(st : SvgParseState, expected : Int32) -> Bool raise SvgError {
  if st.current != expected {
    report_expected_char(st, expected)
    skip_transform(st)
    return false
  }
  st.advance()
  true
}

///|
/// The per-letter word spelling checks of parseMatrix/parseRotate/... mirrored
/// one expect at a time (upstream has no word scan — each letter is its own
/// word_ok with its own ARG_EXPECTED).
fn skip_word(st : SvgParseState, word : String) -> Bool raise SvgError {
  let mut i = 0
  while i < word.length() {
    let code = match word.get_char(i) {
      Some(ch) => ch.to_int()
      None => -1
    }
    let ok = expect_char(st, code)
    if !ok {
      return false
    }
    i = i + 1
  }
  true
}

///|
/// 'matrix' — 'm' dispatched by doParse.
fn parse_matrix(
  st : SvgParseState,
  handler : &TransformListHandler,
) -> Unit raise SvgError {
  st.advance()
  let word_ok = skip_word(st, "atrix")
  if !word_ok {
    return
  }
  st.skip_spaces()
  if !expect_char(st, '('.to_int()) {
    return
  }
  st.skip_spaces()
  let a = st.parse_float()
  st.skip_comma_spaces()
  let b = st.parse_float()
  st.skip_comma_spaces()
  let c = st.parse_float()
  st.skip_comma_spaces()
  let d = st.parse_float()
  st.skip_comma_spaces()
  let e = st.parse_float()
  st.skip_comma_spaces()
  let f = st.parse_float()
  st.skip_spaces()
  if !expect_char(st, ')'.to_int()) {
    return
  }
  handler.matrix(a, b, c, d, e, f)
}

///|
/// 'rotate' — theta; ')' -> rotate(theta) WITHOUT consuming (upstream L227);
/// otherwise ',' + cx cy -> rotate(theta, cx, cy).
fn parse_rotate(
  st : SvgParseState,
  handler : &TransformListHandler,
) -> Unit raise SvgError {
  st.advance()
  let word_ok = skip_word(st, "otate")
  if !word_ok {
    return
  }
  st.skip_spaces()
  if !expect_char(st, '('.to_int()) {
    return
  }
  st.skip_spaces()
  let theta = st.parse_float()
  st.skip_spaces()
  if st.current == ')'.to_int() {
    handler.rotate(theta)
    return
  }
  if st.current == ','.to_int() {
    st.advance()
    st.skip_spaces()
  }
  let cx = st.parse_float()
  st.skip_comma_spaces()
  let cy = st.parse_float()
  st.skip_spaces()
  if !expect_char(st, ')'.to_int()) {
    return
  }
  handler.rotate_about(theta, cx, cy)
}

///|
/// 'translate' — tx; ')' -> translate(tx) WITHOUT consuming (upstream L317);
/// otherwise ',' + tx ty.
fn parse_translate(
  st : SvgParseState,
  handler : &TransformListHandler,
) -> Unit raise SvgError {
  st.advance()
  let word_ok = skip_word(st, "ranslate")
  if !word_ok {
    return
  }
  st.skip_spaces()
  if !expect_char(st, '('.to_int()) {
    return
  }
  st.skip_spaces()
  let tx = st.parse_float()
  st.skip_spaces()
  if st.current == ')'.to_int() {
    handler.translate(tx)
    return
  }
  if st.current == ','.to_int() {
    st.advance()
    st.skip_spaces()
  }
  let ty = st.parse_float()
  st.skip_spaces()
  if !expect_char(st, ')'.to_int()) {
    return
  }
  handler.translate_xy(tx, ty)
}

///|
/// 'scale' — sx; ')' -> scale(sx) WITHOUT consuming (upstream L375);
/// otherwise ',' + sx sy.
fn parse_scale(
  st : SvgParseState,
  handler : &TransformListHandler,
) -> Unit raise SvgError {
  st.advance()
  let word_ok = skip_word(st, "ale")
  if !word_ok {
    return
  }
  st.skip_spaces()
  if !expect_char(st, '('.to_int()) {
    return
  }
  st.skip_spaces()
  let sx = st.parse_float()
  st.skip_spaces()
  if st.current == ')'.to_int() {
    handler.scale(sx)
    return
  }
  if st.current == ','.to_int() {
    st.advance()
    st.skip_spaces()
  }
  let sy = st.parse_float()
  st.skip_spaces()
  if !expect_char(st, ')'.to_int()) {
    return
  }
  handler.scale_xy(sx, sy)
}

///|
/// 'skewX'/'skewY'.
fn parse_skew(
  st : SvgParseState,
  handler : &TransformListHandler,
) -> Unit raise SvgError {
  st.advance()
  let word_ok = skip_word(st, "ew")
  if !word_ok {
    return
  }
  let mut is_skew_x = false
  if st.current == 'X'.to_int() {
    is_skew_x = true
    st.advance()
  } else if st.current == 'Y'.to_int() {
    st.advance()
  } else {
    report_expected_char(st, 'X'.to_int())
    skip_transform(st)
    return
  }
  st.skip_spaces()
  if !expect_char(st, '('.to_int()) {
    return
  }
  st.skip_spaces()
  let sk = st.parse_float()
  st.skip_spaces()
  if !expect_char(st, ')'.to_int()) {
    return
  }
  if is_skew_x {
    handler.skew_x(sk)
  } else {
    handler.skew_y(sk)
  }
}

///|
/// TransformListHandler impl — SVGTransform accumulation semantics
/// (SVGTransform.java L96-L155: every event concatenates its op matrix).
pub impl TransformListHandler for TransformCollector with fn start_transform_list(
  self,
) {
  self.matrix = Matrix::identity()
}

///|
pub impl TransformListHandler for TransformCollector with fn end_transform_list(
  _self,
) {

}

///|
pub impl TransformListHandler for TransformCollector with fn matrix(
  self,
  a,
  b,
  c,
  d,
  e,
  f,
) {
  self.concat(Matrix::make(a, b, c, d, e, f))
}

///|
pub impl TransformListHandler for TransformCollector with fn rotate(self, theta) {
  self.concat(Matrix::identity().rotate(theta))
}

///|
pub impl TransformListHandler for TransformCollector with fn rotate_about(
  self,
  theta,
  cx,
  cy,
) {
  self.concat(Matrix::identity().rotate_about(theta, cx, cy))
}

///|
pub impl TransformListHandler for TransformCollector with fn translate(self, tx) {
  self.concat(Matrix::identity().translate(tx, 0.0))
}

///|
pub impl TransformListHandler for TransformCollector with fn translate_xy(
  self,
  tx,
  ty,
) {
  self.concat(Matrix::identity().translate(tx, ty))
}

///|
pub impl TransformListHandler for TransformCollector with fn scale(self, sx) {
  self.concat(Matrix::identity().scale(sx, sx))
}

///|
pub impl TransformListHandler for TransformCollector with fn scale_xy(
  self,
  sx,
  sy,
) {
  self.concat(Matrix::identity().scale(sx, sy))
}

///|
pub impl TransformListHandler for TransformCollector with fn skew_x(self, skx) {
  self.concat(Matrix::identity().skew_x(skx))
}

///|
pub impl TransformListHandler for TransformCollector with fn skew_y(self, sky) {
  self.concat(Matrix::identity().skew_y(sky))
}
