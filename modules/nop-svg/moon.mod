// MoonBit module manifest for nop-svg (WI28 nop-engines-formats).
name = "entropy-cloud/nop-svg"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "SVG pure-logic bounded subset for the nop platform port (WI28 nop-engines-formats): the event-based SVG path `d` parser (M/m L/l H/h V/v C/c S/s Q/q T/t A/a Z/z, implicit command repetition, relative/absolute coordinates, scientific-notation numbers, line/col error positions) and the SVG transform parser (matrix/translate/scale/rotate single+center/skewX/skewY lists with whitespace/comma separators) — the two-parser portable core (Closed Adjudication (a)) — plus the SVGTransform math core as a package-native 2x3 Matrix struct (rotate/translate/multiply/concatenate/invert, NOT AWT AffineTransform), the SVG-spec elliptical-arc endpoint→center parameter conversion (SVGPath.computeArc), the ISVGPathIterator callback-closure face (deliberately not PathIterator), and the SVGErrors error-code face. XXmlNode DOM extension, AWTPathProducer (java.awt.geom) and the AWT Shape facade SVGPath are host-excluded with zero transcription (Closed Adjudication (b)/(d))."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
