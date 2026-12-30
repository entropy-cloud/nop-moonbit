/// nop-compat runner — WI17 asset-* 十三族资源族全量逐文件加载/校验证据
/// （plan
/// docs/plans/nop-model-compat/2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan.md；
/// 处置表 pin 8d1d72abfe…，v1.1.0 镜像 10925 items / 49 families，十三族
/// 1427 items = src 726 + build 701）。
///
/// 形态沿 WI15 model_template_corpus_wbtest.mbt 先例：全量遍历嵌入 src 项（零
/// 抽样）+ inventory sha256 逐位守卫 + 底座复用不重写的加载面 + EXPECTED_*
/// fail-closed 三方恒等守卫（inventory 声明 ↔ runner 处置表行 ↔ 语料实测）
/// + 篡改/畸形负例探针。逐族加载口径（计划 Phase 1–3 Decision + OQ2/OQ3/OQ4
/// 执行期定案，语料实测锚 = 执行期 live 亲测）：
/// - asset-graphql：既有真实加载器 entropy-cloud/nop-graphql-schema parse
///   （ParseOutcome fail-closed：errors 非空即无 AST）。实测 src 3 = 0 绿 +
///   3 grammar-whitelist-dialect 负锚（base 16 errs 首错 `@` 指令、default
///   522 errs 首错 `#` 注释、introspection 132 errs 首错 `#`——三件真实 SDL
///   均在语法白名单子集外；逐件唯一 carrier
///   `asset-graphql:<relPath>:grammar-whitelist-dialect`，Decision 正文钉死）。
/// - asset-csv（OQ2 定案）：既有真实加载器 entropy-cloud/nop-duckdb/tabular
///   parse_csv（CSV 文本 → 结果集真实解析/表头/列一致性/类型推断面；
///   nop-serialization/record 面无 CSV 文本解析底座，弃）。实测 src 5 = 5 绿
///   + 形状锚冻结：(rows,cols) = test_index 3x5 / bad 2x3 / empty 1x4 /
///   npe 2x4 / sims 3x4（默认配置无表头假定面）。
/// - asset-md：entropy-cloud/nop-markdown-ext/markdown 纯算法面逐文件消费
///   （执行期复探：端口内 commonmark 解析管线 = host 排除面，本族「真实
///   加载器」= 在树 markdown bounded-subset 面逐文件消费，非全量解析；
///   Decision 正文钉死）。实测 src 37 = 37 face 绿 + 聚合锚冻结：backtick_max
///   3 / math_files 4 / normalize_files 4 / text_seg_total 65 / math_seg_total
///   28 / empty 0。
/// - css / properties / txt / java / js / ts / sql：外部可观察文本面（无专用
///   加载器，modules/ 全树复探实证；verbatim 嵌入 + sha256 保真 + 良构形状
///   锚：css 2 非空含 brace；properties 1 非空含 `=`；txt 10 非空；java 200
///   非空且全含 class/interface/enum/record 关键字；js 50 非空；ts 7 非空
///   len 和 693；sql 8 非空且全含 SQL 关键字）。求值/编译/执行 OUT 钉死
///   （css 渲染、js/ts/java 编译执行、sql 执行语义归既有承载，不回吞）。
/// - asset-html：执行期复探钉定登记向量面（6 src 件 Excel 导出 htm 均非无损
///   UTF-8，无法 verbatim 嵌入；sha256 + byte_len + magic4 = `3c68746d`
///   (`<htm`) 全量逐件锚；字节保真由 check-model-hashes.mjs live-disk 守卫
///   承载）。渲染面 OUT。
/// - asset-xlsx（OQ4 定案）：登记向量面全量逐件（145 = src 75 向量 + build
///   70 count-only；无抽样）：sha256 + byte_len + magic4 = `504b0304`（PK zip
///   锚全 75 命中）。二进制不经字符串字面量承载（无法无损 round-trip），
///   字节保真由 sha256 向量 + live-disk 守卫双闸；写入/生成语义 OUT。
/// - asset-other（OQ3 定案）：批量归类 = 逐件归类表落计划 Decision 正文
///   （633 行 generator 辅助产出）+ runner 全量向量：text 318（190 非空 +
///   128 零字节）verbatim 嵌入 + sha256；binary 4 件登记向量（docx
///   504b0304 / ttf 00010000 / png×2 89504e47，byte_len 冻结）。
///
/// OUT 边界（Non-Goals 钉死）：css/js/ts/java 编译/执行、sql 执行、graphql
/// 查询执行、xlsx 写入、md 渲染管线 host 面——零求值运行时消费。
/// 构建副本（701 件）= registered carrier parity-wi4：只登记计数
/// （EXPECTED_*_BUILD_COUNT + 处置表行三方恒等），不做加载断言。
///
/// 负例四类（各 ≥1，全红路实测）：(N1) 加载面畸形输入 fail-closed（graphql
/// `@@@` 追加 → 无 AST；csv 未闭合引号 → Err）；(N2) 处置表篡改即红（十三族
/// total 逐族篡改 → parse_model_inventory Err "must equal src"）；(N3) ghost
/// 未知 family 双向 fail-closed（`asset-<fam>-ghost` 十三通道 + 空串/大写形
/// → "unknown family"；正向 model_inventory_check 绿）；(N4) sha256 守卫
/// live 红（追加尾空白即失配）。

