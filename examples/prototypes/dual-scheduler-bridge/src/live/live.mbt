/// dual-scheduler-bridge/live/live.mbt — WI19 live bridge skeleton.
///
/// The dual-scheduler ruling (closeout 08 §4 table row 1) forbids moonback
/// (core/async) and postgres.mbt (standalone async) in one process, so the
/// real topology is:
///
///   web process (moonback/core/async)                db process (postgres.mbt/
///     moonback HTTP face                              standalone async + pgpool)
///     bridge endpoint registry  ── HTTP POST ──────►  bridge server (same
///     decode/encode via protocol face  ◄────────────  protocol face + driver)
///
/// This file is the SKELETON only: the gate, the endpoint/op registration
/// surface, and the response frame construction both sides share. Spawning
/// the two processes and the HTTP listener/client are host duties — the
/// offline tests never touch a socket, and the gated wbtest returns before
/// any connection work unless NOP_DUAL_LIVE is exactly `1`.

///|
/// Environment gate (pg_crud / nop-service precedent): live mode only when
/// NOP_DUAL_LIVE is exactly `1`. Default `moon test --target all` stays
/// socket-free.
pub fn live_enabled() -> Bool {
  match @env.get_env_var("NOP_DUAL_LIVE") {
    Some("1") => true
    _ => false
  }
}

///|
/// Default bridge endpoint of the DB process (host bind, overridable via
/// NOP_DUAL_BRIDGE_URL).
pub const DEFAULT_BRIDGE_URL : String = "http://127.0.0.1:9431/bridge"

///|
/// Resolved bridge endpoint: env var wins, otherwise the local default.
pub fn bridge_url() -> String {
  @env.get_env_var("NOP_DUAL_BRIDGE_URL").unwrap_or(DEFAULT_BRIDGE_URL)
}

///|
/// Web-process side: registry of ops this process is allowed to forward to
/// the DB process (fail-closed closeout §1 registry paradigm; dual-scheduler
/// rule: the web process holds NO driver, the DB process holds NO HTTP face).
pub(all) struct WebBridge {
  url : String
  allowed_ops : Map[String, Bool]
}

///|
/// Web bridge for a DB-process endpoint; starts with no allowed ops.
pub fn WebBridge::new(url : String) -> WebBridge {
  { url, allowed_ops: Map([]), }
}

///|
/// Register an op as forwardable (web-side allowlist).
pub fn WebBridge::register_op(self : WebBridge, op : String) -> Unit raise {
  if !@bridge.op_valid(op) {
    raise LiveBridgeError::BadOp(op)
  }
  self.allowed_ops[op] = true
}

///|
/// Build the HTTP request frame for an op (the body a host HTTP client would
/// POST to `self.url`). Fail-closed: unregistered ops are refused web-side,
/// before any wire byte exists.
pub fn WebBridge::build_request(
  self : WebBridge,
  req_id : String,
  op : String,
  payload : Json,
) -> String raise {
  if !self.allowed_ops.contains(op) {
    raise LiveBridgeError::OpNotRegistered(op)
  }
  let req : @bridge.BridgeRequest = { req_id, op, payload, }
  req.encode()
}

///|
/// Consume the DB-process HTTP response body into a BridgeResponse.
pub fn WebBridge::consume_response(
  _self : WebBridge,
  text : String,
) -> @bridge.BridgeResponse raise {
  @bridge.decode_response(text)
}

///|
/// DB-process side: registry of ops this process serves. The real skeleton
/// would hang an HTTP server off this table; here it is the registration +
/// dispatch face only (same shape the sim package simulates end-to-end).
pub(all) struct DbBridge {
  handlers : Map[String, (Json) -> @bridge.BridgeResponse]
}

///|
/// DB bridge with no registered handlers.
pub fn DbBridge::new() -> DbBridge {
  { handlers: Map([]), }
}

///|
/// Register one op handler (db-side dispatch table).
pub fn DbBridge::register(
  self : DbBridge,
  op : String,
  handler : (Json) -> @bridge.BridgeResponse,
) -> Unit {
  self.handlers[op] = handler
}

///|
/// Serve one HTTP request body (decode -> dispatch -> encode). Unregistered
/// ops and decode failures answer with structured errors, never a raise —
/// the HTTP status line stays 200-shaped at this skeleton level; the error
/// travels in the frame (pass-through shape).
pub fn DbBridge::serve(self : DbBridge, request_wire : String) -> String {
  let resp : @bridge.BridgeResponse = try {
    let req = @bridge.decode_request(request_wire)
    match self.handlers.get(req.op) {
      Some(handler) => handler(req.payload)
      None =>
        @bridge.Failure(
          req.req_id,
          @bridge.BridgeError::make("bridge/unregistered_op", req.op),
        )
    }
  } catch {
    e =>
      @bridge.Failure(
        "unknown",
        @bridge.BridgeError::make("bridge/decode", "\{e}"),
      )
  }
  resp.encode()
}

///|
/// Skeleton-local errors.
pub suberror LiveBridgeError {
  BadOp(String)
  OpNotRegistered(String)
}
