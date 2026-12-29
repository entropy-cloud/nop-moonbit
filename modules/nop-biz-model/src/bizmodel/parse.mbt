/// *.xbiz 文本 → BizModelFace 解析 + xbiz.xdef 结构/语义校验 + x:extends
/// wire-only 解析面。
/// 逐锚：xbiz.xdef `!` 必需面（action/loader/arg `name`、tcc `cancelMethod`、
/// observe id/from/eventPattern）、`!boolean=false` 缺省面（收 true/false）、
/// 各层 xdef:unique-attr（arg.name 逐 action/loader；actions key-attr=kind+name）、
/// auth xdef:ref auth.xdef 面、根 `<biz>` 面。
/// 解析底座=已交付 `modules/nop-serialization/xml`（XNode 良构解析，复用不重写）。
/// 错误传播：fail-closed 显式 match-return（本工具链无 Result `?` 后缀）。

///|
fn child_of(e : @xml.XElem, tag : String) -> @xml.XElem? {
  for c in e.children {
    match c {
      @xml.Elem(ce) => if ce.tag == tag { return Some(ce) }
      @xml.Text(_) => ()
    }
  }
  None
}

///|
fn children_of(e : @xml.XElem, tag : String) -> Array[@xml.XElem] {
  let out : Array[@xml.XElem] = []
  for c in e.children {
    match c {
      @xml.Elem(ce) => if ce.tag == tag { out.push(ce) }
      @xml.Text(_) => ()
    }
  }
  out
}

///|
fn attr_opt(e : @xml.XElem, name : String) -> String? {
  e.attrs.get(name)
}

///|
/// 必需属性（xbiz.xdef `!attr`）：缺失 → MissingAttr，空串 → EmptyAttr。
fn req_attr(e : @xml.XElem, name : String) -> Result[String, BizModelError] {
  match e.attrs.get(name) {
    Some(v) =>
      if v.is_empty() {
        Err(BizModelError::EmptyAttr(e.tag, name))
      } else {
        Ok(v)
      }
    None => Err(BizModelError::MissingAttr(e.tag, name))
  }
}

///|
/// `!int` 类型面：值在场且为十进制整数（上游 Integer.parseInt 投影）。
fn opt_int_attr(e : @xml.XElem, name : String) -> Result[Int32?, BizModelError] {
  match e.attrs.get(name) {
    None => Ok(None)
    Some(s) =>
      match int_value(s) {
        Ok(v) => Ok(Some(v))
        Err(_) => Err(BizModelError::BadAttrType(e.tag, name, "int"))
      }
  }
}

///|
fn int_value(s : String) -> Result[Int32, Unit] {
  let n = s.char_length()
  let mut i = 0
  if i < n && (s.get_char(i) == Some('-') || s.get_char(i) == Some('+')) {
    i = i + 1
  }
  if i >= n {
    return Err(())
  }
  let mut acc : Int64 = 0
  let neg = s.get_char(0) == Some('-')
  while i < n {
    match s.get_char(i) {
      Some(c) =>
        if c < '0' || c > '9' {
          return Err(())
        } else {
          acc = acc * 10 + (c.to_int() - '0'.to_int()).to_int64()
          if acc > 2147483648L {
            return Err(())
          }
        }
      None => return Err(())
    }
    i = i + 1
  }
  let bound : Int64 = if neg { 2147483648L } else { 2147483647L }
  if acc > bound {
    return Err(())
  }
  Ok(if neg { (-acc).to_int() } else { acc.to_int() })
}

///|
/// `!boolean=false` / `boolean` 属性面：缺省 false；在场时仅接受 true/false。
fn bool_attr(e : @xml.XElem, name : String) -> Result[Bool, BizModelError] {
  match e.attrs.get(name) {
    None => Ok(false)
    Some("true") => Ok(true)
    Some("false") => Ok(false)
    Some(_) => Err(BizModelError::BadAttrType(e.tag, name, "boolean"))
  }
}

