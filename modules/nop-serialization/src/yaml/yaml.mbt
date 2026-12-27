/// INV-Y YAML 范围声明 + Y1 声明子集裁决（契约来源：
/// docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md §3(c)/§4；
/// Nop 证据：YamlParser.java:38/:85 snakeyaml 依赖、CollectYamlJsonHandler 的「YAML→JSON 事件」等价出口）。
///
/// 子集：block mapping / block sequence / plain scalar / 引号标量 / 注释跳过。
/// 超范围（锚点 &、别名 *、多文档 ---、flow 风格 [..]/{..}、块标量 |/>、tag !!）
/// 显式报 `YamlError::YamlUnsupported`——不静默错读（INV-Y）。

///|
/// YAML 解析错误（域 suberror，nop-core error 域规范：显式分类 + 行定位）
#derive(Eq, Debug)
pub(all) suberror YamlError {
  /// 子集内语法错误：(描述, 行号)
  YamlSyntax(String, Int32)
  /// 超出声明子集（INV-Y：显式降级，不静默错读）：(特性, 行号)
  YamlUnsupported(String, Int32)
}

///|
/// 预处理后的物理行：缩进列 + 去注释内容 + 源行号
priv struct YLine {
  indent : Int32
  text : String
  no : Int32
}

///|
/// 行游标（parse_block 递归共享）
priv struct YCursor {
  lines : Array[YLine]
  mut idx : Int32
}

///|
/// 去注释/空行，保留缩进；行内 `#` 仅在引号外且前面是空白/行首时视为注释
fn split_lines(text : String) -> Array[YLine] {
  let out : Array[YLine] = []
  let raw_lines = text.split("\n")
  for i, raw in raw_lines {
    let no = i + 1
    // 展开制表符按 4 空格（YAML 禁 tab 缩进，这里做保守替换并记录）
    let mut line = ""
    for j in 0..<raw.length() {
      match raw.get_char(j) {
        Some('\t') => line = line + "    "
        Some(c) => line = line + c.to_string()
        None => ()
      }
    }
    // 定位引号外注释起点
    let cut = comment_start(line)
    if cut >= 0 {
      line = line[0:cut].to_owned()
    }
    // 剩余右侧空白去除
    line = trim_right(line)
    let mut indent = 0
    for j in 0..<line.length() {
      match line.get_char(j) {
        Some(' ') => indent = indent + 1
        _ => break
      }
    }
    let content = line[indent:].to_owned()
    if content.length() == 0 {
      continue
    }
    out.push({ indent, text: content, no, })
  }
  out
}

///|
/// 引号外 `#` 注释起点（前面需为行首或空白）；无 → -1
fn comment_start(line : String) -> Int32 {
  let mut in_single = false
  let mut in_double = false
  let mut escaped = false
  let mut prev_ws = true
  let mut skip_next = false
  for i in 0..<line.length() {
    if skip_next {
      skip_next = false
      prev_ws = false
      continue
    }
    let c = line.get_char(i).unwrap()
    if in_double {
      if escaped {
        escaped = false
      } else if c == '\\' {
        escaped = true
      } else if c == '"' {
        in_double = false
      }
    } else if in_single {
      if c == '\'' {
        // '' 转义：两个相邻单引号
        if line.get_char(i + 1) == Some('\'') {
          skip_next = true
        } else {
          in_single = false
        }
      }
    } else if c == '"' {
      in_double = true
    } else if c == '\'' {
      in_single = true
    } else if c == '#' && prev_ws {
      return i
    }
    prev_ws = c == ' ' || c == '\t'
  }
  -1
}

///|
fn trim_left(s : String) -> String {
  let mut start = 0
  while start < s.length() {
    match s.get_char(start) {
      Some(' ') | Some('\t') => start = start + 1
      _ => break
    }
  }
  s[start:].to_owned()
}

///|
fn trim_right(s : String) -> String {
  let mut end = s.length()
  while end > 0 {
    match s.get_char(end - 1) {
      Some(' ') | Some('\r') => end = end - 1
      _ => break
    }
  }
  s[0:end].to_owned()
}

