///|
pub(all) struct Device {
  id : Int
  mut version : Int
}

///|
pub fn Device::touch(self : Device) -> Int {
  self.version + 1
}
