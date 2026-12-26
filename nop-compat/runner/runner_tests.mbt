/// nop-compat runner core — offline unit tests.
///
/// Inline string fixtures only; zero runtime filesystem reads; runs on all
/// four backends (wasm / wasm-gc / js / native).

///|
test "suite: valid full manifest parses" {
  let text =
    #|
    #|{
    #|  "schema": "nop-compat-suite/1",
    #|  "suiteVersion": "0.1.0",
    #|  "caseSchema": "nop-compat-case/1",
    #|  "surfaces": ["http", "dsl", "format"],
    #|  "comparators": ["json-normalized", "text-exact"],
    #|  "drivers": [
    #|    {"surface": "http", "feature": "NopAuthApi", "contract": "drivers/http/NopAuthApi.md"}
    #|  ],
    #|  "cases": [
    #|    {"id": "http:NopAuthApi#get-by-id", "path": "cases/http/NopAuthApi/get-by-id"}
    #|  ],
    #|  "suiteDigest": "adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423"
    #|}
    #|
  let r = parse_suite(text)
  let m = match r {
    Ok(m) => m
    Err(_) => panic()
  }
  assert_eq(m.suite_version, "0.1.0")
  assert_eq(m.surfaces[0], "http")
  assert_eq(m.comparators[1], "text-exact")
  assert_eq(m.drivers[0].contract, "drivers/http/NopAuthApi.md")
  assert_eq(m.cases[0].path, "cases/http/NopAuthApi/get-by-id")
}

///|
test "suite: rejects wrong schema constant" {
  let r = parse_suite("{\"schema\": \"nop-compat-suite/2\"}")
  assert_eq(r is Err(_), true)
}

///|
test "suite: rejects non-semver suiteVersion" {
  let r = parse_suite(
    "{\"schema\": \"nop-compat-suite/1\", \"suiteVersion\": \"1.0\"}",
  )
  assert_eq(r is Err(_), true)
}

///|
test "suite: rejects surface outside frozen enum" {
  let r = parse_suite(
    "{\"schema\": \"nop-compat-suite/1\", \"surfaces\": [\"soap\"]}",
  )
  assert_eq(r is Err(_), true)
}

///|
test "suite: rejects surfaces breaking canonical order" {
  let r = parse_suite(
    "{\"schema\": \"nop-compat-suite/1\", \"surfaces\": [\"http\", \"dsl\", \"graphql\"]}",
  )
  assert_eq(r is Err(_), true)
}

///|
test "suite: rejects unknown comparator" {
  let r = parse_suite(
    "{\"schema\": \"nop-compat-suite/1\", \"surfaces\": [\"http\"], \"comparators\": [\"regex\"]}",
  )
  assert_eq(r is Err(_), true)
}

///|
test "suite: rejects case id inconsistent with registry path" {
  let text =
    #|
    #|{"schema": "nop-compat-suite/1", "surfaces": ["http"],
    #| "comparators": ["json-normalized"],
    #| "cases": [{"id": "http:Api#get", "path": "cases/http/Api/other"}],
    #| "suiteDigest": "adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423"}
    #|
  let r = parse_suite(text)
  assert_eq(r is Err(_), true)
}

///|
test "suite: rejects invalid digest shape" {
  let text =
    #|
    #|{"schema": "nop-compat-suite/1", "surfaces": ["http"],
    #| "comparators": ["json-normalized"], "cases": [],
    #| "suiteDigest": "NOTAHASH"}
    #|
  let r = parse_suite(text)
  assert_eq(r is Err(_), true)
}

///|
test "suite: rejects unknown root key" {
  let r = parse_suite("{\"schema\": \"nop-compat-suite/1\", \"extra\": 1}")
  assert_eq(r is Err(_), true)
}

///|
test "suite: rejects uppercase scenario in id" {
  let r = decompose_case_id("http:Api#Get")
  assert_eq(r is Err(_), true)
}

///|
test "suite: case_dir_of derives the id-mapped path" {
  assert_eq(
    case_dir_of("dsl:xdef#extends-basic"),
    Ok("cases/dsl/xdef/extends-basic"),
  )
}

