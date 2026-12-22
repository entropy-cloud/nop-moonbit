///|
pub trait Shape {
  fn area(Self) -> Double
}

///|
pub(all) struct Circle {
  radius : Double
}

///|
impl Shape for Circle with fn area(self) {
  3.141592653589793 * self.radius * self.radius
}

///|
pub extend Circle with Shape::{area}

///|
pub fn[T : Shape] total_area(shapes : ArrayView[T]) -> Double {
  let mut total = 0.0
  for s in shapes {
    total += s.area()
  }
  total
}

///|
test "trait impl needs extend for dot syntax" {
  let c : Circle = { radius: 2.0, }
  assert_true(c.area() > 12.5 && c.area() < 12.6)
}

///|
test "generic constrained by trait" {
  let circles : Array[Circle] = [{ radius: 1.0, }, { radius: 2.0, }]
  assert_true(total_area(circles) > 15.7 && total_area(circles) < 15.8)
}

///|
test "trait objects use qualified calls unless extended" {
  let shapes : Array[&Shape] = [{ radius: 1.0, } as &Shape, { radius: 2.0, }]
  let mut total = 0.0
  for s in shapes {
    total += Shape::area(s)
  }
  assert_true(total > 15.7 && total < 15.8)
}

///|
pub trait Marker {}

///|
pub(all) struct Tag {}

///|
impl Marker for Tag

///|
test "empty traits still need an explicit impl" {
  let t : &Marker = Tag::{ } as &Marker
  ignore(t)
}
