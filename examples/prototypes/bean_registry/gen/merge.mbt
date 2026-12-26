// Delta merge algebra (INV-R5): after-chain ordering + key-path whole
// replacement + `access: none` removal.

///|
/// Order documents: exactly one baseline (no `after`), then the docmeta delta
/// (WI41, if present) occupies the first delta slot, then the explicit
/// `after:` chain. Missing/cyclic/duplicate roots fail (INV-R5); a second
/// claimant of the omitted-`after` first delta slot (docmeta + handwritten, or
/// two docmeta artifacts) fails fast naming both file paths (comment-metadata
/// §4.2, same rule as doc-extract's own materialization gate).
pub fn order_documents(
  docs : Array[Document],
) -> Array[Document] raise SpecError {
  let by_file : Map[String, Document] = Map([])
  for d in docs {
    if by_file.contains(d.file) {
      raise Bad({ path: d.file, message: "duplicate document file name", })
    }
    by_file[d.file] = d
  }
  let meta : Array[Document] = []
  let rest : Array[Document] = []
  for d in docs {
    if d.docmeta {
      meta.push(d)
    } else {
      rest.push(d)
    }
  }
  // first delta slot is globally unique (§4.2 / INV-R5, one enforcement point)
  if meta.length() > 1 {
    raise Bad({
      path: meta[1].file,
      message: "first-delta slot conflict: docmeta delta '\{meta[0].file}' and docmeta delta '\{meta[1].file}' both omit after:",
    })
  }
  let roots : Array[Document] = []
  for d in rest {
    if d.after == "" {
      roots.push(d)
    }
  }
  if meta.length() == 1 && roots.length() > 1 {
    // baseline is roots[0]; every further omitted-after document competes
    // with the docmeta delta for the first delta slot
    let mut names = ""
    for i in 1..<roots.length() {
      if i > 1 {
        names = names + ", "
      }
      names = names + "'\{roots[i].file}'"
    }
    raise Bad({
      path: "reflect/",
      message: "first-delta slot conflict: docmeta delta '\{meta[0].file}' and handwritten delta(s) \{names} all omit after:",
    })
  }
  if roots.length() != 1 {
    raise Bad({
      path: "reflect/",
      message: "exactly one baseline document (without after:) is required, found \{roots.length()}",
    })
  }
  // every `after:` must reference an existing file
  for d in rest {
    if d.after != "" && !by_file.contains(d.after) {
      raise Bad({
        path: "\{d.file}.after",
        message: "after references unknown document '\{d.after}'",
      })
    }
  }
  let ordered : Array[Document] = [roots[0]]
  if meta.length() == 1 {
    ordered.push(meta[0])
  }
  let seen : Map[String, Bool] = Map([("", true)])
  seen.remove("")
  seen[roots[0].file] = true
  let mut cursor = roots[0]
  while ordered.length() < docs.length() {
    // find the document whose after == cursor.file
    let mut next : Document? = None
    let mut continuations = 0
    for d in rest {
      if d.after == cursor.file {
        continuations = continuations + 1
        next = Some(d)
      }
    }
    if continuations > 1 {
      raise Bad({
        path: cursor.file,
        message: "after-chain broken: multiple documents continue '\{cursor.file}'",
      })
    }
    match next {
      None =>
        raise Bad({
          path: cursor.file,
          message: "after-chain broken: no document continues '\{cursor.file}'",
        })
      Some(n) => {
        if seen.contains(n.file) {
          raise Bad({
            path: n.file,
            message: "after-chain cycle detected at '\{n.file}'",
          })
        }
        seen[n.file] = true
        ordered.push(n)
        cursor = n
      }
    }
  }
  ordered
}

///|
/// Merge ordered documents (baseline + deltas) into the effective spec.
/// Key-path semantics (INV-R5): `type.member` entries replace wholly;
/// `access: none` members are removed; type-level keys (`reflect`, `depth`,
/// `annotations`, `constructor`) replace only when the delta sets them.
pub fn merge_documents(ordered : Array[Document]) -> Merged raise SpecError {
  let merged : Merged = {
    module_name: ordered[0].module_name,
    types: Map([]),
    functions: Map([]),
  }
  for d in ordered {
    if d.module_name != merged.module_name {
      raise Bad({
        path: d.file,
        message: "module '\{d.module_name}' diverges from baseline '\{merged.module_name}'",
      })
    }
    for name in sorted_keys(d.types) {
      let entry = d.types[name]
      match merged.types.get(name) {
        None => merged.types[name] = copy_type(entry)
        Some(base) => merge_type_entry(base, entry)
      }
    }
    for name in sorted_keys(d.functions) {
      merged.functions[name] = d.functions[name]
    }
  }
  merged
}

///|
fn copy_type(e : TypeEntry) -> TypeEntry {
  {
    reflect: e.reflect,
    has_reflect: e.has_reflect,
    depth: e.depth,
    has_depth: e.has_depth,
    props: e.props.copy(),
    methods: e.methods.copy(),
    annotations: e.annotations.copy(),
    has_annotations: e.has_annotations,
    ctor: e.ctor,
  }
}

///|
fn merge_type_entry(base : TypeEntry, delta : TypeEntry) -> Unit {
  if delta.has_reflect {
    base.reflect = delta.reflect
    base.has_reflect = true
  }
  if delta.has_depth {
    base.depth = delta.depth
    base.has_depth = true
  }
  for name in sorted_keys(delta.props) {
    let p = delta.props[name]
    if parse_prop_access(p.access) is Some(PANone) {
      base.props.remove(name)
    } else {
      base.props[name] = p
    }
  }
  for name in sorted_keys(delta.methods) {
    let m = delta.methods[name]
    if parse_call_access(m.access) is Some(CANone) {
      base.methods.remove(name)
    } else {
      base.methods[name] = m
    }
  }
  if delta.has_annotations {
    base.annotations = delta.annotations.copy()
    base.has_annotations = true
  }
  if delta.ctor is Some(c) {
    base.ctor = Some(c)
  }
}

///|
/// Convenience: parse + order + merge in one shot (used by tests and CLI).
pub fn load_spec(docs : Array[Document]) -> Merged raise SpecError {
  merge_documents(order_documents(docs))
}
