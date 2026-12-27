/// xdef 文档解析：XNode 树 → 元模型 structs（上游 parse/XDefinitionParser.java +
/// XDefTypeDeclParser.java 面——探针 HEAD /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2）。
/// 绑定④：元模型命名空间前缀按文档自身 xmlns 绑定解析（schema_url~ 注入），
/// 绝不硬编码 "xdef:" 字面（XDefinitionParser.java:720 警告：xdef.xdef 自举时
/// xdef-meta 重映射命名空间下，字面前缀会误捕获业务名字空间同名元素）。
/// 绑定⑤：属性类型声明前缀语法（~/!/&/# + stdDomain[domain] + :options + =default
/// + @attr:）按 XDefTypeDeclParser 逐面移植。

///|
/// XDefError suberror 三面：PSyntax 语法/值域面、PRef 引用面、PUnsupported
/// 不支持面（本移植降级声明处 fail-loud）。
pub(all) suberror XDefError {
  PSyntax(String)
  PRef(String)
  PUnsupported(String)
}

///|
/// 元模型 keys（上游 XDefKeys.java 投影：前缀绑定 + 键名派生面）。
pub(all) struct XDefKeys {
  prefix : String
}

///|
/// 键全名：prefix:name（上游 XDefKeys.getFullName）。
pub fn XDefKeys::key(self : XDefKeys, name : String) -> String {
  self.prefix + ":" + name
}

///|
/// 元模型命名空间前缀解析：扫描根元素 xmlns 绑定，找 value == schema_url 的
/// 前缀（上游 XDefKeys.of(node) 经 getXmlnsForUrl 同语义）。找不到绑定 →
/// PSyntax。自描述根 `<xdef-meta:unknown-tag>` 形态由此天然支持（绑定④）。
pub fn resolve_keys(
  root : @xml.XNode,
  schema_url~ : String,
) -> XDefKeys raise XDefError {
  match root {
    @xml.Elem(elem) =>
      for name, value in elem.attrs {
        if value == schema_url && name.has_prefix("xmlns:") {
          return XDefKeys::{ prefix: substring_from(name, 6), }
        }
      }
    @xml.Text(_) => ()
  }
  raise XDefError::PSyntax(
    "no xmlns binding to schema url <" + schema_url + "> on root element",
  )
}

///|
fn is_meta_name(keys : XDefKeys, name : String) -> Bool {
  name.has_prefix(keys.prefix + ":")
}

///|
fn meta_local(name : String) -> String {
  // 调用方保证已判 is_meta_name
  substring_from(name, find_char(name, ':') + 1)
}

///|
/// 属性类型声明解析（上游 XDefTypeDeclParser.parseFromText 逐面）：
/// 前缀循环 ~deprecated/!mandatory/#cp-expr/&internal（任序，与上游 tryConsume
/// 循环一致），stdDomain 至 [/:= 或串尾，[domain]，:options 至 =，=@attr:a,b 或
/// =default（简单 JSON 值）。INV-X5：前缀语法五族不裁剪。
pub fn parse_type_decl(text : String) -> @model.XDefTypeDecl raise XDefError {
  let sc = Scanner::new(text)
  sc.skip_blank()
  let mut deprecated = false
  let mut mandatory = false
  let mut allow_cp_expr = false
  let mut internal = false
  while true {
    if sc.try_consume('~') {
      deprecated = true
    } else if sc.try_consume('!') {
      mandatory = true
    } else if sc.try_consume('#') {
      allow_cp_expr = true
    } else if sc.try_consume('&') {
      internal = true
    } else {
      break
    }
  }
  let std_domain = sc.next_while(fn(ch) {
    ch != '[' && ch != ':' && ch != '=' && ch != ' ' && ch != '\t'
  })
  if std_domain == "" {
    raise XDefError::PSyntax("empty std domain in type decl <" + text + ">")
  }
  let mut domain : String? = None
  let mut options : String? = None
  let mut default_attr_names : Array[String] = []
  let mut default_value : @value.Value? = None
  if sc.try_consume('[') {
    domain = Some(sc.next_while(fn(ch) { ch != ']' }))
    if !sc.try_consume(']') {
      raise XDefError::PSyntax("missing ] in type decl <" + text + ">")
    }
  }
  if sc.try_consume(':') {
    options = Some(trim_str(sc.next_while(fn(ch) { ch != '=' })))
  }
  if sc.try_consume('=') {
    let rest = trim_str(sc.next_until_end())
    if rest != "" {
      if rest.has_prefix("@attr:") {
        default_attr_names = split_csv(substring_from(rest, 6))
      } else {
        // 上游 JsonTool.parseSimpleJsonValue：简单 JSON 值面（null/bool/数字/
        // 字符串），失败归 PSyntax
        default_value = Some(parse_simple_value(rest, text))
      }
    }
  }
  sc.skip_blank()
  sc.check_end(text)
  {
    deprecated,
    internal,
    mandatory,
    allow_cp_expr,
    std_domain,
    domain,
    options,
    default_attr_names,
    default_value,
  }
}

