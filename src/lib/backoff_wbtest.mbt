///|
test "whitebox tests use the package scope directly" {
  // Whitebox tests (`_wbtest.mbt`) are compiled inside the package, so private
  // helpers are visible and no `@lib.` qualification is required.
  assert_eq(delay_ms(Fixed(7), 0), 7)
}
