/// INV-P1 XNode 树 → AST 解析（XML 形模板 + 文本插值扫描 `${...}`）+
/// `XplError` 错误面 + xlib 标签库声明解析（声明面 only——标签实现本体经
/// 注入注册，exec 包承载内置 c: 族）。探针出处：`xpl/impl/XplCompiler.java`
/// （xpl:is/xpl:ignoreTag/xpl:slot 族属性处理）、`xpl/tags/*.java`
/// （逐标签属性校验）、`xpl/IXplTagLib/IXplTagAttribute/IXplTagSlot.java`
/// （声明面）；探针 worktree HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// （ISS-0045 钉）。

///|
/// 解析入口：模板 XML 文本 → XNode → AST。
pub fn parse_model_text(text~ : String) -> @ast.XplModel raise XplError {
  let root = @xml.xnode_from_text(text~) catch {
    e => raise XplError::PSyntax(xml_err_text(e))
  }
  parse_model(root)
}

///|
/// XNode 树 → AST：根元素按标签面派发（c:unit 体展开为模型节点序列；
/// 其余单标签 = 单节点模型；未知根标签 → PUnsupportedTag）。
pub fn parse_model(root : @xml.XNode) -> @ast.XplModel raise XplError {
  let elem = match root {
    @xml.Elem(e) => e
    @xml.Text(_) => raise XplError::PSyntax("template root must be an element")
  }
  match elem.tag {
    "c:unit" => @ast.XplModel::of(parse_body(elem))
    _ => @ast.XplModel::of([parse_node(root)])
  }
}

///|
/// 单节点解析（含 TDynamic 重入面——exec 包 xpl:is 求值后按名重派发）。
pub fn parse_node(node : @xml.XNode) -> @ast.XplNode raise XplError {
  match node {
    @xml.Text(s) => parse_text_node(s)
    @xml.Elem(e) => parse_elem(e)
  }
}

///|
/// 文本节点 → 插值扫描：`${expr}` 为插值段（表达式文本无嵌套花括号——
/// 超出即 PSyntax fail-loud）；字面 `${` 用上游决策表形 `${'$'}{` 表达
/// （`${'$'}` 本身是合法插值，求值为 `"$"`，随后 `{` 为普通文本）。
pub fn parse_text_node(text : String) -> @ast.XplNode raise XplError {
  let parts = parse_text_segments(text)
  if parts.length() == 1 {
    parts[0]
  } else if parts.length() == 0 {
    @ast.NText("")
  } else {
    @ast.NTag(
      // 多段 = 文本 + 插值交替；包裹为 c:unit 等价序列（单节点入口面）。
      @ast.TUnit(parts),
    )
  }
}

///|
/// 文本节点 → 插值段数组（体解析入口：文本/插值平铺进体序列）。
pub fn parse_text_segments(text : String) -> Array[@ast.XplNode] raise XplError {
  let cs = chars_of(text)
  let parts : Array[@ast.XplNode] = []
  let buf = StringBuilder()
  let mut i = 0
  let n = cs.length()
  while i < n {
    if cs[i] == '$' && i + 1 < n && cs[i + 1] == '{' {
      let close = find_char(cs, i + 2, n, '}')
      if close < 0 {
        raise XplError::PSyntax(
          // 注：消息文本不含字面 `$` + `{` 序列——moonc JS 后端将「字符串 +
          // to_string 拼接」模板字面量化，字面序列会破坏生成 JS（四后端门禁）。
          "unclosed interpolation marker at offset " + i.to_string(),
        )
      }
      if buf.to_string().length() > 0 {
        parts.push(@ast.NText(buf.to_string()))
        buf.reset()
      }
      let expr_text = slice_str(cs, i + 2, close)
      let expr = parse_expr_text(expr_text)
      parts.push(@ast.NInterp(expr))
      i = close + 1
    } else {
      buf.write_char(cs[i])
      i = i + 1
    }
  }
  if buf.to_string().length() > 0 {
    parts.push(@ast.NText(buf.to_string()))
  }
  parts
}

