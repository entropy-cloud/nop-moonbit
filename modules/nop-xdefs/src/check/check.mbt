/// 实例校验引擎（上游 XDefConstraintValidator.java + XDefRefResolver.java 面 +
/// XDslValidator check 族语义投影——探针 HEAD /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2）。
/// 编译期：xdef-ref 引用解析排程（本地 define / 外部 schema 经注入 RefSchemaRegistry）
/// → CompiledXDef 就绪态。实例期：结构匹配（body type/schema kind）、属性
/// required/type/值域（std-domain 最小子集 string/int/bool + 注入 handler 契约）、
/// unknown-tag/attr + check-ns 策略、check 五族（unique/ref/require/mutex/doc 级
/// + def-types），collect-all 经 nop-validate ValidationCollector（点分节点路径）。

///|
/// INV-X6 外部 schema 装载注入契约：上游 XDefRefResolver.loadRefNode 的
/// SchemaLoader.loadXDefinition 面注入化（宿主 VFS 面）。
pub(open) trait RefSchemaRegistry {
  fn load_schema(self : Self, path~ : String) -> @model.XDefinition raise @parse.XDefError
}

///|
/// INV-X7 引用存在性注入契约：check-ref 实例校验的目标索引用（上游 check-ref
/// P1 规划面经注入解析落地）；target_select/target_prop/key 由调用方传递。
pub(open) trait RefIndex {
  fn lookup(
    self : Self,
    target_select~ : String,
    target_prop~ : String,
    key~ : String,
  ) -> Bool
}

///|
/// INV-X8 std-domain handler 注入契约：上游 IStdDomainHandler 面（domain 名 +
/// 值域判定；options 传递）。本 module 内置最小子集 string/int/bool，其余域 =
/// 宿主注入降级。
pub(open) trait StdDomainHandler {
  fn domain(self : Self) -> String
  fn check(self : Self, value~ : String, options~ : String) -> Bool
}

///|
/// std-domain 注册表（上游 IStdDomainRegistry 面：按名查找，未命中 None）。
pub(all) struct StdDomainRegistry {
  handlers : Array[&StdDomainHandler]
}

///|
pub fn StdDomainRegistry::new(
  handlers~ : Array[&StdDomainHandler] = [],
) -> StdDomainRegistry {
  { handlers, }
}

///|
pub fn StdDomainRegistry::get_handler(
  self : StdDomainRegistry,
  name : String,
) -> &StdDomainHandler? {
  for h in self.handlers {
    if h.domain() == name {
      return Some(h)
    }
  }
  None
}

///|
/// 内置最小子集：string（任意非空文本面不设限——上游 string 域仅类型面）。
pub(all) struct StringDomain {}

///|
pub fn StringDomain::new() -> StringDomain {
  StringDomain::{ }
}

///|
pub impl StdDomainHandler for StringDomain with fn domain(_self) -> String {
  "string"
}

///|
pub impl StdDomainHandler for StringDomain with fn check(
  _self,
  value~,
  options~,
) -> Bool {
  let _ = value
  let _ = options
  true
}

///|
/// 内置最小子集：int（整数字面，可选正负）。
pub(all) struct IntDomain {}

///|
pub fn IntDomain::new() -> IntDomain {
  IntDomain::{ }
}

///|
pub impl StdDomainHandler for IntDomain with fn domain(_self) -> String {
  "int"
}

///|
pub impl StdDomainHandler for IntDomain with fn check(_self, value~, options~) -> Bool {
  let _ = options
  let body = if value.has_prefix("-") {
    substring_from(value, 1)
  } else {
    value
  }
  if body == "" {
    return false
  }
  for ch in body {
    let code = ch.to_int()
    if code < 48 || code > 57 {
      return false
    }
  }
  true
}

///|
/// 内置最小子集：bool（true/false 字面——上游 boolFlag/boolean 面）。
pub(all) struct BoolDomain {}

///|
pub fn BoolDomain::new() -> BoolDomain {
  BoolDomain::{ }
}

///|
pub impl StdDomainHandler for BoolDomain with fn domain(_self) -> String {
  "bool"
}

///|
pub impl StdDomainHandler for BoolDomain with fn check(_self, value~, options~) -> Bool {
  let _ = options
  value == "true" || value == "false"
}