///|
fn valid_case_text() -> String {
  let text =
    #|
    #|{
    #|  "schema": "nop-compat-case/1",
    #|  "id": "dsl:xdef#extends-basic",
    #|  "title": "xdef x:extends inherits base attributes",
    #|  "surface": "dsl",
    #|  "feature": "xdef",
    #|  "scenario": "extends-basic",
    #|  "steps": [
    #|    {
    #|      "id": "load",
    #|      "action": "dsl.load",
    #|      "input": {"root": "input", "entry": "child.xdef", "params": {"vfsMode": "workspace"}},
    #|      "expected": {"file": "expected/load-result.json", "comparator": "json-normalized"},
    #|      "assertions": [
    #|        {"type": "json-pointer-equals", "pointer": "/accepted", "value": true}
    #|      ],
    #|      "codeChecks": ["rollback-visible"]
    #|    },
    #|    {
    #|      "id": "render",
    #|      "action": "dsl.evaluate",
    #|      "input": {
    #|        "entry": "template.xpl",
    #|        "params": {"name": "bound"}
    #|      },
    #|      "bindings": {"name": {"step": "load", "pointer": "/doc/name"}},
    #|      "expected": {"file": "expected/rendered.txt", "comparator": "text-exact"}
    #|    }
    #|  ]
    #|}
  text
}

///|
test "case: valid manifest with bindings, assertions, codeChecks parses" {
  let r = parse_case(valid_case_text())
  let c = match r {
    Ok(c) => c
    Err(_) => panic()
  }
  assert_eq(c.steps.length(), 2)
  assert_eq(c.steps[1].bindings["name"].step, "load")
  assert_eq(c.steps[1].bindings["name"].pointer, "/doc/name")
  assert_eq(c.steps[0].code_checks[0], "rollback-visible")
}

///|
test "case: rejects id inconsistent with surface/feature/scenario" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "dsl:xdef#other-name",
    #| "title": "t", "surface": "dsl", "feature": "xdef", "scenario": "extends-basic",
    #| "steps": [{"id": "load", "action": "dsl.load",
    #|            "expected": {"file": "expected/out.json", "comparator": "json-normalized"}}]}
    #|
  let r = parse_case(text)
  assert_eq(r is Err(_), true)
}

///|
test "case: rejects path escaping the case directory" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "dsl:xdef#basic", "title": "t",
    #| "surface": "dsl", "feature": "xdef", "scenario": "basic",
    #| "steps": [{"id": "load", "action": "dsl.load",
    #|            "expected": {"file": "../outside.json", "comparator": "json-normalized"}}]}
    #|
  let r = parse_case(text)
  assert_eq(r is Err(_), true)
}

///|
test "case: rejects absolute expected path" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "dsl:xdef#basic", "title": "t",
    #| "surface": "dsl", "feature": "xdef", "scenario": "basic",
    #| "steps": [{"id": "load", "action": "dsl.load",
    #|            "expected": {"file": "/etc/passwd", "comparator": "json-normalized"}}]}
    #|
  let r = parse_case(text)
  assert_eq(r is Err(_), true)
}

///|
test "case: rejects assertion outside the frozen vocabulary" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "dsl:xdef#basic", "title": "t",
    #| "surface": "dsl", "feature": "xdef", "scenario": "basic",
    #| "steps": [{"id": "load", "action": "dsl.load",
    #|            "expected": {"file": "expected/out.json", "comparator": "json-normalized"},
    #|            "assertions": [{"type": "snapshots-equal", "pointer": "/a"}]}]}
    #|
  let r = parse_case(text)
  assert_eq(r is Err(_), true)
}

///|
test "case: rejects numeric-close with no declared tolerance" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "format:json#roundtrip", "title": "t",
    #| "surface": "format", "feature": "json", "scenario": "roundtrip",
    #| "steps": [{"id": "dec", "action": "format.decode",
    #|            "expected": {"file": "expected/out.json", "comparator": "numeric-close"},
    #|            "assertions": [{"type": "numeric-close", "pointer": "/pi", "value": 3.14}]}]}
    #|
  let r = parse_case(text)
  assert_eq(r is Err(_), true)
}

