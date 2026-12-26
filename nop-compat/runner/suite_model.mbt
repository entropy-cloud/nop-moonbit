/// nop-compat runner core — suite.json (nop-compat-suite/1) parsing + validation.
///
/// Format owner: nop-compat/suite/schema/suite-1.json (WI2-frozen) and
/// docs/architecture/nop-compat-suite.md §3.1/§7. This package only consumes
/// the frozen format; it never defines a second one.
///
/// All diagnostics are `Result[T, String]` errors carrying a location context
/// (file + JSON path), never panics.

///|
pub(all) struct DriverEntry {
  surface : String
  feature : String
  contract : String
}

///|
pub(all) struct CaseEntry {
  id : String
  path : String
}

///|
pub(all) struct SuiteManifest {
  schema : String
  suite_version : String
  case_schema : String
  surfaces : Array[String]
  comparators : Array[String]
  drivers : Array[DriverEntry]
  cases : Array[CaseEntry]
  suite_digest : String
}

///|
let suite_surfaces : Array[String] = [
  "http", "graphql", "rpc", "dsl", "config", "storage", "format", "protocol", "cli",
]

///|
let suite_comparators : Array[String] = [
  "json-normalized", "text-exact", "bytes-exact", "numeric-close",
]

///|
let suite_schema_const : String = "nop-compat-suite/1"

///|
let case_schema_const : String = "nop-compat-case/1"

///|
fn is_surface(s : String) -> Bool {
  for name in suite_surfaces {
    if name == s {
      return true
    }
  }
  false
}

///|
fn surface_index(s : String) -> Int32? {
  for i, name in suite_surfaces {
    if name == s {
      return Some(i)
    }
  }
  None
}

///|
fn is_comparator(s : String) -> Bool {
  for name in suite_comparators {
    if name == s {
      return true
    }
  }
  false
}

///|
fn is_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
fn all_digits(s : String) -> Bool {
  if s.length() == 0 {
    return false
  }
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some(c) => if !is_digit(c) { return false }
      None => return false
    }
  }
  true
}

///|
fn is_lower_alnum(c : Char) -> Bool {
  is_digit(c) || (c >= 'a' && c <= 'z')
}

///|
/// `^[a-z0-9]+(-[a-z0-9]+)*$` — scenario / step-id shape.
fn valid_kebab(s : String) -> Bool {
  if s.length() == 0 {
    return false
  }
  let mut seg_len = 0
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some('-') => if seg_len == 0 { return false } else { seg_len = 0 }
      Some(c) =>
        if is_lower_alnum(c) {
          seg_len = seg_len + 1
        } else {
          return false
        }
      None => return false
    }
  }
  seg_len > 0
}

///|
/// `^[A-Za-z0-9_][A-Za-z0-9_.-]*$` — feature shape.
fn valid_feature(s : String) -> Bool {
  if s.length() == 0 {
    return false
  }
  for i in 0..<s.length() {
    let ok = match s.get_char(i) {
      Some(c) =>
        (c >= 'A' && c <= 'Z') ||
        (c >= 'a' && c <= 'z') ||
        is_digit(c) ||
        c == '_' ||
        (i > 0 && (c == '.' || c == '-'))
      None => false
    }
    if !ok {
      return false
    }
  }
  true
}

///|
/// `^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$` — external action name.
fn valid_action(s : String) -> Bool {
  let segs : Array[String] = []
  let mut cur = StringBuilder()
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some('.') => {
        segs.push(cur.to_string())
        cur = StringBuilder()
      }
      Some(c) => cur.write_char(c)
      None => return false
    }
  }
  segs.push(cur.to_string())
  if segs.length() < 2 {
    return false
  }
  for seg in segs {
    if seg.length() == 0 {
      return false
    }
    match seg.get_char(0) {
      Some(c) => if !(c >= 'a' && c <= 'z') { return false }
      None => return false
    }
    for j in 1..<seg.length() {
      let ok = match seg.get_char(j) {
        Some(c) => (c >= 'a' && c <= 'z') || is_digit(c)
        None => false
      }
      if !ok {
        return false
      }
    }
  }
  true
}

///|
/// `^[A-Za-z0-9][A-Za-z0-9_.-]*$` — code check id shape.
fn valid_check_id(s : String) -> Bool {
  if s.length() == 0 {
    return false
  }
  for i in 0..<s.length() {
    let ok = match s.get_char(i) {
      Some(c) =>
        (c >= 'A' && c <= 'Z') ||
        (c >= 'a' && c <= 'z') ||
        is_digit(c) ||
        (i > 0 && (c == '_' || c == '.' || c == '-'))
      None => false
    }
    if !ok {
      return false
    }
  }
  true
}

