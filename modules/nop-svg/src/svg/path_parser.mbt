// Path `d` attribute parser — upstream parse/SVGPathParser.java (960L) mirror
// (the only nop import there, io.nop.svg.model.SVGPath, is the AWT facade =
// host; the handler face is AWTPathProducer's event contract). Z/z closepath,
// implicit command repetition via skipCommaSpaces2 expectNumber, relative/
// absolute event pairs, arc flags restricted to '0'/'1', and the trailing-
// garbage ERR_SVG_PARSE_PATH_NOT_END guard are all mirrored.

///|
/// AWTPathProducer event contract (portable face of the producer).
pub(open) trait PathHandler {
  fn start_path(self : Self) -> Unit
  fn end_path(self : Self) -> Unit
  fn moveto_rel(self : Self, x : Double, y : Double) -> Unit
  fn moveto_abs(self : Self, x : Double, y : Double) -> Unit
  fn lineto_rel(self : Self, x : Double, y : Double) -> Unit
  fn lineto_abs(self : Self, x : Double, y : Double) -> Unit
  fn lineto_horizontal_rel(self : Self, x : Double) -> Unit
  fn lineto_horizontal_abs(self : Self, x : Double) -> Unit
  fn lineto_vertical_rel(self : Self, y : Double) -> Unit
  fn lineto_vertical_abs(self : Self, y : Double) -> Unit
  fn curveto_cubic_rel(
    self : Self,
    x1 : Double,
    y1 : Double,
    x2 : Double,
    y2 : Double,
    x : Double,
    y : Double,
  ) -> Unit
  fn curveto_cubic_abs(
    self : Self,
    x1 : Double,
    y1 : Double,
    x2 : Double,
    y2 : Double,
    x : Double,
    y : Double,
  ) -> Unit
  fn curveto_cubic_smooth_rel(
    self : Self,
    x2 : Double,
    y2 : Double,
    x : Double,
    y : Double,
  ) -> Unit
  fn curveto_cubic_smooth_abs(
    self : Self,
    x2 : Double,
    y2 : Double,
    x : Double,
    y : Double,
  ) -> Unit
  fn curveto_quadratic_rel(
    self : Self,
    x1 : Double,
    y1 : Double,
    x : Double,
    y : Double,
  ) -> Unit
  fn curveto_quadratic_abs(
    self : Self,
    x1 : Double,
    y1 : Double,
    x : Double,
    y : Double,
  ) -> Unit
  fn curveto_quadratic_smooth_rel(self : Self, x : Double, y : Double) -> Unit
  fn curveto_quadratic_smooth_abs(self : Self, x : Double, y : Double) -> Unit
  fn arc_rel(
    self : Self,
    rx : Double,
    ry : Double,
    x_axis_rotation : Double,
    large_arc_flag : Bool,
    sweep_flag : Bool,
    x : Double,
    y : Double,
  ) -> Unit
  fn arc_abs(
    self : Self,
    rx : Double,
    ry : Double,
    x_axis_rotation : Double,
    large_arc_flag : Bool,
    sweep_flag : Bool,
    x : Double,
    y : Double,
  ) -> Unit
  fn close_path(self : Self) -> Unit
}

///|
/// Parse a path `d` value, driving the handler events.
pub fn parse_path_to(d : String, handler : &PathHandler) -> Unit raise SvgError {
  let st = SvgParseState::make(d)
  path_do_parse(st, handler)
}

///|
/// Parse a path `d` value into absolute-form path data.
pub fn parse_path(d : String) -> SvgPathData raise SvgError {
  let b = PathDataBuilder::make()
  parse_path_to(d, b)
  b.build()
}

///|
/// PathDataBuilder as the default handler — the fully-qualified inherent
/// calls avoid shadowing recursion inside the trait impl.
pub impl PathHandler for PathDataBuilder with fn start_path(_self) {

}

///|
pub impl PathHandler for PathDataBuilder with fn end_path(_self) {

}

