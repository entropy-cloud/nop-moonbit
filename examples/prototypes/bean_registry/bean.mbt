///|
/// Bean (b): construction target with injected config.
#custom.reflect(granularity="props", access="read", members="region,retries")
pub(all) struct Config {
  mut region : String
  retries : Int32
}

///|
/// Nested projection target for Device.shadow (depth 1).
#custom.reflect(granularity="props", access="read", members="reported,desired,version")
pub(all) struct DeviceShadow {
  reported : Map[String, String]
  mut desired : Map[String, String]
  version : Int32
}

///|
pub(all) suberror DeviceError {
  UnknownKey(String)
}

///|
/// Owner bean (a): mut + non-mut fields, nested struct, delta-closed member.
#custom.reflect(granularity="full", members="id,name,shadow,config,hidden_note")
pub(all) struct Device {
  id : String
  mut name : String
  shadow : DeviceShadow
  config : Config
  mut hidden_note : String
}

///|
/// Registered method: pub arity 1 (receiver excluded), raises.
pub fn Device::rename(self : Device, name : String) -> Unit raise DeviceError {
  if name == "" {
    raise DeviceError::UnknownKey("empty name")
  }
  self.name = name
}

///|
/// Registered host function for the expression-engine functions layer.
pub fn eval_threshold(a : Int32, b : Int32) -> Int32 raise DeviceError {
  if a < 0 {
    raise DeviceError::UnknownKey("threshold must be non-negative")
  }
  a + b
}

///|
/// Registered host function without namespace (functions layer, A-4).
pub fn eval_sum(a : Int32, b : Int32) -> Int32 {
  a + b
}
