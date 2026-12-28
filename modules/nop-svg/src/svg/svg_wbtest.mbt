// WI28 nop-svg tests — per-face vectors against upstream semantics
// (path@commit 5b0e96ca2489a6df411fd9bd87d782e1d67149e2).

///|
fn approx(x : Double, y : Double) -> Bool {
  (x - y).abs() < 0.000001
}

///|
fn approx4(x : Double, y : Double) -> Bool {
  (x - y).abs() < 0.0001
}

///|
/// Result-like Outcome carrier (Result 出口 lint 先例——测试面 enum 承载).
#derive(Eq, Debug)
priv enum ERes {
  ROk
  RErr(SvgError)
}

///|
fn res_of(f : () -> Unit raise SvgError) -> ERes {
  f() catch {
    err => return RErr(err)
  }
  ROk
}

///|
fn res_of_matrix(m : Matrix) -> ERes {
  let _ = m.invert() catch { err => return RErr(err) }
  ROk
}

///|
fn assert_matrix(
  m : Matrix,
  a : Double,
  b : Double,
  c : Double,
  d : Double,
  e : Double,
  f : Double,
) -> Bool {
  approx(m.a, a) &&
  approx(m.b, b) &&
  approx(m.c, c) &&
  approx(m.d, d) &&
  approx(m.e, e) &&
  approx(m.f, f)
}

// ---- matrix math (SVGTransform.java L108/L123 + AffineTransform semantics)

///|
test "matrix: identity + translate single form (SVGTransform.translate L123 tx -> ty=0)" {
  let m = Matrix::identity().translate(10.0, 0.0)
  assert_true(assert_matrix(m, 1.0, 0.0, 0.0, 1.0, 10.0, 0.0))
  let p = m.transform_point(5.0, 7.0)
  assert_true(approx(p.0, 15.0) && approx(p.1, 7.0))
}

///|
test "matrix: rotate 90 degrees (SVGTransform.rotate L108 toRadians)" {
  let m = Matrix::identity().rotate(90.0)
  assert_true(assert_matrix(m, 0.0, 1.0, -1.0, 0.0, 0.0, 0.0))
  let p = m.transform_point(1.0, 0.0)
  assert_true(approx(p.0, 0.0) && approx(p.1, 1.0))
}

///|
test "matrix: rotate about center = translate*rotate*translate-back" {
  // rotate(90, 10, 20): point (20, 20) -> (0, 30); (10,20) fixed.
  let m = Matrix::identity().rotate_about(90.0, 10.0, 20.0)
  let p = m.transform_point(20.0, 20.0)
  assert_true(approx(p.0, 10.0) && approx(p.1, 30.0))
  let q = m.transform_point(10.0, 20.0)
  assert_true(approx(q.0, 10.0) && approx(q.1, 20.0))
}

///|
test "matrix: multiply/concatenate AWT order — appended applies first" {
  // concatenate(T) then point: T first, then accumulated.
  let m = Matrix::identity().translate(10.0, 0.0).scale(2.0, 2.0)
  // scale applies first: (1,1) -> (2,2) -> translate -> (12,2)
  let p = m.transform_point(1.0, 1.0)
  assert_true(approx(p.0, 12.0) && approx(p.1, 2.0))
  // matrix product form: A * B
  let prod = Matrix::multiply(
    Matrix::make(1.0, 0.0, 0.0, 1.0, 10.0, 0.0),
    Matrix::make(2.0, 0.0, 0.0, 2.0, 0.0, 0.0),
  )
  assert_true(assert_matrix(prod, 2.0, 0.0, 0.0, 2.0, 10.0, 0.0))
}