///|
/// 简单 JSON 值子集（上游 parseSimpleJsonValue 面）：null/true/false/数字/
/// 双引号字符串；其余 → PSyntax。
fn parse_simple_value(
  text : String,
  decl : String,
) -> @value.Value raise XDefError {
  if text == "null" {
    return @value.VNull
  }
  if text == "true" {
    return @value.VBool(true)
  }
  if text == "false" {
    return @value.VBool(false)
  }
  if text.has_prefix("\"") {
    if text.length() >= 2 &&
      substring_to(text, text.length() - 1).has_prefix("\"") {
      return @value.VStr(unquote(text))
    }
    raise XDefError::PSyntax(
      "invalid string default <" + text + "> in type decl <" + decl + ">",
    )
  }
  // 数字面：纯整数 → VInt（上游 Integer）；含小数点 → VDec（上游 Double 投影
  // 到 nop-core 十进值面）；其余 → PSyntax
  let mut digits_only = text.length() > 0
  let mut has_dot = false
  let mut idx = 0
  for ch in text {
    let code = ch.to_int()
    if code >= 48 && code <= 57 {
      idx = idx + 1
      continue
    } else if code == 45 && idx == 0 {
      idx = idx + 1
      continue
    } else if code == 46 {
      if has_dot {
        digits_only = false
        break
      }
      has_dot = true
      idx = idx + 1
    } else {
      digits_only = false
      break
    }
  }
  if digits_only && !has_dot {
    return @value.VInt(parse_int(text).to_int64())
  }
  // 裸词（非 JSON 面标识符）→ 字符串承载（本地裁决：上游 parseSimpleJsonValue
  // 严格 JSON 面，裸词失败；本移植以 VStr 宽化承接 bare-word 默认值——README 声明）
  let mut bare = true
  for ch in text {
    let code = ch.to_int()
    if !((code >= 65 && code <= 90) ||
      (code >= 97 && code <= 122) ||
      code == 45 ||
      code == 95) {
      bare = false
      break
    }
  }
  if bare {
    return @value.VStr(text)
  }
  if digits_only {
    match @value.dec_parse(text) {
      Some(d) => return @value.VDec(d)
      None => ()
    }
  }
  raise XDefError::PSyntax(
    "invalid default value <" + text + "> in type decl <" + decl + ">",
  )
}

///|
/// 去引号（无转义面——上游简单值解析子集内字符串不含转义需求面，转义串 →
/// PSyntax 由引号闭合判定兜底）。
fn unquote(text : String) -> String {
  substring(text, 1, text.length() - 1)
}

///|
/// 扫描器（上游 TextScanner 子集面；可变游标以单元素 Array 承载——struct mut
/// 字段工具链不可用，WI3/WI5 先例族）。
priv struct Scanner {
  chars : Array[Char]
  pos : Array[Int32]
}

///|
fn Scanner::new(text : String) -> Scanner {
  { chars: chars_of(text), pos: [0], }
}

///|
fn Scanner::at_end(self : Scanner) -> Bool {
  self.pos[0] >= self.chars.length()
}

///|
fn Scanner::cur(self : Scanner) -> Char? {
  if !self.at_end() {
    Some(self.chars[self.pos[0]])
  } else {
    None
  }
}

///|
fn Scanner::skip_blank(self : Scanner) -> Unit {
  while self.cur() is Some(ch) && (ch == ' ' || ch == '\t') {
    self.pos[0] = self.pos[0] + 1
  }
}

