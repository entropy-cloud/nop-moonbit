/// Peek-match DSL parser + text-buffer checker — the OWN restricted predicate
/// face (Closed Adjudication (c)): PeekMatchRuleParser grammar ported.
///   rule+ := ('*' '=>' ident | expr '=>' ident)+
///   expr := or ; or := and ('or' and)* ; and := not ('and' not)* ;
///   not := '!' primary | primary ; primary := '(' expr ')' | condition
///   condition := GET '(' number ',' number ')' '==' ('str' | 0xhex | ident)
/// Upstream tokenizes `==` as the only operator; rules are whitespace/newline
/// separated (Lexer + Parser, incl. short-circuit LogicalExpr evaluation in
/// src/model match.mbt). The TextDataPeekChecker projection
/// (ModelBasedTextRecordDeserializer.java:136-169) peeks (offset,length) chars
/// and compares equality (string primary; hex compared byte-wise against the
/// peeked text; out-of-range peek -> no match).

///|
/// Tokenizer token (upstream Lexer TokenType projection; and/or are
/// case-insensitive keywords per readIdentifier).
priv enum Tok {
  TGet
  TAnd
  TOr
  TLparen
  TRparen
  TComma
  TEq
  TArrow
  TNot
  TStar
  TNumber(Int32)
  TStr(String)
  THex(Array[Int32])
  TIdent(String)
  TEof
}

///|
fn is_ws(code : Int32) -> Bool {
  code == 32 || code == 9 || code == 10 || code == 13
}

///|
fn is_digit(code : Int32) -> Bool {
  code >= 48 && code <= 57
}

///|
fn is_ident_start(code : Int32) -> Bool {
  (code >= 65 && code <= 90) || (code >= 97 && code <= 122) || code == 95
}

///|
fn is_ident_char(code : Int32) -> Bool {
  is_ident_start(code) || is_digit(code)
}

///|
fn hex_val(code : Int32) -> Int32? {
  if code >= 48 && code <= 57 {
    return Some(code - 48)
  }
  if code >= 97 && code <= 102 {
    return Some(code - 87)
  }
  if code >= 65 && code <= 70 {
    return Some(code - 55)
  }
  None
}

///|
/// Tokenize (PeekMatchRuleParser.Lexer.tokenize projection; unterminated
/// string / unexpected char / odd hex -> EPeekParse).
fn tokenize_peek(text : String) -> Array[Tok] raise MappingError {
  let toks : Array[Tok] = []
  let n = text.length()
  let mut i = 0
  while i < n {
    let code = text[i].to_int()
    if is_ws(code) {
      i = i + 1
    } else if code == 42 {
      toks.push(TStar)
      i = i + 1
    } else if code == 40 {
      toks.push(TLparen)
      i = i + 1
    } else if code == 41 {
      toks.push(TRparen)
      i = i + 1
    } else if code == 44 {
      toks.push(TComma)
      i = i + 1
    } else if code == 39 {
      let buf = StringBuilder()
      i = i + 1
      let mut closed = false
      while i < n {
        let c2 = text[i].to_int()
        if c2 == 39 {
          closed = true
          break
        }
        buf.write_char(Int32::unsafe_to_char(c2))
        i = i + 1
      }
      if !closed {
        raise MappingError::EPeekParse("unterminated string at \{i}")
      }
      i = i + 1
      toks.push(TStr(buf.to_string()))
    } else if code == 61 && i + 1 < n && text[i + 1].to_int() == 61 {
      toks.push(TEq)
      i = i + 2
    } else if code == 61 && i + 1 < n && text[i + 1].to_int() == 62 {
      toks.push(TArrow)
      i = i + 2
    } else if code == 33 {
      toks.push(TNot)
      i = i + 1
    } else if code == 48 && i + 1 < n && text[i + 1].to_int() == 120 {
      i = i + 2
      let digits : Array[Int32] = []
      while i < n {
        match hex_val(text[i].to_int()) {
          Some(v) => {
            digits.push(v)
            i = i + 1
          }
          None => break
        }
      }
      if digits.length() == 0 || digits.length() % 2 != 0 {
        raise MappingError::EPeekParse("bad hex literal after 0x")
      }
      let bytes : Array[Int32] = []
      let mut k = 0
      while k < digits.length() {
        bytes.push(digits[k] * 16 + digits[k + 1])
        k = k + 2
      }
      toks.push(THex(bytes))
    } else if is_digit(code) {
      let mut num = 0
      while i < n && is_digit(text[i].to_int()) {
        num = num * 10 + (text[i].to_int() - 48)
        i = i + 1
      }
      toks.push(TNumber(num))
    } else if is_ident_start(code) {
      let buf = StringBuilder()
      while i < n && is_ident_char(text[i].to_int()) {
        buf.write_char(Int32::unsafe_to_char(text[i].to_int()))
        i = i + 1
      }
      let word = buf.to_string()
      let lower = word.to_lower()
      match lower {
        "get" => toks.push(TGet)
        "and" => toks.push(TAnd)
        "or" => toks.push(TOr)
        _ => toks.push(TIdent(word))
      }
    } else {
      raise MappingError::EPeekParse("unexpected character at \{i}")
    }
  }
  toks.push(TEof)
  toks
}

