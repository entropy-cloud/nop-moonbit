///|
/// INV-R1 渲染器契约（对齐上游 XPL 模板执行面 = 注入契约：上游
/// `nop-kernel/nop-codegen/.../XCodeGenerator.java` 经 `ITemplateLoader` 装载
/// `XplModel` + `xpl.invoke(IEvalScope)` 执行模板（探针 worktree
/// `nop-entropy-master` HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，
/// ISS-0045 钉）。XPL 引擎本体属 WI15 未交付 —— 本期以 `TemplateRenderer`
/// 注入契约承载模板执行点（WI15 对接后换装），内置 `MinimalRenderer` 为
/// 降级缺省实现：语义钉定（Draft Review 约束②）——
/// ① `{{var}}` 无转义直出；② `{{#each x}}...{{/each}}` 可嵌套、循环变量
///   在内层作用域遮蔽外层同名变量；③ `{{#if x}}A{{else}}B{{/if}}`，
///   falsy = None / 空串 / 空列表 / 0（含小数零）/ false；④ 未知变量 =
///   空串宽松缺省 + `strict` 开关显式 raise；⑤ `\{{` 转义输出字面 `{{`。
pub(open) trait TemplateRenderer {
  fn render(Self, tpl~ : String, scope~ : Map[String, @value.Value]) -> String raise RenderError
}

///|
/// 渲染域错误（域内 suberror，非上游 NopException 直移——错误码族 = 宿主面，
/// 以三分类归一承载：语法面/严格未知变量面/不支持值面）。
pub(all) suberror RenderError {
  RSyntax(String)
  RUnknownVar(String)
  RUnsupported(String)
}

///|
/// 错误文本归一面（task 包桥接 CodeGenError 用）。
pub fn render_error_text(e : RenderError) -> String {
  match e {
    RSyntax(m) => "render syntax error: " + m
    RUnknownVar(n) => "unknown variable: " + n
    RUnsupported(m) => "unsupported value: " + m
  }
}

///|
/// INV-R2 内置最小字符串模板渲染器（XPL 到来前的降级缺省；语义见 INV-R1
/// 钉定约束②①~⑤）。`strict` 缺省 false = 上游宽松缺省形态。
pub(all) struct MinimalRenderer {
  strict : Bool
}

///|
pub fn MinimalRenderer::new(strict~ : Bool = false) -> MinimalRenderer {
  { strict, }
}

///|
pub impl TemplateRenderer for MinimalRenderer with fn render(self, tpl~, scope~) -> String raise RenderError {
  let cs = chars_of(tpl)
  let out = StringBuilder()
  render_range(self, cs, 0, cs.length(), scope, out)
  out.to_string()
}

///|
/// 字符数组化承载（String 下标逐码元扫描）。
fn chars_of(s : String) -> Array[Char] {
  let cs : Array[Char] = []
  for ch in s {
    cs.push(ch)
  }
  cs
}

///|
fn slice_str(cs : Array[Char], from : Int32, until : Int32) -> String {
  let sb = StringBuilder()
  for i in from..<until {
    sb.write_char(cs[i])
  }
  sb.to_string()
}

///|
fn trim_str(s : String) -> String {
  let cs = chars_of(s)
  let mut a = 0
  let mut b = cs.length()
  while a < b && is_space(cs[a]) {
    a = a + 1
  }
  while b > a && is_space(cs[b - 1]) {
    b = b - 1
  }
  slice_str(cs, a, b)
}

///|
fn is_space(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\r' || c == '\n'
}

///|
fn has_prefix(s : String, prefix : String) -> Bool {
  let sc = chars_of(s)
  let pc = chars_of(prefix)
  let p = pc.length()
  if sc.length() < p {
    return false
  }
  for i in 0..<p {
    if sc[i] != pc[i] {
      return false
    }
  }
  true
}

