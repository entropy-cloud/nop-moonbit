/// nop-jq syntax 包：递归下降解析器（INV-Q3）。封闭子集文法表见 module README。
/// 优先级（低→高）：pipe | comma | // | or | and | 比较 | + - | * / % | 一元负号 | 后缀 | primary。

///|
priv struct Parser {
  toks : Array[Tok]
  pos : Array[Int32]
}

///|
fn Parser::peek(self : Parser) -> Tok {
  self.toks[self.pos[0]]
}

///|
fn Parser::next(self : Parser) -> Tok {
  let t = self.toks[self.pos[0]]
  self.pos[0] = self.pos[0] + 1
  t
}

///|
fn Parser::fail(self : Parser, msg~ : String) -> JqError {
  JqError::EParse(msg~, pos=self.pos[0].to_int())
}

///|
fn Parser::expect(
  self : Parser,
  msg~ : String,
  pred~ : (Tok) -> Bool,
) -> Tok raise {
  let t = self.next()
  if pred(t) {
    t
  } else {
    raise self.fail(msg~)
  }
}

///|
fn is_kw(t : Tok, kw : String) -> Bool {
  match t {
    TIdent(s) => s == kw
    _ => false
  }
}

///|
/// 入口：解析整条查询（消耗至输入尾）
pub fn parse(text : String) -> Node raise {
  let p = Parser::{ toks: lex(text), pos: [0], }
  let n = p.parse_pipe()
  match p.next() {
    TEnd => n
    _ => raise p.fail(msg="unexpected trailing input")
  }
}

///|
/// pipe 层：def / as 绑定 / |
fn Parser::parse_pipe(self : Parser) -> Node raise {
  if is_kw(self.peek(), "def") {
    let _ = self.next()
    match self.next() {
      TIdent(name) => {
        let params : Array[String] = []
        if self.peek() is TLParen {
          let _ = self.next()
          match self.next() {
            TVar(v) => params.push(v)
            TIdent(v) => params.push(v)
            _ =>
              raise self.fail(
                msg="def parameter must be $var or bare filter (destructuring degraded)",
              )
          }
          if self.peek() is TRParen {
            let _ = self.next()
          } else {
            raise self.fail(msg="def supports 0/1 arity only (closed grammar)")
          }
        }
        let _ = self.expect(msg="def body needs ':'", pred=t => t is TColon)
        let body = self.parse_pipe()
        let _ = self.expect(msg="def needs ';'", pred=t => t is TSemi)
        let rest = self.parse_pipe()
        NDef(name, params, body, rest)
      }
      _ => raise self.fail(msg="def needs a name")
    }
  } else {
    let left = self.parse_comma()
    if is_kw(self.peek(), "as") {
      let _ = self.next()
      match self.next() {
        TVar(v) => {
          let _ = self.expect(msg="as binding needs '|'", pred=t => t is TPipe)
          let body = self.parse_pipe()
          NAsBind(left, v, body)
        }
        TLBrack =>
          raise self.fail(msg="as destructuring degraded (closed grammar)")
        _ => raise self.fail(msg="as needs $var (no destructuring)")
      }
    } else if self.peek() is TPipe {
      let _ = self.next()
      let right = self.parse_pipe()
      NPipe(left, right)
    } else {
      left
    }
  }
}

///|
fn Parser::parse_comma(self : Parser) -> Node raise {
  let left = self.parse_alt()
  if self.peek() is TComma {
    let _ = self.next()
    let right = self.parse_comma()
    NComma(left, right)
  } else {
    left
  }
}

///|
/// `//` 右结合
fn Parser::parse_alt(self : Parser) -> Node raise {
  let left = self.parse_or()
  if self.peek() is TAlt {
    let _ = self.next()
    let right = self.parse_alt()
    NAlt(left, right)
  } else {
    left
  }
}

///|
fn Parser::parse_or(self : Parser) -> Node raise {
  let mut left = self.parse_and()
  while is_kw(self.peek(), "or") {
    let _ = self.next()
    let right = self.parse_and()
    left = NOr(left, right)
  }
  left
}

///|
fn Parser::parse_and(self : Parser) -> Node raise {
  let mut left = self.parse_cmp()
  while is_kw(self.peek(), "and") {
    let _ = self.next()
    let right = self.parse_cmp()
    left = NAnd(left, right)
  }
  left
}

///|
fn Parser::parse_cmp(self : Parser) -> Node raise {
  let left = self.parse_add()
  let b : Binop? = match self.peek() {
    TEq => Some(BEq)
    TNe => Some(BNe)
    TLT => Some(BLt)
    TLe => Some(BLe)
    TGT => Some(BGt)
    TGe => Some(BGe)
    _ => None
  }
  match b {
    Some(op) => {
      let _ = self.next()
      let right = self.parse_add()
      NBinop(op, left, right)
    }
    None => left
  }
}

