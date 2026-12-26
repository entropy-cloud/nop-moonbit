// Code emitter: the four §4 artifacts in one generated package file.
// Byte-deterministic: all iteration is over sorted keys; same input =>
// same output bytes.

///|
priv struct TypeRender {
  name : String
  gate : String
  fields : Array[MbtiField]
  props : Array[(String, PropEntry)]
  methods : Array[(String, MethodEntry)]
  annos : Array[Annotation]
}

///|
fn render_of(
  m : Merged,
  mbti : Mbti,
  tname : String,
) -> TypeRender raise SpecError {
  let t = match m.types.get(tname) {
    Some(t) => t
    None =>
      raise Bad({ path: "types.\{tname}", message: "internal: missing type", })
  }
  let ms = match mbti.struct_sig(tname) {
    Some(ms) => ms
    None =>
      raise Bad({
        path: "types.\{tname}",
        message: "internal: missing .mbti struct",
      })
  }
  let props : Array[(String, PropEntry)] = []
  for p in sorted_keys(t.props) {
    props.push((p, t.props[p]))
  }
  let methods : Array[(String, MethodEntry)] = []
  for mth in sorted_keys(t.methods) {
    methods.push((mth, t.methods[mth]))
  }
  {
    name: tname,
    gate: t.reflect,
    fields: ms.fields,
    props,
    methods,
    annos: t.annotations,
  }
}

///|
fn field_of(r : TypeRender, name : String) -> MbtiField? {
  let mut found : MbtiField? = None
  for f in r.fields {
    if f.name == name {
      found = Some(f)
    }
  }
  found
}

///|
/// MoonBit read expression for a prop value, given the field type.
fn read_expr(ty : String, acc : String) -> String? {
  match ty {
    "String" => Some("@engine.VStr(\{acc})")
    "Int" | "Int32" => Some("@engine.VInt(\{acc})")
    "Int64" => Some("@engine.VInt64(\{acc})")
    "Bool" => Some("@engine.VBool(\{acc})")
    _ => None
  }
}

///|
/// Owned-value literal for an inject scalar, matched against field type.
fn inject_literal(inj : String, ty : String) -> String? {
  if inj == "VNull" {
    None
  } else if inj.has_prefix("VStr:") && ty == "String" {
    Some("\"\{inj[5:].to_owned()}\"")
  } else if inj.has_prefix("VInt:") && (ty == "Int" || ty == "Int32") {
    Some(inj[5:].to_owned())
  } else if inj.has_prefix("VInt64:") && ty == "Int64" {
    Some("\{inj[7:].to_owned()}L")
  } else if inj.has_prefix("VBool:") && ty == "Bool" {
    Some(inj[6:].to_owned())
  } else {
    None
  }
}

///|
fn access_lit(gate : String) -> String? {
  match parse_prop_access(gate) {
    Some(PARead) => Some("@engine.PRead")
    Some(PAWrite) => Some("@engine.PWrite")
    Some(PAReadWrite) => Some("@engine.PReadWrite")
    _ => None
  }
}