///|
/// 在 [from, until) 内找两字符序列，返回首字符下标；未找到返回 -1。
fn find_seq(
  cs : Array[Char],
  from : Int32,
  until : Int32,
  c0 : Char,
  c1 : Char,
) -> Int32 {
  let mut i = from
  while i + 1 < until {
    if cs[i] == c0 && cs[i + 1] == c1 {
      return i
    }
    i = i + 1
  }
  -1
}

///|
/// INV-R2 主扫描：一段 [start, end) 的渲染（块体递归复用）。
fn render_range(
  r : MinimalRenderer,
  cs : Array[Char],
  start : Int32,
  end : Int32,
  scope : Map[String, @value.Value],
  out : StringBuilder,
) -> Unit raise RenderError {
  let mut i = start
  while i < end {
    // 约束⑤：`\{{` 转义 → 字面 `{{`（反斜杠被消费）。
    if i + 3 <= end && cs[i] == '\\' && cs[i + 1] == '{' && cs[i + 2] == '{' {
      out.write_string("{{")
      i = i + 3
    } else if i + 2 <= end && cs[i] == '{' && cs[i + 1] == '{' {
      let close = find_seq(cs, i + 2, end, '}', '}')
      if close < 0 {
        raise RenderError::RSyntax("unclosed {{ tag at offset " + i.to_string())
      }
      let tag = trim_str(slice_str(cs, i + 2, close))
      i = dispatch_tag(r, cs, close + 2, tag, end, scope, out)
    } else {
      out.write_char(cs[i])
      i = i + 1
    }
  }
}

///|
/// 处理单个标签；返回扫描推进点。
fn dispatch_tag(
  r : MinimalRenderer,
  cs : Array[Char],
  after_tag : Int32,
  tag : String,
  end : Int32,
  scope : Map[String, @value.Value],
  out : StringBuilder,
) -> Int32 raise RenderError {
  if has_prefix(tag, "#each") {
    let name = trim_str(tag_sub(tag, 5))
    let (body_end, _else_open, _else_body, after_close) = find_block(
      cs, after_tag, end, "each", false,
    )
    run_each(r, cs, after_tag, body_end, name, end, scope, out)
    return after_close
  }
  if has_prefix(tag, "#if") {
    let name = trim_str(tag_sub(tag, 3))
    let (block_end, else_open, else_body, after_close) = find_block(
      cs, after_tag, end, "if", true,
    )
    // 真体 = [after_tag, else 开标签起点)（无 else 时至闭标签起点）；
    // else 体 = [else 闭标签之后, 闭标签起点)。
    let body_stop = match else_open {
      Some(s) => s
      None => block_end
    }
    let else_start = match else_body {
      Some(s) => s
      None => block_end
    }
    let truthy = match lookup(r, name, scope) {
      Some(v) => !is_falsy(v)
      None => false
    }
    if truthy {
      render_range(r, cs, after_tag, body_stop, scope, out)
    } else {
      render_range(r, cs, else_start, block_end, scope, out)
    }
    return after_close
  }
  if tag == "else" || tag == "/each" || tag == "/if" {
    raise RenderError::RSyntax("unexpected tag {{" + tag + "}}")
  }
  // 普通变量：约束①直出 + 约束④未知变量策略。
  match lookup(r, tag, scope) {
    Some(v) =>
      match scalar_text(v) {
        Some(s) => out.write_string(s)
        None =>
          raise RenderError::RUnsupported(
            "non-scalar value for variable <" + tag + ">",
          )
      }
    None => ()
  }
  return after_tag
}

///|
fn tag_sub(tag : String, from : Int32) -> String {
  slice_str(chars_of(tag), from, tag.length())
}

