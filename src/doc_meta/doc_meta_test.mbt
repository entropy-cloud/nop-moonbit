///|
/// A-3/A-4/A-5 vectors. Helper builds an ExtractReport kind list.

///|
fn run_extract(src : String, strict : Bool) -> @doc_meta.ExtractReport {
  let reg = @doc_meta.AttrRegistry::new()
  @doc_meta.install_builtin_codecs(reg)
  @doc_meta.extract([("test.mbt", src)], reg, strict)
}

///|

///|
fn contains_kind(report : @doc_meta.ExtractReport, kind : String) -> Bool {
  for d in report.diagnostics {
    if d.kind == kind {
      return true
    }
  }
  false
}

///|
/// A-3: tag body continuation and repeated tag accumulation.

///|
test "A-3 tag continuation and accumulation" {
  let r = run_extract(
    "/// summary\n/// @param a first line\n/// second line\n/// @param a again\n/// @returns ok\npub fn f(a : Int) -> Int { a }",
    false,
  )
  assert_eq(r.diagnostics.length(), 0)
  assert_eq(r.decls.length(), 1)
  let d = r.decls[0].1
  assert_eq(d.doc.tags.length(), 3)
  assert_true(d.doc.tags[0].body.contains("first line"))
  assert_true(d.doc.tags[0].body.contains("second line"))
}

///|
/// A-3: self-made @tag — lenient warn only, strict fatal.

///|
test "A-3 unknown tag lenient warn strict fatal" {
  let src = "/// doc\n/// @mood happy\npub fn f() -> Int { 1 }"
  let lenient = run_extract(src, false)
  assert_true(contains_kind(lenient, "EUnknownTag"))
  assert_eq(lenient.strict_failed, false)
  let strict = run_extract(src, true)
  assert_true(contains_kind(strict, "EUnknownTag"))
  assert_eq(strict.strict_failed, true)
}

///|
/// A-3: unregistered #custom.* — lenient warn, strict fatal.

///|
test "A-3 unregistered attribute lenient strict" {
  let src = "/// doc\n#custom.audit(requires=\"review\")\npub fn f() -> Int { 1 }"
  let lenient = run_extract(src, false)
  assert_true(contains_kind(lenient, "EUnknownAttr"))
  assert_eq(lenient.strict_failed, false)
  let strict = run_extract(src, true)
  assert_eq(strict.strict_failed, true)
}

///|
/// A-4: feature positive.

///|
test "A-4 feature positive" {
  let r = run_extract(
    "/// doc\n#custom.feature(id=\"voucher-balancing\", owner=\"iot\", since=\"2026Q1\")\npub fn f() -> Int { 1 }",
    false,
  )
  assert_eq(r.diagnostics.length(), 0)
  assert_eq(r.features.length(), 1)
  assert_eq(r.features[0].id, "voucher-balancing")
  assert_eq(r.features[0].owner, "iot")
  assert_eq(r.features[0].since, "2026Q1")
}

///|
/// A-4 negative: feature without required id.

///|
test "A-4 feature missing id rejected" {
  let r = run_extract(
    "#custom.feature(owner=\"iot\")\npub fn f() -> Int { 1 }", false,
  )
  assert_true(contains_kind(r, "EBadAttr"))
  assert_eq(r.features.length(), 0)
  // codec errors are fatal in both modes
  assert_eq(r.strict_failed, true)
}

///|
/// A-4: reflect positive (props + access read).

///|
test "A-4 reflect props positive" {
  let r = run_extract(
    "/// doc\n#custom.reflect(granularity=\"props\", access=\"read\")\npub struct S {\n  a : Int\n}",
    false,
  )
  assert_eq(r.diagnostics.length(), 0)
  assert_eq(r.reflects.length(), 1)
  assert_eq(r.reflects[0].key, "S")
  assert_eq(r.reflects[0].granularity, "props")
  match r.reflects[0].access {
    Some("read") => ()
    _ => fail("expect access read")
  }
}

///|
/// A-4 negatives: reflect out-of-subset parameters rejected.

///|
test "A-4 reflect rejects write access" {
  let r = run_extract(
    "#custom.reflect(granularity=\"props\", access=\"write\")\npub struct S {\n  a : Int\n}",
    false,
  )
  assert_true(contains_kind(r, "EBadAttr"))
}

///|
test "A-4 reflect rejects methods key and bad granularity" {
  let r1 = run_extract(
    "#custom.reflect(granularity=\"props\", methods=true)\npub struct S {\n  a : Int\n}",
    false,
  )
  assert_true(contains_kind(r1, "EBadAttr"))
  let r2 = run_extract(
    "#custom.reflect(granularity=\"everything\")\npub struct S {\n  a : Int\n}",
    false,
  )
  assert_true(contains_kind(r2, "EBadAttr"))
}

