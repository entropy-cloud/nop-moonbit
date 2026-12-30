/// nop-compat runner — WI14 resource/config six-family 全量逐文件加载/校验
/// 证据（plan
/// docs/plans/nop-model-compat/2026-12-31-11800-wi14-model-resource-config-families-plan.md；
/// 处置表 pin 8d1d72abfe…，v1.1.0 镜像 10925 items / 49 families）。
///
/// 形态沿 WI6 model_xml_corpus_wbtest.mbt 先例：全量遍历嵌入 src 项（零抽样）
/// + inventory sha256 逐位守卫 + 底座复用不重写的加载面 + EXPECTED_* fail-closed
/// 三方恒等守卫（inventory 声明 ↔ runner 处置表行 ↔ 语料实测）+ 篡改/畸形
/// 负例探针。逐族加载口径（计划 Decision 钉死）：
/// - dict：既有真实加载器 entropy-cloud/nop-datav/dict dict_model_from_yaml
///   （DictError fail-closed；OQ4 additive wbtest 向量消费，零生产代码改动）。
/// - i18n / yaml-config / yml-config：nop-serialization/yaml yaml_to_value
///   声明子集良构解析（YamlError fail-closed）+ 顶层结构可挂载外部可观察面。
/// - json-config：nop-serialization/json value_from_json_text 良构解析
///   （JsonCodecError fail-closed）+ 顶层结构可挂载外部可观察面。
/// - beans：xml_corpus_root 良构 XML 解析 + 顶层结构可挂载外部可观察面。
/// OUT 边界（Phase 2 Decision 钉死）：IoC 配置加载/装配/求值语义归
/// nop-service-runtime-compat WI1——零 IoC 运行时消费，不回吞。
/// 构建副本（dict 155 / i18n 126 / beans 242 / json-config 54 /
/// yaml-config 49 / yml-config 12）= registered carrier parity-wi4（parity
/// WI3 裁决口径）：只登记计数（EXPECTED_*_BUILD_COUNT + 处置表行三方恒等），
/// 不做加载断言。
///
/// 语料实测锚（执行期 live 亲测，pin 8d1d72abfe…；nopDir HEAD cc59fa9a 漂移
/// 三方对账归属 parity-wi4，漂移字节由生成器 pin 只读恢复）：dict src 156 =
/// 加载绿 155 + 1 块标量负锚（std-domain description: |，DictError fail-loud）；
/// i18n src 126 = 绿 124（顶层全 map）+ 2 多行续行负锚（nop-cli-errors en/zh）；
/// beans src 264 全部良构；json-config src 54 = 绿 49（map 48 + list 1）+
/// 5 个 .json5 严格 JSON 负锚；yaml-config src 50 = 绿 46（map 30 + list 16）+
/// 4 负锚；yml-config src 12 = 绿 9（全 map）+ 3 by-design 畸形 test fixture
/// 负锚。全部不可加载/不支持项唯一 carrier 裁定见计划 Execution 附注
/// （WI16 forward-booking 升旗），0 未裁定项。

///|
fn config_kind(v : @vae.Value) -> String {
  match v {
    @vae.VMap(_) => "map"
    @vae.VList(_) => "list"
    _ => "other"
  }
}

///|
fn bump(m : Map[String, Int32], k : String) -> Unit {
  let cur = match m.get(k) {
    Some(c) => c
    None => 0
  }
  m[k] = cur + 1
}

