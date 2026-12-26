///|
test "addition is commutative (tuple form)" {
  @quickcheck.check((xy : (Int32, Int32)) => {
    let (x, y) = xy
    x + y == y + x
  })
}