///|
fn opt_attr(e : @xml.XElem, name : String) -> Result[String?, BizModelError] {
  match e.attrs.get(name) {
    Some("") => Err(BizModelError::EmptyAttr(e.tag, name))
    Some(v) => Ok(Some(v))
    None => Ok(None)
  }
}

///|
fn parse_auth(ae : @xml.XElem) -> Result[BizAuthModel, BizModelError] {
  let roles : Array[String] = match ae.attrs.get("roles") {
    Some(v) => csv_set(v)
    None => []
  }
  let permissions : Array[String] = match ae.attrs.get("permissions") {
    Some(v) => csv_set(v)
    None => []
  }
  let public_access = match bool_attr(ae, "publicAccess") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let skip = match bool_attr(ae, "skipWhenNoAuth") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({ roles, permissions, public_access, skip_when_no_auth: skip, })
}

///|
fn parse_cache(ce : @xml.XElem) -> Result[BizCacheModel, BizModelError] {
  Ok({
    cache_name: match opt_attr(ce, "cacheName") {
      Ok(v) => v
      Err(err) => return Err(err)
    },
    cache_key_expr: match opt_attr(ce, "cacheKeyExpr") {
      Ok(v) => v
      Err(err) => return Err(err)
    },
  })
}

///|
fn text_child(e : @xml.XElem, tag : String) -> String? {
  match child_of(e, tag) {
    Some(ce) => Some(@xml.XNode::text_content(@xml.Elem(ce)))
    None => None
  }
}

///|
fn parse_arg(ae : @xml.XElem) -> Result[BizActionArgModel, BizModelError] {
  let name = match req_attr(ae, "name") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let mandatory = match bool_attr(ae, "mandatory") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({
    name,
    mandatory,
    display_name: attr_opt(ae, "displayName"),
    arg_type: attr_opt(ae, "type"),
    graphql_type: attr_opt(ae, "graphql:type"),
    kind: attr_opt(ae, "kind"),
    schema_type: match child_of(ae, "schema") {
      Some(se) => attr_opt(se, "type")
      None => None
    },
  })
}

///|
fn parse_return(re : @xml.XElem) -> Result[BizReturnModel, BizModelError] {
  let mandatory = match bool_attr(re, "mandatory") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({
    name: attr_opt(re, "name"),
    mandatory,
    return_type: attr_opt(re, "type"),
    graphql_type: attr_opt(re, "graphql:type"),
    schema_type: match child_of(re, "schema") {
      Some(se) => attr_opt(se, "type")
      None => None
    },
  })
}

///|
fn parse_txn(te : @xml.XElem) -> Result[BizTxnModel, BizModelError] {
  let transactional = match bool_attr(te, "transactional") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({
    transactional,
    txn_group: attr_opt(te, "txnGroup"),
    propagation: attr_opt(te, "propagation"),
  })
}

