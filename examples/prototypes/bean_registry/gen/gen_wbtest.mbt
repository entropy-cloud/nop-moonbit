// Phase 1 proofs: A-1 negative classes (fail-fast + entry path), A-2 merge
// algebra vectors, and structural (parse-back) assertions of emitted code.

///|
const SPEC_YAML =
  #|module: iot.device
  #|types:
  #|  Device:
  #|    reflect: full
  #|    depth: 1
  #|    props:
  #|      id: { access: read }
  #|      name: { access: read_write }
  #|      shadow: { access: read }
  #|      config: { access: read }
  #|      hidden_note: { access: read_write }
  #|    methods:
  #|      rename: { access: call, arity: 1, raises: true }
  #|    annotations:
  #|      - { name: Audited, args: { level: "strict" } }
  #|    constructor:
  #|      fields: [config]
  #|      inject: [bean:Config]
  #|  DeviceShadow:
  #|    reflect: props
  #|    props:
  #|      version: { access: read, doc: "乐观锁版本" }
  #|  Config:
  #|    reflect: full
  #|    props:
  #|      region: { access: read_write }
  #|      retries: { access: read }
  #|    constructor:
  #|      fields: [region, retries]
  #|      inject: [VStr:cn-east, VInt:3]
  #|functions:
  #|  eval_threshold:
  #|    as: THRESHOLD
  #|    namespace: math
  #|    arity: 2
  #|    raises: true

///|
const DELTA_NONE_YAML =
  #|after: iot-device.reflect.yaml
  #|module: iot.device
  #|types:
  #|  Device:
  #|    props:
  #|      hidden_note: { access: none }

///|
const SPEC_MBTI =
  #|package "entropy-cloud/nop-moonbit/examples/prototypes/bean_registry"
  #|
  #|pub fn eval_threshold(Int, Int) -> Int raise DeviceError
  #|
  #|pub(all) suberror DeviceError {
  #|  UnknownKey(String)
  #|}
  #|
  #|pub(all) struct Config {
  #|  mut region : String
  #|  retries : Int
  #|}
  #|
  #|pub(all) struct DeviceShadow {
  #|  reported : Map[String, String]
  #|  mut desired : Map[String, String]
  #|  version : Int
  #|}
  #|
  #|pub(all) struct Device {
  #|  id : String
  #|  mut name : String
  #|  shadow : DeviceShadow
  #|  config : Config
  #|  mut hidden_note : String
  #|}
  #|pub fn Device::rename(Self, String) -> Unit raise DeviceError

///|
fn base_docs() -> Array[Document] raise SpecError {
  [
    parse_document("iot-device.reflect.yaml", SPEC_YAML),
    parse_document("iot-device.delta.reflect.yaml", DELTA_NONE_YAML),
  ]
}

///|
fn base_spec() -> Merged raise SpecError {
  load_spec(base_docs())
}

///|
fn loaded_spec(extra : String) -> Merged raise SpecError {
  let docs : Array[Document] = [
    parse_document("iot-device.reflect.yaml", SPEC_YAML),
    parse_document("d.yaml", extra),
  ]
  load_spec(docs)
}

///|
fn[T] assert_match(res : Result[T, Diag], needle : String) -> Unit raise {
  match res {
    Err(d) => {
      let txt = Diag::to_string(d)
      if !txt.contains(needle) {
        fail("diagnostic '\{txt}' should mention '\{needle}'")
      }
    }
    Ok(_) => fail("expected validation failure mentioning \{needle}")
  }
}

///|
fn spec_result(yaml : String, mbti_text : String) -> Result[Merged, Diag] {
  try_spec(fn() raise SpecError {
    let spec = load_spec([parse_document("a.yaml", yaml)])
    validate_spec(spec, parse_mbti(mbti_text))
    spec
  })
}

///|
test "A-1 negative: nonexistent member rejected with entry path" {
  let y1 =
    #|module: iot.device
    #|types:
    #|  Device:
    #|    reflect: full
    #|    props:
    #|      nope: { access: read }
  assert_match(spec_result(y1, SPEC_MBTI), "types.Device.props.nope")
}

///|
test "A-1 negative: priv member (off pub surface) rejected" {
  // `secret` exists only as a priv field in the owner source, so it is absent
  // from the .mbti pub surface -> registration must fail (INV-R4).
  let y2 =
    #|module: iot.device
    #|types:
    #|  Device:
    #|    reflect: full
    #|    props:
    #|      secret: { access: read }
  assert_match(spec_result(y2, SPEC_MBTI), "types.Device.props.secret")
}

