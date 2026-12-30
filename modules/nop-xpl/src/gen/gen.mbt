/// WI7 gen 通道面：`xpl.render` gen 通道（Nop `nop-kernel-cli gen`）的外部
/// 渲染语义投影——模板目录装载（`.xgen`/`.xrun` 作 XPL 执行、非模板文件
/// 逐字节复制、`@` 前缀忽略、空产物删除）、产物捕获（目标词法序）、
/// c:include 文件解析（gen 通道内联；parse/exec 单模型主面口径不变——
/// owner doc §11.2 表行）与输出模式 prolog 面（html 输出模式 element
/// 输出形态，owner doc §11.3 决策表 / 偏差 D-7）。
///
/// 落位裁决（WI7 Phase-2 首日，Coordinator ruling 3/7）：gen 通道面落
/// **module 层**（本包），runner 只留薄 adapter 信封——理由：c:include
/// 文件解析与 element 输出模式是模板语义（模板面），与 exec 单模型渲染
/// 同属 `nop-xpl` 归属；runner 层落它会造成 runner 携带模板语义的第二套
/// 实现（违背 WI6「不重建第二套语义」判据）。`modules/nop-xpl` README
/// 降级表已随本面如实更新（c:include 在 gen 通道面内落）。
///
/// Nop 实名锚（oracle @ cc59fa9ab0，probe 2026-12-30，owner doc §11.1）：
/// - `TemplateFileGenerator.isTplFile` = `.xgen`/`.xrun`；非模板
///   `resource.saveToResource` 逐字节复制；目标名仅剥 `.xgen` 后缀；
/// - `shouldIgnoreTpl` = `@` 前缀；空产物 `remove-empty-resource` 删除；
/// - `.xrun` 输出丢弃（DiscardOutputStream）；`.xrun` 内文本输出 →
///   `nop.err.xlang.xpl.not-allow-output` 显式拒绝 [V]；
/// - 普通元素（非 `c:` 前缀）= 输出元素（tpl-xml.xpl `<div>` 渲染 [V]）；
///   未知 `c:` 标签 → not-allow-unknown-tag 拒绝 [V]；
/// - prolog 形态 = `<?xml version="1.0" encoding="UTF-8" ?>\n`（element
///   根模板一次前置）[V]。
///
/// 错误码映射不落本面（Coordinator ruling 6：adapter 层逐 case 映射，
/// owner doc §11.4 D-6 表）；本面只产类型化 `GenError`。

///|
/// html 输出模式 element 产物 prolog（Nop `XNode.saveToWriter`
/// includeProlog 文本形态锚，[S]+[V] probe 2026-12-30）。
pub const XML_PROLOG : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n"

///|
/// gen 通道类型化失败面（不携带映射码——映射在 runner adapter，D-6）。
pub(all) enum GenError {
  /// 模板装载/解析/渲染失败（文件路径 + parse/exec 域原因）。
  GTemplate(String, @parse.XplError)
  /// `.xrun` 模板渲染出非空产物（Nop not-allow-output 显式拒绝面 [V]）。
  GXrunOutput(String)
  /// include 链断裂（目标文件缺失 / 循环包含）。
  GInclude(String, String)
}

///|
/// gen 通道一条产物：`file` = 模板目录内目标相对路径（`render` /
/// `tpl-text.xpl`），`copied` = 非模板文件逐字节复制面。
pub(all) struct GenOutput {
  file : String
  text : String
  copied : Bool
}

///|
/// `TemplateFileGenerator.isTplFile` 投影：`.xgen`/`.xrun` 后缀为模板 [S]。
pub fn is_gen_template_file(name : String) -> Bool {
  ends_with(name, ".xgen") || ends_with(name, ".xrun")
}

///|
/// 目标文件名：仅剥 `.xgen` 后缀（processTpl 仅剥 XGEN_FILE_SUFFIX [S]；
/// `.xrun` 产物不存在，目标名不影响输出面）。
pub fn gen_target_name(name : String) -> String {
  if ends_with(name, ".xgen") {
    slice_str(name, 0, name.length() - 5)
  } else {
    name
  }
}