///|
fn parse_action(
  ae : @xml.XElem,
  kind : BizActionKind,
) -> Result[BizActionModel, BizModelError] {
  let name = match req_attr(ae, "name") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let biz_sequential = match bool_attr(ae, "bizSequential") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let disabled = match bool_attr(ae, "disabled") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let idempotent = match bool_attr(ae, "idempotent") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let safe = match bool_attr(ae, "safe") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let is_async = match bool_attr(ae, "async") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let timeout = match opt_int_attr(ae, "timeout") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let trig = match bool_attr(ae, "bo:triggerStateChange") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let auth : BizAuthModel? = match child_of(ae, "auth") {
    Some(ae2) =>
      match parse_auth(ae2) {
        Ok(v) => Some(v)
        Err(err) => return Err(err)
      }
    None => None
  }
  let txn : BizTxnModel? = match child_of(ae, "txn") {
    Some(te) =>
      match parse_txn(te) {
        Ok(v) => Some(v)
        Err(err) => return Err(err)
      }
    None => None
  }
  let tcc : BizTccModel? = match child_of(ae, "tcc") {
    Some(te) => {
      let cancel = match req_attr(te, "cancelMethod") {
        Ok(v) => v
        Err(err) => return Err(err)
      }
      Some({
        confirm_method: attr_opt(te, "confirmMethod"),
        cancel_method: cancel,
      })
    }
    None => None
  }
  let maker_checker : BizMakerCheckerModel? = match
    child_of(ae, "maker-checker") {
    Some(te) =>
      Some({
        try_method: attr_opt(te, "tryMethod"),
        cancel_method: attr_opt(te, "cancelMethod"),
      })
    None => None
  }
  let cache : BizCacheModel? = match child_of(ae, "cache") {
    Some(ce) =>
      match parse_cache(ce) {
        Ok(v) => Some(v)
        Err(err) => return Err(err)
      }
    None => None
  }
  let evicts : Array[BizCacheModel] = []
  match child_of(ae, "cache-evicts") {
    Some(ces) =>
      for c in children_of(ces, "cache-evict") {
        match parse_cache(c) {
          Ok(v) => evicts.push(v)
          Err(err) => return Err(err)
        }
      }
    None => ()
  }
  let args : Array[BizActionArgModel] = []
  for a in children_of(ae, "arg") {
    match parse_arg(a) {
      Ok(v) => args.push(v)
      Err(err) => return Err(err)
    }
  }
  let return_model : BizReturnModel? = match child_of(ae, "return") {
    Some(re) =>
      match parse_return(re) {
        Ok(v) => Some(v)
        Err(err) => return Err(err)
      }
    None => None
  }
  Ok({
    kind,
    name,
    display_name: attr_opt(ae, "displayName"),
    executor: attr_opt(ae, "executor"),
    biz_sequential,
    task_name: attr_opt(ae, "task:name"),
    timeout,
    disabled,
    idempotent,
    safe,
    is_async,
    args_normalizer: attr_opt(ae, "argsNormalizer"),
    bo_trigger_state_change: trig,
    auth,
    txn,
    tcc,
    maker_checker,
    cache,
    cache_evicts: evicts,
    args,
    return_model,
    source: text_child(ae, "source"),
  })
}

///|
fn parse_loader(le : @xml.XElem) -> Result[BizLoaderModel, BizModelError] {
  let name = match req_attr(le, "name") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let disabled = match bool_attr(le, "disabled") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let auto_create_field = match bool_attr(le, "autoCreateField") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let auth : BizAuthModel? = match child_of(le, "auth") {
    Some(ae) =>
      match parse_auth(ae) {
        Ok(v) => Some(v)
        Err(err) => return Err(err)
      }
    None => None
  }
  let cache : BizCacheModel? = match child_of(le, "cache") {
    Some(ce) =>
      match parse_cache(ce) {
        Ok(v) => Some(v)
        Err(err) => return Err(err)
      }
    None => None
  }
  let args : Array[BizActionArgModel] = []
  for a in children_of(le, "arg") {
    match parse_arg(a) {
      Ok(v) => args.push(v)
      Err(err) => return Err(err)
    }
  }
  let return_model : BizReturnModel? = match child_of(le, "return") {
    Some(re) =>
      match parse_return(re) {
        Ok(v) => Some(v)
        Err(err) => return Err(err)
      }
    None => None
  }
  Ok({
    name,
    disabled,
    auto_create_field,
    args_normalizer: attr_opt(le, "argsNormalizer"),
    auth,
    cache,
    args,
    return_model,
    source: text_child(le, "source"),
  })
}

///|
fn parse_interceptor(
  ie : @xml.XElem,
) -> Result[BizInterceptorModel, BizModelError] {
  let name = match req_attr(ie, "name") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let order = match opt_int_attr(ie, "order") {
    Ok(v) =>
      match v {
        Some(x) => x
        // xdef `!int=100`：缺省 100（BizInterceptorModel.order 初值同构）
        None => 100
      }
    Err(err) => return Err(err)
  }
  Ok({
    name,
    order,
    for_annotations: match attr_opt(ie, "forAnnotations") {
      Some(x) => csv_set(x)
      None => []
    },
    for_methods: match attr_opt(ie, "forMethods") {
      Some(x) => csv_set(x)
      None => []
    },
    source: text_child(ie, "source"),
  })
}