///|
fn asset_negative(rows : Array[(String, String)], path : String) -> String? {
  let mut hit : String? = None
  for r in rows {
    if r.0 == path {
      hit = Some(r.1)
    }
  }
  hit
}

///|
/// `asset-graphql` 族 src 负锚冻结表（relPath → 负例类别；逐件唯一 carrier =
/// `asset-graphql:<relPath>:grammar-whitelist-dialect`，Decision 正文钉死）。
fn graphql_negative_classes() -> Array[(String, String)] {
  [
    ("nop/graphql/base.graphql", "grammar-whitelist-dialect"),
    ("nop/graphql/default.graphql", "grammar-whitelist-dialect"),
    ("nop/graphql/introspection.graphql", "grammar-whitelist-dialect"),
  ]
}

///|
test "asset-css corpus closure 4: src 2 text face + build 2 registered carrier (count-only), three-way count identity" {
  let items = css_corpus_items()
  assert_eq(items.length(), EXPECTED_CSS_SRC_COUNT)
  assert_eq(items.length(), 2)
  assert_eq(EXPECTED_CSS_COUNT, 4)
  assert_eq(EXPECTED_CSS_BUILD_COUNT, 2)
  assert_eq(
    EXPECTED_CSS_SRC_COUNT + EXPECTED_CSS_BUILD_COUNT,
    EXPECTED_CSS_COUNT,
  )
  let row = match classify_family("asset-css") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-css) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_CSS_COUNT)
  assert_eq(row.src, EXPECTED_CSS_SRC_COUNT)
  assert_eq(row.build, EXPECTED_CSS_BUILD_COUNT)
  let mut nonempty = 0
  let mut braces = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    if it.text.length() > 0 {
      nonempty += 1
    }
    if it.text.contains("{") {
      braces += 1
    }
  }
  assert_eq(nonempty, 2)
  assert_eq(braces, 2)
}

