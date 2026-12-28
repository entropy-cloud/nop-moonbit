/// nop-compat runner core — WI2 carrier guard + flip tool + report-cli column
/// support, on inline fixtures (independent of the real embedded corpus).
/// Matrix fixtures are generated through parse/serialize/flip — never
/// hand-edited matrix text.

///|
fn flip_fixture() -> String raise {
  let base =
    #|{"schema": "nop-compat-support-matrix/1", "suiteVersion": "0.1.0",
    #|  "backends": {"moonbit": {"default": {"status": "not-run", "reason": "missing-capability", "note": "default note"},
    #|    "surfaces": {"dsl": {"status": "not-run", "reason": "missing-capability", "note": "dsl note"}},
    #|    "caseOverrides": {}},
    #|    "recorder-nop": {"default": {"status": "pass", "note": "baseline"},
    #|    "surfaces": {}, "caseOverrides": {}}}}
  let matrix = match parse_support_matrix(base) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  // generate the pass override through the flip tool — never hand-edited
  let flipped = match
    flip_override(matrix, "moonbit", "dsl:xdef#basic", Some("wi3-dsl-exec")) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  serialize_support_matrix(flipped)
}

///|
/// WI2 carrier guard: a non-host-unavailable not-run override entry requires a
/// carrier; a missing one is a typed Err at parse_support_matrix (same layer
/// as the dangling-override guard in check_matrix_registry — that one is
/// registry-relative, this one is registry-independent).
test "support matrix: override without carrier is a typed Err at parse" {
  let text =
    #|{"schema": "nop-compat-support-matrix/1", "suiteVersion": "0.1.0",
    #|  "backends": {"moonbit": {"default": {"status": "pass"},
    #|    "caseOverrides": {"dsl:xdef#basic": {"status": "not-run", "reason": "missing-capability"}}}}}
  match parse_support_matrix(text) {
    Err(e) => {
      assert_eq(e.contains("caseOverrides.dsl:xdef#basic"), true)
      assert_eq(e.contains("requires a 'carrier'"), true)
    }
    Ok(_) => fail("carrier guard must reject a carrier-less gap override")
  }
}

///|
test "support matrix: override with carrier parses and host-unavailable is exempt" {
  let with_carrier =
    #|{"schema": "nop-compat-support-matrix/1", "suiteVersion": "0.1.0",
    #|  "backends": {"moonbit": {"default": {"status": "pass"},
    #|    "caseOverrides": {"dsl:xdef#basic": {"status": "not-run", "reason": "missing-capability", "carrier": "wi3-dsl-exec", "note": "gap"}}}}}
  let matrix = match parse_support_matrix(with_carrier) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  let entry = match matrix_entry_for(matrix, "moonbit", "dsl:xdef#basic") {
    Ok(e) => e
    Err(_) => panic()
  }
  assert_eq(entry.carrier, Some("wi3-dsl-exec"))
  // host-unavailable blockers are host-side, not port-side: carrier exempt
  let host_down =
    #|{"schema": "nop-compat-support-matrix/1", "suiteVersion": "0.1.0",
    #|  "backends": {"moonbit": {"default": {"status": "pass"},
    #|    "caseOverrides": {"http:REST#get": {"status": "not-run", "reason": "host-unavailable"}}}}}
  assert_eq(parse_support_matrix(host_down) is Ok(_), true)
  // pass overrides never require a carrier
  let pass_override =
    #|{"schema": "nop-compat-support-matrix/1", "suiteVersion": "0.1.0",
    #|  "backends": {"moonbit": {"default": {"status": "not-run", "reason": "missing-capability"},
    #|    "caseOverrides": {"dsl:xdef#basic": {"status": "pass"}}}}}
  assert_eq(parse_support_matrix(pass_override) is Ok(_), true)
  // a non-string carrier is rejected
  let bad_carrier =
    #|{"schema": "nop-compat-support-matrix/1", "suiteVersion": "0.1.0",
    #|  "backends": {"moonbit": {"default": {"status": "pass"},
    #|    "caseOverrides": {"dsl:xdef#basic": {"status": "not-run", "reason": "missing-capability", "carrier": 7}}}}}
  assert_eq(parse_support_matrix(bad_carrier) is Err(_), true)
}

