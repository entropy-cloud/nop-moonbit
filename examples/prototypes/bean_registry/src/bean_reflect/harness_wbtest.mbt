// WI37 harness proofs (owner spec §6 A-4..A-7, R-2) — live in the generated
// package, which already imports all three sides (no cycle).

///|
fn eval_env() -> @engine.EvalEnv raise {
  let env = @engine.EvalEnv::new()
  env.add_bindings(t_bindings())
  for f in t_functions() {
    env.add_function(f)
  }
  let reg = build_iot_device_registry()
  env.set_var("dev", reg.resolve("Device"))
  env.set_var("cfg", reg.resolve("Config"))
  env
}

///|
test "A-4 positive: scope member via bindings (prop)" {
  let env = eval_env()
  let v = @engine.eval(env, @engine.EMember(@engine.EVar("dev"), "id"))
  match v {
    @engine.VStr(s) => assert_eq(s, "") // registry default (uncovered ctor field)
    _ => fail("expected VStr")
  }
}

///|
test "A-4 positive: method call via bindings (self first)" {
  let env = eval_env()
  let v = @engine.eval(
    env,
    @engine.EMethodCall(@engine.EVar("dev"), "rename", [@engine.EStr("renamed")]),
  )
  match v {
    @engine.VNull => ()
    _ => fail("expected VNull")
  }
}

///|
test "A-4 positive: as-name hits the functions layer" {
  let env = eval_env()
  let v = @engine.eval(
    env,
    @engine.EFnCall("SUM", [@engine.EInt(2), @engine.EInt(40)]),
  )
  match v {
    @engine.VInt(i) => assert_eq(i, 42)
    _ => fail("expected VInt")
  }
}

///|
test "A-4 positive: namespace name hits the namespaces layer" {
  let env = eval_env()
  let v = @engine.eval(
    env,
    @engine.ENSCall("math", "THRESHOLD", [@engine.EInt(1), @engine.EInt(41)]),
  )
  match v {
    @engine.VInt(i) => assert_eq(i, 42)
    _ => fail("expected VInt")
  }
}

///|
test "A-4 negative: off-table member raises EUndefinedMember" {
  let env = eval_env()
  let r = Ok(
    @engine.eval(env, @engine.EMember(@engine.EVar("dev"), "hidden_note")),
  ) catch {
    e => Err(e)
  }
  match r {
    Err(@engine.EvalError::UndefinedMember(key)) =>
      assert_true(key.contains("hidden_note"))
    _ => fail("expected UndefinedMember")
  }
}

///|
test "A-4 negative: unknown function raises EUndefinedFn" {
  let env = eval_env()
  let r = Ok(@engine.eval(env, @engine.EFnCall("NOPE", []))) catch {
    e => Err(e)
  }
  match r {
    Err(@engine.EvalError::UndefinedFn(name)) => assert_eq(name, "NOPE")
    _ => fail("expected UndefinedFn")
  }
}

///|
test "A-4 negative: unknown namespace raises EUndefinedFn" {
  let env = eval_env()
  let r = Ok(@engine.eval(env, @engine.ENSCall("nope", "THRESHOLD", []))) catch {
    e => Err(e)
  }
  match r {
    Err(@engine.EvalError::UndefinedFn(name)) =>
      assert_true(name.contains("$nope"))
    _ => fail("expected UndefinedFn")
  }
}

///|
test "A-4 negative: unknown frame variable raises EUndefinedVariable" {
  let env = eval_env()
  let r = Ok(@engine.eval(env, @engine.EVar("ghost"))) catch { e => Err(e) }
  match r {
    Err(@engine.EvalError::UndefinedVariable(name)) => assert_eq(name, "ghost")
    _ => fail("expected UndefinedVariable")
  }
}

///|
test "A-5 hot path: set_prop write lands on the direct field (INV-4)" {
  let device : @owner.Device = {
    id: "d-1",
    name: "",
    shadow: { reported: Map([]), desired: Map([]), version: 0, },
    config: { region: "cn-east", retries: 3, },
    hidden_note: "",
  }
  let bean = DeviceOps(device) as &@engine.BeanOps
  bean.set_prop("name", @engine.VStr("written-via-ops"))
  // direct field read on the owner value: no map, no boxing on the hot path
  assert_eq(device.name, "written-via-ops")
}

