/// WI7 `dsl:xpl` adapter 契约向量：4 冻结 case 形内联镜像（oracle 实测
/// 2026-12-30 逐字节命中 expected，owner doc §11.1）+ 信封/D-6 映射/
/// scope 注入正例对照 + 显式拒绝形覆盖。证据等级：[V]/[S]/[U] 同 owner
/// doc §11。

///|
/// 冻结 `dsl:xpl#render-text-loop` 形镜像 [V]：exit 0、2 产物、sha256 +
/// text 逐字节（expected/render-result.json 钉值）。
test "xpl.render: frozen render-text-loop shape" {
  let files : Map[String, String] = Map::from_array([
    ("model/prompts.xdef", "<prompts/>"),
    ("tpl/tpl-text.xpl", "<c:for var='v' items='${[1,2]}'>a${v}</c:for>\n"),
    ("tpl/render.xgen", "<c:include src=\"tpl-text.xpl\"/>"),
  ])
  let params : Json = @json.parse(
    "{\"files\":[\"model/prompts.xdef\",\"tpl/tpl-text.xpl\",\"tpl/render.xgen\"],\"template\":\"out=/tpl\"}",
  )
  let out = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let j = out.body
  assert_json_num(j, "/exitCode", 0.0)
  assert_eq(json_array_len(j, "/outputs"), 2)
  assert_eq(json_array_len(j, "/errorCodes"), 0)
  assert_json_str(j, "/outputs/0/file", "out/render")
  assert_json_str(j, "/outputs/0/text", "a1a2")
  assert_json_str(
    j, "/outputs/0/sha256", "709c9c22a96505f3d247d7bf181d01be47917bb60c0c93aa25efe7a8b77b05bc",
  )
  assert_json_str(j, "/outputs/1/file", "out/tpl-text.xpl")
  assert_json_str(
    j, "/outputs/1/sha256", "99585c11cbef8ad2cf7380fd6138a1e18df3a99322b2d7f317e0000b28e4039f",
  )
}

///|
/// 冻结 `dsl:xpl#render-xml-interp` 形镜像 [V]：element 输出 prolog +
/// 属性插值，sha256 钉字节。
test "xpl.render: frozen render-xml-interp shape" {
  let files : Map[String, String] = Map::from_array([
    ("model/prompts.xdef", "<prompts/>"),
    ("tpl/tpl-xml.xpl", "<div a='1' b='${2+3}'>x</div>\n"),
    ("tpl/render.xgen", "<c:include src=\"tpl-xml.xpl\"/>"),
  ])
  let params : Json = @json.parse(
    "{\"files\":[\"model/prompts.xdef\",\"tpl/tpl-xml.xpl\",\"tpl/render.xgen\"],\"template\":\"out=/tpl\"}",
  )
  let out = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let j = out.body
  assert_eq(json_pointer_get(j, "/exitCode"), Json::number(0.0))
  assert_eq(json_array_len(j, "/outputs"), 2)
  assert_json_str(
    j, "/outputs/0/text", "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<div a=\"1\" b=\"5\">x</div>",
  )
  assert_json_str(
    j, "/outputs/0/sha256", "527419cfed044082c43404befbe71682df76d8635cabc0e49507a894617b874e",
  )
  assert_json_str(
    j, "/outputs/1/sha256", "a81d3907e567f3dca9a52f7806e6f2ef499807b41ce21df79ee2cc01f50d5f8c",
  )
}

///|
/// 冻结 `dsl:xpl#render-error-bad-template` 形镜像 [V]：exit 1 +
/// `not-allow-unknown-tag` + 0 产物（D-6a 映射仅在 PUnsupportedTag 类）。
test "xpl.render: frozen bad-template reject shape" {
  let files : Map[String, String] = Map::from_array([
    ("model/prompts.xdef", "<prompts/>"),
    ("tpl/render.xgen", "<c:this-tag-does-not-exist/>"),
  ])
  let params : Json = @json.parse(
    "{\"files\":[\"model/prompts.xdef\",\"tpl/render.xgen\"],\"template\":\"out=/tpl\"}",
  )
  let out = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let j = out.body
  assert_eq(json_pointer_get(j, "/exitCode"), Json::number(1.0))
  assert_eq(json_array_len(j, "/outputs"), 0)
  assert_eq(json_array_len(j, "/errorCodes"), 1)
  assert_json_str(j, "/errorCodes/0", xpl_err_not_allow_unknown_tag())
}

