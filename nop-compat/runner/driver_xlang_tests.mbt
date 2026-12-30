/// nop-compat runner — `dsl:xlang` reject-face contract vectors (WI6).
///
/// Inline fixtures mirroring the two frozen channel-gap cases verbatim
/// (`nop-compat/suite/cases/dsl/xlang/*/input/xrun` + their
/// `expected/validate-result.json`) — a suite-form inline regression
/// baseline, not a suite edit. The frozen expected envelope is compared
/// through the existing runner core comparator (`json_normalized_excluding`)
/// — zero comparator reimplementation. Error codes are asserted on the
/// verdict level (the frozen envelope shape does not carry codes).

///|
/// Frozen case input: dsl:xlang#xrun-unknown-root-tag-cli-gap.
let xrun_bad_root_text : String = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<c:not-a-script xmlns:c=\"com.credbones.c\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n</c:not-a-script>"

///|
/// Frozen case input: dsl:xlang#xrun-unknown-tag-attr-cli-gap.
let xrun_bad_attr_text : String = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<c:script xmlns:c=\"com.credbones.c\" xmlns:x=\"/nop/schema/xdsl.xdef\" bogusAttr=\"1\">\n</c:script>"

///|
/// Legal-form positive control (Nop probe: `[OK] good.xrun`, exit 0).
let xrun_legal_text : String = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<c:script xmlns:c=\"com.credbones.c\" xmlns:x=\"/nop/schema/xdsl.xdef\" lang=\"xpl\">\n return 1+1\n</c:script>"

///|
/// Frozen expected envelope (both reject cases share this shape).
let xrun_frozen_expected_json : String = "{\n  \"exitCode\": 1,\n  \"files\": [\n    {\n      \"file\": \"xrun/bad-root.xrun\",\n      \"status\": \"FAIL\"\n    }\n  ],\n  \"summary\": \"1 of 1 file(s) failed.\"\n}"

///|
/// Dispatch the validate action, aborting on a typed Err (test-authoring
/// bug by construction — validate never refuses a well-formed request).
fn xrun_exec(path : String, text : String) -> DriverOutput {
  match dispatch(xrun_validate_driver(), xrun_request(path, text)) {
    Ok(o) => o
    Err(e) => abort("xlang.validate refused: \{e}")
  }
}

///|
/// xlang.validate request over one inline file (params.files contract form).
fn xrun_request(path : String, text : String) -> DriverRequest {
  let files : Map[String, String] = Map([])
  files.set(path, text)
  let params : Json = tj("{\"files\": [\"\{path}\"]}")
  DriverRequest::{
    surface: "dsl",
    feature: "xlang",
    action: "xlang.validate",
    params,
    files,
  }
}

///|
/// bad-root frozen shape: unknown root tag → FAIL + not-allow-unknown-tag,
/// envelope equals the frozen expected file under json-normalized. [V]
test "xlang validate bad-root reject face matches frozen contract" {
  let out = xrun_exec("xrun/bad-root.xrun", xrun_bad_root_text)
  let v = xrun_validate_content("xrun/bad-root.xrun", xrun_bad_root_text)
  assert_eq(v.ok, false)
  assert_eq(v.error_code, Some(xrun_err_not_allow_unknown_tag()))
  let expected : Json = @json.parse(
    xrun_frozen_expected_json,
    preserve_number_repr=true,
  ) catch {
    _ => panic()
  }
  match json_normalized_excluding(out.body, expected, []) {
    Ok(true) => ()
    other => assert_eq(other, Ok(true))
  }
}

///|
/// bad-attr frozen shape: legal c:script root + unknown attr → FAIL +
/// unknown-tag-attr with allowedNames=[lang, args, returnType]. [V]
test "xlang validate bad-attr reject face matches frozen contract" {
  let v = xrun_validate_content("xrun/bad-attr.xrun", xrun_bad_attr_text)
  assert_eq(v.ok, false)
  assert_eq(v.error_code, Some(xrun_err_unknown_tag_attr()))
  assert_eq(v.allowed_names, Some("lang, args, returnType"))
  let out = xrun_exec("xrun/bad-attr.xrun", xrun_bad_attr_text)
  let body_text = out.body.stringify(indent=2)
  assert_eq(body_text.contains("\"exitCode\": 1"), true)
  assert_eq(body_text.contains("\"FAIL\""), true)
  assert_eq(body_text.contains("1 of 1 file(s) failed."), true)
}

///|
/// Legal `<c:script lang="xpl">` loads-accept (exitCode 0). [V]
test "xlang validate legal c:script form is accepted" {
  let v = xrun_validate_content("xrun/good.xrun", xrun_legal_text)
  assert_eq(v.ok, true)
  assert_eq(v.error_code, None)
  let out = xrun_exec("xrun/good.xrun", xrun_legal_text)
  assert_eq(out.body.stringify().contains("\"exitCode\":0"), true)
  assert_eq(out.body.stringify().contains("All 1 file(s) passed."), true)
}

