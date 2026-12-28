/// dual-scheduler-bridge/sim/sim.mbt — WI19 mock two-worker simulation.
///
/// Topology under simulation (real form = two OS processes + HTTP IPC):
///
///   web worker (moonback/core/async side)          db worker (postgres.mbt/
///   encode_request ── HTTP POST ──────────────►    standalone async side)
///   ◄── HTTP response ── decode_response           handle: op registry
///
/// Here both workers live in one process and the "wire" is the encoded
/// String itself. Everything the real HTTP hop carries is exactly the frame
/// text, so protocol-level correctness proven here carries over.

///|
/// Handler result on the DB side: a Json result, or a structured pass-through
/// error (never a panic across the bridge).
pub(all) enum DbHandlerResult {
  DbOk(Json)
  DbErr(String, String) // code, message
}

///|
/// DB-side worker: op -> handler registry (fail-closed on unregistered ops,
/// closeout §1 registry paradigm).
pub(all) struct DbWorker {
  handlers : Map[String, (Json) -> DbHandlerResult raise]
}

///|
/// Web-side stub: correlation-id allocator + last exchanged frames (for
/// simulation assertions; the real web process would hold an HTTP client).
pub(all) struct WebStub {
  mut next_id : Int32
  mut last_request : String
  mut last_response : String
}

///|
/// Empty web stub.
pub fn WebStub::new() -> WebStub {
  { next_id: 1, last_request: "", last_response: "", }
}

///|
/// Web-side call: encode request frame -> wire -> DB worker handles ->
/// response frame -> decode. Returns the decoded BridgeResponse.
pub fn WebStub::call(
  self : WebStub,
  worker : DbWorker,
  op : String,
  payload : Json,
) -> @bridge.BridgeResponse raise {
  let req : @bridge.BridgeRequest = {
    req_id: "r-\{self.next_id}",
    op,
    payload,
  }
  let wire = req.encode()
  let resp_text = worker.handle(wire)
  let resp = @bridge.decode_response(resp_text)
  self.last_request = wire
  self.last_response = resp_text
  self.next_id = self.next_id + 1
  resp
}

///|
/// DB worker handles one request frame (the HTTP POST body in the real
/// topology): decode -> dispatch -> encode. Any handler raise is converted
/// into a structured `db/internal` pass-through error; the worker itself
/// never propagates a raise across the bridge.
pub fn DbWorker::handle(self : DbWorker, request_wire : String) -> String {
  let resp : @bridge.BridgeResponse = try {
    let req = @bridge.decode_request(request_wire)
    match self.handlers.get(req.op) {
      Some(handler) => {
        let outcome : DbHandlerResult = handler(req.payload) catch {
          e => DbErr("db/internal", "\{e}")
        }
        match outcome {
          DbOk(result) => @bridge.Success(req.req_id, result)
          DbErr(code, message) =>
            @bridge.Failure(
              req.req_id,
              @bridge.BridgeError::make(code, message),
            )
        }
      }
      None =>
        @bridge.Failure(
          req.req_id,
          @bridge.BridgeError::make("bridge/unregistered_op", req.op),
        )
    }
  } catch {
    e => {
      let req_id = sniff_req_id(request_wire)
      @bridge.Failure(
        req_id,
        @bridge.BridgeError::make("bridge/decode", "\{e}"),
      )
    }
  }
  resp.encode()
}

///|
/// Best-effort correlation id from a (possibly malformed) request frame, so
/// decode failures are still correlated on the web side.
fn sniff_req_id(request_wire : String) -> String {
  let json = @json.parse(request_wire) catch { _ => return "unknown" }
  match json {
    @json.Object(map) =>
      match map.get("id") {
        Some(@json.String(s)) => s
        _ => "unknown"
      }
    _ => "unknown"
  }
}

///|
/// Register one op handler.
pub fn DbWorker::register(
  self : DbWorker,
  op : String,
  handler : (Json) -> DbHandlerResult raise,
) -> Unit {
  self.handlers[op] = handler
}

///|
/// A simulated DB worker with a `db/query` echo handler wired up (simulation
/// stand-in for the postgres-backed handlers).
pub fn DbWorker::mock_db() -> DbWorker {
  let worker : DbWorker = { handlers: Map([]), }
  worker.register("db/query", payload => {
    match payload {
      @json.Object(map) =>
        match map.get("sql") {
          Some(@json.String(sql)) =>
            if sql.length() == 0 {
              DbErr("db/validation", "sql must not be empty")
            } else {
              DbOk(
                Json::object(
                  Map([("rows", Json::number(1.0)), ("sql", Json::string(sql))]),
                ),
              )
            }
          _ => DbErr("db/validation", "missing sql")
        }
      _ => DbErr("db/validation", "payload must be an object")
    }
  })
  worker
}