///|
test "case: rejects binding referencing a later step" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "dsl:xdef#basic", "title": "t",
    #| "surface": "dsl", "feature": "xdef", "scenario": "basic",
    #| "steps": [
    #|   {"id": "first", "action": "dsl.load",
    #|    "input": {"params": {"x": null}, "bindings": {"x": {"step": "second", "pointer": "/v"}}},
    #|    "expected": {"file": "expected/out.json", "comparator": "json-normalized"}},
    #|   {"id": "second", "action": "dsl.evaluate",
    #|    "expected": {"file": "expected/out2.json", "comparator": "text-exact"}}
    #| ]}
    #|
  let r = parse_case(text)
  assert_eq(r is Err(_), true)
}

///|
test "case: rejects duplicate step ids" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "dsl:xdef#basic", "title": "t",
    #| "surface": "dsl", "feature": "xdef", "scenario": "basic",
    #| "steps": [
    #|   {"id": "load", "action": "dsl.load",
    #|    "expected": {"file": "expected/out.json", "comparator": "json-normalized"}},
    #|   {"id": "load", "action": "dsl.load",
    #|    "expected": {"file": "expected/out.json", "comparator": "json-normalized"}}
    #| ]}
    #|
  let r = parse_case(text)
  assert_eq(r is Err(_), true)
}

///|
test "case: rejects invalid JSON Pointer in assertion" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "dsl:xdef#basic", "title": "t",
    #| "surface": "dsl", "feature": "xdef", "scenario": "basic",
    #| "steps": [{"id": "load", "action": "dsl.load",
    #|            "expected": {"file": "expected/out.json", "comparator": "json-normalized"},
    #|            "assertions": [{"type": "exists", "pointer": "doc/name"}]}]}
    #|
  let r = parse_case(text)
  assert_eq(r is Err(_), true)
}

///|
test "case: parses all eight assertion types" {
  let text =
    #|
    #|{"schema": "nop-compat-case/1", "id": "http:Api#all-asserts", "title": "t",
    #| "surface": "http", "feature": "Api", "scenario": "all-asserts",
    #| "steps": [{"id": "call", "action": "http.request",
    #|            "expected": {"file": "expected/response.json", "comparator": "json-normalized"},
    #|            "assertions": [
    #|              {"type": "http-status", "value": 200},
    #|              {"type": "json-pointer-equals", "pointer": "/body/name", "value": "nop"},
    #|              {"type": "exists", "pointer": "/headers/x"},
    #|              {"type": "absent", "pointer": "/body/secret"},
    #|              {"type": "error-code", "value": "NOP_AUTH_EXPIRED"},
    #|              {"type": "array-length", "pointer": "/body/items", "value": 3},
    #|              {"type": "unordered-set-equals", "pointer": "/body/roles", "value": ["admin", "user"]},
    #|              {"type": "numeric-close", "pointer": "/body/score", "value": 0.95, "absolute": 0.01}
    #|            ]}]}
    #|
  let r = parse_case(text)
  let c = match r {
    Ok(c) => c
    Err(_) => panic()
  }
  assert_eq(c.steps[0].assertions.length(), 8)
}

///|
test "compare: numeric lexeme equivalence 1 == 1.0 == 1e0" {
  let a = @json.parse("1", preserve_number_repr=true)
  let b = @json.parse("1.0", preserve_number_repr=true)
  let c = @json.parse("1e0", preserve_number_repr=true)
  assert_eq(json_normalized(a, b), Ok(true))
  assert_eq(json_normalized(b, c), Ok(true))
}

///|
test "compare: arbitrary-length exact numbers differ correctly" {
  let a = @json.parse("10000000000000000000000001", preserve_number_repr=true)
  let b = @json.parse("10000000000000000000000000", preserve_number_repr=true)
  let c = @json.parse("1e25", preserve_number_repr=true)
  assert_eq(json_normalized(a, b), Ok(false))
  assert_eq(json_normalized(a, c), Ok(false))
  assert_eq(json_normalized(b, c), Ok(true))
}