///|
test "dict corpus closure 311: src 156 embedded full, build 155 registered carrier, three-way count identity" {
  let items = dict_corpus_items()
  assert_eq(items.length(), EXPECTED_DICT_SRC_COUNT)
  assert_eq(items.length(), 156)
  assert_eq(EXPECTED_DICT_COUNT, 311)
  assert_eq(EXPECTED_DICT_BUILD_COUNT, 155)
  assert_eq(
    EXPECTED_DICT_SRC_COUNT + EXPECTED_DICT_BUILD_COUNT,
    EXPECTED_DICT_COUNT,
  )
  let row = match classify_family("dict") {
    Ok(r) => r
    Err(_) => fail("classify_family(dict) failed")
  }
  assert_eq(row.total, EXPECTED_DICT_COUNT)
  assert_eq(row.src, EXPECTED_DICT_SRC_COUNT)
  assert_eq(row.build, EXPECTED_DICT_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
  assert_eq(row.owner, "nop-model-compat WI14")
}

///|
test "dict src 156 full load via real loader: 155 green + 1 block-scalar fail-closed negative (zero sampling)" {
  let mut green = 0
  for it in dict_corpus_items() {
    // ① sha256 守卫（嵌入文本 ↔ inventory 记录逐位合）
    assert_eq(sha256_hex(it.text), it.sha256)
    // ② 真实加载器（nop-datav/dict dict_model_from_yaml，DictError
    //    fail-closed）：std-domain.dict.yaml 的 `description: |` 块标量在
    //    dict 块子集外——fail-closed 负锚（断言加载必红），不 skip 不豁免
    //    （唯一 carrier dict:nop-xlang-std-domain-block-scalar）。
    let model = dict_corpus_model(it.text)
    if it.rel_path == "dict/core/std-domain.dict.yaml" {
      assert_false(model is Some(_))
    } else {
      match model {
        Some(_) => green = green + 1
        None => fail("dict item not loadable by real loader: " + it.rel_path)
      }
    }
  }
  assert_eq(green, 155)
}

///|
test "dict std-domain block-scalar fixture is a fail-closed negative anchor, not a silent pass" {
  let mut found = false
  let mut red = false
  for it in dict_corpus_items() {
    if it.rel_path == "dict/core/std-domain.dict.yaml" {
      found = true
      red = dict_corpus_model(it.text) is None
    }
  }
  assert_true(found)
  assert_true(red)
}

///|
test "i18n corpus closure 252: src 126 embedded full, build 126 registered carrier, three-way count identity" {
  let items = i18n_corpus_items()
  assert_eq(items.length(), EXPECTED_I18N_SRC_COUNT)
  assert_eq(items.length(), 126)
  assert_eq(EXPECTED_I18N_COUNT, 252)
  assert_eq(EXPECTED_I18N_BUILD_COUNT, 126)
  assert_eq(
    EXPECTED_I18N_SRC_COUNT + EXPECTED_I18N_BUILD_COUNT,
    EXPECTED_I18N_COUNT,
  )
  let row = match classify_family("i18n") {
    Ok(r) => r
    Err(_) => fail("classify_family(i18n) failed")
  }
  assert_eq(row.total, EXPECTED_I18N_COUNT)
  assert_eq(row.src, EXPECTED_I18N_SRC_COUNT)
  assert_eq(row.build, EXPECTED_I18N_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
  assert_eq(row.owner, "nop-model-compat WI14")
}

///|
test "i18n src 126 full load: 124 green + 2 multiline-continuation fail-closed negatives, top-level map face (zero sampling)" {
  let mut green = 0
  for it in i18n_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    // ② 声明子集 yaml 良构解析（YamlError fail-closed）：nop-cli-errors
    //    en/zh 两件含多行续行（引号标量跨行）在子集外——fail-closed 负锚
    //    （唯一 carrier i18n:nop-cli-errors-{en,zh}-multiline-quoted）。
    let v = yaml_corpus_value(it.text)
    if it.rel_path == "i18n/en/nop-cli-errors.i18n.yaml" ||
      it.rel_path == "i18n/zh-CN/nop-cli-errors.i18n.yaml" {
      assert_false(v is Some(_))
    } else {
      match v {
        Some(v) => {
          assert_eq(config_kind(v), "map")
          green = green + 1
        }
        None => fail("i18n item not parseable: " + it.rel_path)
      }
    }
  }
  assert_eq(green, 124)
}

///|
test "beans corpus closure 506: src 264 embedded full, build 242 registered carrier, three-way count identity" {
  let items = beans_corpus_items()
  assert_eq(items.length(), EXPECTED_BEANS_SRC_COUNT)
  assert_eq(items.length(), 264)
  assert_eq(EXPECTED_BEANS_COUNT, 506)
  assert_eq(EXPECTED_BEANS_BUILD_COUNT, 242)
  assert_eq(
    EXPECTED_BEANS_SRC_COUNT + EXPECTED_BEANS_BUILD_COUNT,
    EXPECTED_BEANS_COUNT,
  )
  let row = match classify_family("beans") {
    Ok(r) => r
    Err(_) => fail("classify_family(beans) failed")
  }
  assert_eq(row.total, EXPECTED_BEANS_COUNT)
  assert_eq(row.src, EXPECTED_BEANS_SRC_COUNT)
  assert_eq(row.build, EXPECTED_BEANS_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
  assert_eq(
    row.owner,
    "nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）",
  )
}

///|
test "beans src 264 full load: sha256 guard + well-formed parse + root/schema-mount faces (zero sampling)" {
  let mut green = 0
  let roots : Map[String, Int32] = Map([])
  let mut with_schema = 0
  let mut no_schema = 0
  for it in beans_corpus_items() {
    // ① sha256 守卫
    assert_eq(sha256_hex(it.text), it.sha256)
    // ② 良构 XML 解析（fail-closed；beans src 264 全部可良构解析）
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      None => fail("beans item not well-formed: " + it.rel_path)
    }
    bump(roots, root.tag)
    // ③ 顶层结构可挂载外部可观察面：根元素在场 + x:schema 声明时非空
    match root.attrs.get("x:schema") {
      Some(s) => {
        assert_false(s.is_empty())
        with_schema = with_schema + 1
      }
      None => no_schema = no_schema + 1
    }
    green = green + 1
  }
  // 实测锚（pin 8d1d72abfe… live 亲测）：根元素种 / x:schema 分布
  assert_eq(green, 264)
  assert_eq(with_schema, 264)
  assert_eq(no_schema, 0)
  assert_eq(roots.get("beans").unwrap_or(0), 264)
}

///|
test "json-config corpus closure 108: src 54 embedded full, build 54 registered carrier, three-way count identity" {
  let items = jsonconfig_corpus_items()
  assert_eq(items.length(), EXPECTED_JSONCONFIG_SRC_COUNT)
  assert_eq(items.length(), 54)
  assert_eq(EXPECTED_JSONCONFIG_COUNT, 108)
  assert_eq(EXPECTED_JSONCONFIG_BUILD_COUNT, 54)
  assert_eq(
    EXPECTED_JSONCONFIG_SRC_COUNT + EXPECTED_JSONCONFIG_BUILD_COUNT,
    EXPECTED_JSONCONFIG_COUNT,
  )
  let row = match classify_family("json-config") {
    Ok(r) => r
    Err(_) => fail("classify_family(json-config) failed")
  }
  assert_eq(row.total, EXPECTED_JSONCONFIG_COUNT)
  assert_eq(row.src, EXPECTED_JSONCONFIG_SRC_COUNT)
  assert_eq(row.build, EXPECTED_JSONCONFIG_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
  assert_eq(
    row.owner,
    "nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）",
  )
}

///|
test "json-config src 54 full load: 49 green (map 48 + list 1) + 5 json5 fail-closed negatives (zero sampling)" {
  let mut green = 0
  for it in jsonconfig_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    // 严格 JSON 良构解析（JsonCodecError fail-closed）：.json5 五件（JSON5
    // 扩展语法：注释/无引号键/尾逗号）在严格 JSON 外——fail-closed 负锚。
    let v = json_corpus_value(it.text)
    if it.rel_path.has_suffix(".json5") {
      assert_false(v is Some(_))
    } else {
      match v {
        Some(v) => {
          let k = config_kind(v)
          assert_true(k == "map" || k == "list")
          green = green + 1
        }
        None => fail("json-config item not parseable: " + it.rel_path)
      }
    }
  }
  assert_eq(green, 49)
}

///|
test "json-config top-level kind distribution frozen anchors (fail-closed)" {
  let mut map_k = 0
  let mut list_k = 0
  for it in jsonconfig_corpus_items() {
    match json_corpus_value(it.text) {
      Some(v) =>
        match config_kind(v) {
          "map" => map_k = map_k + 1
          "list" => list_k = list_k + 1
          _ => fail("unexpected top-level kind: " + it.rel_path)
        }
      None => () // .json5 负锚（见 full-load 面）
    }
  }
  assert_eq(map_k, 48)
  assert_eq(list_k, 1)
}

///|
test "yaml-config corpus closure 99: src 50 embedded full, build 49 registered carrier, three-way count identity" {
  let items = yamlconfig_corpus_items()
  assert_eq(items.length(), EXPECTED_YAMLCONFIG_SRC_COUNT)
  assert_eq(items.length(), 50)
  assert_eq(EXPECTED_YAMLCONFIG_COUNT, 99)
  assert_eq(EXPECTED_YAMLCONFIG_BUILD_COUNT, 49)
  assert_eq(
    EXPECTED_YAMLCONFIG_SRC_COUNT + EXPECTED_YAMLCONFIG_BUILD_COUNT,
    EXPECTED_YAMLCONFIG_COUNT,
  )
  let row = match classify_family("yaml-config") {
    Ok(r) => r
    Err(_) => fail("classify_family(yaml-config) failed")
  }
  assert_eq(row.total, EXPECTED_YAMLCONFIG_COUNT)
  assert_eq(row.src, EXPECTED_YAMLCONFIG_SRC_COUNT)
  assert_eq(row.build, EXPECTED_YAMLCONFIG_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
  assert_eq(
    row.owner,
    "nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）",
  )
}

///|
test "yaml-config src 50 full load: 46 green (map 30 + list 16) + 4 fail-closed negatives (zero sampling)" {
  let mut green = 0
  let kinds : Map[String, Int32] = Map([])
  for it in yamlconfig_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    let v = yaml_corpus_value(it.text)
    // 唯一 carrier 负锚集（每件独立裁定，见计划 Execution 附注）：
    // invisible-char（顶层 list + 双引号 \u 转义子集外）、
    // broken.skill.yaml（by-design 畸形 test fixture）、
    // meta-design.propmpt.yaml（块标量 template: |）、
    // sys-event-batch-consumer.job.yaml（空 flow map {}）。
    let negative = it.rel_path ==
      "nop/ai/agent/guardrail-test/corpus/invisible-char.yaml" ||
      it.rel_path == "skills-malformed/broken.skill.yaml" ||
      it.rel_path == "nop/ai/prompts/coder/meta-design.propmpt.yaml" ||
      it.rel_path == "nop/job/conf/sys-event-batch-consumer.job.yaml"
    if negative {
      assert_false(v is Some(_))
    } else {
      match v {
        Some(v) => {
          bump(kinds, config_kind(v))
          green = green + 1
        }
        None => fail("yaml-config item not parseable: " + it.rel_path)
      }
    }
  }
  assert_eq(green, 46)
  assert_eq(kinds.get("map").unwrap_or(0), 30)
  assert_eq(kinds.get("list").unwrap_or(0), 16)
}

///|
test "yml-config corpus closure 24: src 12 embedded full, build 12 registered carrier, three-way count identity" {
  let items = ymlconfig_corpus_items()
  assert_eq(items.length(), EXPECTED_YMLCONFIG_SRC_COUNT)
  assert_eq(items.length(), 12)
  assert_eq(EXPECTED_YMLCONFIG_COUNT, 24)
  assert_eq(EXPECTED_YMLCONFIG_BUILD_COUNT, 12)
  assert_eq(
    EXPECTED_YMLCONFIG_SRC_COUNT + EXPECTED_YMLCONFIG_BUILD_COUNT,
    EXPECTED_YMLCONFIG_COUNT,
  )
  let row = match classify_family("yml-config") {
    Ok(r) => r
    Err(_) => fail("classify_family(yml-config) failed")
  }
  assert_eq(row.total, EXPECTED_YMLCONFIG_COUNT)
  assert_eq(row.src, EXPECTED_YMLCONFIG_SRC_COUNT)
  assert_eq(row.build, EXPECTED_YMLCONFIG_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.carrier, "")
  assert_eq(
    row.owner,
    "nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）",
  )
}

///|
test "yml-config src 12 full load: 9 green (all map) + 3 by-design malformed fixture negatives (zero sampling)" {
  let mut green = 0
  for it in ymlconfig_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    let v = yaml_corpus_value(it.text)
    // cli-rules-exempt-{badglob,badreason,orphan} 三件 by-design 畸形
    // test fixture——fail-closed 负锚（不 skip 不豁免；唯一 carrier 见计划
    // Execution 附注）。
    let negative = it.rel_path.contains("badglob") ||
      it.rel_path.contains("badreason") ||
      it.rel_path.contains("exempt-orphan")
    if negative {
      assert_false(v is Some(_))
    } else {
      match v {
        Some(v) => {
          assert_eq(config_kind(v), "map")
          green = green + 1
        }
        None => fail("yml-config item not parseable: " + it.rel_path)
      }
    }
  }
  assert_eq(green, 9)
}

