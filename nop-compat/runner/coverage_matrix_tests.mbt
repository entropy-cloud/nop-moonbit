/// nop-compat runner — WI3 parity coverage matrix guard tests.
///
/// 形态对齐 dialect_matrix_tests.mbt 先例：全部内联 fixture、零宿主读取
/// （runner 测试铁律）。真实面经嵌入 registry（embed doctrine）跑三方对账；
/// 负例经 `coverage_reconcile_with` 注入变异 fixture 钉定拒绝行为。
/// 数值全部为执行者冷启动实测钉定（2026-12-29，镜像 v1.0.0 /
/// digest `bbd87ae8…3f999` / pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。

///|
fn coverage_capability_rows_fixture() -> Array[CoverageCapability] {
  coverage_capability_rows()
}

///|
/// 守卫 1：真实三方对账（嵌入 registry 220 case ↔ 14 driver 契约 ↔ 能力表）。
/// 面分布 cli 177 / dsl 12 / http 9 / graphql 8 / storage 5 / rpc 5 / config 4；
/// declared-supported 恰 11 个键；零 case 缺口恰 3 条（carrier=parity-wi4）。
test "coverage matrix: real three-way reconciliation over the embedded registry" {
  let matrix = match coverage_reconcile() {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  assert_eq(matrix.case_count, 220)
  assert_eq(matrix.rows.length(), 14)
  assert_eq(matrix.gaps.length(), 3)
  assert_eq(matrix.declared_supported_count, 11)
  // 逐键计数（join key `<surface>:<feature>`）。
  let expected : Map[String, Int32] = Map([])
  for kv in coverage_expected_counts() {
    let (k, n) = kv
    expected.set(k, n)
  }
  for row in matrix.rows {
    match expected.get(row.key) {
      Some(n) => assert_eq(row.active_cases, n)
      None => fail("matrix row '\{row.key}' missing from pinned counts")
    }
  }
  // 面分布合计：220 = 173+4+4+5+5+2+2+3+8+9+5+5（dsl 12 = 5+2+2+3）。
  let mut total = 0
  for row in matrix.rows {
    total += row.active_cases
  }
  assert_eq(total, 220)
}

///|
/// 守卫 2：零 case 缺口登记恰为 `dsl:api-model`/`dsl:orm`/`dsl:xlang`，
/// 唯一 carrier=parity WI4；orm 今日仅 inventory 背书并入 dsl:orm 行、
/// 不重复登记（orm 行 capability=orm、gap_carrier 唯一）。
test "coverage matrix: gap registration is exactly the three zero-case contracts" {
  let matrix = match coverage_reconcile() {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  assert_eq(matrix.gaps.length(), 3)
  let mut keys = ""
  for g in matrix.gaps {
    keys = keys + g.key + ","
    assert_eq(g.gap_carrier, Some("parity-wi4"))
    assert_eq(g.active_cases, 0)
    assert_eq(g.declared_supported, false)
  }
  assert_eq(keys, "dsl:xlang,dsl:orm,dsl:api-model,")
  // orm capability owns dsl:orm once; no second orm gap row exists.
  let mut orm_rows = 0
  for row in matrix.rows {
    if row.key == "dsl:orm" {
      orm_rows += 1
      assert_eq(row.capability, "orm")
    }
  }
  assert_eq(orm_rows, 1)
}

///|
/// 守卫 3：api 能力 WI1 blocked → `dsl:api-model` 不入 declared-supported
/// 集合（capability_delivered=false 即便有 case 也不 declared-supported）。
test "coverage matrix: blocked api capability is excluded from declared-supported" {
  let cap = coverage_capability_rows_fixture()
  let mut api = None
  for c in cap {
    if c.name == "api" {
      api = Some(c)
    }
  }
  let api = match api {
    Some(c) => c
    None => fail("api capability row missing")
  }
  assert_eq(api.delivered, false)
  // 即便注入一个 api 键的 active case，也不得 declared-supported。
  let drivers = ["dsl:api-model", "dsl:xdef"]
  let carriers = [("dsl:api-model", "parity-wi4")]
  let caps = [
    CoverageCapability::{
      name: "api",
      delivered: false,
      keys: ["dsl:api-model"],
    },
    CoverageCapability::{ name: "dsl", delivered: true, keys: ["dsl:xdef"], },
  ]
  let matrix = match
    coverage_reconcile_with(
      drivers,
      carriers,
      caps,
      [("dsl:api-model", 1), ("dsl:xdef", 1)],
      ["dsl:api-model#a1", "dsl:xdef#s1"],
    ) {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  for row in matrix.rows {
    if row.key == "dsl:api-model" {
      assert_eq(row.capability_delivered, false)
      assert_eq(row.declared_supported, false)
    } else {
      assert_eq(row.declared_supported, true)
    }
  }
  assert_eq(matrix.declared_supported_count, 1)
}

///|
/// 守卫 4：孤儿 case（无 driver 契约的键）拒绝；零 case 契约缺 carrier 拒绝；
/// 重复 driver 契约拒绝；计数漂移拒绝。
test "coverage matrix: negative reconciliations are typed Errs" {
  // 孤儿 case。
  match
    coverage_reconcile_with(
      ["dsl:xdef"],
      [],
      coverage_capability_rows_fixture(),
      [("dsl:xdef", 1)],
      ["dsl:xdef#s1", "http:REST#ghost"],
    ) {
    Err(e) =>
      assert_eq(
        e.contains("no declared driver contract for key 'http:REST'"),
        true,
      )
    Ok(_) => fail("orphan case must be rejected")
  }
  // 零 case 契约缺 carrier。
  match
    coverage_reconcile_with(
      ["dsl:xdef", "dsl:xlang"],
      [],
      coverage_capability_rows_fixture(),
      [("dsl:xdef", 1), ("dsl:xlang", 0)],
      ["dsl:xdef#s1"],
    ) {
    Err(e) =>
      assert_eq(
        e.contains("zero active cases and no registered gap carrier"),
        true,
      )
    Ok(_) => fail("unregistered zero-case contract must be rejected")
  }
  // 重复 driver 契约。
  match
    coverage_reconcile_with(
      ["dsl:xdef", "dsl:xdef"],
      [],
      coverage_capability_rows_fixture(),
      [],
      [],
    ) {
    Err(e) =>
      assert_eq(e.contains("duplicate driver contract key 'dsl:xdef'"), true)
    Ok(_) => fail("duplicate driver contract must be rejected")
  }
  // 计数漂移。
  match
    coverage_reconcile_with(
      ["dsl:xdef"],
      [],
      coverage_capability_rows_fixture(),
      [("dsl:xdef", 2)],
      ["dsl:xdef#s1"],
    ) {
    Err(e) => assert_eq(e.contains("pinned expectation is 2"), true)
    Ok(_) => fail("count drift must be rejected")
  }
}

///|
/// 守卫 5：/px/ 面 carrier=WI5/nop-api-compat WI9，属 deferred 面——
/// 不入 join key、不计 declared-supported、绝不视为通过。
test "coverage matrix: px face is a deferred carrier, never a pass" {
  assert_eq(coverage_px_face_carrier(), "parity-wi5/nop-api-compat-wi9")
  let matrix = match coverage_reconcile() {
    Ok(m) => m
    Err(e) => fail("\{e}")
  }
  for row in matrix.rows {
    if row.key.contains("/px/") {
      fail("/px/ must not join the three-way matrix as a key")
    }
  }
  assert_eq(matrix.declared_supported_count, 11)
}

///|
/// 守卫 6：codeChecks 全清单（220 case 去重 = 空集）与同名双侧核对
/// ——今日零 miss（双侧皆空、vacuous complete）；非空双侧正/负例钉定。
test "codechecks: real face is empty-complete and both-sides misses carry gaps" {
  let declared = codechecks_declared_ids()
  let implemented = codechecks_implemented_ids()
  assert_eq(declared.length(), 0)
  assert_eq(implemented.length(), 0)
  match codechecks_reconcile(declared, implemented) {
    Ok(misses) => assert_eq(misses.length(), 0)
    Err(e) => fail("\{e}")
  }
  // 非空双侧一致 → 零 miss。
  match codechecks_reconcile(["chk-a", "chk-b"], ["chk-b", "chk-a"]) {
    Ok(misses) => assert_eq(misses.length(), 0)
    Err(e) => fail("\{e}")
  }
  // declared 未实现 → miss（方向 declared-unimplemented，登记 carrier）。
  match codechecks_reconcile(["chk-a", "chk-miss"], ["chk-a"]) {
    Ok(misses) => {
      assert_eq(misses.length(), 1)
      let (name, direction) = misses[0]
      assert_eq(name, "chk-miss")
      assert_eq(direction, "declared-unimplemented")
    }
    Err(e) => fail("\{e}")
  }
  // 实现未 declared → miss（方向 implemented-undeclared）。
  match codechecks_reconcile([], ["chk-orphan"]) {
    Ok(misses) => {
      assert_eq(misses.length(), 1)
      let (name, direction) = misses[0]
      assert_eq(name, "chk-orphan")
      assert_eq(direction, "implemented-undeclared")
    }
    Err(e) => fail("\{e}")
  }
  // 重复 id 拒绝。
  match codechecks_reconcile(["chk-a", "chk-a"], []) {
    Err(e) => assert_eq(e.contains("duplicate declared id 'chk-a'"), true)
    Ok(_) => fail("duplicate declared id must be rejected")
  }
}

///|
/// 守卫 7：基线锁定——镜像自身声明面（嵌入 registry digest + dialect 矩阵
/// pinnedCommit）等于记录 pin 常量；篡改声明 typed Err。
test "baseline lock: mirror-declared pin/digest equal the recorded constants" {
  match baseline_lock_check_embedded() {
    Ok(_) => ()
    Err(e) => fail("\{e}")
  }
  let lock = baseline_lock_record()
  assert_eq(lock.pinned_commit, "5b0e96ca2489a6df411fd9bd87d782e1d67149e2")
  assert_eq(
    lock.suite_digest,
    "bbd87ae8b111e5fc68de34d1dc7ef9eabc623e5d213f003d21172211e373f999",
  )
  match baseline_lock_verify(lock.pinned_commit, lock.suite_digest) {
    Ok(_) => ()
    Err(e) => fail("\{e}")
  }
  match
    baseline_lock_verify(
      "4d7034d038ee6128c73d8f8fe5bb6219f391b57a",
      lock.suite_digest,
    ) {
    Err(e) => assert_eq(e.contains("declared pin"), true)
    Ok(_) => fail("drifted pin must be rejected")
  }
  match
    baseline_lock_verify(
      lock.pinned_commit,
      "9f89b47200000000000000000000000000000000000000000000000000000000",
    ) {
    Err(e) => assert_eq(e.contains("declared suite digest"), true)
    Ok(_) => fail("drifted digest must be rejected")
  }
}