///|
test "compare: negative zero vs zero are equal lexeme-rationals" {
  let a = @json.parse("0", preserve_number_repr=true)
  let b = @json.parse("-0.0e0", preserve_number_repr=true)
  assert_eq(normalize_number_lexeme("-0.0e0"), Ok("0e0"))
  assert_eq(json_normalized(a, b), Ok(true))
}

///|
test "compare: key order irrelevant for objects" {
  let a = @json.parse(
    "{\"x\": 1, \"y\": [true, null]}",
    preserve_number_repr=true,
  )
  let b = @json.parse(
    "{\"y\": [true, null], \"x\": 1e0}",
    preserve_number_repr=true,
  )
  assert_eq(json_normalized(a, b), Ok(true))
}

///|
test "compare: array order is significant" {
  let a = @json.parse("[1, 2]", preserve_number_repr=true)
  let b = @json.parse("[2, 1]", preserve_number_repr=true)
  assert_eq(json_normalized(a, b), Ok(false))
}

///|
test "compare: null, missing, empty string, empty array all distinct" {
  let a = @json.parse("{\"k\": null}", preserve_number_repr=true)
  let b = @json.parse("{\"k\": \"\"}", preserve_number_repr=true)
  let c = @json.parse("{\"k\": []}", preserve_number_repr=true)
  let d = @json.parse("{}", preserve_number_repr=true)
  assert_eq(json_normalized(a, b), Ok(false))
  assert_eq(json_normalized(a, c), Ok(false))
  assert_eq(json_normalized(a, d), Ok(false))
  assert_eq(json_normalized(b, c), Ok(false))
  assert_eq(json_normalized(c, d), Ok(false))
}

///|
test "compare: strict typing — no implicit conversions" {
  let s = @json.parse("\"true\"", preserve_number_repr=true)
  let b = @json.parse("true", preserve_number_repr=true)
  let n = @json.parse("1", preserve_number_repr=true)
  let st = @json.parse("\"1\"", preserve_number_repr=true)
  assert_eq(json_normalized(s, b), Ok(false))
  assert_eq(json_normalized(n, st), Ok(false))
  assert_eq(json_normalized(b, n), Ok(false))
}

///|
test "compare: text-exact and bytes-exact are exact" {
  assert_eq(text_exact("a\nb", "a\nb"), true)
  assert_eq(text_exact("a b", "a  b"), false)
  assert_eq(bytes_exact("\u{0}abc", "\u{0}abc"), true)
  assert_eq(bytes_exact("abc", "abd"), false)
}

///|
test "numeric-close: absolute tolerance" {
  assert_eq(
    numeric_close("3.14159", "3.1415", Some(0.0001), None, None),
    Ok(true),
  )
  assert_eq(
    numeric_close("3.14159", "3.1400", Some(0.0001), None, None),
    Ok(false),
  )
}

///|
test "numeric-close: relative tolerance" {
  assert_eq(numeric_close("1000.0", "1001.0", None, None, Some(0.01)), Ok(true))
  assert_eq(
    numeric_close("1000.0", "1020.0", None, None, Some(0.01)),
    Ok(false),
  )
}

///|
test "numeric-close: ulp tolerance walks IEEE neighbors" {
  assert_eq(numeric_close("1.0", "1.0", None, Some(1), None), Ok(true))
  assert_eq(numeric_close("1.0", "2.0", None, Some(1), None), Ok(false))
  // "1.0000000000000003" and "1.0000000000000004" both parse to the double
  // two ULPs above 1.0 (mantissa round-half-to-even + a single exact scaling
  // division; verified on all backends by this same test run) — so a 2-ULP
  // tolerance passes and a 1-ULP one fails.
  assert_eq(
    numeric_close("1.0", "1.0000000000000003", None, Some(2), None),
    Ok(true),
  )
  assert_eq(
    numeric_close("1.0", "1.0000000000000004", None, Some(1), None),
    Ok(false),
  )
}

///|
test "numeric-close: nan and infinity semantics" {
  // infinities: same-sign equal, opposite-sign and finite pairs unequal
  assert_eq(
    numeric_close("1e999999", "1e999999", None, Some(1), None),
    Ok(true),
  )
  assert_eq(numeric_close("1e999999", "1.0", None, Some(1), None), Ok(false))
  assert_eq(
    numeric_close("-1e999999", "1e999999", None, Some(1), None),
    Ok(false),
  )
}

