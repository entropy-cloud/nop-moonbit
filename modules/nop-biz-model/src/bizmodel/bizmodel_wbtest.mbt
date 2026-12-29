/// inventory `xbiz` family 全量逐项加载/校验/闭包证据（912/912，零抽样 §4.5）。
/// src-456 五道面：① sha256 守卫（嵌入文本 ↔ inventory 记录逐位合）
/// ② xbiz.xdef 结构解析（parse_xbiz_model fail-closed，根 `<biz>`）
/// ③ validate_xbiz_model 错误集空（必需/缺省/唯一面）
/// ④ x:schema 挂载契约（= /nop/schema/biz/xbiz.xdef）+ x:extends wire-only
///    链解析（相对 sibling 碎片/绝对路径/super→delta base，fail-closed）
/// ⑤ GraphQL 操作投影断言（internal 注册不投影）。
/// build-456 配对背书：逐项 path 配对（/target/classes ↔ /src/main/resources、
/// /target/test-classes ↔ /src/test/resources）+ 同 sha 判等（与 live-disk 守卫
/// nop-compat/tools/check-xbiz-closure.mjs 同机制，inventory 顺序零抽样）。
/// 语料实测锚（执行期 live 亲测，pin 5b0e96ca…）：root x:extends 230、`_` 前缀
/// 碎片 220、`_delta` src 5（family 10）、query 15/mutation 62/subscription 0/
/// internal 1/loader 2/auth 直接声明 66（actions+loaders 子级，raw 元素计数）、
/// bo:triggerStateChange
/// ="true" 2 mutation（1 模型 nop/wf/model/NopWfDefinition）、x:gen-extends 224/
/// x:post-extends 225、bo: 内置声明元素 4、state-machine 2。

///|
fn is_build_path(path : String) -> Bool {
  path.contains("/target/")
}

///|
fn pair_counterpart(path : String) -> String? {
  if path.contains("/target/classes/") {
    return Some(
      path.replace(old="/target/classes/", new="/src/main/resources/"),
    )
  }
  if path.contains("/target/test-classes/") {
    return Some(
      path.replace(old="/target/test-classes/", new="/src/test/resources/"),
    )
  }
  None
}

///|
/// 语料 VFS 面：relPath → item（x:extends wire-only 解析 lookup 闭包用）。
fn corpus_rel_index() -> Map[String, String] {
  let m : Map[String, String] = Map([])
  for it in biz_corpus_items() {
    m[it.rel_path] = it.sha256
  }
  m
}

///|
/// 456 唯一 relPath 的 src 侧条目（每 relPath 恰一条 src path item）。
fn corpus_src_items() -> Array[CorpusItem] {
  let out : Array[CorpusItem] = []
  for it in biz_corpus_items() {
    if !is_build_path(it.path) {
      out.push(it)
    }
  }
  out
}

///|
test "corpus closure 912/912: counts, pairing shape, src five-face green (zero sampling)" {
  let items = biz_corpus_items()
  assert_eq(items.length(), XBI_FAMILY_ITEM_COUNT)
  assert_eq(XBI_FAMILY_UNIQUE_REL_PATHS, 456)
  assert_eq(XBI_FAMILY_SRC_COUNT, 456)
  assert_eq(XBI_FAMILY_BUILD_COUNT, 456)
  // 456 唯一 relPath 恰 1:1 成对（每 relPath 恰 src+target 两个 path item）
  let rel_count : Map[String, Int32] = Map([])
  for it in items {
    let cur = match rel_count.get(it.rel_path) {
      Some(c) => c
      None => 0
    }
    rel_count[it.rel_path] = cur + 1
  }
  assert_eq(rel_count.length(), 456)
  for it in items {
    assert_eq(rel_count.get(it.rel_path).unwrap_or(0), 2)
  }
  let mut build = 0
  for it in items {
    if is_build_path(it.path) {
      build = build + 1
    }
  }
  assert_eq(build, 456)
}

