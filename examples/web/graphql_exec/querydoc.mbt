/// W10 graphql_exec: 查询文档最小 parser（query/mutation 心形）。
///
/// 词法面裁决（执行时验证并记录）：**复用 graphql_schema 导出 `lex`**。
/// 其 Token 集（TIdent/TInt/TFloat/TString/TLParen/TRParen/TLCurly/TRCurly/
/// TColon/TEq/…）完整覆盖心形所需面 `{ } ( ) : = 名称/标量`；逗号按 GraphQL
/// 语义跳过（lexer.mbt），无需本包自持 lexer。fragment(`...`)/变量(`$`)/
/// directive(`@`) 在词法面即 TIllegal → 解析层转译为显式拒绝；负数字面量
/// 无 `-` token → 同路径拒绝（承袭 W9 词法面口径）。别名（`alias: field`）
/// 在选择集上下文被显式拒绝。

///|
pub(all) enum OpKind {
  OpQuery
  OpMutation
}

///|
pub(all) struct QField {
  name : String
  args : Array[(String, @gql.GValue)]
  sel : Array[QField]
}

///|
pub(all) struct QOperation {
  op : OpKind
  root : Array[QField]
}

///|
pub(all) enum DocOutcome {
  DocOk(QOperation)
  DocErr(String, Int32)
}

///|
/// 解析入口：`query { field(args) { sub } }` / `mutation` 同形。
/// fragment/变量/别名/操作名/负数与列表字面量 → DocErr 显式拒绝。
pub fn parse_query_doc(src : String) -> DocOutcome {
  let errs : Array[@gql.ParseError] = []
  let toks = @gql.lex(src, errs)
  for e in errs {
    return reject(e.message, e.pos)
  }
  let p = DocParser::{ toks, i: 0, }
  match p.parse_operation() {
    Ok(op) => DocOk(op)
    Err((msg, pos)) => reject(msg, pos)
  }
}

///|
fn reject(msg : String, pos : Int32) -> DocOutcome {
  DocErr("unsupported/invalid query document: \{msg}", pos)
}

///|
priv struct DocParser {
  toks : Array[@gql.Tok]
  mut i : Int32
}

///|
fn DocParser::peek(self : DocParser) -> @gql.Token {
  self.toks[self.i].tok
}

///|
fn DocParser::pos(self : DocParser) -> Int32 {
  self.toks[self.i].pos
}

///|
fn DocParser::advance(self : DocParser) -> Unit {
  if self.i < self.toks.length() - 1 {
    self.i += 1
  }
}

///|
fn DocParser::parse_operation(
  self : DocParser,
) -> Result[QOperation, (String, Int32)] {
  let kw = match self.peek() {
    @gql.TIdent(s) => s
    _ => return Err(("expected `query` or `mutation` keyword", self.pos()))
  }
  let op = match kw {
    "query" => OpQuery
    "mutation" => OpMutation
    _ =>
      return Err(
        ("expected `query` or `mutation` keyword, got `\{kw}`", self.pos()),
      )
  }
  self.advance()
  match self.peek() {
    // 操作名 `query Foo { … }` 不在心形内：显式拒绝
    @gql.TIdent(_) =>
      return Err(
        ("operation name not supported (heart shape only)", self.pos()),
      )
    @gql.TLParen =>
      return Err(
        ("variables not supported (fragment/variable excluded)", self.pos()),
      )
    @gql.TLCurly => ()
    @gql.TIllegal => return Err((illegal_message(), self.pos()))
    _ => return Err(("expected `{` after operation keyword", self.pos()))
  }
  let root = match self.parse_selection_set() {
    Ok(fields) => fields
    Err(e) => return Err(e)
  }
  if root.is_empty() {
    return Err(("empty selection set", self.pos()))
  }
  match self.peek() {
    @gql.TEOF => Ok({ op, root, })
    @gql.TIllegal => Err((illegal_message(), self.pos()))
    _ => Err(("trailing content after selection set", self.pos()))
  }
}

///|
/// TIllegal 转译：词法面白名单外字符统一按「fragment/变量/directive 不在
/// 子集」拒绝面登记（`$`/`@`/`…`/块字符串同路径，消息带原始词法信息）。
fn illegal_message() -> String {
  "fragment/variable/directive syntax not in subset (illegal token at this position)"
}

///|
fn DocParser::parse_selection_set(
  self : DocParser,
) -> Result[Array[QField], (String, Int32)] {
  guard self.peek() is @gql.TLCurly else {
    return Err(("expected `{`", self.pos()))
  }
  self.advance()
  let fields : Array[QField] = []
  while !(self.peek() is @gql.TRCurly) {
    if self.peek() is @gql.TEOF {
      return Err(("unterminated selection set", self.pos()))
    }
    match self.parse_field() {
      Ok(f) => fields.push(f)
      Err(e) => return Err(e)
    }
  }
  self.advance() // consume TRCurly
  Ok(fields)
}

///|
fn DocParser::parse_field(self : DocParser) -> Result[QField, (String, Int32)] {
  let name = match self.peek() {
    @gql.TIdent(s) => s
    @gql.TIllegal => return Err((illegal_message(), self.pos()))
    _ => return Err(("expected field name", self.pos()))
  }
  self.advance()
  // 别名拒绝：选择集上下文里 `name:` 直接跟名称/`{` 即别名形态
  match self.peek() {
    @gql.TColon => return Err(("aliases not supported", self.pos()))
    @gql.TIllegal => return Err((illegal_message(), self.pos()))
    _ => ()
  }
  let args : Array[(String, @gql.GValue)] = []
  if self.peek() is @gql.TLParen {
    self.advance()
    while !(self.peek() is @gql.TRParen) {
      if self.peek() is @gql.TEOF {
        return Err(("unterminated argument list", self.pos()))
      }
      let arg_name = match self.peek() {
        @gql.TIdent(s) => s
        @gql.TIllegal => return Err((illegal_message(), self.pos()))
        _ => return Err(("expected argument name", self.pos()))
      }
      self.advance()
      match self.peek() {
        @gql.TColon => self.advance()
        @gql.TIllegal => return Err((illegal_message(), self.pos()))
        _ => return Err(("expected `:` after argument name", self.pos()))
      }
      let v = match self.parse_value() {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      args.push((arg_name, v))
    }
    self.advance() // consume TRParen
  }
  let sel : Array[QField] = if self.peek() is @gql.TLCurly {
    match self.parse_selection_set() {
      Ok(fields) => fields
      Err(e) => return Err(e)
    }
  } else {
    []
  }
  Ok({ name, args, sel, })
}

///|
fn DocParser::parse_value(
  self : DocParser,
) -> Result[@gql.GValue, (String, Int32)] {
  match self.peek() {
    @gql.TInt(v) => {
      self.advance()
      Ok(@gql.VInt(v))
    }
    @gql.TFloat(v) => {
      self.advance()
      Ok(@gql.VFloat(v))
    }
    @gql.TString(s) => {
      self.advance()
      Ok(@gql.VString(s))
    }
    @gql.TIdent("true") => {
      self.advance()
      Ok(@gql.VBool(true))
    }
    @gql.TIdent("false") => {
      self.advance()
      Ok(@gql.VBool(false))
    }
    @gql.TIdent("null") => {
      self.advance()
      Ok(@gql.VNull)
    }
    @gql.TIdent(s) => {
      self.advance()
      Ok(@gql.VEnum(s))
    }
    @gql.TLBracket => Err(("inline list literals not supported", self.pos()))
    @gql.TIllegal => Err((illegal_message(), self.pos()))
    _ => Err(("expected argument value literal", self.pos()))
  }
}
