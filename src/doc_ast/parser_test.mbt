///|
/// A-1 attachment boundary vectors (>=6) + A-2 all 8 Decl kinds.

///|
fn first_decl(r : @doc_ast.ParseResult) -> @doc_ast.DocumentedDecl {
  r.decls[0]
}

///|
fn decl_name(d : @doc_ast.Decl) -> String {
  match d {
    StructDecl(s) => s.name
    EnumDecl(s) => s.name
    ErrorDecl(s) => s.name
    FnDecl(s) => s.name
    TraitDecl(s) => s.name
    ImplDecl(s) => s.trait_name
    TypeDecl(s) => s.name
    ValueDecl(s) => s.name
  }
}

///|
fn decl_pub(d : @doc_ast.Decl) -> Bool {
  match d {
    StructDecl(s) => s.is_pub
    EnumDecl(s) => s.is_pub
    ErrorDecl(s) => s.is_pub
    FnDecl(s) => s.is_pub
    TraitDecl(s) => s.is_pub
    ImplDecl(s) => s.is_pub
    TypeDecl(s) => s.is_pub
    ValueDecl(s) => s.is_pub
  }
}

///|
test "A-1 blank line continues summary, attachment unchanged" {
  let r = @doc_ast.parse(
    "/// first\n///\n/// second\npub struct S {\n  a : Int\n}",
  )
  assert_eq(r.decls.length(), 1)
  assert_eq(r.diags.length(), 0)
  let d = first_decl(r)
  assert_true(d.doc.summary.contains("first"))
  assert_true(d.doc.summary.contains("second"))
}

///|
test "A-1 blank line then non-comment token detaches (orphan)" {
  let r = @doc_ast.parse("/// floating doc\n\norphan_ref + 1\nfn real() {}")
  assert_eq(r.decls.length(), 1)
  // orphan doc diagnostic, and the doc is NOT attached to `real`
  let mut orphan = false
  for dg in r.diags {
    match dg {
      EOrphanDoc(_) => orphan = true
      _ => ()
    }
  }
  assert_true(orphan)
  for d in r.decls {
    assert_eq(d.doc.tags.length(), 0)
    assert_eq(d.doc.summary, "")
  }
}

///|
test "A-1 //// four slashes is a plain comment, not doc" {
  let r = @doc_ast.parse("//// not doc\npub struct S {\n  a : Int\n}")
  assert_eq(r.decls.length(), 1)
  assert_eq(r.diags.length(), 0)
  assert_eq(first_decl(r).doc.summary, "")
}

///|
test "A-1 ///| separator line is attachment-neutral" {
  let r = @doc_ast.parse("/// real doc\n///|\npub struct S {\n  a : Int\n}")
  assert_eq(r.decls.length(), 1)
  assert_eq(r.diags.length(), 0)
  let s : String = first_decl(r).doc.summary
  assert_eq(s, "real doc")
}

///|
test "A-1 builtin # attribute lines are neutral and cross through" {
  let r = @doc_ast.parse(
    "/// doc text\n#derive(Debug)\n#inline(always)\npub struct S {\n  a : Int\n}",
  )
  assert_eq(r.decls.length(), 1)
  assert_eq(r.diags.length(), 0)
  assert_eq(first_decl(r).doc.summary, "doc text")
  assert_eq(first_decl(r).attrs.length(), 0)
}

///|
test "A-1 #custom.* attaches to nearest declaration" {
  let r = @doc_ast.parse(
    "/// doc\n#custom.feature(id=\"x1\")\npub fn f(a : Int) -> Int {\n  a\n}\nfn g() {}",
  )
  assert_eq(r.decls.length(), 2)
  assert_eq(r.diags.length(), 0)
  let d = first_decl(r)
  assert_eq(decl_name(d.decl), "f")
  assert_eq(d.attrs.length(), 1)
  assert_eq(d.attrs[0].name, "feature")
  // g carries nothing
  for x in r.decls {
    match x.decl {
      FnDecl(f) => if f.name == "g" { assert_eq(x.attrs.length(), 0) }
      _ => ()
    }
  }
}

