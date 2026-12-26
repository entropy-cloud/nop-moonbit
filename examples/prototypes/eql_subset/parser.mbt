/// WI27 原型：解析错误模型 + 手写 RD parser。
/// 选型按 06-language-frontend.md §(a)：EQL 手写 RD；错误恢复按 §(d) D2：
/// 记录错误后跳到同步 token 继续解析（INV-L4：单错不终止整段解析）。

///|
/// 错误类别——非法 token / 不完整表达式 / 未知函数 / 非预期 token 可判定区分（清单⑤）
#derive(Eq, Debug)
pub(all) enum ParseErrKind {
  IllegalToken
  IncompleteExpr
  UnknownFunction
  UnexpectedToken
}

///|
#derive(Eq, Debug)
pub(all) struct ParseError {
  kind : ParseErrKind
  message : String
  pos : Int32
}

///|
/// 解析产物：局部 AST + 收集到的全部错误（INV-L4：错误后仍产出可用的部分 AST）
pub(all) struct ParseOutcome {
  ast : Select?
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
fn Parser::expect_int(self : Parser, what : String) -> Int32 {
  match self.peek() {
    TInt(v) => {
      self.advance()
      v.to_int()
    }
    _ => {
      self.report(
        UnexpectedToken,
        "期望 \{what}（整数）",
        self.peek_pos(),
      )
      0
    }
  }
}

///|
/// 同步点集合：错误后跳到此集合中的 token（不消费），交给外层循环继续
fn is_sync(t : Token) -> Bool {
  match t {
    TAnd | TOr | TRParen | TComma | TOrder | TLimit | TFrom | TWhere | TEOF =>
      true
    _ => false
  }
}

///|
fn Parser::skip_to_sync(self : Parser) -> Unit {
  while is_sync(self.peek()) == false {
    self.advance()
  }
}

///|
/// 函数调用超出子集：报告 UnknownFunction 后跳过整个实参括号，解析继续
fn Parser::skip_function_call(self : Parser, name : String) -> Unit {
  self.report(
    UnknownFunction,
    "未知函数 '\{name}'（函数调用超出 EQL 子集）",
    self.peek_pos(),
  )
  let mut depth = 0
  while self.peek() != TEOF {
    match self.peek() {
      TLParen => depth = depth + 1
      TRParen => {
        depth = depth - 1
        self.advance()
        if depth <= 0 {
          return
        }
        continue
      }
      _ => ()
    }
    self.advance()
  }
}

///|
fn Parser::parse_operand(self : Parser) -> Expr {
  match self.peek() {
    TIdent(name) => {
      self.advance()
      if self.peek() == TLParen {
        self.skip_function_call(name)
      }
      Expr::Col(name)
    }
    TInt(v) => {
      self.advance()
      Expr::Lit(@vae.VInt(v))
    }
    TDec(d) => {
      self.advance()
      Expr::Lit(@vae.VDec(d))
    }
    TStr(s) => {
      self.advance()
      Expr::Lit(@vae.VStr(s))
    }
    TTrue => {
      self.advance()
      Expr::Lit(@vae.VBool(true))
    }
    TFalse => {
      self.advance()
      Expr::Lit(@vae.VBool(false))
    }
    TNull => {
      self.advance()
      Expr::Lit(@vae.VNull)
    }
    TIllegal => {
      self.report(IllegalToken, "非法 token", self.peek_pos())
      self.advance()
      Expr::Lit(@vae.VNull)
    }
    _ => {
      self.report(
        IncompleteExpr,
        "不完整表达式：期望操作数",
        self.peek_pos(),
      )
      Expr::Lit(@vae.VNull)
    }
  }
}

///|
fn Parser::parse_in_list(self : Parser) -> Array[@vae.Value] {
  let items : Array[@vae.Value] = []
  while self.peek() != TEOF && self.peek() != TRParen {
    match self.peek() {
      TInt(v) => {
        self.advance()
        items.push(@vae.VInt(v))
      }
      TDec(d) => {
        self.advance()
        items.push(@vae.VDec(d))
      }
      TStr(s) => {
        self.advance()
        items.push(@vae.VStr(s))
      }
      TTrue => {
        self.advance()
        items.push(@vae.VBool(true))
      }
      TFalse => {
        self.advance()
        items.push(@vae.VBool(false))
      }
      TNull => {
        self.advance()
        items.push(@vae.VNull)
      }
      _ => {
        self.report(
          UnexpectedToken,
          "IN 列表期望字面量",
          self.peek_pos(),
        )
        self.skip_to_sync()
        return items
      }
    }
    if self.peek() == TComma {
      self.advance()
    } else {
      break
    }
  }
  if self.expect(TRParen, "')'") == false {
    self.report(
      IncompleteExpr,
      "不完整表达式：IN 列表未闭合",
      self.peek_pos(),
    )
  }
  items
}

///|
fn Parser::parse_comparison(self : Parser) -> Cond {
  let lhs = self.parse_operand()
  match self.peek() {
    TEq => {
      self.advance()
      Cond::Compare(lhs, CmpEq, self.parse_operand())
    }
    TNe => {
      self.advance()
      Cond::Compare(lhs, CmpNe, self.parse_operand())
    }
    TLt => {
      self.advance()
      Cond::Compare(lhs, CmpLt, self.parse_operand())
    }
    TLe => {
      self.advance()
      Cond::Compare(lhs, CmpLe, self.parse_operand())
    }
    TGt => {
      self.advance()
      Cond::Compare(lhs, CmpGt, self.parse_operand())
    }
    TGe => {
      self.advance()
      Cond::Compare(lhs, CmpGe, self.parse_operand())
    }
    TIs => {
      self.advance()
      let mut negated = false
      if self.peek() == TNot {
        self.advance()
        negated = true
      }
      if self.expect(TNull, "NULL") == false {
        self.report(
          IncompleteExpr,
          "不完整表达式：IS 后期望 NULL",
          self.peek_pos(),
        )
        self.skip_to_sync()
      }
      if negated {
        Cond::IsNotNull(lhs)
      } else {
        Cond::IsNull(lhs)
      }
    }
    TIn => {
      self.advance()
      if self.expect(TLParen, "'('") == false {
        self.report(
          IncompleteExpr,
          "不完整表达式：IN 后期望 '('",
          self.peek_pos(),
        )
        self.skip_to_sync()
        return Cond::In(lhs, [])
      }
      Cond::In(lhs, self.parse_in_list())
    }
    TLike => {
      self.advance()
      Cond::Like(lhs, self.parse_operand())
    }
    _ => {
      self.report(
        UnexpectedToken,
        "期望比较运算符 / IN / IS NULL / LIKE",
        self.peek_pos(),
      )
      self.skip_to_sync()
      Cond::Compare(lhs, CmpEq, Expr::Lit(@vae.VNull))
    }
  }
}

///|
fn Parser::parse_primary_cond(self : Parser) -> Cond {
  if self.peek() == TLParen {
    self.advance()
    let c = self.parse_or_cond()
    if self.expect(TRParen, "')'") == false {
      self.report(
        IncompleteExpr,
        "不完整表达式：条件括号未闭合",
        self.peek_pos(),
      )
    }
    c
  } else {
    self.parse_comparison()
  }
}

///|
fn Parser::parse_and_cond(self : Parser) -> Cond {
  let mut left = self.parse_primary_cond()
  while self.peek() == TAnd {
    self.advance()
    left = Cond::And(left, self.parse_primary_cond())
  }
  left
}

///|
fn Parser::parse_or_cond(self : Parser) -> Cond {
  let mut left = self.parse_and_cond()
  while self.peek() == TOr {
    self.advance()
    left = Cond::Or(left, self.parse_and_cond())
  }
  left
}

///|
fn Parser::parse_select(self : Parser) -> Select? {
  if self.expect(TSelect, "SELECT") == false {
    self.skip_to_sync()
  }
  let mut distinct = false
  if self.peek() == TDistinct {
    self.advance()
    distinct = true
  }
  let columns : Array[String] = []
  while self.peek() != TEOF {
    match self.peek() {
      TIdent(name) => {
        self.advance()
        if self.peek() == TLParen {
          self.skip_function_call(name)
        }
        columns.push(name)
      }
      TIllegal => {
        self.report(IllegalToken, "非法 token", self.peek_pos())
        self.advance()
      }
      _ => {
        self.report(UnexpectedToken, "期望列名", self.peek_pos())
        break
      }
    }
    if self.peek() == TComma {
      self.advance()
    } else {
      break
    }
  }
  let mut entity = ""
  if self.expect(TFrom, "FROM") == false {
    self.report(
      IncompleteExpr,
      "不完整表达式：缺少 FROM 子句",
      self.peek_pos(),
    )
  }
  match self.peek() {
    TIdent(name) => {
      self.advance()
      entity = name
    }
    _ => self.report(UnexpectedToken, "期望实体名", self.peek_pos())
  }
  let mut where_cond : Cond? = None
  if self.peek() == TWhere {
    self.advance()
    where_cond = Some(self.parse_or_cond())
  }
  let order_by : Array[OrderItem] = []
  if self.peek() == TOrder {
    self.advance()
    if self.expect(TBy, "BY") == false {
      self.skip_to_sync()
    }
    while self.peek() != TEOF {
      match self.peek() {
        TIdent(col) => {
          self.advance()
          let mut desc = false
          if self.peek() == TDesc {
            self.advance()
            desc = true
          } else if self.peek() == TAsc {
            self.advance()
          }
          order_by.push(OrderItem::{ col, desc, })
        }
        _ => {
          self.report(UnexpectedToken, "ORDER BY 期望列名", self.peek_pos())
          self.skip_to_sync()
          break
        }
      }
      if self.peek() == TComma {
        self.advance()
      } else {
        break
      }
    }
  }
  let mut limit : Limit? = None
  if self.peek() == TLimit {
    self.advance()
    let n = self.expect_int("LIMIT 数量")
    let mut offset = 0
    if self.peek() == TOffset {
      self.advance()
      offset = self.expect_int("OFFSET 数量")
    }
    limit = Some(Limit::{ limit: n, offset, })
  }
  if self.peek() != TEOF {
    self.report(UnexpectedToken, "语句末尾多余 token", self.peek_pos())
  }
  if columns.length() == 0 || entity == "" {
    None
  } else {
    Some(Select::{ distinct, columns, entity, where_cond, order_by, limit, })
  }
}

///|
/// 解析入口：错误收集不中断（INV-L4）
pub fn parse(src : String) -> ParseOutcome {
  let errs : Array[ParseError] = []
  let toks = lex(src, errs)
  let p = Parser::{ toks, pos: 0, errs, }
  let ast = p.parse_select()
  { ast, errors: errs, }
}

///|
test "lexer：典型查询产出 token 流" {
  let errs : Array[ParseError] = []
  let toks = lex("SELECT name FROM User", errs)
  assert_eq(toks.length(), 5)
  assert_eq(toks[0].tok, TSelect)
  assert_eq(toks[2].tok, TFrom)
  assert_eq(toks[3].tok, TIdent("User"))
  assert_eq(toks[3].tok, TIdent("User"))
  assert_eq(errs.length(), 0)
}

///|
test "lexer：字符串字面量转义与数字" {
  let errs : Array[ParseError] = []
  let toks = lex("'a''b' 42 3.14", errs)
  assert_eq(toks[0].tok, TStr("a'b"))
  assert_eq(toks[1].tok, TInt(42L))
  match toks[2].tok {
    TDec(d) => assert_eq(@vae.dec_to_string(d), "3.14")
    _ => fail("expected TDec")
  }
  assert_eq(errs.length(), 0)
}

///|
test "lexer：非法字符记入错误并跳过" {
  let errs : Array[ParseError] = []
  let toks = lex("SELECT # FROM x", errs)
  assert_eq(errs.length(), 0)
  assert_eq(toks[1].tok, TIllegal)
  assert_eq(toks[1].pos, 7)
}
