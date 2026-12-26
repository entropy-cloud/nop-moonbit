// Validation against the `.mbti` pub surface (INV-R4) and structure
// invariants (INV-3 bean topo order, INV-R7 type-cycle rule).

///|
/// Supported Value-mappable field/param types for the prototype emitter.
pub fn supported_scalar(ty : String) -> Bool {
  match ty {
    "String" | "Int" | "Int64" | "Bool" | "Int32" => true
    _ => false
  }
}

///|
/// Leading identifier of a type string, e.g. `DeviceShadow` from
/// `DeviceShadow` or `Map[String, String]`.
fn leading_ident(ty : String) -> String {
  let buf = StringBuilder()
  for ch in ty {
    if ch == '_' ||
      (ch >= '0' && ch <= '9') ||
      (ch >= 'a' && ch <= 'z') ||
      (ch >= 'A' && ch <= 'Z') {
      buf.write_char(ch)
    } else {
      break
    }
  }
  buf.to_string()
}

///|
/// Validate the merged spec against the pub surface. Fail-fast: returns the
/// first diagnostic with the entry path (INV-R4).
pub fn validate_spec(spec : Merged, mbti : Mbti) -> Unit raise SpecError {
  if spec.types.length() == 0 && spec.functions.length() == 0 {
    raise Bad({ path: "reflect/", message: "empty spec: nothing registered", })
  }
  // functions first (independent), then types, then cross-refs
  for fname in sorted_keys(spec.functions) {
    let f = spec.functions[fname]
    match mbti.top_fn(fname) {
      None =>
        raise Bad({
          path: "functions.\{fname}",
          message: "not on pub surface (priv or nonexistent)",
        })
      Some(mf) => {
        if mf.owner != "" {
          raise Bad({
            path: "functions.\{fname}",
            message: "'\{fname}' is a method of \{mf.owner}, not a top-level function",
          })
        }
        if mf.params.length() != f.arity {
          raise Bad({
            path: "functions.\{fname}.arity",
            message: "declared arity \{f.arity} != pub arity \{mf.params.length()}",
          })
        }
        for i, p in mf.params {
          if !supported_scalar(p) {
            raise Bad({
              path: "functions.\{fname}",
              message: "unsupported param type '\{p}' (arg \{i})",
            })
          }
        }
        if mf.raises != f.raises {
          raise Bad({
            path: "functions.\{fname}.raises",
            message: "declared raises=\{f.raises} != pub raises=\{mf.raises}",
          })
        }
        if !supported_scalar(mf.ret) && mf.ret != "Unit" {
          raise Bad({
            path: "functions.\{fname}",
            message: "unsupported return type '\{mf.ret}'",
          })
        }
      }
    }
  }
  for tname in sorted_keys(spec.types) {
    let t = spec.types[tname]
    if !t.has_reflect {
      raise Bad({
        path: "types.\{tname}.reflect",
        message: "reflect gate required (none|props|full)",
      })
    }
    match mbti.struct_sig(tname) {
      None =>
        raise Bad({
          path: "types.\{tname}",
          message: "type not on pub surface (priv or nonexistent)",
        })
      Some(ms) => {
        for pname in sorted_keys(t.props) {
          let p = t.props[pname]
          let path = "types.\{tname}.props.\{pname}"
          match mbti_field(ms, pname) {
            None =>
              raise Bad({
                path,
                message: "not on pub surface (priv or nonexistent)",
              })
            Some(f) => {
              let gate = match parse_prop_access(p.access) {
                Some(g) => g
                None =>
                  raise Bad({ path, message: "invalid access '\{p.access}'", })
              }
              let wants_write = match gate {
                PAWrite | PAReadWrite => true
                _ => false
              }
              if wants_write && !f.is_mut {
                raise Bad({
                  path,
                  message: "access '\{prop_access_to_string(gate)}' on non-mut field",
                })
              }
              let nested = leading_ident(f.ty)
              let nested_ok = if supported_scalar(f.ty) {
                true
              } else if f.ty.has_prefix("Map[") {
                // Value-mappable maps are emitter-supported (bindings +
                // default_lit); the docmeta access expansion surfaces them.
                true
              } else {
                match spec.types.get(nested) {
                  Some(nt) =>
                    mbti.structs.contains(nested) && nt.reflect != "none"
                  None => false
                }
              }
              if !nested_ok {
                raise Bad({ path, message: "unsupported prop type '\{f.ty}'", })
              }
            }
          }
        }
        for mname in sorted_keys(t.methods) {
          let m = t.methods[mname]
          let path = "types.\{tname}.methods.\{mname}"
          if parse_call_access(m.access) is None {
            raise Bad({ path, message: "invalid access '\{m.access}'", })
          }
          match mbti.method_sig(tname, mname) {
            None =>
              raise Bad({
                path,
                message: "method not on pub surface (priv or nonexistent)",
              })
            Some(mf) => {
              // arity excludes the receiver (§3.2)
              let pub_arity = mf.params.length() - 1
              if pub_arity != m.arity {
                raise Bad({
                  path: "\{path}.arity",
                  message: "declared arity \{m.arity} != pub arity \{pub_arity}",
                })
              }
              for i, p in mf.params {
                if i == 0 {
                  continue
                }
                if !supported_scalar(p) {
                  raise Bad({
                    path,
                    message: "unsupported param type '\{p}' (arg \{i - 1})",
                  })
                }
              }
              if mf.raises != m.raises {
                raise Bad({
                  path: "\{path}.raises",
                  message: "declared raises=\{m.raises} != pub raises=\{mf.raises}",
                })
              }
              if !supported_scalar(mf.ret) && mf.ret != "Unit" {
                raise Bad({
                  path,
                  message: "unsupported return type '\{mf.ret}'",
                })
              }
            }
          }
        }
        if t.ctor is Some(c) {
          if ms.visibility != "pub(all)" {
            raise Bad({
              path: "types.\{tname}.constructor",
              message: "constructor requires pub(all) type (found '\{ms.visibility}')",
            })
          }
          if c.fields.length() != c.inject.length() {
            raise Bad({
              path: "types.\{tname}.constructor",
              message: "inject and fields must be equal length",
            })
          }
          for i, fname in c.fields {
            match mbti_field(ms, fname) {
              None =>
                raise Bad({
                  path: "types.\{tname}.constructor.fields.\{i}",
                  message: "field '\{fname}' not on pub surface",
                })
              Some(_) => ()
            }
          }
        }
      }
    }
  }
  validate_inject_refs(spec, mbti)
  validate_bean_topo(spec)
  validate_type_cycles(spec, mbti)
  validate_ctor_defaults(spec, mbti)
}