///|
/// 编译就绪态：引用全部解析（本地 define 命中 / 外部 schema 装载），ready 面。
pub(all) struct CompiledXDef {
  def : @model.XDefinition
  external_schemas : Map[String, @model.XDefinition]
  ready : Bool
}

///|
/// 编译（上游 XDefRefResolver.resolve 排程投影）：全树 ref 声明逐个解析——
/// 本地引用（getLocalRef 命中裸名/@ 本体）查 xdef:name 定义表（未命中 → PRef，
/// 上游 ERR_XDEF_UNKNOWN_DEFINITION_REF）；外部路径经注入 RefSchemaRegistry
/// 装载并累积 allRefSchemas 面。
pub fn compile(
  def : @model.XDefinition,
  registry~ : &RefSchemaRegistry,
) -> CompiledXDef raise @parse.XDefError {
  let externals : Map[String, @model.XDefinition] = Map([])
  resolve_node_refs(def.root_node, def, registry~, externals)
  for d in def.xdef_defines {
    resolve_node_refs(d, def, registry~, externals)
  }
  // 外部 schema 路径并入 allRefSchemas 面（上游 collectRefPaths 累积面）
  for path, _ in externals {
    if !contains_str(def.all_ref_schemas, path) {
      def.all_ref_schemas.push(path)
    }
  }
  { def, external_schemas: externals, ready: true, }
}

///|
fn resolve_node_refs(
  node : @model.XDefNode,
  def : @model.XDefinition,
  registry~ : &RefSchemaRegistry,
  externals : Map[String, @model.XDefinition],
) -> Unit raise @parse.XDefError {
  if node.ref_path is Some(r) {
    if r.contains("/") {
      // 外部引用：注入 registry 装载（含 "#Name" 片段面的完整路径）
      if externals.get(r) is None {
        let loaded = RefSchemaRegistry::load_schema(registry, path=r)
        externals.set(r, loaded)
      }
    } else {
      // 本地引用：剥 '#' 前缀后按 xdef:name 定义表查找（未命中 → PRef）
      let local_name = if r.has_prefix("#") { substring_from(r, 1) } else { r }
      if def.get_define(local_name) is None && local_name != node.tag_name {
        raise @parse.XDefError::PRef("unknown local definition ref <" + r + ">")
      }
    }
  }
  for _, child in node.children {
    resolve_node_refs(child, def, registry~, externals)
  }
  if node.unknown_tag is Some(u) {
    resolve_node_refs(u, def, registry~, externals)
  }
}

///|
fn contains_str(items : Array[String], target : String) -> Bool {
  for it in items {
    if it == target {
      return true
    }
  }
  false
}

///|
/// 校验上下文（collect-all 经 nop-validate ValidationCollector；可变游标以
/// Array/Map 容器承载——struct mut 字段工具链不可用）。
priv struct Ctx {
  compiled : CompiledXDef
  collector : @validate.ValidationCollector
  domains : StdDomainRegistry
  refs : &RefIndex
  condition_eval : (String) -> Bool
}

///|
/// 实例校验入口：结构/属性/值域逐节点走查 + 文档级 check 五族。
pub fn validate_instance(
  root : @xml.XNode,
  compiled : CompiledXDef,
  collector~ : @validate.ValidationCollector,
  domains~ : StdDomainRegistry,
  refs~ : &RefIndex,
  condition_eval~ : (String) -> Bool,
) -> Unit raise @validate.ValidateError {
  let ctx : Ctx = { compiled, collector, domains, refs, condition_eval, }
  match root {
    @xml.Elem(elem) => {
      let root_def = compiled.def.root_node
      // 根标签匹配：未知根（tag_name "*"）承载任意业务根
      if !(root_def.is_unknown_tag() || root_def.tag_name == elem.tag) {
        add_error(
          ctx,
          path=elem.tag,
          code="root-tag",
          message="root tag <" + elem.tag + "> not declared in xdef",
        )
      } else {
        walk_node(ctx, elem, root_def, path=elem.tag)
      }
      run_doc_checks(ctx, elem)
    }
    @xml.Text(_) =>
      add_error(ctx, path="", code="root-tag", message="root must be element")
  }
}

