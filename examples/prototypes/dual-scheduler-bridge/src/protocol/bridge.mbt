/// dual-scheduler-bridge/protocol/bridge.mbt — WI19 bridge-protocol face.
///
/// Pure JSON encode/decode for the HTTP bridge between a web process
/// (moonback / core/async) and a DB process (postgres.mbt / standalone
/// async). Offline by construction: no socket, no scheduler, no driver —
/// uniform on js / wasm / wasm-gc / native (closeout §3 offline-face row).
///
/// op addressing: `"<service>/<op>"` — e.g. `"db/query"`, `"db/exec"`,
/// `"tx/begin"`. The web process addresses the DB process by service name,
/// never by scheduler or thread identity (the whole point of the isolation).

///|
/// Protocol version stamped into every frame.
pub const PROTOCOL_VERSION : Int32 = 1

///|
/// A bridge request: correlation id + service/op address + JSON payload.
#derive(Eq, Debug)
pub(all) struct BridgeRequest {
  req_id : String
  op : String
  payload : Json
}

///|
/// Structured error passed through the bridge verbatim from the DB side.
#derive(Eq, Debug)
pub(all) struct BridgeError {
  code : String
  message : String
}

///|
/// Bridge response: success payload or structured error, correlated by id.
#derive(Eq, Debug)
pub(all) enum BridgeResponse {
  Success(String, Json) // req_id, result
  Failure(String, BridgeError) // req_id, error
}

///|
/// Decode-side failures. The bridge face fails closed: any framing deviation
/// is an explicit constructor, never a silent default.
pub suberror BridgeDecodeError {
  NotJson(String)
  NotObject(String)
  MissingField(String)
  BadFieldType(String)
  BadOp(String)
  BadVersion(String)
}

///|
/// op address validation: exactly one `/`, both halves non-empty.
pub fn op_valid(op : String) -> Bool {
  let parts = op.split("/").collect()
  if parts.length() != 2 {
    return false
  }
  parts[0].length() > 0 && parts[1].length() > 0
}

///|
fn frame_object(req_id : String, fields : Array[(String, Json)]) -> Json {
  let map : Map[String, Json] = Map([
    ("v", Json::number(PROTOCOL_VERSION.to_double())),
  ])
  map["id"] = Json::string(req_id)
  for kv in fields {
    map[kv.0] = kv.1
  }
  Json::object(map)
}

///|
/// BridgeRequest → JSON frame text.
pub fn BridgeRequest::encode(self : BridgeRequest) -> String {
  frame_object(self.req_id, [
    ("op", Json::string(self.op)),
    ("payload", self.payload),
  ]).stringify()
}

///|
fn obj_field(
  obj : Map[String, Json],
  key : String,
  kind : String,
) -> Json raise {
  match obj.get(key) {
    Some(v) => v
    None => raise BadFieldType(kind + ":" + key)
  }
}

///|
/// JSON frame text → BridgeRequest. Fails closed on any deviation.
pub fn decode_request(text : String) -> BridgeRequest raise {
  let json = @json.parse(text) catch { _ => raise NotJson("request") }
  let obj = match json {
    @json.Object(map) => map
    _ => raise NotObject("request")
  }
  match obj.get("v") {
    Some(@json.Number(n, ..)) =>
      if n != PROTOCOL_VERSION.to_double() {
        raise BadVersion("request v=\{n}")
      }
    _ => raise MissingField("request:v")
  }
  let req_id = match obj.get("id") {
    Some(@json.String(s)) => s
    _ => raise MissingField("request:id")
  }
  let op = match obj.get("op") {
    Some(@json.String(s)) => s
    _ => raise MissingField("request:op")
  }
  if !op_valid(op) {
    raise BadOp(op)
  }
  let payload = obj_field(obj, "payload", "request")
  { req_id, op, payload, }
}

///|
/// BridgeResponse → JSON frame text.
pub fn BridgeResponse::encode(self : BridgeResponse) -> String {
  match self {
    Success(req_id, result) =>
      frame_object(req_id, [("ok", Json::boolean(true)), ("result", result)]).stringify()
    Failure(req_id, err) =>
      frame_object(req_id, [
        ("ok", Json::boolean(false)),
        (
          "error",
          Json::object(
            Map([
              ("code", Json::string(err.code)),
              ("message", Json::string(err.message)),
            ]),
          ),
        ),
      ]).stringify()
  }
}

///|
fn decode_error(json : Json) -> BridgeError raise {
  let obj = match json {
    @json.Object(map) => map
    _ => raise NotObject("error")
  }
  let code = match obj.get("code") {
    Some(@json.String(s)) => s
    _ => raise MissingField("error:code")
  }
  let message = match obj.get("message") {
    Some(@json.String(s)) => s
    _ => raise MissingField("error:message")
  }
  { code, message, }
}

///|
/// JSON frame text → BridgeResponse. Fails closed on any deviation.
pub fn decode_response(text : String) -> BridgeResponse raise {
  let json = @json.parse(text) catch { _ => raise NotJson("response") }
  let obj = match json {
    @json.Object(map) => map
    _ => raise NotObject("response")
  }
  match obj.get("v") {
    Some(@json.Number(n, ..)) =>
      if n != PROTOCOL_VERSION.to_double() {
        raise BadVersion("response v=\{n}")
      }
    _ => raise MissingField("response:v")
  }
  let req_id = match obj.get("id") {
    Some(@json.String(s)) => s
    _ => raise MissingField("response:id")
  }
  match obj.get("ok") {
    Some(@json.True) => {
      let result = obj_field(obj, "result", "response")
      Success(req_id, result)
    }
    Some(@json.False) => {
      let err_json = obj_field(obj, "error", "response")
      Failure(req_id, decode_error(err_json))
    }
    _ => raise MissingField("response:ok")
  }
}

///|
/// Convenience: build a structured DB-side error for pass-through.
pub fn BridgeError::make(code : String, message : String) -> BridgeError {
  { code, message, }
}