///|
test "asset-csv corpus closure 10: src 5 full parse_csv (5 green, frozen shapes) + build 5 count-only (OQ2 real face)" {
  let items = csv_corpus_items()
  assert_eq(items.length(), EXPECTED_CSV_SRC_COUNT)
  assert_eq(EXPECTED_CSV_COUNT, 10)
  assert_eq(EXPECTED_CSV_BUILD_COUNT, 5)
  assert_eq(
    EXPECTED_CSV_SRC_COUNT + EXPECTED_CSV_BUILD_COUNT,
    EXPECTED_CSV_COUNT,
  )
  let row = match classify_family("asset-csv") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-csv) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_CSV_COUNT)
  assert_eq(row.src, EXPECTED_CSV_SRC_COUNT)
  assert_eq(row.build, EXPECTED_CSV_BUILD_COUNT)
  // OQ2 形状锚冻结（默认配置无表头假定面）：relPath → (rows, cols)。
  let shapes : Array[(String, Int32, Int32)] = [
    ("_test-init-data/test_index.csv", 3, 5),
    ("_test-init-data-bad/sims_college.csv", 2, 3),
    ("_test-init-data-empty/sims_college.csv", 1, 4),
    ("_test-init-data-npe/sims_college.csv", 2, 4),
    ("_test-init-data/sims_college.csv", 3, 4),
  ]
  let mut green = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    let rs = match csv_corpus_parse(it.text) {
      Ok(rs) => rs
      Err(e) =>
        fail("csv item not parseable: " + it.rel_path + " " + e.message())
    }
    let mut hit = false
    for s in shapes {
      if s.0 == it.rel_path {
        assert_eq(rs.row_count(), s.1)
        assert_eq(rs.column_count(), s.2)
        hit = true
      }
    }
    assert_true(hit)
    green += 1
  }
  assert_eq(green, 5)
}

///|
test "asset-graphql corpus closure 6: src 3 full parse (0 green + 3 grammar-whitelist-dialect negatives, unique carriers) + build 3 count-only" {
  let items = graphql_corpus_items()
  assert_eq(items.length(), EXPECTED_GRAPHQL_SRC_COUNT)
  assert_eq(EXPECTED_GRAPHQL_COUNT, 6)
  assert_eq(EXPECTED_GRAPHQL_BUILD_COUNT, 3)
  assert_eq(
    EXPECTED_GRAPHQL_SRC_COUNT + EXPECTED_GRAPHQL_BUILD_COUNT,
    EXPECTED_GRAPHQL_COUNT,
  )
  let row = match classify_family("asset-graphql") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-graphql) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_GRAPHQL_COUNT)
  assert_eq(row.src, EXPECTED_GRAPHQL_SRC_COUNT)
  assert_eq(row.build, EXPECTED_GRAPHQL_BUILD_COUNT)
  let negs = graphql_negative_classes()
  let mut red = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    match asset_negative(negs, it.rel_path) {
      Some(kind) => {
        // fail-closed 面：errors 非空 → 无 AST（真实 SDL 在白名单子集外）。
        let o = graphql_corpus_outcome(it.text)
        assert_false(o.ast is Some(_))
        assert_true(o.errors.length() > 0)
        assert_eq(kind, "grammar-whitelist-dialect")
        red += 1
      }
      None => fail("graphql item lacks frozen dialect carrier: " + it.rel_path)
    }
  }
  assert_eq(red, 3)
  assert_eq(negs.length(), 3)
}

///|
test "asset-html corpus closure 12: src 6 binary-vector face (magic4 <htm anchors) + build 6 count-only" {
  let items = html_binary_corpus_items()
  assert_eq(items.length(), EXPECTED_HTML_SRC_COUNT)
  assert_eq(EXPECTED_HTML_COUNT, 12)
  assert_eq(EXPECTED_HTML_BUILD_COUNT, 6)
  assert_eq(
    EXPECTED_HTML_SRC_COUNT + EXPECTED_HTML_BUILD_COUNT,
    EXPECTED_HTML_COUNT,
  )
  assert_eq(html_corpus_items().length(), 0)
  let row = match classify_family("asset-html") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-html) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_HTML_COUNT)
  assert_eq(row.src, EXPECTED_HTML_SRC_COUNT)
  assert_eq(row.build, EXPECTED_HTML_BUILD_COUNT)
  for it in items {
    // 登记向量面：sha256 64-hex 格式 + byte_len 冻结 > 0 + magic4 `<htm` 锚。
    assert_eq(it.sha256.length(), 64)
    assert_true(it.byte_len > 0)
    assert_eq(it.magic4, "3c68746d")
  }
}