///|
/// Recursive-descent parser (PeekMatchRuleParser.Parser projection).
priv struct PeekParser {
  toks : Array[Tok]
  mut pos : Int32
}

///|
fn PeekParser::peek_tok(self : PeekParser) -> Tok {
  self.toks[self.pos]
}

///|
fn PeekParser::advance(self : PeekParser) -> Tok {
  let t = self.toks[self.pos]
  if self.pos + 1 < self.toks.length() {
    self.pos = self.pos + 1
  }
  t
}

///|
fn PeekParser::expect_arrow(self : PeekParser) -> Unit raise MappingError {
  if self.peek_tok() is TArrow {
    let _ = self.advance()
    return
  }
  raise MappingError::EPeekParse("expected => at token \{self.pos}")
}

///|
fn PeekParser::expect_ident(self : PeekParser) -> String raise MappingError {
  match self.peek_tok() {
    TIdent(word) => {
      let _ = self.advance()
      word
    }
    _ =>
      raise MappingError::EPeekParse(
        "expected result type at token \{self.pos}",
      )
  }
}

///|
fn PeekParser::parse_expr(self : PeekParser) -> @m.PeekExpr raise MappingError {
  self.parse_or()
}

///|
fn PeekParser::parse_or(self : PeekParser) -> @m.PeekExpr raise MappingError {
  let mut left = self.parse_and()
  while self.peek_tok() is TOr {
    let _ = self.advance()
    let right = self.parse_and()
    left = @m.POr(left, right)
  }
  left
}

///|
fn PeekParser::parse_and(self : PeekParser) -> @m.PeekExpr raise MappingError {
  let mut left = self.parse_not()
  while self.peek_tok() is TAnd {
    let _ = self.advance()
    let right = self.parse_not()
    left = @m.PAnd(left, right)
  }
  left
}

///|
fn PeekParser::parse_not(self : PeekParser) -> @m.PeekExpr raise MappingError {
  if self.peek_tok() is TNot {
    let _ = self.advance()
    return @m.PNot(self.parse_primary())
  }
  self.parse_primary()
}

///|
fn PeekParser::parse_primary(
  self : PeekParser,
) -> @m.PeekExpr raise MappingError {
  if self.peek_tok() is TLparen {
    let _ = self.advance()
    let expr = self.parse_expr()
    if self.peek_tok() is TRparen {
      let _ = self.advance()
      return expr
    }
    raise MappingError::EPeekParse("expected ) at token \{self.pos}")
  }
  self.parse_condition()
}