///|
fn add_error(
  ctx : Ctx,
  path~ : String,
  code~ : String,
  message~ : String,
) -> Unit raise @validate.ValidateError {
  ctx.collector.add_error({ code, message, path, })
}

///|
/// 节点走查：结构匹配 + 属性/值域 + 子节点递归（点分路径累积）。
fn walk_node(
  ctx : Ctx,
  elem : @xml.XElem,
  def : @model.XDefNode,
  path~ : String,
) -> Unit raise @validate.ValidateError {
  // 1) 声明属性 required 检查（上游 type.mandatory 面）
  for name, attr in def.attrs {
    if attr.is_mandatory() && elem.attrs.get(name) is None {
      add_error(
        ctx,
        path=path + "." + name,
        code="required",
        message="mandatory attr <" + name + "> missing",
      )
    }
  }
  // 2) 实例属性：已声明 → 值域；未声明 → check-ns / unknown-attr 策略
  for name, value in elem.attrs {
    match def.get_attr(name) {
      Some(attr) =>
        if attr.typ is Some(t) {
          check_value(ctx, value, t, path=path + "." + name, what=name)
        }
      None =>
        if in_check_ns(ctx, name) {
          // 上游 checkNs 语义：指定名字空间必须显式声明，unknown-attr 不豁免
          add_error(
            ctx,
            path=path + "." + name,
            code="check-ns-undeclared",
            message="attr <" + name + "> in check-ns must be declared",
          )
        } else if def.unknown_attr is Some(t) {
          check_value(ctx, value, t, path=path + "." + name, what=name)
        } else if def.allow_unknown_attr() {
          // unknown-attr 声明于子级面（def.is_unknown_attr 场景）放行
        } else {
          add_error(
            ctx,
            path=path + "." + name,
            code="unknown-attr",
            message="attr <" +
              name +
              "> not declared and unknown-attr not allowed",
          )
        }
    }
  }
  // 3) 子节点：body type 面 + 递归走查 + mandatory 子节点存在性
  let child_elems = elem.children
  match def.body_type {
    // 上游 union：最多一个子节点
    Some(@model.BodyType::Union) =>
      if child_elems.length() > 1 {
        add_error(
          ctx,
          path~,
          code="union-cardinality",
          message="union body allows at most one child",
        )
      }
    // 上游 map：子节点名唯一（重复标签非法）
    Some(@model.BodyType::Map) => {
      let seen : Map[String, Bool] = Map([])
      for child in child_elems {
        match child {
          @xml.Elem(ce) =>
            if seen.get(ce.tag) is Some(_) {
              add_error(
                ctx,
                path=path + "." + ce.tag,
                code="map-duplicate-child",
                message="duplicate child <" + ce.tag + "> in map body",
              )
            } else {
              seen.set(ce.tag, true)
            }
          @xml.Text(_) => ()
        }
      }
    }
    // list：重复允许
    Some(@model.BodyType::List) => ()
    None => ()
  }
  for child in child_elems {
    match child {
      @xml.Elem(ce) => {
        let child_path = path + "." + ce.tag
        match def.children.get(ce.tag) {
          Some(child_def) => walk_node(ctx, ce, child_def, path=child_path)
          None =>
            if in_check_ns(ctx, ce.tag) {
              add_error(
                ctx,
                path=child_path,
                code="check-ns-undeclared",
                message="tag <" + ce.tag + "> in check-ns must be declared",
              )
            } else if def.allow_unknown_tag() {
              // unknown-tag 放行（声明面存在于 def.unknown_tag 时同样走查）
              if def.unknown_tag is Some(u) {
                walk_node(ctx, ce, u, path=child_path)
              }
            } else {
              add_error(
                ctx,
                path=child_path,
                code="unknown-tag",
                message="tag <" +
                  ce.tag +
                  "> not declared and unknown-tag not allowed",
              )
            }
        }
      }
      @xml.Text(_) => ()
    }
  }
  // 4) mandatory 子节点存在性（上游 xdef:mandatory 子声明）
  for tag, child_def in def.children {
    if child_def.mandatory {
      let mut found = false
      for child in child_elems {
        match child {
          @xml.Elem(ce) => if ce.tag == tag { found = true }
          @xml.Text(_) => ()
        }
      }
      if !found {
        add_error(
          ctx,
          path=path + "." + tag,
          code="missing-child",
          message="mandatory child <" + tag + "> missing",
        )
      }
    }
  }
  // 5) 子声明级 unique-attr：同标签兄弟实例唯一（上游 xdef:unique-attr 面）
  for _, child_def in def.children {
    if child_def.unique_attr is Some(ua) {
      let bucket : Map[String, Bool] = Map([])
      for child in child_elems {
        match child {
          @xml.Elem(ce) =>
            match ce.attrs.get(ua) {
              Some(key) =>
                if key != "" {
                  if bucket.get(key) is Some(_) {
                    add_error(
                      ctx,
                      path=path + "." + ce.tag + "." + ua,
                      code="unique-attr",
                      message="duplicate " +
                        ua +
                        " <" +
                        key +
                        "> among <" +
                        ce.tag +
                        "> siblings",
                    )
                  } else {
                    bucket.set(key, true)
                  }
                }
              None => ()
            }
          @xml.Text(_) => ()
        }
      }
    }
  }
  // 6) 叶子值声明（xdef:value）：实例文本值域
  if def.value_decl is Some(t) {
    check_value(ctx, elem_text(elem), t, path~, what="value")
  }
}