///|
test "asset-java corpus closure 394: src 200 text face (200 nonempty, 200 keyword anchors) + build 194 count-only" {
  let items = java_corpus_items()
  assert_eq(items.length(), EXPECTED_JAVA_SRC_COUNT)
  assert_eq(EXPECTED_JAVA_COUNT, 394)
  assert_eq(EXPECTED_JAVA_BUILD_COUNT, 194)
  assert_eq(
    EXPECTED_JAVA_SRC_COUNT + EXPECTED_JAVA_BUILD_COUNT,
    EXPECTED_JAVA_COUNT,
  )
  let row = match classify_family("asset-java") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-java) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_JAVA_COUNT)
  assert_eq(row.src, EXPECTED_JAVA_SRC_COUNT)
  assert_eq(row.build, EXPECTED_JAVA_BUILD_COUNT)
  let mut nonempty = 0
  let mut kw = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    if it.text.length() > 0 {
      nonempty += 1
    }
    if it.text.contains("class ") ||
      it.text.contains("interface ") ||
      it.text.contains("enum ") ||
      it.text.contains("record ") {
      kw += 1
    }
  }
  assert_eq(nonempty, 200)
  assert_eq(kw, 200)
}

///|
test "asset-js corpus closure 97: src 50 text face (50 nonempty) + build 47 count-only" {
  let items = js_corpus_items()
  assert_eq(items.length(), EXPECTED_JS_SRC_COUNT)
  assert_eq(EXPECTED_JS_COUNT, 97)
  assert_eq(EXPECTED_JS_BUILD_COUNT, 47)
  assert_eq(EXPECTED_JS_SRC_COUNT + EXPECTED_JS_BUILD_COUNT, EXPECTED_JS_COUNT)
  let row = match classify_family("asset-js") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-js) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_JS_COUNT)
  assert_eq(row.src, EXPECTED_JS_SRC_COUNT)
  assert_eq(row.build, EXPECTED_JS_BUILD_COUNT)
  let mut nonempty = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    if it.text.length() > 0 {
      nonempty += 1
    }
  }
  assert_eq(nonempty, 50)
}

///|
test "asset-md corpus closure 74: src 37 markdown-face consumption (frozen aggregates) + build 37 count-only" {
  let items = md_corpus_items()
  assert_eq(items.length(), EXPECTED_MD_SRC_COUNT)
  assert_eq(EXPECTED_MD_COUNT, 74)
  assert_eq(EXPECTED_MD_BUILD_COUNT, 37)
  assert_eq(EXPECTED_MD_SRC_COUNT + EXPECTED_MD_BUILD_COUNT, EXPECTED_MD_COUNT)
  let row = match classify_family("asset-md") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-md) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_MD_COUNT)
  assert_eq(row.src, EXPECTED_MD_SRC_COUNT)
  assert_eq(row.build, EXPECTED_MD_BUILD_COUNT)
  let mut backtick_max = 0
  let mut math_files = 0
  let mut normalize_files = 0
  let mut text_seg_total = 0
  let mut math_seg_total = 0
  let mut empty = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    let f = md_corpus_face(it.text)
    if f.backtick_run > backtick_max {
      backtick_max = f.backtick_run
    }
    if f.math_segments > 0 {
      math_files += 1
    }
    if f.normalize_math {
      normalize_files += 1
    }
    text_seg_total += f.text_segments
    math_seg_total += f.math_segments
    if it.text.length() == 0 {
      empty += 1
    }
  }
  // 聚合锚冻结（执行期 live 亲测）。
  assert_eq(backtick_max, 3)
  assert_eq(math_files, 4)
  assert_eq(normalize_files, 4)
  assert_eq(text_seg_total, 65)
  assert_eq(math_seg_total, 28)
  assert_eq(empty, 0)
}