///|
/// Legal `<c:break>`-root and `<macro:var>`-root forms load-accept
/// (P2-1 vocabulary-gap fix: full 30-tag InternalTagCompilers registry,
/// incl. c:break + 5 macro:* — a legal Nop form must not FAIL here). [S]
test "xlang validate legal c:break and macro root forms are accepted" {
  let break_text = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<c:break xmlns:c=\"com.credbones.c\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n</c:break>"
  let macro_text = "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<macro:var xmlns:macro=\"com.credbones.m\" xmlns:x=\"/nop/schema/xdsl.xdef\" name=\"x\">\n</macro:var>"
  assert_eq(xrun_validate_content("xrun/b.xrun", break_text).ok, true)
  assert_eq(xrun_validate_content("xrun/m.xrun", macro_text).ok, true)
  assert_eq(
    xrun_exec("xrun/b.xrun", break_text).body
    .stringify()
    .contains("\"exitCode\":0"),
    true,
  )
}

///|
/// Codes are per-case exclusive: the bad-root verdict never carries the
/// attr code and vice versa (逐 case 对号，不得混用). [V]
test "xlang validate reject codes stay per-case exclusive" {
  let root_v = xrun_validate_content("xrun/bad-root.xrun", xrun_bad_root_text)
  let attr_v = xrun_validate_content("xrun/bad-attr.xrun", xrun_bad_attr_text)
  assert_eq(root_v.error_code == Some(xrun_err_unknown_tag_attr()), false)
  assert_eq(attr_v.error_code == Some(xrun_err_not_allow_unknown_tag()), false)
}

///|
/// Malformed XML fails loud without an invented code. [U] marked.
test "xlang validate malformed xml fails loud without claimed code" {
  let v = xrun_validate_content("xrun/broken.xrun", "<c:script><oops>")
  assert_eq(v.ok, false)
  assert_eq(v.error_code, None)
  assert_eq(v.detail.map(fn(d) { d.contains("[U:") }), Some(true))
}

///|
/// `xlang.evaluate` stays unsupported (capability gate=ISS-0054): the SPI
/// refuses it, so the execution loop maps it to
/// not-run(unsupported-backend). [S driver §d]
test "xlang evaluate action is refused by the adapter" {
  assert_eq(
    Driver::supports(xrun_validate_driver(), "dsl", "xlang", "xlang.evaluate"),
    false,
  )
  let files : Map[String, String] = Map([])
  let request : DriverRequest = DriverRequest::{
    surface: "dsl",
    feature: "xlang",
    action: "xlang.evaluate",
    params: tj("{}"),
    files,
  }
  match dispatch(xrun_validate_driver(), request) {
    Err(_) => ()
    Ok(_) => abort("xlang.evaluate must be refused")
  }
}

///|
/// Registration path: dsl:xlang IS a declared suite contract (14-contract
/// list), so the adapter registers cleanly and lookup resolves (INV-WI1-R1
/// satisfied — unlike the undeclared dsl:rule precedent). [S suite.json]
test "xlang adapter registers against the declared dsl:xlang contract" {
  let suite = match parse_suite(pinned_suite_json()) {
    Ok(s) => s
    Err(e) => abort("fixture suite parse failed: \{e}")
  }
  let registry : DriverRegistry = DriverRegistry::new()
  match registry.declare_contracts(suite) {
    Ok(_) => ()
    Err(e) => abort("declare_contracts failed: \{e}")
  }
  match registry.register("dsl", "xlang", xrun_validate_driver()) {
    Ok(_) => ()
    Err(e) => abort("register dsl:xlang failed: \{e}")
  }
  assert_eq(registry.lookup("dsl", "xlang") is Some(_), true)
  match registry.register("dsl", "xlang", xrun_validate_driver()) {
    Err(_) => ()
    Ok(_) => abort("double registration must be rejected")
  }
}

///|
/// Matrix flip landed machine-derived: the embedded registry matrix
/// resolves the two frozen reject cases to `pass` (no reason) while the dsl
/// surface entry stays not-run(missing-capability) for the remaining dsl
/// cases (override > surface resolution). [V]
test "support matrix flip resolves frozen xlang reject cases to pass" {
  let registry = embed_registry_table()
  let matrix = match validate_registry_table(registry) {
    Ok(m) => m
    Err(e) => abort("embedded matrix invalid: \{e}")
  }
  let root_e = match
    matrix_entry_for(
      matrix, "moonbit", "dsl:xlang#xrun-unknown-root-tag-cli-gap",
    ) {
    Ok(e) => e
    Err(e) => abort(e)
  }
  let attr_e = match
    matrix_entry_for(
      matrix, "moonbit", "dsl:xlang#xrun-unknown-tag-attr-cli-gap",
    ) {
    Ok(e) => e
    Err(e) => abort(e)
  }
  assert_eq(root_e.status, Pass)
  assert_eq(root_e.reason, None)
  assert_eq(attr_e.status, Pass)
  assert_eq(attr_e.reason, None)
  // dsl surface interaction: a non-overridden dsl case still resolves to
  // the surface entry (not-run, missing-capability).
  let other = match
    matrix_entry_for(matrix, "moonbit", "dsl:xdef#extends-basic") {
    Ok(e) => e
    Err(e) => abort(e)
  }
  assert_eq(other.status, NotRun)
  assert_eq(other.reason, Some(MissingCapability))
  // full-registry report derivation stays consistent with the flipped
  // matrix (report-cli path).
  let report = match report_from_registry(registry) {
    Ok(r) => r
    Err(e) => abort("report derivation failed: \{e}")
  }
  let summary = report_summary(report)
  assert_eq(summary.status, NotRun)
}
