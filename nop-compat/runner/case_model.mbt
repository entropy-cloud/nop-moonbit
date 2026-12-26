/// nop-compat runner core — case.json (nop-compat-case/1) parsing + validation.
///
/// Format owner: nop-compat/suite/schema/case-1.json (WI2-frozen) and
/// docs/architecture/nop-compat-suite.md §4/§5. Path values must stay inside
/// the case directory; the assertion vocabulary is the frozen eight types.

///|
pub(all) struct Binding {
  step : String
  pointer : String
}

///|
pub(all) struct StepInput {
  root : String?
  entry : String?
  params : Json?
}

///|
pub(all) struct ExpectedSpec {
  file : String
  comparator : String
}

///|
/// Closed vocabulary of the eight frozen assertion types with their frozen
/// parameter shapes. Numeric-close carries its declared tolerances; at least
/// one of absolute/ulp/relative must be present (validated at parse time).
pub(all) enum Assertion {
  HttpStatus(Int32)
  JsonPointerEquals(String, Json)
  PointerExists(String)
  PointerAbsent(String)
  ErrorCode(String)
  ArrayLength(String, Int32)
  UnorderedSetEquals(String, Array[Json])
  NumericClose(String, Json, Double?, Int32?, Double?)
}

///|
pub(all) struct Step {
  id : String
  action : String
  input : StepInput?
  expected : ExpectedSpec
  assertions : Array[Assertion]
  code_checks : Array[String]
  bindings : Map[String, Binding]
}

///|
pub(all) struct CaseManifest {
  id : String
  title : String
  surface : String
  feature : String
  scenario : String
  steps : Array[Step]
  /// WI9 profile.excludePointers: pointers removed from BOTH comparison
  /// sides before json-normalized (empty when the case declares no profile).
  exclude_pointers : Array[String]
}

///|
let assertion_types : Array[String] = [
  "http-status", "json-pointer-equals", "exists", "absent", "error-code", "array-length",
  "unordered-set-equals", "numeric-close",
]

