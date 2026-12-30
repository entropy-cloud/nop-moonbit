/// WI7 gen 通道面契约向量：4 份冻结 case 形内联镜像（oracle 实测
/// 2026-12-30 逐字节命中 expected，owner doc §11.1）+ 通道边界面
/// （复制/@忽略/空产物删除/.xrun 丢弃与拒绝/include 缺失/循环）。
/// 证据等级：`[V]` = Nop oracle probe 逐字节命中；`[S]` = Nop 实名锚。

///|
/// 冻结 `render-text-loop` 形镜像 [V]：c:include + c:for → `a1a2`
/// 无 prolog；tpl-text.xpl 逐字节复制。
test "gen channel: frozen render-text-loop shape" {
  let files : Map[String, String] = Map::from_array([
    ("render.xgen", "<c:include src=\"tpl-text.xpl\"/>"),
    ("tpl-text.xpl", "<c:for var='v' items='${[1,2]}'>a${v}</c:for>\n"),
  ])
  let scope = @exec.Scope::root()
  let out = match @gen.render_gen_dir(files, scope) {
    Ok(o) => o
    Err(f) => abort("unexpected failure: \{f.0}")
  }
  assert_eq(out.length(), 2)
  assert_eq(out[0].file, "render")
  assert_eq(out[0].text, "a1a2")
  assert_false(out[0].copied)
  assert_eq(out[1].file, "tpl-text.xpl")
  assert_eq(out[1].text, "<c:for var='v' items='${[1,2]}'>a${v}</c:for>\n")
  assert_true(out[1].copied)
}

///|
/// 冻结 `render-xml-interp` 形镜像 [V]：element 输出 → prolog + 属性
/// 插值（sha256 断言在 runner adapter 向量层——本面钉文本形）。
test "gen channel: frozen render-xml-interp shape" {
  let files : Map[String, String] = Map::from_array([
    ("render.xgen", "<c:include src=\"tpl-xml.xpl\"/>"),
    ("tpl-xml.xpl", "<div a='1' b='${2+3}'>x</div>\n"),
  ])
  let scope = @exec.Scope::root()
  let out = match @gen.render_gen_dir(files, scope) {
    Ok(o) => o
    Err(f) => abort("unexpected failure: \{f.0}")
  }
  assert_eq(out.length(), 2)
  assert_eq(
    out[0].text,
    "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<div a=\"1\" b=\"5\">x</div>",
  )
  assert_eq(out[1].text, "<div a='1' b='${2+3}'>x</div>\n")
  assert_true(out[1].copied)
}

///|
/// 冻结 `render-error-bad-template` 形镜像 [V]：未知 c: 标签 →
/// PUnsupportedTag（D-6a 源；映射码在 adapter 层断言）。
test "gen channel: frozen unknown-tag reject shape" {
  let files : Map[String, String] = Map::from_array([
    ("render.xgen", "<c:this-tag-does-not-exist/>"),
  ])
  let scope = @exec.Scope::root()
  let result = @gen.render_gen_dir(files, scope)
  match result {
    Ok(_) => abort("unknown tag must fail loud")
    Err((f, GTemplate(_, @parse.PUnsupportedTag(_)))) =>
      assert_eq(f, "render.xgen")
    Err(_) => abort("wrong failure class")
  }
}

///|
/// 冻结 `render-undefined-function` 形镜像 [V]：未注册函数调用 →
/// PEval（内含 EBadCallTarget 前缀，D-6b 源）。
test "gen channel: frozen undefined-function reject shape" {
  let files : Map[String, String] = Map::from_array([
    ("render.xgen", "<out>total=${unknownFnXyz(1)}</out>"),
  ])
  let scope = @exec.Scope::root()
  match @gen.render_gen_dir(files, scope) {
    Ok(_) => abort("undefined function must fail loud")
    Err((f, GTemplate(_, @parse.PEval(msg)))) => {
      assert_eq(f, "render.xgen")
      // D-6b 识别前缀：EBadCallTarget（expr.mbt ECall 内置表外）。
      assert_true(msg.contains("EBadCallTarget"))
    }
    Err(_) => abort("wrong failure class")
  }
}

///|
/// 边界 [V]（edges probe 2026-12-30）：`.txt` 复制、`@` 忽略、空产物
/// 删除、`.xrun` 执行无产物。
test "gen channel: copy / @ignore / empty-delete / xrun-discard" {
  let files : Map[String, String] = Map::from_array([
    ("empty.xgen", "<c:out value=\"${''}\"/>"),
    ("@skipme.txt", "ignored-bytes"),
    ("plain.txt", "plain-bytes"),
    ("init-run.xrun", "<c:unit><c:var name=\"x\" value=\"${1}\"/></c:unit>"),
  ])
  let scope = @exec.Scope::root()
  let out = match @gen.render_gen_dir(files, scope) {
    Ok(o) => o
    Err(f) => abort("unexpected failure: \{f.0}")
  }
  // empty.xgen 产物已删；@skipme 忽略；xrun 无产物；仅 plain.txt 复制件。
  assert_eq(out.length(), 1)
  assert_eq(out[0].file, "plain.txt")
  assert_eq(out[0].text, "plain-bytes")
  assert_true(out[0].copied)
}

///|
/// 边界 [V]：`.xrun` 内文本输出 → GXrunOutput（not-allow-output 面）。
test "gen channel: xrun text output rejects" {
  let files : Map[String, String] = Map::from_array([
    ("run.xrun", "<c:unit><c:for var='v' items='${[1]}'>r${v}</c:for></c:unit>"),
  ])
  let scope = @exec.Scope::root()
  match @gen.render_gen_dir(files, scope) {
    Ok(_) => abort("xrun text output must reject")
    Err((f, GXrunOutput(_))) => assert_eq(f, "run.xrun")
    Err(_) => abort("wrong failure class")
  }
}

///|
/// 边界：include 目标缺失 / 循环包含 → GInclude fail-loud。
test "gen channel: include gaps fail loud" {
  let missing : Map[String, String] = Map::from_array([
    ("render.xgen", "<c:include src=\"ghost.xpl\"/>"),
  ])
  match @gen.render_gen_dir(missing, @exec.Scope::root()) {
    Ok(_) => abort("missing include must fail loud")
    Err((f, GInclude(_, _))) => assert_eq(f, "ghost.xpl")
    Err(_) => abort("wrong failure class")
  }
  let cyclic : Map[String, String] = Map::from_array([
    ("a.xgen", "<c:include src=\"b.xgen\"/>"),
    ("b.xgen", "<c:include src=\"a.xgen\"/>"),
  ])
  match @gen.render_gen_dir(cyclic, @exec.Scope::root()) {
    Ok(_) => abort("cyclic include must fail loud")
    Err((_, GInclude(_, _))) => ()
    Err(_) => abort("wrong failure class")
  }
}

///|
/// gen_target_name：仅剥 `.xgen` 后缀（processTpl [S]）。
test "gen channel: target-name strip rule" {
  assert_eq(@gen.gen_target_name("render.xgen"), "render")
  assert_eq(@gen.gen_target_name("init-run.xrun"), "init-run.xrun")
  assert_eq(@gen.gen_target_name("plain.txt"), "plain.txt")
}
