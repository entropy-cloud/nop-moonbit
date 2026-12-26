// INV-F6 evaluation harness: frame vars → `$ns` namespaces → functions layer
// → scope resolve. Scope-object mbrs go through bindings; everything off
// the registered surface raises (closed world).

///|
pub(all) enum Expr {
  EInt(Int32)
  EStr(String)
  EVar(String)
  /// mbr access without call: `recv.mbr`
  EMember(Expr, String)
  /// method call on a scope object: `recv.mbr(args...)`
  EMethodCall(Expr, String, Array[Expr])
  /// bare function call resolved in the functions layer: `name(args...)`
  EFnCall(String, Array[Expr])
  /// namespaced call: `$ns.name(args...)`
  ENSCall(String, String, Array[Expr])
}

///|
pub(all) struct EvalEnv {
  frame : Map[String, Value]
  functions : Map[String, FnEntry]
  namespaces : Map[String, Map[String, FnEntry]]
  bindings : Map[String, Binding]
}

///|
pub fn EvalEnv::new() -> EvalEnv {
  {
    frame: Map([]),
    functions: Map([]),
    namespaces: Map([]),
    bindings: Map([]),
  }
}

///|
pub fn EvalEnv::set_var(self : EvalEnv, name : String, v : Value) -> Unit {
  self.frame[name] = v
}

///|
pub fn EvalEnv::add_function(self : EvalEnv, e : FnEntry) -> Unit {
  if e.ns == "" {
    self.functions[e.name] = e
  } else {
    match self.namespaces.get(e.ns) {
      Some(m) => m[e.name] = e
      None => self.namespaces[e.ns] = Map([(e.name, e)])
    }
  }
}

///|
pub fn EvalEnv::add_binding(self : EvalEnv, b : Binding) -> Unit {
  self.bindings[b.key] = b
}

///|
pub fn EvalEnv::add_bindings(self : EvalEnv, bs : Array[Binding]) -> Unit {
  for b in bs {
    self.add_binding(b)
  }
}

///|
/// Dispatch a mbr (prop or method) of a scope object through the bindings
/// table. Off-table mbrs raise UndefinedMember (A-4).
pub fn call_member(
  env : EvalEnv,
  recv : Value,
  mbr : String,
  args : Array[Value],
) -> Value raise EvalError {
  match recv {
    VObj(o) => {
      let key = "\{o.type_name()}.\{mbr}"
      match env.bindings.get(key) {
        Some(b) => {
          if b.arity != args.length() + 1 {
            raise EvalError::TypeMismatch(
              "\{key}: expected \{b.arity - 1} args, got \{args.length()}",
            )
          }
          let full : Array[Value] = [recv]
          for a in args {
            full.push(a)
          }
          (b.f)(full)
        }
        None => raise EvalError::UndefinedMember(key)
      }
    }
    _ => raise EvalError::UndefinedMember(mbr)
  }
}

///|
/// INV-F6 resolution order: frame → `$ns` → functions → undefined.
pub fn eval(env : EvalEnv, e : Expr) -> Value raise EvalError {
  match e {
    EInt(i) => VInt(i)
    EStr(s) => VStr(s)
    EVar(name) =>
      match env.frame.get(name) {
        Some(v) => v
        None => raise EvalError::UndefinedVariable(name)
      }
    EMember(recv, mbr) => {
      // prop access without call: bindings carry a 1-arity entry
      let r = eval(env, recv)
      call_member(env, r, mbr, [])
    }
    EMethodCall(recv, mbr, args) => {
      let r = eval(env, recv)
      let vals : Array[Value] = []
      for a in args {
        vals.push(eval(env, a))
      }
      call_member(env, r, mbr, vals)
    }
    EFnCall(name, args) =>
      match env.functions.get(name) {
        Some(f) => {
          let vals : Array[Value] = []
          for a in args {
            vals.push(eval(env, a))
          }
          if f.arity != vals.length() {
            raise EvalError::TypeMismatch(
              "\{name}: expected \{f.arity} args, got \{vals.length()}",
            )
          }
          (f.f)(vals)
        }
        None => raise EvalError::UndefinedFn(name)
      }
    ENSCall(ns, name, args) =>
      match env.namespaces.get(ns) {
        Some(m) =>
          match m.get(name) {
            Some(f) => {
              let vals : Array[Value] = []
              for a in args {
                vals.push(eval(env, a))
              }
              if f.arity != vals.length() {
                raise EvalError::TypeMismatch(
                  "$\{ns}.\{name}: expected \{f.arity} args, got \{vals.length()}",
                )
              }
              (f.f)(vals)
            }
            None => raise EvalError::UndefinedFn("$\{ns}.\{name}")
          }
        None => raise EvalError::UndefinedFn("$\{ns}.\{name}")
      }
  }
}
