///|
/// doc_meta: unified value model + codec registry + diagnostics.

///|
/// Unified attribute value model (spec §4.2). doc_ast's local AttrVal is
/// mapped here via to_metadata.

///|
pub(all) enum MetadataValue {
  MStr(String)
  MList(Array[MetadataValue])
  MMap(Map[String, MetadataValue])
}

///|
/// Show the value tree (deterministic key order via Map iteration).

///|
pub fn MetadataValue::show(self : MetadataValue) -> String {
  match self {
    MStr(s) => "str:\{s}"
    MList(items) => {
      let sb = StringBuilder()
      sb.write_string("[")
      let mut first = true
      for it in items {
        if !first {
          sb.write_string(",")
        }
        sb.write_string(it.show())
        first = false
      }
      sb.write_string("]")
      sb.to_string()
    }
    MMap(m) => {
      let sb = StringBuilder()
      sb.write_string("{")
      let mut first = true
      for k, v in m {
        if !first {
          sb.write_string(",")
        }
        sb.write_string("\{k}=\{v.show()}")
        first = false
      }
      sb.write_string("}")
      sb.to_string()
    }
  }
}

///|
/// Map doc_ast's local attribute value model onto MetadataValue.

///|
pub fn to_metadata(v : @doc_ast.AttrVal) -> MetadataValue {
  match v {
    AStr(s) => MStr(s)
    AList(items) => {
      let out : Array[MetadataValue] = []
      for it in items {
        out.push(to_metadata(it))
      }
      MList(out)
    }
    AMap(pairs) => {
      let m : Map[String, MetadataValue] = Map([])
      for p in pairs {
        m[p.0] = to_metadata(p.1)
      }
      MMap(m)
    }
  }
}

///|
/// Unified extraction error (spec §4.3). Raised by codecs; collected as
/// structured diagnostics by extract (INV-D5, collection never aborts).
/// NOTE: the owner spec fixes six variants; `ELex` is added by this prototype
/// to surface lexer diagnostics (unclosed string/comment) on the same face —
/// recorded as a syntax-level adaptation in the plan execution receipt.

///|
pub(all) suberror DocMetaError {
  EUnknownTag(name~ : String, span~ : @doc_lexer.Span)
  EUnknownAttr(name~ : String, span~ : @doc_lexer.Span)
  EBadAttr(name~ : String, span~ : @doc_lexer.Span, reason~ : String)
  EOrphanDoc(span~ : @doc_lexer.Span)
  ESignatureMismatch(tag~ : String, detail~ : String)
  ESkipRegion(span~ : @doc_lexer.Span, reason~ : String)
  ELex(span~ : @doc_lexer.Span, reason~ : String)
}

///|
/// Collected structured diagnostic. In lenient mode every diagnostic is a
/// warning; `strict : Bool` promotes all of them to fatal (INV-D5).

///|
pub(all) struct Diagnostic {
  path : String
  kind : String
  message : String
  span : @doc_lexer.Span
  fatal : Bool
}

///|
fn err_to_diagnostic(
  e : DocMetaError,
  strict : Bool,
  path : String,
) -> Diagnostic {
  match e {
    EUnknownTag(name~, span~) =>
      {
        path,
        kind: "EUnknownTag",
        message: "unknown doc tag @\{name} (fixed set: @param/@returns/@throws/@deprecated)",
        span,
        fatal: strict,
      }
    EUnknownAttr(name~, span~) =>
      {
        path,
        kind: "EUnknownAttr",
        message: "unregistered #custom.\{name} attribute (lenient: warn, strict: fatal)",
        span,
        fatal: strict,
      }
    EBadAttr(name~, span~, reason~) =>
      {
        path,
        kind: "EBadAttr",
        message: "attribute #custom.\{name} rejected: \{reason}",
        span,
        fatal: true,
      }
    EOrphanDoc(span~) =>
      {
        path,
        kind: "EOrphanDoc",
        message: "doc comment does not attach to any declaration",
        span,
        fatal: strict,
      }
    ESignatureMismatch(tag~, detail~) =>
      {
        path,
        kind: "ESignatureMismatch",
        message: "@\{tag} mismatch: \{detail}",
        span: { start_line: 0, start_col: 0, end_line: 0, end_col: 0, },
        fatal: strict,
      }
    ESkipRegion(span~, reason~) =>
      {
        path,
        kind: "ESkipRegion",
        message: "declaration region skipped: \{reason}",
        span,
        fatal: strict,
      }
    ELex(span~, reason~) =>
      {
        path,
        kind: "ELex",
        message: "lexical error: \{reason}",
        span,
        fatal: strict,
      }
  }
}

///|
/// Render one diagnostic as `line:col: kind: message` (file prefix added by
/// the CLI shell).

///|
pub fn Diagnostic::render(self : Diagnostic) -> String {
  "\{self.span.start_line}:\{self.span.start_col}: \{self.kind}: \{self.message}"
}

///|
/// Human-readable single-line form of an error (used by the CLI shell).

///|
pub fn DocMetaError::message(self : DocMetaError) -> String {
  match self {
    EUnknownTag(name~, span~) =>
      "EUnknownTag@\{span.start_line}:\{span.start_col}: unknown doc tag @\{name}"
    EUnknownAttr(name~, span~) =>
      "EUnknownAttr@\{span.start_line}:\{span.start_col}: unregistered #custom.\{name}"
    EBadAttr(name~, span~, reason~) =>
      "EBadAttr@\{span.start_line}:\{span.start_col}: #custom.\{name}: \{reason}"
    EOrphanDoc(span~) =>
      "EOrphanDoc@\{span.start_line}:\{span.start_col}: doc not attached to any declaration"
    ESignatureMismatch(tag~, detail~) =>
      "ESignatureMismatch: @\{tag}: \{detail}"
    ESkipRegion(span~, reason~) =>
      "ESkipRegion@\{span.start_line}:\{span.start_col}: \{reason}"
    ELex(span~, reason~) =>
      "ELex@\{span.start_line}:\{span.start_col}: \{reason}"
  }
}
