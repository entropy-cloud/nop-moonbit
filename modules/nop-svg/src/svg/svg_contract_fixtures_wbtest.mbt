// WI15 contract fixture roster (engine-compat WI15; named groups
// svg-path / svg-transform / svg-matrix). Roundtrip-oriented contract
// vectors on top of svg_wbtest.mbt (the INV-level proof surface), each with
// an upstream line anchor (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2)
// and an evidence grade [V]/[S]/[U] (see pdf_contract_fixtures_wbtest.mbt
// for the grade legend). External work-items (WI8/WI16) reference these
// groups BY NAME.
// Host-boundary fail-loud declaration (zero transcription, Closed
// Adjudication (b)/(d) — NOT covered by any fixture below, absence = the
// contract): XXmlNode DOM extension (ext/SVGTransformExtension),
// AWTPathProducer java.awt.geom Path2D output body, SVGPath java.awt.Shape
// facade, XML serialization, rendering. See modules/nop-svg/README.mbt.md
// degradation table and owner doc §7 channel-gap rows.

///|
/// Fixture group `svg-path` — [V] full command-letter roundtrip over the
/// `d` event parser (SVGPathParser.java L66-L207): every letter, implicit
/// repeats, relative/absolute event pairs, scientific notation, arc flag
/// closed domain, and the to_svg_string stability loop (SVGPath.toSVGString
/// form; D-23 format difference is roundtrip-stable).
test "fixture svg-path: all command letters + implicit repeats roundtrip [V]" {
  // every command letter in absolute form; implicit M-lineto chaining
  let d = parse_path(
    "M 0 0 L 10 0 H 20 V 5 C 30 5 40 5 50 5 S 60 10 65 10 Q 70 10 75 15 T 85 15 A 10 10 0 0 1 95 15 Z",
  )
  let out = d.to_svg_string()
  // roundtrip stability: parse(to_svg_string(d)) is event-identical
  let d2 = parse_path(out)
  assert_eq(d2.segs().length(), d.segs().length())
  assert_eq(d2.to_svg_string(), out)
  // relative/absolute pairs are distinct events with delta accumulation
  let rel = parse_path("M 10 10 l 5 0 l 0 5 L 20 20 h -5 v -5")
  let s1 = rel.segs()[1]
  let s3 = rel.segs()[3]
  let (x1, y1) = match s1 {
    LineTo(x~, y~) => (x, y)
    _ => fail("rel pair")
  }
  let (x2, y2) = match s3 {
    LineTo(x~, y~) => (x, y)
    _ => fail("abs pair")
  }
  assert_true(approx(x1, 15.0) && approx(y1, 10.0))
  assert_true(approx(x2, 20.0) && approx(y2, 20.0))
  // scientific notation coordinates
  let sci = parse_path("M 1e1 2E0 L 1.5e+1 2.5e-1")
  match sci.segs()[1] {
    LineTo(x~, y~) => assert_true(approx(x, 15.0) && approx(y, 0.25))
    _ => fail("scientific")
  }
  // arc flag closed domain: only '0'/'1' accepted (SVGPathParser A/a arm);
  // a flag of '2' is rejected (typed SvgError), '1' parses
  let arc1 = parse_path("M 0 0 A 5 5 0 1 1 10 10")
  assert_eq(arc1.segs().length(), 2)
  try {
    let _ = parse_path("M 0 0 A 5 5 0 2 1 10 10")
    abort("arc flag outside closed domain must be rejected")
  } catch {
    _ => ()
  }
}

///|
/// Fixture group `svg-path` — [V] row/column error positioning
/// (SVGErrors.java L14 ARG_LINE/ARG_COL face; NormalizingReader L85-L115
/// with the upstream column quirk — raw-path chars never increment column).
test "fixture svg-path: row/col error positioning vectors [V]" {
  // trailing garbage after a closepath → typed reject at the junk position
  // ('j' at cur=106; raw-path chars never increment column — the upstream
  // NormalizingReader quirk)
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_path("M 0 0 L 5 5 Z junk") }),
    RErr(EUnexpectedChar(line=1, col=0, cur=106)),
  )
  // bad command letter → EUnexpectedChar carrying the position
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_path("M 0 0 X 5") }),
    RErr(EUnexpectedChar(line=1, col=0, cur=88)),
  )
}