///|
test "pointer: root, nested members, escapes and array indices" {
  let doc = @json.parse(
    "{\"a\": {\"b/c\": [10, {\"d\": null}], \"e\": \"v\"}}",
    preserve_number_repr=true,
  )
  let v = @json.parse("\"v\"", preserve_number_repr=true)
  let nul = @json.parse("null", preserve_number_repr=true)
  let ten = @json.parse("10", preserve_number_repr=true)
  assert_eq(resolve_pointer(doc, ""), Ok(Found(doc)))
  assert_eq(resolve_pointer(doc, "/a/e"), Ok(Found(v)))
  assert_eq(resolve_pointer(doc, "/a/b~1c/1/d"), Ok(Found(nul)))
  assert_eq(resolve_pointer(doc, "/a/b~1c/0"), Ok(Found(ten)))
  // missing: out-of-bounds index, absent member, non-index token on array
  assert_eq(resolve_pointer(doc, "/a/b~1c/5"), Ok(Missing))
  assert_eq(resolve_pointer(doc, "/a/zzz"), Ok(Missing))
  assert_eq(resolve_pointer(doc, "/a/b~1c/x"), Ok(Missing))
  // leading-zero index is not an array index
  assert_eq(resolve_pointer(doc, "/a/b~1c/01"), Ok(Missing))
}

///|
test "pointer: invalid pointers are rejected" {
  let nul = @json.parse("null", preserve_number_repr=true)
  assert_true(resolve_pointer(nul, "plain") is Err(_))
  assert_true(resolve_pointer(nul, "/a~2b") is Err(_))
  assert_true(resolve_pointer(nul, "/a~") is Err(_))
}

///|
fn outcome_pass(r : Result[AssertionOutcome, String]) -> Bool {
  match r {
    Ok(Passed) => true
    _ => false
  }
}

///|
fn outcome_fail(r : Result[AssertionOutcome, String]) -> Bool {
  match r {
    Ok(Failed) => true
    _ => false
  }
}

///|
fn outcome_err(r : Result[AssertionOutcome, String]) -> Bool {
  match r {
    Err(_) => true
    _ => false
  }
}

///|
fn sample_output() -> Json raise {
  @json.parse(
    "{\"status\": 200, \"code\": \"NOP_OK\", \"body\": {\"name\": \"nop\", \"score\": 1.050, \"items\": [1, 2, 3], \"roles\": [\"user\", \"admin\"], \"secret\": null}, \"error\": {\"code\": \"NOP_ERR_X\"}}",
    preserve_number_repr=true,
  )
}

///|
test "assertion: http-status positive and negative" {
  let out = sample_output()
  assert_true(outcome_pass(eval_assertion(HttpStatus(200), out)))
  assert_true(outcome_fail(eval_assertion(HttpStatus(404), out)))
  // non-envelope output without status is non-evaluable
  assert_true(
    outcome_err(
      eval_assertion(
        HttpStatus(200),
        @json.parse("\"x\"", preserve_number_repr=true),
      ),
    ),
  )
}

///|
test "assertion: json-pointer-equals exact numeric equivalence" {
  let out = sample_output()
  let score = @json.parse("1.05", preserve_number_repr=true)
  assert_true(
    outcome_pass(eval_assertion(JsonPointerEquals("/body/score", score), out)),
  )
  let wrong = @json.parse("1.050001", preserve_number_repr=true)
  assert_true(
    outcome_fail(eval_assertion(JsonPointerEquals("/body/score", wrong), out)),
  )
}

///|
test "assertion: exists sees explicit null, absent misses present" {
  let out = sample_output()
  assert_true(outcome_pass(eval_assertion(PointerExists("/body/secret"), out)))
  assert_true(outcome_fail(eval_assertion(PointerAbsent("/body/secret"), out)))
  assert_true(outcome_fail(eval_assertion(PointerExists("/body/none"), out)))
  assert_true(outcome_pass(eval_assertion(PointerAbsent("/body/none"), out)))
}