///|
fn parse_observe(oe : @xml.XElem) -> Result[BizObserveModel, BizModelError] {
  let id = match req_attr(oe, "id") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let from = match req_attr(oe, "from") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let pattern = match req_attr(oe, "eventPattern") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({ id, from, event_pattern: pattern, source: text_child(oe, "source"), })
}

///|
/// 良构解析入口包装：XmlError → BizModelError::ParseError（载荷保消息）。
fn parse_root(text : String) -> Result[@xml.XElem, BizModelError] {
  let root : @xml.XNode = @xml.xnode_from_text(text~) catch {
    @xml.XmlError::XmlSyntax(msg, _, _) =>
      return Err(BizModelError::ParseError(msg))
    @xml.XmlError::XmlUnsupported(msg, _, _) =>
      return Err(BizModelError::ParseError(msg))
  }
  match root {
    @xml.Elem(e) => Ok(e)
    @xml.Text(_) => Err(BizModelError::BadRoot("root-not-element"))
  }
}

///|
fn text_list(e : @xml.XElem, tag : String) -> Array[String] {
  match child_of(e, tag) {
    Some(ce) => csv_set(@xml.XNode::text_content(@xml.Elem(ce)))
    None => []
  }
}

///|
/// 全树 `bo:` 前缀元素计数（gen/post 面内 bo:DoFindPage 族内置动作声明；
/// 自根逐层下潜，命中元素各自再计子层）。
fn count_tag(e : @xml.XElem, prefix : String) -> Int32 {
  let mut n = 0
  for c in e.children {
    match c {
      @xml.Elem(ce) => {
        if ce.tag.has_prefix(prefix) {
          n = n + 1
        }
        n = n + count_tag(ce, prefix)
      }
      @xml.Text(_) => ()
    }
  }
  n
}

///|
/// *.xbiz 文本 → BizModelFace（fail-closed：任一必需/类型面不符即 Err）。
pub fn parse_xbiz_model(text : String) -> Result[BizModelFace, BizModelError] {
  let e = match parse_root(text) {
    Ok(e) => e
    Err(err) => return Err(err)
  }
  if e.tag != "biz" {
    return Err(BizModelError::BadRoot(e.tag))
  }
  let actions : Array[BizActionModel] = []
  match child_of(e, "actions") {
    Some(aes) => {
      for a in children_of(aes, "query") {
        match parse_action(a, BizActionKind::Query) {
          Ok(v) => actions.push(v)
          Err(err) => return Err(err)
        }
      }
      for a in children_of(aes, "mutation") {
        match parse_action(a, BizActionKind::Mutation) {
          Ok(v) => actions.push(v)
          Err(err) => return Err(err)
        }
      }
      for a in children_of(aes, "subscription") {
        match parse_action(a, BizActionKind::Subscription) {
          Ok(v) => actions.push(v)
          Err(err) => return Err(err)
        }
      }
      for a in children_of(aes, "action") {
        match parse_action(a, BizActionKind::Internal) {
          Ok(v) => actions.push(v)
          Err(err) => return Err(err)
        }
      }
    }
    None => ()
  }
  let loaders : Array[BizLoaderModel] = []
  match child_of(e, "loaders") {
    Some(les) =>
      for l in children_of(les, "loader") {
        match parse_loader(l) {
          Ok(v) => loaders.push(v)
          Err(err) => return Err(err)
        }
      }
    None => ()
  }
  let interceptors : Array[BizInterceptorModel] = []
  match child_of(e, "interceptors") {
    Some(ies) =>
      for i in children_of(ies, "interceptor") {
        match parse_interceptor(i) {
          Ok(v) => interceptors.push(v)
          Err(err) => return Err(err)
        }
      }
    None => ()
  }
  let observes : Array[BizObserveModel] = []
  match child_of(e, "observes") {
    Some(oes) =>
      for o in children_of(oes, "observe") {
        match parse_observe(o) {
          Ok(v) => observes.push(v)
          Err(err) => return Err(err)
        }
      }
    None => ()
  }
  Ok({
    x_schema: attr_opt(e, "x:schema"),
    x_extends: attr_opt(e, "x:extends"),
    wf_name: attr_opt(e, "wfName"),
    meta_dir: attr_opt(e, "metaDir"),
    tag_set: match attr_opt(e, "tagSet") {
      Some(x) => csv_set(x)
      None => []
    },
    graphql_base: match attr_opt(e, "graphql:base") {
      Some(x) => csv_set(x)
      None => []
    },
    implements: text_list(e, "implements"),
    disabled_actions: text_list(e, "disabledActions"),
    inherit_actions: text_list(e, "inheritActions"),
    actions,
    loaders,
    interceptors,
    observes,
    has_state_machine: child_of(e, "state-machine") is Some(_),
    has_gen_extends: child_of(e, "x:gen-extends") is Some(_),
    has_post_extends: child_of(e, "x:post-extends") is Some(_),
    bo_builtin_decls: count_tag(e, "bo:"),
  })
}