///|
/// 元素派发：slot 声明 → xpl:is 动态 → xpl:ignoreTag 原样输出 → 内置
/// c: 族 → 未知标签显式 XplError（Draft Review 约束③）。
pub fn parse_elem(e : @xml.XElem) -> @ast.XplNode raise XplError {
  match e.attrs.get("xpl:slot") {
    Some(name) =>
      return @ast.NTag(
        @ast.TSlotDecl({
          name,
          scope_vars: parse_scope_vars(e.attrs.get("xpl:slotScope")),
          body: parse_body(e),
        }),
      )
    None => ()
  }
  match e.attrs.get("xpl:is") {
    Some(expr_text) => {
      let expr = parse_expr_text(strip_braces(expr_text))
      return @ast.NTag(@ast.TDynamic(expr, @xml.Elem(e)))
    }
    None => ()
  }
  if !(e.attrs.get("xpl:ignoreTag") is None) {
    return @ast.NVerbatim(parse_verbatim(e))
  }
  parse_tag_task(e.tag, e)
}

///|
/// xpl:ignoreTag 原样输出元素：标签名 + 属性模板（全名键 `xpl:ignoreTag`
/// 自身剥除）+ 子树递归同规则。
fn parse_verbatim(e : @xml.XElem) -> @ast.VerbatimElem raise XplError {
  let attrs : Array[(String, Array[@ast.AttrSeg])] = []
  for k, v in e.attrs {
    if k == "xpl:ignoreTag" {
      continue
    }
    attrs.push((k, parse_attr_template(v)))
  }
  let body : Array[@ast.XplNode] = []
  for c in e.children {
    body.push(parse_node(c))
  }
  { tag: e.tag, attrs, body, }
}

///|
/// 属性值 → 模板段：含 `{` 即表达式段扫描（`{expr}`；字面 `{` 上游经
/// 前缀配置，最小面不支持——出现即 PSyntax）。
pub fn parse_attr_template(
  value : String,
) -> Array[@ast.AttrSeg] raise XplError {
  let cs = chars_of(value)
  let segs : Array[@ast.AttrSeg] = []
  let buf = StringBuilder()
  let mut i = 0
  let n = cs.length()
  while i < n {
    if cs[i] == '{' {
      let close = find_char(cs, i + 1, n, '}')
      if close < 0 {
        // 非模板属性值：整段按文本承接。
        buf.write_char(cs[i])
        i = i + 1
      } else {
        if buf.to_string().length() > 0 {
          segs.push(@ast.AText(buf.to_string()))
          buf.reset()
        }
        segs.push(@ast.AExpr(parse_expr_text(slice_str(cs, i + 1, close))))
        i = close + 1
      }
    } else if cs[i] == '$' && i + 1 < n && cs[i + 1] == '{' {
      // `${expr}` 属性模板段：`$` 为插值标记不落文本（与 `{expr}` 同义）。
      i = i + 1
    } else {
      buf.write_char(cs[i])
      i = i + 1
    }
  }
  if buf.to_string().length() > 0 {
    segs.push(@ast.AText(buf.to_string()))
  }
  if segs.length() == 0 {
    segs.push(@ast.AText(""))
  }
  segs
}

///|
/// 属性值 → 单表达式（内置标签属性面 = 表达式文本直承；外包 `{}` 兼容
/// 剥除——对齐 parseAttrTemplateExpr 同源）。
pub fn parse_attr_expr(value : String) -> @xlang.Expr raise XplError {
  parse_expr_text(strip_braces(value))
}

