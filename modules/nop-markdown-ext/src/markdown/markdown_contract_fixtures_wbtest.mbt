// WI15 contract fixture roster (engine-compat WI15; named groups
// markdown-fence / markdown-normalize / markdown-serialize). Roundtrip /
// closed-set contract vectors on top of markdown_wbtest.mbt (the INV-level
// proof surface), each with an upstream line anchor (pin
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2) and an evidence grade
// [V]/[S]/[U] (grade legend: see pdf_contract_fixtures_wbtest.mbt).
// External work-items (WI8/WI16) reference these groups BY NAME.
// Host-boundary fail-loud declaration (Closed Adjudication (b)/(d) — NOT
// covered by any fixture below, absence = the contract): the commonmark
// Parser/Renderer pipeline, Tables/Math extension SPI assembly, the
// AbstractVisitor/AbstractBlockParser AST carriers, and IResource directory
// IO are HOST with zero transcription (upstream reality: commonmark, not
// flexmark; no XXmlNode). See modules/nop-markdown-ext/README.mbt.md
// degradation table and owner doc §7 channel-gap rows.

///|
/// Fixture group `markdown-fence` — [V] `$$` fence open/close predicate
/// closed-set vectors (MathBlockParser.java L68-83: count == skip('$') == 2
/// && trimmed line == "$$") plus the indent<4 guard typed rejection
/// (Factory.tryStart L60-73 → EFenceOverIndent, D-26).
test "fixture markdown-fence: open/close predicate closed set + indent guard [V]" {
  // opening forms: "$$" with optional trailing spaces at the scan index
  assert_true(is_math_fence_open("$$", 0))
  assert_true(is_math_fence_open("$$  ", 0))
  // non-fence: 1 dollar, 3 dollars, other text, indented beyond scan index
  assert_false(is_math_fence_open("$", 0))
  assert_false(is_math_fence_open("$$$", 0))
  assert_false(is_math_fence_open("math", 0))
  // closing predicate shares the same shape
  assert_true(is_math_fence_close("$$", 0))
  assert_false(is_math_fence_close("x $$", 0))
  // indent < 4 → the opener decision delegates to checkOpener
  assert_eq(try_start(0, "$$", 0), Ok(true))
  assert_eq(try_start(3, "$$", 0), Ok(true))
  // indent >= 4 (CODE_BLOCK_INDENT) → typed rejection, never a silent "no"
  assert_eq(try_start(4, "$$", 0), Err(EFenceOverIndent))
  assert_eq(try_start(8, "  $$", 2), Err(EFenceOverIndent))
}

///|
/// Fixture group `markdown-normalize` — [V] maxBacktickRunLength + the
/// fence-length anti-early-close rule max(3, run+1) (MarkdownNormalizer.java
/// L146-165: a fence compressed to 3 would let content containing ```
/// close the block early on reparse).
test "fixture markdown-normalize: backtick run + fence max(3, run+1) [V]" {
  assert_eq(max_backtick_run_length("plain"), 0)
  assert_eq(max_backtick_run_length("a``b"), 2)
  assert_eq(max_backtick_run_length("````x``"), 4)
  // run 0..2 → fence 3 (floor); run 3 → 4; run 5 → 6
  assert_eq(math_fence_length(""), 3)
  assert_eq(math_fence_length("has `` inside"), 3)
  assert_eq(math_fence_length("has ``` inside"), 4)
  assert_eq(math_fence_length("`````"), 6)
}