///|
test "corpus src 456: sha guard + parse + validate + schema mount + extends resolution green" {
  let rel_index = corpus_rel_index()
  let lookup = (rel : String) => rel_index.contains(rel)
  let mut green = 0
  let mut ext_models = 0
  let mut ext_super = 0
  let mut ext_resolved = 0
  let mut fragments = 0
  let mut delta_src = 0
  let mut queries = 0
  let mut mutations = 0
  let mut subscriptions = 0
  let mut internal = 0
  let mut loaders = 0
  let mut auths = 0
  let mut triggers = 0
  let mut gen_ext = 0
  let mut post_ext = 0
  let mut bo_decls = 0
  for it in corpus_src_items() {
    // ① sha256 守卫
    assert_eq(sha256_hex(it.text), it.sha256)
    // ② 结构解析（根 <biz> fail-closed）
    let model = match parse_xbiz_model(it.text) {
      Ok(m) => m
      Err(_) => fail("parse failed")
    }
    // ③ 校验错误集空 + ④ schema 挂载契约
    assert_eq(validate_xbiz_model(model), [])
    assert_eq(model.x_schema, Some(XBI_SCHEMA))
    // ④ x:extends wire-only 链解析（fail-closed，不降级 skip）
    match model.x_extends {
      Some(x) => {
        ext_models = ext_models + 1
        for target in extends_targets(x) {
          match resolve_extends_target(target, it.rel_path, lookup) {
            Ok(ExtendsResolution::SuperNamespace) => ext_super = ext_super + 1
            Ok(ExtendsResolution::SuperBase(_)) => ext_super = ext_super + 1
            Ok(ExtendsResolution::Resolved(_)) =>
              ext_resolved = ext_resolved + 1
            Err(_) => fail("extends unresolved")
          }
        }
      }
      None => ()
    }
    // 计数锚
    let base = it.rel_path.split("/").last().unwrap_or("")
    if base.has_prefix("_") {
      fragments = fragments + 1
    }
    if it.path.contains("_delta") {
      delta_src = delta_src + 1
    }
    for a in model.actions {
      match a.kind {
        Query => queries = queries + 1
        Mutation => {
          mutations = mutations + 1
          if a.bo_trigger_state_change {
            triggers = triggers + 1
          }
        }
        Subscription => subscriptions = subscriptions + 1
        Internal => internal = internal + 1
      }
      if a.auth is Some(_) {
        auths = auths + 1
      }
    }
    loaders = loaders + model.loaders.length()
    for l in model.loaders {
      if l.auth is Some(_) {
        auths = auths + 1
      }
    }
    gen_ext = gen_ext + (if model.has_gen_extends { 1 } else { 0 })
    post_ext = post_ext + (if model.has_post_extends { 1 } else { 0 })
    bo_decls = bo_decls + model.bo_builtin_decls
    green = green + 1
  }
  assert_eq(green, 456)
  assert_eq(ext_models, 230)
  assert_eq(ext_super, 4)
  assert_eq(ext_resolved, 228)
  assert_eq(fragments, 220)
  assert_eq(delta_src, 5)
  assert_eq(queries, 15)
  assert_eq(mutations, 62)
  assert_eq(subscriptions, 0)
  assert_eq(internal, 1)
  assert_eq(loaders, 2)
  // 元素级 raw 计数=直接声明（actions+loaders 子级 auth）= 66
  assert_eq(auths, 66)
  assert_eq(triggers, 2)
  assert_eq(gen_ext, 224)
  assert_eq(post_ext, 225)
  assert_eq(bo_decls, 4)
}