///|
/// 唯一性辅助：数组内重复名检测（xdef:unique-attr 面）。
fn has_duplicate(names : Array[String]) -> String? {
  let seen : Map[String, Bool] = Map([])
  for n in names {
    if seen.contains(n) {
      return Some(n)
    }
    seen[n] = true
  }
  None
}

///|
/// xbiz.xdef 结构/语义全量校验（parse 后第二道；返回错误集，空=绿）。
/// 覆盖：根 x:schema 挂载契约（=xbiz.xdef）、actions/loaders/interceptors/
/// observes 各层 key/unique-attr（action 按 kind+name 合并键）、
/// arg.name 逐 action/loader 唯一、必需面已在 parse 收口。
pub fn validate_xbiz_model(model : BizModelFace) -> Array[BizModelError] {
  let errors : Array[BizModelError] = []
  // 根 x:schema 挂载契约（语料 456/456 = /nop/schema/biz/xbiz.xdef）
  match model.x_schema {
    Some(s) =>
      if s != XBI_SCHEMA {
        errors.push(BizModelError::BadRoot("x:schema=" + s))
      }
    None => errors.push(BizModelError::MissingAttr("biz", "x:schema"))
  }
  // actions 层 xdef:key-attr="name"（kind+name 为合并键；跨 kind 同名合法：
  // graphql query/mutation 分型，语料实证 39 例不收紧）
  for kind in [Query, Mutation, Subscription, Internal] {
    let names : Array[String] = []
    for a in model.actions {
      if a.kind == kind {
        names.push(a.name)
      }
    }
    match has_duplicate(names) {
      Some(d) => errors.push(BizModelError::DuplicateName("action", d))
      None => ()
    }
    // arg 层 xdef:unique-attr="name"（逐 action）
    for a in model.actions {
      if a.kind == kind {
        match has_duplicate(a.args.map(fn(x) { x.name })) {
          Some(d) =>
            errors.push(BizModelError::DuplicateName("action.\{a.name}.arg", d))
          None => ()
        }
      }
    }
  }
  // loaders 层 xdef:key-attr="name" + arg 唯一
  match has_duplicate(model.loaders.map(fn(l) { l.name })) {
    Some(d) => errors.push(BizModelError::DuplicateName("loader", d))
    None => ()
  }
  for l in model.loaders {
    match has_duplicate(l.args.map(fn(x) { x.name })) {
      Some(d) =>
        errors.push(BizModelError::DuplicateName("loader.\{l.name}.arg", d))
      None => ()
    }
  }
  match has_duplicate(model.interceptors.map(fn(i) { i.name })) {
    Some(d) => errors.push(BizModelError::DuplicateName("interceptor", d))
    None => ()
  }
  match has_duplicate(model.observes.map(fn(o) { o.id })) {
    Some(d) => errors.push(BizModelError::DuplicateName("observe", d))
    None => ()
  }
  errors
}

