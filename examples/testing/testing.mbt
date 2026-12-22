///|
fn diff(a : Int32, b : Int32) -> Int32 {
  if a > b {
    a - b
  } else {
    b - a
  }
}

///|
#derive(Debug, Eq, ToJson, Arbitrary, Shrink)
pub(all) struct Point {
  x : Int32
  y : Int32
}

///|
pub fn Point::manhattan(self : Point, other : Point) -> Int32 {
  diff(self.x, other.x) + diff(self.y, other.y)
}

///|
test "snapshot of a Debug value" {
  debug_inspect(
    Point::{ x: 1, y: 2, },
    content=(
      #|{ x: 1, y: 2 }
    ),
  )
}

///|
test "JSON snapshot" {
  json_inspect(Point::{ x: 1, y: 2, }, content={ "x": 1, "y": 2 })
}
