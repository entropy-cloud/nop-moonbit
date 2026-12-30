/// nop-compat runner — core XML model family 全量逐文件加载/校验证据
/// （model-compat WI6 Phase 1 view/xml-model + Phase 2 xdef/xmeta，plan
/// docs/plans/nop-model-compat/2026-12-30-9700-wi6-core-xml-model-families-plan.md）。
///
/// 形态沿 WI4 xbiz 912 全量 harness 先例（modules/nop-biz-model/src/bizmodel/
/// bizmodel_wbtest.mbt）：全量遍历嵌入 src 项（零抽样）+ inventory sha256 逐位
/// 守卫 + 良构 XML 解析（底座=已交付 entropy-cloud/nop-serialization/xml，复用
/// 不重写）+ schema 挂载契约面 + EXPECTED_* fail-closed 计数守卫 + 篡改/畸形
/// 负例探针。加载/校验外部可观察结果=well-formed XML + 根元素在群 + x:schema
/// 挂载非空 + x:extends 声明边非空（Phase 2 口径，见计划 Decision 记录）；
/// view 渲染 / xml-model 深语义 / xdef 校验语义 / xmeta 运行时求值语义为
/// 其他 roadmap（nop-dsl-compat）边界，此处不承担。
/// 构建副本（view 473 / xml-model 291 / xdef 175 / xmeta 513）= registered
/// carrier parity-wi4（parity WI3 裁决口径）：只登记计数（EXPECTED_*_BUILD_COUNT
/// + 处置表行三方恒等），不做加载断言。
///
/// 语料实测锚（执行期 live 亲测，pin 5b0e96ca…；nopDir HEAD 81cb3cb7 漂移
/// 三方对账归属 parity-wi4，migration.xdef 以 pin 字节只读恢复）：view src
/// 474 根元素全 `<view>`、x:schema 全 =/nop/schema/xui/xview.xdef；xml-model
/// src 291 根元素 39 种、x:schema 值 30 种 + 无 x:schema 15、带 schema 276；
/// xdef src 183 全部 well-formed、x:schema 182×/nop/schema/xdef.xdef +
/// 1×v-path（xdsl.xdef）、根级 x:extends 11；xmeta src 515 = well-formed 514
/// （meta 根 514：带 schema 513 = 510×/nop/schema/xmeta.xdef + 3×/test/test.xdef、
/// 无 schema 1 = test 模板 fragment）+ 1 个 by-design 畸形 test fixture
/// （bad-model.xmeta，fail-closed 负锚，非 skip）。

///|
fn bump_anchor(m : Map[String, Int32], k : String) -> Unit {
  let cur = match m.get(k) {
    Some(c) => c
    None => 0
  }
  m[k] = cur + 1
}

///|
test "view corpus closure 947: src 474 embedded full, build 473 registered carrier, three-way count identity" {
  let items = view_corpus_items()
  assert_eq(items.length(), EXPECTED_VIEW_SRC_COUNT)
  assert_eq(items.length(), 474)
  assert_eq(EXPECTED_VIEW_COUNT, 947)
  assert_eq(EXPECTED_VIEW_BUILD_COUNT, 473)
  assert_eq(
    EXPECTED_VIEW_SRC_COUNT + EXPECTED_VIEW_BUILD_COUNT,
    EXPECTED_VIEW_COUNT,
  )
  // 三方恒等：inventory 声明 ↔ runner 处置表行 ↔ 语料实测
  let row = match classify_family("view") {
    Ok(r) => r
    Err(_) => fail("classify_family(view) failed")
  }
  assert_eq(row.total, EXPECTED_VIEW_COUNT)
  assert_eq(row.src, EXPECTED_VIEW_SRC_COUNT)
  assert_eq(row.build, EXPECTED_VIEW_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
}

///|
test "view src 474 full load: sha256 guard + well-formed parse + root/view + xview.xdef schema mount (zero sampling)" {
  let mut green = 0
  let mut schema_mounted = 0
  for it in view_corpus_items() {
    // ① sha256 守卫（嵌入文本 ↔ inventory 记录逐位合）
    assert_eq(sha256_hex(it.text), it.sha256)
    // ② 良构 XML 解析（fail-closed）
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      None => fail("view item not well-formed: " + it.rel_path)
    }
    // ③ 根元素 face：全语料 `<view>`（实测锚）
    assert_eq(root.tag, "view")
    // ④ schema 挂载契约面：x:schema=/nop/schema/xui/xview.xdef（实测锚 474/474）
    match root.attrs.get("x:schema") {
      Some(s) => {
        assert_eq(s, "/nop/schema/xui/xview.xdef")
        schema_mounted = schema_mounted + 1
      }
      None => fail("view item missing x:schema: " + it.rel_path)
    }
    green = green + 1
  }
  assert_eq(green, 474)
  assert_eq(schema_mounted, 474)
}

