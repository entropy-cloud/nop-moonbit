/// nop-compat runner — WI16 四族（mapper / register-model / xdoc / xpt）逐 path
/// 语料 harness（WI11 OA-2，plan
/// docs/plans/nop-model-compat/2026-12-31-15300-wi11-open-audit-findings-fix-plan.md；
/// 处置表 pin 8d1d72abfe…，v1.1.0 镜像 10925 items / 49 families，四族
/// 137 items = src 70 + build 67）。
///
/// 形态沿 WI14/WI15 语料 wbtest 先例：全量遍历嵌入 src 项（零抽样）+
/// inventory sha256 逐位守卫 + 既有 runner XML 良构解析面（xml_corpus_root，
/// 底座 entropy-cloud/nop-serialization/xml，复用不重写）+ `x:schema` 挂载 /
/// 顶层结构形状锚 + EXPECTED_* fail-closed 三方恒等守卫（inventory 声明 ↔
/// runner 处置表行 ↔ 语料实测）+ 篡改/畸形/未知 family 负例探针。
///
/// **诚实披露（强度分层）**：本面 = 声明子集良构解析（XML well-formedness +
/// `x:schema` 可挂载 + 顶层结构形状锚），**不是加载兼容声明**——WI16 P1/P2
/// 裁定原文钉死：「本裁定是支持子集裁定与唯一 carrier 登记，不是加载兼容
/// 声明——这四族的加载兼容声明只能由 owner 计划的 suite 通道 case 证据承载」。
/// OA-9 强度分层披露：良构/挂载/形状锚是外部可观察面在场检查，与「真加载器
/// 逐文件语义校验」不同强度；处置表 class=`full-load` 的语义强度以本头注与
/// 语料数据面头注披露为准（endorsement ≠ semantic recompute）。
///
/// 构建副本（mapper 3 / register-model 52 / xpt 12 / xdoc 0）= registered
/// carrier parity-wi4：生成器逐 path 在盘同 sha 配对背书（67/67，配对背书
/// ≠ 语义 recompute）；本测试面只登记计数（EXPECTED_*_BUILD_COUNT），不做
/// 宿主读取断言（runner 测试铁律：测试本体零宿主读取）。

///|
/// sha256 守卫 live 性探针辅助：语料文本与 inventory sha256 恒等判定。
fn registry_corpus_sha_ok(it : RegistryCorpusItem) -> Bool {
  sha256_hex(it.text) == it.sha256
}

///|
test "registry four-family three-way count identity: 137 items = src 70 + build 67 (inventory row = EXPECTED consts = embedded corpus)" {
  let rows : Array[(String, Int32, Int32, Int32)] = [
    (
      "mapper",
      EXPECTED_MAPPER_COUNT,
      EXPECTED_MAPPER_SRC_COUNT,
      EXPECTED_MAPPER_BUILD_COUNT,
    ),
    (
      "register-model",
      EXPECTED_REGMODEL_COUNT,
      EXPECTED_REGMODEL_SRC_COUNT,
      EXPECTED_REGMODEL_BUILD_COUNT,
    ),
    (
      "xdoc",
      EXPECTED_XDOC_COUNT,
      EXPECTED_XDOC_SRC_COUNT,
      EXPECTED_XDOC_BUILD_COUNT,
    ),
    (
      "xpt",
      EXPECTED_XPT_COUNT,
      EXPECTED_XPT_SRC_COUNT,
      EXPECTED_XPT_BUILD_COUNT,
    ),
  ]
  let mut total = 0
  let mut src_total = 0
  let mut build_total = 0
  for r in rows {
    let row = match classify_family(r.0) {
      Ok(row) => row
      Err(e) => fail("registry family row missing: " + r.0 + " " + e)
    }
    // ① inventory 处置表行（B 面）
    assert_eq(row.total, r.1)
    assert_eq(row.src, r.2)
    assert_eq(row.build, r.3)
    // ② EXPECTED 常量恒等 + ③ 语料实测（C 面）
    assert_eq(r.2 + r.3, r.1)
    total = total + r.1
    src_total = src_total + r.2
    build_total = build_total + r.3
  }
  assert_eq(total, 137)
  assert_eq(src_total, EXPECTED_REGISTRY_SRC_TOTAL)
  assert_eq(build_total, registry_expected_build_aggregate())
  // 聚合常量三方恒等
  assert_eq(EXPECTED_REGISTRY_SRC_TOTAL, 70)
  assert_eq(EXPECTED_REGISTRY_BUILD_PAIRED, 67)
  // 语料数组逐族 = src 常量（零抽样全量嵌入）
  assert_eq(mapper_corpus_items().length(), EXPECTED_MAPPER_SRC_COUNT)
  assert_eq(regmodel_corpus_items().length(), EXPECTED_REGMODEL_SRC_COUNT)
  assert_eq(xdoc_corpus_items().length(), EXPECTED_XDOC_SRC_COUNT)
  assert_eq(xpt_corpus_items().length(), EXPECTED_XPT_SRC_COUNT)
}

