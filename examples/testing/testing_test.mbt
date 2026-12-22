///|
test "manhattan distance is symmetric for generated points" {
  @quickcheck.check((p : @testing.Point) => p.manhattan(p) == 0)
}