///|
fn Scanner::try_consume(self : Scanner, ch : Char) -> Bool {
  if self.cur() is Some(c) && c == ch {
    self.pos[0] = self.pos[0] + 1
    true
  } else {
    false
  }
}

///|
fn Scanner::next_while(self : Scanner, pred : (Char) -> Bool) -> String {
  let mut sb = ""
  while self.cur() is Some(ch) && pred(ch) {
    sb = sb + ch.to_string()
    self.pos[0] = self.pos[0] + 1
  }
  sb
}

///|
fn Scanner::next_until_end(self : Scanner) -> String {
  let mut sb = ""
  while self.cur() is Some(ch) {
    sb = sb + ch.to_string()
    self.pos[0] = self.pos[0] + 1
  }
  sb
}

///|
fn Scanner::check_end(self : Scanner, text : String) -> Unit raise XDefError {
  if !self.at_end() {
    raise XDefError::PSyntax("trailing input in type decl <" + text + ">")
  }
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
fn substring_from(s : String, start : Int32) -> String {
  substring(s, start, s.length())
}

///|
fn substring_to(s : String, end : Int32) -> String {
  substring(s, 0, end)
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
fn trim_str(s : String) -> String {
  let chars = chars_of(s)
  let mut start = 0
  let mut end = chars.length()
  while start < end && is_blank_ch(chars[start]) {
    start = start + 1
  }
  while end > start && is_blank_ch(chars[end - 1]) {
    end = end - 1
  }
  let mut sb = ""
  for i in start..<end {
    sb = sb + chars[i].to_string()
  }
  sb
}

///|
fn is_blank_ch(ch : Char) -> Bool {
  ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r'
}

///|
fn split_csv(s : String) -> Array[String] {
  let out : Array[String] = []
  let mut cur = ""
  for ch in s {
    if ch == ',' {
      if trim_str(cur) != "" {
        out.push(trim_str(cur))
      }
      cur = ""
    } else {
      cur = cur + ch.to_string()
    }
  }
  if trim_str(cur) != "" {
    out.push(trim_str(cur))
  }
  out
}

///|
fn attr_bool(v : String) -> Bool raise XDefError {
  if v == "true" {
    true
  } else if v == "false" {
    false
  } else {
    raise XDefError::PSyntax("invalid boolean attr value <" + v + ">")
  }
}

///|
/// xdef 文档 → XDefinition（上游 XDefinitionParser 根处理 + parseNode 面投影）。
/// 根元素为 `<prefix:unknown-tag>` 时按未知根承载（xdef.xdef 自举形态——
/// tag_name 归一 "*"），业务根为其余任意标签。
pub fn parse_definition(
  root : @xml.XNode,
  schema_url~ : String,
) -> @model.XDefinition raise XDefError {
  let keys = resolve_keys(root, schema_url~)
  let elem = match root {
    @xml.Elem(e) => e
    @xml.Text(_) => raise XDefError::PSyntax("root must be an element")
  }
  let root_is_unknown = elem.tag == keys.key("unknown-tag")
  let node = parse_node_elem(
    elem,
    keys,
    root_tag_override=root_is_unknown,
    with_children=false,
  )
  // 根属性：元模型根属性（version/check-ns/prop-ns/default-extends/transform）
  // + 业务属性已在 parse_node_elem 归入 attr 声明
  let mut xdef_version : String? = None
  let mut check_ns : Array[String] = []
  let mut prop_ns : Array[String] = []
  let mut default_extends : String? = None
  let mut xdsl_transform : String? = None
  for name, value in elem.attrs {
    if is_meta_name(keys, name) {
      let local_name = meta_local(name)
      if local_name == "version" {
        xdef_version = Some(value)
      } else if local_name == "check-ns" {
        check_ns = split_csv(value)
      } else if local_name == "prop-ns" {
        prop_ns = split_csv(value)
      } else if local_name == "default-extends" {
        default_extends = Some(value)
      } else if local_name == "transform" {
        xdsl_transform = Some(value)
      } else {
        // 其余根级元属性（parser-class/bean-package 等）宿主面，忽略
      }
    }
  }
  // 根子级：define（递归收集）/unknown-tag/check 族/def-type + 业务子节点
  let defines : Array[@model.XDefNode] = []
  let uniques : Array[@model.XDefCheckUnique] = []
  let refs : Array[@model.XDefCheckRef] = []
  let mutexs : Array[@model.XDefCheckMutex] = []
  let requires : Array[@model.XDefCheckRequire] = []
  let def_types : Array[@model.XDefTypeModel] = []
  parse_root_children(
    elem, keys, node, defines, uniques, refs, mutexs, requires, def_types,
  )
  // refSchemas 收集：节点 ref 声明中非本地引用路径（本地 #Name 不入集——上游
  // XDefRefResolver.collectRefPaths 对外部 ref 路径累积）
  let all_refs : Array[String] = []
  collect_ref_paths(node, all_refs)
  for d in defines {
    collect_ref_paths(d, all_refs)
  }
  {
    xdsl_schema: root_attr_schema(elem),
    xdsl_transform,
    xdef_version,
    root_node: node,
    xdef_defines: defines,
    all_ref_schemas: all_refs,
    check_ns,
    prop_ns,
    default_extends,
    check_uniques: uniques,
    check_refs: refs,
    check_mutexs: mutexs,
    check_requires: requires,
    def_types,
  }
}

///|
/// x:schema 面：根上本地名为 "schema"、非 xmlns 的属性（上游 XDslKeys.SCHEMA
/// 面投影——命名空间无关判别，不硬编码 x: 字面前缀）。
fn root_attr_schema(elem : @xml.XElem) -> String? {
  for name, value in elem.attrs {
    if name != "xmlns" && !name.has_prefix("xmlns:") {
      let idx = find_char(name, ':')
      let local_name = if idx >= 0 {
        substring_from(name, idx + 1)
      } else {
        name
      }
      if local_name == "schema" {
        return Some(value)
      }
    }
  }
  None
}

///|
/// 根子级处理：define 直接命中即收、不入其内递归（上游 parseDefinitions）；
/// 未知元前缀子元素内继续深挖 define（递归收集面）；业务子节点 = 根节点子
/// 声明（重复标签 → PSyntax，上游 ERR_XDEF_DUPLICATE_CHILD）。
fn parse_root_children(
  elem : @xml.XElem,
  keys : XDefKeys,
  node : @model.XDefNode,
  defines : Array[@model.XDefNode],
  uniques : Array[@model.XDefCheckUnique],
  refs : Array[@model.XDefCheckRef],
  mutexs : Array[@model.XDefCheckMutex],
  requires : Array[@model.XDefCheckRequire],
  def_types : Array[@model.XDefTypeModel],
) -> Unit raise XDefError {
  for child in elem.children {
    match child {
      @xml.Elem(ce) => {
        let tag = ce.tag
        if tag == keys.key("define") {
          let d = parse_node_elem(ce, keys, root_tag_override=false)
          if d.name is None {
            raise XDefError::PSyntax("define element requires meta name attr")
          }
          defines.push(d)
        } else if tag == keys.key("check-unique") {
          uniques.push(parse_check_unique(ce, keys))
        } else if tag == keys.key("check-ref") {
          refs.push(parse_check_ref(ce, keys))
        } else if tag == keys.key("check-mutex") {
          mutexs.push(parse_check_mutex(ce, keys))
        } else if tag == keys.key("check-require") {
          requires.push(parse_check_require(ce, keys))
        } else if tag == keys.key("def-type") {
          def_types.push(parse_def_type(ce))
        } else if is_meta_name(keys, tag) {
          // 其余元模型前缀子元素（getter/setter 等宿主面）跳过 + 深挖 define
          collect_defines(ce, keys, defines)
        } else {
          // 业务子节点 = 根节点的子节点声明
          if node.children.get(tag) is Some(_) {
            raise XDefError::PSyntax("duplicate child def <" + tag + ">")
          }
          node.children.set(
            tag,
            parse_node_elem(ce, keys, root_tag_override=false),
          )
        }
      }
      @xml.Text(_) => ()
    }
  }
}

///|
fn collect_defines(
  elem : @xml.XElem,
  keys : XDefKeys,
  defines : Array[@model.XDefNode],
) -> Unit raise XDefError {
  for child in elem.children {
    match child {
      @xml.Elem(ce) =>
        if ce.tag == keys.key("define") {
          let d = parse_node_elem(ce, keys, root_tag_override=false)
          if d.name is None {
            raise XDefError::PSyntax("define element requires meta name attr")
          }
          defines.push(d)
        } else if is_meta_name(keys, ce.tag) {
          collect_defines(ce, keys, defines)
        }
      @xml.Text(_) => ()
    }
  }
}

///|
/// 节点定义解析（上游 parseNode）：元模型前缀属性 → 节点声明面；其余属性 →
/// attr 声明（类型声明语法）；子级 unknown-tag / 业务子节点。struct 不可变，
/// 逐项收集后单点字面量构造（WI3 先例族）。
fn parse_node_elem(
  elem : @xml.XElem,
  keys : XDefKeys,
  root_tag_override~ : Bool,
  with_children~ : Bool = true,
) -> @model.XDefNode raise XDefError {
  let tag_name = if root_tag_override { "*" } else { elem.tag }
  let attrs : Map[String, @model.XDefAttribute] = Map([])
  let children : Map[String, @model.XDefNode] = Map([])
  let mut unknown_attr : @model.XDefTypeDecl? = None
  let mut unknown_tag : @model.XDefNode? = None
  let mut body_type : @model.BodyType? = None
  let mut value_decl : @model.XDefTypeDecl? = None
  let mut ref_path : String? = None
  let mut name : String? = None
  let mut default_override : @model.XDefOverride? = None
  let mut mandatory = false
  let mut deprecated = false
  let mut internal = false
  let mut support_extends = false
  let mut allow_multiple = false
  let mut unique_attr : String? = None
  let mut key_attr : String? = None
  let mut order_attr : String? = None
  for attr_name, value in elem.attrs {
    if is_meta_name(keys, attr_name) {
      let local_name = meta_local(attr_name)
      if local_name == "body-type" {
        match @model.body_type_from_text(value) {
          Some(bt) => body_type = Some(bt)
          None =>
            // 绑定①：仅三值合法
            raise XDefError::PSyntax(
              "invalid body-type <" + value + "> (list/union/map only)",
            )
        }
      } else if local_name == "value" {
        value_decl = Some(parse_type_decl(value))
      } else if local_name == "unknown-attr" {
        unknown_attr = Some(parse_type_decl(value))
      } else if local_name == "name" {
        name = Some(value)
      } else if local_name == "ref" {
        ref_path = Some(value)
      } else if local_name == "mandatory" {
        mandatory = attr_bool(value)
      } else if local_name == "deprecated" {
        deprecated = attr_bool(value)
      } else if local_name == "internal" {
        internal = attr_bool(value)
      } else if local_name == "support-extends" {
        support_extends = attr_bool(value)
      } else if local_name == "allow-multiple" {
        allow_multiple = attr_bool(value)
      } else if local_name == "default-override" {
        match @model.override_from_text(value) {
          Some(ov) => default_override = Some(ov)
          None =>
            // 绑定②：全 8 值之外非法
            raise XDefError::PSyntax("invalid default-override <" + value + ">")
        }
      } else if local_name == "unique-attr" {
        unique_attr = Some(value)
      } else if local_name == "key-attr" {
        key_attr = Some(value)
      } else if local_name == "order-attr" {
        order_attr = Some(value)
      } else {
        // bean-*/id/prop 等宿主代码生成面，本移植忽略
      }
    } else {
      // 业务属性 = attr 声明（值 = 类型声明语法；重复 → PSyntax）
      if attrs.get(attr_name) is Some(_) {
        raise XDefError::PSyntax("duplicate attr def <" + attr_name + ">")
      }
      attrs.set(attr_name, {
        name: attr_name,
        prop_name: None,
        typ: Some(parse_type_decl(value)),
      })
    }
  }
  for child in elem.children {
    match child {
      @xml.Elem(ce) => {
        if !with_children {
          continue
        }
        let tag = ce.tag
        if tag == keys.key("unknown-tag") {
          // unknown-tag 声明：内嵌节点定义（通常仅 ref/元属性；tag 归一 "*"）
          unknown_tag = Some(parse_node_elem(ce, keys, root_tag_override=true))
        } else if is_meta_name(keys, tag) {
          // 元模型前缀子元素（prop 等）宿主面，跳过
        } else {
          if children.get(tag) is Some(_) {
            raise XDefError::PSyntax("duplicate child def <" + tag + ">")
          }
          children.set(tag, parse_node_elem(ce, keys, root_tag_override=false))
        }
      }
      @xml.Text(_) => ()
    }
  }
  {
    tag_name,
    attrs,
    children,
    unknown_attr,
    unknown_tag,
    body_type,
    value_decl,
    ref_path,
    name,
    default_override,
    mandatory,
    deprecated,
    internal,
    support_extends,
    allow_multiple,
    unique_attr,
    key_attr,
    order_attr,
    props: [],
  }
}

///|
fn parse_check_base(
  elem : @xml.XElem,
  keys : XDefKeys,
) -> (String, String, String?, String?) raise XDefError {
  let mut id = ""
  let mut select = ""
  let mut error_code : String? = None
  let mut message : String? = None
  for name, value in elem.attrs {
    if is_meta_name(keys, name) {
      if meta_local(name) == "id" {
        id = value
      }
    } else {
      match name {
        "id" => id = value
        "select" => select = value
        "errorCode" => error_code = Some(value)
        "message" => message = Some(value)
        _ => ()
      }
    }
  }
  if id == "" {
    raise XDefError::PSyntax("check rule requires id attr")
  }
  if select == "" {
    raise XDefError::PSyntax("check rule requires select attr")
  }
  (id, select, error_code, message)
}

///|
/// scope 解析：上游 XDefCheckScope 三值；非法值 PSyntax；缺省 document
/// （上游 XDefConstraintValidator 缺省单桶 = document 语义）。
fn parse_check_scope(
  elem : @xml.XElem,
  keys : XDefKeys,
) -> @model.CheckScope raise XDefError {
  for name, value in elem.attrs {
    if is_meta_name(keys, name) && meta_local(name) == "scope" {
      if value == "document" {
        return @model.CheckScope::ScopeDocument
      } else if value == "siblings" {
        return @model.CheckScope::ScopeSiblings
      } else if value == "global" {
        return @model.CheckScope::ScopeGlobal
      }
      raise XDefError::PSyntax("invalid check scope <" + value + ">")
    }
  }
  @model.CheckScope::ScopeDocument
}

///|
fn check_opt(elem : @xml.XElem, name~ : String) -> String? {
  for n, value in elem.attrs {
    if n == name {
      return Some(value)
    }
  }
  None
}

///|
fn parse_check_unique(
  elem : @xml.XElem,
  keys : XDefKeys,
) -> @model.XDefCheckUnique raise XDefError {
  let (id, select, error_code, message) = parse_check_base(elem, keys)
  {
    id,
    select,
    error_code,
    message,
    scope: parse_check_scope(elem, keys),
    prop: check_opt(elem, name="prop"),
  }
}

///|
fn parse_check_ref(
  elem : @xml.XElem,
  keys : XDefKeys,
) -> @model.XDefCheckRef raise XDefError {
  let (id, select, error_code, message) = parse_check_base(elem, keys)
  let mut disallow_self = false
  for name, value in elem.attrs {
    if name == "disallowSelf" {
      disallow_self = attr_bool(value)
    }
  }
  {
    id,
    select,
    error_code,
    message,
    scope: parse_check_scope(elem, keys),
    prop: check_opt(elem, name="prop"),
    target_select: check_opt(elem, name="targetSelect"),
    target_prop: check_opt(elem, name="targetProp"),
    key_prop: check_opt(elem, name="keyProp"),
    disallow_self,
  }
}

///|
fn parse_check_mutex(
  elem : @xml.XElem,
  keys : XDefKeys,
) -> @model.XDefCheckMutex raise XDefError {
  let (id, select, error_code, message) = parse_check_base(elem, keys)
  let mut at_least_one = false
  for name, value in elem.attrs {
    if name == "atLeastOne" {
      at_least_one = attr_bool(value)
    }
  }
  {
    id,
    select,
    error_code,
    message,
    props: match check_opt(elem, name="props") {
      Some(v) => split_csv(v)
      None => []
    },
    at_least_one,
  }
}

///|
fn parse_check_require(
  elem : @xml.XElem,
  keys : XDefKeys,
) -> @model.XDefCheckRequire raise XDefError {
  let (id, select, error_code, message) = parse_check_base(elem, keys)
  {
    id,
    select,
    error_code,
    message,
    condition: check_opt(elem, name="condition"),
    required_props: match check_opt(elem, name="requiredProps") {
      Some(v) => split_csv(v)
      None => []
    },
    forbidden_props: match check_opt(elem, name="forbiddenProps") {
      Some(v) => split_csv(v)
      None => []
    },
  }
}

///|
fn parse_def_type(elem : @xml.XElem) -> @model.XDefTypeModel raise XDefError {
  let mut name = ""
  let mut ref_path : String? = None
  let mut min : Double? = None
  let mut max : Double? = None
  let mut min_items : Int32? = None
  let mut max_items : Int32? = None
  let mut min_length : Int32? = None
  let mut max_length : Int32? = None
  let mut pattern : String? = None
  let mut dict : String? = None
  let mut required_props : Array[String] = []
  let mut forbidden_props : Array[String] = []
  for attr_name, value in elem.attrs {
    match attr_name {
      "name" => name = value
      "ref" => ref_path = Some(value)
      "min" => min = Some(parse_double(value))
      "max" => max = Some(parse_double(value))
      "minItems" => min_items = Some(parse_int(value))
      "maxItems" => max_items = Some(parse_int(value))
      "minLength" => min_length = Some(parse_int(value))
      "maxLength" => max_length = Some(parse_int(value))
      "pattern" => pattern = Some(value)
      "dict" => dict = Some(value)
      "requiredProps" => required_props = split_csv(value)
      "forbiddenProps" => forbidden_props = split_csv(value)
      _ => ()
    }
  }
  if name == "" {
    raise XDefError::PSyntax("def-type requires name attr")
  }
  {
    name,
    ref_path,
    min,
    max,
    min_items,
    max_items,
    min_length,
    max_length,
    pattern,
    dict,
    required_props,
    forbidden_props,
  }
}

///|
fn parse_int(v : String) -> Int32 raise XDefError {
  let trimmed = trim_str(v)
  let mut neg = false
  let body = if trimmed.has_prefix("-") {
    neg = true
    substring_from(trimmed, 1)
  } else {
    trimmed
  }
  if body == "" {
    raise XDefError::PSyntax("invalid int <" + v + ">")
  }
  let mut acc = 0
  for ch in body {
    let code = ch.to_int()
    if code < 48 || code > 57 {
      raise XDefError::PSyntax("invalid int <" + v + ">")
    }
    acc = acc * 10 + (code - 48)
  }
  if neg {
    -acc
  } else {
    acc
  }
}

///|
fn parse_double(v : String) -> Double raise XDefError {
  let t = trim_str(v)
  let dot = find_char(t, '.')
  if dot >= 0 {
    let int_part = substring_to(t, dot)
    let frac_part = substring_from(t, dot + 1)
    let base = parse_int(if int_part == "" { "0" } else { int_part })
    let scale = parse_int(frac_part)
    let mut denom = 1.0
    for _ in 0..<frac_part.length() {
      denom = denom * 10.0
    }
    if t.has_prefix("-") {
      return base.to_double() - scale.to_double() / denom
    }
    return base.to_double() + scale.to_double() / denom
  }
  parse_int(t).to_double()
}

///|
/// 节点 ref 声明中的外部 schema 路径收集（本地引用经 XDefHelper.getLocalRef
/// 判别：返回与原文不同 → 含 # 外部路径；None → 含 '.' 外部路径；否则本地）。
fn collect_ref_paths(node : @model.XDefNode, out : Array[String]) -> Unit {
  if node.ref_path is Some(r) {
    // 外部判别：含 '/' 路径分隔 → 外部 schema 引用；否则本地 define 名
    // （上游 getLocalRef 对 "#Name" 也返回名段，路径部分由资源面承载——
    // 本移植以 '/' 显式判别，README 声明）
    if r.contains("/") {
      out.push(r)
    }
  }
  for _, child in node.children {
    collect_ref_paths(child, out)
  }
  if node.unknown_tag is Some(u) {
    collect_ref_paths(u, out)
  }
}
