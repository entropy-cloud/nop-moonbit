///|
pub struct Layer {
  priority : Int
  extends_super : Bool
}

///|
pub fn make_layer(priority : Int, extends_super : Bool) -> Layer {
  { priority, extends_super }
}