///|
test "assertion: error-code top-level and inside error envelope" {
  let out = sample_output()
  assert_true(outcome_pass(eval_assertion(ErrorCode("NOP_OK"), out)))
  let err_out = @json.parse(
    "{\"error\": {\"code\": \"NOP_AUTH_EXPIRED\"}}",
    preserve_number_repr=true,
  )
  assert_true(
    outcome_pass(eval_assertion(ErrorCode("NOP_AUTH_EXPIRED"), err_out)),
  )
  assert_true(outcome_fail(eval_assertion(ErrorCode("NOP_OTHER"), err_out)))
  assert_true(
    outcome_err(
      eval_assertion(
        ErrorCode("X"),
        @json.parse("[]", preserve_number_repr=true),
      ),
    ),
  )
}

///|
test "assertion: array-length positive, negative and non-array error" {
  let out = sample_output()
  assert_true(outcome_pass(eval_assertion(ArrayLength("/body/items", 3), out)))
  assert_true(outcome_fail(eval_assertion(ArrayLength("/body/items", 2), out)))
  assert_true(outcome_err(eval_assertion(ArrayLength("/body/name", 1), out)))
}

///|
test "assertion: unordered-set-equals ignores order, rejects mismatch" {
  let out = sample_output()
  let roles = @json.parse("[\"admin\", \"user\"]", preserve_number_repr=true)
  match roles {
    Json::Array(items) =>
      assert_true(
        outcome_pass(
          eval_assertion(UnorderedSetEquals("/body/roles", items), out),
        ),
      )
    _ => panic()
  }
  let wrong = @json.parse("[\"admin\", \"admin\"]", preserve_number_repr=true)
  match wrong {
    Json::Array(items) =>
      assert_true(
        outcome_fail(
          eval_assertion(UnorderedSetEquals("/body/roles", items), out),
        ),
      )
    _ => panic()
  }
  // duplicate in actual cannot match a single expected occurrence
  let dup_out = @json.parse(
    "{\"xs\": [\"a\", \"a\"]}",
    preserve_number_repr=true,
  )
  let one = @json.parse("[\"a\"]", preserve_number_repr=true)
  match one {
    Json::Array(items) =>
      assert_true(
        outcome_fail(eval_assertion(UnorderedSetEquals("/xs", items), dup_out)),
      )
    _ => panic()
  }
}

///|
test "assertion: numeric-close evaluates through pointers" {
  let out = sample_output()
  assert_true(
    outcome_pass(
      eval_assertion(
        NumericClose(
          "/body/score",
          @json.parse("1.05", preserve_number_repr=true),
          Some(0.001),
          None,
          None,
        ),
        out,
      ),
    ),
  )
  assert_true(
    outcome_fail(
      eval_assertion(
        NumericClose(
          "/body/score",
          @json.parse("2.0", preserve_number_repr=true),
          Some(0.001),
          None,
          None,
        ),
        out,
      ),
    ),
  )
}

///|
test "assertion: eval_assertions all-must-pass" {
  let out = sample_output()
  let ok_list : Array[Assertion] = [
    HttpStatus(200),
    PointerExists("/body/name"),
    ErrorCode("NOP_OK"),
  ]
  assert_true(outcome_pass(eval_assertions(ok_list, out)))
  let bad_list : Array[Assertion] = [
    HttpStatus(200),
    PointerExists("/body/nope"),
  ]
  assert_true(outcome_fail(eval_assertions(bad_list, out)))
}

///|
test "report: status and reason vocabularies are closed" {
  assert_eq(parse_status("pass"), Ok(Pass))
  assert_eq(parse_status("not-run"), Ok(NotRun))
  assert_eq(parse_status("passed") is Err(_), true)
  assert_eq(parse_reason("missing-capability"), Ok(MissingCapability))
  assert_eq(parse_reason("skipped") is Err(_), true)
}

///|
test "report: aggregation priority fail > error > not-run > pass" {
  assert_eq(aggregate([]), Pass)
  assert_eq(aggregate([Pass, Pass]), Pass)
  assert_eq(aggregate([Pass, NotRun]), NotRun)
  assert_eq(aggregate([NotRun, Error]), Error)
  assert_eq(aggregate([Error, Fail, NotRun]), Fail)
}