///|
test "matrix: invert + roundtrip (AffineTransform.invert formula)" {
  let m = Matrix::make(2.0, 0.0, 0.0, 4.0, 10.0, 20.0)
  let inv = m.invert()
  let p = m.transform_point(3.0, 5.0)
  let q = inv.transform_point(p.0, p.1)
  assert_true(approx(q.0, 3.0) && approx(q.1, 5.0))
  // pure translation inverse
  let t = Matrix::identity().translate(7.0, -3.0)
  let ti = t.invert()
  assert_true(assert_matrix(ti, 1.0, 0.0, 0.0, 1.0, -7.0, 3.0))
}

///|
test "matrix: invert singular -> ERR_SVG_MATRIX_INVERT_FAIL" {
  let m = Matrix::make(1.0, 2.0, 2.0, 4.0, 0.0, 0.0)
  assert_eq(res_of_matrix(m), RErr(EMatrixInvertFail))
  assert_eq(EMatrixInvertFail.code(), "nop.err.svg.matrix-invert-fail")
}

///|
test "matrix: skewX/skewY shear form (getShearInstance tan(rad))" {
  let sx = Matrix::identity().skew_x(45.0)
  // tan(45)=1: x' = x + y
  let p = sx.transform_point(2.0, 3.0)
  assert_true(approx(p.0, 5.0) && approx(p.1, 3.0))
  let sy = Matrix::identity().skew_y(45.0)
  let q = sy.transform_point(2.0, 3.0)
  assert_true(approx(q.0, 2.0) && approx(q.1, 5.0))
}

///|
test "matrix: flipX/flipY + rotate_from_vector (atan2)" {
  let fx = Matrix::identity().flip_x()
  let p = fx.transform_point(3.0, 4.0)
  assert_true(approx(p.0, -3.0) && approx(p.1, 4.0))
  let fy = Matrix::identity().flip_y()
  let q = fy.transform_point(3.0, 4.0)
  assert_true(approx(q.0, 3.0) && approx(q.1, -4.0))
  let rv = Matrix::identity().rotate_from_vector(1.0, 1.0)
  let z = rv.transform_point(1.0, 0.0)
  assert_true(approx4(z.0, 0.70710678) && approx4(z.1, 0.70710678))
}

// ---- transform parser (SVGTransformParser.java 471L)

///|
test "transform: each function single + pair forms" {
  assert_true(
    assert_matrix(
      parse_transform("translate(10 20)"),
      1.0,
      0.0,
      0.0,
      1.0,
      10.0,
      20.0,
    ),
  )
  assert_true(
    assert_matrix(parse_transform("scale(2)"), 2.0, 0.0, 0.0, 2.0, 0.0, 0.0),
  )
  assert_true(
    assert_matrix(parse_transform("scale(2 3)"), 2.0, 0.0, 0.0, 3.0, 0.0, 0.0),
  )
  assert_true(
    assert_matrix(
      parse_transform("rotate(90, 10, 20)"),
      0.0,
      1.0,
      -1.0,
      0.0,
      30.0,
      10.0,
    ),
  )
  assert_true(
    assert_matrix(parse_transform("skewX(45)"), 1.0, 0.0, 1.0, 1.0, 0.0, 0.0),
  )
  assert_true(
    assert_matrix(parse_transform("skewY(45)"), 1.0, 1.0, 0.0, 1.0, 0.0, 0.0),
  )
  assert_true(
    assert_matrix(
      parse_transform("matrix(1 2 3 4 5 6)"),
      1.0,
      2.0,
      3.0,
      4.0,
      5.0,
      6.0,
    ),
  )
}

///|
test "transform: lists apply left-to-right (concatenate chain)" {
  // "translate(10) scale(2)": scale first, then translate.
  let m = parse_transform("translate(10, 0) scale(2)")
  let p = m.transform_point(1.0, 1.0)
  assert_true(approx(p.0, 12.0) && approx(p.1, 2.0))
  // three-element list with mixed separators
  let m3 = parse_transform("translate(5, 5)\n  scale(2 2)\n\tskewX(0)")
  let q = m3.transform_point(1.0, 0.0)
  assert_true(approx(q.0, 7.0) && approx(q.1, 5.0))
}

