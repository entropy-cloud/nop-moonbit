///|
fn main {
  let args = @env.args()
  println("argc=\{args.length()}")
  for i, a in args {
    println("arg[\{i}]=\{a}")
  }
}