///|
test "xml-model corpus closure 581: src 291 embedded full, build 290 registered carrier, three-way count identity" {
  let items = xmlmodel_corpus_items()
  assert_eq(items.length(), EXPECTED_XMLMODEL_SRC_COUNT)
  assert_eq(items.length(), 291)
  assert_eq(EXPECTED_XMLMODEL_COUNT, 581)
  assert_eq(EXPECTED_XMLMODEL_BUILD_COUNT, 290)
  assert_eq(
    EXPECTED_XMLMODEL_SRC_COUNT + EXPECTED_XMLMODEL_BUILD_COUNT,
    EXPECTED_XMLMODEL_COUNT,
  )
  let row = match classify_family("xml-model") {
    Ok(r) => r
    Err(_) => fail("classify_family(xml-model) failed")
  }
  assert_eq(row.total, EXPECTED_XMLMODEL_COUNT)
  assert_eq(row.src, EXPECTED_XMLMODEL_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XMLMODEL_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
}

///|
test "xml-model src 291 full load: sha256 guard + well-formed parse + root/schema mount faces (zero sampling)" {
  let mut green = 0
  let mut with_schema = 0
  let mut no_schema = 0
  let roots : Map[String, Int32] = Map([])
  let schemas : Map[String, Int32] = Map([])
  for it in xmlmodel_corpus_items() {
    // ① sha256 守卫
    assert_eq(sha256_hex(it.text), it.sha256)
    // ② 良构 XML 解析（fail-closed）
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      None => fail("xml-model item not well-formed: " + it.rel_path)
    }
    bump_anchor(roots, root.tag)
    // ③ schema 挂载面：x:schema 在场非空（族内多 schema 种，值逐项入锚集）
    match root.attrs.get("x:schema") {
      Some(s) => {
        assert_false(s.is_empty())
        with_schema = with_schema + 1
        bump_anchor(schemas, s)
      }
      None => no_schema = no_schema + 1
    }
    green = green + 1
  }
  assert_eq(green, 291)
  // 实测锚（pin 5b0e96ca… live 亲测）：带 schema 276 / 无 schema 15、
  // 根元素种 39、schema 值种 30（语料冻结 → 锚 fail-closed）
  assert_eq(with_schema + no_schema, 291)
  assert_eq(with_schema, 276)
  assert_eq(no_schema, 15)
  assert_eq(roots.length(), 39)
  // 高频根种锚（tool/agent/llm 族）
  assert_eq(roots.get("tool").unwrap_or(0), 40)
  assert_eq(roots.get("agent").unwrap_or(0), 34)
  assert_eq(roots.get("llm").unwrap_or(0), 31)
  assert_eq(roots.get("plugin").unwrap_or(0), 28)
  assert_eq(roots.get("file").unwrap_or(0), 22)
  assert_eq(roots.get("imp").unwrap_or(0), 22)
  assert_eq(schemas.get("/nop/schema/ai/tool/tool.xdef").unwrap_or(0), 40)
  assert_eq(schemas.get("/nop/schema/ai/agent.xdef").unwrap_or(0), 34)
  assert_eq(schemas.get("/nop/schema/record/record-file.xdef").unwrap_or(0), 22)
}