///|
test "transform: whitespace/comma separator grammar" {
  // ws-only around ',' and mixed \r\n normalization via the reader.
  assert_true(
    assert_matrix(
      parse_transform("matrix(\r\n 1 , 2,3,4 ,\t5 6 )"),
      1.0,
      2.0,
      3.0,
      4.0,
      5.0,
      6.0,
    ),
  )
  assert_true(
    assert_matrix(
      parse_transform("  rotate(  90  ,  0  ,  0  )  "),
      0.0,
      1.0,
      -1.0,
      0.0,
      0.0,
      0.0,
    ),
  )
}

///|
test "transform: scientific-notation numbers" {
  assert_true(
    assert_matrix(
      parse_transform("translate(1e2 -5e-1)"),
      1.0,
      0.0,
      0.0,
      1.0,
      100.0,
      -0.5,
    ),
  )
  assert_true(
    assert_matrix(parse_transform("scale(.5)"), 0.5, 0.0, 0.0, 0.5, 0.0, 0.0),
  )
}

///|
test "transform: bad command -> unexpected char (error position)" {
  // 'x' at column 0 line 1.
  assert_eq(
    res_of(fn() raise SvgError {
      parse_transform_to("x", TransformCollector::make())
    }),
    RErr(EUnexpectedChar(line=1, col=0, cur=120)),
  )
}

///|
test "transform: misspelled word -> expected-char error + skip recovery" {
  // "mat ix" — 'i' expected at the wrong char; upstream reports and skips to ')'.
  assert_eq(
    res_of(fn() raise SvgError {
      parse_transform_to("matr(1,2,3,4,5,6)", TransformCollector::make())
    }),
    RErr(EExpectedChar(line=1, col=0, expected=105, cur=40)),
  )
}

///|
test "transform: single-form paren quirk mirrors upstream L227/L317/L375" {
  // single forms at end-of-string parse cleanly (the unconsumed ')' is
  // reached only as EOF -> loop break); assert the emitted matrices.
  assert_true(
    assert_matrix(parse_transform("rotate(90)"), 0.0, 1.0, -1.0, 0.0, 0.0, 0.0),
  )
  assert_true(
    assert_matrix(parse_transform("translate(5)"), 1.0, 0.0, 0.0, 1.0, 5.0, 0.0),
  )
  // the unconsumed ')' is overwritten by the loop-head read (upstream
  // `current = reader.read()` before switch) — the quirk is LATENT
  // upstream: single-form lists parse both with and without a separator.
  assert_true(
    assert_matrix(
      parse_transform("rotate(90)translate(1, 0)"),
      0.0,
      1.0,
      -1.0,
      0.0,
      0.0,
      1.0,
    ),
  )
  assert_true(
    assert_matrix(
      parse_transform("rotate(90) translate(1, 0)"),
      0.0,
      1.0,
      -1.0,
      0.0,
      0.0,
      1.0,
    ),
  )
}

///|
test "transform: trailing junk -> unexpected char (upstream default arm)" {
  // upstream loop default arm raises on the first non-ws/command char.
  assert_eq(
    res_of(fn() raise SvgError {
      let _ = parse_transform("rotate(90, 0, 0) junk")
    }),
    RErr(EUnexpectedChar(line=1, col=0, cur=106)),
  )
}

// ---- path parser (SVGPathParser.java 960L) + path data (AWTPathProducer)

///|
fn seg_str(data : SvgPathData) -> String {
  data.to_svg_string()
}

///|
test "path: M/m L/l absolute + relative tracking" {
  let d = parse_path("M 10 20 L 30 40 l 5 5")
  let segs = d.segs()
  assert_eq(segs.length(), 3)
  match segs[0] {
    MoveTo(x~, y~) => assert_true(approx(x, 10.0) && approx(y, 20.0))
    _ => fail("seg0")
  }
  match segs[1] {
    LineTo(x~, y~) => assert_true(approx(x, 30.0) && approx(y, 40.0))
    _ => fail("seg1")
  }
  match segs[2] {
    LineTo(x~, y~) => assert_true(approx(x, 35.0) && approx(y, 45.0))
    _ => fail("seg2")
  }
}

