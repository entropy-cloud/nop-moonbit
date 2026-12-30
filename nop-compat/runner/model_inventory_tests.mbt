/// nop-compat runner core — model-inventory family harness guard tests
/// (WI1, model-compat).
///
/// 全部内联 fixture、零宿主读取（runner 测试铁律）。守卫面（计划 Closed
/// Adjudication ②③⑤）：49 family 行闭包、逐族 total=src+build、全局
/// 11008/5511/5497 求和闭包、处置类封闭词汇与归属非空、out-of-scope 唯一
/// 现值（WI14 重钉 pin 8d1d72abfe：10925/5515/5410）求和闭包、处置类封闭
/// 词汇与归属非空、out-of-scope 唯一
/// carrier（恰 amis-page）、orm 语料地板 162、未知 family fail-closed
/// （typed Err 负例）、排序/重复/schema 负例。

///|
fn mi_record() -> ModelInventory {
  match model_inventory_record() {
    Ok(inv) => inv
    Err(_) => panic()
  }
}

///|
fn mi_ok(r : Result[Unit, String]) -> Unit {
  match r {
    Ok(_) => ()
    Err(_) => panic()
  }
}

///|
test "model-inventory: embedded table parses and passes full reconciliation" {
  mi_ok(model_inventory_check())
}

///|
test "model-inventory: exactly 49 unique families, lexicographic, sums closed" {
  let inv = mi_record()
  assert_eq(inv.rows.length(), 49)
  assert_eq(inv.declared_families, 49)
  assert_eq(inv.declared_items, 10925)
  assert_eq(inv.declared_src, 5515)
  assert_eq(inv.declared_build, 5410)
  assert_eq(inv.declared_orm, 162)
  let mut sum_total = 0
  let mut sum_src = 0
  let mut sum_build = 0
  let mut prev = ""
  let mut uniq = 0
  for r in inv.rows {
    if mi_string_lt(prev, r.family) {
      uniq += 1
    }
    prev = r.family
    assert_eq(r.total, r.src + r.build)
    sum_total += r.total
    sum_src += r.src
    sum_build += r.build
  }
  assert_eq(uniq, 49)
  assert_eq(sum_total, 10925)
  assert_eq(sum_src, 5515)
  assert_eq(sum_build, 5410)
}

///|
test "model-inventory: adjudication spot rows pinned (amis-page / orm / xdoc / mapper)" {
  let amis = match classify_family("amis-page") {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(amis.total, 1054)
  assert_eq(amis.src, 527)
  assert_eq(amis.build, 527)
  assert_eq(amis.classes, ["out-of-scope-carrier"])
  assert_eq(amis.carrier, "out-of-scope:amis-page")
  let orm = match classify_family("orm") {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(orm.total, 162)
  assert_eq(orm.src, 82)
  assert_eq(orm.build, 80)
  assert_eq(orm.classes, ["full-load", "generate"])
  let xdoc = match classify_family("xdoc") {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(xdoc.total, 2)
  assert_eq(xdoc.src, 2)
  assert_eq(xdoc.build, 0)
  let mapper = match classify_family("mapper") {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(mapper.total, 6)
  assert_eq(mapper.src, 3)
  assert_eq(mapper.build, 3)
}

///|
test "model-inventory: every family has an owner; only amis-page is out-of-scope" {
  let inv = mi_record()
  let mut out_of_scope = 0
  for r in inv.rows {
    assert_true(r.owner != "")
    if r.classes.contains("out-of-scope-carrier") {
      out_of_scope += 1
      assert_eq(r.family, "amis-page")
    }
  }
  assert_eq(out_of_scope, 1)
}

///|
test "model-inventory: eval/generate class combos match adjudication ownership" {
  // full-load+generate: exactly orm / api / xbiz（③）。
  // full-load+eval: exactly rule / stream / task / xjs / xrun / xwf。
  let inv = mi_record()
  let gen_rows : Array[String] = []
  let eval_rows : Array[String] = []
  for r in inv.rows {
    if r.classes.contains("generate") {
      gen_rows.push(r.family)
    }
    if r.classes.contains("eval") {
      eval_rows.push(r.family)
    }
  }
  assert_eq(gen_rows, ["api", "orm", "xbiz"])
  assert_eq(eval_rows, ["rule", "stream", "task", "xjs", "xrun", "xwf"])
}

///|
test "model-inventory: unknown family is fail-closed (typed Err, no silent omission)" {
  match classify_family("totally-unknown-family") {
    Ok(_) => panic()
    Err(e) =>
      assert_true(e.contains("unknown family") && e.contains("fail-closed"))
  }
  match classify_family("") {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("unknown family"))
  }
  // near-collision: family keys are case-sensitive exact matches
  match classify_family("Orm") {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("unknown family"))
  }
}

///|
test "model-inventory: tampered declared sums reject (closure enforced)" {
  let bad = model_inventory_text().replace(
    old="\"items\":10925",
    new="\"items\":10924",
  )
  match parse_model_inventory(bad) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("rows sum to"))
  }
  let bad_src = model_inventory_text().replace(
    old="\"src\":5515",
    new="\"src\":5514",
  )
  match parse_model_inventory(bad_src) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("src items"))
  }
  let bad_build = model_inventory_text().replace(
    old="\"build\":5410",
    new="\"build\":5409",
  )
  match parse_model_inventory(bad_build) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("build items"))
  }
}

///|
test "model-inventory: tampered per-family split rejects (total = src + build)" {
  let bad = model_inventory_text().replace(
    old="\"total\":162",
    new="\"total\":161",
  )
  match parse_model_inventory(bad) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("must equal src"))
  }
}

///|
test "model-inventory: out-of-scope class mixing and stray carrier reject" {
  let mixed = model_inventory_text().replace(
    old="\"classes\":[\"out-of-scope-carrier\"]",
    new="\"classes\":[\"out-of-scope-carrier\",\"full-load\"]",
  )
  match parse_model_inventory(mixed) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("only class"))
  }
  // a carrier on a non-out-of-scope row: flip amis-page's class away from
  // out-of-scope-carrier while keeping its carrier id
  let stray = model_inventory_text().replace(
    old="\"classes\":[\"out-of-scope-carrier\"]",
    new="\"classes\":[\"full-load\"]",
  )
  match parse_model_inventory(stray) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("carrier id is only allowed"))
  }
}

///|
test "model-inventory: unknown class value and wrong schema reject" {
  let badclass = model_inventory_text().replace(
    old="\"classes\":[\"full-load\",\"generate\"]",
    new="\"classes\":[\"full-load\",\"transmogrify\"]",
  )
  match parse_model_inventory(badclass) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("outside the frozen vocabulary"))
  }
  let badschema = model_inventory_text().replace(
    old="nop-compat-model-inventory/1",
    new="nop-compat-model-inventory/2",
  )
  match parse_model_inventory(badschema) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("nop-compat-model-inventory/1"))
  }
  // duplicate class value inside one row
  let dupclass = model_inventory_text().replace(
    old="\"classes\":[\"full-load\",\"generate\"]",
    new="\"classes\":[\"full-load\",\"full-load\"]",
  )
  match parse_model_inventory(dupclass) {
    Ok(_) => panic()
    Err(e) => assert_true(e.contains("duplicate class"))
  }
}

///|
test "model-inventory: class vocabulary is the frozen closed set" {
  assert_eq(model_class_vocabulary(), [
    "full-load", "eval", "generate", "out-of-scope-carrier",
  ])
}