///|
test "asset-other corpus closure 633: src 322 (text 318 = 190 nonempty + 128 zero-byte, binary 4 frozen vectors) + build 311 count-only (OQ3)" {
  let items = other_corpus_items()
  assert_eq(items.length(), 318)
  let bins = other_binary_corpus_items()
  assert_eq(bins.length(), 4)
  assert_eq(items.length() + bins.length(), EXPECTED_OTHER_SRC_COUNT)
  assert_eq(EXPECTED_OTHER_COUNT, 633)
  assert_eq(EXPECTED_OTHER_BUILD_COUNT, 311)
  assert_eq(
    EXPECTED_OTHER_SRC_COUNT + EXPECTED_OTHER_BUILD_COUNT,
    EXPECTED_OTHER_COUNT,
  )
  let row = match classify_family("asset-other") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-other) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_OTHER_COUNT)
  assert_eq(row.src, EXPECTED_OTHER_SRC_COUNT)
  assert_eq(row.build, EXPECTED_OTHER_BUILD_COUNT)
  let mut nonempty = 0
  let mut empty = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    if it.text.length() == 0 {
      empty += 1
    } else {
      nonempty += 1
    }
  }
  assert_eq(nonempty, 190)
  assert_eq(empty, 128)
  // 二进制登记向量（magic4/byte_len 逐件冻结，执行期 live 亲测）。
  let bin_shape : Array[(String, Int32, String)] = [
    ("test/test-word-report.docx", 24466, "504b0304"),
    ("fonts/default.ttf", 13909428, "00010000"),
    ("nop/wf/beeflow/payment-application/diagram.png", 23921, "89504e47"),
    ("nop/wf/beeflow/salary-adjustment/diagram.png", 54416, "89504e47"),
  ]
  for b in bins {
    assert_eq(b.sha256.length(), 64)
    let mut hit = false
    for s in bin_shape {
      if s.0 == b.rel_path {
        assert_eq(b.byte_len, s.1)
        assert_eq(b.magic4, s.2)
        hit = true
      }
    }
    assert_true(hit)
  }
}

///|
test "asset-properties corpus closure 2: src 1 text face (nonempty, `=` anchor) + build 1 count-only" {
  let items = properties_corpus_items()
  assert_eq(items.length(), EXPECTED_PROPERTIES_SRC_COUNT)
  assert_eq(EXPECTED_PROPERTIES_COUNT, 2)
  assert_eq(EXPECTED_PROPERTIES_BUILD_COUNT, 1)
  assert_eq(
    EXPECTED_PROPERTIES_SRC_COUNT + EXPECTED_PROPERTIES_BUILD_COUNT,
    EXPECTED_PROPERTIES_COUNT,
  )
  let row = match classify_family("asset-properties") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-properties) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_PROPERTIES_COUNT)
  assert_eq(row.src, EXPECTED_PROPERTIES_SRC_COUNT)
  assert_eq(row.build, EXPECTED_PROPERTIES_BUILD_COUNT)
  let mut nonempty = 0
  let mut eq = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    if it.text.length() > 0 {
      nonempty += 1
    }
    if it.text.contains("=") {
      eq += 1
    }
  }
  assert_eq(nonempty, 1)
  assert_eq(eq, 1)
}

///|
test "asset-sql corpus closure 16: src 8 text face (8 nonempty, 8 keyword anchors) + build 8 count-only" {
  let items = sql_corpus_items()
  assert_eq(items.length(), EXPECTED_SQL_SRC_COUNT)
  assert_eq(EXPECTED_SQL_COUNT, 16)
  assert_eq(EXPECTED_SQL_BUILD_COUNT, 8)
  assert_eq(
    EXPECTED_SQL_SRC_COUNT + EXPECTED_SQL_BUILD_COUNT,
    EXPECTED_SQL_COUNT,
  )
  let row = match classify_family("asset-sql") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-sql) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_SQL_COUNT)
  assert_eq(row.src, EXPECTED_SQL_SRC_COUNT)
  assert_eq(row.build, EXPECTED_SQL_BUILD_COUNT)
  let mut nonempty = 0
  let mut kw = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    if it.text.length() > 0 {
      nonempty += 1
    }
    if it.text.contains("select") ||
      it.text.contains("SELECT") ||
      it.text.contains("insert") ||
      it.text.contains("INSERT") ||
      it.text.contains("create") ||
      it.text.contains("CREATE") {
      kw += 1
    }
  }
  assert_eq(nonempty, 8)
  assert_eq(kw, 8)
}