///|
test "report: case aggregation over steps" {
  let steps : Array[StepResult] = [
    match step_result("a", Pass, None, None) {
      Ok(s) => s
      Err(_) => panic()
    },
    match step_result("b", Pass, None, None) {
      Ok(s) => s
      Err(_) => panic()
    },
  ]
  assert_eq(case_status_of_steps(steps), Pass)
}

///|
test "report: not-run requires reason; others forbid it" {
  assert_eq(step_result("s", NotRun, None, None) is Err(_), true)
  assert_eq(
    step_result("s", NotRun, Some(UnsupportedBackend), Some("wasm")) is Ok(_),
    true,
  )
  assert_eq(step_result("s", Pass, Some(HostUnavailable), None) is Err(_), true)
  assert_eq(step_result("s", Fail, None, Some("mismatch")) is Ok(_), true)
}

///|
test "report: case_result validates aggregation consistency" {
  let steps : Array[StepResult] = [
    match step_result("a", NotRun, Some(MissingCapability), None) {
      Ok(s) => s
      Err(_) => fail("unreachable")
    },
  ]
  assert_eq(case_result("c", Pass, None, None, steps) is Err(_), true)
  let ok = case_result("c", NotRun, Some(MissingCapability), None, steps)
  assert_eq(ok is Ok(_), true)
}

///|
test "report: report_summary counts and aggregates" {
  let r = Report::{
    suite_version: "0.1.0",
    suite_digest: "adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423",
    results: [
      match case_result("a:x#one", Pass, None, None, []) {
        Ok(c) => c
        Err(_) => panic()
      },
      match case_result("a:x#two", Fail, None, Some("diff"), []) {
        Ok(c) => c
        Err(_) => panic()
      },
      match case_result("a:x#three", NotRun, Some(HostUnavailable), None, []) {
        Ok(c) => c
        Err(_) => panic()
      },
    ],
  }
  let s = report_summary(r)
  assert_eq(s.pass, 1)
  assert_eq(s.fail, 1)
  assert_eq(s.not_run, 1)
  assert_eq(s.error, 0)
  assert_eq(s.status, Fail)
}

///|

///|
priv struct StubDriver {
  hit : Array[String]
  body : Json
}

///|
impl Driver for StubDriver with fn supports(_self, surface, feature, action) {
  surface == "dsl" && feature == "xdef" && action == "dsl.load"
}

///|
impl Driver for StubDriver with fn execute(self, request) {
  self.hit.push(request.action)
  Ok(DriverOutput::{ status: None, body: self.body, raw: None, })
}

///|
test "spi: dispatch routes by surface/feature/action" {
  let driver = StubDriver::{
    hit: [],
    body: @json.parse("null", preserve_number_repr=true),
  }
  let bad = dispatch(driver, DriverRequest::{
    surface: "http",
    feature: "x",
    action: "http.request",
    params: @json.parse("{}", preserve_number_repr=true),
    files: Map([]),
  })
  assert_true(bad is Err(_))
  let good = dispatch(driver, DriverRequest::{
    surface: "dsl",
    feature: "xdef",
    action: "dsl.load",
    params: @json.parse("{}", preserve_number_repr=true),
    files: Map([]),
  })
  assert_true(good is Ok(_))
  assert_eq(driver.hit[0], "dsl.load")
}

///|
test "spi: embed reader serves the table files" {
  let table = EmbedTable::{
    suite_digest: "adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423",
    case_ids: ["dsl:xdef#basic"],
    files: [
      EmbedFile::{ path: "cases/dsl/xdef/basic/case.json", content: "{}", },
    ],
  }
  let reader = embed_reader_of(table)
  assert_eq(read_suite_file(reader, "cases/dsl/xdef/basic/case.json"), Ok("{}"))
  assert_eq(
    suite_file_exists(reader, "cases/dsl/xdef/basic/case.json"),
    Ok(true),
  )
  assert_eq(suite_file_exists(reader, "missing.json"), Ok(false))
  assert_eq(read_suite_file(reader, "missing.json") is Err(_), true)
  assert_eq(embed_read(table, "cases/dsl/xdef/basic/case.json"), Ok("{}"))
}