///|
fn elem_text(elem : @xml.XElem) -> String {
  let mut sb = ""
  for child in elem.children {
    match child {
      @xml.Text(t) => sb = sb + t
      @xml.Elem(_) => ()
    }
  }
  sb
}

///|
/// check-ns 判定：属性/标签名带名字空间前缀且前缀 ∈ checkNs（上游
/// checkNs 语义——必须显式声明，unknown 面不豁免）。
fn in_check_ns(ctx : Ctx, name : String) -> Bool {
  let idx = find_char(name, ':')
  if idx <= 0 {
    return false
  }
  let ns = substring(name, 0, idx)
  contains_str(ctx.compiled.def.check_ns, ns)
}

///|
/// 值域判定：std-domain handler 注入契约（命中 → check；未命中 → 上游
/// handler==null → ANY 语义放行）；def-type 域 → 文档级 XDefTypeModel 约束
/// （min/max/minLength/maxLength/minItems/maxItems 面）。
fn check_value(
  ctx : Ctx,
  value : String,
  decl : @model.XDefTypeDecl,
  path~ : String,
  what~ : String,
) -> Unit raise @validate.ValidateError {
  if decl.std_domain == "def-type" && decl.domain is Some(dn) {
    check_def_type(ctx, name=dn, value, path~)
    return
  }
  match ctx.domains.get_handler(decl.std_domain) {
    Some(h) =>
      if !StdDomainHandler::check(h, value~, options=decl.options.unwrap_or("")) {
        add_error(
          ctx,
          path~,
          code="std-domain",
          message="value <" +
            value +
            "> violates std-domain <" +
            decl.std_domain +
            "> of " +
            what,
        )
      }
    // 未注册 handler：上游 getStdDataType 缺省 ANY（宿主注入降级面，放行）
    None => ()
  }
}