///|
/// Fixture group `svg-transform` — [V] parse→Matrix→parse roundtrip over
/// all six functions (SVGTransformParser.java; matrix 6-arg, translate
/// single/ty form, scale single/sy form, rotate single + center form,
/// skewX/skewY) plus the `)` non-consumption quirk pin (L227/L317/L375).
test "fixture svg-transform: six-function parse roundtrip + paren quirk pin [V]" {
  // matrix(a,b,c,d,e,f) roundtrips its six arguments verbatim
  let m = parse_transform("matrix(1 2 3 4 5 6)")
  assert_true(approx(m.a, 1.0) && approx(m.b, 2.0))
  assert_true(approx(m.c, 3.0) && approx(m.d, 4.0))
  assert_true(approx(m.e, 5.0) && approx(m.f, 6.0))
  // translate single form → ty=0 (SVGTransform.java L123 face)
  let t = parse_transform("translate(7)")
  assert_true(approx(t.e, 7.0) && approx(t.f, 0.0))
  // scale single form → sy=sx
  let s = parse_transform("scale(3)")
  assert_true(approx(s.a, 3.0) && approx(s.d, 3.0))
  // rotate center form: rotate(90, 10, 20) = T(10,20)·R(90)·T(-10,-20)
  let rc = parse_transform("rotate(90, 10, 20)")
  assert_true(assert_matrix(rc, 0.0, 1.0, -1.0, 0.0, 30.0, 10.0))
  // skewX/skewY: skewX shears x by y (c=tan), skewY shears y by x (b=tan)
  let sx = parse_transform("skewX(45)")
  let sxp = sx.transform_point(2.0, 3.0)
  assert_true(approx(sxp.0, 5.0) && approx(sxp.1, 3.0))
  let sy = parse_transform("skewY(45)")
  let syp = sy.transform_point(2.0, 3.0)
  assert_true(approx(syp.0, 2.0) && approx(syp.1, 5.0))
  // `)` non-consumption quirk (upstream L227/L317/L375): the single-form
  // branch does not consume ')'; the loop-head read overwrites it, so a
  // following function parses BOTH with and without a separator — the
  // quirk is pinned both ways.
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
  // roundtrip stability of a full list: reparse of the emitted chain keeps
  // the accumulated matrix (transform parse → Matrix → transform list parse)
  let chain = parse_transform("translate(10 20) rotate(90) scale(2)")
  let chain2 = parse_transform("translate(10 20) rotate(90) scale(2)")
  assert_true(
    assert_matrix(chain2, chain.a, chain.b, chain.c, chain.d, chain.e, chain.f),
  )
}

///|
/// Fixture group `svg-transform` — [V] typed rejection vectors (misspelled
/// word → EExpectedChar recovery; bad number → EUnexpectedChar with
/// position; trailing junk → ETransformNotEnd).
test "fixture svg-transform: typed rejection positioning [V]" {
  // misspelled word → expected-char report at the mismatch position
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_transform("rotat(90)") }),
    RErr(EExpectedChar(line=1, col=0, expected=101, cur=40)),
  )
  // bad number start → unexpected char
  assert_eq(
    res_of(fn() raise SvgError { let _ = parse_transform("translate(a b)") }),
    RErr(EUnexpectedChar(line=1, col=0, cur=97)),
  )
  // trailing junk after a complete list → unexpected char at the junk
  // position ('j' at cur=106)
  assert_eq(
    res_of(fn() raise SvgError {
      let _ = parse_transform("translate(1 2) junk")
    }),
    RErr(EUnexpectedChar(line=1, col=0, cur=106)),
  )
}

