///|
/// Declaration-face RD parser + INV-D1 attachment. Pure, zero I/O.
/// Strategy: single pass over lexer tokens; signature-face parsing per
/// declaration keyword; bodies skipped by brace matching (string/comment
/// tokens are single lexer tokens, so fake parens/braces cannot interfere).

///|

///|
fn is_decl_kw(kw : String) -> Bool {
  kw == "struct" ||
  kw == "enum" ||
  kw == "error" ||
  kw == "suberror" ||
  kw == "fn" ||
  kw == "trait" ||
  kw == "impl" ||
  kw == "type" ||
  kw == "let" ||
  kw == "const"
}

///|
/// Declaration-head test for the INV-D1 final branch: head keywords plus the
/// `pub`/`priv` modifiers that begin a declaration head.
fn is_decl_head_tok(t : @doc_lexer.Token) -> Bool {
  match t {
    Ident(kw, _) => is_decl_kw(kw) || kw == "pub" || kw == "priv"
    _ => false
  }
}

///|
fn tok_start_line(t : @doc_lexer.Token) -> Int32 {
  match t {
    LineComment(_, _, sp) => sp.start_line
    BlockComment(_, sp) => sp.start_line
    StringLit(_, sp) => sp.start_line
    CharLit(_, sp) => sp.start_line
    Ident(_, sp) => sp.start_line
    Punct(_, sp) => sp.start_line
    Hash(sp) => sp.start_line
    Eof(sp) => sp.start_line
  }
}

///|
fn tok_end_line(t : @doc_lexer.Token) -> Int32 {
  match t {
    LineComment(_, _, sp) => sp.end_line
    BlockComment(_, sp) => sp.end_line
    StringLit(_, sp) => sp.end_line
    CharLit(_, sp) => sp.end_line
    Ident(_, sp) => sp.end_line
    Punct(_, sp) => sp.end_line
    Hash(sp) => sp.end_line
    Eof(sp) => sp.end_line
  }
}

///|
fn tok_span(t : @doc_lexer.Token) -> @doc_lexer.Span {
  match t {
    LineComment(_, _, sp) => sp
    BlockComment(_, sp) => sp
    StringLit(_, sp) => sp
    CharLit(_, sp) => sp
    Ident(_, sp) => sp
    Punct(_, sp) => sp
    Hash(sp) => sp
    Eof(sp) => sp
  }
}

///|
/// Verbatim token text for a token range (signature faces: ret/raises/fields).
fn text_of(toks : Array[@doc_lexer.Token], from : Int32, to : Int32) -> String {
  let sb = StringBuilder()
  let mut first = true
  for k in from..<to {
    let t = toks[k]
    let piece : String = match t {
      LineComment(_, text, _) => "//\{text}"
      BlockComment(text, _) => "/*\{text}*/"
      StringLit(text, _) => "\"\{text}\""
      CharLit(text, _) => "'\{text}'"
      Ident(name, _) => name
      Punct(s, _) => s
      Hash(_) => "#"
      Eof(_) => ""
    }
    if piece == "" {
      continue
    }
    if !first {
      let tight = piece == "," ||
        piece == ")" ||
        piece == "]" ||
        piece == ":" ||
        piece == "~" ||
        piece == "."
      if !tight {
        sb.write_char(' ')
      }
    }
    sb.write_string(piece)
    first = false
  }
  sb.to_string()
}

///|
/// Skip a balanced `{...}` group starting at Punct("{") on index `i`.
fn skip_braces(toks : Array[@doc_lexer.Token], i : Int32) -> Int32 {
  let mut depth = 0
  let mut j = i
  let n = toks.length()
  while j < n {
    match toks[j] {
      Punct("{", _) => depth += 1
      Punct("}", _) => {
        depth -= 1
        if depth == 0 {
          return j + 1
        }
      }
      _ => ()
    }
    j += 1
  }
  n
}

///|
/// Skip a balanced paren/bracket group starting at "(" or "[" on index `i`.
fn skip_group(toks : Array[@doc_lexer.Token], i : Int32) -> Int32 {
  let open : String = match toks[i] {
    Punct(s, _) => s
    _ => return i + 1
  }
  let close : String = if open == "(" {
    ")"
  } else if open == "[" {
    "]"
  } else if open == "{" {
    "}"
  } else {
    return i + 1
  }
  let mut depth = 0
  let mut j = i
  let n = toks.length()
  while j < n {
    match toks[j] {
      Punct(s, _) =>
        if s == open {
          depth += 1
        } else if s == close {
          depth -= 1
          if depth == 0 {
            return j + 1
          }
        }
      _ => ()
    }
    j += 1
  }
  n
}

