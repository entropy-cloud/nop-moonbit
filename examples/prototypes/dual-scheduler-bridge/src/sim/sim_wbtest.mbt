///|
/// sim tests: protocol round-trip across the in-process two-worker wire,
/// error pass-through, and the fail-closed paths (unregistered op, handler
/// raise, malformed frame from the web side).
test "round-trip: web stub -> db worker -> web stub (success)" {
  let web = WebStub::new()
  let db = DbWorker::mock_db()
  let payload = Json::object(
    Map([("sql", Json::string("select id from users"))]),
  )
  match web.call(db, "db/query", payload) {
    @bridge.Success(req_id, result) => {
      assert_eq(req_id, "r-1")
      assert_true(result.stringify().contains("select id from users"))
      // wire carried exactly one request and one response frame
      assert_true(web.last_request.contains("\"op\":\"db/query\""))
      assert_true(web.last_response.contains("\"ok\":true"))
      assert_eq(web.next_id, 2)
    }
    _ => fail("expected Success")
  }
}

///|
test "error pass-through: handler-emitted structured error" {
  let web = WebStub::new()
  let db = DbWorker::mock_db()
  let payload = Json::object(Map([("sql", Json::string(""))]))
  match web.call(db, "db/query", payload) {
    @bridge.Failure(req_id, err) => {
      assert_eq(req_id, "r-1")
      assert_eq(err.code, "db/validation")
      assert_eq(err.message, "sql must not be empty")
    }
    _ => fail("expected Failure")
  }
}

///|
test "fail-closed: unregistered op" {
  let web = WebStub::new()
  let db = DbWorker::mock_db()
  match web.call(db, "tx/begin", Json::null()) {
    @bridge.Failure(_, err) => {
      assert_eq(err.code, "bridge/unregistered_op")
      assert_eq(err.message, "tx/begin")
    }
    _ => fail("expected Failure")
  }
}

///|
test "fail-closed: handler raise becomes structured db/internal error" {
  let web = WebStub::new()
  let db = DbWorker::mock_db()
  db.register("db/boom", _payload => raise BridgeBoom("scheduler died"))
  match web.call(db, "db/boom", Json::null()) {
    @bridge.Failure(_, err) => {
      assert_eq(err.code, "db/internal")
      assert_true(err.message.contains("BridgeBoom"))
    }
    _ => fail("expected Failure")
  }
}

///|
/// sim-local error type for the raise-path test.
suberror BridgeBoom {
  BridgeBoom(String)
}

///|
test "fail-closed: malformed frame decodes to correlated bridge/decode error" {
  let db = DbWorker::mock_db()
  let resp = @bridge.decode_response(db.handle("not-json-at-all"))
  match resp {
    @bridge.Failure(req_id, err) => {
      assert_eq(req_id, "unknown")
      assert_eq(err.code, "bridge/decode")
      assert_true(err.message.contains("NotJson"))
    }
    _ => fail("expected Failure")
  }
  // correlated id even when the frame is parseable but invalid
  let resp2 = @bridge.decode_response(
    db.handle("{\"v\":1,\"id\":\"r-9\",\"op\":\"bad\",\"payload\":null}"),
  )
  match resp2 {
    @bridge.Failure(req_id, err) => {
      assert_eq(req_id, "r-9")
      assert_eq(err.code, "bridge/decode")
    }
    _ => fail("expected Failure")
  }
}