///|
/// def-type 约束（上游 XDefTypeModel 数值/长度/条目面；pattern = 前缀/包含
/// 子集投影，完整 regex = 宿主降级）。
fn check_def_type(
  ctx : Ctx,
  name~ : String,
  value : String,
  path~ : String,
) -> Unit raise @validate.ValidateError {
  let mut model : @model.XDefTypeModel? = None
  for t in ctx.compiled.def.def_types {
    if t.name == name {
      model = Some(t)
    }
  }
  match model {
    None =>
      add_error(
        ctx,
        path~,
        code="def-type-unknown",
        message="unknown def-type <" + name + ">",
      )
    Some(t) => {
      let num = try_parse_double(value)
      if t.min is Some(minv) {
        match num {
          Some(n) =>
            if n < minv {
              add_error(
                ctx,
                path~,
                code="def-type-min",
                message="value <" +
                  value +
                  "> < min " +
                  double_str(minv) +
                  " of def-type " +
                  name,
              )
            }
          None => ()
        }
      }
      if t.max is Some(maxv) {
        match num {
          Some(n) =>
            if n > maxv {
              add_error(
                ctx,
                path~,
                code="def-type-max",
                message="value <" +
                  value +
                  "> > max " +
                  double_str(maxv) +
                  " of def-type " +
                  name,
              )
            }
          None => ()
        }
      }
      if t.min_length is Some(l) && value.length() < l {
        add_error(
          ctx,
          path~,
          code="def-type-min-length",
          message="length of <" +
            value +
            "> < " +
            int_str(l) +
            " of def-type " +
            name,
        )
      }
      if t.max_length is Some(l) && value.length() > l {
        add_error(
          ctx,
          path~,
          code="def-type-max-length",
          message="length of <" +
            value +
            "> > " +
            int_str(l) +
            " of def-type " +
            name,
        )
      }
      // items 面：csv 逗号计数投影（上游 minItems/maxItems 列表面）
      let items = split_csv(value)
      if t.min_items is Some(n) && items.length() < n {
        add_error(
          ctx,
          path~,
          code="def-type-min-items",
          message="items of <" +
            value +
            "> < " +
            int_str(n) +
            " of def-type " +
            name,
        )
      }
      if t.max_items is Some(n) && items.length() > n {
        add_error(
          ctx,
          path~,
          code="def-type-max-items",
          message="items of <" +
            value +
            "> > " +
            int_str(n) +
            " of def-type " +
            name,
        )
      }
      if t.pattern is Some(p) {
        // pattern 子集投影：^ 前缀锚 / 其余字面包含
        if p.has_prefix("^") {
          if !value.has_prefix(substring_from(p, 1)) {
            add_error(
              ctx,
              path~,
              code="def-type-pattern",
              message="value <" +
                value +
                "> !~ ^" +
                substring_from(p, 1) +
                " of def-type " +
                name,
            )
          }
        } else if find_substring(value, p) < 0 {
          add_error(
            ctx,
            path~,
            code="def-type-pattern",
            message="value <" +
              value +
              "> lacks <" +
              p +
              "> of def-type " +
              name,
          )
        }
      }
    }
  }
}

///|
fn double_str(d : Double) -> String {
  // 整值投影整数形态；小数取 6 位精度截断（错误文案面，非语义面）
  let neg = d < 0.0
  let abs = if neg { -d } else { d }
  let int_part = floor_d(abs)
  let frac = abs - int_part
  let mut out = if neg { "-" } else { "" }
  out = out + int_str(int_part.to_int())
  if frac > 0.000001 {
    let mut f = (frac * 1000000.0).to_int()
    // 去尾零
    let digits : Array[Char] = []
    for _ in 0..<6 {
      digits.push((48 + f % 10).unsafe_to_char())
      f = f / 10
    }
    let mut frac_str = ""
    for i in 0..<6 {
      frac_str = frac_str + digits[6 - 1 - i].to_string()
    }
    while frac_str.has_suffix("0") {
      frac_str = substring(frac_str, 0, frac_str.length() - 1)
    }
    out = out + "." + frac_str
  }
  out
}

///|
fn floor_d(d : Double) -> Double {
  let i = d.to_int()
  i.to_double()
}

///|
fn int_str(i : Int32) -> String {
  if i == 0 {
    return "0"
  }
  let neg = i < 0
  let mut n = if neg { -i } else { i }
  let mut sb = ""
  while n > 0 {
    sb = (48 + n % 10).unsafe_to_char().to_string() + sb
    n = n / 10
  }
  if neg {
    "-" + sb
  } else {
    sb
  }
}

///|
fn try_parse_double(v : String) -> Double? {
  let mut dots = 0
  let mut ok = v != ""
  let mut idx = 0
  for ch in v {
    let code = ch.to_int()
    if code >= 48 && code <= 57 {
      idx = idx + 1
    } else if code == 45 && idx == 0 {
      idx = idx + 1
    } else if code == 46 {
      dots = dots + 1
      idx = idx + 1
      if dots > 1 {
        ok = false
        break
      }
    } else {
      ok = false
      break
    }
  }
  if !ok {
    return None
  }
  let dot = find_substring(v, ".")
  if dot < 0 {
    return parse_int_local(v)
  }
  let int_part = if dot == 0 { "0" } else { substring(v, 0, dot) }
  let frac_part = substring_from(v, dot + 1)
  match parse_int_local(int_part) {
    Some(base) =>
      match parse_int_local(frac_part) {
        Some(frac) => {
          let mut denom = 1.0
          for _ in 0..<frac_part.length() {
            denom = denom * 10.0
          }
          let sign = if v.has_prefix("-") { -1.0 } else { 1.0 }
          Some(sign * (base + frac / denom))
        }
        None => None
      }
    None => None
  }
}

