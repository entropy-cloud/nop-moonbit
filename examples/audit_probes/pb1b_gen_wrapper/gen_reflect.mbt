///|
pub(all) struct DeviceOps(@owner.Device)

///|
pub impl @engine.BeanOps for DeviceOps with get_prop(self, name) {
  match name {
    "id" => self.0.id
    "version" => self.0.version
    _ => raise @engine.EvalError::UndefinedMember(name)
  }
}

///|
pub fn register(
  devices : Array[@owner.Device],
  out : Array[&@engine.BeanOps],
) -> Unit {
  for d in devices {
    out.push(DeviceOps(d) as &@engine.BeanOps)
  }
}

///|
test "generated wrapper implements the engine trait and dispatches dynamically" {
  let out : Array[&@engine.BeanOps] = []
  register([{ id: 7, version: 3 }], out)
  let got = try out[0].get_prop("id") catch { _ => -1 }
  assert_eq(got, 7)
  let miss = try out[0].get_prop("nope") catch {
    @engine.EvalError::UndefinedMember(name) => if name == "nope" { -2 } else { -3 }
  }
  assert_eq(miss, -2)
}
