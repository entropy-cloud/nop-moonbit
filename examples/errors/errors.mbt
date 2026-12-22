///|
pub suberror ConfigError {
  MissingKey(key~ : String)
  InvalidValue(key~ : String, String)
}

///|
pub fn read_port(map : Map[String, String]) -> Int32 raise ConfigError {
  let raw = match map.get("port") {
    Some(raw) => raw
    None => raise ConfigError::MissingKey(key="port")
  }
  @string.parse_int(raw) catch {
    _ => raise ConfigError::InvalidValue(key="port", raw)
  }
}

///|
pub fn read_port_or(
  map : Map[String, String],
  default : Int32,
) -> Int32 noraise {
  read_port(map) catch {
    _ => default
  }
}

///|
test "errors carry labeled payloads" {
  try read_port({ "port": "nope" }) catch {
    ConfigError::InvalidValue(key~, value) => {
      assert_eq(key, "port")
      assert_eq(value, "nope")
    }
    _ => fail("unexpected error")
  } noraise {
    _ => fail("expected ConfigError")
  }
}

///|
test "expected success calls the raising function directly" {
  assert_eq(read_port({ "port": "8080" }), 8080)
}

///|
test "noraise fallback handles every error" {
  assert_eq(read_port_or({}, 3000), 3000)
  assert_eq(read_port_or({ "port": "80" }, 3000), 80)
}

///|
test "panic try! aborts instead of propagating" {
  ignore(try! read_port({ "port": "nope" }))
}