///|
/// WI2 carrier uniqueness: within one backend a carrier id must not be claimed
/// by multiple override entries that could co-activate for the same case;
/// cross-backend reuse of an id is allowed (independent ports).
test "support matrix: duplicate carrier in one backend is Err, cross-backend ok" {
  let duplicate =
    #|{"schema": "nop-compat-support-matrix/1", "suiteVersion": "0.1.0",
    #|  "backends": {"moonbit": {"default": {"status": "pass"},
    #|    "caseOverrides": {
    #|      "dsl:xdef#basic": {"status": "not-run", "reason": "missing-capability", "carrier": "wi3-dsl-exec"},
    #|      "dsl:xmeta#delta": {"status": "not-run", "reason": "missing-capability", "carrier": "wi3-dsl-exec"}}}}}
  match parse_support_matrix(duplicate) {
    Err(e) => {
      assert_eq(
        e.contains("claimed by both caseOverrides.dsl:xdef#basic"),
        true,
      )
      assert_eq(e.contains("carrier uniqueness"), true)
    }
    Ok(_) => fail("duplicate carrier within a backend must be rejected")
  }
  let cross_backend =
    #|{"schema": "nop-compat-support-matrix/1", "suiteVersion": "0.1.0",
    #|  "backends": {
    #|    "moonbit": {"default": {"status": "pass"},
    #|      "caseOverrides": {"dsl:xdef#basic": {"status": "not-run", "reason": "missing-capability", "carrier": "gap-1"}}},
    #|    "recorder-nop": {"default": {"status": "pass"},
    #|      "caseOverrides": {"dsl:xdef#basic": {"status": "not-run", "reason": "missing-capability", "carrier": "gap-1"}}}}}
  assert_eq(parse_support_matrix(cross_backend) is Ok(_), true)
}

///|
/// WI2 flip tool round-trip: flip pass → not-run → pass through the same
/// parse/serialize path; the double flip reproduces the serialized input
/// byte-for-byte and the input matrix is not mutated.
test "flip: pass → not-run → pass round-trips byte-identically" {
  let original_text = flip_fixture()
  let original = match parse_support_matrix(original_text) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  // entry flips to not-run with the supplied carrier
  let down = match
    flip_override(original, "moonbit", "dsl:xdef#basic", Some("wi3-dsl-exec")) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  assert_eq(
    matrix_entry_for(original, "moonbit", "dsl:xdef#basic")
    is Ok({ status: Pass, .. }),
    true,
  )
  let down_text = serialize_support_matrix(down)
  let down2 = match parse_support_matrix(down_text) {
    Ok(m) => m
    Err(e) => fail("flipped matrix must re-parse: \{e}")
  }
  let entry = match matrix_entry_for(down2, "moonbit", "dsl:xdef#basic") {
    Ok(e) => e
    Err(_) => panic()
  }
  assert_eq(entry.status, NotRun)
  assert_eq(entry.reason, Some(MissingCapability))
  assert_eq(entry.carrier, Some("wi3-dsl-exec"))
  // untouched faces survive the flip byte-identically
  let before = match matrix_entry_for(original, "moonbit", "http:REST#get") {
    Ok(e) => e
    Err(_) => panic()
  }
  let after = match matrix_entry_for(down2, "moonbit", "http:REST#get") {
    Ok(e) => e
    Err(_) => panic()
  }
  assert_eq(before.status, after.status)
  assert_eq(before.note, after.note)
  // flip back: carrier preserved, no not_run_carrier needed
  let up = match flip_override(down2, "moonbit", "dsl:xdef#basic", None) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  assert_eq(serialize_support_matrix(up), original_text)
}

///|
test "flip: error paths" {
  let text = flip_fixture()
  let matrix = match parse_support_matrix(text) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  // flipping to not-run without any carrier source is Err
  assert_eq(
    flip_override(matrix, "moonbit", "dsl:xdef#basic", None) is Err(_),
    true,
  )
  // unknown backend and undeclared surface prefix are Err
  assert_eq(
    flip_override(matrix, "ghost", "dsl:xdef#basic", Some("c")) is Err(_),
    true,
  )
  assert_eq(
    match flip_override(matrix, "moonbit", "nopath#basic", Some("c")) {
      Err(e) => e.contains("'<surface>:'")
      Ok(_) => false
    },
    true,
  )
}

///|
/// WI2 report-cli evidence columns: per-backend default/surfaces/caseOverrides
/// summary as additive JSON next to the unchanged nop-compat-report/1 core.
test "matrix backend columns: additive evidence shape" {
  let text = flip_fixture()
  let matrix = match parse_support_matrix(text) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  let columns = matrix_backend_columns(matrix)
  let text_form = columns.stringify()
  assert_eq(text_form.contains("\"default\":\"not-run\""), true)
  assert_eq(text_form.contains("\"dsl\":\"not-run\""), true)
  assert_eq(text_form.contains("\"caseOverrides\":1"), true)
  assert_eq(text_form.contains("\"recorder-nop\""), true)
}
