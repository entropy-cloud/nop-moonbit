///|
/// Pure extraction entry point (INV-D6: zero I/O here; the CLI shell owns all
/// file reads/writes). paths_text carries (path, source text) pairs.

///|
pub(all) struct ExtractReport {
  diagnostics : Array[Diagnostic]
  decls : Array[(String, @doc_ast.DocumentedDecl)]
  features : Array[FeatureEntry]
  reflects : Array[ReflectEntry]
  strict_failed : Bool
}

///|
/// Fixed narrative tag set (INV-D3: no extension point beyond this set).

///|
fn is_fixed_tag(name : String) -> Bool {
  name == "param" ||
  name == "returns" ||
  name == "throws" ||
  name == "deprecated"
}

///|
/// fn member name for @param alignment (A-5); "" for non-fn declarations.
fn fn_param_names(d : @doc_ast.Decl) -> Array[String] {
  let out : Array[String] = []
  match d {
    FnDecl(f) =>
      for p in f.params {
        out.push(p.name)
      }
    _ => ()
  }
  out
}

///|
/// Decl display name for reports.

///|
pub fn decl_display_name(d : @doc_ast.Decl) -> String {
  match d {
    @doc_ast.StructDecl(s) => s.name
    @doc_ast.EnumDecl(s) => s.name
    @doc_ast.ErrorDecl(s) => s.name
    @doc_ast.FnDecl(s) => s.name
    @doc_ast.TraitDecl(s) => s.name
    @doc_ast.ImplDecl(s) => s.trait_name
    @doc_ast.TypeDecl(s) => s.name
    @doc_ast.ValueDecl(s) => s.name
  }
}

///|
/// DeclAst is_pub channel (prototype validation channel replacing the WI37
/// .mbti channel; recorded decision — see plan Goals and WI41 follow-up).

///|
fn decl_is_pub(d : @doc_ast.Decl) -> Bool {
  match d {
    @doc_ast.StructDecl(s) => s.is_pub
    @doc_ast.EnumDecl(s) => s.is_pub
    @doc_ast.ErrorDecl(s) => s.is_pub
    @doc_ast.FnDecl(s) => s.is_pub
    @doc_ast.TraitDecl(s) => s.is_pub
    @doc_ast.ImplDecl(s) => s.is_pub
    @doc_ast.TypeDecl(s) => s.is_pub
    @doc_ast.ValueDecl(s) => s.is_pub
  }
}

///|
fn mm_str(m : Map[String, MetadataValue], key : String) -> String {
  match m.get(key) {
    Some(MStr(s)) => s
    _ => ""
  }
}

///|
/// Extract metadata from (path, text) pairs. Collection never aborts (INV-D5);
/// `strict` promotes every collected diagnostic to fatal.