///|
test "path: implicit moveto->lineto repetition (M x y x y)" {
  let d = parse_path("M 0 0 10 10 20 20")
  let segs = d.segs()
  assert_eq(segs.length(), 3)
  match segs[0] {
    MoveTo(..) => ()
    _ => fail("seg0 not moveto")
  }
  match segs[1] {
    LineTo(x~, y~) => assert_true(approx(x, 10.0) && approx(y, 10.0))
    _ => fail("seg1 not lineto")
  }
  match segs[2] {
    LineTo(x~, y~) => assert_true(approx(x, 20.0) && approx(y, 20.0))
    _ => fail("seg2 not lineto")
  }
}

///|
test "path: implicit lineto repetition without separator + comma separator" {
  let d = parse_path("M 0 0L10,10L20 20")
  assert_eq(d.segs().length(), 3)
}

///|
test "path: H/h V/v horizontal + vertical" {
  let d = parse_path("M 1 2 H 5 h 2 V 9 v -1")
  let segs = d.segs()
  assert_eq(segs.length(), 5)
  match segs[1] {
    LineTo(x~, y~) => assert_true(approx(x, 5.0) && approx(y, 2.0))
    _ => fail("h-abs")
  }
  match segs[2] {
    LineTo(x~, y~) => assert_true(approx(x, 7.0) && approx(y, 2.0))
    _ => fail("h-rel")
  }
  match segs[3] {
    LineTo(x~, y~) => assert_true(approx(x, 7.0) && approx(y, 9.0))
    _ => fail("v-abs")
  }
  match segs[4] {
    LineTo(x~, y~) => assert_true(approx(x, 7.0) && approx(y, 8.0))
    _ => fail("v-rel")
  }
}

///|
test "path: C/c S/s cubic + smooth reflected control (cur*2 - center)" {
  let d = parse_path("M 0 0 C 1 1 2 1 3 0 S 5 -1 6 0")
  let segs = d.segs()
  assert_eq(segs.length(), 3)
  match segs[2] {
    CubicTo(x1~, y1~, x2~, y2~, x~, y~) => {
      // reflect: cur(3,0)*2 - center(2,1) = (4,-1)
      assert_true(approx(x1, 4.0) && approx(y1, -1.0))
      assert_true(approx(x2, 5.0) && approx(y2, -1.0))
      assert_true(approx(x, 6.0) && approx(y, 0.0))
    }
    _ => fail("s-cubic")
  }
}

///|
test "path: Q/q T/t quadratic + smooth reflection" {
  let d = parse_path("M 0 0 Q 1 1 2 0 T 4 0")
  let segs = d.segs()
  assert_eq(segs.length(), 3)
  match segs[2] {
    QuadTo(x1~, y1~, x~, y~) => {
      // reflect control (1,1) about cur (2,0) -> (3,-1)
      assert_true(approx(x1, 3.0) && approx(y1, -1.0))
      assert_true(approx(x, 4.0) && approx(y, 0.0))
    }
    _ => fail("t-quad")
  }
}

///|
test "path: closepath resets current to last moveto" {
  let d = parse_path("M 5 6 L 10 10 Z L 3 3")
  let segs = d.segs()
  assert_eq(segs.length(), 4)
  match segs[2] {
    Close => ()
    _ => fail("seg2")
  }
  match segs[3] {
    LineTo(x~, y~) => assert_true(approx(x, 3.0) && approx(y, 3.0))
    _ => fail("seg3")
  }
  // after Z, current is the last moveto (5,6)
  let d2 = parse_path("M 5 6 L 10 10 Z")
  assert_true(
    approx(d2.current_point().0, 5.0) && approx(d2.current_point().1, 6.0),
  )
}

