///|
/// A tiny arithmetic language: numbers, `+ - * /`, parentheses.
/// It shows the full pipeline the guide describes: lexer -> parser -> AST -> eval.
#derive(Debug, Eq)
pub(all) enum Token {
  Num(Int32)
  Plus
  Minus
  Star
  Slash
  LParen
  RParen
  Eof
}

///|
pub suberror ParseError {
  UnexpectedChar(UInt16, offset~ : Int32)
  UnexpectedToken(Token)
  UnclosedParen(offset~ : Int32)
}

///|
#derive(Debug, Eq)
pub(all) enum Ast {
  Lit(Int32)
  Bin(op~ : Token, left~ : Ast, right~ : Ast)
}

///|
priv struct Lexer {
  src : StringView
  mut pos : Int32
}

///|
fn is_space(c : UInt16) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r'
}

///|
fn Lexer::skip_spaces(self : Lexer) -> Unit {
  while self.pos < self.src.length() && is_space(self.src.unsafe_get(self.pos)) {
    self.pos = self.pos + 1
  }
}

///|
fn Lexer::next(self : Lexer) -> Token raise ParseError {
  self.skip_spaces()
  if self.pos >= self.src.length() {
    return Eof
  }
  let c = self.src.unsafe_get(self.pos)
  self.pos = self.pos + 1
  match c {
    '0'..<='9' => {
      let mut n = c.to_int() - '0'.to_int()
      while self.pos < self.src.length() &&
            self.src.unsafe_get(self.pos) is ('0'..<='9') {
        let d = self.src.unsafe_get(self.pos)
        n = n * 10 + (d.to_int() - '0'.to_int())
        self.pos = self.pos + 1
      }
      Num(n)
    }
    '+' => Plus
    '-' => Minus
    '*' => Star
    '/' => Slash
    '(' => LParen
    ')' => RParen
    _ => raise ParseError::UnexpectedChar(c, offset=self.pos - 1)
  }
}

///|
priv struct Parser {
  lexer : Lexer
  mut lookahead : Token
}

///|
fn Parser::new(input : StringView) -> Parser raise ParseError {
  let lexer = { src: input, pos: 0, }
  let lookahead = lexer.next()
  { lexer, lookahead, }
}

///|
fn Parser::advance(self : Parser) -> Token raise ParseError {
  let current = self.lookahead
  self.lookahead = self.lexer.next()
  current
}

///|
fn Parser::expect(self : Parser, expected : Token) -> Token raise ParseError {
  if self.lookahead == expected {
    self.advance()
  } else {
    raise ParseError::UnexpectedToken(self.lookahead)
  }
}

///|
fn Parser::expr(self : Parser) -> Ast raise ParseError {
  let mut left = self.term()
  while self.lookahead is (Plus | Minus) {
    let op = self.advance()
    let right = self.term()
    left = Bin(op~, left~, right~)
  }
  left
}

///|
fn Parser::term(self : Parser) -> Ast raise ParseError {
  let mut left = self.atom()
  while self.lookahead is (Star | Slash) {
    let op = self.advance()
    let right = self.atom()
    left = Bin(op~, left~, right~)
  }
  left
}

///|
fn Parser::atom(self : Parser) -> Ast raise ParseError {
  match self.lookahead {
    Num(n) => {
      self.advance() |> ignore
      Lit(n)
    }
    LParen => {
      let offset = self.lexer.pos
      self.advance() |> ignore
      let inner = self.expr()
      if self.lookahead is RParen {
        self.advance() |> ignore
        inner
      } else {
        raise ParseError::UnclosedParen(offset~)
      }
    }
    _ => raise ParseError::UnexpectedToken(self.lookahead)
  }
}

///|
/// Parse a complete input (the whole input must be consumed).
pub fn parse(input : StringView) -> Ast raise ParseError {
  let parser = Parser::new(input)
  let ast = parser.expr()
  parser.expect(Eof) |> ignore
  ast
}

///|
pub fn eval(ast : Ast) -> Int32 raise {
  match ast {
    Lit(n) => n
    Bin(op~, left~, right~) => {
      let l = eval(left)
      let r = eval(right)
      match op {
        Plus => l + r
        Minus => l - r
        Star => l * r
        Slash => if r == 0 { raise Failure("division by zero") } else { l / r }
        _ => raise Failure("not a binary operator")
      }
    }
  }
}

///|
test "precedence and parentheses" {
  assert_eq(eval(parse("1+2*3")), 7)
  assert_eq(eval(parse("(1+2)*3")), 9)
  assert_eq(eval(parse("10 - 4 / 2")), 8)
}

///|
test "errors are structured" {
  try parse("(1+2") catch {
    UnclosedParen(..) => ()
    _ => fail("expected UnclosedParen")
  } noraise {
    _ => fail("expected an error")
  }
  try parse("1+") catch {
    UnexpectedToken(Eof) => ()
    _ => fail("expected UnexpectedToken(Eof)")
  } noraise {
    _ => fail("expected an error")
  }
  try parse("1 $ 2") catch {
    UnexpectedChar('$', ..) => ()
    _ => fail("expected UnexpectedChar")
  } noraise {
    _ => fail("expected an error")
  }
}
