///|
/// protocol face offline tests: request round-trip, response round-trip both
/// variants, op validation, and the fail-closed error paths. Uniform on all
/// four backends (pure json, no I/O).
test "request round-trip" {
  let req : BridgeRequest = {
    req_id: "r-1",
    op: "db/query",
    payload: Json::object(Map([("sql", Json::string("select 1"))])),
  }
  let back = decode_request(req.encode())
  assert_eq(back, req)
}

///|
test "response round-trip: success + failure (error pass-through)" {
  let ok : BridgeResponse = Success("r-2", Json::array([Json::number(1.0)]))
  assert_eq(decode_response(ok.encode()), ok)
  let fail : BridgeResponse = Failure(
    "r-3",
    BridgeError::make("db/unique_violation", "duplicate key on users.id"),
  )
  assert_eq(decode_response(fail.encode()), fail)
  // the failure frame carries code + message verbatim
  let text = fail.encode()
  assert_true(text.contains("db/unique_violation"))
  assert_true(text.contains("duplicate key on users.id"))
}

///|
test "op validation" {
  assert_true(op_valid("db/query"))
  assert_false(op_valid("dbquery"))
  assert_false(op_valid("/query"))
  assert_false(op_valid("db/"))
  assert_false(op_valid("a/b/c"))
}

///|
fn expect_decode_error(f : () -> Unit raise) -> String {
  try {
    f()
    "no-error"
  } catch {
    e => "\{e}"
  }
}

///|
test "fail-closed error paths" {
  // malformed JSON
  assert_true(
    expect_decode_error(() => ignore(decode_request("{nope"))).contains(
      "NotJson",
    ),
  )
  // wrong frame type
  assert_true(
    expect_decode_error(() => ignore(decode_request("[]"))).contains(
      "NotObject",
    ),
  )
  // missing field
  assert_true(
    expect_decode_error(() => {
      ignore(decode_request("{\"v\":1,\"id\":\"x\",\"op\":\"db/query\"}"))
    }).contains("BadFieldType"),
  )
  // bad op shape
  assert_true(
    expect_decode_error(() => {
      ignore(
        decode_request(
          "{\"v\":1,\"id\":\"x\",\"op\":\"nope\",\"payload\":null}",
        ),
      )
    }).contains("BadOp"),
  )
  // bad protocol version
  assert_true(
    expect_decode_error(() => {
      ignore(decode_response("{\"v\":2,\"id\":\"x\",\"ok\":true,\"result\":1}"))
    }).contains("BadVersion"),
  )
  // response missing ok
  assert_true(
    expect_decode_error(() => ignore(decode_response("{\"v\":1,\"id\":\"x\"}"))).contains(
      "MissingField",
    ),
  )
}