///|
test "six-family sha256 guards are live (tampered corpus text breaks the guard)" {
  let d0 = dict_corpus_items()[0]
  assert_false(sha256_hex(d0.text + " ") == d0.sha256)
  let i0 = i18n_corpus_items()[0]
  assert_false(sha256_hex(i0.text + " ") == i0.sha256)
  let b0 = beans_corpus_items()[0]
  assert_false(sha256_hex(b0.text + " ") == b0.sha256)
  let j0 = jsonconfig_corpus_items()[0]
  assert_false(sha256_hex(j0.text + " ") == j0.sha256)
  let y0 = yamlconfig_corpus_items()[0]
  assert_false(sha256_hex(y0.text + " ") == y0.sha256)
  let z0 = ymlconfig_corpus_items()[0]
  assert_false(sha256_hex(z0.text + " ") == z0.sha256)
}

///|
test "six-family parse faces are live: malformed text fails closed" {
  // 畸形探针①：截去末字节 → 良构解析/加载必红（每族至少一次）
  let dict0 = dict_corpus_items()[0]
  assert_false(
    dict_corpus_model(dict0.text + "garbage-line-without-colon") is Some(_),
  )
  let i18n0 = i18n_corpus_items()[0]
  assert_false(
    yaml_corpus_value(i18n0.text + "broken: \"unclosed-quote\n") is Some(_),
  )
  let beans0 = beans_corpus_items()[0]
  assert_false(
    xml_corpus_root(beans0.text.replace(old="</beans>", new="")) is Some(_),
  )
  let json0 = jsonconfig_corpus_items()[0]
  assert_false(json_corpus_value(json0.text + "}") is Some(_))
  let yaml0 = yamlconfig_corpus_items()[0]
  assert_false(
    yaml_corpus_value(yaml0.text + "broken: \"unclosed\n") is Some(_),
  )
  let yml0 = ymlconfig_corpus_items()[0]
  assert_false(yaml_corpus_value(yml0.text + "broken: \"unclosed\n") is Some(_))
}

