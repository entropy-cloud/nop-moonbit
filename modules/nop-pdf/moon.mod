// MoonBit module manifest for nop-pdf (WI27 nop-engines-formats).
name = "entropy-cloud/nop-pdf"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "PDF pure-logic bounded subset for the nop platform port (WI27 nop-engines-formats): TOC-line detection (headingize TOC_ENTRY_RE mirror) + title keyify/matching primitives, v1 toc-driven and v2 outline-driven markdown heading backfill with anchored page blocks, outline/TOC pure model carriers, text-block comparators (TL/YDiff/Line/VOverlap) and the extract Block family with ResourcePage simplify, HorzLineDetector separator-line detection, tabula geometry primitives only (Rectangle/Ruling/PageDims/Pair/QuickSort/CohenSutherlandClipping), DocumentStats/ImageCensusEntry census aggregation, and the PdfErrors error-code face (Closed Adjudication (a)). PDFBox parse/render, tabula extraction runtime, JTS spatial index, snakeyaml outline writer, verify golden/image-diff runtime and pdf generation IO = host (Closed Adjudication (b)/(d)). nop-core declared per owner row and consumed nowhere — WI11 declared-unconsumed registration (Closed Adjudication (c))."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