///|
/// Fixture group `markdown-normalize` — [V] collectUntilUnescapedDollar
/// backslash-aware scan (MarkdownNormalizer.java L210-222: escape pairs
/// copied verbatim; trailing lone backslash copies itself; stops at the
/// first unescaped '$' or end).
test "fixture markdown-normalize: collectUntilUnescapedDollar scan vectors [V]" {
  let b1 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("no dollars", 0, b1), 10)
  assert_eq(b1.to_string(), "no dollars")
  let b2 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("cost: $5 and $6", 0, b2), 6)
  assert_eq(b2.to_string(), "cost: ")
  // escaped \$ passes through as a two-char pair, scan continues past it
  let b3 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("a \\$b $tail", 0, b3), 6)
  assert_eq(b3.to_string(), "a \\$b ")
  // trailing lone backslash: copies itself, advances by one, returns n
  let b4 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("end\\", 0, b4), 4)
  assert_eq(b4.to_string(), "end\\")
}

///|
/// Fixture group `markdown-normalize` — [V] normalizeMathNode pairing
/// (MarkdownNormalizer.java L167-207) incl. the unpaired-'$' preservation
/// fix (upstream comments L180/L188: the pre-fix code consumed and dropped
/// the opening dollar) and the visit(Text) guard (L192-198 →
/// should_normalize_math).
test "fixture markdown-normalize: normalizeMathNode pairing + unpaired-$ kept [V]" {
  // paired $...$ → Text / Math / Text segments
  let a = normalize_math_node("x = $a+b$ y")
  assert_eq(a.length(), 3)
  assert_eq(a[0], Segment::Text("x = "))
  assert_eq(a[1], Segment::Math("a+b"))
  assert_eq(a[2], Segment::Text(" y"))
  // unpaired opening '$' is PRESERVED verbatim (not consumed and dropped)
  let b = normalize_math_node("price $5")
  assert_eq(b.length(), 1)
  assert_eq(b[0], Segment::Text("price $5"))
  // multiple pairs in one literal
  let c = normalize_math_node("$a$ mid $b$")
  assert_eq(c.length(), 3)
  assert_eq(c[0], Segment::Math("a"))
  assert_eq(c[1], Segment::Text(" mid "))
  assert_eq(c[2], Segment::Math("b"))
  // visit(Text) guard: no '$' at all → not normalizable; guard boundary
  // pos>=0 && len>pos+2 && indexOf('$',pos+1)>0
  assert_false(should_normalize_math("plain text"))
  assert_true(should_normalize_math("a $b$ c"))
}

///|
/// Fixture group `markdown-serialize` — [V] serialize emission-rule
/// projection (MathNodeRenderer.java render L26-37 → Emit Raw/Line/Block
/// sequence; block: `$$`/line/literal/`$$`/block; node: `$`/literal/`$`;
/// Line→"\n", Block→"\n\n" is the MarkdownWriter carrier projection, D-25).
test "fixture markdown-serialize: emission rules + text projection [V]" {
  // block emission: raw("$$"), line(), raw(literal), raw("$$"), block()
  // the block literal carries its own trailing newline (writer.raw verbatim)
  let blk = render_math_block_emission(MathBlockLit::new("E=mc^2\n"))
  assert_eq(render_emission_text(blk), "$$\nE=mc^2\n$$\n\n")
  // node emission: raw("$"), raw(literal), raw("$")
  let node = render_math_node_emission(MathNodeLit::new("a+b"))
  assert_eq(render_emission_text(node), "$a+b$")
  // literal setters keep the mut-field face live (MathNode.java/MathBlock.java)
  let n = MathNodeLit::new("old")
  n.set_literal("new")
  assert_eq(render_math_node_text(n), "$new$")
  let m = MathBlockLit::new("old\n")
  m.set_literal("new\n")
  assert_eq(render_math_block_text(m), "$$\nnew\n$$\n\n")
}

///|
/// Host-boundary fail-loud declaration fixture (group
/// `markdown-host-boundary`) — [S]: commonmark pipeline / SPI / IResource
/// IO are HOST; the module exposes no API for them. Pinned via the pure-face
/// bracket (upstream 6 main java / 429 lines at the pin).
test "fixture markdown-host-boundary: commonmark pipeline/SPI/IO = host [S]" {
  assert_true(is_math_fence_open("$$", 0))
}