///|
/// `bean:<name>` inject refs must name a bean-producing registered type (§3.2).
fn mbti_field(ms : MbtiStruct, name : String) -> MbtiField? {
  let mut found : MbtiField? = None
  for f in ms.fields {
    if f.name == name {
      found = Some(f)
    }
  }
  found
}

///|
fn validate_inject_refs(spec : Merged, mbti : Mbti) -> Unit raise SpecError {
  for tname in sorted_keys(spec.types) {
    let t = spec.types[tname]
    if t.ctor is Some(c) {
      let ms = match mbti.struct_sig(tname) {
        Some(ms) => ms
        None => continue
      }
      for i, inj in c.inject {
        if inj.has_prefix("bean:") {
          let bean = trimmed(inj[5:].to_owned()).to_string()
          let ok = match spec.types.get(bean) {
            Some(bt) => !(bt.ctor is None)
            None => false
          }
          if !ok {
            raise Bad({
              path: "types.\{tname}.constructor.inject.\{i}",
              message: "bean reference '\{inj}' does not name a registered bean",
            })
          }
        } else {
          // literal inject: grammar VStr:/VInt:/VInt64:/VBool:, matched
          // against the target field's pub type
          let fname = c.fields[i]
          let fty = match mbti_field(ms, fname) {
            Some(f) => f.ty
            None => ""
          }
          if !literal_ok(inj, fty) {
            raise Bad({
              path: "types.\{tname}.constructor.inject.\{i}",
              message: "literal '\{inj}' does not match field '\{fname}' type '\{fty}'",
            })
          }
        }
      }
    }
  }
}

///|
/// INV-3: construction order must follow the inject dependency graph; cycles
/// fail. Returns the bean types in topo order (deps first).
pub fn bean_topo_order(spec : Merged) -> Array[String] raise SpecError {
  let beans : Array[String] = []
  for t in sorted_keys(spec.types) {
    if spec.types[t].ctor is Some(_) {
      beans.push(t)
    }
  }
  let out : Array[String] = []
  let done : Map[String, Bool] = Map([])
  fn visit(t : String, stack : Array[String]) -> Unit raise SpecError {
    if done.contains(t) {
      return
    }
    if stack.contains(t) {
      raise Bad({
        path: "types.\{t}.constructor",
        message: "bean dependency cycle: \{stack_join(stack)} -> \{t}",
      })
    }
    stack.push(t)
    match spec.types.get(t) {
      Some(entry) =>
        if entry.ctor is Some(c) {
          for inj in c.inject {
            if inj.has_prefix("bean:") {
              visit(inj[5:].to_owned(), stack)
            }
          }
        }
      None => ()
    }
    let _ = stack.pop()
    done[t] = true
    out.push(t)
  }

  for b in beans {
    visit(b, [])
  }
  out
}

