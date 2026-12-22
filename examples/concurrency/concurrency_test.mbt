///|
async test "async functions are called without await" {
  @asy.sleep(1)
  assert_true(true)
}