///|
fn Parser::parse_add(self : Parser) -> Node raise {
  let mut left = self.parse_mul()
  while true {
    let op : Binop? = match self.peek() {
      TPlus => Some(BAdd)
      TMinus => Some(BSub)
      _ => None
    }
    match op {
      Some(b) => {
        let _ = self.next()
        let right = self.parse_mul()
        left = NBinop(b, left, right)
      }
      None => break
    }
  }
  left
}

///|
fn Parser::parse_mul(self : Parser) -> Node raise {
  let mut left = self.parse_unary()
  while true {
    let op : Binop? = match self.peek() {
      TStar => Some(BMul)
      TSlash => Some(BDiv)
      TPercent => Some(BMod)
      _ => None
    }
    match op {
      Some(b) => {
        let _ = self.next()
        let right = self.parse_unary()
        left = NBinop(b, left, right)
      }
      None => break
    }
  }
  left
}

///|
fn Parser::parse_unary(self : Parser) -> Node raise {
  if self.peek() is TMinus {
    let _ = self.next()
    let inner = self.parse_postfix()
    NNeg(inner)
  } else {
    self.parse_postfix()
  }
}

///|
/// 后缀链：.foo / .[] / .[e] / [a:b] / ?
fn Parser::parse_postfix(self : Parser) -> Node raise {
  let mut node = self.parse_primary()
  while true {
    let t = self.peek()
    if t is TField(name) {
      let _ = self.next()
      node = NField(node, name)
    } else if t is TDot {
      // `.[`：identity 后接 bracket 形
      if self.toks[self.pos[0] + 1] is TLBrack {
        let _ = self.next()
      } else {
        break
      }
    } else if t is TLBrack {
      let _ = self.next()
      if self.peek() is TRBrack {
        let _ = self.next()
        node = NIterate(node)
      } else if self.peek() is TColon {
        let _ = self.next()
        let to = self.parse_slice_end()
        let _ = self.expect(msg="slice needs ']'", pred=t2 => t2 is TRBrack)
        node = NSlice(node, None, Some(to))
      } else {
        let from = self.parse_pipe()
        if self.peek() is TColon {
          let _ = self.next()
          if self.peek() is TRBrack {
            let _ = self.next()
            node = NSlice(node, Some(from), None)
          } else {
            let to = self.parse_slice_end()
            let _ = self.expect(msg="slice needs ']'", pred=t2 => t2 is TRBrack)
            node = NSlice(node, Some(from), Some(to))
          }
        } else {
          let _ = self.expect(msg="index needs ']'", pred=t2 => t2 is TRBrack)
          node = NIndex(node, from)
        }
      }
    } else if t is TQuestion {
      let _ = self.next()
      node = NOptional(node)
    } else {
      break
    }
  }
  node
}

///|
fn Parser::parse_slice_end(self : Parser) -> Node raise {
  if self.peek() is TRBrack {
    // 空端 = 开放端（eval 侧以 None 处理；此处不容许，因为先于此检查 TColon 面）
    raise self.fail(msg="slice end missing")
  } else {
    self.parse_pipe()
  }
}

