/// W9：解析错误模型 + 手写 RD parser。
/// 错误恢复承袭 eql_subset D2：记录错误后跳到同步 token（下一定义首 / `}`）继续
/// 解析（INV-L4：单错不终止整段解析，仍可定位全部错误）。

///|
/// 错误类别——非法 token / 未终止字符串 / 意外 token / 类型包装畸形，可判定区分
#derive(Eq, Debug)
pub(all) enum ParseErrKind {
  IllegalToken
  UnterminatedString
  UnexpectedToken
  MalformedType
}

///|
#derive(Eq, Debug)
pub(all) struct ParseError {
  kind : ParseErrKind
  message : String
  pos : Int32
}

///|
/// 解析产物：局部 AST + 收集到的全部错误
pub(all) struct ParseOutcome {
  ast : GDocument?
  errors : Array[ParseError]
}

///|
priv struct Parser {
  toks : Array[Tok]
  mut pos : Int32
  errs : Array[ParseError]
}

///|
fn Parser::report(
  self : Parser,
  kind : ParseErrKind,
  message : String,
  pos : Int32,
) -> Unit {
  self.errs.push(ParseError::{ kind, message, pos, })
}

///|
fn Parser::peek(self : Parser) -> Token {
  if self.pos < self.toks.length() {
    self.toks[self.pos].tok
  } else {
    TEOF
  }
}

///|
fn Parser::peek_pos(self : Parser) -> Int32 {
  if self.pos < self.toks.length() {
    self.toks[self.pos].pos
  } else {
    0
  }
}

///|
fn Parser::advance(self : Parser) -> Unit {
  if self.pos < self.toks.length() {
    self.pos = self.pos + 1
  }
}

///|
fn Parser::expect(self : Parser, t : Token, what : String) -> Bool {
  if self.peek() == t {
    self.advance()
    true
  } else {
    self.report(UnexpectedToken, "期望 \{what}", self.peek_pos())
    false
  }
}

///|
/// 同步点：下一定义首（type/enum 关键字）或 `}` / EOF
fn Parser::sync_to_def(self : Parser) -> Unit {
  while self.peek() != TEOF {
    match self.peek() {
      TIdent("type") | TIdent("enum") | TRCurly => return
      _ => self.advance()
    }
  }
}

///|
fn Parser::ident(self : Parser, what : String) -> String {
  match self.peek() {
    TIdent(s) => {
      self.advance()
      s
    }
    _ => {
      self.report(UnexpectedToken, "期望 \{what}", self.peek_pos())
      ""
    }
  }
}

///|
/// 类型引用 = Named | Named! | [T] | [T]! | 嵌套组合（可递归）
fn Parser::parse_type(self : Parser) -> GType {
  let inner : GType = match self.peek() {
    TLBracket => {
      self.advance()
      let elem = self.parse_type()
      if self.expect(TRBracket, "]") == false {
        self.report(MalformedType, "列表类型未闭合", self.peek_pos())
      }
      TList(elem)
    }
    TIdent(s) => {
      self.advance()
      TNamed(s)
    }
    _ => {
      self.report(UnexpectedToken, "类型引用", self.peek_pos())
      TNamed("?")
    }
  }
  if self.peek() == TBang {
    self.advance()
    TNonNull(inner)
  } else {
    inner
  }
}

///|
/// 默认值字面量 = Int/Float/String/布尔/null/enum 值
fn Parser::parse_default(self : Parser) -> GValue {
  match self.peek() {
    TInt(v) => {
      self.advance()
      VInt(v)
    }
    TFloat(v) => {
      self.advance()
      VFloat(v)
    }
    TString(s) => {
      self.advance()
      VString(s)
    }
    TIdent("true") => {
      self.advance()
      VBool(true)
    }
    TIdent("false") => {
      self.advance()
      VBool(false)
    }
    TIdent("null") => {
      self.advance()
      VNull
    }
    TIdent(name) => {
      self.advance()
      VEnum(name)
    }
    _ => {
      self.report(UnexpectedToken, "默认值字面量", self.peek_pos())
      VNull
    }
  }
}

///|
/// argument = name: type (= 默认值)?
fn Parser::parse_arg(self : Parser) -> GArg {
  let name = self.ident("argument 名")
  ignore(self.expect(TColon, ":"))
  let t = self.parse_type()
  let mut default : GValue? = None
  if self.peek() == TEq {
    self.advance()
    default = Some(self.parse_default())
  }
  { name, arg_type: t, default, }
}

