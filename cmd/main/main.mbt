///|
/// Entry point for the workspace CLI. Keep `main` thin; logic belongs in packages.
fn main {
  let policy = @lib.Exponential(base=100, max=1000)
  println("attempt 3 delay = \{@lib.delay_ms(policy, 3)} ms")
}