///|
/// 冻结 `dsl:xpl#render-undefined-function` 形镜像 [V]：exit 1 +
/// `scope-var-is-undefined` + 0 产物（D-6b 映射仅在 EBadCallTarget 类）。
test "xpl.render: frozen undefined-function reject shape" {
  let files : Map[String, String] = Map::from_array([
    ("model/prompts.xdef", "<prompts/>"),
    ("tpl/render.xgen", "<out>total=${unknownFnXyz(1)}</out>"),
  ])
  let params : Json = @json.parse(
    "{\"files\":[\"model/prompts.xdef\",\"tpl/render.xgen\"],\"template\":\"out=/tpl\"}",
  )
  let out = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let j = out.body
  assert_eq(json_pointer_get(j, "/exitCode"), Json::number(1.0))
  assert_eq(json_array_len(j, "/outputs"), 0)
  assert_json_str(j, "/errorCodes/0", xpl_err_scope_var_is_undefined())
}

///|
/// D-6d 负例对照：非 EBadCallTarget 的 PEval（除零 EDivZero）→ exit 1
/// 无映射码（fail-loud errorCodes []，不发明码）。
test "xpl.render: unmapped eval failure carries no code" {
  let files : Map[String, String] = Map::from_array([
    ("tpl/render.xgen", "<out>${1/0}</out>"),
  ])
  let params : Json = @json.parse(
    "{\"files\":[\"tpl/render.xgen\"],\"template\":\"out=/tpl\"}",
  )
  let out = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let j = out.body
  assert_eq(json_pointer_get(j, "/exitCode"), Json::number(1.0))
  assert_eq(json_array_len(j, "/errorCodes"), 0)
  assert_eq(json_array_len(j, "/outputs"), 0)
}

///|
/// 通道边界面 [V]（edges probe 2026-12-30）：`.xrun` 执行无产物 +
/// `.xrun` 文本输出 → D-6c `not-allow-output`；空产物删除 + `@` 忽略 +
/// 任意后缀逐字节复制。
test "xpl.render: channel edges (xrun/empty/@/copy)" {
  let files : Map[String, String] = Map::from_array([
    ("tpl/empty.xgen", "<c:out value=\"${''}\"/>"),
    ("tpl/@skipme.txt", "ignored-bytes"),
    ("tpl/plain.txt", "plain-bytes"),
    ("tpl/init-run.xrun", "<c:unit><c:var name=\"x\" value=\"${1}\"/></c:unit>"),
    (
      "tpl/run-out.xrun", "<c:unit><c:for var='v' items='${[1]}'>r${v}</c:for></c:unit>",
    ),
  ])
  let params : Json = @json.parse(
    "{\"files\":[\"tpl/empty.xgen\",\"tpl/@skipme.txt\",\"tpl/plain.txt\",\"tpl/init-run.xrun\",\"tpl/run-out.xrun\"],\"template\":\"out=/tpl\"}",
  )
  // 文本输出 .xrun 在目录内 → 整通道显式拒绝（D-6c）。
  let out = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let j = out.body
  assert_eq(json_pointer_get(j, "/exitCode"), Json::number(1.0))
  assert_json_str(j, "/errorCodes/0", xpl_err_not_allow_output())
  assert_eq(json_array_len(j, "/outputs"), 0)
  // 无 .xrun 文本输出的目录：empty 删、@ 忽略、xrun 无产物、plain.txt 复制。
  let files2 : Map[String, String] = Map::from_array([
    ("tpl/empty.xgen", "<c:out value=\"${''}\"/>"),
    ("tpl/@skipme.txt", "ignored-bytes"),
    ("tpl/plain.txt", "plain-bytes"),
    ("tpl/init-run.xrun", "<c:unit><c:var name=\"x\" value=\"${1}\"/></c:unit>"),
  ])
  let params2 : Json = @json.parse(
    "{\"files\":[\"tpl/empty.xgen\",\"tpl/@skipme.txt\",\"tpl/plain.txt\",\"tpl/init-run.xrun\"],\"template\":\"out=/tpl\"}",
  )
  let out2 = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params: params2,
      files: files2,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let j2 = out2.body
  assert_eq(json_pointer_get(j2, "/exitCode"), Json::number(0.0))
  assert_eq(json_array_len(j2, "/outputs"), 1)
  assert_json_str(j2, "/outputs/0/file", "out/plain.txt")
  assert_json_str(j2, "/outputs/0/text", "plain-bytes")
  assert_json_str(j2, "/outputs/0/sha256", sha256_hex("plain-bytes"))
}

