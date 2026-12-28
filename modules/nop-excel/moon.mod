// MoonBit module manifest for nop-excel (WI25 nop-engines-formats).
name = "entropy-cloud/nop-excel"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Excel pure-logic bounded subset for the nop platform port (WI25 nop-engines-formats): A1-style cell-reference parsing/formatting (sheet!$A$1:$B$2 face) over project-native CellPosition/CellRange structs, bijective base-26 column-letter conversion, EMU/pixel/point unit conversions, font-width lookup, the builtin number-format id↔format-string closed table, Excel date-pattern recognition + serial-date↔civil-date arithmetic with the 1900 leap-bug compatibility semantics, the ExcelErrorValue enum face, ExcelConstants pure constants, and the ExcelErrors error-code face (Closed Adjudication (a)). imp/ chart/ renderer/ print/ resolver/ model/_gen helpers, xlsx zip/XML IO and the POI runtime = host (Closed Adjudication (b)/(d)). nop-record declared-unconsumed per WI11 (Closed Adjudication (c): upstream grep-proven zero consumption)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-record@0.1.0",
}
