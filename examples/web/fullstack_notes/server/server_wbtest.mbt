// Server tests (W8): driven through the real rabbita/server on loopback
// ports with the core/async http client (W6 app_wbtest precedent; rabbita
// Server does not expose its internal App, so tests use fixed test ports
// instead of the port=0 ephemeral idiom).

///|
/// Test ports: fixed high ports, one per test — rabbita Server keeps its
/// listener private (the OS-assigned port of port=0 cannot be discovered from
/// outside) and a cancelled `run_forever` may leave the socket in a state
/// where an immediate rebind still loses the race, so tests never share one.
fn test_base(port : Int) -> String {
  "http://127.0.0.1:\{port}"
}

///|
/// GET with startup retry: the rabbita Server creates its listener inside
/// `run_forever`, so a request fired right after `spawn` can race the bind.
async fn get_when_ready(
  url : String,
) -> (@http.ResponseHeader, @http.MessageBody) raise {
  for _i in 0..<100 {
    let result : (@http.ResponseHeader, @http.MessageBody)? = try Some(
        @http.get(url),
      ) catch {
        _ => None
      }
    match result {
      Some(pair) => return pair
      None => @async.sleep(20)
    }
  }
  fail("fullstack_notes test server did not come up: \{url}")
}

///|
/// Start the full server (rabbita/server over our api_module + SSR component)
/// on `port`; blocks in `run_forever` — spawn under a task group and cancel.
#warnings("-alert_experimental")
async fn start_server(port : Int) -> Unit raise {
  let server = @server_rbt.Server(
    api=api_module(),
    component=@notes.notes_page,
    port=port.to_uint16(),

  )
  server.run_forever()
}

///|
async test "ssr root renders notes items and hydration mount structure" {
  let port_ = 43107
  @async.with_task_group(group => {
    let server_task = group.spawn(() => start_server(port_))
    let (resp, body) = get_when_ready(test_base(port_) + "/")
    assert_eq(resp.code, 200)
    let html = body.text()
    // SSR-rendered stub notes items
    assert_true(html.contains("Set up moonback skeleton"))
    assert_true(html.contains("SSR the notes list with rabbita"))
    assert_true(html.contains("Hydrate from the browser entry"))
    // hydration mount anchors (list id + page title) rendered server-side
    assert_true(html.contains("id=\"notes-list\""))
    assert_true(html.contains("id=\"note-1\""))
    assert_true(html.contains("id=\"page-title\""))
    // client script references: hydration entry + stylesheet (rabbita
    // page_service head patch, W2 §4.2 contract)
    assert_true(html.contains("/index.js"))
    assert_true(html.contains("/styles.css"))
    server_task.cancel()
  })
}

///|
async test "api notes route returns stub json shape" {
  let port_ = 43108
  @async.with_task_group(group => {
    let server_task = group.spawn(() => start_server(port_))
    let (resp, body) = get_when_ready(test_base(port_) + "/api/notes")
    assert_eq(resp.code, 200)
    let text = body.text()
    assert_true(text.contains("\"notes\""))
    assert_true(text.contains("Set up moonback skeleton"))
    assert_true(text.contains("\"count\":3"))
    server_task.cancel()
  })
}

///|
async test "typedkey di resolution route answers resolved true" {
  let port_ = 43109
  @async.with_task_group(group => {
    let server_task = group.spawn(() => start_server(port_))
    let (resp, body) = get_when_ready(test_base(port_) + "/api/di/notes-count")
    assert_eq(resp.code, 200)
    let text = body.text()
    assert_true(text.contains("\"key\":\"fullstack_notes.store\""))
    assert_true(text.contains("\"resolved\":true"))
    assert_true(text.contains("\"count\":3"))
    server_task.cancel()
  })
}

///|
async test "unknown api path falls back to 404" {
  let port_ = 43110
  @async.with_task_group(group => {
    let server_task = group.spawn(() => start_server(port_))
    let (resp, _) = get_when_ready(test_base(port_) + "/api/missing")
    assert_eq(resp.code, 404)
    server_task.cancel()
  })
}