///|
test "A-1 negative: arity mismatch rejected" {
  let extra = "after: iot-device.reflect.yaml\nmodule: iot.device\ntypes:\n  Device:\n    methods:\n      rename: { access: call, arity: 2, raises: true }\n"
  assert_match(
    try_spec(fn() raise SpecError {
      let spec = loaded_spec(extra)
      validate_spec(spec, parse_mbti(SPEC_MBTI))
      spec
    }),
    "types.Device.methods.rename.arity",
  )
}

///|
test "A-1 negative: raises mismatch rejected" {
  let extra = "after: iot-device.reflect.yaml\nmodule: iot.device\ntypes:\n  Device:\n    methods:\n      rename: { access: call, arity: 1, raises: false }\n"
  assert_match(
    try_spec(fn() raise SpecError {
      let spec = loaded_spec(extra)
      validate_spec(spec, parse_mbti(SPEC_MBTI))
      spec
    }),
    "types.Device.methods.rename.raises",
  )
}

///|
test "A-1 negative: write on non-mut field rejected" {
  let y3 =
    #|module: iot.device
    #|types:
    #|  DeviceShadow:
    #|    reflect: props
    #|    props:
    #|      version: { access: read_write }
  assert_match(spec_result(y3, SPEC_MBTI), "types.DeviceShadow.props.version")
}

///|
test "A-1 negative: missing after reference rejected" {
  assert_match(
    try_spec(fn() raise SpecError {
      let docs : Array[Document] = [
        parse_document("iot-device.reflect.yaml", SPEC_YAML),
        parse_document("d.yaml", "after: ghost.yaml\nmodule: iot.device\n"),
      ]
      let _ = order_documents(docs)
      ()
    }),
    "d.yaml.after",
  )
}

///|
test "A-1 negative: after-chain without baseline rejected" {
  // a delta cycle among themselves leaves the chain without a baseline
  assert_match(
    try_spec(fn() raise SpecError {
      let _ = order_documents([
        parse_document("a.yaml", "after: b.yaml\nmodule: iot.device\n"),
        parse_document("b.yaml", "after: a.yaml\nmodule: iot.device\n"),
      ])
      ()
    }),
    "baseline",
  )
  // a valid root with two continuations is a broken chain
  assert_match(
    try_spec(fn() raise SpecError {
      let _ = order_documents([
        parse_document("a.yaml", "module: iot.device\n"),
        parse_document("b.yaml", "after: a.yaml\nmodule: iot.device\n"),
        parse_document("c.yaml", "after: a.yaml\nmodule: iot.device\n"),
      ])
      ()
    }),
    "continue",
  )
}

///|
test "A-1 negative: type cycle rejected" {
  let mbti_text =
    #|pub(all) struct A {
    #|  b : B
    #|}
    #|
    #|pub(all) struct B {
    #|  a : A
    #|}
  let y4 =
    #|module: iot.device
    #|types:
    #|  A:
    #|    reflect: props
    #|    props:
    #|      b: { access: read }
    #|  B:
    #|    reflect: props
    #|    props:
    #|      a: { access: read }
  assert_match(spec_result(y4, mbti_text), "cycle")
}

///|
test "A-1 negative: inject/fields length mismatch rejected at parse" {
  assert_match(
    parse_res_err(
      "module: iot.device\ntypes:\n  C:\n    reflect: full\n    constructor:\n      fields: [a, b]\n      inject: [VStr:x]\n",
    ),
    "equal length",
  )
}

///|
test "A-1 negative: bean reference to unregistered bean rejected" {
  let mbti_text =
    #|pub(all) struct C {
    #|  p : Int
    #|}
  let y5 =
    #|module: iot.device
    #|types:
    #|  C:
    #|    reflect: full
    #|    props:
    #|      p: { access: read }
    #|    constructor:
    #|      fields: [p]
    #|      inject: [bean:Ghost]
  assert_match(spec_result(y5, mbti_text), "bean:Ghost")
}

///|
test "A-1 negative: bean dependency cycle rejected" {
  let mbti_text =
    #|pub(all) struct X {
    #|  p : Int
    #|}
    #|
    #|pub(all) struct Y {
    #|  q : Int
    #|}
  let y6 =
    #|module: iot.device
    #|types:
    #|  X:
    #|    reflect: full
    #|    props:
    #|      p: { access: read }
    #|    constructor:
    #|      fields: [p]
    #|      inject: [bean:Y]
    #|  Y:
    #|    reflect: full
    #|    props:
    #|      q: { access: read }
    #|    constructor:
    #|      fields: [q]
    #|      inject: [bean:X]
  assert_match(spec_result(y6, mbti_text), "cycle")
}

