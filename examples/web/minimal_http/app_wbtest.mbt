///|
/// Handler-layer tests. moonback's `Context` is a private type, so a
/// `Request` cannot be constructed outside the framework; the corpus
/// precedent (moonback's own `unstable_logreq` wbtest and otelmoonback's
/// test suite) drives handlers through an ephemeral loopback listener
/// (`@moonback.listen(port=0)` — the OS assigns the port, no fixed port is
/// bound) plus the in-process core/async http client. All tests below use
/// that pattern; no external port is reserved.

///|
async test "hello route returns json payload" {
  let app = build_app()
  defer app.close()
  @async.with_task_group(group => {
    let server = @moonback.listen(port=0)
    let serving = group.spawn(() => app.serve(server))
    let (resp, body) = @http.get(
      "http://127.0.0.1:\{server.local_addr().port}/hello",
    )
    assert_eq(resp.code, 200)
    let text = body.text()
    assert_true(text.contains("Hello, MoonBack!"))
    assert_true(text.contains("\"path\":\"/hello\""))
    serving.cancel()
  })
}

///|
async test "echo route returns posted body verbatim" {
  let app = build_app()
  defer app.close()
  @async.with_task_group(group => {
    let server = @moonback.listen(port=0)
    let serving = group.spawn(() => app.serve(server))
    let base = "http://127.0.0.1:\{server.local_addr().port}/echo"
    let (resp, body) = @http.post_text(base, "ping-payload")
    assert_eq(resp.code, 200)
    assert_eq(body.text(), "ping-payload")
    let (empty_resp, empty_body) = @http.post_text(base, "")
    assert_eq(empty_resp.code, 200)
    assert_eq(empty_body.text(), "")
    serving.cancel()
  })
}

///|
async test "users route exposes trie id param" {
  let app = build_app()
  defer app.close()
  @async.with_task_group(group => {
    let server = @moonback.listen(port=0)
    let serving = group.spawn(() => app.serve(server))
    let (resp, body) = @http.get(
      "http://127.0.0.1:\{server.local_addr().port}/users/42",
    )
    assert_eq(resp.code, 200)
    assert_eq(body.text(), "{\"id\":\"42\"}")
    serving.cancel()
  })
}

///|
async test "unknown path falls back to json 404 via middleware" {
  let app = build_app()
  defer app.close()
  @async.with_task_group(group => {
    let server = @moonback.listen(port=0)
    let serving = group.spawn(() => app.serve(server))
    let (resp, body) = @http.get(
      "http://127.0.0.1:\{server.local_addr().port}/definitely/missing",
    )
    assert_eq(resp.code, 404)
    let text = body.text()
    assert_true(text.contains("\"error\":\"not found\""))
    assert_true(text.contains("\"path\":\"/definitely/missing\""))
    serving.cancel()
  })
}

///|
fn tag_middleware(tag : String, order : Array[String]) -> @moonback.Middleware {
  @moonback.Middleware(next => {
    (req, res) => {
      order.push("\{tag}:before")
      next(req, res)
      order.push("\{tag}:after")
    }
  })
}

///|
async test "middlewares run in declaration order (first declared outermost)" {
  let order : Array[String] = []
  let app = @moonback.App(ctx => {
    ctx.add_middleware(tag_middleware("outer", order))
    ctx.add_middleware(tag_middleware("inner", order))
    ctx.get("/", (_, res) => {
      order.push("handler")
      res.send_void()
    })
  })
  defer app.close()
  @async.with_task_group(group => {
    let server = @moonback.listen(port=0)
    let serving = group.spawn(() => app.serve(server))
    let (resp, _) = @http.get("http://127.0.0.1:\{server.local_addr().port}/")
    assert_eq(resp.code, 200)
    serving.cancel()
  })
  assert_eq(
    order,
    [
      "outer:before",
      "inner:before",
      "handler",
      "inner:after",
      "outer:after",
    ],
  )
}