///|
/// SemVer `X.Y.Z` (digits only, frozen shape for suiteVersion).
fn valid_semver(s : String) -> Bool {
  let segs : Array[String] = []
  let mut cur = StringBuilder()
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some('.') => {
        segs.push(cur.to_string())
        cur = StringBuilder()
      }
      Some(c) => cur.write_char(c)
      None => return false
    }
  }
  segs.push(cur.to_string())
  if segs.length() != 3 {
    return false
  }
  for seg in segs {
    if !all_digits(seg) {
      return false
    }
  }
  true
}

///|
/// Lowercase hex SHA-256 digest shape (64 chars).
fn valid_hex64(s : String) -> Bool {
  if s.length() != 64 {
    return false
  }
  for i in 0..<s.length() {
    let ok = match s.get_char(i) {
      Some(c) => is_digit(c) || (c >= 'a' && c <= 'f')
      None => false
    }
    if !ok {
      return false
    }
  }
  true
}

///|
/// Safe suite-relative path: not absolute, no backslash / NUL, no empty,
/// `.` or `..` segments (a `..` segment is rejected outright so nothing can
/// escape the anchoring directory).
fn safe_rel_path(s : String) -> Bool {
  if s.length() == 0 {
    return false
  }
  if s.get_char(0) == Some('/') {
    return false
  }
  let segs : Array[String] = []
  let mut cur = StringBuilder()
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some('/') => {
        segs.push(cur.to_string())
        cur = StringBuilder()
      }
      Some('\\') => return false
      Some(c) => if c.to_int() == 0 { return false } else { cur.write_char(c) }
      None => return false
    }
  }
  segs.push(cur.to_string())
  for seg in segs {
    if seg == "" || seg == "." || seg == ".." {
      return false
    }
  }
  true
}

///|
/// Frozen case id shape `<surface>:<feature>#<scenario>`; returns the
/// decomposed (surface, feature, scenario) on success.
pub fn decompose_case_id(
  id : String,
) -> Result[(String, String, String), String] {
  let mut colon = -1
  let mut hash = -1
  for i in 0..<id.length() {
    match id.get_char(i) {
      Some(':') =>
        if colon == -1 {
          colon = i
        } else {
          return Err("case id '\{id}' has more than one ':'")
        }
      Some('#') =>
        if hash == -1 {
          hash = i
        } else {
          return Err("case id '\{id}' has more than one '#'")
        }
      _ => ()
    }
  }
  if colon == -1 || hash == -1 || hash < colon {
    return Err("case id '\{id}' must match <surface>:<feature>#<scenario>")
  }
  let surface = substring(id, 0, colon)
  let feature = substring(id, colon + 1, hash)
  let scenario = substring(id, hash + 1, id.length())
  if !is_surface(surface) {
    return Err(
      "case id '\{id}' surface '\{surface}' is outside the frozen surface enum",
    )
  }
  if !valid_feature(feature) {
    return Err("case id '\{id}' feature '\{feature}' has an invalid shape")
  }
  if !valid_kebab(scenario) {
    return Err(
      "case id '\{id}' scenario '\{scenario}' must be lowercase kebab-case",
    )
  }
  Ok((surface, feature, scenario))
}

///|
fn substring(s : String, start : Int32, end_ : Int32) -> String {
  let sb = StringBuilder()
  for i in start..<end_ {
    match s.get_char(i) {
      Some(c) => sb.write_char(c)
      None => ()
    }
  }
  sb.to_string()
}

///|
fn obj_get(j : Json, key : String) -> Json? {
  match j {
    Json::Object(m) => m.get(key)
    _ => None
  }
}

///|
fn as_string(j : Json) -> String? {
  match j {
    Json::String(s) => Some(s)
    _ => None
  }
}

///|
fn json_type_name(j : Json) -> String {
  match j {
    Json::Object(_) => "object"
    Json::Array(_) => "array"
    Json::String(_) => "string"
    Json::Number(_, ..) => "number"
    Json::True => "boolean"
    Json::False => "boolean"
    Json::Null => "null"
  }
}