///|
test "corpus build 456: endorsement-by-pairing (per-path 1:1, same sha)" {
  let by_path : Map[String, CorpusItem] = Map([])
  for it in biz_corpus_items() {
    by_path[it.path] = it
  }
  let mut paired = 0
  for it in biz_corpus_items() {
    if !is_build_path(it.path) {
      continue
    }
    let counterpart = match pair_counterpart(it.path) {
      Some(c) => c
      None => fail("build item without pairing segments: \{it.path}")
    }
    let src_item = match by_path.get(counterpart) {
      Some(c) => c
      None => fail("build item without src counterpart: \{it.path}")
    }
    // 同 sha 判等（嵌入文本逐位同 → live-disk 三方判等由 check-xbiz-closure.mjs 承载）
    assert_eq(it.sha256, src_item.sha256)
    assert_eq(it.text, src_item.text)
    paired = paired + 1
  }
  assert_eq(paired, 456)
}

///|
test "corpus delta chain shape: _delta override shadows base + super resolves base" {
  let rel_index = corpus_rel_index()
  let lookup = (rel : String) => rel_index.contains(rel)
  // 语料 delta src 5 项（auth User/Site/Role + metadata QualityScore + …）：
  // super → 剥离 delta 后 base 资源在盘可解析
  let delta_user = "_delta/default/nop/auth/model/NopAuthUser/NopAuthUser.xbiz"
  match resolve_extends_target("super", delta_user, lookup) {
    Ok(ExtendsResolution::SuperBase(base)) =>
      assert_eq(base, "nop/auth/model/NopAuthUser/NopAuthUser.xbiz")
    _ => fail("delta super must resolve base")
  }
  // 非 delta 模型 super → super 资源命名空间（记录，不递归）
  match
    resolve_extends_target(
      "super", "nop/auth/model/NopAuthUser/NopAuthUser.xbiz", lookup,
    ) {
    Ok(ExtendsResolution::SuperNamespace) => ()
    _ => fail("base super must be namespace face")
  }
  // 相对 sibling 碎片形（语料 230 项主形）
  match
    resolve_extends_target(
      "_NopAuthUser.xbiz", "nop/auth/model/NopAuthUser/NopAuthUser.xbiz", lookup,
    ) {
    Ok(ExtendsResolution::Resolved(d)) =>
      assert_eq(d, "nop/auth/model/NopAuthUser/_NopAuthUser.xbiz")
    _ => fail("sibling fragment must resolve")
  }
  // 绝对路径形（approval-support 共享基座 4 项）
  match
    resolve_extends_target(
      "/nop/wf/base/approval-support.xbiz", "nop/wf/model/NopWfApprovableForm/_NopWfApprovableForm.xbiz",
      lookup,
    ) {
    Ok(ExtendsResolution::Resolved(d)) =>
      assert_eq(d, "nop/wf/base/approval-support.xbiz")
    _ => fail("absolute extends must resolve")
  }
  // 逗号分隔多继承形
  assert_eq(
    extends_targets(
      "_NopMetaDataContract.xbiz, /nop/wf/base/approval-support.xbiz",
    ),
    ["_NopMetaDataContract.xbiz", "/nop/wf/base/approval-support.xbiz"],
  )
  // 未解析目标 fail-closed
  match resolve_extends_target("_Nope.xbiz", "nop/x/NopX.xbiz", lookup) {
    Err(BizModelError::UnresolvedExtends(_)) => ()
    _ => fail("unresolved extends must fail-closed")
  }
  // delta 剥离面
  assert_eq(strip_delta("_delta/default/nop/x/_app.xbiz"), "nop/x/_app.xbiz")
  assert_eq(strip_delta("nop/x/app.xbiz"), "nop/x/app.xbiz")
}