///|
pub fn extract(
  paths_text : Array[(String, String)],
  registry : AttrRegistry,
  strict : Bool,
) -> ExtractReport {
  let diagnostics : Array[Diagnostic] = []
  let decls : Array[(String, @doc_ast.DocumentedDecl)] = []
  let features : Array[FeatureEntry] = []
  let reflects : Array[ReflectEntry] = []
  for entry in paths_text {
    let (path, text) = entry
    let r = @doc_ast.parse(text)
    // lexer diagnostics (mapped onto the unified face; ELex added by prototype)
    for ld in r.lex_diags {
      let e : DocMetaError = match ld {
        @doc_lexer.UnclosedString(sp) =>
          ELex(span=sp, reason="unclosed string literal")
        @doc_lexer.UnclosedChar(sp) =>
          ELex(span=sp, reason="unclosed char literal")
        @doc_lexer.UnclosedBlockComment(sp) =>
          ELex(span=sp, reason="unclosed block comment")
      }
      diagnostics.push(err_to_diagnostic(e, strict, path))
    }
    // attachment/parser diagnostics (doc_ast pub values forwarded here)
    for ad in r.diags {
      let e : DocMetaError = match ad {
        @doc_ast.EOrphanDoc(sp) => EOrphanDoc(span=sp)
        @doc_ast.ESkipRegion(sp, reason) => ESkipRegion(span=sp, reason~)
      }
      diagnostics.push(err_to_diagnostic(e, strict, path))
    }
    for dd in r.decls {
      decls.push((path, dd))
      let dname = decl_display_name(dd.decl)
      // narrative tags
      for tag in dd.doc.tags {
        if !is_fixed_tag(tag.name) {
          diagnostics.push(
            err_to_diagnostic(
              EUnknownTag(name=tag.name, span=tag.span),
              strict,
              path,
            ),
          )
          continue
        }
        if tag.name == "param" {
          // @param <name> ... must align with the declaration signature
          let body = tag.body.trim()
          let mut pname = ""
          for ch in body {
            if (ch >= 'a' && ch <= 'z') ||
              (ch >= 'A' && ch <= 'Z') ||
              (ch >= '0' && ch <= '9') ||
              ch == '_' {
              pname = pname + ch.to_string()
            } else {
              break
            }
          }
          let params = fn_param_names(dd.decl)
          let mut found = false
          for p in params {
            if p == pname {
              found = true
            }
          }
          if !found {
            diagnostics.push(
              err_to_diagnostic(
                ESignatureMismatch(
                  tag="param",
                  detail="@param `\{pname}` is not a parameter of `\{dname}`",
                ),
                strict,
                path,
              ),
            )
          }
        }
      }
      // #custom.* attributes
      for attr in dd.attrs {
        match registry.get(attr.name) {
          Some(codec) => {
            let v : Result[MetadataValue, DocMetaError] = Ok(
              AttrCodec::parse(codec, attr.args, attr.span),
            ) catch {
              e => Err(e)
            }
            match v {
              Ok(MMap(m)) =>
                if attr.name == "feature" {
                  features.push({
                    path,
                    decl: dname,
                    id: mm_str(m, "id"),
                    owner: mm_str(m, "owner"),
                    since: mm_str(m, "since"),
                    notes: mm_str(m, "notes"),
                  })
                } else if attr.name == "reflect" {
                  // pub-only validation (INV-R4 prototype channel)
                  if !decl_is_pub(dd.decl) {
                    // schema-validation diagnostic (A-5 / INV-R4 prototype
                    // channel): lenient warns, strict is fatal
                    diagnostics.push({
                      path,
                      kind: "EBadAttr",
                      message: "attribute #custom.reflect rejected: reflect target `\{dname}` is not public (pub-only)",
                      span: attr.span,
                      fatal: strict,
                    })
                    continue
                  }
                  let mut access : String? = None
                  match m.get("access") {
                    Some(MStr(ac)) => access = Some(ac)
                    _ => ()
                  }
                  reflects.push({
                    key: dname,
                    granularity: mm_str(m, "granularity"),
                    access,
                    span: attr.span,
                    // WI41: the materialized artifact as a whole occupies the
                    // first delta slot (comment-metadata §4.2); within one
                    // extraction only the first accepted entry claims it, so
                    // multi-type registration materializes as one artifact.
                    first_delta: reflects.length() == 0,
                  })
                }
              Ok(_) => ()
              Err(e) => diagnostics.push(err_to_diagnostic(e, strict, path))
            }
          }
          None =>
            // unregistered attribute: generic grammar parse still yields a
            // MetadataValue (R-3); lenient warns, strict is fatal (INV-D3)
            diagnostics.push(
              err_to_diagnostic(
                EUnknownAttr(name=attr.name, span=attr.span),
                strict,
                path,
              ),
            )
        }
      }
    }
  }
  let mut strict_failed = false
  for d in diagnostics {
    if d.fatal {
      strict_failed = true
    }
  }
  { diagnostics, decls, features, reflects, strict_failed, }
}

///|
/// Stable-sorted feature report lines (A-6: deterministic order).

///|
pub fn feature_report(report : ExtractReport) -> Array[String] {
  let lines : Array[(String, String)] = []
  for f in report.features {
    let sort_key = "\{f.path}\u{1}\{f.decl}\u{1}\{f.id}"
    let line = "\{f.path}:\{f.decl}: feature id=\{f.id} owner=\{f.owner} since=\{f.since} notes=\{f.notes}"
    lines.push((sort_key, line))
  }
  let arr = Array::from_iter(lines.iter())
  // stable sort by sort_key (path, decl, id)
  arr.sort_by(fn(k1, k2) { if k1.0 < k2.0 { 1 } else { 0 } })
  let out : Array[String] = []
  for p in arr {
    out.push(p.1)
  }
  out
}