///|
fn PeekParser::parse_condition(
  self : PeekParser,
) -> @m.PeekExpr raise MappingError {
  if !(self.peek_tok() is TGet) {
    raise MappingError::EPeekParse("expected GET at token \{self.pos}")
  }
  let _ = self.advance()
  if !(self.peek_tok() is TLparen) {
    raise MappingError::EPeekParse("expected ( at token \{self.pos}")
  }
  let _ = self.advance()
  let offset = match self.peek_tok() {
    TNumber(n) => {
      let _ = self.advance()
      n
    }
    _ =>
      raise MappingError::EPeekParse(
        "expected offset number at token \{self.pos}",
      )
  }
  if !(self.peek_tok() is TComma) {
    raise MappingError::EPeekParse("expected , at token \{self.pos}")
  }
  let _ = self.advance()
  let length = match self.peek_tok() {
    TNumber(n) => {
      let _ = self.advance()
      n
    }
    _ =>
      raise MappingError::EPeekParse(
        "expected length number at token \{self.pos}",
      )
  }
  if !(self.peek_tok() is TRparen) {
    raise MappingError::EPeekParse("expected ) at token \{self.pos}")
  }
  let _ = self.advance()
  if !(self.peek_tok() is TEq) {
    raise MappingError::EPeekParse("expected == at token \{self.pos}")
  }
  let _ = self.advance()
  let value = match self.peek_tok() {
    TStr(s) => {
      let _ = self.advance()
      @m.PVStr(s)
    }
    THex(bytes) => {
      let _ = self.advance()
      @m.PVBytes(bytes)
    }
    TIdent(word) => {
      let _ = self.advance()
      @m.PVStr(word)
    }
    _ =>
      raise MappingError::EPeekParse(
        "expected string/hex/identifier at token \{self.pos}",
      )
  }
  @m.PCond({ offset, length, value, })
}

///|
/// Parse a full rule text into a @m.PeekMatchRule (PeekMatchRuleParser.
/// parseMatchRule). Failures raise EPeekParse.
pub fn parse_peek_match_rule(
  text : String,
) -> @m.PeekMatchRule raise MappingError {
  let parser : PeekParser = { toks: tokenize_peek(text), pos: 0, }
  let rules : Array[@m.PeekRule] = []
  let mut steps = 0
  while !(parser.peek_tok() is TEof) {
    steps = steps + 1
    if steps > 1000 {
      raise MappingError::EPeekParse("rule count overflow")
    }
    let cond : @m.PeekExpr? = match parser.peek_tok() {
      TStar => {
        let _ = parser.advance()
        None
      }
      _ => Some(parser.parse_expr())
    }
    parser.expect_arrow()
    let result_type = parser.expect_ident()
    rules.push({ cond, result_type, })
  }
  if rules.is_empty() {
    raise MappingError::EPeekParse("empty rule set")
  }
  { rules, }
}

///|
/// Text buffer checker — ModelBasedTextRecordDeserializer.TextDataPeekChecker
/// projection: peek (offset, length) chars from the text and compare equality.
/// Out-of-range peek -> condition false (upstream IO error path adapted to a
/// pure no-match; registered in README). Hex values compare byte-wise against
/// the peeked text code units (ASCII domain; non-ASCII hex = degradation).
pub(all) struct TextPeekBuffer {
  text : String
}

///|
/// TextPeekBuffer::new over a text payload.
pub fn TextPeekBuffer::new(text : String) -> TextPeekBuffer {
  { text, }
}

///|
/// peek_next projection: substring [offset, offset+length) or None when the
/// window falls outside the buffer.
pub fn TextPeekBuffer::peek_next(
  self : TextPeekBuffer,
  offset : Int32,
  length : Int32,
) -> String? {
  let n = self.text.length()
  if offset < 0 || length < 0 || offset + length > n {
    return None
  }
  let buf = StringBuilder()
  for i in offset..<(offset + length) {
    buf.write_char(Int32::unsafe_to_char(self.text[i].to_int()))
  }
  Some(buf.to_string())
}

///|
/// Condition predicate for match_rule — TextDataPeekChecker projection
/// (ModelBasedTextRecordDeserializer.java:136-169 matchCondition): equality
/// of the peeked window against the string / hex-bytes condition value.
pub fn TextPeekBuffer::match_condition(
  self : TextPeekBuffer,
  cond : @m.PeekCondition,
) -> Bool {
  match self.peek_next(cond.offset, cond.length) {
    None => false
    Some(text) =>
      match cond.value {
        @m.PVStr(v) => v == text
        @m.PVBytes(bytes) =>
          if bytes.length() != text.length() {
            false
          } else {
            let mut i = 0
            let mut ok = true
            while i < bytes.length() {
              if bytes[i] != text[i].to_int() {
                ok = false
                break
              }
              i = i + 1
            }
            ok
          }
      }
  }
}

///|
/// Predicate view for match_rule (upstream IPeekMatchConditionChecker face).
pub fn TextPeekBuffer::checker(
  self : TextPeekBuffer,
) -> (@m.PeekCondition) -> Bool {
  fn(cond) { self.match_condition(cond) }
}