///|
/// Integral value of a JSON number, parsed from its source lexeme (no Double
/// round trip). Rejects fractions / exponents that are not integral.
fn int_of_number(j : Json) -> Result[Int32, String] {
  match j {
    Json::Number(_, repr~) => {
      let lex = match repr {
        Some(s) => s
        None => return Err("number has no source lexeme")
      }
      int_of_lexeme(lex)
    }
    other => Err("expected a JSON number, found \{json_type_name(other)}")
  }
}

///|
fn int_of_lexeme(lex : String) -> Result[Int32, String] {
  let mut body = lex
  let mut neg = false
  if lex.get_char(0) == Some('-') {
    neg = true
    body = substring(lex, 1, lex.length())
  }
  // integer part before '.' / 'e'
  let mut stop = body.length()
  for i in 0..<body.length() {
    let c = body.get_char(i)
    if !(c != Some('.') && c != Some('e') && c != Some('E')) {
      stop = i
      break
    }
  }
  let int_part = substring(body, 0, stop)
  // fraction / exponent must be zero for a true integer
  for i in stop..<body.length() {
    match body.get_char(i) {
      Some('.') => ()
      Some('e') | Some('E') => ()
      Some('-') => ()
      Some('+') => ()
      Some(c) =>
        if !(is_digit(c) && c == '0') {
          return Err("lexeme '\{lex}' is not an integer")
        }
      None => ()
    }
  }
  let trimmed = strip_leading_zeros(int_part)
  if trimmed.length() > 9 {
    return Err("integer literal '\{lex}' is out of range")
  }
  let mut v = 0
  for i in 0..<trimmed.length() {
    match trimmed.get_char(i) {
      Some(c) => v = v * 10 + (c.to_int() - 48)
      None => ()
    }
  }
  Ok(if neg { -v } else { v })
}

///|
fn strip_leading_zeros(s : String) -> String {
  let mut start = 0
  while start < s.length() - 1 && s.get_char(start) == Some('0') {
    start = start + 1
  }
  substring(s, start, s.length())
}

///|
/// First key of the object not present in `allowed`, if any.
fn unknown_key(j : Json, allowed : Array[String]) -> String? {
  match j {
    Json::Object(m) => {
      for k, _v in m {
        let mut found = false
        for a in allowed {
          if a == k {
            found = true
            break
          }
        }
        if !found {
          return Some(k)
        }
      }
      None
    }
    _ => None
  }
}

///|
fn array_len(j : Json) -> Int32? {
  match j {
    Json::Array(items) => Some(items.length())
    _ => None
  }
}

///|
fn err_at(where_ : String, msg : String) -> String {
  "suite.json:\{where_}: \{msg}"
}

