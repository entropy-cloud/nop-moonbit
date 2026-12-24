///|
/// Minimal HTTP service (W6 example): moonback skeleton with 3 routes
/// (GET /hello -> JSON, GET /users/:id -> JSON param demo, POST /echo ->
/// body echo) and a JSON 404 fallback delivered through middleware.
///
/// Run (native, the primary acceptance backend per W5 §6):
///
///   cd examples/web/minimal_http && moon run --target native .
///
/// Graceful stop (moonback): when a shutdown is requested, in-flight handlers
/// get `Config.stop_timeout` seconds to finish (default 30, configurable via
/// `@moonback.Config::Config(stop_timeout=...)`); long-lived streams/WebSocket
/// handlers should be wrapped with `@moonback.cancel_on_shutdown().apply(...)`
/// so they are cancelled as soon as shutdown begins. This example registers no
/// OS signal handling — stop it by cancelling the process/task.
async fn main raise {
  let app = build_app()
  defer app.close()
  let server = @moonback.listen(port=3000)
  eprintln("minimal_http listening on http://127.0.0.1:3000")
  app.serve(server)
}
