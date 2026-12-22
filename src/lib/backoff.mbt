///|
/// Retry delay policy used by the workspace's small utility layer.
pub(all) enum Policy {
  Fixed(Int32)
  Exponential(base~ : Int32, max~ : Int32)
}

///|
/// Delay in milliseconds for a zero-based retry `attempt`.
pub fn delay_ms(policy : Policy, attempt : Int32) -> Int32 {
  match policy {
    Fixed(ms) => ms
    Exponential(base~, max~) => {
      let mut delay = base
      for _ in 0..<attempt {
        delay = delay * 2
        if delay >= max {
          return max
        }
      }
      delay
    }
  }
}
