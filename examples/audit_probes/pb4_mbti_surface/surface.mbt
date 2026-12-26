///|
pub(all) struct Wide {
  x : Int
  mut y : Int
}

///|
pub struct Narrow {
  a : Int
}

///|
pub(all) enum Kind {
  A(label~ : Int)
  B
}

///|
pub trait Named {
  name(Self) -> String
}

#derive(Debug, Eq)
pub(all) suberror LoadError {
  Missing(key~ : String)
}

///|
pub fn Wide::read(self : Wide, key : String) -> Int raise LoadError {
  match key {
    "x" => self.x
    "y" => self.y
    _ => raise LoadError::Missing(key=key)
  }
}

///|
fn helper() -> Int {
  0
}

///|
pub fn make() -> Wide {
  { x: 1, y: 2 }
}

///|
pub fn make_narrow() -> Narrow {
  { a: 1 }
}

///|
pub fn peek() -> Int {
  helper()
}
