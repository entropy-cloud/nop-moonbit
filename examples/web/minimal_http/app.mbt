///|
/// Pure payload builders: the route bodies below delegate to these so the
/// response contracts stay unit-testable without a live listener.
fn hello_payload() -> @json.Json {
  @json.Json::object({
    "message": @json.Json::string("Hello, MoonBack!"),
    "path": @json.Json::string("/hello"),
  })
}

///|
fn echo_payload(body : String) -> String {
  body
}

///|
fn user_payload(id : StringView) -> @json.Json {
  @json.Json::object({ "id": @json.Json::string("\{id}") })
}

///|
fn not_found_payload(path : StringView) -> @json.Json {
  @json.Json::object({
    "error": @json.Json::string("not found"),
    "path": @json.Json::string("\{path}"),
  })
}

///|
/// Logging middleware (thin self-built logreq, W5 §2.2 cost item 2: moonback's
/// 500 path has no logging and the official unstable_logreq is experimental).
/// Logs request method, path and duration to stderr for every request,
/// including the 404 fallback path.
fn logging_middleware() -> @moonback.Middleware {
  @moonback.Middleware(next => {
    (req, res) => {
      let start = @async.now()
      next(req, res)
      let elapsed_ms = @async.now() - start
      eprintln(
        "[logreq] \{req.meth.to_string()} \{req.path} (\{elapsed_ms}ms)",
      )
    }
  })
}

///|
/// JSON 404 fallback middleware: moonback's route miss goes to
/// `@moonback.default_handler` (`send_void(status=404)`), so this middleware
/// wraps the `Responder` — a `pub(all)` newtype over
/// `async (Int32, Headers) -> &WriteFlusher` — and intercepts any 404 status
/// commit, replacing the empty body with a JSON error payload. Non-404
/// statuses are forwarded untouched.
fn json_404_middleware() -> @moonback.Middleware {
  @moonback.Middleware(next => {
    (req, res) => {
      let wrapped : @moonback.Responder = @moonback.Responder(
        (status, headers) => {
          if status == 404 {
            res.send_json(not_found_payload(req.path), status=404)
            return NullWriter::{ controller: @io.BinaryWriterController() }
          }
          (res.0)(status, headers)
        },
      )
      next(req, wrapped)
    }
  })
}

///|
/// Body sink for the intercepted 404 path: the intercepted `respond` call
/// still has to return a writer, but nothing writes to it afterwards
/// (`send_void`/`send_json` own the body).
priv struct NullWriter {
  controller : @io.BinaryWriterController
}

///|
impl @io.BinaryWriter for NullWriter

///|
impl @moonback.WriteFlusher for NullWriter

///|
impl @io.BinaryWriterImpl for NullWriter with fn name(_self) {
  "NullWriter"
}

///|
impl @io.BinaryWriterImpl for NullWriter with fn flush_partial_data(_self) {
  ()
}

///|
impl @moonback.Flusher for NullWriter with fn flush(_self) -> Unit {
  ()
}

///|
impl @io.BinaryWriterImpl for NullWriter with fn get_controller(self) {
  self.controller
}

///|
impl @io.BinaryWriterImpl for NullWriter with fn raw_write_impl(
  _self,
  _buf,
  offset~,
  len~,
) {
  let _ = offset
  len
}

///|
/// Builds the example app: middleware declared first runs outermost
/// (`Middleware::chain` applies in declaration order, W2 §3.3).
pub async fn build_app() -> @moonback.App raise {
  @moonback.App(ctx => {
    ctx.add_middleware(logging_middleware())
    ctx.add_middleware(json_404_middleware())
    ctx.get("/hello", (_, res) => res.send_json(hello_payload()))
    ctx.get("/users/:id", (req, res) => res.send_json(user_payload(req.params["id"])))
    ctx.post("/echo", (req, res) => {
      let body = req.body.text()
      res.send_text(echo_payload(body))
    })
  })
}