///|
test "A-1 fake comment inside string does not create doc" {
  let r = @doc_ast.parse("let s = \"/// not a doc\"\nfn f() {}")
  assert_eq(r.decls.length(), 2)
  assert_eq(r.diags.length(), 0)
}

///|
test "A-2 struct with fields, pub flag and span" {
  let r = @doc_ast.parse(
    "/// s doc\npub struct Point {\n  x : Int\n  y : Int\n}",
  )
  assert_eq(r.decls.length(), 1)
  let d = first_decl(r)
  assert_true(decl_pub(d.decl))
  match d.decl {
    StructDecl(s) => {
      assert_eq(s.name, "Point")
      assert_eq(s.fields.length(), 2)
      assert_eq(s.fields[0].name, "x")
      assert_eq(s.fields[0].ty, "Int")
      assert_eq(s.fields[1].name, "y")
    }
    _ => fail("expect struct")
  }
  assert_eq(d.span.start_line, 2)
  assert_eq(d.span.end_line, 5)
}

///|
test "A-2 enum with variants" {
  let r = @doc_ast.parse(
    "pub enum Color {\n  Red\n  Green(Int)\n  Blue(String, Bool)\n}",
  )
  assert_eq(r.decls.length(), 1)
  match first_decl(r).decl {
    EnumDecl(e) => {
      assert_eq(e.name, "Color")
      assert_eq(e.variants.length(), 3)
      assert_eq(e.variants[1].name, "Green")
      assert_eq(e.variants[2].name, "Blue")
    }
    _ => fail("expect enum")
  }
}

///|
test "A-2 error and suberror declarations" {
  let r = @doc_ast.parse(
    "pub error BigErr {\n  EOne\n  ETwo(String)\n}\nsuberror SmallErr {\n  ESmall\n}",
  )
  assert_eq(r.decls.length(), 2)
  match r.decls[0].decl {
    ErrorDecl(e) => {
      assert_eq(e.name, "BigErr")
      assert_eq(e.variants.length(), 2)
    }
    _ => fail("expect error")
  }
  match r.decls[1].decl {
    ErrorDecl(e) => {
      assert_eq(e.name, "SmallErr")
      assert_eq(e.variants.length(), 1)
    }
    _ => fail("expect suberror as ErrorDecl")
  }
}

///|
test "A-2 fn signature with params ret raises verbatim and body skip" {
  let src = "pub fn eval(metric : String, row : Row) -> Bool raise EvalError {\n  let tricky = \"// fake comment ( fake)\"\n  metric != \"\"\n}"
  let r = @doc_ast.parse(src)
  assert_eq(r.decls.length(), 1)
  match first_decl(r).decl {
    FnDecl(f) => {
      assert_eq(f.name, "eval")
      assert_true(f.is_pub)
      assert_eq(f.params.length(), 2)
      assert_eq(f.params[0].name, "metric")
      assert_eq(f.params[0].ty, "String")
      assert_eq(f.params[1].name, "row")
      assert_eq(f.params[1].ty, "Row")
      match f.ret {
        Some(t) => assert_eq(t, "Bool")
        None => fail("expect ret")
      }
      match f.raises {
        Some(t) => assert_eq(t, "EvalError")
        None => fail("expect raises")
      }
    }
    _ => fail("expect fn")
  }
}

///|
test "A-2 trait with methods" {
  let r = @doc_ast.parse(
    "pub trait Greeter {\n  greet(Self, name : String) -> String\n  fn bye(self : Self) -> String\n}",
  )
  assert_eq(r.decls.length(), 1)
  match first_decl(r).decl {
    TraitDecl(t) => {
      assert_eq(t.name, "Greeter")
      assert_eq(t.methods.length(), 2)
      assert_eq(t.methods[0].name, "greet")
      assert_eq(t.methods[0].params.length(), 2)
      assert_eq(t.methods[1].name, "bye")
    }
    _ => fail("expect trait")
  }
}

