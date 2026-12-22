///|
test "fixed policy ignores the attempt" {
  assert_eq(@lib.delay_ms(@lib.Fixed(100), 5), 100)
}

///|
test "exponential policy doubles and caps at max" {
  assert_eq(@lib.delay_ms(@lib.Exponential(base=100, max=350), 0), 100)
  assert_eq(@lib.delay_ms(@lib.Exponential(base=100, max=350), 1), 200)
  assert_eq(@lib.delay_ms(@lib.Exponential(base=100, max=350), 2), 350)
  assert_eq(@lib.delay_ms(@lib.Exponential(base=100, max=350), 99), 350)
}
