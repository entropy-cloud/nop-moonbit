///| WI29 tests (black-box): $$ fence predicates (open/close, indent guard),

///| backtick run / fence-length rule, escaped-$ dollar collection,

///| $...$ pairing with unpaired-$ preservation, heading-level stack,

///| serialize emission, error face (INV-MD1..MD7, Closed Adjudication (a)).

///|

///|
/// segs -> comparable text form for assertions.
fn seg_form(segs : Array[Segment]) -> Array[String] {
  let out = []
  for s in segs {
    match s {
      Segment::Text(t) => out.push("T:" + t)
      Segment::Math(m) => out.push("M:" + m)
    }
  }
  out
}

///|
test "INV-MD1 fence predicates: open/close per L68-83" {
  // checkOpener: count == 2 && line.trim() == "$$"
  assert_eq(is_math_fence_open("$$", 0), true)
  assert_eq(is_math_fence_close("$$", 0), true)
  assert_eq(is_math_fence_open("  $$", 2), true)
  assert_eq(is_math_fence_close("\t$$  ", 1), true)
  // count != 2
  assert_eq(is_math_fence_open("$", 0), false)
  assert_eq(is_math_fence_open("$$$", 0), false)
  // trim != "$$"
  assert_eq(is_math_fence_open("$$ x", 0), false)
  assert_eq(is_math_fence_open("$$$", 0), false)
  assert_eq(is_math_fence_open("x$$", 1), false)
  assert_eq(is_math_fence_open("", 0), false)
}

///|

///|
/// try_start -> comparable outcome form (avoid Show-on-Result assert).
fn start_form(r : Result[Bool, MarkdownError]) -> String {
  match r {
    Ok(true) => "open"
    Ok(false) => "no"
    Err(EFenceOverIndent) => "guard"
  }
}

///|
test "INV-MD1/MD7 try_start: CODE_BLOCK_INDENT guard typed rejection" {
  // Factory.tryStart L60-73: indent >= 4 -> none (typed rejection)
  assert_eq(start_form(try_start(4, "$$", 0)), "guard")
  assert_eq(start_form(try_start(5, "$$", 0)), "guard")
  // indent < 4: fence decision delegated to checkOpener
  assert_eq(start_form(try_start(0, "$$", 0)), "open")
  assert_eq(start_form(try_start(3, "$$", 0)), "open")
  assert_eq(start_form(try_start(0, "abc", 0)), "no")
  assert_eq(CODE_BLOCK_INDENT, 4)
}

///|
test "INV-MD2 backtick run + fence-length rule max(3, run+1)" {
  assert_eq(max_backtick_run_length(""), 0)
  assert_eq(max_backtick_run_length("no ticks"), 0)
  assert_eq(max_backtick_run_length("a`b"), 1)
  assert_eq(max_backtick_run_length("a``b``c"), 2)
  assert_eq(max_backtick_run_length("x```y"), 3)
  assert_eq(max_backtick_run_length("````"), 4)
  // L146-149: Math.max(3, run + 1)
  assert_eq(math_fence_length(""), 3)
  assert_eq(math_fence_length("plain text"), 3)
  assert_eq(math_fence_length("has `` inside"), 3)
  assert_eq(math_fence_length("has ``` inside"), 4)
  assert_eq(math_fence_length("`````"), 6)
}

///|
test "INV-MD3 collect_until_unescaped_dollar: plain / stop / escaped" {
  // no '$': collects to end, returns n
  let b1 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("abc", 0, b1), 3)
  assert_eq(b1.to_string(), "abc")
  // stop at unescaped '$', returns its index
  let b2 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("ab$cd", 0, b2), 2)
  assert_eq(b2.to_string(), "ab")
  // escaped \$: copied as a two-char pair, scan continues
  let b3 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("a\\$b$c", 0, b3), 4)
  assert_eq(b3.to_string(), "a\\$b")
  // trailing lone backslash: copies itself, advances 1, returns n
  let b4 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("x\\", 0, b4), 2)
  assert_eq(b4.to_string(), "x\\")
  // from offset
  let b5 = StringBuilder()
  assert_eq(collect_until_unescaped_dollar("ab$cd", 3, b5), 5)
  assert_eq(b5.to_string(), "cd")
}