///|
test "path: arc conversion endpoints — quarter circle M 0 0 A 50 50 0 0 1 50 50" {
  let arc = compute_arc(0.0, 0.0, 50.0, 50.0, 0.0, false, true, 50.0, 50.0)
  assert_true(approx(arc.cx, 0.0) && approx(arc.cy, 50.0))
  assert_true(approx(arc.angle_start, -90.0) && approx4(arc.angle_extent, 90.0))
  // radii scaling guard: too-small radii are scaled up (SVG spec F.6.6).
  let arc2 = compute_arc(0.0, 0.0, 10.0, 10.0, 0.0, false, true, 50.0, 50.0)
  assert_true(approx(arc2.rx, 35.355339) && approx(arc2.ry, 35.355339))
  assert_true(approx(arc2.cx, 25.0) && approx(arc2.cy, 25.0))
}

///|
test "path: A/a parsing + degenerate guards (rx=0 -> line; same endpoint -> omit)" {
  let d = parse_path("M 0 0 A 50 50 0 0 1 50 50 a 50 50 0 0 0 50 0")
  let segs = d.segs()
  assert_eq(segs.length(), 3)
  match segs[2] {
    ArcTo(x~, ..) => assert_true(approx(x, 100.0))
    _ => fail("a-arc")
  }
  let d2 = parse_path("M 0 0 A 0 50 0 0 1 50 50")
  match d2.segs()[1] {
    LineTo(x~, y~) => assert_true(approx(x, 50.0) && approx(y, 50.0))
    _ => fail("degenerate-line")
  }
  let d3 = parse_path("M 0 0 A 50 50 0 0 1 0 0")
  assert_eq(d3.segs().length(), 1)
}

///|
test "path: number scanner — signs, dots, scientific" {
  let d = parse_path("M-.5.5e2 3 4")
  let segs = d.segs()
  assert_eq(segs.length(), 2)
  match segs[0] {
    MoveTo(x~, y~) => assert_true(approx(x, -0.5) && approx(y, 50.0))
    _ => fail("m-num")
  }
  match segs[1] {
    LineTo(x~, y~) => assert_true(approx(x, 3.0) && approx(y, 4.0))
    _ => fail("l-num")
  }
}

///|
test "path: implicit repetition after comma-only separator (skipCommaSpaces2)" {
  // "1,2,3,4" in an L: pairs (1,2) (3,4) — trailing comma pairs would error.
  let d = parse_path("M0 0 L1,2,3,4")
  assert_eq(d.segs().length(), 3)
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_path("M0 0 L1,2,3,4,") }),
    RErr(EUnexpectedChar(line=1, col=0, cur=-1)),
  )
}

///|
test "path: bad command -> unexpected char with line/col" {
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_path("M 0 0\nX 5") }),
    RErr(EUnexpectedChar(line=2, col=0, cur=88)),
  )
}

///|
test "path: truncated number -> unexpected char at EOF (-1)" {
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_path("M 1") }),
    RErr(EUnexpectedChar(line=1, col=0, cur=-1)),
  )
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_path("M 1e") }),
    RErr(EUnexpectedChar(line=1, col=0, cur=-1)),
  )
}

// ---- ISVGPathIterator face + roundtrip

///|
test "iterator: callback collection over segments (SEG_* constants)" {
  let data = parse_path("M 1 2 L 3 4 Q 5 6 7 8 C 9 10 11 12 13 14 Z")
  let it = PathDataIterator::make(data)
  let types : Array[Int32] = []
  collect_segments(it, fn(seg, coords) {
    types.push(seg)
    if seg == SEG_ARCTO {
      let _ = coords.length()
    }
  })
  assert_eq(types[0], SEG_MOVETO)
  assert_eq(types[1], SEG_LINETO)
  assert_eq(types[2], SEG_QUADTO)
  assert_eq(types[3], SEG_CUBICTO)
  assert_eq(types[4], SEG_CLOSE)
  assert_eq(SvgPathIterator::get_winding_rule(it), WIND_NON_ZERO)
  assert_true(SvgPathIterator::is_done(it))
}