///|
test "A-6 annotations are queryable by name from the meta table (INV-5/6)" {
  let metas = t_meta()
  match @engine.annotation_args(metas, "Device", "id", "Audited") {
    Some(args) => {
      assert_true(args.contains("level"))
      assert_eq(args["level"], "strict")
    }
    None => fail("annotation Audited not found")
  }
  // delta-added annotation with no args
  match @engine.annotation_args(metas, "Device", "id", "DeltaMarked") {
    Some(args) => assert_eq(args.length(), 0)
    None => fail("annotation DeltaMarked not found")
  }
  // miss returns None
  assert_true(@engine.annotation_args(metas, "Device", "id", "Nope") is None)
}

///|
test "A-7 ToJson projection golden, delta-none field excluded" {
  let metas = @engine.meta_index(t_meta())
  let reg = build_iot_device_registry()
  let device = match reg.resolve("Device") {
    @engine.VObj(o) => o
    _ => fail("expected VObj")
  }
  // golden, in sorted-key canonical form (map stringify order is
  // backend-dependent, so the projection is rendered through sorted keys)
  let json = @engine.project_json(device, metas)
  let obj = match json {
    @json.Json::Object(o) => o
    _ => fail("expected object")
  }
  let buf = StringBuilder()
  for i, k in @engine.sorted_object_keys(obj) {
    if i > 0 {
      buf.write_string(";")
    }
    buf.write_string("\{k}=\{obj[k].stringify()}")
  }
  inspect(
    buf.to_string(),
    content=(
      // WI41: the docmeta access expansion surfaces shadow.reported/desired
      // (read), so the projection now includes them alongside version
      #|config={"region":"cn-east","retries":3};id="";name="";shadow={"desired":{},"reported":{},"version":0}
    ),
  )
  // delta-none exclusion is the load-bearing part of the golden
  assert_true(obj.contains("id"))
  assert_false(obj.contains("hidden_note"))
}

///|
test "A-3 registry: topo order Config before Device, INV-1 resolve by name" {
  let reg = build_iot_device_registry()
  assert_eq(reg.names()[0], "Config")
  assert_eq(reg.names()[1], "Device")
  assert_true(reg.resolve("Device") is @engine.VObj(_))
  let missing = try {
    let _ = reg.resolve("Ghost")
    Ok(())
  } catch {
    _ => Err(())
  }
  assert_true(missing is Err(_))
}

///|
/// R-2: quantified &BeanOps dispatch overhead vs direct field access.
/// Uses the monotonic clock from moonbitlang/core/bench (all four backends).
/// Numbers are printed for the Verification record; the correctness
/// assertion guards the measurement.
test "R-2 &BeanOps dispatch overhead measurement" {
  let device : @owner.Device = {
    id: "d-1",
    name: "",
    shadow: { reported: Map([]), desired: Map([]), version: 0, },
    config: { region: "cn-east", retries: 3, },
    hidden_note: "",
  }
  let bean = DeviceOps(device) as &@engine.BeanOps
  let n = 1_000_000
  // direct field access
  let t0 = @bench.monotonic_clock_start()
  let mut acc = 0
  for i in 0..<n {
    acc += device.name.length() + i
  }
  let d_direct_us = @bench.monotonic_clock_end(t0)
  // &BeanOps dynamic dispatch + newtype unwrap
  let t1 = @bench.monotonic_clock_start()
  let mut acc2 = 0
  for i in 0..<n {
    let v = bean.get_prop("name")
    match v {
      @engine.VStr(s) => acc2 += s.length() + i
      _ => acc2 += 0
    }
  }
  let d_dispatch_us = @bench.monotonic_clock_end(t1)
  let per_direct = d_direct_us / n.to_double() * 1000.0
  let per_dispatch = d_dispatch_us / n.to_double() * 1000.0
  let ratio = d_dispatch_us / d_direct_us
  println(
    "R2 direct=\{d_direct_us}us dispatch=\{d_dispatch_us}us per-op-direct=\{per_direct}ns per-op-dispatch=\{per_dispatch}ns ratio=\{ratio}",
  )
  assert_eq(acc > 0, true)
  assert_eq(acc2 > 0, true)
}
