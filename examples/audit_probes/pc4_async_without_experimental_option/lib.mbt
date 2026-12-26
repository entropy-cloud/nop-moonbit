///|
async test "async test without the allow-experimental-packages option" {
  @asy.sleep(1)
  assert_true(true)
}