///|
test "iterator: arcto 7-value coords (SEG_ARCTO = 4321)" {
  let data = parse_path("M 0 0 A 50 50 0 0 1 50 50")
  let it = PathDataIterator::make(data)
  let got : Array[Double] = []
  let seg_cell = [0]
  collect_segments(it, fn(s, coords) {
    seg_cell[0] = s
    if s == SEG_ARCTO {
      for v in coords {
        got.push(v)
      }
    }
  })
  let seg = seg_cell[0]
  assert_eq(seg, SEG_ARCTO)
  assert_eq(got.length(), 7)
  assert_true(approx(got[0], 50.0) && approx(got[1], 50.0))
  assert_true(approx(got[5], 50.0) && approx(got[6], 50.0))
}

///|
test "roundtrip: parse -> data -> to_svg_string -> parse is stable" {
  let d1 = parse_path("M 1 2 L 3 4 Q 5 6 7 8 C 9 10 11 12 13 14 Z")
  let s = d1.to_svg_string()
  let d2 = parse_path(s)
  assert_eq(seg_str(d2), s)
  assert_eq(d2.segs().length(), d1.segs().length())
}

// ---- NormalizingReader line-break normalization

///|
test "reader: \\r\\n and \\r fold to \\n; line/column tracked" {
  let r = NormalizingReader::make("ab\r\ncd\ref")
  // a(1,0) b(1,1) \n(2,0) c(2,1) d(2,2) \n(3,0) e(3,1) f(3,2)
  let cols : Array[Int32] = []
  let lines : Array[Int32] = []
  while true {
    let c = r.read()
    if c == -1 {
      break
    }
    lines.push(r.get_line())
    cols.push(r.get_column())
  }
  assert_eq(lines, [1, 1, 2, 2, 2, 3, 3, 3])
  // upstream column counting quirk: raw-path chars never increment column —
  // only pushback-popped chars (after a \r fold) do (NormalizingReader L85).
  assert_eq(cols, [0, 0, 0, 0, 0, 0, 1, 1])
}

///|
test "reader: error positions across normalized breaks" {
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_path("M 0 0\r\nQ") }),
    RErr(EUnexpectedChar(line=2, col=0, cur=-1)),
  )
}

// ---- SvgError code face

///|
test "errors: SVGErrors code strings verbatim (SVGErrors.java L14)" {
  assert_eq(EParseFail.code(), "nop.err.svg.parse-fail")
  assert_eq(EPathNotEnd(line=0, col=0).code(), "nop.err.svg.parse-path-not-end")
  assert_eq(
    ETransformNotEnd(line=0, col=0, cur=0).code(),
    "nop.err.svg.parse-transform-not-end",
  )
  assert_eq(
    EUnexpectedChar(line=0, col=0, cur=0).code(),
    "nop.err.svg.unexpected-char",
  )
  assert_eq(
    EUnrecognisedSegmentType(seg=0).code(),
    "nop.err.svg.unrecognised-segment-type",
  )
  assert_eq(ECloneNotSupported.code(), "nop.err.svg.clone-not-supported")
  assert_eq(
    EPathNotEnd(line=1, col=2).message(),
    "SVG的路径表达式没有正常结束",
  )
}

// ---- build_float clamp semantics

///|
test "float: buildFloat clamps (exp < -125 -> 0, exp >= 128 -> inf)" {
  assert_eq(build_float(1, -126), 0.0)
  assert_eq(build_float(0, 5), 0.0)
  assert_true(build_float(1, 128) > 1.0e300)
  assert_true(build_float(-1, 128) < -1.0e300)
  assert_eq(build_float(5, 0), 5.0)
}