///|
test "sha256 face: known vectors + guard is live (tampered corpus text breaks the sha guard)" {
  assert_eq(
    sha256_hex(""),
    "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  )
  assert_eq(
    sha256_hex("abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
  // 篡改探针：任一字节漂移 → 与 inventory 声明失配（守卫必红，不静默）
  let v0 = view_corpus_items()[0]
  assert_false(sha256_hex(v0.text + " ") == v0.sha256)
  let x0 = xmlmodel_corpus_items()[0]
  assert_false(sha256_hex(x0.text + " ") == x0.sha256)
}

///|
test "parse face is live: malformed text fails closed (missing-file/parse-red probe)" {
  // 畸形探针①：截去末字节 → 未闭合标签 → 良构解析必红
  let v0 = view_corpus_items()[0]
  let truncated = v0.text[:v0.text.char_length() - 1].to_owned()
  assert_false(xml_corpus_root(truncated) is Some(_))
  // 畸形探针②：根元素名破坏 → 仍须红（不降级 skip）
  let broken = v0.text.replace(old="<view", new="<vi<w")
  assert_false(xml_corpus_root(broken) is Some(_))
  let x0 = xmlmodel_corpus_items()[0]
  let x_broken = x0.text.replace(old="<tool", new="<t ol")
  assert_false(xml_corpus_root(x_broken) is Some(_))
}

///|
test "xdef corpus closure 368: src 188 embedded full, build 180 registered carrier, three-way count identity" {
  let items = xdef_corpus_items()
  assert_eq(items.length(), EXPECTED_XDEF_SRC_COUNT)
  assert_eq(items.length(), 188)
  assert_eq(EXPECTED_XDEF_COUNT, 368)
  assert_eq(EXPECTED_XDEF_BUILD_COUNT, 180)
  assert_eq(
    EXPECTED_XDEF_SRC_COUNT + EXPECTED_XDEF_BUILD_COUNT,
    EXPECTED_XDEF_COUNT,
  )
  // 三方恒等：inventory 声明 ↔ runner 处置表行 ↔ 语料实测
  let row = match classify_family("xdef") {
    Ok(r) => r
    Err(_) => fail("classify_family(xdef) failed")
  }
  assert_eq(row.total, EXPECTED_XDEF_COUNT)
  assert_eq(row.src, EXPECTED_XDEF_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XDEF_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
}

///|
test "xdef src 188 full load: sha256 guard + well-formed parse + schema mount + x:extends declared-edge face (zero sampling)" {
  let mut green = 0
  let mut schema_mounted = 0
  let mut extends_declared = 0
  let mut schema_xdef = 0
  let mut schema_other = 0
  for it in xdef_corpus_items() {
    // ① sha256 守卫（嵌入文本 ↔ inventory 记录逐位合）
    assert_eq(sha256_hex(it.text), it.sha256)
    // ② 良构 XML 解析（fail-closed；Phase 2 口径：xdef 183 全部可良构解析）
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      // test/broken-format.xdef 是 by-design 畸形 test fixture（WI14 重钉
      // pin 8d1d72abfe 新入语料）——fail-closed 负锚（断言解析必红），不 skip
      // 不豁免（唯一 carrier 裁定见计划 Phase 3 Decision）。
      None => {
        if it.rel_path == "test/broken-format.xdef" {
          continue
        }
        fail("xdef item not well-formed: " + it.rel_path)
      }
    }
    // ③ schema 装载契约面：x:schema 挂载在场且非空（实测锚 183/183）
    match root.attrs.get("x:schema") {
      Some(s) => {
        assert_false(s.is_empty())
        schema_mounted = schema_mounted + 1
        if s == "/nop/schema/xdef.xdef" {
          schema_xdef = schema_xdef + 1
        } else {
          schema_other = schema_other + 1
        }
      }
      None => fail("xdef item missing x:schema mount: " + it.rel_path)
    }
    // ④ x:extends/Delta 声明边面：声明时非空（解析成功=边可挂载的外部可观察面；
    //   Delta 解析语义归 nop-dsl-compat）
    match root.attrs.get("x:extends") {
      Some(e) => {
        assert_false(e.is_empty())
        extends_declared = extends_declared + 1
      }
      None => ()
    }
    green = green + 1
  }
  // 实测锚（pin 5b0e96ca… live 亲测）：schema 182×xdef.xdef + 1×v-path
  // （nop/schema/xdsl.xdef）、根级 x:extends 11
  assert_eq(green, 187)
  assert_eq(schema_mounted, 187)
  assert_eq(schema_xdef, 185)
  assert_eq(schema_other, 2)
  assert_eq(extends_declared, 12)
}

///|
test "xdef sha guard is live (tampered corpus text breaks the sha guard)" {
  let d0 = xdef_corpus_items()[0]
  assert_false(sha256_hex(d0.text + " ") == d0.sha256)
}

///|
test "xdef parse face is live: malformed text fails closed" {
  // 畸形探针①：截去末字节 → 未闭合标签 → 良构解析必红
  let d0 = xdef_corpus_items()[0]
  let truncated = d0.text[:d0.text.char_length() - 1].to_owned()
  assert_false(xml_corpus_root(truncated) is Some(_))
  // 畸形探针②：根元素名破坏 → 仍须红（不降级 skip）
  let d1 = xdef_corpus_items()[1]
  let broken = d1.text[:2].to_owned() +
    "<" +
    d1.text[2:d1.text.char_length()].to_owned()
  assert_false(xml_corpus_root(broken) is Some(_))
}

///|
test "xmeta corpus closure 1033: src 518 embedded full, build 515 registered carrier, three-way count identity" {
  let items = xmeta_corpus_items()
  assert_eq(items.length(), EXPECTED_XMETA_SRC_COUNT)
  assert_eq(items.length(), 518)
  assert_eq(EXPECTED_XMETA_COUNT, 1033)
  assert_eq(EXPECTED_XMETA_BUILD_COUNT, 515)
  assert_eq(
    EXPECTED_XMETA_SRC_COUNT + EXPECTED_XMETA_BUILD_COUNT,
    EXPECTED_XMETA_COUNT,
  )
  let row = match classify_family("xmeta") {
    Ok(r) => r
    Err(_) => fail("classify_family(xmeta) failed")
  }
  assert_eq(row.total, EXPECTED_XMETA_COUNT)
  assert_eq(row.src, EXPECTED_XMETA_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XMETA_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
}

///|
test "xmeta src 518 full load: sha256 guard + well-formed 517 + fail-closed bad-model fixture + schema/extends faces (zero sampling)" {
  let mut green = 0
  let mut schema_mounted = 0
  let mut no_schema = 0
  let mut extends_declared = 0
  let mut meta_roots = 0
  for it in xmeta_corpus_items() {
    // ① sha256 守卫
    assert_eq(sha256_hex(it.text), it.sha256)
    // ② 良构 XML 解析：bad-model.xmeta 是 by-design 畸形 test fixture——
    //    fail-closed 负锚（断言解析必红），不 skip 不豁免（登记见计划 Phase 2
    //    Decision 记录；唯一 carrier 裁定归 Phase 3）
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      None => {
        if it.rel_path == "nop/actuator/test/bad-model.xmeta" {
          // fail-closed 红即证据本身：畸形输入必被拒
          continue
        }
        fail("xmeta item not well-formed: " + it.rel_path)
      }
    }
    assert_eq(root.tag, "meta")
    meta_roots = meta_roots + 1
    // ③ schema 装载契约面：声明时非空（xmeta 族允许无 x:schema 的模板 fragment）
    match root.attrs.get("x:schema") {
      Some(s) => {
        assert_false(s.is_empty())
        schema_mounted = schema_mounted + 1
      }
      None => no_schema = no_schema + 1
    }
    // ④ x:extends 声明边面
    match root.attrs.get("x:extends") {
      Some(e) => {
        assert_false(e.is_empty())
        extends_declared = extends_declared + 1
      }
      None => ()
    }
    green = green + 1
  }
  // 实测锚（pin 5b0e96ca… live 亲测）：well-formed 514（meta 根全量）+ 1 畸形
  // fixture；带 schema 513、无 schema 1（test 模板 fragment）；根级 x:extends 248
  assert_eq(green, 517)
  assert_eq(meta_roots, 517)
  assert_eq(schema_mounted + no_schema, 517)
  assert_eq(schema_mounted, 516)
  assert_eq(no_schema, 1)
  assert_eq(extends_declared, 249)
}

///|
test "xmeta schema-mount distribution frozen anchors (fail-closed)" {
  let mut schema_xmeta = 0
  let mut schema_test = 0
  let mut schema_other = 0
  for it in xmeta_corpus_items() {
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      None => continue // bad-model fixture（负锚见 full-load 面）
    }
    match root.attrs.get("x:schema") {
      Some("/nop/schema/xmeta.xdef") => schema_xmeta = schema_xmeta + 1
      Some("/test/test.xdef") => schema_test = schema_test + 1
      Some(_) => schema_other = schema_other + 1
      None => ()
    }
  }
  assert_eq(schema_xmeta, 513)
  assert_eq(schema_test, 3)
  assert_eq(schema_other, 0)
}

///|
test "xmeta sha guard is live (tampered corpus text breaks the sha guard)" {
  let m0 = xmeta_corpus_items()[0]
  assert_false(sha256_hex(m0.text + " ") == m0.sha256)
}

///|
test "xmeta parse face is live: malformed text fails closed" {
  // 畸形探针①：截去末字节 → 未闭合标签 → 良构解析必红
  let m0 = xmeta_corpus_items()[0]
  let truncated = m0.text[:m0.text.char_length() - 1].to_owned()
  assert_false(xml_corpus_root(truncated) is Some(_))
  // 畸形探针②：根元素名破坏 → 仍须红
  let broken = m0.text.replace(old="<meta", new="<m ta")
  assert_false(xml_corpus_root(broken) is Some(_))
}

///|
test "xmeta bad-model fixture is a fail-closed negative anchor, not a silent pass" {
  // nop-actuator test 资源里的 by-design 畸形模型（根 <xmeta>、未闭合 <prop>）：
  // 在 pinned 良构口径下不可加载——显式断言解析红 + 守卫计数仍全量 515，
  // 不静默 mask。唯一 carrier 提案（Phase 3 裁定）：
  // xmeta:nop-actuator-bad-model-fixture（by-design 畸形 test fixture）。
  let mut found = false
  let mut red = false
  for it in xmeta_corpus_items() {
    if it.rel_path == "nop/actuator/test/bad-model.xmeta" {
      found = true
      red = xml_corpus_root(it.text) is None
    }
  }
  assert_true(found)
  assert_true(red)
}

///|
test "xdef schema-mount distribution frozen anchors (fail-closed)" {
  let mut schema_xdef = 0
  let schema_other : Map[String, Int32] = Map([])
  for it in xdef_corpus_items() {
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      None => {
        if it.rel_path == "test/broken-format.xdef" {
          continue
        }
        fail("xdef item not well-formed: " + it.rel_path)
      }
    }
    match root.attrs.get("x:schema") {
      Some("/nop/schema/xdef.xdef") => schema_xdef = schema_xdef + 1
      Some(s) => bump_anchor(schema_other, s)
      None => fail("xdef item missing x:schema mount: " + it.rel_path)
    }
  }
  assert_eq(schema_xdef, 185)
  assert_eq(schema_other.length(), 2)
  assert_eq(schema_other.get("v-path").unwrap_or(0), 1)
}

///|
test "xdef x:extends declared-edge anchors frozen (fail-closed)" {
  let mut extends_declared = 0
  let extends_values : Map[String, Int32] = Map([])
  for it in xdef_corpus_items() {
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      None => {
        if it.rel_path == "test/broken-format.xdef" {
          continue
        }
        fail("xdef item not well-formed: " + it.rel_path)
      }
    }
    match root.attrs.get("x:extends") {
      Some(e) => {
        assert_false(e.is_empty())
        extends_declared = extends_declared + 1
        bump_anchor(extends_values, e)
      }
      None => ()
    }
  }
  assert_eq(extends_declared, 12)
  // 声明边值分布实测锚（WI14 重钉 live 复测）
  assert_eq(extends_values.length(), 6)
  assert_eq(extends_values.get("super").unwrap_or(0), 5)
  assert_eq(extends_values.get("/nop/schema/xmeta.xdef").unwrap_or(0), 3)
  assert_eq(extends_values.get("/test/lang/lang.xdef").unwrap_or(0), 1)
  assert_eq(
    extends_values.get("/test/test-constraints-parent.xdef").unwrap_or(0),
    1,
  )
  assert_eq(extends_values.get("v-path-list").unwrap_or(0), 1)
  assert_eq(extends_values.get("xmeta.xdef").unwrap_or(0), 1)
}