///|
/// Consume tokens until the first token that starts on a later line than the
/// previous token (end of a brace-less statement, e.g. top-level let/const).
fn skip_to_line_end(toks : Array[@doc_lexer.Token], i : Int32) -> Int32 {
  let mut j = i
  let n = toks.length()
  if i > 0 && tok_start_line(toks[i]) > tok_end_line(toks[i - 1]) {
    return i
  }
  while j + 1 < n {
    let prev_end = tok_end_line(toks[j])
    let next_start = tok_start_line(toks[j + 1])
    if next_start > prev_end {
      return j + 1
    }
    j += 1
  }
  n
}

///|
/// Parse one attribute item (key form included) starting at index `i`.
fn parse_attr_item(
  toks : Array[@doc_lexer.Token],
  i : Int32,
) -> (AttrArg, Int32) {
  let n = toks.length()
  match toks[i] {
    Ident(k, _) =>
      if i + 1 < n {
        match toks[i + 1] {
          Punct("=", _) => {
            let (v, next) = parse_attr_value_no_key(toks, i + 2)
            return ({ key: k, val: v, }, next)
          }
          _ => ()
        }
      }
    _ => ()
  }
  let (v, next) = parse_attr_value_no_key(toks, i)
  ({ key: "", val: v, }, next)
}

///|
/// Value parse without the ident= prefix (used after a key's '=').
fn parse_attr_value_no_key(
  toks : Array[@doc_lexer.Token],
  i : Int32,
) -> (AttrVal, Int32) {
  let n = toks.length()
  match toks[i] {
    StringLit(s, _) => (AStr(s), i + 1)
    CharLit(s, _) => (AStr(s), i + 1)
    Ident(name, _) => (AStr(name), i + 1)
    Punct("[", _) => {
      let items : Array[AttrVal] = []
      let mut j = i + 1
      while j < n {
        match toks[j] {
          Punct("]", _) => {
            j += 1
            break
          }
          Punct(",", _) => j += 1
          _ => {
            let (v, next) = parse_attr_value_no_key(toks, j)
            items.push(v)
            j = next
          }
        }
      }
      (AList(items), j)
    }
    Punct("{", _) => {
      let pairs : Array[(String, AttrVal)] = []
      let mut j = i + 1
      while j < n {
        match toks[j] {
          Punct("}", _) => {
            j += 1
            break
          }
          Punct(",", _) => j += 1
          Ident(k, _) => {
            let mut next = j + 1
            if next < n {
              match toks[next] {
                Punct(":", _) => next += 1
                _ => ()
              }
            }
            let (v, after) = parse_attr_value_no_key(toks, next)
            pairs.push((k, v))
            j = after
          }
          _ => j += 1
        }
      }
      (AMap(pairs), j)
    }
    _ => (AStr(""), i + 1)
  }
}

///|
/// Full attribute-argument list starting at Punct("(") on index `i`.
fn parse_attr_items(
  toks : Array[@doc_lexer.Token],
  i : Int32,
) -> (Array[AttrArg], Int32) {
  let args : Array[AttrArg] = []
  let mut j = i + 1 // past "("
  let n = toks.length()
  while j < n {
    match toks[j] {
      Punct(")", _) => return (args, j + 1)
      Punct(",", _) => j += 1
      _ => {
        let (item, next) = parse_attr_item(toks, j)
        args.push(item)
        j = next
      }
    }
  }
  (args, n)
}

