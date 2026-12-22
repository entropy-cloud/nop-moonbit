///|
fn clamp_low(n : Int32) -> Int32 {
  if n < 0 {
    0
  } else {
    n
  }
}

///|
pub fn add(a : Int32, b : Int32) -> Int32 {
  clamp_low(a) + clamp_low(b)
}

///|
pub fn double(n : Int32) -> Int32 {
  add(n, n)
}
