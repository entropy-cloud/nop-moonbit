/// nop-compat runner — `dsl:xt` / XPath posture contract vectors (WI8).
///
/// Declaration/registration plan WI8: zero behavior extension, zero matrix
/// flip. This file pins the runner-side not-run POSTURE only:
/// - the 4 frozen `dsl:xt` validate cases resolve through the embedded
///   registry derivation to `not-run(missing-capability)` (no MoonBit XT
///   file loader; xt.xdef validation-face integration = deferred) — never a
///   silent `flip_override` to pass (xt.md §d wording);
/// - the flipped set stays exactly the 6 WI6/WI7 machine-derived
///   caseOverrides (2 xlang reject + 4 xpl render + 4 cli:convert, WI9);
/// - the dsl surface note carries the WI8 gate wording (ISS-0054) and the
///   xpath no-independent-contract declaration.
///
/// `xlang.evaluate` structural refusal: already covered by the WI6 vector
/// "xlang evaluate action is refused by the adapter" in
/// `driver_xlang_tests.mbt` (SPI refusal → not-run posture); its
/// gate=ISS-0054 wording lives on the support-matrix dsl surface entry and
/// is re-pinned here via the note-content vector below.
///
/// XPath subset boundary (fail-loud `POpUnknown`/`PSyntax`/`PEval`/
/// `PUnsupported`): semantics are owned by the module test face
/// (`modules/nop-xpath/src/path/path_test.mbt` — boundary negative vectors;
/// `xt_test.mbt` — rule-engine matrix). Runner-side posture comment only:
/// the runner has no XPath adapter and no `dsl:xpath` contract (xt.md §a:
/// no independent external channel; indirect coverage via xpl.render,
/// pinning scope adjudicated owner doc §12.7, gap registered §12.6 ④).
/// No XPath semantics are reimplemented here.

///|
/// Embedded registry parsed once for the posture vectors below.
fn wi8_posture_matrix() -> SupportMatrix {
  let registry = embed_registry_table()
  match parse_support_matrix(registry.matrix_json) {
    Ok(m) => m
    Err(e) => abort("embedded matrix parse failed: \{e}")
  }
}

///|
/// The 4 frozen dsl:xt cases resolve to not-run + missing-capability
/// through the embedded derivation — no flip_override, no XT loader
/// posture drift. [V]
test "xt frozen cases stay not-run missing-capability without flip" {
  let matrix = wi8_posture_matrix()
  let ids = [
    "dsl:xt#xt-simple-value-validate", "dsl:xt#xt-template-apply-validate", "dsl:xt#xt-mapping-inherits-validate",
    "dsl:xt#xt-complex-example-validate",
  ]
  for id in ids {
    let e = match matrix_entry_for(matrix, "moonbit", id) {
      Ok(e) => e
      Err(e) => abort(e)
    }
    assert_eq(e.status, NotRun)
    assert_eq(e.reason, Some(MissingCapability))
    // no explicit override exists for xt cases: the not-run posture comes
    // from the dsl surface entry, never from a caseOverride flip.
    match matrix.case_overrides.get("moonbit") {
      Some(overrides) => assert_eq(overrides.contains(id), false)
      None => abort("moonbit backend missing from embedded matrix")
    }
  }
}

///|
/// The flipped set stays exactly the WI6/WI7/WI9 machine-derived
/// caseOverrides (2 xlang reject + 4 xpl render + 4 cli:convert — WI8
/// landed zero new flips; WI9 adds exactly the 4 cli:convert ids). [V]
test "embedded matrix keeps exactly the ten WI6/WI7/WI9 pass overrides" {
  let matrix = wi8_posture_matrix()
  let overrides = match matrix.case_overrides.get("moonbit") {
    Some(o) => o
    None => abort("moonbit backend missing from embedded matrix")
  }
  assert_eq(matrix.overridden_ids.length(), 10)
  assert_eq(overrides.contains("dsl:xlang#xrun-unknown-root-tag-cli-gap"), true)
  assert_eq(overrides.contains("dsl:xlang#xrun-unknown-tag-attr-cli-gap"), true)
  assert_eq(overrides.contains("dsl:xpl#render-text-loop"), true)
  assert_eq(overrides.contains("dsl:xpl#render-xml-interp"), true)
  assert_eq(overrides.contains("dsl:xpl#render-error-bad-template"), true)
  assert_eq(overrides.contains("dsl:xpl#render-undefined-function"), true)
  assert_eq(overrides.contains("cli:convert#record-mapping-xml-to-yaml"), true)
  assert_eq(overrides.contains("cli:convert#record-mapping-yaml-to-xml"), true)
  assert_eq(overrides.contains("cli:convert#dict-yaml-to-xml"), true)
  assert_eq(
    overrides.contains("cli:convert#error-unsupported-target-format"),
    true,
  )
  for entry in overrides.values() {
    assert_eq(entry.status, Pass)
    assert_eq(entry.reason, None)
  }
}

///|
/// The dsl surface note carries the WI8 declaration wording: xt
/// missing-capability basis, xpath no-independent-contract + indirect
/// coverage adjudication, and the unchanged ISS-0054 evaluation gate. [S
/// support-matrix dsl note; owner doc §12.5/§12.6/§12.7]
test "dsl surface note carries WI8 gate and xpath declaration wording" {
  let matrix = wi8_posture_matrix()
  let surfaces = match matrix.surfaces.get("moonbit") {
    Some(s) => s
    None => abort("moonbit surfaces missing from embedded matrix")
  }
  let dsl = match surfaces.get("dsl") {
    Some(e) => e
    None => abort("dsl surface entry missing")
  }
  let note = match dsl.note {
    Some(n) => n
    None => abort("dsl surface note missing")
  }
  assert_eq(note.contains("WI8"), true)
  assert_eq(note.contains("ISS-0054"), true)
  assert_eq(note.contains("missing-capability"), true)
  assert_eq(note.contains("no independent external contract"), true)
  assert_eq(note.contains("xpl.render"), true)
  assert_eq(dsl.status, NotRun)
  assert_eq(dsl.reason, Some(MissingCapability))
}