///|
/// Emit the whole generated package file (INV-R6 external generator).
pub fn emit(
  m : Merged,
  mbti : Mbti,
  spec_label : String,
) -> String raise SpecError {
  let buf = StringBuilder()
  fn w(line : String) -> Unit {
    buf.write_string(line)
    buf.write_string("\n")
  }

  w("// generated from \{spec_label} -- do not edit")
  w("// GENERATED FILE: produced by `moon run cmd/main -- reflect-gen`.")
  w("// Edit the reflect spec, not this file (INV-R2).")
  w("")

  let types : Array[TypeRender] = []
  for t in sorted_keys(m.types) {
    let r = render_of(m, mbti, t)
    if r.gate != "none" {
      types.push(r)
    }
  }

  // ---- usage flags for conditional helpers ----
  let mut need_arity = false
  let mut need_tail = false
  let mut need_selfobj = false
  let used_arg : Map[String, Bool] = Map([])
  for r in types {
    for (mname, entry) in r.methods {
      if parse_call_access(entry.access) is Some(CACall) {
        need_arity = true
        need_tail = true
        need_selfobj = true
        match mbti.method_sig(r.name, mname) {
          Some(sig) =>
            for i, p in sig.params {
              if i > 0 {
                let kind = param_kind(p)
                if kind is Some(k) {
                  used_arg[k] = true
                }
              }
            }
          None => ()
        }
      }
    }
  }
  for f in sorted_keys(m.functions) {
    let spec = m.functions[f]
    let _ = spec
    need_arity = true
    match mbti.top_fn(f) {
      Some(sig) =>
        for p in sig.params {
          let kind = param_kind(p)
          if kind is Some(k) {
            used_arg[k] = true
          }
        }
      None => ()
    }
  }

  // ---- helpers ----
  if need_arity {
    w("///|")
    w(
      "fn expect_arity(args : Array[@engine.Value], n : Int, label : String) -> Unit raise @engine.EvalError {",
    )
    w("  if args.length() != n {")
    w(
      "    raise @engine.EvalError::TypeMismatch(\"\\{label}: expected \\{n} args, got \\{args.length()}\")",
    )
    w("  }")
    w("}")
    w("")
  }
  let arg_specs : Array[(String, String, String, String)] = [
    ("string", "String", "@engine.VStr(s) => s", "s"),
    ("int", "Int", "@engine.VInt(i) => i", "i"),
    ("int64", "Int64", "@engine.VInt64(i) => i", "i"),
    ("bool", "Bool", "@engine.VBool(b) => b", "b"),
  ]
  for spec in arg_specs {
    let (kind, ty, pattern, _) = spec
    if used_arg.get(kind) is Some(true) {
      w("///|")
      w(
        "fn arg_\{kind}(args : Array[@engine.Value], i : Int) -> \{ty} raise @engine.EvalError {",
      )
      w("  match args[i] {")
      w("    \{pattern}")
      w(
        "    _ => raise @engine.EvalError::TypeMismatch(\"arg \\{i} expects \{ty}\")",
      )
      w("  }")
      w("}")
      w("")
    }
  }
  if need_tail {
    w("///|")
    w("fn array_tail(args : Array[@engine.Value]) -> Array[@engine.Value] {")
    w("  let out : Array[@engine.Value] = []")
    w("  for i, v in args {")
    w("    if i > 0 {")
    w("      out.push(v)")
    w("    }")
    w("  }")
    w("  out")
    w("}")
    w("")
  }
  if need_selfobj {
    w("///|")
    w(
      "fn self_obj(args : Array[@engine.Value], label : String) -> &@engine.BeanOps raise @engine.EvalError {",
    )
    w("  match args[0] {")
    w("    @engine.VObj(o) => o")
    w(
      "    _ => raise @engine.EvalError::TypeMismatch(\"\\{label}: self must be a registered object\")",
    )
    w("  }")
    w("}")
    w("")
  }

  // ---- (a) BeanOps wrappers ----
  for r in types {
    w("///|")
    w("pub(all) struct \{r.name}Ops(@owner.\{r.name})")
    w("")
    w("///|")
    w("pub impl @engine.BeanOps for \{r.name}Ops with type_name(self) {")
    w("  ignore(self)")
    w("  \"\{r.name}\"")
    w("}")
    w("")
    // get_prop
    let arms : Array[String] = []
    let mut self_used = false
    for (p, entry) in r.props {
      if parse_prop_access(entry.access) is Some(PANone) ||
        parse_prop_access(entry.access) is None {
        continue
      }
      match field_of(r, p) {
        Some(f) => {
          let acc = "self.0.\{f.name}"
          let expr = match read_expr(f.ty, acc) {
            Some(e) => e
            None =>
              if f.ty.has_prefix("Map[") {
                // map-typed props project through the hand-written engine
                // seam wrapper (WI41 docmeta access expansion surfaces them)
                "@engine.VObj(@engine.map_projection(\{acc}))"
              } else {
                "@engine.VObj(\{leading_ident(f.ty)}Ops(\{acc}) as &@engine.BeanOps)"
              }
          }
          self_used = true
          arms.push("    \"\{f.name}\" => \{expr}")
        }
        None => ()
      }
    }
    w("///|")
    w("pub impl @engine.BeanOps for \{r.name}Ops with get_prop(self, name) {")
    if self_used {
      w("  match name {")
      for a in arms {
        w(a)
      }
      w("    _ => raise @engine.EvalError::UndefinedMember(name)")
      w("  }")
    } else {
      w("  ignore(self)")
      w("  raise @engine.EvalError::UndefinedMember(name)")
    }
    w("}")
    w("")
    // set_prop
    let w_arms : Array[String] = []
    let mut w_self = false
    for (p, entry) in r.props {
      let gate = parse_prop_access(entry.access)
      let wants = match gate {
        Some(PAWrite) | Some(PAReadWrite) => true
        _ => false
      }
      if !wants {
        continue
      }
      match field_of(r, p) {
        Some(f) =>
          match write_pattern(f.ty) {
            Some(pat) => {
              w_self = true
              w_arms.push("    \"\{f.name}\" =>")
              w_arms.push("      self.0.\{f.name} = match v {")
              w_arms.push("        " + pat)
              w_arms.push(
                "        _ => raise @engine.EvalError::TypeMismatch(\"\{r.name}.\{f.name} expects \{f.ty}\")",
              )
              w_arms.push("      }")
            }
            None => ()
          }
        None => ()
      }
    }
    w("///|")
    w(
      "pub impl @engine.BeanOps for \{r.name}Ops with set_prop(self, name, v) {",
    )
    if w_self {
      w("  match name {")
      for a in w_arms {
        w(a)
      }
      w("    _ => raise @engine.EvalError::UndefinedMember(name)")
      w("  }")
    } else {
      w("  ignore(self)")
      w("  ignore(v)")
      w("  raise @engine.EvalError::UndefinedMember(name)")
    }
    w("}")
    w("")
    // call_method
    let c_arms : Array[String] = []
    let mut c_self = false
    let mut c_args = false
    for (mname, entry) in r.methods {
      if parse_call_access(entry.access) is Some(CACall) {
        let sig = match mbti.method_sig(r.name, mname) {
          Some(s) => s
          None => continue
        }
        c_self = true
        if sig.params.length() > 1 {
          c_args = true
        }
        c_arms.push("    \"\{mname}\" => {")
        c_arms.push(
          "      expect_arity(args, \{sig.params.length() - 1}, \"\{r.name}.\{mname}\")",
        )
        let call_args : Array[String] = []
        for i, p in sig.params {
          if i == 0 {
            continue
          }
          let kind = match param_kind(p) {
            Some(k) => k
            None => continue
          }
          call_args.push("arg_\{kind}(args, \{i - 1})")
        }
        if sig.ret == "Unit" {
          c_arms.push(
            "      let _ = try self.0.\{mname}(\{join(call_args)}) catch { _ => raise @engine.EvalError::TypeMismatch(\"\{r.name}.\{mname} failed\") }",
          )
          c_arms.push("      @engine.VNull")
        } else {
          c_arms.push(
            "      let r = try self.0.\{mname}(\{join(call_args)}) catch { _ => raise @engine.EvalError::TypeMismatch(\"\{r.name}.\{mname} failed\") }",
          )
          c_arms.push("      \{ret_lit(sig.ret)}")
        }
        c_arms.push("    }")
      }
    }
    w("///|")
    w(
      "pub impl @engine.BeanOps for \{r.name}Ops with call_method(self, name, args) {",
    )
    if c_self {
      w("  match name {")
      for a in c_arms {
        w(a)
      }
      w("    _ => raise @engine.EvalError::UndefinedMember(name)")
      w("  }")
    } else {
      w("  ignore(self)")
      if !c_args {
        w("  ignore(args)")
      }
      w("  raise @engine.EvalError::UndefinedMember(name)")
    }
    w("}")
    w("")
  }

  // ---- default helpers for construction graphs ----
  let default_used : Map[String, Bool] = Map([])
  fn mark_defaults(tname : String) -> Unit {
    if default_used.get(tname) is Some(true) {
      return
    }
    default_used[tname] = true
    match m.types.get(tname) {
      Some(_) =>
        match mbti.struct_sig(tname) {
          Some(ms) =>
            for f in ms.fields {
              let nested = leading_ident(f.ty)
              if !(supported_scalar(f.ty) || f.ty.has_prefix("Map[")) {
                mark_defaults(nested)
              }
            }
          None => ()
        }
      None => ()
    }
  }

  let beans = bean_topo_order(m)
  for b in beans {
    match m.types.get(b) {
      Some(t) =>
        match t.ctor {
          Some(c) =>
            match mbti.struct_sig(b) {
              Some(ms) =>
                for f in ms.fields {
                  let covered = c.fields.contains(f.name)
                  let nested = leading_ident(f.ty)
                  if !(covered ||
                    supported_scalar(f.ty) ||
                    f.ty.has_prefix("Map[")) {
                    mark_defaults(nested)
                  }
                }
              None => ()
            }
          None => ()
        }
      None => ()
    }
  }
  for t in sorted_keys(m.types) {
    if default_used.get(t) is Some(true) {
      match mbti.struct_sig(t) {
        Some(ms) => {
          w("///|")
          w("fn default_\{t}() -> @owner.\{t} {")
          let lits : Array[String] = []
          for f in ms.fields {
            lits.push("\{f.name}: \{default_lit(f.ty)}")
          }
          w("  { \{join(lits)} }")
          w("}")
          w("")
        }
        None => ()
      }
    }
  }

  // ---- (b) meta table ----
  w("///|")
  w("pub fn t_meta() -> Array[@engine.PropMeta] {")
  w("  [")
  for r in types {
    for (p, entry) in r.props {
      if parse_prop_access(entry.access) is Some(PANone) {
        continue
      }
      let acc = match access_lit(entry.access) {
        Some(a) => a
        None => continue
      }
      let annos : Array[String] = []
      for a in r.annos {
        let pairs : Array[String] = []
        for (k, v) in a.args {
          pairs.push("(\"\{k}\", \"\{v}\")")
        }
        annos.push("{ name: \"\{a.name}\", args: Map([" + join(pairs) + "]) }")
      }
      w("    {")
      w("      type_name: \"\{r.name}\",")
      w("      name: \"\{p}\",")
      w("      access: \{acc},")
      w("      doc: \"\{entry.doc}\",")
      w("      annotations: [\{join(annos)}],")
      w("    },")
    }
  }
  w("  ]")
  w("}")
  w("")

  // ---- (c) expression bindings (full gate types only) ----
  w("///|")
  w("pub fn t_bindings() -> Array[@engine.Binding] {")
  w("  [")
  for r in types {
    if r.gate != "full" {
      continue
    }
    for (p, entry) in r.props {
      let gate = parse_prop_access(entry.access)
      let readable = match gate {
        Some(PARead) | Some(PAReadWrite) => true
        _ => false
      }
      if readable {
        w("    {")
        w("      key: \"\{r.name}.\{p}\",")
        w("      arity: 1,")
        w(
          "      f: fn(args) raise @engine.EvalError { self_obj(args, \"\{r.name}.\{p}\").get_prop(\"\{p}\") },",
        )
        w("    },")
      }
    }
    for (mname, entry) in r.methods {
      if parse_call_access(entry.access) is Some(CACall) {
        let sig = match mbti.method_sig(r.name, mname) {
          Some(s) => s
          None => continue
        }
        let n = sig.params.length()
        w("    {")
        w("      key: \"\{r.name}.\{mname}\",")
        w("      arity: \{n},")
        w("      f: fn(args) raise @engine.EvalError {")
        w("        expect_arity(args, \{n}, \"\{r.name}.\{mname}\")")
        w(
          "        self_obj(args, \"\{r.name}.\{mname}\").call_method(\"\{mname}\", array_tail(args))",
        )
        w("      },")
        w("    },")
      }
    }
  }
  w("  ]")
  w("}")
  w("")

  // ---- functions layer / namespaces layer registration ----
  w("///|")
  w("pub fn t_functions() -> Array[@engine.FnEntry] {")
  w("  [")
  for f in sorted_keys(m.functions) {
    let spec = m.functions[f]
    let sig = match mbti.top_fn(f) {
      Some(s) => s
      None => continue
    }
    let call_args : Array[String] = []
    for i, p in sig.params {
      let kind = match param_kind(p) {
        Some(k) => k
        None => continue
      }
      call_args.push("arg_\{kind}(args, \{i})")
    }
    w("    {")
    w("      name: \"\{spec.as_}\",")
    w("      ns: \"\{spec.ns}\",")
    w("      arity: \{spec.arity},")
    w("      raises: \{spec.raises},")
    w("      f: fn(args) raise @engine.EvalError {")
    w("        expect_arity(args, \{spec.arity}, \"\{f}\")")
    w(
      "        let r = try @owner.\{f}(\{join(call_args)}) catch { _ => raise @engine.EvalError::TypeMismatch(\"\{f} failed\") }",
    )
    w("        \{ret_lit(sig.ret)}")
    w("      },")
    w("    },")
  }
  w("  ]")
  w("}")
  w("")

  // ---- (d) IoC registry assembly, topo order (INV-3) ----
  let regname = "build_\{registry_suffix(m.module_name)}_registry"
  w("///|")
  w("pub fn \{regname}() -> @engine.BeanRegistry {")
  w("  let reg = @engine.BeanRegistry::new()")
  let bean_vars : Map[String, String] = Map([])
  let mut idx0 = 0
  for b in beans {
    bean_vars[b] = "b\{idx0}"
    idx0 = idx0 + 1
  }
  let mut idx = 0
  for b in beans {
    let spec = match m.types.get(b) {
      Some(t) => t
      None => continue
    }
    let ctor = match spec.ctor {
      Some(c) => c
      None => continue
    }
    let varr = "b\{idx}"
    idx = idx + 1
    let ms = match mbti.struct_sig(b) {
      Some(ms) => ms
      None => continue
    }
    let assigned : Map[String, Bool] = Map([])
    let lits : Array[String] = []
    for i, fname in ctor.fields {
      match field_of_struct(ms, fname) {
        Some(f) => {
          assigned[fname] = true
          let expr = if ctor.inject[i].has_prefix("bean:") {
            match bean_vars.get(ctor.inject[i][5:].to_owned()) {
              Some(bv) => bv
              None => "UNRESOLVED_BEAN"
            }
          } else {
            match inject_literal(ctor.inject[i], f.ty) {
              Some(l) => l
              None => "UNRESOLVED_LIT"
            }
          }
          lits.push("\{f.name}: \{expr}")
        }
        None => ()
      }
    }
    for f in ms.fields {
      if assigned.get(f.name) is Some(true) {
        continue
      }
      lits.push("\{f.name}: \{default_lit(f.ty)}")
    }
    w("  let \{varr} = @owner.\{b}::{ " + join(lits) + " }")
    // replace bean refs now that vars exist: rebuild literal line
    w(
      "  reg.register(\"\{b}\", @engine.VObj(\{b}Ops(\{varr}) as &@engine.BeanOps))",
    )
  }
  w("  reg")
  w("}")

  buf.to_string()
}