///|
/// 内置标签派发（属性校验面逐标签对齐上游 tags/*.java：checkArgNames
/// 未知属性 PSyntax、必备属性缺失 PSyntax）。
fn parse_tag_task(tag : String, e : @xml.XElem) -> @ast.XplNode raise XplError {
  if !@ast.is_builtin_tag(tag) {
    raise XplError::PUnsupportedTag(
      "tag <" + tag + "> is not in the pinned built-in surface",
    )
  }
  match tag {
    "c:unit" => @ast.NTag(@ast.TUnit(parse_body(e)))
    "c:for" => @ast.NTag(parse_for(e))
    "c:if" => @ast.NTag(@ast.TIf(require_expr(e, "test"), parse_body(e)))
    "c:choose" => parse_choose(e)
    "c:when" =>
      raise XplError::PSyntax("<c:when> is only valid inside <c:choose>")
    "c:otherwise" =>
      raise XplError::PSyntax("<c:otherwise> is only valid inside <c:choose>")
    "c:var" => {
      let name = require_attr(e, "name")
      @ast.NTag(@ast.TVar(name, require_expr(e, "value")))
    }
    "c:out" => @ast.NTag(parse_out(e))
    "c:print" => {
      check_no_attrs(e, "c:print")
      @ast.NTag(@ast.TPrint(parse_body(e)))
    }
    "c:break" => {
      check_no_attrs(e, "c:break")
      check_no_children(e, "c:break")
      @ast.NTag(@ast.TBreak)
    }
    "c:continue" => {
      check_no_attrs(e, "c:continue")
      check_no_children(e, "c:continue")
      @ast.NTag(@ast.TContinue)
    }
    _ =>
      raise XplError::PUnsupportedTag(
        "tag <" + tag + "> is not in the pinned built-in surface",
      )
  }
}

///|
/// c:for：var 必备；items 与 begin/end 互斥（ForTagCompiler
/// ERR_XPL_FOR_TAG_NOT_ALLOW_BOTH_ITEMS_AND_BEGIN_END 面）；items 或
/// begin+end 二选一必备。
fn parse_for(e : @xml.XElem) -> @ast.XplTask raise XplError {
  check_arg_names(e, "c:for", ["var", "items", "index", "begin", "end", "step"])
  let var_ = require_attr(e, "var")
  let index = e.attrs.get("index")
  let items = attr_expr_opt(e, "items")
  let begin = attr_expr_opt(e, "begin")
  let end = attr_expr_opt(e, "end")
  let step = attr_expr_opt(e, "step")
  if items is None {
    if begin is None && end is None {
      raise XplError::PSyntax("<c:for> requires items or begin+end")
    }
    if begin is None {
      raise XplError::PSyntax("<c:for> range form requires begin")
    }
    if end is None {
      raise XplError::PSyntax("<c:for> range form requires end")
    }
  } else if !(begin is None) || !(end is None) {
    raise XplError::PSyntax("<c:for> does not allow both items and begin/end")
  }
  @ast.TFor({ var_, index, items, begin, end, step, body: parse_body(e), })
}

///|
/// c:choose：子节点仅 c:when/c:otherwise（otherwise 单 slot 收尾 =
/// ChooseTagCompiler 面）；无 when → PSyntax。
fn parse_choose(e : @xml.XElem) -> @ast.XplNode raise XplError {
  let whens : Array[@ast.WhenArm] = []
  let mut otherwise : Array[@ast.XplNode]? = None
  for c in e.children {
    let ce = match c {
      @xml.Elem(ce) => ce
      @xml.Text(_) =>
        raise XplError::PSyntax("<c:choose> children must be tags")
    }
    match ce.tag {
      "c:when" =>
        whens.push({ cond: require_expr(ce, "test"), body: parse_body(ce), })
      "c:otherwise" => {
        if otherwise is Some(_) {
          raise XplError::PSyntax("duplicate <c:otherwise> slot")
        }
        otherwise = Some(parse_body(ce))
      }
      _ =>
        raise XplError::PUnsupportedTag(
          "tag <" + ce.tag + "> is not valid inside <c:choose>",
        )
    }
  }
  if whens.is_empty() {
    raise XplError::PSyntax("<c:choose> requires at least one <c:when>")
  }
  @ast.NTag(@ast.TChoose(whens, otherwise))
}