///|
test "asset-ts corpus closure 14: src 7 text face (7 nonempty, len-sum 693) + build 7 count-only" {
  let items = ts_corpus_items()
  assert_eq(items.length(), EXPECTED_TS_SRC_COUNT)
  assert_eq(EXPECTED_TS_COUNT, 14)
  assert_eq(EXPECTED_TS_BUILD_COUNT, 7)
  assert_eq(EXPECTED_TS_SRC_COUNT + EXPECTED_TS_BUILD_COUNT, EXPECTED_TS_COUNT)
  let row = match classify_family("asset-ts") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-ts) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_TS_COUNT)
  assert_eq(row.src, EXPECTED_TS_SRC_COUNT)
  assert_eq(row.build, EXPECTED_TS_BUILD_COUNT)
  let mut nonempty = 0
  let mut len_sum = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    if it.text.length() > 0 {
      nonempty += 1
    }
    len_sum += it.text.length()
  }
  assert_eq(nonempty, 7)
  assert_eq(len_sum, 693)
}

///|
test "asset-txt corpus closure 20: src 10 text face (10 nonempty) + build 10 count-only" {
  let items = txt_corpus_items()
  assert_eq(items.length(), EXPECTED_TXT_SRC_COUNT)
  assert_eq(EXPECTED_TXT_COUNT, 20)
  assert_eq(EXPECTED_TXT_BUILD_COUNT, 10)
  assert_eq(
    EXPECTED_TXT_SRC_COUNT + EXPECTED_TXT_BUILD_COUNT,
    EXPECTED_TXT_COUNT,
  )
  let row = match classify_family("asset-txt") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-txt) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_TXT_COUNT)
  assert_eq(row.src, EXPECTED_TXT_SRC_COUNT)
  assert_eq(row.build, EXPECTED_TXT_BUILD_COUNT)
  let mut nonempty = 0
  for it in items {
    assert_eq(sha256_hex(it.text), it.sha256)
    if it.text.length() > 0 {
      nonempty += 1
    }
  }
  assert_eq(nonempty, 10)
}

///|
test "asset-xlsx corpus closure 145: src 75 binary-vector face (75 PK magic anchors, OQ4 full per-file no-sampling) + build 70 count-only" {
  let items = xlsx_binary_corpus_items()
  assert_eq(items.length(), EXPECTED_XLSX_SRC_COUNT)
  assert_eq(EXPECTED_XLSX_COUNT, 145)
  assert_eq(EXPECTED_XLSX_BUILD_COUNT, 70)
  assert_eq(
    EXPECTED_XLSX_SRC_COUNT + EXPECTED_XLSX_BUILD_COUNT,
    EXPECTED_XLSX_COUNT,
  )
  assert_eq(xlsx_corpus_items().length(), 0)
  let row = match classify_family("asset-xlsx") {
    Ok(row) => row
    Err(e) => fail("classify_family(asset-xlsx) failed: " + e)
  }
  assert_eq(row.total, EXPECTED_XLSX_COUNT)
  assert_eq(row.src, EXPECTED_XLSX_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XLSX_BUILD_COUNT)
  for it in items {
    // 登记向量面：sha256 64-hex 格式 + byte_len 冻结 > 0 + PK zip 锚全 75 命中。
    assert_eq(it.sha256.length(), 64)
    assert_true(it.byte_len > 0)
    assert_eq(it.magic4, "504b0304")
  }
}