///|
test "A-1 negative: constructor on non-pub(all) type rejected" {
  let mbti_text =
    #|pub struct N {
    #|  p : Int
    #|}
  let y7 =
    #|module: iot.device
    #|types:
    #|  N:
    #|    reflect: full
    #|    props:
    #|      p: { access: read }
    #|    constructor:
    #|      fields: [p]
    #|      inject: [VInt:1]
  assert_match(spec_result(y7, mbti_text), "pub(all)")
}

///|
test "A-1 negative: unsupported prop type rejected" {
  let mbti_text =
    #|pub(all) struct F {
    #|  cb : (Int) -> Int
    #|}
  let y8 =
    #|module: iot.device
    #|types:
    #|  F:
    #|    reflect: props
    #|    props:
    #|      cb: { access: read }
  assert_match(spec_result(y8, mbti_text), "types.F.props.cb")
}

///|
test "A-1 negative: literal inject type mismatch rejected" {
  let mbti_text =
    #|pub(all) struct C {
    #|  p : Int
    #|}
  let y9 =
    #|module: iot.device
    #|types:
    #|  C:
    #|    reflect: full
    #|    props:
    #|      p: { access: read }
    #|    constructor:
    #|      fields: [p]
    #|      inject: [VStr:x]
  assert_match(spec_result(y9, mbti_text), "does not match field")
}

///|
fn parse_res_err(yaml : String) -> Result[Unit, Diag] {
  try_spec(fn() raise SpecError {
    let _ = parse_document("c.yaml", yaml)
    ()
  })
}

///|
test "A-2 merge: key-path whole replacement keeps siblings" {
  let spec = base_spec()
  match spec.types.get("Device") {
    Some(t) => {
      // delta closes only hidden_note; siblings are untouched
      assert_true(t.props.contains("id"))
      assert_false(t.props.contains("hidden_note"))
    }
    None => fail("Device missing")
  }
}

///|
test "A-2 merge: later document overwrites earlier value" {
  let spec = loaded_spec(
    "after: iot-device.reflect.yaml\nmodule: iot.device\ntypes:\n  Device:\n    props:\n      id: { access: read_write }\n",
  )
  let id = spec.types["Device"].props["id"]
  let gate = match parse_prop_access(id.access) {
    Some(g) => g
    None => fail("bad access")
  }
  assert_eq(prop_access_to_string(gate), "read_write")
}

///|
test "A-2 merge: access none removes member entirely" {
  let spec = base_spec()
  assert_false(spec.types["Device"].props.contains("hidden_note"))
}

///|
test "A-2 merge: type-level keys are independent of member entries" {
  let spec = loaded_spec(
    "after: iot-device.reflect.yaml\nmodule: iot.device\ntypes:\n  Device:\n    annotations:\n      - { name: Fresh }\n",
  )
  assert_eq(spec.types["Device"].annotations.length(), 1)
  assert_eq(spec.types["Device"].annotations[0].name, "Fresh")
  // member keys survived the type-level replacement
  assert_true(spec.types["Device"].props.contains("id"))
  // meta: annotation args carried as pairs
  assert_eq(spec.types["Device"].annotations[0].args.length(), 0)
}

///|
test "A-2 merge: functions merge per key" {
  let spec = base_spec()
  assert_eq(spec.functions["eval_threshold"].as_, "THRESHOLD")
  assert_eq(spec.functions["eval_threshold"].ns, "math")
}

///|
test "emit: structure parse-back + determinism + header" {
  let spec = base_spec()
  let mbti = parse_mbti(SPEC_MBTI)
  validate_spec(spec, mbti)
  let code = emit(spec, mbti, "reflect/iot-device.reflect.yaml")
  // structural probe: parse emitted lines back — every wrapper struct and
  // trait impl is recoverable from the artifact itself
  let impls : Array[String] = []
  let wrappers : Array[String] = []
  for line in code.split("\n") {
    let l = line.trim().to_owned()
    if l.has_prefix("pub impl @engine.BeanOps for ") {
      impls.push(l)
    }
    if l.has_prefix("pub(all) struct ") && l.contains("Ops(@owner.") {
      wrappers.push(l)
    }
  }
  assert_eq(wrappers.length(), 3)
  assert_eq(impls.length(), 12) // 3 types x 4 trait methods
  // deterministic: same input, same bytes
  let code2 = emit(spec, mbti, "reflect/iot-device.reflect.yaml")
  assert_eq(code, code2)
  // generated header contract (INV-R2)
  assert_true(
    code.has_prefix(
      "// generated from reflect/iot-device.reflect.yaml -- do not edit",
    ),
  )
}