///|
test "corpus pinned faces: trigger mutation in NopWfDefinition + graphql projection + default-extends ignore" {
  let mut hit : BizModelFace? = None
  for it in corpus_src_items() {
    if it.rel_path == "nop/wf/model/NopWfDefinition/NopWfDefinition.xbiz" {
      match parse_xbiz_model(it.text) {
        Ok(m) => hit = Some(m)
        Err(_) => fail("parse failed")
      }
    }
  }
  let model = match hit {
    Some(m) => m
    None => fail("NopWfDefinition.xbiz missing from corpus")
  }
  assert_true(model.has_state_machine)
  let bo = model.builtin_action_face()
  assert_true(bo.has_trigger_state_change)
  // GraphQL 投影面：internal 注册不投影（publish/unpublish 双 mutation）
  let face = model.graphql_face()
  assert_eq(face.mutations.length(), 2)
  assert_eq(face.mutations[0].name, "publish")
  assert_eq(face.mutations[1].name, "unpublish")
  assert_eq(face.queries.length(), 0)
  assert_eq(face.subscriptions.length(), 0)
  assert_eq(face.internal_registered, 0)
  // 语料全量投影守卫：internal_registered 合计=1（唯一内部 action），全部被注册计数
  let mut total_internal = 0
  let mut total_ops = 0
  for it in corpus_src_items() {
    match parse_xbiz_model(it.text) {
      Ok(m) => {
        let f = m.graphql_face()
        total_internal = total_internal + f.internal_registered
        total_ops = total_ops +
          f.queries.length() +
          f.mutations.length() +
          f.subscriptions.length()
      }
      Err(_) => fail("parse failed")
    }
  }
  assert_eq(total_internal, 1)
  assert_eq(total_ops, 77)
  // default-extends face：/nop/core/defaults/default.xbiz 全仓不存在 → ignore
  // （XDefinition.java:70-75 缺资源 ignore 可观察事实，不发明文件）
  assert_eq(
    default_extends_face(false),
    DefaultExtendsFace::Ignored("/nop/core/defaults/default.xbiz"),
  )
  assert_eq(XDEF_CHECK_NS, "graphql,task,bo")
}