///|
fn parse_int_local(v : String) -> Double? {
  let body = if v.has_prefix("-") { substring_from(v, 1) } else { v }
  if body == "" {
    return None
  }
  let mut acc = 0.0
  for ch in body {
    let code = ch.to_int()
    if code < 48 || code > 57 {
      return None
    }
    acc = acc * 10.0 + (code - 48).to_double()
  }
  if v.has_prefix("-") {
    Some(-acc)
  } else {
    Some(acc)
  }
}

///|
fn find_substring(s : String, target : String) -> Int32 {
  let n = target.length()
  if n == 0 {
    return 0
  }
  let chars = chars_of(s)
  let tchars = chars_of(target)
  for i in 0..<(chars.length() - n + 1) {
    let mut j = 0
    let mut all = true
    while j < n {
      if chars[i + j] != tchars[j] {
        all = false
        break
      }
      j = j + 1
    }
    if all {
      return i
    }
  }
  -1
}

///|
fn chars_of(s : String) -> Array[Char] {
  let arr : Array[Char] = []
  for ch in s {
    arr.push(ch)
  }
  arr
}

///|
fn substring_from(s : String, start : Int32) -> String {
  let mut sb = ""
  let mut i = 0
  for ch in s {
    if i >= start {
      sb = sb + ch.to_string()
    }
    i = i + 1
  }
  sb
}

///|
fn substring(s : String, start : Int32, end : Int32) -> String {
  let mut sb = ""
  let mut i = 0
  for ch in s {
    if i >= start && i < end {
      sb = sb + ch.to_string()
    }
    i = i + 1
  }
  sb
}

///|
fn find_char(s : String, target : Char) -> Int32 {
  let mut i = 0
  for ch in s {
    if ch == target {
      return i
    }
    i = i + 1
  }
  -1
}

///|
fn split_csv(s : String) -> Array[String] {
  let out : Array[String] = []
  let mut cur = ""
  for ch in s {
    if ch == ',' {
      if cur != "" {
        out.push(cur)
      }
      cur = ""
    } else {
      cur = cur + ch.to_string()
    }
  }
  if cur != "" {
    out.push(cur)
  }
  out
}

///|
/// 文档级 check 五族（上游 XDefConstraintValidator.validate 面）：unique →
/// mutex → require → ref（注入 RefIndex 解析——上游 P1 fail-loud 面的注入化落地）。
fn run_doc_checks(
  ctx : Ctx,
  root : @xml.XElem,
) -> Unit raise @validate.ValidateError {
  check_uniques(ctx, root)
  check_mutexs(ctx, root)
  check_requires(ctx, root)
  check_refs(ctx, root)
}

///|
/// 最小选择器：'/' 分段子标签路径（上游 XPathHelper.selectMany 面的最小子集；
/// 完整 XPath = 宿主降级）。返回（路径, 节点）对——siblings 桶按父路径分桶。
fn select_nodes(
  elem : @xml.XElem,
  base_path~ : String,
  select~ : String,
) -> Array[(String, @xml.XElem)] {
  let out : Array[(String, @xml.XElem)] = []
  let segs = split_path(select)
  let mut current : Array[(String, @xml.XElem)] = [(base_path, elem)]
  for seg_index, seg in segs {
    // 首段 = 根标签自身时（上游选择器含根 tag），根即命中点
    if seg_index == 0 && seg == elem.tag {
      continue
    }
    let next : Array[(String, @xml.XElem)] = []
    for pair in current {
      let (p, e) = pair
      for child in e.children {
        match child {
          @xml.Elem(ce) =>
            if ce.tag == seg {
              next.push((p + "." + ce.tag, ce))
            }
          @xml.Text(_) => ()
        }
      }
    }
    current = next
  }
  for pair in current {
    out.push(pair)
  }
  out
}