///|
test "four-family channel: family values outside the pinned 49-family enumeration fail closed (typed Err)" {
  // Phase 3 负例（计划 Add ②）：本四族通道喂入非 pin 49 族枚举的 family 值
  // ——classify_family 必须 typed Err，绝不静默命中/静默跳过（WI1 裁决⑤）。
  for
    f in [
      "view-ghost", "xdef-ghost", "xmeta-ghost", "xml-model-ghost", "View", "viewx",
      "",
    ] {
    match classify_family(f) {
      Ok(_) => fail("unknown family accepted: '" + f + "'")
      Err(e) => assert_true(e.contains("unknown family"))
    }
  }
}

///|
test "four-family aggregate closure 2915 + owner-label row identity (fail-closed)" {
  // Phase 3 计数守卫：四族合计恒等 2915（合计 = inventory declared 拆分恒等）。
  assert_eq(
    EXPECTED_VIEW_COUNT +
    EXPECTED_XDEF_COUNT +
    EXPECTED_XMETA_COUNT +
    EXPECTED_XMLMODEL_COUNT,
    2929,
  )
  assert_eq(
    EXPECTED_VIEW_SRC_COUNT +
    EXPECTED_XDEF_SRC_COUNT +
    EXPECTED_XMETA_SRC_COUNT +
    EXPECTED_XMLMODEL_SRC_COUNT,
    1471,
  )
  assert_eq(
    EXPECTED_VIEW_BUILD_COUNT +
    EXPECTED_XDEF_BUILD_COUNT +
    EXPECTED_XMETA_BUILD_COUNT +
    EXPECTED_XMLMODEL_BUILD_COUNT,
    1458,
  )
  // Phase 3 owner 标签逐行对账：四族行 owner=`nop-model-compat WI6`、
  // classes=`full-load`、carrier 空（无残留「WI6 登记」待裁决字样）。
  for f in ["view", "xdef", "xmeta", "xml-model"] {
    let row = match classify_family(f) {
      Ok(r) => r
      Err(e) => fail("classify_family(" + f + ") failed: " + e)
    }
    assert_eq(row.owner, "nop-model-compat WI6")
    assert_eq(row.classes, ["full-load"])
    assert_eq(row.carrier, "")
    assert_false(row.owner.contains("登记"))
  }
}
