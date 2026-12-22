///|
extern "js" fn js_identity(x : Int32) -> Int32 =
  #|(x) => x

///|
extern "js" fn js_array_length(a : FixedArray[Int32]) -> Int32 =
  #|(a) => a.length

///|
test "js ffi: inline js and FixedArray at the boundary" {
  assert_eq(js_identity(42), 42)
  let fixed : FixedArray[Int32] = [1, 2, 3]
  assert_eq(js_array_length(fixed), 3)
}

///|
#external
pub type JsObject

///|
extern "js" fn js_object() -> JsObject =
  #|() => ({})

///|
test "external type declaration" {
  let obj : JsObject = js_object()
  ignore(obj)
}
