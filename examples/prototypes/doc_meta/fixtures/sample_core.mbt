/// docmeta fixtures — core declarations (all 8 Decl kinds + traps).
/// This directory has no moon.pkg: moon ignores it (not compiled).
///|
#derive(Debug)
/// Core threshold evaluation.
///
/// @param metric 指标名，不可为空
/// @throws EInvalidMetric metric 为空串时抛出
#custom.feature(id="core-threshold", owner="iot", since="2026Q1")
pub fn eval_threshold(metric : String, row : Row) -> Bool raise EvalError {
  let tricky = "string with // fake comment and ( fake parens )"
  /* nested /* block */ comment inside body */
  metric != "" && row.score > 0
}

///|
/// Four slashes below is a plain comment, not doc.
//// this line is NOT a doc comment
pub struct Point {
  x : Int
  y : Int
}

///|
/// Color variants.
pub enum Color {
  Red
  Green(Int)
  Blue(String, Bool)
}

///|
/// Big error surface.
pub error BigErr {
  EOne
  ETwo(String)
}

///|
/// Small error surface.
suberror SmallErr {
  ESmall
}

///|
/// Greeter contract.
pub trait Greeter {
  greet(Self, name : String) -> String
}

///|
impl Greeter for Point with fn greet(self, name : String) -> String {
  name
}

///|
/// Type forms.
type AliasPoint = Point

///|
pub type Wrapped(Int)

///|
priv type AbstractMarker

///|
let counter = 1

///|
pub const MAX : Int = 10
