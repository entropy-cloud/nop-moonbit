///|
/// doc_ast: declaration-face AST model per owner spec §3 (INV-D2).
/// Struct payload names carry an `Info` suffix to keep type/constructor
/// namespaces unambiguous (syntax-level adaptation, spec payload fields
/// preserved verbatim).
///|
pub(all) struct FieldDecl {
  name : String
  ty : String
  span : @doc_lexer.Span
}

///|
pub(all) struct VariantDecl {
  name : String
  span : @doc_lexer.Span
}

///|
pub(all) struct ParamDecl {
  name : String
  ty : String
  span : @doc_lexer.Span
}

///|
pub(all) struct StructInfo {
  name : String
  is_pub : Bool
  fields : Array[FieldDecl]
}

///|
pub(all) struct EnumInfo {
  name : String
  is_pub : Bool
  variants : Array[VariantDecl]
}

///|
/// error and suberror declarations share this payload
pub(all) struct ErrorInfo {
  name : String
  is_pub : Bool
  variants : Array[VariantDecl]
}

///|
pub(all) struct FnInfo {
  name : String
  is_pub : Bool
  params : Array[ParamDecl]
  ret : Option[String]
  raises : Option[String]
  span : @doc_lexer.Span
}

///|
pub(all) struct TraitInfo {
  name : String
  is_pub : Bool
  methods : Array[FnInfo]
}

///|
pub(all) struct ImplInfo {
  trait_name : String
  target : String
  is_pub : Bool
  span : @doc_lexer.Span
}

///|
/// kind ∈ "alias" | "newtype" | "abstract"
pub(all) struct TypeInfo {
  name : String
  kind : String
  is_pub : Bool
  span : @doc_lexer.Span
}

///|
/// kind ∈ "let" | "const"
pub(all) struct ValueInfo {
  name : String
  kind : String
  is_pub : Bool
  span : @doc_lexer.Span
}

///|
pub(all) enum Decl {
  StructDecl(StructInfo)
  EnumDecl(EnumInfo)
  ErrorDecl(ErrorInfo)
  FnDecl(FnInfo)
  TraitDecl(TraitInfo)
  ImplDecl(ImplInfo)
  TypeDecl(TypeInfo)
  ValueDecl(ValueInfo)
}

///|
/// Attribute argument value: local value model, mapped to MetadataValue by
/// doc_meta (spec §3: "经 doc_meta 统一").
///|
pub(all) enum AttrVal {
  AStr(String)
  AList(Array[AttrVal])
  AMap(Array[(String, AttrVal)])
}

///|
pub(all) struct AttrArg {
  key : String
  val : AttrVal
}

///|
pub(all) struct RawAttr {
  name : String
  args : Array[AttrArg]
  span : @doc_lexer.Span
}

///|
pub(all) struct RawTag {
  name : String
  body : String
  span : @doc_lexer.Span
}

///|
pub(all) struct DocComment {
  summary : String
  tags : Array[RawTag]
}

///|
pub(all) struct DocumentedDecl {
  decl : Decl
  doc : DocComment
  attrs : Array[RawAttr]
  span : @doc_lexer.Span
}

///|
/// doc_ast-level diagnostics. Chosen mapping channel (plan Phase 2 item 4):
/// doc_ast exposes its own pub diagnostic values; doc_meta converts them into
/// its unified Diagnostic face (forwarding function in doc_meta).
///|
pub(all) enum AstDiag {
  EOrphanDoc(@doc_lexer.Span)
  ESkipRegion(@doc_lexer.Span, String)
}

///|
pub(all) struct ParseResult {
  decls : Array[DocumentedDecl]
  diags : Array[AstDiag]
  lex_diags : Array[@doc_lexer.LexDiag]
}

///|
pub fn empty_doc() -> DocComment {
  { summary: "", tags: [] }
}