///|
/// Parse + validate a suite.json document (nop-compat-suite/1).
pub fn parse_suite(text : String) -> Result[SuiteManifest, String] {
  let root : Json = @json.parse(text, preserve_number_repr=true) catch {
    e => return Err("suite.json: JSON parse failed: \{e}")
  }
  let surface_names : Array[String] = []
  let comparator_names : Array[String] = []
  let drivers : Array[DriverEntry] = []
  let cases : Array[CaseEntry] = []
  let mut suite_version = ""
  let mut suite_digest = ""
  match root {
    Json::Object(_) => {
      // unknown keys
      match
        unknown_key(root, [
          "schema", "suiteVersion", "caseSchema", "surfaces", "comparators", "drivers",
          "cases", "suiteDigest",
        ]) {
        Some(k) => return Err(err_at("", "root has unknown key '\{k}'"))
        None => ()
      }
      // schema / caseSchema constants
      match obj_get(root, "schema") {
        Some(v) =>
          match as_string(v) {
            Some(s) =>
              if s != suite_schema_const {
                return Err(
                  err_at(
                    "schema",
                    "must be \"nop-compat-suite/1\", found '\{s}'",
                  ),
                )
              }
            None => return Err(err_at("schema", "must be a string"))
          }
        None => return Err(err_at("", "missing required key 'schema'"))
      }
      match obj_get(root, "caseSchema") {
        Some(v) =>
          match as_string(v) {
            Some(s) =>
              if s != case_schema_const {
                return Err(
                  err_at(
                    "caseSchema",
                    "must be \"nop-compat-case/1\", found '\{s}'",
                  ),
                )
              }
            None => return Err(err_at("caseSchema", "must be a string"))
          }
        None => return Err(err_at("", "missing required key 'caseSchema'"))
      }
      // suiteVersion
      match obj_get(root, "suiteVersion") {
        Some(v) =>
          match as_string(v) {
            Some(s) =>
              if !valid_semver(s) {
                return Err(
                  err_at("suiteVersion", "'\{s}' must be SemVer (X.Y.Z)"),
                )
              } else {
                suite_version = s
              }
            None => return Err(err_at("suiteVersion", "must be a string"))
          }
        None => return Err(err_at("", "missing required key 'suiteVersion'"))
      }
      // suiteDigest
      match obj_get(root, "suiteDigest") {
        Some(v) =>
          match as_string(v) {
            Some(s) =>
              if !valid_hex64(s) {
                return Err(
                  err_at(
                    "suiteDigest",
                    "'\{s}' must be 64 lowercase hex characters",
                  ),
                )
              } else {
                suite_digest = s
              }
            None => return Err(err_at("suiteDigest", "must be a string"))
          }
        None => return Err(err_at("", "missing required key 'suiteDigest'"))
      }
      // surfaces: subset of the frozen enum, unique, canonical order.
      match obj_get(root, "surfaces") {
        Some(Json::Array(items)) => {
          let mut last_index = -1
          for i, item in items {
            let where_ = "surfaces[\{i}]"
            match as_string(item) {
              Some(s) =>
                if !is_surface(s) {
                  return Err(
                    err_at(where_, "'\{s}' is outside the frozen surface enum"),
                  )
                } else if contains_string(surface_names, s) {
                  return Err(err_at(where_, "duplicates '\{s}'"))
                } else {
                  match surface_index(s) {
                    Some(idx) =>
                      if idx < last_index {
                        return Err(
                          err_at(where_, "breaks the canonical surface order"),
                        )
                      } else {
                        last_index = idx
                      }
                    None => ()
                  }
                  surface_names.push(s)
                }
              None => return Err(err_at(where_, "must be a string"))
            }
          }
          if surface_names.length() == 0 {
            return Err(err_at("surfaces", "must not be empty"))
          }
        }
        Some(other) =>
          return Err(
            err_at(
              "surfaces",
              "must be an array, found \{json_type_name(other)}",
            ),
          )
        None => return Err(err_at("", "missing required key 'surfaces'"))
      }
      // comparators: subset of the frozen catalogue, unique.
      match obj_get(root, "comparators") {
        Some(Json::Array(items)) => {
          for i, item in items {
            let where_ = "comparators[\{i}]"
            match as_string(item) {
              Some(s) =>
                if !is_comparator(s) {
                  return Err(
                    err_at(
                      where_,
                      "'\{s}' is outside the frozen comparator set",
                    ),
                  )
                } else if contains_string(comparator_names, s) {
                  return Err(err_at(where_, "duplicates '\{s}'"))
                } else {
                  comparator_names.push(s)
                }
              None => return Err(err_at(where_, "must be a string"))
            }
          }
          if comparator_names.length() == 0 {
            return Err(err_at("comparators", "must not be empty"))
          }
        }
        Some(other) =>
          return Err(
            err_at(
              "comparators",
              "must be an array, found \{json_type_name(other)}",
            ),
          )
        None => return Err(err_at("", "missing required key 'comparators'"))
      }
      // drivers registry.
      match obj_get(root, "drivers") {
        Some(Json::Array(items)) =>
          for i, item in items {
            let where_ = "drivers[\{i}]"
            match item {
              Json::Object(_) => {
                match unknown_key(item, ["surface", "feature", "contract"]) {
                  Some(k) =>
                    return Err(err_at(where_, "has unknown key '\{k}'"))
                  None => ()
                }
                let surface = match obj_get(item, "surface") {
                  Some(v) =>
                    match as_string(v) {
                      Some(s) =>
                        if !is_surface(s) {
                          return Err(
                            err_at(
                              "\{where_}.surface",
                              "'\{s}' is outside the frozen surface enum",
                            ),
                          )
                        } else {
                          s
                        }
                      None =>
                        return Err(
                          err_at("\{where_}.surface", "must be a string"),
                        )
                    }
                  None =>
                    return Err(err_at(where_, "missing required key 'surface'"))
                }
                let feature = match obj_get(item, "feature") {
                  Some(v) =>
                    match as_string(v) {
                      Some(s) =>
                        if !valid_feature(s) {
                          return Err(
                            err_at(
                              "\{where_}.feature",
                              "'\{s}' has an invalid shape",
                            ),
                          )
                        } else {
                          s
                        }
                      None =>
                        return Err(
                          err_at("\{where_}.feature", "must be a string"),
                        )
                    }
                  None =>
                    return Err(err_at(where_, "missing required key 'feature'"))
                }
                let contract = match obj_get(item, "contract") {
                  Some(v) =>
                    match as_string(v) {
                      Some(s) => s
                      None =>
                        return Err(
                          err_at("\{where_}.contract", "must be a string"),
                        )
                    }
                  None =>
                    return Err(
                      err_at(where_, "missing required key 'contract'"),
                    )
                }
                if !safe_rel_path(contract) {
                  return Err(
                    err_at(
                      "\{where_}.contract",
                      "'\{contract}' must be a safe path relative to suite/",
                    ),
                  )
                }
                let expected = "drivers/\{surface}/\{feature}.md"
                if contract != expected {
                  return Err(
                    err_at(
                      "\{where_}.contract",
                      "'\{contract}' must be '\{expected}'",
                    ),
                  )
                }
                drivers.push(DriverEntry::{ surface, feature, contract, })
              }
              other =>
                return Err(
                  err_at(
                    where_,
                    "must be an object, found \{json_type_name(other)}",
                  ),
                )
            }
          }
        Some(other) =>
          return Err(
            err_at(
              "drivers",
              "must be an array, found \{json_type_name(other)}",
            ),
          )
        None => return Err(err_at("", "missing required key 'drivers'"))
      }
      // cases registry.
      let seen_ids : Array[String] = []
      match obj_get(root, "cases") {
        Some(Json::Array(items)) =>
          for i, item in items {
            let where_ = "cases[\{i}]"
            match item {
              Json::Object(_) => {
                match unknown_key(item, ["id", "path"]) {
                  Some(k) =>
                    return Err(err_at(where_, "has unknown key '\{k}'"))
                  None => ()
                }
                let id = match obj_get(item, "id") {
                  Some(v) =>
                    match as_string(v) {
                      Some(s) => s
                      None =>
                        return Err(err_at("\{where_}.id", "must be a string"))
                    }
                  None =>
                    return Err(err_at(where_, "missing required key 'id'"))
                }
                if contains_string(seen_ids, id) {
                  return Err(
                    err_at(where_, "duplicate case id '\{id}' in the registry"),
                  )
                }
                seen_ids.push(id)
                let path = match obj_get(item, "path") {
                  Some(v) =>
                    match as_string(v) {
                      Some(s) => s
                      None =>
                        return Err(err_at("\{where_}.path", "must be a string"))
                    }
                  None =>
                    return Err(err_at(where_, "missing required key 'path'"))
                }
                match decompose_case_id(id) {
                  Ok((surface, feature, scenario)) => {
                    let expected = "cases/\{surface}/\{feature}/\{scenario}"
                    if path != expected {
                      return Err(
                        err_at(
                          "\{where_}.path",
                          "'\{path}' must equal the id-derived path '\{expected}'",
                        ),
                      )
                    }
                  }
                  Err(msg) => return Err(err_at(where_, msg))
                }
                if !safe_rel_path(path) {
                  return Err(
                    err_at(
                      "\{where_}.path",
                      "'\{path}' escapes the suite or is not a safe relative path",
                    ),
                  )
                }
                cases.push(CaseEntry::{ id, path, })
              }
              other =>
                return Err(
                  err_at(
                    where_,
                    "must be an object, found \{json_type_name(other)}",
                  ),
                )
            }
          }
        Some(other) =>
          return Err(
            err_at("cases", "must be an array, found \{json_type_name(other)}"),
          )
        None => return Err(err_at("", "missing required key 'cases'"))
      }
    }
    other =>
      return Err(
        err_at("", "root must be an object, found \{json_type_name(other)}"),
      )
  }
  Ok(SuiteManifest::{
    schema: suite_schema_const,
    suite_version,
    case_schema: case_schema_const,
    surfaces: surface_names,
    comparators: comparator_names,
    drivers,
    cases,
    suite_digest,
  })
}

///|
fn contains_string(arr : Array[String], s : String) -> Bool {
  for item in arr {
    if item == s {
      return true
    }
  }
  false
}

///|
/// Derive the case directory path (relative to suite/) from a case id.
pub fn case_dir_of(id : String) -> Result[String, String] {
  match decompose_case_id(id) {
    Ok((surface, feature, scenario)) =>
      Ok("cases/\{surface}/\{feature}/\{scenario}")
    Err(e) => Err(e)
  }
}