///|
/// scope 注入等价 [V]（Nop probe `-P` 胜 `-i`，2026-12-30）：out 模板
/// 引用变量，-P 覆盖 -i。
test "xpl.render: -P wins over -i scope injection" {
  let files : Map[String, String] = Map::from_array([
    ("tpl/who.xgen", "<out>${who}</out>"),
  ])
  let params : Json = @json.parse(
    "{\"files\":[\"tpl/who.xgen\"],\"template\":\"out=/tpl\",\"input\":{\"who\":\"from-input\"},\"pairs\":{\"who\":\"from-pair\"}}",
  )
  let out = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  let j = out.body
  assert_eq(json_pointer_get(j, "/exitCode"), Json::number(0.0))
  assert_json_str(
    j, "/outputs/0/text", "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<out>from-pair</out>",
  )
  // 仅 -i：无 pairs 覆盖。
  let params2 : Json = @json.parse(
    "{\"files\":[\"tpl/who.xgen\"],\"template\":\"out=/tpl\",\"input\":{\"who\":\"from-input\"}}",
  )
  let out2 = match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params: params2,
      files,
    }) {
    Ok(o) => o
    Err(e) => abort("unexpected driver error: \{e}")
  }
  assert_json_str(
    out2.body,
    "/outputs/0/text",
    "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<out>from-input</out>",
  )
}

///|
/// supports 边界：仅 dsl/xpl/xpl.render；其他 action 类型化拒绝。
test "xpl.render: supports boundary" {
  assert_true(Driver::supports(xpl_render_driver(), "dsl", "xpl", "xpl.render"))
  assert_false(
    Driver::supports(xpl_render_driver(), "dsl", "xpl", "xlang.validate"),
  )
  assert_false(
    Driver::supports(xpl_render_driver(), "dsl", "xlang", "xpl.render"),
  )
  let params : Json = @json.parse("{}")
  match
    dispatch(xpl_render_driver(), {
      surface: "dsl",
      feature: "xpl",
      action: "xpl.render",
      params,
      files: Map::from_array([]),
    }) {
    Ok(_) => abort("missing template must be a typed error")
    Err(_) => ()
  }
}

///|
/// 注册面：dsl:xpl 为 suite.json 已声明契约，注册成功；双注册拒绝
/// （INV-WI1-R1/R2）。
test "xpl.render: registry registration" {
  let registry = DriverRegistry::new()
  let suite = match parse_suite(pinned_suite_json()) {
    Ok(s) => s
    Err(e) => abort("fixture suite parse failed: \{e}")
  }
  match registry.declare_contracts(suite) {
    Ok(_) => ()
    Err(e) => abort("declare: \{e}")
  }
  match registry.register("dsl", "xpl", xpl_render_driver()) {
    Ok(_) => ()
    Err(e) => abort("register dsl:xpl: \{e}")
  }
  match registry.register("dsl", "xpl", xpl_render_driver()) {
    Ok(_) => abort("double registration must fail")
    Err(_) => ()
  }
}

///|
/// test helpers（json pointer 断言最小面——比较语义仍归 runner core）。
fn json_pointer_get(j : Json, pointer : String) -> Json {
  match resolve_pointer(j, pointer) {
    Ok(Found(v)) => v
    _ => Json::null()
  }
}

///|
fn json_array_len(j : Json, pointer : String) -> Int32 {
  match resolve_pointer(j, pointer) {
    Ok(Found(Json::Array(items))) => items.length()
    _ => -1
  }
}

///|
fn assert_json_str(j : Json, pointer : String, expected : String) -> Unit raise {
  assert_eq(json_pointer_get(j, pointer), Json::string(expected))
}

///|
fn assert_json_num(j : Json, pointer : String, expected : Double) -> Unit raise {
  assert_eq(json_pointer_get(j, pointer), Json::number(expected))
}