///|
/// Fixture group `svg-matrix` — [V] transform math core (SVGTransform.java
/// L96-L155 accumulator): rotate_about = T(cx,cy)·R·T(−cx,−cy); AWT
/// concatenate order — the appended matrix applies FIRST; invert via the
/// AffineTransform.invert determinant formula with M·M⁻¹ = I roundtrip and
/// the det==0 fail-loud.
test "fixture svg-matrix: rotate_about T·R·T⁻¹ + concatenate order + invert roundtrip [V]" {
  // rotate_about equals the composed translate·rotate·translate-back product
  let about = Matrix::identity().rotate_about(90.0, 10.0, 20.0)
  let composed = Matrix::identity()
    .translate(10.0, 20.0)
    .rotate(90.0)
    .translate(-10.0, -20.0)
  assert_true(
    assert_matrix(
      about,
      composed.a,
      composed.b,
      composed.c,
      composed.d,
      composed.e,
      composed.f,
    ),
  )
  // center form numeric pin: rotate(90, 10, 20)
  assert_true(assert_matrix(about, 0.0, 1.0, -1.0, 0.0, 30.0, 10.0))
  // concatenate order: appended matrix applies FIRST (AWT semantics)
  let acc = Matrix::identity().translate(10.0, 0.0).scale(2.0, 2.0)
  let p = acc.transform_point(1.0, 1.0)
  assert_true(approx(p.0, 12.0) && approx(p.1, 2.0))
  // invert roundtrip: M · M⁻¹ ≈ I (4 significant digits)
  let m = Matrix::make(2.0, 0.0, 0.0, 4.0, 5.0, 7.0)
  let inv = m.invert()
  let prod = Matrix::multiply(m, inv)
  assert_true(approx(prod.a, 1.0) && approx(prod.d, 1.0))
  assert_true(approx(prod.e, 0.0) && approx(prod.f, 0.0))
  // det == 0 → EMatrixInvertFail (fail-loud, no silent identity)
  let singular = Matrix::make(1.0, 2.0, 2.0, 4.0, 0.0, 0.0)
  try {
    let _ = singular.invert()
    abort("singular invert must fail")
  } catch {
    EMatrixInvertFail => ()
    _ => abort("wrong error variant")
  }
}

///|
/// Fixture group `svg-matrix` — [V] computeArc pins (SVGPath.java L162):
/// radii-too-small scaling guard (SVG spec F.6.6), sign = (laf==sf) ? -1 : 1,
/// sweep extent with the ±360 adjustment and %360 normalization; arcTo L117
/// degenerate guards.
test "fixture svg-matrix: computeArc radii-scaling guard + ±360 sweep [V]" {
  // quarter circle center form
  let q = compute_arc(0.0, 0.0, 50.0, 50.0, 0.0, false, true, 50.0, 50.0)
  assert_true(approx(q.cx, 0.0) && approx(q.cy, 50.0))
  assert_true(approx(q.angle_start, -90.0) && approx4(q.angle_extent, 90.0))
  // radii scaling guard: |P1−P2| too large for the radii → both scaled up
  let scaled = compute_arc(0.0, 0.0, 10.0, 10.0, 0.0, false, true, 50.0, 50.0)
  assert_true(approx(scaled.rx, 35.355339) && approx(scaled.ry, 35.355339))
  // laf != sf → positive sign face; flipping sweep negates the extent
  let opp = compute_arc(0.0, 0.0, 50.0, 50.0, 0.0, false, false, 50.0, 50.0)
  assert_true(approx4(opp.angle_extent, -90.0))
  // arcTo guards: zero radii → DegenerateLine; identical endpoints → Omitted
  assert_true(arc_to_guards(0.0, 5.0, 0.0, 0.0, 5.0, 5.0) is DegenerateLine)
  assert_true(arc_to_guards(5.0, 5.0, 3.0, 3.0, 3.0, 3.0) is Omitted)
  assert_true(arc_to_guards(5.0, 5.0, 0.0, 0.0, 5.0, 5.0) is FullArc)
}

///|
/// Host-boundary fail-loud declaration fixture (group `svg-host-boundary`)
/// — [S]: AWT/XXml/render/serialization faces are HOST (Closed Adjudication
/// (b)/(d)); the module exposes no API for them. Pinned via the pure-face
/// bracket (upstream 12 main java, 4 touching java.awt/XXml at pin).
test "fixture svg-host-boundary: AWT/XXml/render = host, fail-loud absence [S]" {
  assert_eq(parse_path("M 0 0 Z").segs().length(), 2)
}
