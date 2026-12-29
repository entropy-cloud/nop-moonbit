/// nop-compat runner core — orm-model closure harness guard tests
/// (WI2, model-compat).
///
/// 全部内联 fixture、零宿主读取（runner 测试铁律）。守卫面（计划 Closed
/// Adjudication ①②③④⑥）：162 闭包、src/build=82/80、逐 path 配对背书
/// paired=build、一跳边 dict×278+extends×64/98、unresolved=0、srcCovered
/// 全覆盖、默认值面、模块分面求和闭包；篡改任一计数/配对缺口/未知 schema
/// 形/乱序模块全 typed Err 负例（无静默漏项、无 skip 降级）。

///|
fn oc_valid() -> OrmClosure {
  match orm_closure_record() {
    Ok(c) => c
    Err(_) => panic()
  }
}

///|
fn oc_ok(r : Result[Unit, String]) -> Unit {
  match r {
    Ok(_) => ()
    Err(_) => panic()
  }
}

///|
fn oc_parse_err(text : String) -> String {
  match parse_orm_closure(text) {
    Ok(_) => panic()
    Err(e) => e
  }
}

///|
fn oc_mutate(old : String, new : String) -> String {
  let text = model_orm_closure_text()
  let out = text.replace(old~, new~)
  if out == text {
    panic()
  }
  out
}

///|
test "orm-closure: embedded evidence parses and passes full reconciliation" {
  oc_ok(orm_closure_check())
}

///|
test "orm-closure: 162 corpus closure + adjudication spot counters pinned" {
  let c = oc_valid()
  assert_eq(c.schema, "nop-compat-orm-closure/1")
  assert_eq(c.expected_orm_count, 162)
  assert_eq(c.orm_total, 162)
  assert_eq(c.src_total, 82)
  assert_eq(c.build_total, 80)
  assert_eq(c.paired_endorsed, 80)
  assert_eq(c.delta_orm_items, 12)
  assert_eq(c.inventory_edges.dict, 278)
  assert_eq(c.inventory_edges.extends, 64)
  assert_eq(c.inventory_edges.items_with_edges, 98)
  assert_eq(c.closure.unresolved, 0)
  assert_eq(c.closure.src_covered, 82)
  assert_eq(c.pinned_commit, "5b0e96ca2489a6df411fd9bd87d782e1d67149e2")
}

///|
test "orm-closure: build-80 endorsement-by-pairing fully closed (adjudication ②)" {
  let c = oc_valid()
  // pairing is per-path evidence: every build copy endorsed, none skipped
  assert_eq(c.build_total, c.paired_endorsed)
  assert_eq(c.build_total + c.src_total, c.orm_total)
  // no semantic recompute face is claimed: the runner record only carries
  // the pairing count, never per-build semantic results
  assert_eq(c.closure.unresolved, 0)
}

///|
test "orm-closure: closure production faces partitioned (super/delta/template/lint/ext-dict)" {
  let c = oc_valid()
  assert_eq(c.closure.extends_super, 12)
  assert_eq(c.closure.overrides_applied, 12)
  assert_eq(c.closure.template_models, 1)
  assert_eq(c.closure.projection_refs, 1)
  assert_eq(c.closure.lint_fixtures, 4)
  assert_eq(c.closure.schema_from_chain, 5)
  // every dict edge is the ext:dict codegen face in this corpus
  assert_eq(c.closure.dict_ext_face, 269)
  assert_eq(c.closure.dict_dynamic + c.closure.dict_enum_class, 0)
  assert_eq(c.xdef_contracts_mounted, ["/nop/schema/orm/orm.xdef"])
}

///|
test "orm-closure: default-value face recorded (adjudication ④, no DB execution)" {
  let c = oc_valid()
  assert_eq(c.defaults.entities_total, 349)
  assert_eq(c.defaults.entities_with_default_props, 202)
  assert_eq(c.defaults.column_defaults, 0)
  assert_eq(c.defaults.default_props, [
    "createTimeProp", "createrProp", "deleteFlagProp", "deleteVersionProp", "shardProp",
    "tenantProp", "updateTimeProp", "updaterProp", "versionProp",
  ])
}

///|
test "orm-closure: module faces unique, ordered, sum-closed into defaults face" {
  let c = oc_valid()
  let mut prev = ""
  let mut sum = 0
  let mut props_sum = 0
  for m in c.modules {
    assert_eq(m.default_props_entities <= m.entities, true)
    if prev != "" {
      assert_eq(mi_string_lt(prev, m.module_name), true)
    }
    prev = m.module_name
    sum += m.entities
    props_sum += m.default_props_entities
  }
  assert_eq(sum, c.defaults.entities_total)
  assert_eq(props_sum, c.defaults.entities_with_default_props)
}

///|
test "orm-closure: corpus count drift is fail-closed (adjudication ⑥)" {
  let bad = oc_mutate("\"ormTotal\":162", "\"ormTotal\":161")
  let msg = oc_parse_err(bad)
  assert_true(msg.contains("ormTotal"))
}

///|
test "orm-closure: unpaired build copy is fail-closed (adjudication ②)" {
  let bad = oc_mutate("\"pairedEndorsed\":80", "\"pairedEndorsed\":79")
  let msg = oc_parse_err(bad)
  assert_true(msg.contains("pairedEndorsed"))
  assert_true(msg.contains("fail-closed"))
}

///|
test "orm-closure: silent omission (srcCovered deficit) is fail-closed" {
  let bad = oc_mutate("\"srcCovered\":82", "\"srcCovered\":81")
  let msg = oc_parse_err(bad)
  assert_true(msg.contains("srcCovered"))
}

///|
test "orm-closure: unresolved closure edge is fail-closed (no skip downgrade)" {
  let bad = oc_mutate("\"unresolved\":0", "\"unresolved\":1")
  let msg = oc_parse_err(bad)
  assert_true(msg.contains("unresolved"))
}

///|
test "orm-closure: one-hop edge recount drift is fail-closed (adjudication ③)" {
  let bad = oc_mutate("\"dict\":278", "\"dict\":277")
  let msg = oc_parse_err(bad)
  assert_true(msg.contains("inventoryEdges"))
}

///|
test "orm-closure: empty mounted xdef contract face is fail-closed (xdef-validate)" {
  let bad = oc_mutate(
    "\"xdefContractsMounted\":[\"/nop/schema/orm/orm.xdef\"]", "\"xdefContractsMounted\":[]",
  )
  let msg = oc_parse_err(bad)
  assert_true(msg.contains("xdefContractsMounted"))
}

///|
test "orm-closure: module face disorder and over-count are typed Err" {
  let bad = oc_mutate("\"moduleName\":\"nop-ai\"", "\"moduleName\":\"nop-zz\"")
  let msg = oc_parse_err(bad)
  assert_true(msg.contains("lexicographically"))
  let bad2 = oc_mutate(
    "\"entities\":30,\"defaultPropsEntities\":26", "\"entities\":20,\"defaultPropsEntities\":26",
  )
  let msg2 = oc_parse_err(bad2)
  assert_true(msg2.contains("defaultPropsEntities"))
}

///|
test "orm-closure: wrong schema constant is fail-closed" {
  let bad = oc_mutate("nop-compat-orm-closure/1", "nop-compat-orm-closure/2")
  let msg = oc_parse_err(bad)
  assert_true(msg.contains("schema"))
}
