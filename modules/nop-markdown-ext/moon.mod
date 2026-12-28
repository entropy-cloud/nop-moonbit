// MoonBit module manifest for nop-markdown-ext (WI29 nop-engines-formats).
name = "entropy-cloud/nop-markdown-ext"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Markdown-extension pure-logic bounded subset for the nop platform port (WI29 nop-engines-formats), derived from the commonmark-based upstream nop-format/nop-markdown-ext (6 main java, 429 lines — source reality is commonmark/org.commonmark, NOT flexmark/XXmlNode; plan guess corrected by the plan reviewer; Closed Adjudication (a)): the $$ math-fence open/close predicates (MathBlockParser.java L68-83, count==2 && trim==\"$$\" with indent<CODE_BLOCK_INDENT=4 guard), the NormalizeVisitor pure algorithms (maxBacktickRunLength L152-165 + fence length = max(3, run+1) anti-early-close rule L146-149, collectUntilUnescapedDollar backslash-aware dollar scan L210-222, normalizeMathNode $...$ pairing with unpaired-$ preservation L167-207, heading-level stack normalization L117-138), the MathNodeRenderer serialize emission rules L26-37 ($$\\n<literal>\\n$$ + block / $<literal>$ as pure text emission over literal-holder structs) and the MathNode/MathBlock literal holders. Host-excluded with zero transcription (Closed Adjudication (b)/(d)): the commonmark parse/render pipeline + Tables/Math extension assembly + nop-core IResource resource IO (MarkdownNormalizer L14-90), the AbstractVisitor AST-walk carrier, the commonmark block-parser SPI face, the MathExtension ParserExtension/MarkdownRendererExtension SPI and the MarkdownWriter writer carrier. Zero package import; the moon.mod-declared nop-core dep is consumed nowhere — WI11 declared-unconsumed registration."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
}