///|
/// xbiz.xdef schema 挂载契约值（语料 456/456 verbatim）。
pub const XBI_SCHEMA : String = "/nop/schema/biz/xbiz.xdef"

///|
/// `_delta/<layer>/` 段剥离（生产 delta 资源 → base 资源映射；同
/// nop-compat/tools check-* 口径）。
pub fn strip_delta(rel_path : String) -> String {
  let segs = rel_path.split("/").collect()
  let out : Array[String] = []
  let mut skip = false
  for i in 0..<segs.length() {
    if skip {
      skip = false
      continue
    }
    let seg = segs[i].to_owned()
    if seg == "_delta" && i + 1 < segs.length() {
      skip = true
      continue
    }
    out.push(seg)
  }
  let buf = StringBuilder()
  for i in 0..<out.length() {
    if i > 0 {
      buf.write_char('/')
    }
    buf.write_string(out[i])
  }
  buf.to_string()
}

///|
/// 根 `x:extends` 目标列表（逗号分隔多继承；语料实证
/// `_NopMetaDataContract.xbiz, /nop/wf/base/approval-support.xbiz` 双目标形）。
pub fn extends_targets(x_extends : String) -> Array[String] {
  csv_set(x_extends)
}

///|
/// x:extends 目标解析面（wire-only，Closed Adjudication ③：已交付
/// `modules/nop-delta` 消费不重写；本面只解析声明目标）。
#derive(Eq, Debug)
pub(all) enum ExtendsResolution {
  /// `super` 于非 delta 模型：xdsl super 资源命名空间（记录，不递归）。
  SuperNamespace
  /// `super` 于 `_delta` 模型：解析剥离 delta 后的 base 资源（生产 delta 语义）。
  SuperBase(String)
  /// 相对 sibling / 绝对路径目标 → vfs relPath（在盘已解析）。
  Resolved(String)
}

///|
/// 逐字符切片 [from, char_length)（自足，不引宿主面）。
fn slice_from(s : String, from : Int32) -> String {
  let buf = StringBuilder()
  for i in from..<s.char_length() {
    match s.get_char(i) {
      Some(c) => buf.write_char(c)
      None => ()
    }
  }
  buf.to_string()
}

///|
/// 解析一个 x:extends 目标。`lookup(relPath)`=目标资源是否在盘（语料 VFS 面）；
/// 失败 → Err::UnresolvedExtends（fail-closed，不降级 skip）。
pub fn resolve_extends_target(
  target : String,
  home_rel_path : String,
  lookup : (String) -> Bool,
) -> Result[ExtendsResolution, BizModelError] {
  if target == "super" {
    if home_rel_path.has_prefix("_delta/") {
      let base = strip_delta(home_rel_path)
      if lookup(base) {
        return Ok(ExtendsResolution::SuperBase(base))
      }
      return Err(BizModelError::UnresolvedExtends("super:" + base))
    }
    return Ok(ExtendsResolution::SuperNamespace)
  }
  let dest = if target.has_prefix("/") {
    slice_from(target, 1)
  } else {
    let dir_segs = strip_delta(home_rel_path).split("/").collect()
    let buf = StringBuilder()
    for i in 0..<(dir_segs.length() - 1) {
      if i > 0 {
        buf.write_char('/')
      }
      buf.write_string(dir_segs[i].to_owned())
    }
    let dir = trim_ws(buf.to_string())
    if dir.is_empty() {
      target
    } else {
      dir + "/" + target
    }
  }
  if lookup(dest) {
    Ok(ExtendsResolution::Resolved(dest))
  } else {
    Err(BizModelError::UnresolvedExtends(target + " (looked up " + dest + ")"))
  }
}