///|
/// Inject literal grammar: VNull | VStr:<text> | VInt:<n> | VInt64:<n> |
/// VBool:true|false, type-matched against the target field.
fn literal_ok(inj : String, ty : String) -> Bool {
  if inj == "VNull" {
    return false // VNull has no owner-side defaultable representation
  }
  if inj.has_prefix("VStr:") {
    return ty == "String"
  }
  if inj.has_prefix("VInt:") {
    return ty == "Int" || ty == "Int32"
  }
  if inj.has_prefix("VInt64:") {
    return ty == "Int64"
  }
  if inj.has_prefix("VBool:") {
    let v = inj[6:].to_owned()
    return ty == "Bool" && (v == "true" || v == "false")
  }
  false
}

///|
fn validate_bean_topo(spec : Merged) -> Unit raise SpecError {
  let _ = bean_topo_order(spec)
}

///|
/// Constructor literals require defaultable uncovered fields (INV-R7's
/// construction side): scalars, Map[String, String], or pub(all) registered
/// structs whose own fields default recursively; cycles fail.
fn validate_ctor_defaults(spec : Merged, mbti : Mbti) -> Unit raise SpecError {
  fn default_edges(tname : String, only_uncovered : Bool) -> Array[String] {
    let out : Array[String] = []
    match mbti.struct_sig(tname) {
      Some(ms) => {
        let covered : Array[String] = []
        if only_uncovered {
          match spec.types.get(tname) {
            Some(t) =>
              match t.ctor {
                Some(c) =>
                  for f in c.fields {
                    covered.push(f)
                  }
                None => ()
              }
            None => ()
          }
        }
        for f in ms.fields {
          if covered.contains(f.name) {
            continue
          }
          let ty = f.ty
          if supported_scalar(ty) || ty.has_prefix("Map[") {
            continue
          }
          let nested = leading_ident(ty)
          match spec.types.get(nested) {
            Some(_) =>
              match mbti.struct_sig(nested) {
                Some(ns) =>
                  if ns.visibility != "pub(all)" {
                    out.push("!bad:\{nested}")
                  } else {
                    out.push(nested)
                  }
                None => out.push("!bad:\{nested}")
              }
            None => out.push("!bad:\{nested}")
          }
        }
      }
      None => ()
    }
    out
  }

  let done : Map[String, Bool] = Map([])
  fn walk(
    tname : String,
    only_uncovered : Bool,
    stack : Array[String],
  ) -> Unit raise SpecError {
    if done.contains(tname) {
      return
    }
    if stack.contains(tname) {
      raise Bad({
        path: "types.\{tname}.constructor",
        message: "default-construction cycle at '\{tname}'",
      })
    }
    stack.push(tname)
    let nested = default_edges(tname, only_uncovered)
    for n in nested {
      if n.has_prefix("!bad:") {
        raise Bad({
          path: "types.\{tname}.constructor",
          message: "field type not defaultable: \{n[5:].to_owned()}",
        })
      }
      walk(n, false, stack)
    }
    let _ = stack.pop()
    done[tname] = true
  }

  for t in sorted_keys(spec.types) {
    if spec.types[t].ctor is Some(_) {
      walk(t, true, [])
    }
  }
}

///|
/// INV-R7: depth-projected nested references between registered types must
/// not form cycles; cycles fail (no implicit truncation).
fn validate_type_cycles(spec : Merged, mbti : Mbti) -> Unit raise SpecError {
  fn edges(t : String) -> Array[String] {
    let out : Array[String] = []
    match spec.types.get(t) {
      Some(entry) =>
        match mbti.struct_sig(t) {
          Some(ms) => {
            let relevant : Array[String] = []
            for f in ms.fields {
              if entry.props.contains(f.name) {
                relevant.push(f.name)
              }
            }
            for f in ms.fields {
              if relevant.contains(f.name) {
                let nested = leading_ident(f.ty)
                if nested != t && spec.types.contains(nested) {
                  out.push(nested)
                }
              }
            }
          }
          None => ()
        }
      None => ()
    }
    out
  }

  let done : Map[String, Bool] = Map([])
  fn visit(t : String, stack : Array[String]) -> Unit raise SpecError {
    if done.contains(t) {
      return
    }
    if stack.contains(t) {
      raise Bad({
        path: "types.\{t}",
        message: "type cycle through registered nested props: \{stack_join(stack)} -> \{t}",
      })
    }
    stack.push(t)
    for n in edges(t) {
      visit(n, stack)
    }
    let _ = stack.pop()
    done[t] = true
  }

  for t in sorted_keys(spec.types) {
    visit(t, [])
  }
}