///|
fn split_path(select : String) -> Array[String] {
  let out : Array[String] = []
  let mut cur = ""
  for ch in select {
    if ch == '/' {
      if cur != "" {
        out.push(cur)
        cur = ""
      }
    } else {
      cur = cur + ch.to_string()
    }
  }
  if cur != "" {
    out.push(cur)
  }
  out
}

///|
fn check_uniques(
  ctx : Ctx,
  root : @xml.XElem,
) -> Unit raise @validate.ValidateError {
  for check in ctx.compiled.def.check_uniques {
    let nodes = select_nodes(root, base_path=root.tag, select=check.select)
    // key 属性解析：check.prop → 选中节点 def 的 unique-attr → 父 def 的
    // key-attr 同名属性声明（上游 resolveUniqueProp 链）
    let prop = resolve_unique_prop(ctx, check)
    match prop {
      None =>
        add_error(
          ctx,
          path=check.select,
          code="check-rule-no-key-prop",
          message="check-unique <" + check.id + "> has no key prop",
        )
      Some(prop_name) =>
        match check.scope {
          // 缺省 document：全部选中节点单桶
          @model.CheckScope::ScopeDocument | @model.CheckScope::ScopeGlobal => {
            let bucket : Map[String, Bool] = Map([])
            for pair in nodes {
              let (_, node) = pair
              check_unique_bucket(ctx, node, prop_name, check, bucket)
            }
          }
          @model.CheckScope::ScopeSiblings => {
            // 按父路径分桶
            let buckets : Map[String, Map[String, Bool]] = Map([])
            for pair in nodes {
              let (path, node) = pair
              let parent_path = parent_of(path)
              let bucket = match buckets.get(parent_path) {
                Some(b) => b
                None => {
                  let b : Map[String, Bool] = Map([])
                  buckets.set(parent_path, b)
                  b
                }
              }
              check_unique_bucket(ctx, node, prop_name, check, bucket)
            }
          }
        }
    }
  }
}

///|
fn parent_of(path : String) -> String {
  let idx = find_char(path, '.')
  if idx < 0 {
    return path
  }
  // 最后一段前的完整路径
  let mut last = -1
  let mut i = 0
  for ch in path {
    if ch == '.' {
      last = i
    }
    i = i + 1
  }
  if last < 0 {
    path
  } else {
    substring(path, 0, last)
  }
}

///|
fn check_unique_bucket(
  ctx : Ctx,
  node : @xml.XElem,
  prop_name : String,
  check : @model.XDefCheckUnique,
  bucket : Map[String, Bool],
) -> Unit raise @validate.ValidateError {
  match node.attrs.get(prop_name) {
    Some(key) =>
      // 空 key 跳过（上游 XDefConstraintValidator 既有行为一致）
      if key != "" {
        if bucket.get(key) is Some(_) {
          add_error(
            ctx,
            path=check.select + "." + prop_name,
            code="check-unique",
            message="duplicate <" +
              key +
              "> for " +
              prop_name +
              " (rule " +
              check.id +
              ")",
          )
        } else {
          bucket.set(key, true)
        }
      }
    None => ()
  }
}

///|
fn resolve_unique_prop(ctx : Ctx, check : @model.XDefCheckUnique) -> String? {
  if check.prop is Some(p) {
    return Some(p)
  }
  // 选中节点 def 的 unique-attr 面
  let segs = split_path(check.select)
  if segs.length() == 0 {
    return None
  }
  let mut def_node = locate_def(ctx, segs[0])
  for i in 1..<segs.length() {
    match def_node {
      Some(d) => def_node = d.get_child(segs[i])
      None => return None
    }
  }
  match def_node {
    Some(d) => {
      if d.unique_attr is Some(ua) {
        return Some(ua)
      }
      // 父 def 的 key-attr 在该子 def 上声明的同名属性
      if segs.length() >= 2 {
        let mut parent_def = locate_def(ctx, segs[0])
        for i in 1..<(segs.length() - 1) {
          match parent_def {
            Some(p) => parent_def = p.get_child(segs[i])
            None => return None
          }
        }
        match parent_def {
          Some(p) =>
            if p.key_attr is Some(ka) && d.get_attr(ka) is Some(_) {
              return Some(ka)
            }
          None => ()
        }
      }
      None
    }
    None => None
  }
}