///|
/// A-5 negative 1: @param name not in signature.

///|
test "A-5 param name mismatch" {
  let r = run_extract(
    "/// doc\n/// @param wrongname description\npub fn f(a : Int) -> Int { a }",
    false,
  )
  assert_true(contains_kind(r, "ESignatureMismatch"))
}

///|
/// A-5 negative 2: reflect pointing at non-pub member (INV-R4 pub-only,
/// validated against DeclAst is_pub, not .mbti — recorded decision).

///|
test "A-5 reflect non-pub target" {
  let r = run_extract(
    "#custom.reflect(granularity=\"props\")\npriv struct Hidden {\n  a : Int\n}",
    false,
  )
  assert_true(contains_kind(r, "EBadAttr"))
  assert_eq(r.reflects.length(), 0)
}

///|
/// A-5 positive control: pub target passes pub-only validation.

///|
test "A-5 reflect pub target passes" {
  let r = run_extract(
    "#custom.reflect(granularity=\"full\")\npub struct Open {\n  a : Int\n}", false,
  )
  assert_eq(r.diagnostics.length(), 0)
  assert_eq(r.reflects.length(), 1)
}

///|
/// WI41: multiple `#custom.reflect` entries materialize as ONE artifact —
/// only the first accepted entry claims the first delta slot (§4.2), the
/// rest render as plain keys of the same `delta:` list.

///|
test "materialize multi-entry artifact claims first delta slot once" {
  let src = "#custom.reflect(granularity=\"props\", access=\"read\")\npub struct A {\n  x : Int\n}\n\n///|\n#custom.reflect(granularity=\"full\")\npub struct B {\n  y : Int\n}"
  let r = run_extract(src, false)
  assert_eq(r.diagnostics.length(), 0)
  assert_eq(r.reflects.length(), 2)
  assert_true(r.reflects[0].first_delta)
  assert_false(r.reflects[1].first_delta)
  let text = @doc_meta.render_delta("docmeta_fixtures", r.reflects) catch {
    _ => "ERR"
  }
  assert_true(@doc_meta.validate_delta(text))
  assert_true(text.contains("key: A"))
  assert_true(text.contains("key: B"))
}

///|
/// materialize: GENERATED header, schema keys, conflict fail-fast.

///|
test "materialize renders generated delta and fails fast" {
  let e1 : @doc_meta.ReflectEntry = {
    key: "S",
    granularity: "props",
    access: Some("read"),
    span: { start_line: 1, start_col: 1, end_line: 1, end_col: 1, },
    first_delta: true,
  }
  let text = @doc_meta.render_delta("docmeta_fixtures", [e1]) catch {
    _ => "ERR"
  }
  assert_true(text.has_prefix("# GENERATED — DO NOT EDIT"))
  assert_true(@doc_meta.validate_delta(text))
  // key conflict: same member twice
  let dup = try {
    let _ = @doc_meta.render_delta("docmeta_fixtures", [e1, e1])
    false
  } catch {
    EBadAttr(..) => true
    _ => false
  }
  assert_true(dup)
  // first-delta slot conflict: two first_delta claims
  let e2 : @doc_meta.ReflectEntry = {
    key: "T",
    granularity: "full",
    access: None,
    span: { start_line: 2, start_col: 1, end_line: 2, end_col: 1, },
    first_delta: true,
  }
  let first_conflict = try {
    let _ = @doc_meta.render_delta("docmeta_fixtures", [e1, e2])
    false
  } catch {
    EBadAttr(..) => true
    _ => false
  }
  assert_true(first_conflict)
}

///|
/// orphan doc surfaces on the unified face.

///|
test "orphan doc diagnostic surfaces" {
  let r = run_extract("/// orphan\n\nref + 1\nfn real() {}", false)
  assert_true(contains_kind(r, "EOrphanDoc"))
}

///|
/// unclosed string surfaces as ELex and collection continues (INV-D5).

///|
test "lex error recovery keeps extraction going" {
  let r = run_extract("let s = \"oops\nfn real() {}", false)
  assert_true(contains_kind(r, "ELex"))
  assert_eq(r.decls.length(), 2)
}

///|
/// feature report is stable-sorted (A-6).

///|
test "feature report sorted" {
  let reg = @doc_meta.AttrRegistry::new()
  @doc_meta.install_builtin_codecs(reg)
  let r = @doc_meta.extract(
    [
      ("b.mbt", "#custom.feature(id=\"zeta\")\npub fn zf() -> Int { 1 }"),
      ("a.mbt", "#custom.feature(id=\"alpha\")\npub fn af() -> Int { 1 }"),
    ],
    reg,
    false,
  )
  let lines = @doc_meta.feature_report(r)
  assert_eq(lines.length(), 2)
  assert_true(lines[0].contains("alpha"))
  assert_true(lines[1].contains("zeta"))
}