///|
/// field = name(args?): type
fn Parser::parse_field(self : Parser) -> GField {
  let name = self.ident("field 名")
  let args : Array[GArg] = []
  if self.peek() == TLParen {
    self.advance()
    // 逗号按 GraphQL 语义为无意义分隔（lexer 已跳过）：逐个 argument 消费直到 `)`
    while self.peek() != TRParen && self.peek() != TEOF {
      let before = self.pos
      args.push(self.parse_arg())
      // 进度保证：错误分支可能不消耗 token（如 TIllegal），强制前进防死循环
      if self.pos == before {
        self.report(
          UnexpectedToken,
          "argument 解析无进展",
          self.peek_pos(),
        )
        self.advance()
      }
      if self.peek() == TComma {
        self.advance()
      }
    }
    ignore(self.expect(TRParen, ")"))
  }
  ignore(self.expect(TColon, ":"))
  let t = self.parse_type()
  { name, args, field_type: t, }
}

///|
/// type 定义 = type Name { field* }；implements/interface 等白名单外关键字在此拒绝
fn Parser::parse_typedef(self : Parser) -> GTypeDef {
  self.advance() // 消耗 "type"
  let name = self.ident("type 名")
  let fields : Array[GField] = []
  // implements/interface 在 type 名后即拒绝（§2.3 排除清单），先于 `{` 期望
  if self.peek() == TIdent("implements") || self.peek() == TIdent("interface") {
    self.report(
      UnexpectedToken,
      "白名单外语法: implements/interface（排除清单 §2.3）",
      self.peek_pos(),
    )
    self.sync_to_def()
    return { name, fields, }
  }
  if self.expect(TLCurly, "{") == false {
    self.sync_to_def()
    return { name, fields, }
  }
  while self.peek() != TRCurly && self.peek() != TEOF {
    match self.peek() {
      TIdent("implements") => {
        self.report(
          UnexpectedToken,
          "白名单外语法: implements（排除清单 §2.3）",
          self.peek_pos(),
        )
        self.sync_to_def()
        return { name, fields, }
      }
      TIdent("interface") => {
        self.report(
          UnexpectedToken,
          "白名单外语法: interface（排除清单 §2.3）",
          self.peek_pos(),
        )
        self.sync_to_def()
        return { name, fields, }
      }
      _ => {
        let before = self.pos
        fields.push(self.parse_field())
        // 进度保证：错误分支可能不消耗 token（如 TIllegal），强制前进防死循环
        if self.pos == before {
          self.report(UnexpectedToken, "field 解析无进展", self.peek_pos())
          self.advance()
        }
        if self.peek() == TComma {
          self.advance()
        }
      }
    }
  }
  ignore(self.expect(TRCurly, "}"))
  { name, fields, }
}

///|
/// enum 定义 = enum Name { VALUE* }
fn Parser::parse_enumdef(self : Parser) -> GEnumDef {
  self.advance() // 消耗 "enum"
  let name = self.ident("enum 名")
  let values : Array[String] = []
  if self.expect(TLCurly, "{") == false {
    self.sync_to_def()
    return { name, values, }
  }
  while self.peek() != TRCurly && self.peek() != TEOF {
    match self.peek() {
      TIdent(v) => {
        self.advance()
        values.push(v)
      }
      TComma => self.advance()
      _ => {
        self.report(UnexpectedToken, "enum 值", self.peek_pos())
        self.advance()
      }
    }
  }
  ignore(self.expect(TRCurly, "}"))
  { name, values, }
}

///|
/// document 顶层：type/enum 定义；其余（union/schema{}/directive/scalar/input/extend）
/// 按白名单外语法拒绝并同步，不终止整段解析。
fn Parser::parse_document(self : Parser) -> GDocument {
  let defs : Array[GDef] = []
  while self.peek() != TEOF {
    match self.peek() {
      TIllegal => self.advance()
      TIdent("type") => defs.push(DType(self.parse_typedef()))
      TIdent("enum") => defs.push(DEnum(self.parse_enumdef()))
      TIdent(other) => {
        self.report(
          UnexpectedToken,
          "白名单外语法: \{other}（仅 type/enum 定义可接受）",
          self.peek_pos(),
        )
        self.advance()
        self.sync_to_def()
      }
      _ => {
        self.report(
          UnexpectedToken,
          "定义首（type/enum）",
          self.peek_pos(),
        )
        self.advance()
        self.sync_to_def()
      }
    }
  }
  GDocument::{ defs, }
}

///|
/// 入口：lex + parse；错误（词法或解析）即不产 AST——半 token 流上的伪 AST 会被
/// 下游误用，错误位置与计数面已覆盖错误恢复需求（plan 错误模型目标 4）。
pub fn parse(src : String) -> ParseOutcome {
  let errs : Array[ParseError] = []
  let toks = lex(src, errs)
  let p = Parser::{ toks, pos: 0, errs, }
  let doc = p.parse_document()
  let ast = if errs.is_empty() { Some(doc) } else { None }
  { ast, errors: errs, }
}