///|
test "thirteen-family aggregate closure 1427 (src 726 + build 701) + owner-label row identity (fail-closed)" {
  assert_eq(
    EXPECTED_CSS_COUNT +
    EXPECTED_CSV_COUNT +
    EXPECTED_GRAPHQL_COUNT +
    EXPECTED_HTML_COUNT +
    EXPECTED_JAVA_COUNT +
    EXPECTED_JS_COUNT +
    EXPECTED_MD_COUNT +
    EXPECTED_OTHER_COUNT +
    EXPECTED_PROPERTIES_COUNT +
    EXPECTED_SQL_COUNT +
    EXPECTED_TS_COUNT +
    EXPECTED_TXT_COUNT +
    EXPECTED_XLSX_COUNT,
    1427,
  )
  assert_eq(
    EXPECTED_CSS_SRC_COUNT +
    EXPECTED_CSV_SRC_COUNT +
    EXPECTED_GRAPHQL_SRC_COUNT +
    EXPECTED_HTML_SRC_COUNT +
    EXPECTED_JAVA_SRC_COUNT +
    EXPECTED_JS_SRC_COUNT +
    EXPECTED_MD_SRC_COUNT +
    EXPECTED_OTHER_SRC_COUNT +
    EXPECTED_PROPERTIES_SRC_COUNT +
    EXPECTED_SQL_SRC_COUNT +
    EXPECTED_TS_SRC_COUNT +
    EXPECTED_TXT_SRC_COUNT +
    EXPECTED_XLSX_SRC_COUNT,
    726,
  )
  assert_eq(
    EXPECTED_CSS_BUILD_COUNT +
    EXPECTED_CSV_BUILD_COUNT +
    EXPECTED_GRAPHQL_BUILD_COUNT +
    EXPECTED_HTML_BUILD_COUNT +
    EXPECTED_JAVA_BUILD_COUNT +
    EXPECTED_JS_BUILD_COUNT +
    EXPECTED_MD_BUILD_COUNT +
    EXPECTED_OTHER_BUILD_COUNT +
    EXPECTED_PROPERTIES_BUILD_COUNT +
    EXPECTED_SQL_BUILD_COUNT +
    EXPECTED_TS_BUILD_COUNT +
    EXPECTED_TXT_BUILD_COUNT +
    EXPECTED_XLSX_BUILD_COUNT,
    701,
  )
  let rows = [
    ("asset-css", 4, 2, 2),
    ("asset-csv", 10, 5, 5),
    ("asset-graphql", 6, 3, 3),
    ("asset-html", 12, 6, 6),
    ("asset-java", 394, 200, 194),
    ("asset-js", 97, 50, 47),
    ("asset-md", 74, 37, 37),
    ("asset-other", 633, 322, 311),
    ("asset-properties", 2, 1, 1),
    ("asset-sql", 16, 8, 8),
    ("asset-ts", 14, 7, 7),
    ("asset-txt", 20, 10, 10),
    ("asset-xlsx", 145, 75, 70),
  ]
  let mut agg_total = 0
  let mut agg_src = 0
  let mut agg_build = 0
  for r in rows {
    let row = match classify_family(r.0) {
      Ok(row) => row
      Err(e) => fail("classify_family(" + r.0 + ") failed: " + e)
    }
    // owner 标签逐行对账：classes / owner / carrier 三字段全等处置表现值。
    assert_eq(row.classes, ["full-load"])
    assert_eq(row.owner, "nop-model-compat WI17（asset-* 组）")
    assert_eq(row.carrier, "")
    assert_eq(row.total, r.1)
    assert_eq(row.src, r.2)
    assert_eq(row.build, r.3)
    agg_total += row.total
    agg_src += row.src
    agg_build += row.build
  }
  assert_eq(agg_total, 1427)
  assert_eq(agg_src, 726)
  assert_eq(agg_build, 701)
}