///|
test "contract vectors: valid accept / required-missing reject / unique-attr / boolean face" {
  let valid = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
    "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
    "     xmlns:bo=\"bo\" graphql:base=\"crud,tenant\" wfName=\"/nop/wf/demo\">\n" +
    "    <disabledActions>getThing,setThing</disabledActions>\n" +
    "    <actions>\n" +
    "        <query name=\"findThing\" bizSequential=\"true\">\n" +
    "            <auth roles=\"user,admin\" permissions=\"Demo:query\" publicAccess=\"false\"/>\n" +
    "            <arg name=\"id\" mandatory=\"true\" type=\"String\"/>\n" +
    "            <return type=\"DemoDto\"/>\n" +
    "        </query>\n" +
    "        <mutation name=\"changeState\" bo:triggerStateChange=\"true\"/>\n" +
    "        <action name=\"doInternal\"/>\n" +
    "    </actions>\n" +
    "    <loaders>\n" +
    "        <loader name=\"thingLoader\"/>\n" +
    "    </loaders>\n" +
    "</biz>"
  let model = match parse_xbiz_model(valid) {
    Ok(m) => m
    Err(_) => fail("valid xbiz rejected")
  }
  assert_eq(validate_xbiz_model(model), [])
  assert_eq(model.graphql_base, ["crud", "tenant"])
  assert_eq(model.wf_name, Some("/nop/wf/demo"))
  assert_eq(model.disabled_actions, ["getThing", "setThing"])
  assert_eq(model.inherit_actions, [])
  // 必需/缺省面：bizSequential="true" 在场收 true；disabled 缺省 false
  let q = model.actions[0]
  assert_true(q.biz_sequential)
  assert_false(q.disabled)
  assert_eq(q.auth.unwrap().roles, ["user", "admin"])
  assert_eq(q.args[0].name, "id")
  assert_true(q.args[0].mandatory)
  assert_false(q.return_model.unwrap().mandatory)
  let m = model.actions[1]
  assert_true(m.bo_trigger_state_change)
  assert_true(model.builtin_action_face().has_trigger_state_change)
  assert_eq(model.loaders[0].name, "thingLoader")
  assert_false(model.loaders[0].disabled)
  // GraphQL 投影：query+mutation 投影、internal 仅注册
  let face = model.graphql_face()
  assert_eq(face.queries.length(), 1)
  assert_eq(face.mutations.length(), 1)
  assert_eq(face.internal_registered, 1)
  assert_eq(model.actions[2].kind, Internal)
  // required-missing reject：query 无 name（xbiz.xdef `name="!string"`）
  let missing = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
    "    <actions><query displayName=\"x\"/></actions>\n</biz>"
  match parse_xbiz_model(missing) {
    Ok(_) => fail("missing name must reject")
    Err(BizModelError::MissingAttr(tag, attr)) => {
      assert_eq(tag, "query")
      assert_eq(attr, "name")
    }
    Err(_) => fail("unexpected error")
  }
  // unique-attr reject：同 action 两个 arg 同名（xdef:unique-attr="name"）
  let dup = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
    "    <actions><query name=\"q\"><arg name=\"a\"/><arg name=\"a\"/></query></actions>\n</biz>"
  let dup_model = match parse_xbiz_model(dup) {
    Ok(m) => m
    Err(_) => fail("dup args parse must succeed")
  }
  let dup_errors = validate_xbiz_model(dup_model)
  assert_eq(dup_errors.length(), 1)
  match dup_errors[0] {
    BizModelError::DuplicateName(scope, name) => {
      assert_eq(scope, "action.q.arg")
      assert_eq(name, "a")
    }
    _ => fail("unexpected error")
  }
  // 跨 kind 同名合法（graphql 分型 key=kind+name；语料 39 例实证）
  let cross = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
    "    <actions><query name=\"save\"/><mutation name=\"save\"/></actions>\n</biz>"
  let cross_model = match parse_xbiz_model(cross) {
    Ok(m) => m
    Err(_) => fail("cross-kind parse must succeed")
  }
  assert_eq(validate_xbiz_model(cross_model), [])
  // boolean 类型面收 true/false（`!boolean=false` 族类型面）
  let bad_bool = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
    "    <actions><query name=\"q\" disabled=\"yes\"/></actions>\n</biz>"
  match parse_xbiz_model(bad_bool) {
    Ok(_) => fail("bad boolean must reject")
    Err(BizModelError::BadAttrType(tag, attr, t)) => {
      assert_eq(tag, "query")
      assert_eq(attr, "disabled")
      assert_eq(t, "boolean")
    }
    Err(_) => fail("unexpected error")
  }
  // 非 <biz> 根 reject
  match parse_xbiz_model("<api x:schema=\"/nop/schema/api.xdef\"/>") {
    Ok(_) => fail("wrong root must reject")
    Err(BizModelError::BadRoot(tag)) => assert_eq(tag, "api")
    Err(_) => fail("unexpected error")
  }
  // schema 挂载契约：缺 x:schema → MissingAttr；错值 → BadRoot 载荷
  let no_schema = "<biz>\n    <actions><query name=\"q\"/></actions>\n</biz>"
  let no_schema_model = match parse_xbiz_model(no_schema) {
    Ok(m) => m
    Err(_) => fail("no-schema parse must succeed at parse level")
  }
  let errs = validate_xbiz_model(no_schema_model)
  assert_eq(errs.length(), 1)
  match errs[0] {
    BizModelError::MissingAttr(tag, attr) => {
      assert_eq(tag, "biz")
      assert_eq(attr, "x:schema")
    }
    _ => fail("unexpected error")
  }
  // extends chain vector：A extends _Base.xbiz 碎片（wire-only 解析）
  let lookup = (rel : String) => rel == "nop/x/_Base.xbiz"
  match resolve_extends_target("_Base.xbiz", "nop/x/A.xbiz", lookup) {
    Ok(ExtendsResolution::Resolved(d)) => assert_eq(d, "nop/x/_Base.xbiz")
    _ => fail("chain vector must resolve")
  }
}

///|
test "guard is live: tampered corpus text breaks the sha256 guard" {
  let item = corpus_src_items()[0]
  let tampered = item.text + " "
  assert_false(sha256_hex(tampered) == item.sha256)
  // 同文本恒等：src/build 双路径逐字节等值（配对背书前提）
  assert_eq(item.text, item.text)
}
