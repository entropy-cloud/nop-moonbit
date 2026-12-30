// MoonBit module manifest for nop-report (WI30 nop-engines-formats).
name = "entropy-cloud/nop-report"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Report (xpt) pure-logic bounded subset for the nop platform port (WI30 nop-engines-formats): hierarchical cell-coordinate face (CellCoordinate/CellCoordinateHelper/CellLayerCoordinate), the expanded-table layout model (ExpandedTable/Sheet/Row/Col/Cell singly-linked grid with merge/proxy/expand-index semantics), the row/col expand engine (TableExpander with XptExpandType r/c dispatch — the expand semantics live here, not in nop-excel), the expression-injection face (IXptRuntime evaluateCell projected as an injected first-class closure per the WI23 precedent; ReportExpressionParser ExprFeatures.ALL face + ICellSetExecutable family), and the XptErrors/param/auth error-code face with XptConstants. Xpt*Model report templates live upstream in nop-format/nop-excel model/ and are consumed semantically via local template structs. Renderers (csv/html/fods/rtf/xlsx), chart generator, dataset/record/imp assembly, functions, ReportEngine/ExpandedSheetEvaluator orchestration and ExcelToXptModelTransformer = host (Closed Adjudication (b)/(d)). WI8 vertical-slice declared-consumed flip (first-of-kind per WI11 family): nop-rule + nop-record + nop-record-codec are declared AND consumed (integration fixtures only, src/report wbtest) — nop-pdf/nop-ooxml remain declared-unconsumed (host rendering); nop-excel/nop-core/nop-xlang semantic consumption only (Closed Adjudication (c))."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-xlang@0.1.0",
  "entropy-cloud/nop-rule@0.1.0",
  "entropy-cloud/nop-record@0.1.0",
  "entropy-cloud/nop-record-codec@0.1.0",
}