///|
pub impl PathHandler for PathDataBuilder with fn moveto_rel(self, x, y) {
  PathDataBuilder::moveto_rel(self, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn moveto_abs(self, x, y) {
  PathDataBuilder::moveto_abs(self, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn lineto_rel(self, x, y) {
  PathDataBuilder::lineto_rel(self, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn lineto_abs(self, x, y) {
  PathDataBuilder::lineto_abs(self, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn lineto_horizontal_rel(self, x) {
  PathDataBuilder::lineto_horizontal_rel(self, x)
}

///|
pub impl PathHandler for PathDataBuilder with fn lineto_horizontal_abs(self, x) {
  PathDataBuilder::lineto_horizontal_abs(self, x)
}

///|
pub impl PathHandler for PathDataBuilder with fn lineto_vertical_rel(self, y) {
  PathDataBuilder::lineto_vertical_rel(self, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn lineto_vertical_abs(self, y) {
  PathDataBuilder::lineto_vertical_abs(self, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn curveto_cubic_rel(
  self,
  x1,
  y1,
  x2,
  y2,
  x,
  y,
) {
  PathDataBuilder::curveto_cubic_rel(self, x1, y1, x2, y2, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn curveto_cubic_abs(
  self,
  x1,
  y1,
  x2,
  y2,
  x,
  y,
) {
  PathDataBuilder::curveto_cubic_abs(self, x1, y1, x2, y2, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn curveto_cubic_smooth_rel(
  self,
  x2,
  y2,
  x,
  y,
) {
  PathDataBuilder::curveto_cubic_smooth_rel(self, x2, y2, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn curveto_cubic_smooth_abs(
  self,
  x2,
  y2,
  x,
  y,
) {
  PathDataBuilder::curveto_cubic_smooth_abs(self, x2, y2, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn curveto_quadratic_rel(
  self,
  x1,
  y1,
  x,
  y,
) {
  PathDataBuilder::curveto_quadratic_rel(self, x1, y1, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn curveto_quadratic_abs(
  self,
  x1,
  y1,
  x,
  y,
) {
  PathDataBuilder::curveto_quadratic_abs(self, x1, y1, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn curveto_quadratic_smooth_rel(
  self,
  x,
  y,
) {
  PathDataBuilder::curveto_quadratic_smooth_rel(self, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn curveto_quadratic_smooth_abs(
  self,
  x,
  y,
) {
  PathDataBuilder::curveto_quadratic_smooth_abs(self, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn arc_rel(
  self,
  rx,
  ry,
  ang,
  laf,
  sf,
  x,
  y,
) {
  PathDataBuilder::arc_to_disposition(
    self,
    rx,
    ry,
    ang,
    laf,
    sf,
    self.current_x + x,
    self.current_y + y,
  )
}

///|
pub impl PathHandler for PathDataBuilder with fn arc_abs(
  self,
  rx,
  ry,
  ang,
  laf,
  sf,
  x,
  y,
) {
  PathDataBuilder::arc_to_disposition(self, rx, ry, ang, laf, sf, x, y)
}

///|
pub impl PathHandler for PathDataBuilder with fn close_path(self) {
  PathDataBuilder::close_path(self)
}

///|
/// SVGPath.arcTo L117 construction semantics via the guards (zero radii ->
/// lineTo; identical endpoints -> omit; else record the SEG_ARCTO parameters).
fn PathDataBuilder::arc_to_disposition(
  self : PathDataBuilder,
  rx : Double,
  ry : Double,
  angle : Double,
  large_arc : Bool,
  sweep : Bool,
  x : Double,
  y : Double,
) -> Unit {
  match arc_to_guards(rx, ry, self.current_x, self.current_y, x, y) {
    DegenerateLine => PathDataBuilder::lineto_abs(self, x, y)
    Omitted => ()
    FullArc => {
      self.x_center = x
      self.y_center = y
      self.current_x = x
      self.current_y = y
      self.segs.push(ArcTo(rx~, ry~, angle~, large_arc~, sweep~, x~, y~))
    }
  }
}

///|
fn path_do_parse(
  st : SvgParseState,
  handler : &PathHandler,
) -> Unit raise SvgError {
  handler.start_path()
  // upstream doParse: `current = reader.read()` seeds the loop.
  st.init()
  let mut looping = true
  while looping {
    let c = st.current
    if c == 0x0D || c == 0x0A || c == 0x20 || c == 0x09 {
      st.advance()
    } else if c == 'z'.to_int() || c == 'Z'.to_int() {
      st.advance()
      handler.close_path()
    } else if c == 'm'.to_int() {
      parse_m(st, handler)
    } else if c == 'M'.to_int() {
      parse_m_abs(st, handler)
    } else if c == 'l'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_lineto(st, handler, false, true)
    } else if c == 'L'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_lineto(st, handler, true, true)
    } else if c == 'h'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_h(st, handler, false)
    } else if c == 'H'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_h(st, handler, true)
    } else if c == 'v'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_v(st, handler, false)
    } else if c == 'V'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_v(st, handler, true)
    } else if c == 'c'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_c(st, handler, false)
    } else if c == 'C'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_c(st, handler, true)
    } else if c == 'q'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_q(st, handler, false)
    } else if c == 'Q'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_q(st, handler, true)
    } else if c == 's'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_s(st, handler, false)
    } else if c == 'S'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_s(st, handler, true)
    } else if c == 't'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_t(st, handler, false)
    } else if c == 'T'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_t(st, handler, true)
    } else if c == 'a'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_a(st, handler, false)
    } else if c == 'A'.to_int() {
      st.advance()
      st.skip_spaces()
      parse_a(st, handler, true)
    } else if c == -1 {
      looping = false
    } else {
      // upstream default: reportUnexpected then continue the loop — the raise
      // propagates here (fail-loud projection of the same error).
      report_unexpected_char(st)
      looping = false
    }
  }
  st.skip_spaces()
  if st.current != -1 {
    raise EPathNotEnd(line=st.reader.get_line(), col=st.reader.get_column())
  }
  handler.end_path()
}

///|
/// Number-start test for the implicit-repetition loops (upstream switch over
/// '+' '-' '.' '0'-'9').
fn is_number_start(c : Int32) -> Bool {
  c == '+'.to_int() ||
  c == '-'.to_int() ||
  c == '.'.to_int() ||
  (c >= '0'.to_int() && c <= '9'.to_int())
}

///|
/// _parsel/_parseL with expectNumber (implicit lineto repetition). The flag
/// only tolerates a first-iteration non-number when the command header was
/// reached WITHOUT a separator (moveto -> implicit lineto chaining).
fn parse_lineto(
  st : SvgParseState,
  handler : &PathHandler,
  abs : Bool,
  expect_number0 : Bool,
) -> Unit raise SvgError {
  let mut expect_number = expect_number0
  while true {
    if !is_number_start(st.current) {
      if expect_number {
        report_unexpected_char(st)
      }
      return
    }
    let x = st.parse_float()
    st.skip_comma_spaces()
    let y = st.parse_float()
    if abs {
      handler.lineto_abs(x, y)
    } else {
      handler.lineto_rel(x, y)
    }
    expect_number = st.skip_comma_spaces2()
  }
}

///|
/// parsem — relative moveto; the remainder chains into implicit relative
/// lineto with the separator-derived expectNumber (upstream L87-L98).
fn parse_m(st : SvgParseState, handler : &PathHandler) -> Unit raise SvgError {
  st.advance()
  st.skip_spaces()
  let x = st.parse_float()
  st.skip_comma_spaces()
  let y = st.parse_float()
  handler.moveto_rel(x, y)
  let expect_number = st.skip_comma_spaces2()
  parse_lineto(st, handler, false, expect_number)
}

///|
/// parseM — absolute moveto + implicit absolute lineto chaining.
fn parse_m_abs(
  st : SvgParseState,
  handler : &PathHandler,
) -> Unit raise SvgError {
  st.advance()
  st.skip_spaces()
  let x = st.parse_float()
  st.skip_comma_spaces()
  let y = st.parse_float()
  handler.moveto_abs(x, y)
  let expect_number = st.skip_comma_spaces2()
  parse_lineto(st, handler, true, expect_number)
}

///|
/// parseh/parseH — implicit horizontal-lineto repetition.
fn parse_h(
  st : SvgParseState,
  handler : &PathHandler,
  abs : Bool,
) -> Unit raise SvgError {
  let mut expect_number = true
  while true {
    if !is_number_start(st.current) {
      if expect_number {
        report_unexpected_char(st)
      }
      return
    }
    let x = st.parse_float()
    if abs {
      handler.lineto_horizontal_abs(x)
    } else {
      handler.lineto_horizontal_rel(x)
    }
    expect_number = st.skip_comma_spaces2()
  }
}

///|
/// parsev/parseV.
fn parse_v(
  st : SvgParseState,
  handler : &PathHandler,
  abs : Bool,
) -> Unit raise SvgError {
  let mut expect_number = true
  while true {
    if !is_number_start(st.current) {
      if expect_number {
        report_unexpected_char(st)
      }
      return
    }
    let y = st.parse_float()
    if abs {
      handler.lineto_vertical_abs(y)
    } else {
      handler.lineto_vertical_rel(y)
    }
    expect_number = st.skip_comma_spaces2()
  }
}

///|
/// parsec/parseC — cubic curveto.
fn parse_c(
  st : SvgParseState,
  handler : &PathHandler,
  abs : Bool,
) -> Unit raise SvgError {
  let mut expect_number = true
  while true {
    if !is_number_start(st.current) {
      if expect_number {
        report_unexpected_char(st)
      }
      return
    }
    let x1 = st.parse_float()
    st.skip_comma_spaces()
    let y1 = st.parse_float()
    st.skip_comma_spaces()
    let x2 = st.parse_float()
    st.skip_comma_spaces()
    let y2 = st.parse_float()
    st.skip_comma_spaces()
    let x = st.parse_float()
    st.skip_comma_spaces()
    let y = st.parse_float()
    if abs {
      handler.curveto_cubic_abs(x1, y1, x2, y2, x, y)
    } else {
      handler.curveto_cubic_rel(x1, y1, x2, y2, x, y)
    }
    expect_number = st.skip_comma_spaces2()
  }
}

///|
/// parseq/parseQ — quadratic curveto.
fn parse_q(
  st : SvgParseState,
  handler : &PathHandler,
  abs : Bool,
) -> Unit raise SvgError {
  let mut expect_number = true
  while true {
    if !is_number_start(st.current) {
      if expect_number {
        report_unexpected_char(st)
      }
      return
    }
    let x1 = st.parse_float()
    st.skip_comma_spaces()
    let y1 = st.parse_float()
    st.skip_comma_spaces()
    let x = st.parse_float()
    st.skip_comma_spaces()
    let y = st.parse_float()
    if abs {
      handler.curveto_quadratic_abs(x1, y1, x, y)
    } else {
      handler.curveto_quadratic_rel(x1, y1, x, y)
    }
    expect_number = st.skip_comma_spaces2()
  }
}

///|
/// parses/parseS — smooth cubic curveto.
fn parse_s(
  st : SvgParseState,
  handler : &PathHandler,
  abs : Bool,
) -> Unit raise SvgError {
  let mut expect_number = true
  while true {
    if !is_number_start(st.current) {
      if expect_number {
        report_unexpected_char(st)
      }
      return
    }
    let x2 = st.parse_float()
    st.skip_comma_spaces()
    let y2 = st.parse_float()
    st.skip_comma_spaces()
    let x = st.parse_float()
    st.skip_comma_spaces()
    let y = st.parse_float()
    if abs {
      handler.curveto_cubic_smooth_abs(x2, y2, x, y)
    } else {
      handler.curveto_cubic_smooth_rel(x2, y2, x, y)
    }
    expect_number = st.skip_comma_spaces2()
  }
}

///|
/// parset/parseT — smooth quadratic curveto.
fn parse_t(
  st : SvgParseState,
  handler : &PathHandler,
  abs : Bool,
) -> Unit raise SvgError {
  let mut expect_number = true
  while true {
    if !is_number_start(st.current) {
      if expect_number {
        report_unexpected_char(st)
      }
      return
    }
    let x = st.parse_float()
    st.skip_comma_spaces()
    let y = st.parse_float()
    if abs {
      handler.curveto_quadratic_smooth_abs(x, y)
    } else {
      handler.curveto_quadratic_smooth_rel(x, y)
    }
    expect_number = st.skip_comma_spaces2()
  }
}

///|
/// Arc flag: restricted to '0'/'1' (upstream arc flag switch), else
/// reportUnexpected (which raises — the fail-loud projection).
fn parse_arc_flag(st : SvgParseState) -> Bool raise SvgError {
  if st.current == '0'.to_int() {
    st.advance()
    return false
  }
  if st.current == '1'.to_int() {
    st.advance()
    return true
  }
  report_unexpected_char(st)
  false
}

///|
/// parsea/parseA — elliptical arc: rx ry x-axis-rotation laf sf x y.
fn parse_a(
  st : SvgParseState,
  handler : &PathHandler,
  abs : Bool,
) -> Unit raise SvgError {
  let mut expect_number = true
  while true {
    if !is_number_start(st.current) {
      if expect_number {
        report_unexpected_char(st)
      }
      return
    }
    let rx = st.parse_float()
    st.skip_comma_spaces()
    let ry = st.parse_float()
    st.skip_comma_spaces()
    let ax = st.parse_float()
    st.skip_comma_spaces()
    let laf = parse_arc_flag(st)
    st.skip_comma_spaces()
    let sf = parse_arc_flag(st)
    st.skip_comma_spaces()
    let x = st.parse_float()
    st.skip_comma_spaces()
    let y = st.parse_float()
    if abs {
      handler.arc_abs(rx, ry, ax, laf, sf, x, y)
    } else {
      handler.arc_rel(rx, ry, ax, laf, sf, x, y)
    }
    expect_number = st.skip_comma_spaces2()
  }
}
