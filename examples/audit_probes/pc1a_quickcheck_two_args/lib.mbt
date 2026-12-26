///|
test "addition is commutative" {
  @quickcheck.check((x : Int32, y : Int32) => x + y == y + x)
}