///|
test "six-family count-drift red path: tampered disposition-table totals reject (closure enforced)" {
  // 任一族 total 漂移 → 数据面行和闭合必红（fail-closed，不静默）
  let bad_dict = model_inventory_text().replace(
    old="\"total\":311",
    new="\"total\":310",
  )
  match parse_model_inventory(bad_dict) {
    Ok(_) => fail("tampered dict total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
  let bad_beans = model_inventory_text().replace(
    old="\"total\":506",
    new="\"total\":505",
  )
  match parse_model_inventory(bad_beans) {
    Ok(_) => fail("tampered beans total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
}

///|
test "six-family channel: family values outside the pinned 49-family enumeration fail closed (typed Err)" {
  for
    f in [
      "dict-ghost", "i18n-ghost", "beans-ghost", "json-config-ghost", "yaml-config-ghost",
      "yml-config-ghost", "Dict", "",
    ] {
    match classify_family(f) {
      Ok(_) => fail("unknown family accepted: '" + f + "'")
      Err(e) => assert_true(e.contains("unknown family"))
    }
  }
}

///|
test "six-family aggregate closure 1300 + owner-label row identity (fail-closed)" {
  // 六族合计恒等 1300（合计 = inventory declared 拆分恒等）；任一族计数
  // 篡改即红（行和闭合 + 聚合恒等双守卫）。
  assert_eq(
    EXPECTED_DICT_COUNT +
    EXPECTED_I18N_COUNT +
    EXPECTED_BEANS_COUNT +
    EXPECTED_JSONCONFIG_COUNT +
    EXPECTED_YAMLCONFIG_COUNT +
    EXPECTED_YMLCONFIG_COUNT,
    1300,
  )
  assert_eq(
    EXPECTED_DICT_SRC_COUNT +
    EXPECTED_I18N_SRC_COUNT +
    EXPECTED_BEANS_SRC_COUNT +
    EXPECTED_JSONCONFIG_SRC_COUNT +
    EXPECTED_YAMLCONFIG_SRC_COUNT +
    EXPECTED_YMLCONFIG_SRC_COUNT,
    662,
  )
  assert_eq(
    EXPECTED_DICT_BUILD_COUNT +
    EXPECTED_I18N_BUILD_COUNT +
    EXPECTED_BEANS_BUILD_COUNT +
    EXPECTED_JSONCONFIG_BUILD_COUNT +
    EXPECTED_YAMLCONFIG_BUILD_COUNT +
    EXPECTED_YMLCONFIG_BUILD_COUNT,
    638,
  )
  // owner 标签逐行对账（与处置表 disposition 行逐行一致）
  let rows = [
    ("dict", "nop-model-compat WI14"),
    ("i18n", "nop-model-compat WI14"),
    (
      "beans", "nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）",
    ),
    (
      "json-config", "nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）",
    ),
    (
      "yaml-config", "nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）",
    ),
    (
      "yml-config", "nop-model-compat WI14（IoC 加载语义 nop-service-runtime-compat WI1）",
    ),
  ]
  for r in rows {
    let row = match classify_family(r.0) {
      Ok(row) => row
      Err(e) => fail("classify_family(" + r.0 + ") failed: " + e)
    }
    assert_eq(row.owner, r.1)
    assert_eq(row.classes, ["full-load"])
    assert_eq(row.carrier, "")
  }
}