///|
test "emit: meta/bindings/functions/registry content assertions" {
  let spec = base_spec()
  let mbti = parse_mbti(SPEC_MBTI)
  validate_spec(spec, mbti)
  let code = emit(spec, mbti, "spec")
  // (b) meta: delta-none member excluded; annotation carries args
  assert_false(code.contains("name: \"hidden_note\""))
  assert_true(code.contains("name: \"Audited\""))
  assert_true(code.contains("\"level\", \"strict\""))
  // (c) bindings: key = Type.member, self-first arity
  assert_true(code.contains("key: \"Device.rename\","))
  assert_true(code.contains("key: \"Device.id\","))
  assert_false(code.contains("key: \"Device.hidden_note\""))
  // functions layer: as-name + namespace
  assert_true(code.contains("name: \"THRESHOLD\","))
  assert_true(code.contains("ns: \"math\","))
  // (d) registry: topo order Config before Device (INV-3)
  match code.find("reg.register(\"Config\"") {
    Some(i) =>
      match code.find("reg.register(\"Device\"") {
        Some(j) => assert_true(i < j)
        None => fail("no Device register")
      }
    None => fail("no Config register")
  }
  assert_true(code.contains("build_iot_device_registry"))
  // inject literals land as owner-typed expressions
  assert_true(code.contains("region: \"cn-east\", retries: 3"))
}

// WI41: docmeta delta adapter + first delta slot (comment-metadata §4.2).

///|
const DOCMETA_YAML =
  #|module: iot.device
  #|delta:
  #|  - key: Device
  #|    granularity: props
  #|    access: read
  #|  - key: DeviceShadow
  #|    granularity: props
  #|    access: read

///|
test "docmeta delta: adapted, merged at first delta slot, access expanded onto pub props" {
  let mbti = parse_mbti(SPEC_MBTI)
  let meta = adapt_docmeta(
    "iot.device.docmeta.delta.reflect.yaml",
    DOCMETA_YAML,
    mbti,
  )
  assert_true(meta.docmeta)
  assert_true(meta.after == "")
  // docmeta entries carry no member names: the props come from `.mbti` (INV-R4)
  assert_true(meta.types["Device"].props.contains("hidden_note"))
  let spec = load_spec([
    parse_document("iot-device.reflect.yaml", SPEC_YAML),
    meta,
  ])
  validate_spec(spec, mbti)
  // granularity lands as the reflect gate (key -> types.<key>.reflect)
  assert_true(spec.types["Device"].reflect == "props")
  assert_true(spec.types["DeviceShadow"].reflect == "props")
  // access: read expanded onto every pub prop, incl. fields the handwritten
  // baseline had closed or left unlisted
  assert_true(spec.types["Device"].props["hidden_note"].access == "read")
  assert_true(spec.types["DeviceShadow"].props["desired"].access == "read")
  assert_true(spec.types["DeviceShadow"].props["reported"].access == "read")
}

///|
test "docmeta delta: first-delta slot conflict with handwritten omitted-after delta names both paths" {
  let mbti = parse_mbti(SPEC_MBTI)
  let meta = adapt_docmeta(
    "iot.device.docmeta.delta.reflect.yaml",
    DOCMETA_YAML,
    mbti,
  )
  let res = try_spec(fn() raise SpecError {
    let _ = order_documents([
      parse_document("iot-device.reflect.yaml", SPEC_YAML),
      // handwritten delta that also omits after: — competes for the slot
      parse_document(
        "hand.delta.reflect.yaml", "module: iot.device\ntypes:\n  Device:\n    reflect: full\n",
      ),
      meta,
    ])
  })
  assert_match(res, "first-delta slot conflict")
  assert_match(res, "iot.device.docmeta.delta.reflect.yaml")
  assert_match(res, "hand.delta.reflect.yaml")
}

///|
test "docmeta delta: reflect target off pub surface rejected via .mbti channel" {
  let mbti = parse_mbti(SPEC_MBTI)
  let res = try_spec(fn() raise SpecError {
    adapt_docmeta(
      "iot.device.docmeta.delta.reflect.yaml", "module: iot.device\ndelta:\n  - key: Hidden\n    granularity: props\n    access: read\n",
      mbti,
    )
  })
  assert_match(res, "Hidden")
  assert_match(res, "not on pub surface")
}

///|
test "docmeta delta: granularity restricted to props|full, access restricted to read" {
  let mbti = parse_mbti(SPEC_MBTI)
  let bad_gate = try_spec(fn() raise SpecError {
    adapt_docmeta(
      "d.yaml", "module: iot.device\ndelta:\n  - key: Device\n    granularity: none\n",
      mbti,
    )
  })
  assert_match(bad_gate, "props|full")
  let bad_access = try_spec(fn() raise SpecError {
    adapt_docmeta(
      "d.yaml", "module: iot.device\ndelta:\n  - key: Device\n    granularity: props\n    access: read_write\n",
      mbti,
    )
  })
  assert_match(bad_access, "restricted to read")
}
