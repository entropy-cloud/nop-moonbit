///|
pub(all) struct Plugin {
  name : String
}

///|
pub impl @engine.Greets for Plugin with greet(self) {
  "hi from " + self.name
}