///|
fn is_valid_pointer(pointer : String) -> Bool {
  match resolve_pointer_tokens(pointer) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn err_case(where_ : String, msg : String) -> String {
  "case.json:\{where_}: \{msg}"
}

///|
fn parse_assertion(item : Json, where_ : String) -> Result[Assertion, String] {
  match item {
    Json::Object(_) => {
      let type_ = match obj_get(item, "type") {
        Some(v) =>
          match as_string(v) {
            Some(s) => s
            None => return Err(err_case(where_, "'type' must be a string"))
          }
        None => return Err(err_case(where_, "missing required key 'type'"))
      }
      if !contains_string(assertion_types, type_) {
        return Err(
          err_case(
            where_,
            "assertion type '\{type_}' is outside the frozen vocabulary",
          ),
        )
      }
      let allowed : Array[String] = match type_ {
        "http-status" | "error-code" => ["type", "value"]
        "json-pointer-equals" => ["type", "pointer", "value"]
        "exists" | "absent" => ["type", "pointer"]
        "array-length" | "unordered-set-equals" => ["type", "pointer", "value"]
        _ => ["type", "pointer", "value", "absolute", "ulp", "relative"]
      }
      match unknown_key(item, allowed) {
        Some(k) =>
          return Err(
            err_case(where_, "has unknown key '\{k}' for type '\{type_}'"),
          )
        None => ()
      }
      let pointer = match obj_get(item, "pointer") {
        Some(v) =>
          match as_string(v) {
            Some(p) => {
              if !is_valid_pointer(p) {
                return Err(
                  err_case(
                    "\{where_}.pointer",
                    "'\{p}' is not a valid RFC 6901 JSON Pointer",
                  ),
                )
              }
              p
            }
            None =>
              return Err(err_case("\{where_}.pointer", "must be a string"))
          }
        None => ""
      }
      match type_ {
        "http-status" => {
          let value = match obj_get(item, "value") {
            Some(v) => v
            None => return Err(err_case(where_, "missing required key 'value'"))
          }
          match int_of_number(value) {
            Ok(n) =>
              if n < 100 || n > 599 {
                Err(
                  err_case(
                    "\{where_}.value",
                    "'\{n}' must be an HTTP status in 100..599",
                  ),
                )
              } else {
                Ok(Assertion::HttpStatus(n))
              }
            Err(e) => Err(err_case("\{where_}.value", e))
          }
        }
        "json-pointer-equals" => {
          let value = match obj_get(item, "value") {
            Some(v) => v
            None => return Err(err_case(where_, "missing required key 'value'"))
          }
          Ok(Assertion::JsonPointerEquals(pointer, value))
        }
        "exists" => Ok(Assertion::PointerExists(pointer))
        "absent" => Ok(Assertion::PointerAbsent(pointer))
        "error-code" => {
          let value = match obj_get(item, "value") {
            Some(v) => v
            None => return Err(err_case(where_, "missing required key 'value'"))
          }
          match as_string(value) {
            Some(s) =>
              if s.length() == 0 {
                Err(err_case("\{where_}.value", "must be a non-empty string"))
              } else {
                Ok(Assertion::ErrorCode(s))
              }
            None => Err(err_case("\{where_}.value", "must be a string"))
          }
        }
        "array-length" => {
          let value = match obj_get(item, "value") {
            Some(v) => v
            None => return Err(err_case(where_, "missing required key 'value'"))
          }
          match int_of_number(value) {
            Ok(n) =>
              if n < 0 {
                Err(err_case("\{where_}.value", "'\{n}' must be >= 0"))
              } else {
                Ok(Assertion::ArrayLength(pointer, n))
              }
            Err(e) => Err(err_case("\{where_}.value", e))
          }
        }
        "unordered-set-equals" => {
          let value = match obj_get(item, "value") {
            Some(v) => v
            None => return Err(err_case(where_, "missing required key 'value'"))
          }
          match value {
            Json::Array(items) =>
              Ok(Assertion::UnorderedSetEquals(pointer, items))
            other =>
              Err(
                err_case(
                  "\{where_}.value",
                  "must be an array, found \{json_type_name(other)}",
                ),
              )
          }
        }
        _ => {
          // numeric-close
          let value = match obj_get(item, "value") {
            Some(v) => v
            None => return Err(err_case(where_, "missing required key 'value'"))
          }
          match value {
            Json::Number(_, ..) => ()
            other =>
              return Err(
                err_case(
                  "\{where_}.value",
                  "must be a number, found \{json_type_name(other)}",
                ),
              )
          }
          let absolute : Double? = match obj_get(item, "absolute") {
            Some(Json::Number(d, ..)) =>
              if d > 0.0 {
                Some(d)
              } else {
                return Err(err_case("\{where_}.absolute", "must be > 0"))
              }
            Some(other) =>
              return Err(
                err_case(
                  "\{where_}.absolute",
                  "must be a number, found \{json_type_name(other)}",
                ),
              )
            None => None
          }
          let ulp : Int32? = match obj_get(item, "ulp") {
            Some(v) =>
              match int_of_number(v) {
                Ok(n) =>
                  if n < 1 {
                    return Err(err_case("\{where_}.ulp", "must be >= 1"))
                  } else {
                    Some(n)
                  }
                Err(e) => return Err(err_case("\{where_}.ulp", e))
              }
            None => None
          }
          let relative : Double? = match obj_get(item, "relative") {
            Some(Json::Number(d, ..)) =>
              if d > 0.0 {
                Some(d)
              } else {
                return Err(err_case("\{where_}.relative", "must be > 0"))
              }
            Some(other) =>
              return Err(
                err_case(
                  "\{where_}.relative",
                  "must be a number, found \{json_type_name(other)}",
                ),
              )
            None => None
          }
          if absolute is None && ulp is None && relative is None {
            return Err(
              err_case(
                where_, "numeric-close requires at least one of absolute/ulp/relative",
              ),
            )
          }
          Ok(Assertion::NumericClose(pointer, value, absolute, ulp, relative))
        }
      }
    }
    other =>
      Err(
        err_case(
          where_,
          "assertion must be an object, found \{json_type_name(other)}",
        ),
      )
  }
}

///|
/// Parse + validate a case.json document (nop-compat-case/1).
pub fn parse_case(text : String) -> Result[CaseManifest, String] {
  let root : Json = @json.parse(text, preserve_number_repr=true) catch {
    e => return Err("case.json: JSON parse failed: \{e}")
  }
  match root {
    Json::Object(_) => ()
    other =>
      return Err(
        err_case("", "root must be an object, found \{json_type_name(other)}"),
      )
  }
  match
    unknown_key(root, [
      "schema", "id", "title", "surface", "feature", "scenario", "steps", "profile",
    ]) {
    Some(k) => return Err(err_case("", "root has unknown key '\{k}'"))
    None => ()
  }
  match obj_get(root, "schema") {
    Some(v) =>
      match as_string(v) {
        Some(s) =>
          if s != case_schema_const {
            return Err(
              err_case("schema", "must be \"nop-compat-case/1\", found '\{s}'"),
            )
          }
        None => return Err(err_case("schema", "must be a string"))
      }
    None => return Err(err_case("", "missing required key 'schema'"))
  }
  let id = match obj_get(root, "id") {
    Some(v) =>
      match as_string(v) {
        Some(s) => s
        None => return Err(err_case("id", "must be a string"))
      }
    None => return Err(err_case("", "missing required key 'id'"))
  }
  // WI9: optional case profile. The runner cannot perform the login binding
  // (no http capability yet), so profile.login is validated structurally and
  // carried nowhere; profile.excludePointers is the compare-side contract.
  let exclude_pointers : Array[String] = []
  match obj_get(root, "profile") {
    Some(v) =>
      match v {
        Json::Object(_) => {
          match unknown_key(v, ["login", "excludePointers", "config"]) {
            Some(k) => return Err(err_case("profile", "has unknown key '\{k}'"))
            None => ()
          }
          match obj_get(v, "config") {
            Some(cv) =>
              match cv {
                Json::Object(_) => {
                  match
                    unknown_key(cv, ["group", "sysProps", "env", "bootOutcome"]) {
                    Some(k) =>
                      return Err(
                        err_case("profile.config", "has unknown key '\{k}'"),
                      )
                    None => ()
                  }
                  match obj_get(cv, "group") {
                    Some(gv) =>
                      match gv {
                        Json::String(g) =>
                          if g.length() == 0 {
                            return Err(
                              err_case(
                                "profile.config.group", "must be a non-empty string",
                              ),
                            )
                          }
                        _ =>
                          return Err(
                            err_case("profile.config.group", "must be a string"),
                          )
                      }
                    None =>
                      return Err(
                        err_case(
                          "profile.config", "missing required key 'group'",
                        ),
                      )
                  }
                  for map_key in ["sysProps", "env"] {
                    match obj_get(cv, map_key) {
                      Some(mv) =>
                        match mv {
                          Json::Object(map_) => {
                            let mut count = 0
                            for _k, _val in map_ {
                              count = count + 1
                              match _val {
                                Json::String(_) => ()
                                _ =>
                                  return Err(
                                    err_case(
                                      "profile.config.\{map_key}",
                                      "must map string keys to string values",
                                    ),
                                  )
                              }
                            }
                            if count == 0 {
                              return Err(
                                err_case(
                                  "profile.config.\{map_key}",
                                  "must not be empty (omit the field instead)",
                                ),
                              )
                            }
                          }
                          _ =>
                            return Err(
                              err_case(
                                "profile.config.\{map_key}",
                                "must be an object of string values",
                              ),
                            )
                        }
                      None => ()
                    }
                  }
                  match obj_get(cv, "bootOutcome") {
                    Some(ov) =>
                      match ov {
                        Json::String(o) =>
                          if o != "ready" && o != "boot-fail" {
                            return Err(
                              err_case(
                                "profile.config.bootOutcome", "must be \"ready\" or \"boot-fail\"",
                              ),
                            )
                          }
                        _ =>
                          return Err(
                            err_case(
                              "profile.config.bootOutcome", "must be a string",
                            ),
                          )
                      }
                    None => ()
                  }
                }
                _ => return Err(err_case("profile.config", "must be an object"))
              }
            None => ()
          }
          match obj_get(v, "login") {
            Some(lv) =>
              match lv {
                Json::Object(login) => {
                  match
                    unknown_key(lv, [
                      "userField", "passwordField", "endpoint", "tokenPointer",
                    ]) {
                    Some(k) =>
                      return Err(
                        err_case("profile.login", "has unknown key '\{k}'"),
                      )
                    None => ()
                  }
                  for k, val in login {
                    match val {
                      Json::String(s) =>
                        if s.length() == 0 {
                          return Err(
                            err_case(
                              "profile.login.\{k}",
                              "must be a non-empty string",
                            ),
                          )
                        }
                      _ =>
                        return Err(
                          err_case(
                            "profile.login.\{k}",
                            "must be a non-empty string",
                          ),
                        )
                    }
                  }
                }
                _ => return Err(err_case("profile.login", "must be an object"))
              }
            None => ()
          }
          match obj_get(v, "excludePointers") {
            Some(pv) =>
              match pv {
                Json::Array(items) => {
                  if items.length() == 0 {
                    return Err(
                      err_case(
                        "profile.excludePointers", "must not be empty (omit the field instead)",
                      ),
                    )
                  }
                  for i, item in items {
                    let where_ = "profile.excludePointers[\{i}]"
                    match item {
                      Json::String(p) => {
                        if resolve_pointer_tokens(p) is Err(_) {
                          return Err(
                            err_case(
                              where_,
                              "'\{p}' is not a valid RFC 6901 JSON Pointer",
                            ),
                          )
                        }
                        exclude_pointers.push(p)
                      }
                      _ =>
                        return Err(
                          err_case(where_, "must be a JSON Pointer string"),
                        )
                    }
                  }
                }
                _ =>
                  return Err(
                    err_case(
                      "profile.excludePointers", "must be an array of JSON Pointer strings",
                    ),
                  )
              }
            None => ()
          }
        }
        _ => return Err(err_case("profile", "must be an object"))
      }
    None => ()
  }
  let (id_surface, id_feature, id_scenario) = match decompose_case_id(id) {
    Ok(parts) => parts
    Err(e) => return Err(err_case("id", e))
  }
  let title = match obj_get(root, "title") {
    Some(v) =>
      match as_string(v) {
        Some(s) =>
          if s.length() == 0 {
            return Err(err_case("title", "must be a non-empty string"))
          } else {
            s
          }
        None => return Err(err_case("title", "must be a string"))
      }
    None => return Err(err_case("", "missing required key 'title'"))
  }
  let surface = match obj_get(root, "surface") {
    Some(v) =>
      match as_string(v) {
        Some(s) =>
          if !is_surface(s) {
            return Err(
              err_case("surface", "'\{s}' is outside the frozen surface enum"),
            )
          } else {
            s
          }
        None => return Err(err_case("surface", "must be a string"))
      }
    None => return Err(err_case("", "missing required key 'surface'"))
  }
  let feature = match obj_get(root, "feature") {
    Some(v) =>
      match as_string(v) {
        Some(s) =>
          if !valid_feature(s) {
            return Err(err_case("feature", "'\{s}' has an invalid shape"))
          } else {
            s
          }
        None => return Err(err_case("feature", "must be a string"))
      }
    None => return Err(err_case("", "missing required key 'feature'"))
  }
  let scenario = match obj_get(root, "scenario") {
    Some(v) =>
      match as_string(v) {
        Some(s) =>
          if !valid_kebab(s) {
            return Err(
              err_case("scenario", "'\{s}' must be lowercase kebab-case"),
            )
          } else {
            s
          }
        None => return Err(err_case("scenario", "must be a string"))
      }
    None => return Err(err_case("", "missing required key 'scenario'"))
  }
  if id_surface != surface || id_feature != feature || id_scenario != scenario {
    return Err(
      err_case(
        "id",
        "id '\{id}' is inconsistent with surface/feature/scenario '\{surface}/\{feature}/\{scenario}'",
      ),
    )
  }
  let steps : Array[Step] = []
  let seen_step_ids : Array[String] = []
  match obj_get(root, "steps") {
    Some(Json::Array(items)) => {
      if items.length() == 0 {
        return Err(err_case("steps", "must contain at least one step"))
      }
      for i, item in items {
        let where_ = "steps[\{i}]"
        match item {
          Json::Object(_) => {
            match
              unknown_key(item, [
                "id", "action", "input", "expected", "assertions", "codeChecks",
                "bindings",
              ]) {
              Some(k) => return Err(err_case(where_, "has unknown key '\{k}'"))
              None => ()
            }
            let step_id = match obj_get(item, "id") {
              Some(v) =>
                match as_string(v) {
                  Some(s) =>
                    if !valid_kebab(s) {
                      return Err(
                        err_case(
                          "\{where_}.id",
                          "'\{s}' must be lowercase kebab-case",
                        ),
                      )
                    } else if contains_string(seen_step_ids, s) {
                      return Err(err_case(where_, "duplicate step id '\{s}'"))
                    } else {
                      s
                    }
                  None =>
                    return Err(err_case("\{where_}.id", "must be a string"))
                }
              None => return Err(err_case(where_, "missing required key 'id'"))
            }
            let action = match obj_get(item, "action") {
              Some(v) =>
                match as_string(v) {
                  Some(s) =>
                    if !valid_action(s) {
                      return Err(
                        err_case(
                          "\{where_}.action",
                          "'\{s}' must be a dotted lowercase external action name",
                        ),
                      )
                    } else {
                      s
                    }
                  None =>
                    return Err(err_case("\{where_}.action", "must be a string"))
                }
              None =>
                return Err(err_case(where_, "missing required key 'action'"))
            }
            // input
            let input : StepInput? = match obj_get(item, "input") {
              Some(v) =>
                match v {
                  Json::Object(_) => {
                    match unknown_key(v, ["root", "entry", "params"]) {
                      Some(k) =>
                        return Err(
                          err_case("\{where_}.input", "has unknown key '\{k}'"),
                        )
                      None => ()
                    }
                    let root_ : String? = match obj_get(v, "root") {
                      Some(r) =>
                        match as_string(r) {
                          Some(s) => {
                            if !safe_rel_path(s) {
                              return Err(
                                err_case(
                                  "\{where_}.input.root",
                                  "'\{s}' escapes the case directory or is not a safe relative path",
                                ),
                              )
                            }
                            Some(s)
                          }
                          None =>
                            return Err(
                              err_case(
                                "\{where_}.input.root",
                                "must be a string",
                              ),
                            )
                        }
                      None => None
                    }
                    let entry : String? = match obj_get(v, "entry") {
                      Some(e) =>
                        match as_string(e) {
                          Some(s) => {
                            if !safe_rel_path(s) {
                              return Err(
                                err_case(
                                  "\{where_}.input.entry",
                                  "'\{s}' escapes the case directory or is not a safe relative path",
                                ),
                              )
                            }
                            Some(s)
                          }
                          None =>
                            return Err(
                              err_case(
                                "\{where_}.input.entry",
                                "must be a string",
                              ),
                            )
                        }
                      None => None
                    }
                    let params : Json? = match obj_get(v, "params") {
                      Some(p) =>
                        match p {
                          Json::Object(_) => Some(p)
                          other =>
                            return Err(
                              err_case(
                                "\{where_}.input.params",
                                "must be an object, found \{json_type_name(other)}",
                              ),
                            )
                        }
                      None => None
                    }
                    Some(StepInput::{ root: root_, entry, params, })
                  }
                  other =>
                    return Err(
                      err_case(
                        "\{where_}.input",
                        "must be an object, found \{json_type_name(other)}",
                      ),
                    )
                }
              None => None
            }
            // expected (required)
            let expected = match obj_get(item, "expected") {
              Some(v) =>
                match v {
                  Json::Object(_) => {
                    match unknown_key(v, ["file", "comparator"]) {
                      Some(k) =>
                        return Err(
                          err_case(
                            "\{where_}.expected",
                            "has unknown key '\{k}'",
                          ),
                        )
                      None => ()
                    }
                    let file = match obj_get(v, "file") {
                      Some(f) =>
                        match as_string(f) {
                          Some(s) =>
                            if !safe_rel_path(s) {
                              return Err(
                                err_case(
                                  "\{where_}.expected.file",
                                  "'\{s}' escapes the case directory or is not a safe relative path",
                                ),
                              )
                            } else {
                              s
                            }
                          None =>
                            return Err(
                              err_case(
                                "\{where_}.expected.file",
                                "must be a string",
                              ),
                            )
                        }
                      None =>
                        return Err(
                          err_case(
                            where_, "missing required key 'expected.file'",
                          ),
                        )
                    }
                    let comparator = match obj_get(v, "comparator") {
                      Some(c) =>
                        match as_string(c) {
                          Some(s) =>
                            if !is_comparator(s) {
                              return Err(
                                err_case(
                                  "\{where_}.expected.comparator",
                                  "'\{s}' is outside the frozen comparator set",
                                ),
                              )
                            } else {
                              s
                            }
                          None =>
                            return Err(
                              err_case(
                                "\{where_}.expected.comparator",
                                "must be a string",
                              ),
                            )
                        }
                      None =>
                        return Err(
                          err_case(
                            where_, "missing required key 'expected.comparator'",
                          ),
                        )
                    }
                    ExpectedSpec::{ file, comparator, }
                  }
                  other =>
                    return Err(
                      err_case(
                        "\{where_}.expected",
                        "must be an object, found \{json_type_name(other)}",
                      ),
                    )
                }
              None =>
                return Err(err_case(where_, "missing required key 'expected'"))
            }
            // assertions
            let assertions : Array[Assertion] = []
            match obj_get(item, "assertions") {
              Some(Json::Array(items2)) =>
                for j, a in items2 {
                  match parse_assertion(a, "\{where_}.assertions[\{j}]") {
                    Ok(parsed) => assertions.push(parsed)
                    Err(e) => return Err(e)
                  }
                }
              Some(other) =>
                return Err(
                  err_case(
                    "\{where_}.assertions",
                    "must be an array, found \{json_type_name(other)}",
                  ),
                )
              None => ()
            }
            // codeChecks
            let code_checks : Array[String] = []
            match obj_get(item, "codeChecks") {
              Some(Json::Array(items2)) =>
                for c in items2 {
                  match as_string(c) {
                    Some(s) => {
                      if !valid_check_id(s) {
                        return Err(
                          err_case(
                            "\{where_}.codeChecks",
                            "'\{s}' has an invalid id shape",
                          ),
                        )
                      }
                      code_checks.push(s)
                    }
                    None =>
                      return Err(
                        err_case(
                          "\{where_}.codeChecks",
                          "entries must be strings",
                        ),
                      )
                  }
                }
              Some(other) =>
                return Err(
                  err_case(
                    "\{where_}.codeChecks",
                    "must be an array, found \{json_type_name(other)}",
                  ),
                )
              None => ()
            }
            // bindings: keys name params entries; values reference strictly
            // earlier steps.
            let bindings : Map[String, Binding] = Map([])
            match obj_get(item, "bindings") {
              Some(Json::Object(m)) =>
                for key, v in m {
                  let bwhere = "\{where_}.bindings.\{key}"
                  match v {
                    Json::Object(_) => {
                      match unknown_key(v, ["step", "pointer"]) {
                        Some(k) =>
                          return Err(err_case(bwhere, "has unknown key '\{k}'"))
                        None => ()
                      }
                      let bstep = match obj_get(v, "step") {
                        Some(s) =>
                          match as_string(s) {
                            Some(x) => x
                            None =>
                              return Err(
                                err_case("\{bwhere}.step", "must be a string"),
                              )
                          }
                        None =>
                          return Err(
                            err_case(bwhere, "missing required key 'step'"),
                          )
                      }
                      if !contains_string(seen_step_ids, bstep) {
                        return Err(
                          err_case(
                            bwhere,
                            "references step '\{bstep}' which is not a strictly earlier step of this case",
                          ),
                        )
                      }
                      let bpointer = match obj_get(v, "pointer") {
                        Some(p) =>
                          match as_string(p) {
                            Some(x) => {
                              if !is_valid_pointer(x) {
                                return Err(
                                  err_case(
                                    "\{bwhere}.pointer",
                                    "'\{x}' is not a valid RFC 6901 JSON Pointer",
                                  ),
                                )
                              }
                              x
                            }
                            None =>
                              return Err(
                                err_case(
                                  "\{bwhere}.pointer",
                                  "must be a string",
                                ),
                              )
                          }
                        None =>
                          return Err(
                            err_case(bwhere, "missing required key 'pointer'"),
                          )
                      }
                      bindings[key] = Binding::{
                        step: bstep,
                        pointer: bpointer,
                      }
                    }
                    other =>
                      return Err(
                        err_case(
                          bwhere,
                          "must be an object, found \{json_type_name(other)}",
                        ),
                      )
                  }
                }
              Some(other) =>
                return Err(
                  err_case(
                    "\{where_}.bindings",
                    "must be an object, found \{json_type_name(other)}",
                  ),
                )
              None => ()
            }
            seen_step_ids.push(step_id)
            steps.push(Step::{
              id: step_id,
              action,
              input,
              expected,
              assertions,
              code_checks,
              bindings,
            })
          }
          other =>
            return Err(
              err_case(
                where_,
                "step must be an object, found \{json_type_name(other)}",
              ),
            )
        }
      }
    }
    Some(other) =>
      return Err(
        err_case("steps", "must be an array, found \{json_type_name(other)}"),
      )
    None => return Err(err_case("", "missing required key 'steps'"))
  }
  Ok(CaseManifest::{
    id,
    title,
    surface,
    feature,
    scenario,
    steps,
    exclude_pointers,
  })
}