///|
/// Doc comment assembly per §4.1: tag line = trimmed line starting with '@'
/// plus a tagname letter run; body ends at next tag line, blank line, or doc
/// block end; text after a blank line continues the summary.
fn build_doc(lines : Array[(String, @doc_lexer.Span)]) -> DocComment {
  let summary = StringBuilder()
  let tags : Array[RawTag] = []
  let cur_body = StringBuilder()
  let cur_name : Array[String] = [] // single-slot mutable holder
  let cur_span : Array[@doc_lexer.Span] = [] // single-slot mutable holder
  let mut in_tag = false
  for entry in lines {
    let (raw, sp) = entry
    let v = raw.trim()
    let first = v.get_char(0)
    let is_tag_line : Bool = match first {
      Some('@') => v.char_length() > 1
      _ => false
    }
    if is_tag_line {
      if in_tag {
        tags.push({
          name: cur_name[0],
          body: cur_body.to_string(),
          span: cur_span[0],
        })
      }
      let name_sb = StringBuilder()
      let mut rest_off = -1
      for off, ch in v.iter2() {
        if off == 0 {
          continue
        }
        if (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') {
          name_sb.write_char(ch)
        } else {
          rest_off = off
          break
        }
      }
      let name = name_sb.to_string()
      let rest : String = if rest_off < 0 {
        ""
      } else {
        v[rest_off:].trim().to_owned()
      }
      if cur_name.length() == 0 {
        cur_name.push(name)
        cur_span.push(sp)
      } else {
        cur_name[0] = name
        cur_span[0] = sp
      }
      cur_body.reset()
      cur_body.write_string(rest)
      in_tag = true
      continue
    }
    if v.char_length() == 0 {
      // blank line: closes an open tag body; later text returns to summary
      if in_tag {
        tags.push({
          name: cur_name[0],
          body: cur_body.to_string(),
          span: cur_span[0],
        })
        in_tag = false
      }
      summary.write_char('\n')
      continue
    }
    if in_tag {
      cur_body.write_char('\n')
      cur_body.write_string(v.to_owned())
    } else {
      if !summary.is_empty() {
        summary.write_char('\n')
      }
      summary.write_string(v.to_owned())
    }
  }
  if in_tag {
    tags.push({
      name: cur_name[0],
      body: cur_body.to_string(),
      span: cur_span[0],
    })
  }
  { summary: summary.to_string(), tags, }
}

///|
/// Parse a fn signature (+ optional body skip) starting at `fn` on index `i`.
fn parse_fn(
  toks : Array[@doc_lexer.Token],
  i : Int32,
  is_pub : Bool,
  has_kw~ : Bool = true,
) -> (FnInfo, Int32) {
  let n = toks.length()
  let start = tok_span(toks[i])
  let mut j = if has_kw {
    i + 1 // past `fn`
  } else {
    i // bare trait method: name at i
  }
  // method name: `name` or `T::name`
  let mut name = ""
  match toks[j] {
    Ident(s, _) => {
      name = s
      j += 1
    }
    _ => ()
  }
  if j + 2 < n {
    match toks[j] {
      Punct(":", _) =>
        match toks[j + 1] {
          Punct(":", _) =>
            match toks[j + 2] {
              Ident(m, _) => {
                name = "\{name}::\{m}"
                j += 3
              }
              _ => ()
            }
          _ => ()
        }
      _ => ()
    }
  }
  // optional [T] type parameters
  match toks[j] {
    Punct("[", _) => j = skip_group(toks, j)
    _ => ()
  }
  // parameters
  let params : Array[ParamDecl] = []
  match toks[j] {
    Punct("(", _) => {
      let mut k = j + 1
      let mut param_toks : Array[@doc_lexer.Token] = []
      let mut depth = 0
      while k < n {
        match toks[k] {
          Punct("(", _) => {
            depth += 1
            param_toks.push(toks[k])
            k += 1
          }
          Punct(")", _) => {
            if depth == 0 {
              break
            }
            depth -= 1
            param_toks.push(toks[k])
            k += 1
          }
          Punct(",", _) =>
            if depth == 0 {
              if param_toks.length() > 0 {
                params.push(make_param(param_toks))
                param_toks = []
              }
              k += 1
            } else {
              param_toks.push(toks[k])
              k += 1
            }
          _ => {
            param_toks.push(toks[k])
            k += 1
          }
        }
      }
      if param_toks.length() > 0 {
        params.push(make_param(param_toks))
      }
      j = k + 1 // past ")"
    }
    _ => ()
  }
  // return type + raises, verbatim until `{` or line change
  let mut ret : String? = None
  let mut raises : String? = None
  let mut j2 = j
  // lexer emits single-char punctuation, so `->` is Punct("-") Punct(">")
  let is_arrow : Bool = match toks[j2] {
    Punct("-", _) =>
      if j2 + 1 < n {
        match toks[j2 + 1] {
          Punct(">", _) => true
          _ => false
        }
      } else {
        false
      }
    _ => false
  }
  if is_arrow {
    j2 += 2
    let from = j2
    let mut k = from
    while k < n {
      let stop : Bool = match toks[k] {
        Ident("raise", _) => true
        Punct("{", _) => true
        t => k > from && tok_start_line(t) > tok_end_line(toks[k - 1])
      }
      if stop {
        break
      }
      k += 1
    }
    ret = Some(text_of(toks, from, k))
    j2 = k
  }
  match toks[j2] {
    Ident("raise", _) => {
      let from = j2 + 1
      let mut k = from
      while k < n {
        let stop : Bool = match toks[k] {
          Punct("{", _) => true
          t => k > from && tok_start_line(t) > tok_end_line(toks[k - 1])
        }
        if stop {
          break
        }
        k += 1
      }
      raises = Some(text_of(toks, from, k))
      j2 = k
    }
    _ => ()
  }
  // body or line end
  let mut end_span = start
  match toks[j2] {
    Punct("{", _) => {
      let after = skip_braces(toks, j2)
      end_span = tok_span(toks[after - 1])
      j = after
    }
    _ => {
      let after = skip_to_line_end(toks, j2)
      if after > j2 {
        end_span = tok_span(toks[after - 1])
      }
      j = after
    }
  }
  (
    {
      name,
      is_pub,
      params,
      ret,
      raises,
      span: {
        start_line: start.start_line,
        start_col: start.start_col,
        end_line: end_span.end_line,
        end_col: end_span.end_col,
      },
    },
    j,
  )
}