///|
/// 聚合构建副本数（四族 build 常量之和 = 67）。
fn registry_expected_build_aggregate() -> Int32 {
  EXPECTED_MAPPER_BUILD_COUNT +
  EXPECTED_REGMODEL_BUILD_COUNT +
  EXPECTED_XDOC_BUILD_COUNT +
  EXPECTED_XPT_BUILD_COUNT
}

///|
test "registry src 70 full corpus: sha256 guard + well-formed parse 69 green + 1 doctype fail-closed negative + x:schema mount + top-level shape anchors (zero sampling)" {
  let all : Array[RegistryCorpusItem] = []
  for it in mapper_corpus_items() {
    all.push(it)
  }
  for it in regmodel_corpus_items() {
    all.push(it)
  }
  for it in xdoc_corpus_items() {
    all.push(it)
  }
  for it in xpt_corpus_items() {
    all.push(it)
  }
  assert_eq(all.length(), 70)
  let roots : Map[String, Int32] = Map([])
  let mut with_schema = 0
  let mut no_schema = 0
  let mut green = 0
  let negatives : Array[String] = []
  for it in all {
    // ① sha256 守卫（byte-fidelity carrier）
    assert_true(registry_corpus_sha_ok(it))
    // ② 良构 XML 解析（fail-closed；既有 runner XML 解析面；不支持项 =
    // 逐件唯一 carrier 负锚，不降级 skip、不冒充绿）
    let root = match xml_corpus_root(it.text) {
      Some(r) => r
      None => {
        negatives.push(it.rel_path)
        continue
      }
    }
    bump(roots, root.tag)
    // ③ `x:schema` 挂载：声明时非空；顶层结构 = 根元素在场（形状锚）
    match root.attrs.get("x:schema") {
      Some(s) => {
        assert_false(s.is_empty())
        with_schema = with_schema + 1
      }
      None => no_schema = no_schema + 1
    }
    green = green + 1
  }
  // 实测锚（WI11 executor 执行期 live 亲测，pin 8d1d72abfe…；nopDir HEAD
  // cc59fa9a 漂移对账归属 parity-wi4，四族 src 字节零漂移）：69/70 良构 +
  // 全部带非空 `x:schema`；恰 1 件 fail-closed 负锚（唯一 carrier =
  // `mapper:nop/spring/mapper/_gen/_SysUser.mapper.xml:doctype-unsupported`
  // ——文件含 mybatis `<!DOCTYPE mapper …>` 声明，port XML 解析面显式拒绝，
  // 诚实负锚非 Nop 边界主张）；根元素种 mapper 2 / model 53 / example 2 /
  // workbook 12（path 清单权威 = WI16 P1/P2 裁定表）。
  assert_eq(green, 69)
  assert_eq(with_schema, 69)
  assert_eq(no_schema, 0)
  assert_eq(negatives.length(), 1)
  assert_eq(negatives[0], "nop/spring/mapper/_gen/_SysUser.mapper.xml")
  assert_eq(roots.get("mapper").unwrap_or(0), 2)
  assert_eq(roots.get("model").unwrap_or(0), 53)
  assert_eq(roots.get("example").unwrap_or(0), 2)
  assert_eq(roots.get("workbook").unwrap_or(0), 12)
  assert_eq(
    roots.get("mapper").unwrap_or(0) +
    roots.get("model").unwrap_or(0) +
    roots.get("example").unwrap_or(0) +
    roots.get("workbook").unwrap_or(0),
    69,
  )
}

///|
test "registry build copies are registered carriers: count-only, generator-time on-disk same-sha pairing (67/67)" {
  // 配对背书在生成期完成（_tmp/gen-registry-corpus.mjs 实测：mapper 3/3 +
  // register-model 52/52 + xpt 12/12 + xdoc 0/0，盘上 sha256 与 src 项恒等）；
  // 测试面零宿主读取，只冻结计数锚。
  assert_eq(
    EXPECTED_REGISTRY_BUILD_PAIRED,
    EXPECTED_MAPPER_BUILD_COUNT +
    EXPECTED_REGMODEL_BUILD_COUNT +
    EXPECTED_XDOC_BUILD_COUNT +
    EXPECTED_XPT_BUILD_COUNT,
  )
  assert_eq(EXPECTED_MAPPER_BUILD_COUNT, 3)
  assert_eq(EXPECTED_REGMODEL_BUILD_COUNT, 52)
  assert_eq(EXPECTED_XDOC_BUILD_COUNT, 0)
  assert_eq(EXPECTED_XPT_BUILD_COUNT, 12)
}

///|
test "registry fail-closed negatives: tampered text breaks sha guard, malformed XML parses to None, unknown family is typed Err" {
  // ① 篡改负例：sha256 守卫 live（改一字节即红）
  let item = mapper_corpus_items()[0]
  assert_true(registry_corpus_sha_ok(item))
  let tampered : RegistryCorpusItem = { ..item, text: item.text + " ", }
  assert_false(registry_corpus_sha_ok(tampered))
  // ② 畸形 XML：fail-closed None（不降级 skip）
  assert_true(xml_corpus_root("<broken>") is None)
  // ③ 未知 family：typed Err（fail-closed 裁定 ⑤）
  assert_true(classify_family("no-such-family") is Err(_))
}