///|
test "thirteen-family tamper-red: tampering any family total rejects (closure enforced)" {
  let tampers = [
    ("asset-css", 4),
    ("asset-csv", 10),
    ("asset-graphql", 6),
    ("asset-html", 12),
    ("asset-java", 394),
    ("asset-js", 97),
    ("asset-md", 74),
    ("asset-other", 633),
    ("asset-properties", 2),
    ("asset-sql", 16),
    ("asset-ts", 14),
    ("asset-txt", 20),
    ("asset-xlsx", 145),
  ]
  for t in tampers {
    let bad = model_inventory_text().replace(
      old="\"family\":\"\{t.0}\",\"total\":\{t.1}",
      new="\"family\":\"\{t.0}\",\"total\":\{t.1 - 1}",
    )
    match parse_model_inventory(bad) {
      Ok(_) => fail("tampered \{t.0} total accepted")
      Err(e) => assert_true(e.contains("must equal src"))
    }
  }
}

///|
test "thirteen-family channel: ghost family values fail closed (typed Err, bidirectional with tools-side reconciliation)" {
  for
    f in [
      "asset-css-ghost", "asset-csv-ghost", "asset-graphql-ghost", "asset-html-ghost",
      "asset-java-ghost", "asset-js-ghost", "asset-md-ghost", "asset-other-ghost",
      "asset-properties-ghost", "asset-sql-ghost", "asset-ts-ghost", "asset-txt-ghost",
      "asset-xlsx-ghost", "", "Asset-Css",
    ] {
    match classify_family(f) {
      Ok(_) => fail("unknown family accepted: '" + f + "'")
      Err(e) => assert_true(e.contains("unknown family"))
    }
  }
  match model_inventory_check() {
    Ok(_) => ()
    Err(e) => fail("model_inventory_check failed: " + e)
  }
}

///|
test "thirteen-family parse faces are live: malformed input fails closed (negative red paths, N1)" {
  // graphql：追加非法 token → errors 非空 → 无 AST（fail-closed）。
  let g0 = graphql_corpus_items()[0]
  let bad_g = graphql_corpus_outcome(g0.text + "@@@")
  assert_false(bad_g.ast is Some(_))
  assert_true(bad_g.errors.length() > 0)
  // 空文本 = 空 GDocument（合法空文档面，非负例）——不加断言，避免误钉。
  // csv：列数不一致 → Err（fail-closed，parse_csv 列一致性检查面）。
  match csv_corpus_parse("a,b\nc\n") {
    Ok(_) => fail("malformed csv accepted")
    Err(_) => ()
  }
}

///|
test "thirteen-family sha256 guards are live (tampered corpus text breaks the guard, N4)" {
  let c0 = css_corpus_items()[0]
  assert_false(sha256_hex(c0.text + " ") == c0.sha256)
  let cv0 = csv_corpus_items()[0]
  assert_false(sha256_hex(cv0.text + " ") == cv0.sha256)
  let g0 = graphql_corpus_items()[0]
  assert_false(sha256_hex(g0.text + " ") == g0.sha256)
  let j0 = java_corpus_items()[0]
  assert_false(sha256_hex(j0.text + " ") == j0.sha256)
  let js0 = js_corpus_items()[0]
  assert_false(sha256_hex(js0.text + " ") == js0.sha256)
  let m0 = md_corpus_items()[0]
  assert_false(sha256_hex(m0.text + " ") == m0.sha256)
  let o0 = other_corpus_items()[0]
  assert_false(sha256_hex(o0.text + " ") == o0.sha256)
  let s0 = sql_corpus_items()[0]
  assert_false(sha256_hex(s0.text + " ") == s0.sha256)
  let t0 = ts_corpus_items()[0]
  assert_false(sha256_hex(t0.text + " ") == t0.sha256)
  let tx0 = txt_corpus_items()[0]
  assert_false(sha256_hex(tx0.text + " ") == tx0.sha256)
  let p0 = properties_corpus_items()[0]
  assert_false(sha256_hex(p0.text + " ") == p0.sha256)
}