///|
fn Parser::parse_primary(self : Parser) -> Node raise {
  let t = self.next()
  match t {
    TDot => NIdentity
    TField(name) => NField(NIdentity, name)
    TNum(v) => NLiteral(v)
    TStr(s) => NLiteral(@value.VStr(s))
    TVar(v) => NVar(v)
    TLParen => {
      let inner = self.parse_pipe()
      let _ = self.expect(msg="needs ')'", pred=t2 => t2 is TRParen)
      inner
    }
    TLBrack =>
      if self.peek() is TRBrack {
        let _ = self.next()
        NArray(None)
      } else {
        let inner = self.parse_pipe()
        let _ = self.expect(msg="array needs ']'", pred=t2 => t2 is TRBrack)
        NArray(Some(inner))
      }
    TLBrace => self.parse_object()
    TIdent(name) =>
      match name {
        "true" => NLiteral(@value.VBool(true))
        "false" => NLiteral(@value.VBool(false))
        "null" => NLiteral(@value.VNull)
        "if" => self.parse_if_body()
        "reduce" => {
          let src = self.parse_postfix()
          let _ = self.expect(msg="reduce needs 'as'", pred=t2 => {
            is_kw(t2, "as")
          })
          match self.next() {
            TVar(v) => {
              let _ = self.expect(msg="reduce needs '('", pred=t2 => {
                t2 is TLParen
              })
              let init = self.parse_pipe()
              let _ = self.expect(msg="reduce needs ';'", pred=t2 => t2 is TSemi)
              let update = self.parse_pipe()
              let _ = self.expect(msg="reduce needs ')'", pred=t2 => {
                t2 is TRParen
              })
              NReduce(src, v, init, update)
            }
            _ => raise self.fail(msg="reduce needs $var")
          }
        }
        "foreach" => {
          let src = self.parse_postfix()
          let _ = self.expect(msg="foreach needs 'as'", pred=t2 => {
            is_kw(t2, "as")
          })
          match self.next() {
            TVar(v) => {
              let _ = self.expect(msg="foreach needs '('", pred=t2 => {
                t2 is TLParen
              })
              let init = self.parse_pipe()
              let _ = self.expect(msg="foreach needs ';'", pred=t2 => {
                t2 is TSemi
              })
              let update = self.parse_pipe()
              let extract : Node? = if self.peek() is TSemi {
                let _ = self.next()
                Some(self.parse_pipe())
              } else {
                None
              }
              let _ = self.expect(msg="foreach needs ')'", pred=t2 => {
                t2 is TRParen
              })
              NForeach(src, v, init, update, extract)
            }
            _ => raise self.fail(msg="foreach needs $var")
          }
        }
        "try" => raise self.fail(msg="try/catch degraded (closed grammar)")
        "label" => raise self.fail(msg="label/break degraded (closed grammar)")
        _ =>
          if self.peek() is TLParen {
            let _ = self.next()
            let args : Array[Node] = []
            if !(self.peek() is TRParen) {
              args.push(self.parse_pipe())
              while self.peek() is TSemi {
                let _ = self.next()
                args.push(self.parse_pipe())
              }
            }
            let _ = self.expect(msg="call needs ')'", pred=t2 => t2 is TRParen)
            NCall(name, args)
          } else {
            NCall(name, [])
          }
      }
    _ => raise self.fail(msg="unexpected token")
  }
}

///|
fn Parser::parse_if_body(self : Parser) -> Node raise {
  let branches : Array[(Node, Node)] = []
  let cond = self.parse_pipe()
  let _ = self.expect(msg="if needs 'then'", pred=t => is_kw(t, "then"))
  let then = self.parse_pipe()
  branches.push((cond, then))
  while is_kw(self.peek(), "elif") {
    let _ = self.next()
    let c = self.parse_pipe()
    let _ = self.expect(msg="elif needs 'then'", pred=t => is_kw(t, "then"))
    let b = self.parse_pipe()
    branches.push((c, b))
  }
  let els : Node? = if is_kw(self.peek(), "else") {
    let _ = self.next()
    Some(self.parse_pipe())
  } else {
    None
  }
  let _ = self.expect(msg="if needs 'end'", pred=t => is_kw(t, "end"))
  NIf(branches, els)
}

///|
/// 对象构造：{k:v} / {"k":v} / {$x} / {(e):v} / {(e)}，逗号分隔
fn Parser::parse_object(self : Parser) -> Node raise {
  let entries : Array[ObjEntry] = []
  if self.peek() is TRBrace {
    let _ = self.next()
    return NObject(entries)
  }
  while true {
    let t = self.next()
    match t {
      TIdent(k) =>
        if self.peek() is TColon {
          let _ = self.next()
          entries.push(OKey(k, self.parse_objval()))
        } else {
          raise self.fail(msg="object key needs ':'")
        }
      TStr(k) =>
        if self.peek() is TColon {
          let _ = self.next()
          entries.push(OKey(k, self.parse_objval()))
        } else {
          raise self.fail(msg="object key needs ':'")
        }
      TVar(v) => entries.push(OVar(v))
      TLParen => {
        let e = self.parse_pipe()
        let _ = self.expect(msg="computed key needs ')'", pred=t2 => {
          t2 is TRParen
        })
        if self.peek() is TColon {
          let _ = self.next()
          entries.push(OExprKey(e, Some(self.parse_objval())))
        } else {
          entries.push(OExprKey(e, None))
        }
      }
      _ => raise self.fail(msg="bad object entry")
    }
    if self.peek() is TComma {
      let _ = self.next()
    } else {
      break
    }
  }
  let _ = self.expect(msg="object needs '}'", pred=t => t is TRBrace)
  NObject(entries)
}

///|
/// 对象值：比 comma 层高（jq: ObjVal 使用与 Exp 同级但禁逗号——此处取 alt 层）
fn Parser::parse_objval(self : Parser) -> Node raise {
  self.parse_alt()
}