///|
/// 标量自动定型：bool/null → 字面；整数 → VInt；小数 → VDec；其余 → VStr
fn plain_scalar(s : String) -> @value.Value {
  if s == "true" {
    return @value.VBool(true)
  }
  if s == "false" {
    return @value.VBool(false)
  }
  if s == "null" || s == "~" {
    return @value.VNull
  }
  // 数值（可带负号；纯数字或含单个小数点）
  let body = if s.length() > 0 && s.get_char(0) == Some('-') {
    s[1:].to_owned()
  } else {
    s
  }
  let mut all_numeric = body.length() > 0
  let mut has_dot = false
  for i in 0..<body.length() {
    match body.get_char(i) {
      Some('.') => if has_dot { all_numeric = false } else { has_dot = true }
      Some(c) if c >= '0' && c <= '9' => ()
      _ => all_numeric = false
    }
  }
  if !all_numeric {
    return @value.VStr(s)
  }
  if !has_dot {
    return match parse_int64(s) {
      Some(i) => @value.VInt(i)
      None => @value.VStr(s)
    }
  }
  match @value.dec_parse(s) {
    Some(d) => @value.VDec(d)
    None => @value.VStr(s)
  }
}

///|
fn parse_int64(s : String) -> Int64? {
  let neg = s.length() > 0 && s.get_char(0) == Some('-')
  let body = if neg { s[1:].to_owned() } else { s }
  let mut v : Int64 = 0
  for i in 0..<body.length() {
    match body.get_char(i) {
      Some(c) if c >= '0' && c <= '9' =>
        v = v * 10L + (c.to_int() - 48).to_int64()
      _ => return None
    }
  }
  if body.length() == 0 {
    return None
  }
  Some(if neg { -v } else { v })
}

///|
/// 引号标量解析：`"…"`（\n/\t/\\"/\\\\ 转义）与 `'…'`（'' → '）。
/// 输入为去掉缩进的行内容；返回 (值, 引号段后剩余内容)
fn parse_quoted(
  s : String,
  no : Int32,
) -> (@value.Value, String) raise YamlError {
  let quote = s.get_char(0).unwrap()
  let mut out = ""
  let mut i = 1
  while i < s.length() {
    match s.get_char(i) {
      Some(c) if c == quote => {
        if quote == '\'' && s.get_char(i + 1) == Some('\'') {
          out = out + "'"
          i = i + 2
          continue
        }
        return (@value.VStr(out), s[i + 1:].to_owned())
      }
      Some('\\') if quote == '"' =>
        match s.get_char(i + 1) {
          Some('n') => {
            out = out + "\n"
            i = i + 2
          }
          Some('t') => {
            out = out + "\t"
            i = i + 2
          }
          Some('"') => {
            out = out + "\""
            i = i + 2
          }
          Some('\\') => {
            out = out + "\\"
            i = i + 2
          }
          _ => raise YamlError::YamlSyntax("unsupported escape", no)
        }
      Some(c) => {
        out = out + c.to_string()
        i = i + 1
      }
      None => break
    }
  }
  raise YamlError::YamlSyntax("unterminated quoted scalar", no)
}

///|
/// 超子集特性显式拦截（INV-Y）
fn check_unsupported(line : YLine) -> Unit raise YamlError {
  let t = line.text
  if t == "---" || t == "..." {
    raise YamlError::YamlUnsupported("multi-document stream", line.no)
  }
  // 引号外全行扫描：锚点/别名/tag/flow/块标量指示符一律显式降级（INV-Y）
  let mut in_single = false
  let mut in_double = false
  let mut escaped = false
  let mut skip_next = false
  let mut prev_colon = false
  let mut prev_ws = true
  for i in 0..<t.length() {
    if skip_next {
      skip_next = false
      continue
    }
    let c = t.get_char(i).unwrap()
    if in_double {
      if escaped {
        escaped = false
      } else if c == '\\' {
        escaped = true
      } else if c == '"' {
        in_double = false
      }
      prev_ws = false
      continue
    }
    if in_single {
      if c == '\'' {
        if t.get_char(i + 1) == Some('\'') {
          skip_next = true
        } else {
          in_single = false
        }
      }
      prev_ws = false
      continue
    }
    match c {
      '&' => raise YamlError::YamlUnsupported("anchor", line.no)
      '*' => raise YamlError::YamlUnsupported("alias", line.no)
      '!' => raise YamlError::YamlUnsupported("tag", line.no)
      '[' => raise YamlError::YamlUnsupported("flow sequence", line.no)
      ']' => raise YamlError::YamlUnsupported("flow sequence", line.no)
      '{' => raise YamlError::YamlUnsupported("flow mapping", line.no)
      '}' => raise YamlError::YamlUnsupported("flow mapping", line.no)
      '|' =>
        if prev_colon || prev_ws {
          raise YamlError::YamlUnsupported("literal block scalar", line.no)
        }
      '>' =>
        if prev_colon || prev_ws {
          raise YamlError::YamlUnsupported("folded block scalar", line.no)
        }
      ':' =>
        if t.get_char(i + 1) == None || t.get_char(i + 1) == Some(' ') {
          prev_colon = true
          prev_ws = false
          continue
        }
      '"' => in_double = true
      '\'' => in_single = true
      _ => ()
    }
    prev_ws = c == ' '
    if c != ':' {
      prev_colon = false
    }
  }
}