///|
fn ends_with(s : String, suffix : String) -> Bool {
  s.length() >= suffix.length() &&
  s[s.length() - suffix.length():].to_owned() == suffix
}

///|
fn starts_with(s : String, prefix : String) -> Bool {
  s.length() >= prefix.length() && s[0:prefix.length()] == prefix
}

///|
fn slice_str(s : String, from : Int32, until : Int32) -> String {
  s[from:until].to_owned()
}

///|
/// 词法序键列表（产物枚举顺序 = 目录内文件名词法序；Nop resource children
/// 枚举顺序未逐项对账 [U]，偏差 D-9——冻结 case 单执行模板 + 复制件不受
/// 排序影响）。
fn sorted_keys(files : Map[String, String]) -> Array[String] {
  let keys : Array[String] = []
  for k, _ in files {
    keys.push(k)
  }
  keys.sort()
  keys
}

///|
/// gen 通道主入口：模板目录内存文件树 + 根作用域 → 产物列表（目标词法
/// 序；空产物已删除；错误为类型化 `GenError`，fail-loud 无静默降级）。
pub fn render_gen_dir(
  files : Map[String, String],
  scope : @exec.Scope,
) -> Result[Array[GenOutput], (String, GenError)] {
  let outputs : Array[GenOutput] = []
  for name in sorted_keys(files) {
    if starts_with(name, "@") {
      // shouldIgnoreTpl 投影：`@` 前缀文件/目录忽略 [S]+[V]。
      continue
    }
    if !is_gen_template_file(name) {
      // 非模板文件逐字节复制（renderTemplate copy 分支 [S]+[V]）。
      outputs.push({
        file: gen_target_name(name),
        text: files[name],
        copied: true,
      })
      continue
    }
    let visited : Array[String] = []
    match render_gen_unit(files, name, scope, visited) {
      Ok(text) =>
        if ends_with(name, ".xrun") {
          // .xrun 输出丢弃面：非空产物 = not-allow-output 显式拒绝 [V]。
          if text.length() > 0 {
            return Err((name, GXrunOutput(name)))
          }
          // 空产物删除（remove-empty-resource 分支 [S]+[V]）。
        } else if text.length() > 0 {
          outputs.push({ file: gen_target_name(name), text, copied: false, })
        }
      Err((f, e)) => return Err((f, e))
    }
  }
  Ok(outputs)
}

///|
/// 渲染单个模板文件（include 解析内联；visited 防循环包含）。返回产物文本。
fn render_gen_unit(
  files : Map[String, String],
  path : String,
  scope : @exec.Scope,
  visited : Array[String],
) -> Result[String, (String, GenError)] {
  if contains_string(visited, path) {
    return Err((path, GInclude(path, "include cycle at \{path}")))
  }
  visited.push(path)
  let text = match files.get(path) {
    Some(t) => t
    None =>
      return Err((path, GInclude(path, "include target not found: \{path}")))
  }
  let root : @xml.XNode = @xml.xnode_from_text(text~) catch {
    e => {
      let why = match e {
        @xml.XmlError::XmlSyntax(msg, _, _) => msg
        @xml.XmlError::XmlUnsupported(msg, _, _) => msg
      }
      return Err(
        (path, GTemplate(path, @parse.PSyntax("malformed xml: \{why}"))),
      )
    }
  }
  match root {
    @xml.Text(_) =>
      // 纯文本根：插值扫描直出（无 prolog；文本构造无 element 输出 [V]）。
      try {
        match render_nodes(path, [@parse.parse_text_node(text)], scope) {
          Ok(t) => Ok(t)
          Err(e) => Err(e)
        }
      } catch {
        err => Err((path, GTemplate(path, err)))
      }
    @xml.Elem(e) => {
      let tag = e.tag
      if tag == "c:include" {
        // c:include gen 通道内联解析（owner doc §11.2 表行； WI7 落位裁决）。
        let src = match e.attrs.get("src") {
          Some(s) => s
          None =>
            return Err(
              (path, GTemplate(path, @parse.PSyntax("c:include missing src"))),
            )
        }
        let target = resolve_rel(path, src)
        match render_gen_unit(files, target, scope, visited) {
          Ok(inner) => Ok(inner)
          Err(e) => Err(e)
        }
      } else if starts_with(tag, "c:") {
        // c: 族 → 主面 parse（未知 c: 标签 → PUnsupportedTag，D-6a 源）。
        Ok(render_model(@parse.parse_model(root), scope)) catch {
          err => Err((path, GTemplate(path, err)))
        }
      } else {
        // 普通 element = 输出元素（Nop 默认输出元素面；tpl-xml `<div>`
        // 渲染 [V]）→ html 输出模式 prolog 前置（D-7 单规则 [V]）。
        try {
          let node = gen_output_elem(e)
          match render_nodes(path, [node], scope) {
            Ok(t) => Ok(XML_PROLOG + t)
            Err(e) => Err(e)
          }
        } catch {
          err => Err((path, GTemplate(path, err)))
        }
      }
    }
  }
}