///|
fn field_of_struct(ms : MbtiStruct, name : String) -> MbtiField? {
  let mut found : MbtiField? = None
  for f in ms.fields {
    if f.name == name {
      found = Some(f)
    }
  }
  found
}

///|
fn param_kind(ty : String) -> String? {
  match ty {
    "String" => Some("string")
    "Int" | "Int32" => Some("int")
    "Int64" => Some("int64")
    "Bool" => Some("bool")
    _ => None
  }
}

///|
fn write_pattern(ty : String) -> String? {
  match ty {
    "String" => Some("@engine.VStr(s) => s")
    "Int" | "Int32" => Some("@engine.VInt(i) => i")
    "Int64" => Some("@engine.VInt64(i) => i")
    "Bool" => Some("@engine.VBool(b) => b")
    _ => None
  }
}

///|
/// Literal wrapping a call result by its declared return type.
fn ret_lit(ret : String) -> String {
  match ret {
    "Unit" => "@engine.VNull"
    "String" => "@engine.VStr(r)"
    "Int" | "Int32" => "@engine.VInt(r)"
    "Int64" => "@engine.VInt64(r)"
    "Bool" => "@engine.VBool(r)"
    _ => "@engine.VNull"
  }
}

///|
/// Default literal for an uncovered construction field.
fn default_lit(ty : String) -> String {
  match ty {
    "String" => "\"\""
    "Int" | "Int32" => "0"
    "Int64" => "0L"
    "Bool" => "false"
    _ =>
      if ty.has_prefix("Map[") {
        "Map([])"
      } else {
        "default_\{leading_ident(ty)}()"
      }
  }
}

///|
/// Build the registry function suffix from the logical module name.
pub fn registry_suffix(module_name : String) -> String {
  let buf = StringBuilder()
  for ch in module_name {
    if (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') {
      buf.write_char(ch)
    } else if ch >= 'A' && ch <= 'Z' {
      buf.write_char(ch)
    } else {
      buf.write_char('_')
    }
  }
  buf.to_string()
}
