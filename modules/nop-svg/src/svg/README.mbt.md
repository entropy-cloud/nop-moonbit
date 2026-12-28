// SVG pure-logic bounded subset — package README (INV + upstream citations).
// See module README for the closed adjudication map and the fidelity/
// degradation table. Zero import (Closed Adjudication (c)): upstream pom
// declares only nop-core and the closed face touches no nop API — this
// package imports only moonbitlang/core/math (trig/PI for the arc + matrix
// faces); the declared nop-core dep is consumed nowhere — WI11
// 「声明未消费」 registration. Upstream pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2
// (HEAD 7baf095f ancestor, executor-verified).

// INV-S1: the path `d` parser mirrors SVGPathParser.java L66-L207 command
// loop — ws/comma dispatch, z/Z closepath (advance-then-close order),
// M/m with implicit lineto chaining via skipCommaSpaces2 expectNumber,
// H/h V/v single-coordinate repetition, C/c S/s Q/q T/t, A/a with flags
// restricted to '0'/'1'; relative/absolute event pairs are distinct handler
// events; trailing-garbage ERR_SVG_PARSE_PATH_NOT_END guard retained
// (upstream L201-206; dead-code upstream, mirrored as fail-loud guard).
// INV-S2: parseFloat/buildFloat mirror AbstractParser L383-L475 verbatim —
// sign, zero-run integer fast path, fraction expAdj-- while mantDig<9,
// exponent (sign + leading zeros + 3-digit cap), buildFloat clamps
// (exp < -125 -> 0, mant==0 -> 0, exp >= 128 -> ±∞, exp==0 -> mant,
// mant >= 2^26 round-up, double pow10 table).
// INV-S3: NormalizingReader L85-L115 — \r\n -> \n and \r -> \n via raw-\r
// peek, pushback slot for a non-\n follow char; line starts at 1, column
// resets at each break; the upstream column-counting quirk (raw-path chars
// never increment column; only pushback-popped chars do) is mirrored.
// INV-S4: the transform parser mirrors SVGTransformParser.java — per-letter
// word guards with ARG_EXPECTED reports + skipTransform recovery, matrix
// 6-arg, rotate single/center forms, translate single/ty form, scale
// single/sy form, skewX/skewY; ws/comma separators; transform-not-end guard.
// The single-form branch quirk (L227/L317/L375: ')' not consumed) is
// mirrored — latent upstream (loop-head read overwrites current), tested
// both ways.
// INV-S5: the transform accumulator mirrors SVGTransform.java L96-L155 —
// every event concatenates its op matrix (AWT concatenate: appended matrix
// applies FIRST); Matrix struct is package-native (a,b,c,d,e,f), NOT AWT
// AffineTransform (Closed Adjudication (a)); rotate takes SVG degrees
// (toRadians), rotate_about = T(cx,cy)·R·T(-cx,-cy), skew via getShearInstance
// tan(rad) form, invert via the AffineTransform.invert determinant formula
// (det==0 -> ERR_SVG_MATRIX_INVERT_FAIL).
// INV-S6: PathDataBuilder mirrors AWTPathProducer L45-175 — relative deltas
// accumulate on current, xCenter/yCenter track the last curve control
// (smooth reflection cur*2 - center), closePath resets current (not center)
// to the last moveto; arc events route through the SVGPath.arcTo L117 guards
// (zero radii -> lineTo; identical endpoints -> segment omitted).
// INV-S7: computeArc mirrors SVGPath.java L162 — SVG-spec endpoint->center
// conversion: radii |.| scaling guard (radiiCheck > 1), sign = (laf==sf) ? -1
// : 1, cx1/cy1 from the scaled unit vectors, angleStart/angleExtent with
// sweep adjustment ±360 and %360 normalization (Java double remainder).
// INV-S8: SvgPathIterator projects ISVGPathIterator L34 — deliberately NOT
// PathIterator (upstream L30 javadoc): SEG_MOVETO..SEG_CLOSE = 0..4,
// SEG_ARCTO = 4321 with exactly 7 coords, WIND_NON_ZERO for path data;
// to_svg_string rebuilds the SVGPath.toSVGString M/L/Q/C/A/Z form (roundtrip
// stable under parse).