///|
/// 主面单模型渲染（缺省 `XlangEvaluator` 直通 `nop-xlang::eval`——零重实现）。
fn render_model(
  model : @ast.XplModel,
  scope : @exec.Scope,
) -> String raise @parse.XplError {
  let ev : @exec.XlangEvaluator = @exec.XlangEvaluator::new()
  let engine = @exec.XplEngine::new(evaluator=ev)
  engine.render(model~, scope~)
}

///|
fn render_nodes(
  path : String,
  nodes : Array[@ast.XplNode],
  scope : @exec.Scope,
) -> Result[String, (String, GenError)] {
  Ok(render_model(@ast.XplModel::of(nodes), scope)) catch {
    e => Err((path, GTemplate(path, e)))
  }
}

///|
/// gen 通道输出元素构造：非 `c:`/非内置元素 → `NVerbatim`（属性模板段
/// 与子树复用主面 pub 面 `parse_attr_template`/`parse_node`——不重建
/// 属性插值语义）。`c:` 前缀未知标签委托主面（→ PUnsupportedTag）。
fn gen_output_elem(e : @xml.XElem) -> @ast.XplNode raise @parse.XplError {
  if starts_with(e.tag, "c:") || @ast.is_builtin_tag(e.tag) {
    return @parse.parse_node(@xml.Elem(e))
  }
  let attrs : Array[(String, Array[@ast.AttrSeg])] = []
  for k, v in e.attrs {
    attrs.push((k, @parse.parse_attr_template(v)))
  }
  let body : Array[@ast.XplNode] = []
  for c in e.children {
    body.push(gen_parse_node(c))
  }
  @ast.NVerbatim({ tag: e.tag, attrs, body, })
}

///|
fn gen_parse_node(n : @xml.XNode) -> @ast.XplNode raise @parse.XplError {
  match n {
    @xml.Text(s) => @parse.parse_text_node(s)
    @xml.Elem(e) => gen_output_elem(e)
  }
}

///|
/// 相对路径解析：include src 相对包含文件所在目录（Nop
/// StringHelper.absolutePath(tplDir, src) 投影；冻结 case 目录平面）。
fn resolve_rel(path : String, src : String) -> String {
  if starts_with(src, "/") {
    return slice_str(src, 1, src.length())
  }
  let mut idx = -1
  for i in 0..<path.length() {
    if path.get_char(i) == Some('/') {
      idx = i
    }
  }
  if idx < 0 {
    src
  } else {
    slice_str(path, 0, idx + 1) + src
  }
}

///|
fn contains_string(items : Array[String], v : String) -> Bool {
  for x in items {
    if x == v {
      return true
    }
  }
  false
}
