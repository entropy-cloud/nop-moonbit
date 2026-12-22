///|
test "a registry dependency is imported and callable" {
  let a = @uuid.from_hex("00000000-0000-0000-0000-000000000000")
  let b = @uuid.from_hex("00000000-0000-0000-0000-000000000000")
  assert_true(a == b)
}
