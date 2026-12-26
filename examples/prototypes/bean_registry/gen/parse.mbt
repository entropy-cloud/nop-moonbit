// YAML parsing of reflect spec documents (§3.2 entry schema).
// Schema-shape failures fail fast here with the entry path in the Diag.

///|
fn ytype(v : @yaml.Yaml, path : String) -> String raise SpecError {
  match v {
    @yaml.String(s) => s
    _ => raise Bad({ path, message: "expected scalar string", })
  }
}

///|
fn ybool(v : @yaml.Yaml, path : String) -> Bool raise SpecError {
  match v {
    @yaml.Boolean(b) => b
    _ => raise Bad({ path, message: "expected boolean", })
  }
}

///|
fn yint(v : @yaml.Yaml, path : String) -> Int32 raise SpecError {
  match v {
    @yaml.Integer(i) => i.to_int()
    _ => raise Bad({ path, message: "expected integer", })
  }
}

///|
fn ymap(
  v : @yaml.Yaml,
  path : String,
) -> Map[String, @yaml.Yaml] raise SpecError {
  match v {
    @yaml.Map(m) => m
    _ => raise Bad({ path, message: "expected mapping", })
  }
}

///|
fn yarray(v : @yaml.Yaml, path : String) -> Array[@yaml.Yaml] raise SpecError {
  match v {
    @yaml.Array(a) => a
    _ => raise Bad({ path, message: "expected sequence", })
  }
}

///|
fn yscalar(v : @yaml.Yaml, path : String) -> String raise SpecError {
  match v {
    @yaml.String(s) => s
    @yaml.Integer(i) => i.to_string()
    @yaml.Boolean(b) => if b { "true" } else { "false" }
    @yaml.Null => "null"
    _ => raise Bad({ path, message: "expected scalar", })
  }
}

///|
fn str_pairs(
  m : Map[String, @yaml.Yaml],
  path : String,
) -> Array[(String, String)] raise SpecError {
  let out : Array[(String, String)] = []
  for k in sorted_keys(m) {
    let s = yscalar(m[k], "\{path}.\{k}")
    out.push((k, s))
  }
  out
}

///|
fn parse_prop(v : @yaml.Yaml, path : String) -> PropEntry raise SpecError {
  let m = ymap(v, path)
  let entry : PropEntry = { access: "", doc: "", }
  for k in sorted_keys(m) {
    let kp = "\{path}.\{k}"
    match k {
      "access" => entry.access = ytype(m[k], kp)
      "doc" => entry.doc = ytype(m[k], kp)
      _ => raise Bad({ path: kp, message: "unknown prop key", })
    }
  }
  if parse_prop_access(entry.access) is None {
    raise Bad({
      path: "\{path}.access",
      message: "invalid access '\{entry.access}' (none|read|write|read_write)",
    })
  }
  entry
}

///|
fn parse_method(v : @yaml.Yaml, path : String) -> MethodEntry raise SpecError {
  let m = ymap(v, path)
  let entry : MethodEntry = { access: "", arity: -1, raises: false, }
  for k in sorted_keys(m) {
    let kp = "\{path}.\{k}"
    match k {
      "access" => entry.access = ytype(m[k], kp)
      "arity" => entry.arity = yint(m[k], kp)
      "raises" => entry.raises = ybool(m[k], kp)
      _ => raise Bad({ path: kp, message: "unknown method key", })
    }
  }
  if parse_call_access(entry.access) is None {
    raise Bad({
      path: "\{path}.access",
      message: "invalid access '\{entry.access}' (none|call)",
    })
  }
  if entry.arity < 0 {
    raise Bad({ path: "\{path}.arity", message: "arity must be >= 0", })
  }
  entry
}

///|
fn parse_annotation(
  v : @yaml.Yaml,
  path : String,
) -> Annotation raise SpecError {
  let m = ymap(v, path)
  let ann : Annotation = { name: "", args: [], }
  for k in sorted_keys(m) {
    let kp = "\{path}.\{k}"
    match k {
      "name" => ann.name = ytype(m[k], kp)
      "args" => ann.args = str_pairs(ymap(m[k], kp), kp)
      _ => raise Bad({ path: kp, message: "unknown annotation key", })
    }
  }
  if ann.name == "" {
    raise Bad({ path: "\{path}.name", message: "annotation name required", })
  }
  ann
}