///|
/// 声明子集解析入口：YAML 文本 → Value（INV-Y；超范围显式 YamlUnsupported）
pub fn yaml_to_value(text~ : String) -> @value.Value raise YamlError {
  let lines = split_lines(text)
  if lines.length() == 0 {
    return @value.VNull
  }
  for ln in lines {
    check_unsupported(ln)
  }
  let cur = { lines, idx: 0, }
  let v = parse_block(cur, lines[0].indent)
  // 子集内一个文档只允许一个根节点
  if cur.idx < cur.lines.length() {
    raise YamlError::YamlSyntax(
      "trailing content after root node",
      cur.lines[cur.idx.to_int()].no,
    )
  }
  v
}

///|
/// 递归块解析：从 cur.idx 起，解析缩进 == indent 的块（map 或 seq）
fn parse_block(cur : YCursor, indent : Int32) -> @value.Value raise YamlError {
  if cur.idx >= cur.lines.length() {
    return @value.VNull
  }
  let first = cur.lines[cur.idx.to_int()]
  if first.text.has_prefix("- ") || first.text == "-" {
    return parse_seq(cur, indent)
  }
  parse_map(cur, indent)
}

///|
fn parse_seq(cur : YCursor, indent : Int32) -> @value.Value raise YamlError {
  let items : Array[@value.Value] = []
  while cur.idx < cur.lines.length() {
    let ln = cur.lines[cur.idx.to_int()]
    if ln.indent < indent {
      break
    }
    if ln.indent > indent {
      raise YamlError::YamlSyntax("unexpected indentation", ln.no)
    }
    if !(ln.text.has_prefix("- ") || ln.text == "-") {
      break
    }
    let rest = if ln.text == "-" { "" } else { ln.text[2:].to_owned() }
    if rest.length() == 0 {
      // 嵌套块条目
      cur.idx = cur.idx + 1
      if cur.idx < cur.lines.length() &&
        cur.lines[cur.idx.to_int()].indent > indent {
        items.push(parse_block(cur, cur.lines[cur.idx.to_int()].indent))
      } else {
        items.push(@value.VNull)
      }
    } else {
      let rest_trim = trim_left(rest)
      match rest_trim.get_char(0) {
        Some('"') | Some('\'') => {
          // 引号标量条目
          let (v, trailing) = parse_quoted(rest_trim, ln.no)
          if trim_right(trailing).length() != 0 {
            raise YamlError::YamlSyntax("trailing content after scalar", ln.no)
          }
          cur.idx = cur.idx + 1
          items.push(v)
        }
        _ =>
          if has_key_sep(rest_trim) {
            // 内联 map 首键：把 "- " 重写为空格后按同缩进内容递归
            let virtual_indent = ln.indent + 2
            // 虚拟行：缩进列即内容列（text 不再带前导空格）
            cur.lines[cur.idx.to_int()] = {
              indent: virtual_indent,
              text: rest,
              no: ln.no,
            }
            items.push(parse_block(cur, virtual_indent))
          } else {
            // 纯标量条目
            cur.idx = cur.idx + 1
            items.push(plain_scalar(trim_right(rest_trim)))
          }
      }
    }
  }
  @value.VList(items)
}

