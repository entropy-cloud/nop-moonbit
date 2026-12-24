///|
/// Probe test: exercises router build + trie lookup; runs on whichever
/// backend the package compiles for. The wasm-backend verdict is recorded in
/// docs/moonbit-guide/08-web-frameworks/06-minimal-http.md (and the W6 log).
test "http_router probe: build and resolve params" {
  let router = Router::new()
  router.get("/p/:id", (_header, _reader, _conn, _params) => ())
  let (hit, params, _) = router.lookup("GET", "/p/42")
  assert_true(hit is Some(_))
  assert_eq(params[0].key, "id")
  assert_eq(params[0].value, "42")
  let (miss, _, _) = router.lookup("GET", "/nope")
  assert_true(miss is None)
}
