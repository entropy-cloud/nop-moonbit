// WI41: docmeta delta format adapter (comment-metadata-extraction.md §4.2).
// doc-extract materializes a flat `module:` + `delta:` entry list
// (`key`/`granularity`/`access`, no member names). This adapter translates it
// into a Document with `types:` entries (`key` -> `types.<key>.reflect`), so
// the docmeta artifact enters the same INV-R5 merge and the same `.mbti`
// pub-only validation channel as handwritten specs. `access: read` is expanded
// onto every pub prop of the referenced type — docmeta artifacts never declare
// member names; the member surface comes from `.mbti` (INV-R4).

///|
/// Adapt one docmeta delta artifact. The adapted document omits `after:` and
/// carries the `docmeta` marker: it claims the first delta slot, whose
/// uniqueness is enforced by `order_documents`.
pub fn adapt_docmeta(
  file : String,
  content : String,
  mbti : Mbti,
) -> Document raise SpecError {
  let docs = @yaml.Yaml::load_from_string(content) catch {
    e =>
      raise Bad({
        path: file,
        message: "yaml parse error: \{@debug.Debug::to_repr(e).to_string()}",
      })
  }
  if docs.length() != 1 {
    raise Bad({
      path: file,
      message: "expected exactly one yaml document, got \{docs.length()}",
    })
  }
  let root = ymap(docs[0], file)
  let doc : Document = {
    file,
    after: "",
    module_name: "",
    docmeta: true,
    types: Map([]),
    functions: Map([]),
  }
  for k in sorted_keys(root) {
    let kp = "\{file}.\{k}"
    match k {
      "module" => doc.module_name = ytype(root[k], kp)
      "delta" =>
        for i, item in yarray(root[k], kp) {
          let ep = "\{kp}.\{i}"
          let m = ymap(item, ep)
          let mut key = ""
          let mut gran = ""
          let mut access : String? = None
          for kk in sorted_keys(m) {
            let kkp = "\{ep}.\{kk}"
            match kk {
              "key" => key = ytype(m[kk], kkp)
              "granularity" => gran = ytype(m[kk], kkp)
              "access" => access = Some(ytype(m[kk], kkp))
              _ =>
                raise Bad({ path: kkp, message: "unknown docmeta delta key", })
            }
          }
          if key == "" {
            raise Bad({ path: "\{ep}.key", message: "key required", })
          }
          // docmeta restricted subset: props | full (comment-metadata §4.2;
          // `none` and other gates stay in handwritten reflect yaml).
          if gran != "props" && gran != "full" {
            raise Bad({
              path: "\{ep}.granularity",
              message: "docmeta granularity must be props|full, got '\{gran}'",
            })
          }
          // same `.mbti` channel (INV-R4): the referenced type must exist and
          // be pub; a priv type never appears on the `.mbti` surface.
          match mbti.struct_sig(key) {
            None =>
              raise Bad({
                path: "\{ep}.key",
                message: "reflect target '\{key}' not on pub surface (priv or nonexistent)",
              })
            Some(ms) => {
              let entry : TypeEntry = {
                reflect: gran,
                has_reflect: true,
                depth: -1,
                has_depth: false,
                props: Map([]),
                methods: Map([]),
                annotations: [],
                has_annotations: false,
                ctor: None,
              }
              // docmeta access is read-only; expand onto every pub prop of
              // the type (docmeta entries carry no member names).
              match access {
                Some("read") =>
                  for f in ms.fields {
                    entry.props[f.name] = { access: "read", doc: "", }
                  }
                Some(other) =>
                  raise Bad({
                    path: "\{ep}.access",
                    message: "docmeta access restricted to read, got '\{other}'",
                  })
                None => ()
              }
              doc.types[key] = entry
            }
          }
        }
      _ => raise Bad({ path: kp, message: "unknown docmeta top-level key", })
    }
  }
  if doc.module_name == "" {
    raise Bad({ path: "\{file}.module", message: "module required", })
  }
  doc
}