///|
fn parse_constructor(
  v : @yaml.Yaml,
  path : String,
) -> Constructor raise SpecError {
  let m = ymap(v, path)
  let ctor : Constructor = { fields: [], inject: [], }
  let mut has_fields = false
  let mut has_inject = false
  for k in sorted_keys(m) {
    let kp = "\{path}.\{k}"
    match k {
      "fields" => {
        for i, item in yarray(m[k], kp) {
          ctor.fields.push(ytype(item, "\{path}.\{i}"))
        }
        has_fields = true
      }
      "inject" => {
        for i, item in yarray(m[k], kp) {
          ctor.inject.push(yscalar(item, "\{path}.\{i}"))
        }
        has_inject = true
      }
      _ => raise Bad({ path: kp, message: "unknown constructor key", })
    }
  }
  if !(has_fields && has_inject) {
    raise Bad({ path, message: "constructor requires both fields and inject", })
  }
  if ctor.fields.length() != ctor.inject.length() {
    raise Bad({
      path,
      message: "inject and fields must be equal length (\{ctor.inject.length()} != \{ctor.fields.length()})",
    })
  }
  ctor
}

///|
fn parse_type_entry(v : @yaml.Yaml, path : String) -> TypeEntry raise SpecError {
  let m = ymap(v, path)
  let entry : TypeEntry = {
    reflect: "",
    has_reflect: false,
    depth: -1,
    has_depth: false,
    props: Map([]),
    methods: Map([]),
    annotations: [],
    has_annotations: false,
    ctor: None,
  }
  for k in sorted_keys(m) {
    let kp = "\{path}.\{k}"
    match k {
      "reflect" => {
        let r = ytype(m[k], kp)
        if parse_reflect_gate(r) is None {
          raise Bad({
            path: kp,
            message: "invalid reflect '\{r}' (none|props|full)",
          })
        }
        entry.reflect = r
        entry.has_reflect = true
      }
      "depth" => {
        let d = yint(m[k], kp)
        if d < 0 {
          raise Bad({ path: kp, message: "depth must be >= 0", })
        }
        entry.depth = d
        entry.has_depth = true
      }
      "props" => {
        let pm = ymap(m[k], kp)
        for pn in sorted_keys(pm) {
          entry.props[pn] = parse_prop(pm[pn], "\{kp}.\{pn}")
        }
      }
      "methods" => {
        let mm = ymap(m[k], kp)
        for mn in sorted_keys(mm) {
          entry.methods[mn] = parse_method(mm[mn], "\{kp}.\{mn}")
        }
      }
      "annotations" => {
        for i, item in yarray(m[k], kp) {
          entry.annotations.push(parse_annotation(item, "\{kp}.\{i}"))
        }
        entry.has_annotations = true
      }
      "constructor" => entry.ctor = Some(parse_constructor(m[k], kp))
      _ => raise Bad({ path: kp, message: "unknown type key", })
    }
  }
  entry
}

///|
fn parse_fn_entry(v : @yaml.Yaml, path : String) -> FnEntry raise SpecError {
  let m = ymap(v, path)
  let entry : FnEntry = { as_: "", ns: "", arity: -1, raises: false, }
  let mut has_arity = false
  for k in sorted_keys(m) {
    let kp = "\{path}.\{k}"
    match k {
      "as" => entry.as_ = ytype(m[k], kp)
      "namespace" => entry.ns = ytype(m[k], kp)
      "arity" => {
        entry.arity = yint(m[k], kp)
        has_arity = true
      }
      "raises" => entry.raises = ybool(m[k], kp)
      _ => raise Bad({ path: kp, message: "unknown function key", })
    }
  }
  if entry.as_ == "" {
    raise Bad({ path: "\{path}.as", message: "as name required", })
  }
  if !has_arity {
    raise Bad({ path: "\{path}.arity", message: "arity required", })
  }
  if entry.arity < 0 {
    raise Bad({ path: "\{path}.arity", message: "arity must be >= 0", })
  }
  entry
}

///|
/// Parse one reflect yaml document. `file` is the document's own name, used
/// as the `after:` link target and in diagnostics.
pub fn parse_document(
  file : String,
  content : String,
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
    docmeta: false,
    types: Map([]),
    functions: Map([]),
  }
  for k in sorted_keys(root) {
    let kp = "\{file}.\{k}"
    match k {
      "after" => doc.after = ytype(root[k], kp)
      "module" => doc.module_name = ytype(root[k], kp)
      "types" => {
        let tm = ymap(root[k], kp)
        for tn in sorted_keys(tm) {
          doc.types[tn] = parse_type_entry(tm[tn], "\{kp}.\{tn}")
        }
      }
      "functions" => {
        let fm = ymap(root[k], kp)
        for f in sorted_keys(fm) {
          doc.functions[f] = parse_fn_entry(fm[f], "\{kp}.\{f}")
        }
      }
      _ => raise Bad({ path: kp, message: "unknown top-level key", })
    }
  }
  if doc.module_name == "" {
    raise Bad({ path: "\{file}.module", message: "module required", })
  }
  doc
}