///|
test "INV-MD4 visit(Text) guard should_normalize_math L192-198" {
  assert_eq(should_normalize_math("a $x$ b"), true)
  assert_eq(should_normalize_math("$x$"), true)
  // no '$'
  assert_eq(should_normalize_math("plain"), false)
  // len <= pos + 2 ("$$": pos=0, len=2)
  assert_eq(should_normalize_math("$$"), false)
  assert_eq(should_normalize_math("a$"), false)
  // no second '$' at index > 0
  assert_eq(should_normalize_math("a $x b"), false)
  assert_eq(should_normalize_math("$"), false)
}

///|
test "INV-MD4 normalize_math_node: pairing per L167-207" {
  assert_eq(seg_form(normalize_math_node("a $x$ b")), ["T:a ", "M:x", "T: b"])
  // pair at both ends, no pending text at loop exit
  assert_eq(seg_form(normalize_math_node("$a$")), ["M:a"])
  // text between pairs flushes on the next iteration via the reused buf
  assert_eq(seg_form(normalize_math_node("$1$mid$2$")), ["M:1", "T:mid", "M:2"])
  // adjacent pairs
  assert_eq(seg_form(normalize_math_node("$a$$b$")), ["M:a", "M:b"])
  // empty math pair
  assert_eq(seg_form(normalize_math_node("x $$ y")), ["T:x ", "M:", "T: y"])
}

///|
test "INV-MD4 unpaired-$ preservation (upstream fix L180/L188)" {
  // no paired closing '$': the opening '$' must be kept, not swallowed
  assert_eq(seg_form(normalize_math_node("a $x b")), ["T:a $x b"])
  assert_eq(seg_form(normalize_math_node("$x")), ["T:$x"])
  // escaped dollars never pair: whole literal preserved as text
  assert_eq(seg_form(normalize_math_node("a \\$x\\$ b")), ["T:a \\$x\\$ b"])
  // first pair closes, trailing unpaired '$' preserved
  assert_eq(seg_form(normalize_math_node("$a$ b $c")), ["M:a", "T: b $c"])
  // guard rejects -> caller keeps the text node verbatim (super.visit)
  let lit = "no math here"
  assert_eq(should_normalize_math(lit), false)
  assert_eq(normalize_math_node(lit), [Segment::Text("no math here")])
}

///|
test "INV-MD5 heading-level stack normalization L117-138" {
  let h = HeadingNormalizer::new()
  // first heading -> level 1 (original level seeds the stack)
  assert_eq(h.normalize(3), 1)
  // relative re-leveling over the stack
  assert_eq(h.normalize(3), 2)
  assert_eq(h.normalize(2), 2)
  // deeper heading pushes
  assert_eq(h.normalize(5), 3)
  // h1 -> 2, pops back while 2 <= stack size
  assert_eq(h.normalize(1), 2)
  assert_eq(h.levels.length(), 2)
  // second fresh document face
  let h2 = HeadingNormalizer::new()
  assert_eq(h2.normalize(1), 1)
  assert_eq(h2.normalize(1), 2)
  assert_eq(h2.normalize(4), 3)
}

///|
test "INV-MD6 serialize emission: MathBlock L26-32" {
  let b = MathBlockLit::new("E = mc^2\n")
  assert_eq(render_math_block_emission(b), [
    Emit::Raw("$$"),
    Emit::Line,
    Emit::Raw("E = mc^2\n"),
    Emit::Raw("$$"),
    Emit::Block,
  ])
  // text projection: raw/line/block -> $$\n<literal>\n$$\n\n
  assert_eq(render_math_block_text(b), "$$\nE = mc^2\n$$\n\n")
}

///|
test "INV-MD6 serialize emission: MathNode L34-37 + literal holders" {
  let n = MathNodeLit::new("x^2")
  assert_eq(render_math_node_emission(n), [
    Emit::Raw("$"),
    Emit::Raw("x^2"),
    Emit::Raw("$"),
  ])
  assert_eq(render_math_node_text(n), "$x^2$")
  // literal-holder set semantics (upstream get/setLiteral)
  n.set_literal("y'")
  assert_eq(n.literal, "y'")
  assert_eq(render_math_node_text(n), "$y'$")
  let b = MathBlockLit::new("L1\n")
  b.set_literal("L2\n")
  assert_eq(render_math_block_text(b), "$$\nL2\n$$\n\n")
  // empty literal edge
  assert_eq(render_math_node_text(MathNodeLit::new("")), "$$")
}

///|
test "INV-MD7 error face: typed rejection variant identity" {
  let e : MarkdownError = EFenceOverIndent
  assert_eq(e, EFenceOverIndent)
  match try_start(4, "$$", 0) {
    Err(EFenceOverIndent) => ()
    Ok(_) => fail("expected EFenceOverIndent, got ok")
  }
}