///|
fn parse_map(cur : YCursor, indent : Int32) -> @value.Value raise YamlError {
  let m : Map[String, @value.Value] = Map([])
  while cur.idx < cur.lines.length() {
    let ln = cur.lines[cur.idx.to_int()]
    if ln.indent < indent {
      break
    }
    if ln.indent > indent {
      raise YamlError::YamlSyntax("unexpected indentation", ln.no)
    }
    if ln.text.has_prefix("- ") || ln.text == "-" {
      break
    }
    // 定位 `key:`（键可为引号标量；引号外首个 `: ` 为分隔）
    let sep = find_key_sep(ln.text, ln.no)
    let (key, rest) = sep
    cur.idx = cur.idx + 1
    if rest.length() == 0 {
      // 嵌套块值
      if cur.idx < cur.lines.length() &&
        cur.lines[cur.idx.to_int()].indent > indent {
        m[key] = parse_block(cur, cur.lines[cur.idx.to_int()].indent)
      } else {
        m[key] = @value.VNull
      }
    } else {
      // 行内值：引号标量或 plain 标量；子集内不允许行内嵌套集合
      let rest_trim = trim_left(rest)
      let v = match rest_trim.get_char(0) {
        Some('"') | Some('\'') => {
          let (v, trailing) = parse_quoted(rest_trim, ln.no)
          if trim_right(trailing).length() != 0 {
            raise YamlError::YamlSyntax("trailing content after scalar", ln.no)
          }
          v
        }
        _ => plain_scalar(trim_right(rest_trim))
      }
      m[key] = v
    }
  }
  @value.VMap(m)
}

///|
/// 纯检测：行内是否存在键分隔 `:`（引号外、后随空白/行尾）；无 raise 面，
/// 供 seq 内联条目的 map/标量分派。
fn has_key_sep(text : String) -> Bool {
  let mut in_single = false
  let mut in_double = false
  let mut escaped = false
  let mut skip_next = false
  for i in 0..<text.length() {
    if skip_next {
      skip_next = false
      continue
    }
    let c = text.get_char(i).unwrap()
    if in_double {
      if escaped {
        escaped = false
      } else if c == '\\' {
        escaped = true
      } else if c == '"' {
        in_double = false
      }
      continue
    }
    if in_single {
      if c == '\'' {
        if text.get_char(i + 1) == Some('\'') {
          skip_next = true
        } else {
          in_single = false
        }
      }
      continue
    }
    if c == '"' {
      in_double = true
    } else if c == '\'' {
      in_single = true
    } else if c == ':' {
      let after = text.get_char(i + 1)
      if after == None || after == Some(' ') {
        return true
      }
    }
  }
  false
}

///|
/// 定位键分隔 `:`（引号外、且后随空白或行尾）；键为引号标量时先解引号。
/// 返回 (键, 冒号后内容)
fn find_key_sep(text : String, no : Int32) -> (String, String) raise YamlError {
  if text.get_char(0) == Some('"') || text.get_char(0) == Some('\'') {
    let (v, rest) = parse_quoted(text, no)
    match rest {
      r =>
        if r.length() > 0 && r.get_char(0) == Some(':') {
          return (as_key(v), r[1:].to_owned())
        } else {
          raise YamlError::YamlSyntax("expected ':' after quoted key", no)
        }
    }
  }
  let mut in_single = false
  let mut in_double = false
  let mut escaped = false
  for i in 0..<text.length() {
    let c = text.get_char(i).unwrap()
    if in_double {
      if escaped {
        escaped = false
      } else if c == '\\' {
        escaped = true
      } else if c == '"' {
        in_double = false
      }
    } else if in_single {
      if c == '\'' {
        in_single = false
      }
    } else if c == '"' {
      in_double = true
    } else if c == '\'' {
      in_single = true
    } else if c == ':' {
      let after = text.get_char(i + 1)
      if after == None || after == Some(' ') {
        return (text[0:i].to_owned(), text[i + 1:].to_owned())
      }
    }
  }
  raise YamlError::YamlSyntax("mapping line without ':' separator", no)
}

///|
fn as_key(v : @value.Value) -> String raise YamlError {
  match v {
    @value.VStr(s) => s
    _ => raise YamlError::YamlSyntax("mapping key must be a string", 0)
  }
}

///|