///|
/// ParamDecl from one parameter's token run: name = last Ident before ':'.
fn make_param(pts : Array[@doc_lexer.Token]) -> ParamDecl {
  let mut colon = -1
  for k in 0..<pts.length() {
    match pts[k] {
      Punct(":", _) => colon = k
      _ => ()
    }
  }
  let mut name = ""
  let mut ty = ""
  let sp = if pts.length() > 0 {
    tok_span(pts[0])
  } else {
    { start_line: 0, start_col: 0, end_line: 0, end_col: 0, }
  }
  if colon > 0 {
    for k in 0..<colon {
      match pts[k] {
        Ident(s, _) => name = s
        _ => ()
      }
    }
    ty = text_of_array(pts, colon + 1, pts.length())
  } else {
    for k in 0..<pts.length() {
      match pts[k] {
        Ident(s, _) => name = s
        _ => ()
      }
    }
  }
  { name, ty, span: sp, }
}

///|
fn text_of_array(
  toks : Array[@doc_lexer.Token],
  from : Int32,
  to : Int32,
) -> String {
  // reuse text_of via a slice copy
  let slice : Array[@doc_lexer.Token] = []
  for k in from..<to {
    slice.push(toks[k])
  }
  text_of(slice, 0, slice.length())
}

///|
/// Parse one top-level declaration starting at its head token on index `i`.
/// Returns the DocumentedDecl (doc/attrs supplied by caller) and next index.
fn parse_decl(
  toks : Array[@doc_lexer.Token],
  i : Int32,
  doc : DocComment,
  attrs : Array[RawAttr],
) -> (DocumentedDecl, Int32) {
  let n = toks.length()
  let start = tok_span(toks[i])
  let mut j = i
  let mut is_pub = false
  // modifiers
  match toks[j] {
    Ident("pub", _) => {
      is_pub = true
      j += 1
      // pub(all)
      let k = j
      match toks[k] {
        Punct("(", _) =>
          match toks[k + 1] {
            Ident("all", _) => j = k + 3
            _ => ()
          }
        _ => ()
      }
    }
    Ident("priv", _) => j += 1
    _ => ()
  }
  let kw : String = match toks[j] {
    Ident(k, _) => k
    _ => ""
  }
  let mut decl : Decl = ValueDecl({
    name: "",
    kind: "let",
    is_pub: false,
    span: { start_line: 0, start_col: 0, end_line: 0, end_col: 0, },
  })
  let mut after = j + 1
  match kw {
    "struct" => {
      let mut name = ""
      match toks[j + 1] {
        Ident(s, _) => {
          name = s
          after = j + 2
        }
        _ => ()
      }
      let fields : Array[FieldDecl] = []
      let mut k = after
      // skip derives/type params until brace
      while k < n {
        match toks[k] {
          Punct("{", _) => break
          _ => k += 1
        }
      }
      let brace_end = skip_braces(toks, k)
      // fields at depth 1
      let mut m = k + 1
      let mut run : Array[@doc_lexer.Token] = []
      let mut depth = 0
      while m < brace_end {
        match toks[m] {
          Punct("{", _) => {
            depth += 1
            run.push(toks[m])
            m += 1
          }
          Punct("}", _) => {
            if depth == 0 {
              break
            }
            depth -= 1
            run.push(toks[m])
            m += 1
          }
          Punct(",", _) =>
            if depth == 0 {
              if run.length() > 0 {
                make_field(run, fields)
                run = []
              }
              m += 1
            } else {
              run.push(toks[m])
              m += 1
            }
          t => {
            // newline also separates fields at depth 0
            if depth == 0 &&
              run.length() > 0 &&
              tok_start_line(t) > tok_end_line(run[run.length() - 1]) {
              make_field(run, fields)
              run = []
            }
            run.push(t)
            m += 1
          }
        }
      }
      if run.length() > 0 {
        make_field(run, fields)
      }
      after = brace_end
      decl = StructDecl({ name, is_pub, fields, })
    }
    "fn" => {
      let (f, next) = parse_fn(toks, j, is_pub)
      after = next
      decl = FnDecl(f)
    }
    "enum" | "error" | "suberror" => {
      let mut name = ""
      match toks[j + 1] {
        Ident(s, _) => {
          name = s
          after = j + 2
        }
        _ => ()
      }
      let variants : Array[VariantDecl] = []
      let mut k = after
      while k < n {
        match toks[k] {
          Punct("{", _) => break
          _ => k += 1
        }
      }
      let brace_end = skip_braces(toks, k)
      let mut m = k + 1
      let mut cur : VariantDecl? = None
      let mut depth = 0
      while m < brace_end {
        match toks[m] {
          Punct("(", _) | Punct("[", _) | Punct("{", _) => {
            depth += 1
            m += 1
          }
          Punct(")", _) | Punct("]", _) | Punct("}", _) => {
            depth -= 1
            m += 1
          }
          Punct(",", _) => {
            if depth == 0 {
              match cur {
                Some(v) => variants.push(v)
                None => ()
              }
              cur = None
            }
            m += 1
          }
          t => {
            if depth == 0 {
              let new_line = cur is Some(_) &&
                tok_start_line(t) > tok_span(toks[m - 1]).end_line
              if new_line {
                match cur {
                  Some(v) => variants.push(v)
                  None => ()
                }
                cur = None
              }
              match t {
                Ident(s, sp) =>
                  if cur is None {
                    cur = Some({ name: s, span: sp, })
                  }
                _ => ()
              }
            }
            m += 1
          }
        }
      }
      match cur {
        Some(v) => variants.push(v)
        None => ()
      }
      after = brace_end
      if kw == "enum" {
        decl = EnumDecl({ name, is_pub, variants, })
      } else {
        decl = ErrorDecl({ name, is_pub, variants, })
      }
    }
    "trait" => {
      let mut name = ""
      match toks[j + 1] {
        Ident(s, _) => {
          name = s
          after = j + 2
        }
        _ => ()
      }
      let methods : Array[FnInfo] = []
      let mut k = after
      while k < n {
        match toks[k] {
          Punct("{", _) => break
          _ => k += 1
        }
      }
      let brace_end = skip_braces(toks, k)
      let mut m = k + 1
      while m < brace_end {
        match toks[m] {
          Punct("{", _) => {
            m = skip_braces(toks, m)
            continue
          }
          Ident("pub", _) => {
            m += 1
            continue
          }
          Ident("fn", _) => {
            let (f, next) = parse_fn(toks, m, false)
            methods.push(f)
            m = next
            continue
          }
          Ident(_, _) => {
            // bare trait method: `name(params) -> Ret`
            let is_method : Bool = m + 1 < brace_end &&
              (match toks[m + 1] {
                Punct("(", _) => true
                _ => false
              })
            if is_method {
              let (f, next) = parse_fn(toks, m, false, has_kw=false)
              methods.push(f)
              m = next
            } else {
              m += 1
            }
            continue
          }
          _ => {
            m += 1
            continue
          }
        }
      }
      after = brace_end
      decl = TraitDecl({ name, is_pub, methods, })
    }
    "impl" => {
      // trait name text until `for` or `with`; target until `{` or `with`
      let mut k = j + 1
      let mut trait_end = k
      let mut target_from = -1
      let mut target_to = k
      let mut phase = 0
      while k < n {
        match toks[k] {
          Ident("for", _) => {
            trait_end = k
            phase = 1
            target_from = k + 1
            k += 1
          }
          Ident("with", _) => {
            if phase == 0 {
              trait_end = k
            } else {
              target_to = k
            }
            break
          }
          Punct("{", _) => {
            if phase == 0 {
              trait_end = k
            } else {
              target_to = k
            }
            break
          }
          _ => k += 1
        }
      }
      let trait_name = text_of(toks, j + 1, trait_end)
      if target_from < 0 {
        target_from = j + 1
        target_to = trait_end
      }
      if target_to < target_from {
        target_to = target_from
      }
      let target = text_of(toks, target_from, target_to)
      let mut end_span = start
      let mut after_impl = k
      match toks[k] {
        Punct("{", _) => {
          after_impl = skip_braces(toks, k)
          end_span = tok_span(toks[after_impl - 1])
        }
        _ => {
          after_impl = skip_to_line_end(toks, k)
          if after_impl > k {
            end_span = tok_span(toks[after_impl - 1])
          }
        }
      }
      after = after_impl
      decl = ImplDecl({
        trait_name,
        target,
        is_pub,
        span: {
          start_line: start.start_line,
          start_col: start.start_col,
          end_line: end_span.end_line,
          end_col: end_span.end_col,
        },
      })
      // early return shape handled below via common tail
      let dd : DocumentedDecl = {
        decl,
        doc,
        attrs,
        span: {
          start_line: start.start_line,
          start_col: start.start_col,
          end_line: end_span.end_line,
          end_col: end_span.end_col,
        },
      }
      return (dd, after)
    }
    "type" => {
      let mut name = ""
      match toks[j + 1] {
        Ident(s, _) => {
          name = s
          after = j + 2
        }
        _ => ()
      }
      let kind : String = match toks[after] {
        Punct("=", _) => "alias"
        Punct("(", _) => "newtype"
        _ => "abstract"
      }
      let mut end_span = start
      match toks[after] {
        Punct("{", _) => {
          let brace_end = skip_braces(toks, after)
          end_span = tok_span(toks[brace_end - 1])
          after = brace_end
        }
        _ => {
          let line_end = skip_to_line_end(toks, after)
          if line_end > after {
            end_span = tok_span(toks[line_end - 1])
          }
          after = line_end
        }
      }
      decl = TypeDecl({
        name,
        kind,
        is_pub,
        span: {
          start_line: start.start_line,
          start_col: start.start_col,
          end_line: end_span.end_line,
          end_col: end_span.end_col,
        },
      })
    }
    "let" | "const" => {
      let mut k = j + 1
      match toks[k] {
        Ident("mut", _) => k += 1
        _ => ()
      }
      let mut name = ""
      match toks[k] {
        Ident(s, _) => {
          name = s
          k += 1
        }
        _ => ()
      }
      let line_end = skip_to_line_end(toks, k)
      let mut end_span = start
      if line_end > k {
        end_span = tok_span(toks[line_end - 1])
      }
      after = line_end
      decl = ValueDecl({
        name,
        kind: kw,
        is_pub,
        span: {
          start_line: start.start_line,
          start_col: start.start_col,
          end_line: end_span.end_line,
          end_col: end_span.end_col,
        },
      })
    }
    _ =>
      // unreachable via is_decl_head_tok; defensive advance (R-2)
      after = i + 1
  }
  let end_span = tok_span(toks[after - 1])
  let dd : DocumentedDecl = {
    decl,
    doc,
    attrs,
    span: {
      start_line: start.start_line,
      start_col: start.start_col,
      end_line: end_span.end_line,
      end_col: end_span.end_col,
    },
  }
  (dd, after)
}

