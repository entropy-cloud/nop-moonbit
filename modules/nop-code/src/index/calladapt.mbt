///|
// A1 调用层回退适配器（偏差面，plan 裁决 ① 的降级备选条款）：
// nop-xpl `parse_expr_text` 的封闭文法无函数调用产生式（ECall 不可达），而
// nop-xlang `Expr` 的 ECall 构造子必须可达 → 按裁决启用最小回退：
//   1. 扫描文本中「标识符链 + `(` 平衡参数表」调用点，替换为保留前缀占位符；
//   2. 改写文本整体委托 `nop-xpl::parse_expr_text`（字面量/运算符/成员链/括号
//      全部解析面零重写）；
//   3. 结构回填：占位 EVar → ECall(名字, 参数递归适配)。
// 保留标识符前缀 `__nopcode_call_`（封闭文法文档化保留面）。`f(x)(y)` 链式
// 调用不在封闭集（占位后缀 `(` 由 nop-xpl PSyntax fail-loud）。

///|
const CALL_PLACEHOLDER_PREFIX : String = "__nopcode_call_"

///|
priv struct CallSite {
  name : String
  args_text : Array[String]
}

///|
fn is_ident_start(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
}

///|
fn is_ident_char(c : Char) -> Bool {
  is_ident_start(c) || (c >= '0' && c <= '9')
}

///|
fn chars_to_string(cs : Array[Char], start : Int32, end : Int32) -> String {
  let sb = StringBuilder()
  for i in start..<end {
    sb.write_char(cs[i])
  }
  sb.to_string()
}

///|
// 跳过字符串字面量（含反斜杠转义），返回字面量结束后的下一位置。
fn skip_string_lit(cs : Array[Char], start : Int32) -> Int32 {
  let quote = cs[start]
  let mut i = start + 1
  while i < cs.length() {
    if cs[i] == '\\' && i + 1 < cs.length() {
      i = i + 2
    } else if cs[i] == quote {
      return i + 1
    } else {
      i = i + 1
    }
  }
  i
}

///|
// 从 start 起（start 为标识符首字符）取标识符链 `a.b.c`，返回链文本与链尾位置。
fn scan_ident_chain(cs : Array[Char], start : Int32) -> (String, Int32) {
  let mut i = start
  while i < cs.length() && is_ident_char(cs[i]) {
    i = i + 1
  }
  let mut chain_end = i
  while chain_end + 1 < cs.length() &&
        cs[chain_end] == '.' &&
        is_ident_start(cs[chain_end + 1]) {
    chain_end = chain_end + 1
    while chain_end < cs.length() && is_ident_char(cs[chain_end]) {
      chain_end = chain_end + 1
    }
  }
  let out = (chars_to_string(cs, start, chain_end), chain_end)
  out
}

///|
// 匹配 cs[at] == '(' 的平衡闭括号（引用串内不计数），返回 ')' 位置。
fn match_paren(cs : Array[Char], at : Int32) -> Int32? {
  let mut depth = 0
  let mut i = at
  while i < cs.length() {
    let c = cs[i]
    if c == '\'' || c == '"' {
      i = skip_string_lit(cs, i)
    } else if c == '(' {
      depth = depth + 1
      i = i + 1
    } else if c == ')' {
      depth = depth - 1
      if depth == 0 {
        return Some(i)
      }
      i = i + 1
    } else {
      i = i + 1
    }
  }
  None
}

///|
// 引号感知的深度 0 逗号切分。
fn split_args(cs : Array[Char]) -> Array[String] {
  let args : Array[String] = []
  let mut sb = StringBuilder()
  let mut depth = 0
  let mut i = 0
  while i < cs.length() {
    let c = cs[i]
    if c == '\'' || c == '"' {
      let end = skip_string_lit(cs, i)
      for j in i..<end {
        sb.write_char(cs[j])
      }
      i = end
    } else {
      if c == '(' {
        depth = depth + 1
      } else if c == ')' {
        depth = depth - 1
      } else if c == ',' && depth == 0 {
        args.push(trim_ws(sb.to_string()))
        sb = StringBuilder()
        i = i + 1
        continue
      }
      sb.write_char(c)
      i = i + 1
    }
  }
  let last = trim_ws(sb.to_string())
  if last != "" || args.length() > 0 {
    args.push(last)
  }
  args
}