///|
/// 查找同名块的匹配 `{{/each}}` / `{{/if}}`（含同类嵌套深度计数）；if 块
/// 额外在深度 0 处识别首个 `{{else}}`。返回（体终点，else 起点，闭标签后
/// 扫描点）。缺失闭标签 → RSyntax fail-loud（语法面错误不在宽松豁免族）。
fn find_block(
  cs : Array[Char],
  from : Int32,
  end : Int32,
  kind : String,
  allow_else : Bool,
) -> (Int32, Int32?, Int32?, Int32) raise RenderError {
  let mut depth = 0
  let mut i = from
  let mut else_open : Int32? = None
  let mut else_body : Int32? = None
  while i < end {
    let open = find_seq(cs, i, end, '{', '{')
    if open < 0 {
      break
    }
    let close = find_seq(cs, open + 2, end, '}', '}')
    if close < 0 {
      break
    }
    let tag = trim_str(slice_str(cs, open + 2, close))
    if kind == "each" {
      if has_prefix(tag, "#each") {
        depth = depth + 1
      } else if tag == "/each" {
        if depth == 0 {
          return (open, else_open, else_body, close + 2)
        }
        depth = depth - 1
      }
    } else if has_prefix(tag, "#if") {
      depth = depth + 1
    } else if tag == "else" && depth == 0 && allow_else {
      // else 开标签起点（if 体终点）+ 标签之后（else 体起点）。
      match else_open {
        None => {
          else_open = Some(open)
          else_body = Some(close + 2)
        }
        Some(_) => ()
      }
    } else if tag == "/if" {
      if depth == 0 {
        return (open, else_open, else_body, close + 2)
      }
      depth = depth - 1
    }
    i = close + 2
  }
  raise RenderError::RSyntax("missing closing {{/" + kind + "}}")
}

///|
/// 约束②：each 循环变量在内层遮蔽外层同名变量（子 scope 复制 + 覆盖）。
/// 值域：VList 逐元素；VNull 零次迭代（宽松缺省）；其余标量 RUnsupported。
fn run_each(
  r : MinimalRenderer,
  cs : Array[Char],
  body_start : Int32,
  body_end : Int32,
  name : String,
  end : Int32,
  scope : Map[String, @value.Value],
  out : StringBuilder,
) -> Unit raise RenderError {
  let _ = end
  match lookup(r, name, scope) {
    Some(@value.VList(items)) =>
      for item in items {
        let child : Map[String, @value.Value] = Map::from_array(
          scope.to_array(),
        )
        child[name] = item
        // 元素为 VMap 时键值并入内层作用域（{{name}}/{{type}} 命中元素
        // 字段；同名键覆盖外层 = 遮蔽语义的消费面）。
        match item {
          @value.VMap(entries) =>
            for k, v in entries {
              child[k] = v
            }
          _ => ()
        }
        render_range(r, cs, body_start, body_end, child, out)
      }
    Some(@value.VNull) => ()
    Some(_) =>
      raise RenderError::RUnsupported("each target is not a list: " + name)
    None => ()
  }
}

///|
/// 约束④：未知变量宽松空串 / strict 显式 raise（known VNull 亦属已知 → 空串）。
fn lookup(
  r : MinimalRenderer,
  name : String,
  scope : Map[String, @value.Value],
) -> @value.Value? raise RenderError {
  match scope.get(name) {
    Some(v) => Some(v)
    None => if r.strict { raise RenderError::RUnknownVar(name) } else { None }
  }
}

///|
/// 约束③：falsy = None / 空串 / 空列表 / 0（整数零 + 小数零）/ false；
/// VMap 恒 truthy。
fn is_falsy(v : @value.Value) -> Bool {
  match v {
    @value.VNull => true
    @value.VStr(s) => s.length() == 0
    @value.VList(items) => items.length() == 0
    @value.VInt(n) => n == 0L
    @value.VDec(d) => d.unscaled == 0L
    @value.VBool(b) => !b
    @value.VMap(_) => false
  }
}

///|
/// 标量文本化（无转义直出）；VList/VMap 非标量 → None（调用方报不支持）。
fn scalar_text(v : @value.Value) -> String? {
  match v {
    @value.VNull => Some("")
    @value.VStr(s) => Some(s)
    @value.VInt(n) => Some(n.to_string())
    @value.VDec(d) => Some(@value.dec_to_string(d))
    @value.VBool(b) => Some(if b { "true" } else { "false" })
    @value.VList(_) => None
    @value.VMap(_) => None
  }
}
