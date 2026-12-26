// `.mbti` text parser — INV-R4's single validation channel.
// Format learned from real `moon info` output (modules/nop-core/src/value,
// examples/audit_probes/pb4_mbti_surface/pkg.generated.mbti).

///|
fn strip_line(line : StringView) -> String {
  line.trim().to_owned()
}

///|
/// View slice helpers (slicing returns a view; these return owned Strings).
fn cut(s : String, start : Int32, end : Int32) -> String {
  s[start:end].to_owned()
}

///|
fn cut_from(s : String, start : Int32) -> String {
  s[start:].to_owned()
}

///|
fn cut_to(s : String, end : Int32) -> String {
  s[:end].to_owned()
}

///|
fn trimmed(s : String) -> String {
  s.trim().to_owned()
}

///|
/// Parse the params string of `pub fn T::name(P1, P2) -> Ret raise E`.
/// Returns (owner_type, fn_name, params, ret, raises).
pub fn parse_fn_sig(
  line : StringView,
) -> (String, String, Array[String], String, Bool)? {
  let l = strip_line(line)
  if !l.has_prefix("pub fn ") {
    return None
  }
  let rest = cut_from(l, 7)
  let paren = match rest.find("(") {
    Some(i) => i
    None => return None
  }
  let head = cut_to(rest, paren)
  // head = "T::name" for methods, "name" for top-level functions
  let mut owner = ""
  let mut name = head
  match head.find("::") {
    Some(i) => {
      owner = cut_to(head, i)
      name = cut_from(head, i + 2)
    }
    None => ()
  }
  let close = match rest.rev_find(")") {
    Some(i) => i
    None => return None
  }
  let params_str = cut(rest, paren + 1, close)
  let tail = trimmed(cut_from(rest, close + 1))
  let mut ret = ""
  let mut raises = false
  if tail.has_prefix("->") {
    let rt = trimmed(cut_from(tail, 2))
    if rt.has_prefix("raise ") {
      raises = true
    } else {
      match rt.find(" raise ") {
        Some(i) => {
          ret = trimmed(cut_to(rt, i))
          raises = true
        }
        None => ret = rt
      }
    }
  }
  let params : Array[String] = []
  if trimmed(params_str) != "" {
    for p in params_str.split(",") {
      params.push(trimmed(p.to_owned()))
    }
  }
  Some((owner, name, params, ret, raises))
}

///|
/// Parse a `.mbti` text into a pub-surface summary. Struct blocks and
/// `pub fn T::name` lines are extracted; everything else is skipped.
pub fn parse_mbti(text : String) -> Mbti raise SpecError {
  let mbti : Mbti = { structs: Map([]), fns: Map([]), }
  let mut in_struct : MbtiStruct? = None
  for line in text.split("\n") {
    let l = strip_line(line)
    if l == "" || l.has_prefix("//") || l.has_prefix("#") {
      continue
    }
    match in_struct {
      Some(s) =>
        if l == "}" {
          mbti.structs[s.name] = s
          in_struct = None
        } else {
          // field line: "name : T" or "mut name : T"
          let mut is_mut = false
          let mut fl = l
          if fl.has_prefix("mut ") {
            is_mut = true
            fl = trimmed(cut_from(fl, 4))
          }
          match fl.find(" : ") {
            Some(i) =>
              s.fields.push({
                name: trimmed(cut_to(fl, i)),
                is_mut,
                ty: trimmed(cut_from(fl, i + 3)),
              })
            None =>
              raise Bad({
                path: ".mbti",
                message: "unrecognized field line: \{l}",
              })
          }
        }
      None => {
        // struct header: "pub(all) struct Name {" / "pub struct Name {"
        let mut header_vis = ""
        let mut header_name = ""
        if l.has_prefix("pub(all) struct ") && l.has_suffix("{") {
          header_vis = "pub(all)"
          header_name = trimmed(cut(l, 16, l.length() - 1))
        } else if l.has_prefix("pub struct ") && l.has_suffix("{") {
          header_vis = "pub"
          header_name = trimmed(cut(l, 11, l.length() - 1))
        }
        if header_name != "" {
          in_struct = Some({
            name: header_name,
            visibility: header_vis,
            fields: [],
          })
          continue
        }
        match parse_fn_sig(l) {
          Some((owner, name, params, ret, raises)) => {
            let key = if owner == "" { name } else { "\{owner}::\{name}" }
            mbti.fns[key] = { owner, name, params, ret, raises, }
          }
          None => continue
        }
      }
    }
  }
  mbti
}

///|
/// Look up a method `T::name` (registered under plain `name`).
pub fn Mbti::method_sig(
  self : Mbti,
  type_name : String,
  name : String,
) -> MbtiFn? {
  self.fns.get("\{type_name}::\{name}")
}

///|
/// Look up a top-level function by its declared name.
pub fn Mbti::top_fn(self : Mbti, name : String) -> MbtiFn? {
  self.fns.get(name)
}

///|
pub fn Mbti::struct_sig(self : Mbti, name : String) -> MbtiStruct? {
  self.structs.get(name)
}
