///|
fn all_greetings(xs : Array[&@engine.Greets]) -> String {
  let buf = StringBuilder()
  for x in xs {
    buf.write_string(x.greet())
    buf.write_char('\n')
  }
  buf.to_string()
}

///|
pub fn run() -> String {
  let p : @plugin.Plugin = { name: "third-party" }
  all_greetings([p as &@engine.Greets])
}

///|
test "third-party type dispatches through a foreign open trait object" {
  assert_eq(run(), "hi from third-party\n")
}
