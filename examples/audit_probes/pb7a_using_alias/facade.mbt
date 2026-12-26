///|
using @sub { hi }

///|
using @sub { trait Greets }

///|
pub fn call_alias() -> Int {
  hi()
}

///|
pub fn describe(g : &Greets) -> String {
  g.greet()
}
