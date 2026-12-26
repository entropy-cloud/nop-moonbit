#derive(ToJson, FromJson, Eq, Debug)
pub(all) struct Point {
  x : Int
  y : Int
}

// A derived impl is still an `impl`: dot syntax needs the explicit promotion (G6).
///|
pub extend Point with ToJson::{to_json}

///|
test "built-in derive round-trips through Json (after explicit extend)" {
  let p : Point = { x: 1, y: 2 }
  let j = p.to_json()
  let back : Point = @json.from_json(j)
  assert_eq(back, { x: 1, y: 2 })
}
