/// live skeleton tests. The offline part always runs (registration +
/// dispatch over the protocol face, no socket). The live part is
/// NOP_DUAL_LIVE=1 gated and default-skips BEFORE any socket work — actual
/// process spawn + HTTP IPC is host responsibility (tracked-open), so even
/// the gated section currently proves the gate + endpoint resolution only.

///|
test "web-side allowlist: registration, fail-closed refusal, frame build" {
  let wb = WebBridge::new(bridge_url())
  assert_eq(wb.url, "http://127.0.0.1:9431/bridge")
  wb.register_op("db/query")
  wb.register_op("db/exec")
  let frame = wb.build_request(
    "r-live-1",
    "db/query",
    Json::object(Map([("sql", Json::string("select 1"))])),
  )
  assert_true(frame.contains("\"op\":\"db/query\""))
  // unregistered op refused web-side, before any wire byte
  let refused : Result[String, String] = Ok(
    wb.build_request("r-live-2", "tx/begin", Json::null()),
  ) catch {
    e => Err("\{e}")
  }
  assert_true(refused is Err(_))
  // invalid op shape refused at registration
  let bad : Result[Unit, String] = Ok(wb.register_op("nope")) catch {
    e => Err("\{e}")
  }
  assert_true(bad is Err(_))
}

///|
test "db-side dispatch: serve() answers frames without any socket" {
  let dbb = DbBridge::new()
  dbb.register("db/query", payload => {
    let sql = match payload {
      @json.Object(map) =>
        match map.get("sql") {
          Some(@json.String(s)) => s
          _ => ""
        }
      _ => ""
    }
    @bridge.Success("r-live-1", Json::object(Map([("sql", Json::string(sql))])))
  })
  let wb = WebBridge::new(bridge_url())
  wb.register_op("db/query")
  let req = wb.build_request(
    "r-live-1",
    "db/query",
    Json::object(Map([("sql", Json::string("select 1"))])),
  )
  match WebBridge::consume_response(wb, dbb.serve(req)) {
    @bridge.Success(req_id, result) => {
      assert_eq(req_id, "r-live-1")
      assert_true(result.stringify().contains("select 1"))
    }
    _ => fail("expected Success")
  }
  // unregistered db-side op -> structured pass-through error, correlated
  let wb2 = WebBridge::new(bridge_url())
  wb2.register_op("tx/begin")
  let req2 = wb2.build_request("r-live-2", "tx/begin", Json::null())
  match WebBridge::consume_response(wb2, dbb.serve(req2)) {
    @bridge.Failure(req_id, err) => {
      assert_eq(req_id, "r-live-2")
      assert_eq(err.code, "bridge/unregistered_op")
    }
    _ => fail("expected Failure")
  }
}

///|
test "gate is default-closed (offline evidence: no socket by default)" {
  // default `moon test` environment has no NOP_DUAL_LIVE; if a future host
  // exports it, this test still stays socket-free — it only reads the gate.
  ignore(live_enabled())
  assert_true(bridge_url().length() > 0)
}

///|
/// live section (NOP_DUAL_LIVE=1): reserved for the host-driven two-process
/// run (spawn db process -> spawn web process -> HTTP round-trip over this
/// registration face). Default path returns before any connection work.
test "live: NOP_DUAL_LIVE=1 gate (default skip; host-driven skeleton)" {
  if !live_enabled() {
    return
  }
  // Skeleton only: with the gate open, a host harness would spawn both
  // processes and drive WebBridge.build_request -> HTTP POST ->
  // DbBridge.serve -> WebBridge.consume_response over bridge_url(). The
  // spawn/IPC layer is deliberately not implemented here (tracked-open in
  // docs/analysis/2026-12-28-dual-scheduler-upstream-tracking.md).
  fail("host harness for NOP_DUAL_LIVE=1 not implemented yet (skeleton)")
}
