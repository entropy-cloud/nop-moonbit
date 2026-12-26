///|
async test "async test is unsupported on wasm-gc" {
  @asy.sleep(1)
  assert_true(true)
}

///|
test "panic indexing out of bounds aborts (unsupported on native)" {
  let a = [1, 2]
  ignore(a[5])
}