///|
// 扫描并改写：调用点 → 占位符，其余字符（含字符串字面量）逐字保留。
fn extract_calls(cs : Array[Char], sites : Array[CallSite]) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < cs.length() {
    let c = cs[i]
    if c == '\'' || c == '"' {
      let end = skip_string_lit(cs, i)
      for j in i..<end {
        sb.write_char(cs[j])
      }
      i = end
    } else if is_ident_start(c) {
      let (chain, chain_end) = scan_ident_chain(cs, i)
      if chain_end < cs.length() && cs[chain_end] == '(' {
        let close = match_paren(cs, chain_end)
        match close {
          None => {
            // 不平衡括号 → 原样保留，交由 nop-xpl PSyntax fail-loud。
            sb.write_string(chain)
            i = chain_end
          }
          Some(close) => {
            let inner : Array[Char] = []
            for j in (chain_end + 1)..<close {
              inner.push(cs[j])
            }
            let idx = sites.length()
            sites.push({ name: chain, args_text: split_args(inner), })
            sb.write_string(CALL_PLACEHOLDER_PREFIX + idx.to_string())
            i = close + 1
          }
        }
      } else {
        sb.write_string(chain)
        i = chain_end
      }
    } else {
      sb.write_char(c)
      i = i + 1
    }
  }
  sb.to_string()
}

///|
fn trim_ws(s : String) -> String {
  let cs : Array[Char] = []
  for c in s {
    cs.push(c)
  }
  let mut a = 0
  let mut b = cs.length()
  while a < b && is_ws(cs[a]) {
    a = a + 1
  }
  while b > a && is_ws(cs[b - 1]) {
    b = b - 1
  }
  chars_to_string(cs, a, b)
}

///|
fn is_ws(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r'
}

///|
fn parse_nonneg_int(s : String) -> Int32? {
  if s == "" {
    return None
  }
  let mut v = 0
  for c in s {
    if c < '0' || c > '9' {
      return None
    }
    v = v * 10 + (c.to_int() - '0'.to_int())
  }
  Some(v)
}

///|
fn tail_from(s : String, start : Int32) -> String {
  let sb = StringBuilder()
  let mut i = 0
  for c in s {
    if i >= start {
      sb.write_char(c)
    }
    i = i + 1
  }
  sb.to_string()
}

///|
// 结构回填：占位 EVar → ECall；其余构造子递归；字面量原样。
fn substitute(expr : @xlang.Expr, sites : Array[CallSite]) -> @xlang.Expr raise {
  match expr {
    EVar(name) => {
      if name.has_prefix(CALL_PLACEHOLDER_PREFIX) {
        let idx = match
          parse_nonneg_int(tail_from(name, CALL_PLACEHOLDER_PREFIX.length())) {
          Some(n) => n
          None => raise CodeError::EUnknownUnit(name)
        }
        if idx < 0 || idx >= sites.length() {
          raise CodeError::EUnknownUnit(name)
        }
        let site = sites[idx]
        let args : Array[@xlang.Expr] = []
        for a in site.args_text {
          args.push(parse_call_expr(a))
        }
        return ECall(site.name, args)
      }
      expr
    }
    EMember(obj, name, safe) => EMember(substitute(obj, sites), name, safe)
    EUn(op, a) => EUn(op, substitute(a, sites))
    EBin(op, a, b) => EBin(op, substitute(a, sites), substitute(b, sites))
    ELog(op, a, b) => ELog(op, substitute(a, sites), substitute(b, sites))
    ECoalesce(a, b) => ECoalesce(substitute(a, sites), substitute(b, sites))
    ETernary(c, a, b) =>
      ETernary(substitute(c, sites), substitute(a, sites), substitute(b, sites))
    EList(items) => {
      let substituted : Array[@xlang.Expr] = []
      for it in items {
        substituted.push(substitute(it, sites))
      }
      EList(substituted)
    }
    ENum(_) | EStr(_) | EBool(_) | ENull | EUndefLit | ECall(_, _) => expr
  }
}

///|
// 调用感知表达式解析：文本 → nop-xlang Expr（nop-xpl 解析面复用 + 调用层回退）。
pub fn parse_call_expr(text : String) -> @xlang.Expr raise {
  let cs : Array[Char] = []
  for c in text {
    cs.push(c)
  }
  let sites : Array[CallSite] = []
  let rewritten = extract_calls(cs, sites)
  if sites.is_empty() {
    return @xpl.parse_expr_text(text)
  }
  let skeleton = @xpl.parse_expr_text(rewritten)
  substitute(skeleton, sites)
}