///|
test "block mapping：标量定型/引号标量/嵌套 map" {
  let text = "name: nop\nversion: 2\nenabled: true\nratio: 3.14\nnote: \"line\\nbreak\"\nparen: 'it''s'\nempty:\n  inner: v\n  deep:\n    x: 1\nmissing:\n"
  let v = yaml_to_value(text~)
  match v {
    @value.VMap(m) => {
      assert_eq(m.get("name"), Some(@value.VStr("nop")))
      assert_eq(m.get("version"), Some(@value.VInt(2L)))
      assert_eq(m.get("enabled"), Some(@value.VBool(true)))
      assert_eq(
        m.get("ratio"),
        Some(@value.VDec(@value.dec_parse("3.14").unwrap())),
      )
      assert_eq(m.get("note"), Some(@value.VStr("line\nbreak")))
      assert_eq(m.get("paren"), Some(@value.VStr("it's")))
      assert_eq(m.get("missing"), Some(@value.VNull))
      match m.get("empty") {
        Some(@value.VMap(inner)) =>
          match inner.get("deep") {
            Some(@value.VMap(d)) => assert_eq(d.get("x"), Some(@value.VInt(1L)))
            _ => fail("expected deep map")
          }
        _ => fail("expected empty map")
      }
    }
    _ => fail("expected map")
  }
}

///|
test "block sequence：标量项/嵌套 map 项/嵌套 seq" {
  let text = "items:\n  - one\n  - 2\n  - name: a\n    size: 3\n  - name: b\n    tags:\n      - t1\n      - t2\nempty:\n  -\n"
  let v = yaml_to_value(text~)
  match v {
    @value.VMap(m) =>
      match m.get("items") {
        Some(@value.VList(xs)) => {
          assert_eq(xs.length(), 4)
          assert_eq(xs[0], @value.VStr("one"))
          assert_eq(xs[1], @value.VInt(2L))
          match xs[2] {
            @value.VMap(item) => {
              assert_eq(item.get("name"), Some(@value.VStr("a")))
              assert_eq(item.get("size"), Some(@value.VInt(3L)))
            }
            _ => fail("expected map item")
          }
          match xs[3] {
            @value.VMap(item) =>
              match item.get("tags") {
                Some(@value.VList(tags)) => {
                  assert_eq(tags.length(), 2)
                  assert_eq(tags[1], @value.VStr("t2"))
                }
                _ => fail("expected tags list")
              }
            _ => fail("expected map item")
          }
        }
        _ => fail("expected list")
      }
    _ => fail("expected map")
  }
}

///|
test "注释跳过（行首与行内，含引号内 # 不误删）" {
  let text = "# 顶部注释\nkey: value # 行内注释\nquoted: \"a # not comment\"\n"
  let v = yaml_to_value(text~)
  match v {
    @value.VMap(m) => {
      assert_eq(m.get("key"), Some(@value.VStr("value")))
      assert_eq(m.get("quoted"), Some(@value.VStr("a # not comment")))
    }
    _ => fail("expected map")
  }
}

///|
test "空文档 → VNull" {
  assert_eq(yaml_to_value(text=""), @value.VNull)
  assert_eq(yaml_to_value(text="# only comment\n"), @value.VNull)
}

///|
test "INV-Y 降级面：锚点/别名/多文档/flow/块标量/tag 显式报错" {
  let cases : Array[(String, String)] = [
    ("anchor", "a: &x 1"),
    ("alias", "a: *x"),
    ("multi-document stream", "---\na: 1\n---\nb: 2"),
    ("flow sequence", "a: [1, 2]"),
    ("flow mapping", "a: {b: 1}"),
    ("literal block scalar", "a: |\n  text"),
    ("folded block scalar", "a: >\n  text"),
    ("tag", "a: !!str 1"),
  ]
  for pair in cases {
    let (feature, text) = pair
    let outcome : Result[@value.Value, Error] = Ok(yaml_to_value(text~)) catch {
      e => Err(e)
    }
    assert_true(
      match outcome {
        Err(YamlError::YamlUnsupported(f, _)) => f == feature
        _ => false
      },
    )
  }
}

///|
test "子集内语法错误显式报错（无分隔符/坏缩进/未闭合引号）" {
  let cases : Array[String] = [
    "just a scalar line", "a: 1\n    b: 2", "a: \"oops",
  ]
  for text in cases {
    let outcome : Result[@value.Value, Error] = Ok(yaml_to_value(text~)) catch {
      e => Err(e)
    }
    assert_true(
      match outcome {
        Err(YamlError::YamlSyntax(_, _)) => true
        _ => false
      },
    )
  }
}

///|
test "与 JSON 出口对拍：YAML 子集 → Value → JSON 文本（Y1 单出口）" {
  let v = yaml_to_value(text="a:\n  b:\n    - 1\n    - x\nflag: true\n")
  let text = v.to_json().stringify()
  assert_eq(text, "{\"a\":{\"b\":[1,\"x\"]},\"flag\":true}")
}
