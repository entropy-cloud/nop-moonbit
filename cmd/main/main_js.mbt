///|
/// CLI shell (js backend). The core async/fs package does not provide file
/// I/O on js, so `doc-extract` on js prints a backend note; the demo
/// behavior is identical to the native/wasm shell. Prototype decision
/// recorded in the plan: the e2e gate runs on the default target.
///|
fn main {
  let args = arguments()
  if args.length() > 1 && args[1] == "doc-extract" {
    println("doc-extract: file I/O requires the native or wasm target on this toolchain; rerun with `moon run cmd/main --target native -- doc-extract ...`")
    return
  }
  for l in run_demo() {
    println(l)
  }
}