///|
test "A-2 impl declaration" {
  let r = @doc_ast.parse(
    "impl Greeter for MyType with fn greet(self, name) {\n  name\n}",
  )
  assert_eq(r.decls.length(), 1)
  match first_decl(r).decl {
    ImplDecl(im) => {
      assert_eq(im.trait_name, "Greeter")
      assert_eq(im.target, "MyType")
    }
    _ => fail("expect impl")
  }
}

///|
test "A-2 type alias newtype abstract" {
  let r = @doc_ast.parse(
    "type Alias1 = Int\npub type Wrapped(Int)\npriv type AbstractMarker",
  )
  assert_eq(r.decls.length(), 3)
  match r.decls[0].decl {
    TypeDecl(t) => {
      assert_eq(t.kind, "alias")
      assert_eq(t.name, "Alias1")
      assert_eq(t.is_pub, false)
    }
    _ => fail("expect alias")
  }
  match r.decls[1].decl {
    TypeDecl(t) => {
      assert_eq(t.kind, "newtype")
      assert_true(t.is_pub)
    }
    _ => fail("expect newtype")
  }
  match r.decls[2].decl {
    TypeDecl(t) => {
      assert_eq(t.kind, "abstract")
      assert_eq(t.is_pub, false)
    }
    _ => fail("expect abstract")
  }
}

///|
test "A-2 top-level let and const with pub" {
  let r = @doc_ast.parse("let counter = 1\npub const MAX : Int = 10\n")
  assert_eq(r.decls.length(), 2)
  match r.decls[0].decl {
    ValueDecl(v) => {
      assert_eq(v.kind, "let")
      assert_eq(v.name, "counter")
      assert_eq(v.is_pub, false)
    }
    _ => fail("expect let")
  }
  match r.decls[1].decl {
    ValueDecl(v) => {
      assert_eq(v.kind, "const")
      assert_eq(v.name, "MAX")
      assert_true(v.is_pub)
    }
    _ => fail("expect const")
  }
}

///|
test "A-2 nested block comment and test block do not interfere" {
  let src = "/* outer /* inner */ still */\nfn f() {\n  /* nested /* deeper */ */\n  let s = \"( not a group)\"\n}\ntest \"story\" {\n  fn fake() {}\n  assert_true(true)\n}\nfn g() {}"
  let r = @doc_ast.parse(src)
  let names : Array[String] = []
  for d in r.decls {
    names.push(decl_name(d.decl))
  }
  assert_eq(names.length(), 2)
  assert_eq(names[0], "f")
  assert_eq(names[1], "g")
}

///|
test "doc tags split per 4.1 grammar" {
  let r = @doc_ast.parse(
    "/// Computes the threshold.\n///\n/// @param metric the metric name\n/// more body line\n/// @returns true on hit\n///\n/// back to summary\npub fn f() -> Bool { true }",
  )
  assert_eq(r.decls.length(), 1)
  let d = first_decl(r)
  assert_eq(d.doc.tags.length(), 2)
  assert_eq(d.doc.tags[0].name, "param")
  assert_true(d.doc.tags[0].body.has_prefix("metric the metric name"))
  assert_true(d.doc.tags[0].body.contains("more body line"))
  assert_eq(d.doc.tags[1].name, "returns")
  // text after blank line returned to summary
  assert_true(d.doc.summary.contains("back to summary"))
}

///|
test "orphan doc at EOF without declaration" {
  let r = @doc_ast.parse("let a = 1\n/// trailing doc")
  assert_true(r.diags.length() >= 1)
  let mut orphan = false
  for dg in r.diags {
    match dg {
      EOrphanDoc(_) => orphan = true
      _ => ()
    }
  }
  assert_true(orphan)
}