///|
test "embed: valid generated table validates" {
  let table = EmbedTable::{
    suite_digest: "adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423",
    case_ids: ["dsl:xdef#basic", "format:json#roundtrip-dec"],
    files: [
      EmbedFile::{ path: "README.md", content: "x", },
      EmbedFile::{ path: "cases/dsl/xdef/basic/case.json", content: "{}", },
      EmbedFile::{
        path: "cases/format/json/roundtrip-dec/case.json",
        content: "{}",
      },
      EmbedFile::{ path: "suite.json", content: "{}", },
    ],
  }
  assert_eq(validate_embed_table(table), Ok(()))
}

///|
test "embed: digest mismatch shape rejected" {
  let table = EmbedTable::{ suite_digest: "zz", case_ids: [], files: [], }
  assert_eq(validate_embed_table(table) is Err(_), true)
}

///|
test "embed: case id without its case.json rejected" {
  let table = EmbedTable::{
    suite_digest: "adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423",
    case_ids: ["dsl:xdef#basic"],
    files: [EmbedFile::{ path: "README.md", content: "x", }],
  }
  assert_eq(validate_embed_table(table) is Err(_), true)
}

///|
test "embed: duplicate case id rejected" {
  let table = EmbedTable::{
    suite_digest: "adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423",
    case_ids: ["dsl:xdef#basic", "dsl:xdef#basic"],
    files: [
      EmbedFile::{ path: "cases/dsl/xdef/basic/case.json", content: "{}", },
    ],
  }
  assert_eq(validate_embed_table(table) is Err(_), true)
}

///|
test "embed: unsorted or escaping file paths rejected" {
  let base = "adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423"
  let table = EmbedTable::{
    suite_digest: base,
    case_ids: [],
    files: [
      EmbedFile::{ path: "z.md", content: "x", },
      EmbedFile::{ path: "a.md", content: "x", },
    ],
  }
  assert_eq(validate_embed_table(table) is Err(_), true)
  let esc = EmbedTable::{
    suite_digest: base,
    case_ids: [],
    files: [EmbedFile::{ path: "../escape.md", content: "x", }],
  }
  assert_eq(validate_embed_table(esc) is Err(_), true)
}

///|
/// WI4 fixed adjudication: the two vertically-sliced registered cases have no
/// MoonBit adapter capability yet (no XDef loader, no Nop GraphQL platform
/// layer — later roadmaps), so the MoonBit runner reports them
/// not-run(missing-capability). This test freezes the report construction and
/// the not-run aggregation semantics without introducing any real capability.
test "report: WI4 registered cases are not-run(missing-capability) and aggregate as not-run" {
  let ids = ["dsl:xdef#extends-basic", "graphql:Query#introspection-auth-gate"]
  let results : Array[CaseResult] = []
  for id in ids {
    let step = match
      step_result(
        "run",
        NotRun,
        Some(MissingCapability),
        Some(
          "no MoonBit adapter capability for this surface yet (WI4 fixed adjudication; capability lands in later roadmaps)",
        ),
      ) {
      Ok(s) => s
      Err(_) => panic()
    }
    let case = match
      case_result(id, NotRun, Some(MissingCapability), None, [step]) {
      Ok(c) => c
      Err(_) => panic()
    }
    results.push(case)
  }
  // not-run must carry the reason; every not-run case/step aggregates to not-run
  for r in results {
    assert_eq(r.status, NotRun)
    assert_eq(r.reason, Some(MissingCapability))
    assert_eq(r.steps[0].status, NotRun)
    assert_eq(r.steps[0].reason, Some(MissingCapability))
  }
  let report : Report = {
    suite_version: "0.1.1",
    suite_digest: "628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff",
    results,
  }
  let summary = report_summary(report)
  assert_eq(summary.not_run, 2)
  assert_eq(summary.pass, 0)
  assert_eq(summary.fail, 0)
  assert_eq(summary.error, 0)
  assert_eq(summary.status, NotRun)
  // the frozen vocabulary strings round-trip
  assert_eq(status_to_string(summary.status), "not-run")
  assert_eq(reason_to_string(MissingCapability), "missing-capability")
}
