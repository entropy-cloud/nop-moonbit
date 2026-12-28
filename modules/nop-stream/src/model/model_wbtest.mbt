/// INV-M1~M8 测试（黑盒）：canonical JSON 键序幂等 / SHA-256 已知向量 /
/// 指纹确定性与结构敏感度 / 派生（框架状态+需求）/ 合同 typed fail 面 /
/// 结构参数分类 / builder 绑定推导与 canonical 排序 / JoinType/JoinMatch。

///|
fn err_kind(f : () -> Unit raise GraphIRError) -> String {
  try {
    f()
    "ok"
  } catch {
    e =>
      match e {
        EInvalidRequirement(_) => "EInvalidRequirement"
        EInvalidState(_) => "EInvalidState"
        EFailClosed(_) => "EFailClosed"
      }
  }
}

///|
test "sha256 known vectors" {
  // FIPS 180-4 test vectors
  assert_eq(
    sha256_hex(""),
    "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  )
  assert_eq(
    sha256_hex("abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
  assert_eq(
    sha256_hex("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"),
    "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1",
  )
}

///|
test "canonical json: key order idempotent, arrays keep order" {
  let a = JObj(Map([("b", JInt(1L)), ("a", JArr([JStr("x"), JInt(2L)]))]))
  assert_eq(a.canonical_json(), "{\"a\":[\"x\",2],\"b\":1}")
  let b = JObj(Map([("a", JArr([JStr("x"), JInt(2L)])), ("b", JInt(1L))]))
  assert_eq(b.canonical_json(), a.canonical_json())
  // canonicalize is idempotent
  assert_eq(a.canonicalize().canonical_json(), a.canonical_json())
}

///|
fn sample_ir() -> GraphIR raise GraphIRError {
  let b = GraphIRBuilder::new()
  b.add_source("s1", fn(s) { s.shardable = true })
  b.operator("m1", "map", fn(n) { n.params.set("source", JStr("x + 1")) })
  b.operator("w1", "window-aggregate", fn(_n) {  })
  b.stream("e1", "s1", "m1", fn(_s) {  })
  b.stream("e2", "m1", "w1", fn(s) {
    s.partitioning = Some({ ty: "HASH", key_expr: Some("k"), })
  })
  b.add_sink("out1", fn(s) {
    s.commit_protocol = Some("two-phase-commit")
    s.participant = true
  })
  b.stream("e3", "w1", "out1", fn(_s) {  })
  b.build()
}

///|
test "derive: framework states + requirements" {
  let ir = sample_ir()
  // window-aggregate → keyed-state; source → enumerator+reader; sink 2pc → commit
  let names : Array[String] = []
  for d in ir.states {
    names.push(d.name)
  }
  sort_strs(names)
  assert_eq(names, [
    "out1-commit-state", "s1-enumerator-state", "s1-reader-state", "w1-keyed-state",
  ])
  let reqs : Array[String] = []
  for r in ir.requirements {
    reqs.push(r.name())
  }
  // canonical order = enum declaration order (ordinal), not alphabetical
  assert_eq(reqs, [
    "STATEFUL_PROCESSING", "KEYED_STATE_PROCESSING", "DURABLE_CHECKPOINT", "TWO_PHASE_COMMIT_SINK",
  ])
  // stateful node got its derived state ref attached
  assert_eq(ir.operators[1].states, ["w1-keyed-state"])
}

///|
test "fingerprint: deterministic + structurally sensitive + invariant to bean change" {
  let ir1 = sample_ir()
  let fp1 = fingerprint_of(ir1)
  let ir2 = sample_ir()
  let fp2 = fingerprint_of(ir2)
  assert_eq(fp1.digest, fp2.digest)
  assert_eq(fp1.is_compatible_with(Some(fp2)), true)
  // digest is 64 lowercase hex
  assert_eq(fp1.digest.char_length(), 64)
  // logical change (bean/xpl source) must NOT move the digest
  let node = ir2.operators[0]
  node.params.set("source", JStr("totally-different-expr"))
  let fp3 = fingerprint_of(ir2)
  assert_eq(fp3.digest, fp1.digest)
  // structural change (parallelism) MUST move the digest
  node.parallelism = 4
  let fp4 = fingerprint_of(ir2)
  assert_eq(fp4.digest == fp1.digest, false)
  assert_eq(fp4.is_compatible_with(Some(fp1)), false)
  // diff summary reports the changed operator
  assert_eq(fp1.diff_summary(Some(fp4)), "changed operator m1")
  // stored-form digest-only side skips structural diff
  let stored = fingerprint_from_stored(fp1.hash_face_version, fp1.digest, None)
  assert_eq(
    fp1.diff_summary(Some(stored)),
    "digest-only fingerprint side; structural diff unavailable (digests differ)",
  )
  assert_eq(fp1.diff_summary(None), "cannot diff against a null fingerprint")
}

///|
test "hash face: node lists sort by id; construction order irrelevant" {
  let b = GraphIRBuilder::new()
  b.operator("z", "union", fn(_n) {  })
  b.operator("a", "union", fn(_n) {  })
  b.stream("s-za", "z", "a", fn(_s) {  })
  b.stream("s-az", "a", "z", fn(_s) {  })
  let ir = b.build()
  let fp = fingerprint_of(ir)
  // construction order must not matter
  let b2 = GraphIRBuilder::new()
  b2.operator("a", "union", fn(_n) {  })
  b2.operator("z", "union", fn(_n) {  })
  b2.stream("s-az", "a", "z", fn(_s) {  })
  b2.stream("s-za", "z", "a", fn(_s) {  })
  assert_eq(fingerprint_of(b2.build()).digest, fp.digest)
  // operators are id-sorted in the face
  assert_eq(ir.operators[0].id, "a")
}

///|
test "canonical requirements dedup + declaration order" {
  let out = canonical_requirements([
    AtLeastOnce,
    StatefulProcessing,
    AtLeastOnce,
    DurableCheckpoint,
  ])
  let names : Array[String] = []
  for r in out {
    names.push(r.name())
  }
  assert_eq(names, [
    "STATEFUL_PROCESSING", "AT_LEAST_ONCE", "DURABLE_CHECKPOINT",
  ])
}

///|
test "contracts: unknown requirement typed fail + known parse" {
  assert_eq(
    parse_requirement("STRICT_EXACTLY_ONCE").name(),
    "STRICT_EXACTLY_ONCE",
  )
  assert_eq(
    err_kind(fn() raise GraphIRError {
      ignore(parse_requirement("NOT_A_REQUIREMENT"))
    }),
    "EInvalidRequirement",
  )
  assert_eq(
    err_kind(fn() raise GraphIRError { ignore(parse_requirement("")) }),
    "EInvalidRequirement",
  )
}

///|
test "validate_requirements: guarantee exclusivity + durable prerequisite typed fail" {
  assert_eq(
    err_kind(fn() raise GraphIRError {
      ignore(validate_requirements([StrictExactlyOnce, AtLeastOnce]))
    }),
    "EInvalidState",
  )
  assert_eq(
    err_kind(fn() raise GraphIRError {
      ignore(validate_requirements([IncrementalCheckpoint]))
    }),
    "EInvalidState",
  )
  assert_eq(
    validate_requirements([IncrementalCheckpoint, DurableCheckpoint]).length(),
    2,
  )
}

///|
test "validate_state_decls: stateful empty states + dangling refs + dup ids" {
  let ir = GraphIR::new()
  ir.operators = [GraphNode::new("w1", Some("window-aggregate"))]
  assert_eq(
    err_kind(fn() raise GraphIRError { validate_state_decls(ir) }),
    "EInvalidState",
  )
  let ir2 = GraphIR::new()
  let n2 = GraphNode::new("m1", Some("map"))
  n2.states.push("ghost")
  ir2.operators = [n2]
  assert_eq(
    err_kind(fn() raise GraphIRError { validate_state_decls(ir2) }),
    "EInvalidState",
  )
  let ir3 = GraphIR::new()
  ir3.operators = [
    GraphNode::new("m1", Some("map")),
    GraphNode::new("m1", Some("map")),
  ]
  assert_eq(
    err_kind(fn() raise GraphIRError { validate_state_decls(ir3) }),
    "EInvalidState",
  )
  // happy path: declared state + live owner + scope passes
  let ir4 = GraphIR::new()
  let n4 = GraphNode::new("m1", Some("map"))
  n4.states.push("st1")
  ir4.operators = [n4]
  ir4.states = [
    {
      name: "st1",
      kind: "MAP",
      scope: Some("OPERATOR"),
      owner: Some("m1"),
      key_schema: None,
      value_schema: None,
      ttl_ms: None,
    },
  ]
  validate_state_decls(ir4)
}

///|
test "classification: join family structural + connector faces + fail-closed" {
  assert_eq(
    classify_param(Some("equi-join"), "joinType", false, false),
    Structural,
  )
  assert_eq(
    classify_param(Some("equi-join"), "leftKeyExprs", false, false),
    Structural,
  )
  assert_eq(
    classify_param(Some("equi-join"), "watermarkInterval", false, false),
    Structural,
  )
  assert_eq(classify_param(Some("equi-join"), "bean", false, false), Excluded)
  assert_eq(classify_param(Some("map"), "source", false, false), Excluded)
  assert_eq(classify_param(Some("map"), "topic", false, false), UnknownParam)
  assert_eq(classify_param(Some("kafka"), "topic", true, false), Structural)
  assert_eq(
    classify_param(Some("kafka"), "bootstrapServers", true, false),
    Excluded,
  )
  assert_eq(
    classify_param(Some("kafka"), "commitOrdering", false, true),
    Structural,
  )
  assert_eq(classify_param(Some("kafka"), "password", false, true), Excluded)
  assert_eq(classify_param(Some("kafka"), "bogus", false, true), UnknownParam)
  assert_eq(
    structural_whitelist(Some("equi-join")).contains("leftKeyExprs"),
    true,
  )
  // fail-closed: unknown param on stateful kind must raise
  let params : Map[String, Jv] = Map([("mystery", JStr("v"))])
  assert_eq(
    err_kind(fn() raise GraphIRError {
      ignore(structural_params(Some("window-aggregate"), params))
    }),
    "EFailClosed",
  )
  // stateless kind: unknown param silently excluded (upstream semantics)
  assert_eq(structural_params(Some("map"), params).length(), 0)
}

///|
test "builder: HASH edge derives downstream keying + errors on empty ids" {
  let b = GraphIRBuilder::new()
  b.operator("m", "map", fn(_n) {  })
  b.stream("e", "s", "m", fn(s) {
    s.partitioning = Some({ ty: "HASH", key_expr: Some("row.id"), })
  })
  let ir = b.build()
  assert_eq(ir.operators[0].keying.unwrap().key_expr, "row.id")
  let b2 = GraphIRBuilder::new()
  b2.operator("", "map", fn(_n) {  })
  assert_eq(
    err_kind(fn() raise GraphIRError { ignore(b2.build()) }),
    "EInvalidState",
  )
}

///|
test "join faces: JoinType outer semantics + JoinMatch/JoinSideRecord" {
  assert_eq(Inner.is_outer(), false)
  assert_eq(Left.is_outer(), true)
  assert_eq(Right.is_outer(), true)
  assert_eq(Full.is_outer(), true)
  let pair : JoinMatch[Int32, String] = { left: Some(1), right: Some("a"), }
  assert_eq(pair.left.unwrap(), 1)
  let completion : JoinMatch[Int32, String] = { left: None, right: Some("b"), }
  assert_eq(completion.left is None, true)
  let rec : JoinSideRecord[String] = {
    left: true,
    equi_key: JStr("k1"),
    payload: "p",
    matched: false,
  }
  rec.matched = true
  assert_eq(rec.matched, true)
  assert_eq(parse_state_scope("KEYED"), Keyed)
  assert_eq(parse_state_scope("PARTICIPANT"), Participant)
  try {
    ignore(parse_state_scope("NOPE"))
    assert_eq(true, false)
  } catch {
    e =>
      match e {
        EInvalidState(_) => assert_eq(true, true)
        _ => assert_eq(true, false)
      }
  }
}