///|
/// c:out：value 与体二选一；有 value 时禁止子节点
/// （ERR_XPL_OUT_TAG_NOT_ALLOW_CHILD 面）；escape 缺省 xml。
fn parse_out(e : @xml.XElem) -> @ast.XplTask raise XplError {
  check_arg_names(e, "c:out", ["value", "escape"])
  let escape = match e.attrs.get("escape") {
    Some("xml") => @ast.EXml
    Some("none") => @ast.ENone
    Some(other) =>
      raise XplError::PSyntax("unknown escape mode <" + other + "> for c:out")
    None => @ast.EXml
  }
  let value = attr_expr_opt(e, "value")
  if !(value is None) && e.children.length() > 0 {
    raise XplError::PSyntax("<c:out> with value does not allow children")
  }
  let body : Array[@ast.XplNode]? = if value is None {
    Some(parse_body(e))
  } else {
    None
  }
  @ast.TOut({ value, body, escape, })
}

///|
/// xpl:slotScope 属性 → 变量名数组（逗号分隔，空白剥除；空 → 空）。
fn parse_scope_vars(v : String?) -> Array[String] {
  match v {
    None => []
    Some(s) => {
      let names : Array[String] = []
      for part in s.split(",") {
        let t = trim_str(part.to_owned())
        if t.length() > 0 {
          names.push(t)
        }
      }
      names
    }
  }
}

///|
/// 体节点序列：子节点逐个 parse_node（文本节点多段时由 parse_text_node
/// 平铺——此处仅收集，不平铺展开以保持模型一一对应）。
pub fn parse_body(e : @xml.XElem) -> Array[@ast.XplNode] raise XplError {
  let body : Array[@ast.XplNode] = []
  for c in e.children {
    match c {
      @xml.Text(s) =>
        for seg in parse_text_segments(s) {
          body.push(seg)
        }
      @xml.Elem(_) => body.push(parse_node(c))
    }
  }
  body
}

///|
/// 属性名白名单校验（checkArgNames 面）；`xpl:*` 全名键豁免（上游
/// XPL_ATTRS 族在编译器层统一消费）。
fn check_arg_names(
  e : @xml.XElem,
  tag : String,
  allowed : Array[String],
) -> Unit raise XplError {
  for k, _ in e.attrs {
    if k.contains(":") {
      continue
    }
    let mut ok = false
    for a in allowed {
      if a == k {
        ok = true
        break
      }
    }
    if !ok {
      raise XplError::PSyntax("unknown attribute <" + k + "> on <" + tag + ">")
    }
  }
}

///|
fn check_no_attrs(e : @xml.XElem, tag : String) -> Unit raise XplError {
  check_arg_names(e, tag, [])
}

///|
fn check_no_children(e : @xml.XElem, tag : String) -> Unit raise XplError {
  if e.children.length() > 0 {
    raise XplError::PSyntax("<" + tag + "> does not allow children")
  }
}

///|
fn require_attr(e : @xml.XElem, name : String) -> String raise XplError {
  match e.attrs.get(name) {
    Some(v) => v
    None => raise XplError::PSyntax("missing required attribute <" + name + ">")
  }
}

///|
fn require_expr(e : @xml.XElem, name : String) -> @xlang.Expr raise XplError {
  parse_attr_expr(require_attr(e, name))
}

///|
fn attr_expr_opt(e : @xml.XElem, name : String) -> @xlang.Expr? raise XplError {
  match e.attrs.get(name) {
    Some(v) => Some(parse_attr_expr(v))
    None => None
  }
}

///|
/// `{expr}` 外包剥除（单包裹形）；`${expr}` 插值前缀形（Nop
/// parseAttrTemplateExpr 属性表达式 ${expr}/{expr} 双形面，WI7 gen 通道
/// 冻结 case `items='${[1,2]}'` 实测锚）——二者均剥壳；非包裹原样。
fn strip_braces(v : String) -> String {
  let cs = chars_of(v)
  let n = cs.length()
  if n >= 2 && cs[0] == '{' && cs[n - 1] == '}' {
    let inner = slice_str(cs, 1, n - 1)
    if !inner.contains("{") {
      return trim_str(inner)
    }
  }
  if n >= 3 && cs[0] == '$' && cs[1] == '{' && cs[n - 1] == '}' {
    let inner = slice_str(cs, 2, n - 1)
    if !inner.contains("{") {
      return trim_str(inner)
    }
  }
  trim_str(v)
}