///|
/// 从选中节点路径（首段起）逐层 getChild 下探（未命中回落 unknown-tag——上游
/// locateDefNode 面）。
fn locate_def(ctx : Ctx, first_seg : String) -> @model.XDefNode? {
  let root_def = ctx.compiled.def.root_node
  if root_def.is_unknown_tag() {
    return Some(root_def)
  }
  if root_def.tag_name == first_seg {
    Some(root_def)
  } else {
    root_def.get_child(first_seg)
  }
}

///|
fn check_mutexs(
  ctx : Ctx,
  root : @xml.XElem,
) -> Unit raise @validate.ValidateError {
  for check in ctx.compiled.def.check_mutexs {
    if check.props.length() == 0 {
      continue
    }
    let nodes = select_nodes(root, base_path=root.tag, select=check.select)
    for pair in nodes {
      let (_, node) = pair
      let present : Array[String] = []
      for prop in check.props {
        match node.attrs.get(prop) {
          Some(v) => if v != "" { present.push(prop) }
          None => ()
        }
      }
      if present.length() > 1 || (check.at_least_one && present.length() == 0) {
        add_error(
          ctx,
          path=check.select,
          code="check-mutex",
          message="mutex violation on [" +
            join_str(check.props, ",") +
            "] present=[" +
            join_str(present, ",") +
            "] (rule " +
            check.id +
            ")",
        )
      }
    }
  }
}

///|
fn join_str(items : Array[String], sep : String) -> String {
  let mut sb = ""
  for i, s in items {
    if i > 0 {
      sb = sb + sep
    }
    sb = sb + s
  }
  sb
}

///|
fn check_requires(
  ctx : Ctx,
  root : @xml.XElem,
) -> Unit raise @validate.ValidateError {
  for check in ctx.compiled.def.check_requires {
    let nodes = select_nodes(root, base_path=root.tag, select=check.select)
    for pair in nodes {
      let (_, node) = pair
      // condition 表达式 = 注入求值器（未触发跳过；表达式本体宿主面）
      if check.condition is Some(c) && !(ctx.condition_eval)(c) {
        continue
      }
      for prop in check.required_props {
        match node.attrs.get(prop) {
          Some(v) =>
            if v == "" {
              add_error(
                ctx,
                path=check.select + "." + prop,
                code="check-require",
                message="required prop <" +
                  prop +
                  "> empty (rule " +
                  check.id +
                  ")",
              )
            }
          None =>
            add_error(
              ctx,
              path=check.select + "." + prop,
              code="check-require",
              message="required prop <" +
                prop +
                "> missing (rule " +
                check.id +
                ")",
            )
        }
      }
      for prop in check.forbidden_props {
        match node.attrs.get(prop) {
          Some(v) =>
            if v != "" {
              add_error(
                ctx,
                path=check.select + "." + prop,
                code="check-require",
                message="forbidden prop <" +
                  prop +
                  "> present (rule " +
                  check.id +
                  ")",
              )
            }
          None => ()
        }
      }
    }
  }
}

///|
fn check_refs(
  ctx : Ctx,
  root : @xml.XElem,
) -> Unit raise @validate.ValidateError {
  for check in ctx.compiled.def.check_refs {
    let nodes = select_nodes(root, base_path=root.tag, select=check.select)
    let key_prop = check.key_prop.unwrap_or(check.prop.unwrap_or(""))
    if key_prop == "" {
      add_error(
        ctx,
        path=check.select,
        code="check-rule-no-key-prop",
        message="check-ref <" + check.id + "> has no key prop",
      )
      continue
    }
    let target_select = check.target_select.unwrap_or("")
    let target_prop = check.target_prop.unwrap_or(key_prop)
    for pair in nodes {
      let (_, node) = pair
      match node.attrs.get(key_prop) {
        Some(key) =>
          if key != "" &&
            !RefIndex::lookup(ctx.refs, target_select~, target_prop~, key~) {
            add_error(
              ctx,
              path=check.select + "." + key_prop,
              code="check-ref",
              message="unresolved ref <" + key + "> (rule " + check.id + ")",
            )
          }
        None => ()
      }
    }
  }
}
