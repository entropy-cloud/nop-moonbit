///|
/// Lexer vectors (>=6): /// vs //// vs //, nested block comments, string
/// traps, char literal, interpolation, unclosed-string recovery.
///|
test "doc vs plain line comments" {
  let r = @doc_lexer.lex("/// doc\n//// four\n// plain\nlet x = 1")
  let mut docs = 0
  let mut plain = 0
  for t in r.tokens {
    match t {
      LineComment(slashes, _, _) => {
        if slashes == 3 {
          docs += 1
        } else {
          plain += 1
        }
      }
      _ => ()
    }
  }
  assert_eq(docs, 1)
  assert_eq(plain, 2)
  let mut text = ""
  for t in r.tokens {
    match t {
      LineComment(3, s, _) => text = s
      _ => ()
    }
  }
  assert_eq(text, " doc")
}

///|
test "line comment spans are 1-based" {
  let r = @doc_lexer.lex("let a = 1\n/// second line")
  let mut found = false
  for t in r.tokens {
    match t {
      LineComment(_, _, sp) => {
        assert_eq(sp.start_line, 2)
        assert_eq(sp.start_col, 1)
        found = true
      }
      _ => ()
    }
  }
  if !found {
    fail("expect line comment token")
  }
}

///|
test "nested block comments" {
  let r = @doc_lexer.lex("/* outer /* inner */ still outer */ fn f() {}")
  let mut blocks = 0
  let mut content = ""
  for t in r.tokens {
    match t {
      BlockComment(s, _) => {
        blocks += 1
        content = s
      }
      _ => ()
    }
  }
  assert_eq(blocks, 1)
  assert_true(content.contains("still outer"))
  assert_eq(r.diags.length(), 0)
}

///|
test "string literal swashes fake comment and parens" {
  let r = @doc_lexer.lex("let s = \"not // comment /* and ( fake )\"")
  let mut strs = 0
  let mut comments = 0
  for t in r.tokens {
    match t {
      StringLit(_, _) => strs += 1
      BlockComment(_, _) => comments += 1
      _ => ()
    }
  }
  assert_eq(strs, 1)
  assert_eq(comments, 0)
}

///|
test "char literal slash" {
  let r = @doc_lexer.lex("let c = '/'")
  let mut found = false
  for t in r.tokens {
    match t {
      CharLit("/", _) => found = true
      _ => ()
    }
  }
  assert_true(found)
}

///|
test "interpolated string keeps nested braces and quotes" {
  let r = @doc_lexer.lex("let s = \"a \\{inner(\\\"q\\\")} b\"")
  let mut content = ""
  for t in r.tokens {
    match t {
      StringLit(s, _) => content = s
      _ => ()
    }
  }
  assert_true(content.contains("\\{inner(\\\"q\\\")}"))
  assert_eq(r.diags.length(), 0)
}

///|
test "unclosed string recovers with diagnostic" {
  let r = @doc_lexer.lex("let s = \"oops\nlet t = 2")
  assert_eq(r.diags.length(), 1)
  match r.diags[0] {
    UnclosedString(_) => ()
    _ => fail("expect unclosed string diag")
  }
  // lexing continues: later tokens still produced
  let mut idents = 0
  for t in r.tokens {
    match t {
      Ident(_, _) => idents += 1
      _ => ()
    }
  }
  assert_eq(idents, 4)
}

///|
test "unclosed block comment recovers with diagnostic" {
  let r = @doc_lexer.lex("/* never closed")
  assert_eq(r.diags.length(), 1)
  match r.diags[0] {
    UnclosedBlockComment(_) => ()
    _ => fail("expect unclosed block comment diag")
  }
}

///|
test "hash and eof tokens" {
  let r = @doc_lexer.lex("#derive(Debug)")
  match r.tokens[0] {
    Hash(_) => ()
    _ => fail("expect hash token")
  }
  match r.tokens[r.tokens.length() - 1] {
    Eof(_) => ()
    _ => fail("expect eof token")
  }
}