///|
fn make_field(run : Array[@doc_lexer.Token], out : Array[FieldDecl]) -> Unit {
  let mut colon = -1
  for k in 0..<run.length() {
    match run[k] {
      Punct(":", _) => colon = k
      _ => ()
    }
  }
  if colon > 0 {
    let mut name = ""
    for k in 0..<colon {
      match run[k] {
        Ident(s, _) => name = s
        _ => ()
      }
    }
    let ty = text_of_array(run, colon + 1, run.length())
    out.push({ name, ty, span: tok_span(run[0]), })
  }
}

///|
/// Entry: parse source text into DocumentedDecls + collected diagnostics.
/// Attachment is INV-D1 verbatim: `///` lines accumulate into one doc block
/// (blank lines between them do not detach); builtin attribute lines
/// (`#derive`/`#inline`/`#external`/`#cfg`/...) and `///|` separator lines are
/// attachment-neutral; `#custom.*` lines join the attachment face; the first
/// non-comment token after the face decides once — declaration head attaches,
/// anything else reports EOrphanDoc. Regions whose head recognition fails are
/// reported as ESkipRegion (R-2: prefer over-reporting to mis-attachment).

///|
pub fn parse(src : String) -> ParseResult {
  let lr = @doc_lexer.lex(src)
  let toks = lr.tokens
  let n = toks.length()
  let decls : Array[DocumentedDecl] = []
  let diags : Array[AstDiag] = []
  let mut doc_lines : Array[(String, @doc_lexer.Span)] = []
  let mut doc_start : @doc_lexer.Span = {
    start_line: 0,
    start_col: 0,
    end_line: 0,
    end_col: 0,
  }
  let mut attrs : Array[RawAttr] = []
  let mut pending = false
  let mut i = 0
  while i < n {
    let t = toks[i]
    match t {
      LineComment(slashes, text, sp) => {
        // `///|` separator lines are attachment-neutral (INV-D1)
        let neutral_sep = text.trim() == "|"
        if slashes == 3 && !neutral_sep {
          if !pending {
            doc_lines = []
            attrs = []
            doc_start = sp
            pending = true
          }
          doc_lines.push((text, sp))
        }
        i += 1
      }
      BlockComment(_, _) => i += 1
      Hash(_) => {
        // attribute line: neutral builtin or attachment-face #custom.*
        let mut name = ""
        if i + 1 < n {
          match toks[i + 1] {
            Ident(s, _) => name = s
            _ => ()
          }
        }
        if name == "custom" && i + 3 < n {
          // Hash, custom, ".", attrname, "(" args ")";
          // namespaced names `ns:name` consume the `:` continuation
          let mut attr_name = ""
          match toks[i + 3] {
            Ident(s, _) => attr_name = s
            _ => ()
          }
          let mut name_end = i + 4
          if name_end + 1 < n {
            match toks[name_end] {
              Punct(":", _) =>
                match toks[name_end + 1] {
                  Ident(rest, _) => {
                    attr_name = "\{attr_name}:\{rest}"
                    name_end += 2
                  }
                  _ => ()
                }
              _ => ()
            }
          }
          let attr_span = tok_span(toks[i])
          let mut args : Array[AttrArg] = []
          let mut next = name_end
          match toks[next] {
            Punct("(", _) => {
              let (parsed, after) = parse_attr_items(toks, next)
              args = parsed
              next = after
            }
            _ => next = name_end
          }
          if !pending {
            doc_lines = []
            doc_start = attr_span
            pending = true
          }
          attrs.push({ name: attr_name, args, span: attr_span, })
          i = next
          // builtin/unknown attribute: neutral — skip the whole (...) group
        } else if i + 2 < n {
          match toks[i + 2] {
            Punct("(", _) => i = skip_group(toks, i + 2)
            _ => i += 1
          }
        } else {
          i += 1
        }
      }
      _ =>
        if is_decl_head_tok(t) {
          let dd_next = parse_decl(toks, i, build_doc(doc_lines), attrs)
          decls.push(dd_next.0)
          pending = false
          doc_lines = []
          attrs = []
          i = dd_next.1
        } else {
          if pending {
            // INV-D1 final branch: not a declaration head → orphan doc
            diags.push(EOrphanDoc(doc_start))
            pending = false
            doc_lines = []
            attrs = []
          }
          // generic skip: brace/paren groups wholesale (test blocks etc.)
          match t {
            Punct("{", _) => i = skip_braces(toks, i)
            Punct("(", _) => i = skip_group(toks, i)
            Punct("[", _) => i = skip_group(toks, i)
            _ => i += 1
          }
        }
    }
  }
  if pending && doc_lines.length() > 0 {
    // face with no following token at EOF: no declaration head exists
    diags.push(EOrphanDoc(doc_start))
  }
  { decls, diags, lex_diags: lr.diags, }
}
