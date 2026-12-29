/// api.xml 文本 → ApiModel 解析 + api.xdef 结构/语义校验。
/// 逐锚：api.xdef `!` 必需面、`!boolean=false` 缺省面、各层 xdef:unique-attr、
/// ext:* 不声明（codegen 模板消费）、`<schema xdef:ref=…/>` 子元素面。
/// 解析底座=已交付 `modules/nop-serialization/xml`（XNode 良构解析，复用不重写）。
/// 错误传播：fail-closed 显式 match-return（本工具链无 Result `?` 后缀，
/// WI11 工具链事实同源）。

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
/// 必需属性（api.xdef `!attr`）：缺失 → MissingAttr，空串 → EmptyAttr。
fn req_attr(e : @xml.XElem, name : String) -> Result[String, ApiModelError] {
  match e.attrs.get(name) {
    Some(v) =>
      if v.is_empty() {
        Err(ApiModelError::EmptyAttr(e.tag, name))
      } else {
        Ok(v)
      }
    None => Err(ApiModelError::MissingAttr(e.tag, name))
  }
}

///|
/// `!int` 类型面：值在场且为十进制整数、Int32 域内
/// （上游 Integer.parseInt NumberFormatException 投影）。
fn req_int_attr(e : @xml.XElem, name : String) -> Result[Int32, ApiModelError] {
  let s = match req_attr(e, name) {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let mut i = 0
  if i < s.length() &&
    (s.get_char(i) == Some('-') || s.get_char(i) == Some('+')) {
    i = i + 1
  }
  if i >= s.length() {
    return Err(ApiModelError::BadAttrType(e.tag, name, "int"))
  }
  while i < s.length() {
    match s.get_char(i) {
      Some(c) =>
        if c < '0' || c > '9' {
          return Err(ApiModelError::BadAttrType(e.tag, name, "int"))
        }
      None => return Err(ApiModelError::BadAttrType(e.tag, name, "int"))
    }
    i = i + 1
  }
  let neg = s.get_char(0) == Some('-')
  let mut acc : Int64 = 0
  for j in 0..<s.length() {
    match s.get_char(j) {
      Some(c) =>
        if c >= '0' && c <= '9' {
          acc = acc * 10 + (c.to_int() - '0'.to_int()).to_int64()
          if acc > 2147483648L {
            return Err(ApiModelError::BadAttrType(e.tag, name, "int"))
          }
        }
      None => ()
    }
  }
  let bound : Int64 = if neg { 2147483648L } else { 2147483647L }
  if acc > bound {
    return Err(ApiModelError::BadAttrType(e.tag, name, "int"))
  }
  Ok(if neg { (-acc).to_int() } else { acc.to_int() })
}

///|
/// `!boolean=false` / `boolean` 属性面：缺省 false；在场时仅接受 true/false。
fn bool_attr(e : @xml.XElem, name : String) -> Result[Bool, ApiModelError] {
  match e.attrs.get(name) {
    None => Ok(false)
    Some("true") => Ok(true)
    Some("false") => Ok(false)
    Some(_) => Err(ApiModelError::BadAttrType(e.tag, name, "boolean"))
  }
}

///|
fn parse_options(
  e : @xml.XElem,
) -> Result[Array[ApiOptionModel], ApiModelError] {
  let out : Array[ApiOptionModel] = []
  for oe in children_of(e, "option") {
    let name = match req_attr(oe, "name") {
      Ok(v) => v
      Err(err) => return Err(err)
    }
    let value = attr_opt(oe, "value").unwrap_or("")
    out.push({ name, value, })
  }
  Ok(out)
}

///|
fn parse_field(fe : @xml.XElem) -> Result[ApiMessageFieldModel, ApiModelError] {
  let name = match req_attr(fe, "name") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let mandatory = match bool_attr(fe, "mandatory") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let prop_id = match req_int_attr(fe, "propId") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let schema_type = match child_of(fe, "schema") {
    Some(se) => attr_opt(se, "type")
    None => None
  }
  let options = match parse_options(fe) {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({
    name,
    mandatory,
    prop_id,
    display_name: attr_opt(fe, "displayName"),
    tag_set: attr_opt(fe, "tagSet"),
    binary_scalar_type: attr_opt(fe, "binaryScalarType"),
    default_value: attr_opt(fe, "defaultValue"),
    schema_type,
    options,
  })
}

///|
fn parse_message(me : @xml.XElem) -> Result[ApiMessageModel, ApiModelError] {
  let name = match req_attr(me, "name") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let fields : Array[ApiMessageFieldModel] = []
  for fe in children_of(me, "field") {
    match parse_field(fe) {
      Ok(f) => fields.push(f)
      Err(err) => return Err(err)
    }
  }
  let options = match parse_options(me) {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({
    name,
    display_name: attr_opt(me, "displayName"),
    tag_set: attr_opt(me, "tagSet"),
    base_class: attr_opt(me, "baseClass"),
    interfaces: attr_opt(me, "interfaces"),
    fields,
    options,
  })
}

///|
fn parse_method(me : @xml.XElem) -> Result[ApiMethodModel, ApiModelError] {
  let name = match req_attr(me, "name") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  // responseMessage="!generic-type" 必需；requestMessage="class-name" 可选
  let response_message = match req_attr(me, "responseMessage") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let stream_request = match bool_attr(me, "streamRequest") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let stream_response = match bool_attr(me, "streamResponse") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let mutation = match bool_attr(me, "mutation") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let options = match parse_options(me) {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({
    name,
    display_name: attr_opt(me, "displayName"),
    tag_set: attr_opt(me, "tagSet"),
    stream_request,
    stream_response,
    request_message: attr_opt(me, "requestMessage"),
    response_message,
    mutation,
    options,
  })
}

///|
fn parse_service(se : @xml.XElem) -> Result[ApiServiceModel, ApiModelError] {
  let name = match req_attr(se, "name") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let class_name = match req_attr(se, "className") {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let methods : Array[ApiMethodModel] = []
  for me in children_of(se, "method") {
    match parse_method(me) {
      Ok(m) => methods.push(m)
      Err(err) => return Err(err)
    }
  }
  let options = match parse_options(se) {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  Ok({
    name,
    class_name,
    display_name: attr_opt(se, "displayName"),
    tag_set: attr_opt(se, "tagSet"),
    methods,
    options,
  })
}

///|
/// 良构解析入口包装：XmlError → ApiModelError::ParseError（载荷保消息）。
fn parse_root(text : String) -> Result[@xml.XElem, ApiModelError] {
  let root : @xml.XNode = @xml.xnode_from_text(text~) catch {
    @xml.XmlError::XmlSyntax(msg, _, _) =>
      return Err(ApiModelError::ParseError(msg))
    @xml.XmlError::XmlUnsupported(msg, _, _) =>
      return Err(ApiModelError::ParseError(msg))
  }
  match root {
    @xml.Elem(e) => Ok(e)
    @xml.Text(_) => Err(ApiModelError::BadRoot("root-not-element"))
  }
}

///|
/// api.xml 文本 → ApiModel（fail-closed：任一必需面不符即 Err）。
pub fn parse_api_model(text : String) -> Result[ApiModel, ApiModelError] {
  let e = match parse_root(text) {
    Ok(e) => e
    Err(err) => return Err(err)
  }
  if e.tag != "api" {
    return Err(ApiModelError::BadRoot(e.tag))
  }
  let description = match child_of(e, "description") {
    Some(de) => Some(@xml.XNode::text_content(@xml.Elem(de)))
    None => None
  }
  let imports : Array[ApiImportModel] = []
  for ie in children_of(e, "import") {
    let from = match req_attr(ie, "from") {
      Ok(v) => v
      Err(err) => return Err(err)
    }
    let is_public = match bool_attr(ie, "public") {
      Ok(v) => v
      Err(err) => return Err(err)
    }
    imports.push({ from, as_name: attr_opt(ie, "as"), is_public, })
  }
  let options = match parse_options(e) {
    Ok(v) => v
    Err(err) => return Err(err)
  }
  let domains : Array[ApiDomainModel] = []
  match child_of(e, "domains") {
    Some(des) =>
      for dme in children_of(des, "domain") {
        let name = match req_attr(dme, "name") {
          Ok(v) => v
          Err(err) => return Err(err)
        }
        let precision : Int32? = match attr_opt(dme, "precision") {
          Some(_) =>
            match req_int_attr(dme, "precision") {
              Ok(v) => Some(v)
              Err(err) => return Err(err)
            }
          None => None
        }
        let scale : Int32? = match attr_opt(dme, "scale") {
          Some(_) =>
            match req_int_attr(dme, "scale") {
              Ok(v) => Some(v)
              Err(err) => return Err(err)
            }
          None => None
        }
        domains.push({
          name,
          display_name: attr_opt(dme, "displayName"),
          std_domain: attr_opt(dme, "stdDomain"),
          std_sql_type: attr_opt(dme, "stdSqlType"),
          std_data_type: attr_opt(dme, "stdDataType"),
          precision,
          scale,
        })
      }
    None => ()
  }
  let dicts : Array[ApiDictModel] = []
  match child_of(e, "dicts") {
    Some(des) =>
      for dme in children_of(des, "dict") {
        let name = match req_attr(dme, "name") {
          Ok(v) => v
          Err(err) => return Err(err)
        }
        dicts.push({ name, })
      }
    None => ()
  }
  let messages : Array[ApiMessageModel] = []
  match child_of(e, "messages") {
    Some(mes) =>
      for me in children_of(mes, "message") {
        match parse_message(me) {
          Ok(m) => messages.push(m)
          Err(err) => return Err(err)
        }
      }
    None => ()
  }
  let services : Array[ApiServiceModel] = []
  match child_of(e, "services") {
    Some(ses) =>
      for se in children_of(ses, "service") {
        match parse_service(se) {
          Ok(s) => services.push(s)
          Err(err) => return Err(err)
        }
      }
    None => ()
  }
  Ok({
    api_package_name: attr_opt(e, "apiPackageName"),
    description,
    imports,
    options,
    domains,
    dicts,
    messages,
    services,
  })
}

///|
/// 根 `<api>` 属性 Map 提取（ext 存在性检查入口；良构失败 fail-closed）。
pub fn api_root_attrs(
  text : String,
) -> Result[Map[String, String], ApiModelError] {
  let e = match parse_root(text) {
    Ok(e) => e
    Err(err) => return Err(err)
  }
  if e.tag != "api" {
    return Err(ApiModelError::BadRoot(e.tag))
  }
  Ok(e.attrs)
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
/// api.xdef 结构/语义全量校验（parse 后第二道；返回错误集，空=绿）。
/// 覆盖：各层 unique-attr（import.from / option.name 每层 / service.name /
/// method.name 逐 service / message.name 全局 / field.name 逐 message）、
/// 必需属性已在 parse 收口、消息名全局唯一（api.xdef 注记 verbatim）。
pub fn validate_api_model(model : ApiModel) -> Array[ApiModelError] {
  let errors : Array[ApiModelError] = []
  // import 层 xdef:unique-attr="from"
  match has_duplicate(model.imports.map(fn(i) { i.from })) {
    Some(d) => errors.push(ApiModelError::DuplicateName("import", d))
    None => ()
  }
  // 根 option 层
  match has_duplicate(model.options.map(fn(o) { o.name })) {
    Some(d) => errors.push(ApiModelError::DuplicateName("api.option", d))
    None => ()
  }
  // domains/dicts 层 xdef:key-attr="name"
  match has_duplicate(model.domains.map(fn(d) { d.name })) {
    Some(d) => errors.push(ApiModelError::DuplicateName("domain", d))
    None => ()
  }
  match has_duplicate(model.dicts.map(fn(d) { d.name })) {
    Some(d) => errors.push(ApiModelError::DuplicateName("dict", d))
    None => ()
  }
  // services 层 xdef:unique-attr="name"
  match has_duplicate(model.services.map(fn(s) { s.name })) {
    Some(d) => errors.push(ApiModelError::DuplicateName("service", d))
    None => ()
  }
  for svc in model.services {
    // method 层 xdef:unique-attr="name"（逐 service）
    match has_duplicate(svc.methods.map(fn(m) { m.name })) {
      Some(d) =>
        errors.push(
          ApiModelError::DuplicateName("service.\{svc.name}.method", d),
        )
      None => ()
    }
    // option 层（service 级与 method 级各自 unique）
    match has_duplicate(svc.options.map(fn(o) { o.name })) {
      Some(d) =>
        errors.push(
          ApiModelError::DuplicateName("service.\{svc.name}.option", d),
        )
      None => ()
    }
    for m in svc.methods {
      match has_duplicate(m.options.map(fn(o) { o.name })) {
        Some(d) =>
          errors.push(
            ApiModelError::DuplicateName(
              "service.\{svc.name}.method.\{m.name}.option",
              d,
            ),
          )
        None => ()
      }
    }
  }
  // messages 层 xdef:unique-attr="name"（API 定义范围全局唯一）
  match has_duplicate(model.messages.map(fn(m) { m.name })) {
    Some(d) => errors.push(ApiModelError::DuplicateName("message", d))
    None => ()
  }
  for msg in model.messages {
    // field 层 xdef:unique-attr="name"（逐 message）
    match has_duplicate(msg.fields.map(fn(f) { f.name })) {
      Some(d) =>
        errors.push(
          ApiModelError::DuplicateName("message.\{msg.name}.field", d),
        )
      None => ()
    }
    match has_duplicate(msg.options.map(fn(o) { o.name })) {
      Some(d) =>
        errors.push(
          ApiModelError::DuplicateName("message.\{msg.name}.option", d),
        )
      None => ()
    }
    for f in msg.fields {
      match has_duplicate(f.options.map(fn(o) { o.name })) {
        Some(d) =>
          errors.push(
            ApiModelError::DuplicateName(
              "message.\{msg.name}.field.\{f.name}.option",
              d,
            ),
          )
        None => ()
      }
    }
  }
  errors
}

///|
/// 根属性 Map → 必需 ext 属性面（8/8 在场才绿；缺失逐项 MissingExtAttr）。
/// 语义：ext:* 由 codegen 模板 templates/api/@init.xrun 消费（appName→包根、
/// serviceModuleName→实现 module、apiModuleName→*-api module、maven*→坐标、
/// platformVersion→平台版本），api.xdef 不声明，属生成前置存在性面。
pub fn extract_ext_attrs(
  attrs : Map[String, String],
) -> Result[ApiExtAttrs, Array[ApiModelError]] {
  let errors : Array[ApiModelError] = []
  for name in required_ext_attr_names() {
    match attrs.get(name) {
      Some(v) =>
        if v.is_empty() {
          errors.push(ApiModelError::MissingExtAttr(name))
        }
      None => errors.push(ApiModelError::MissingExtAttr(name))
    }
  }
  if !errors.is_empty() {
    return Err(errors)
  }
  Ok({
    ext_app_name: attrs["ext:appName"],
    ext_service_module_name: attrs["ext:serviceModuleName"],
    ext_service_package_name: attrs["ext:servicePackageName"],
    ext_api_module_name: attrs["ext:apiModuleName"],
    ext_maven_group_id: attrs["ext:mavenGroupId"],
    ext_maven_artifact_id: attrs["ext:mavenArtifactId"],
    ext_maven_version: attrs["ext:mavenVersion"],
    ext_platform_version: attrs["ext:platformVersion"],
  })
}

///|
/// API vs SPI 边界投影契约（声明面）：
/// - `templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/{serviceModel.name}.java.xgen`
///   → 生成服务接口，落 `*-api` module（API 面）；
/// - `templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/beans/{messageModel.name}.java.xgen`
///   + `_gen/_{messageModel.name}.java.xgen` → 生成消息 bean（API 面，_gen/ 生成物禁手改）；
/// - `ext:serviceModuleName`（如 nop-wf-core）→ 实现 module（SPI 面）；
/// - 共享 SPI 层 = `io.nop.api.core`（nop-kernel/nop-api-core，含 DictBean）。
/// MoonBit 侧只对齐模型结构与生成契约投影，不生成 Java（WI5 承载生成物外部契约）。
#derive(Eq, Debug)
pub(all) struct ApiSpiFace {
  /// API module 名（ext:apiModuleName，如 nop-wf-api）。
  api_module_name : String
  /// SPI/实现 module 名（ext:serviceModuleName，如 nop-wf-core）。
  service_module_name : String
  /// 服务接口生成路径模板投影。
  service_interface_path : String
  /// 消息 bean 生成路径模板投影。
  message_bean_path : String
  /// _gen 生成 bean 路径模板投影。
  message_gen_bean_path : String
}

///|
pub fn ApiSpiFace::of(
  ext : ApiExtAttrs,
  api_package_name : String,
) -> ApiSpiFace {
  let pkg_path = api_package_name.replace_all(old=".", new="/")
  {
    api_module_name: ext.ext_api_module_name,
    service_module_name: ext.ext_service_module_name,
    service_interface_path: "templates/api/\{ext.ext_api_module_name}/src/main/java/\{pkg_path}/<ServiceName>.java.xgen",
    message_bean_path: "templates/api/\{ext.ext_api_module_name}/src/main/java/\{pkg_path}/beans/<MessageName>.java.xgen",
    message_gen_bean_path: "templates/api/\{ext.ext_api_module_name}/src/main/java/\{pkg_path}/beans/_gen/_<MessageName>.java.xgen",
  }
}
