/// nop-compat runner core — JSON Pointer resolution (RFC 6901 subset) and
/// evaluation of the eight frozen declarative assertion types (owner §5).

///|
/// Outcome of pointer resolution: `Found` (including an explicit JSON null)
/// vs `Missing` — null and missing are never conflated.
// Eq/Debug drive test assertions on resolution results.
#derive(Eq, Debug)
pub(all) enum PointerResolve {
  Found(Json)
  Missing
}

///|
/// Split a JSON Pointer into decoded reference tokens (~0 → '~', ~1 → '/').
/// Err on pointers that are not valid RFC 6901 (must be "" or start with '/',
/// no '~' not followed by 0/1).
pub fn resolve_pointer_tokens(
  pointer : String,
) -> Result[Array[String], String] {
  let tokens : Array[String] = []
  if pointer.length() == 0 {
    return Ok(tokens)
  }
  if pointer.get_char(0) != Some('/') {
    return Err("JSON Pointer must be empty or start with '/'")
  }
  let mut i = 1
  let mut cur = StringBuilder()
  while i < pointer.length() {
    match pointer.get_char(i) {
      Some('/') => {
        tokens.push(cur.to_string())
        cur = StringBuilder()
        i = i + 1
      }
      Some('~') => {
        if i + 1 >= pointer.length() {
          return Err("invalid '~' escape at end of JSON Pointer")
        }
        match pointer.get_char(i + 1) {
          Some('0') => {
            cur.write_char('~')
            i = i + 2
          }
          Some('1') => {
            cur.write_char('/')
            i = i + 2
          }
          _ => return Err("invalid '~' escape (only ~0 and ~1 are allowed)")
        }
      }
      Some(c) => {
        cur.write_char(c)
        i = i + 1
      }
      None => break
    }
  }
  tokens.push(cur.to_string())
  Ok(tokens)
}

///|
/// Resolve a JSON Pointer against a JSON value. Per RFC 6901: "" is the
/// whole document; object members are addressed by (decoded) name; array
/// elements by decimal index ("0" allowed, no leading zeros, strictly within
/// bounds — the '-' "append" token is not part of this read-only subset).
pub fn resolve_pointer(
  root : Json,
  pointer : String,
) -> Result[PointerResolve, String] {
  let tokens = match resolve_pointer_tokens(pointer) {
    Ok(t) => t
    Err(e) => return Err(e)
  }
  let mut cur = root
  for token in tokens {
    match cur {
      Json::Object(m) =>
        match m.get(token) {
          Some(v) => cur = v
          None => return Ok(Missing)
        }
      Json::Array(items) => {
        if token.length() == 0 {
          return Ok(Missing)
        }
        for j in 0..<token.length() {
          match token.get_char(j) {
            Some(c) => if !is_digit(c) { return Ok(Missing) }
            None => ()
          }
        }
        if token.length() > 1 && token.get_char(0) == Some('0') {
          return Ok(Missing)
        }
        let mut idx = 0
        for j in 0..<token.length() {
          match token.get_char(j) {
            Some(c) => idx = idx * 10 + (c.to_int() - 48)
            None => ()
          }
        }
        if idx >= items.length() {
          return Ok(Missing)
        }
        cur = items[idx]
      }
      _ => return Ok(Missing)
    }
  }
  Ok(Found(cur))
}

///|
/// Status of a single assertion evaluation: `Passed` / `Failed` (evaluated
/// and not satisfied) vs `Err` (the output shape makes the assertion
/// non-evaluable — e.g. pointer target is an array for array-length).
pub(all) enum AssertionOutcome {
  Passed
  Failed
  NotEvaluable
}

///|
fn as_bool(b : Bool) -> AssertionOutcome {
  if b {
    Passed
  } else {
    Failed
  }
}

///|
/// Error code of a step output: `code` member, or `code` inside an `error`
/// envelope member.
// (evaluation goes through error_code_of_output; see below)

///|
/// Evaluate one assertion against a step output JSON value.
/// Ok(Passed/Failed) = evaluated verdict; Err = non-evaluable output shape.
pub fn eval_assertion(
  a : Assertion,
  output : Json,
) -> Result[AssertionOutcome, String] {
  match a {
    HttpStatus(expected) =>
      match status_of_output(output) {
        Ok(got) => Ok(as_bool(got == expected))
        Err(e) => Err(e)
      }
    JsonPointerEquals(pointer, expected) =>
      match resolve_pointer(output, pointer) {
        Err(e) => Err(e)
        Ok(Missing) => Ok(Failed)
        Ok(Found(actual)) =>
          match json_normalized(actual, expected) {
            Ok(eq) => Ok(as_bool(eq))
            Err(e) => Err(e)
          }
      }
    PointerExists(pointer) =>
      match resolve_pointer(output, pointer) {
        Err(e) => Err(e)
        Ok(Missing) => Ok(Failed)
        Ok(Found(_)) => Ok(Passed)
      }
    PointerAbsent(pointer) =>
      match resolve_pointer(output, pointer) {
        Err(e) => Err(e)
        Ok(Missing) => Ok(Passed)
        Ok(Found(_)) => Ok(Failed)
      }
    ErrorCode(expected) => {
      let candidate = error_code_of_output(output)
      match candidate {
        Ok(actual) => Ok(as_bool(actual == expected))
        Err(e) => Err(e)
      }
    }
    ArrayLength(pointer, expected) =>
      match resolve_pointer(output, pointer) {
        Err(e) => Err(e)
        Ok(Missing) => Ok(Failed)
        Ok(Found(actual)) =>
          match array_len(actual) {
            Some(n) => Ok(as_bool(n == expected))
            None =>
              Err(
                "array-length target at '\{pointer}' is \{json_type_name(actual)}, not an array",
              )
          }
      }
    UnorderedSetEquals(pointer, expected) =>
      match resolve_pointer(output, pointer) {
        Err(e) => Err(e)
        Ok(Missing) => Ok(Failed)
        Ok(Found(Json::Array(actual))) => {
          if actual.length() != expected.length() {
            return Ok(Failed)
          }
          // greedy bijective matching, each actual element consumed once
          let used : Array[Bool] = []
          for _i in 0..<actual.length() {
            used.push(false)
          }
          for want in expected {
            let mut matched = false
            for j in 0..<actual.length() {
              if used[j] {
                continue
              }
              let eq = match json_normalized(want, actual[j]) {
                Ok(v) => v
                Err(e) => return Err(e)
              }
              if eq {
                used[j] = true
                matched = true
                break
              }
            }
            if !matched {
              return Ok(Failed)
            }
          }
          Ok(Passed)
        }
        Ok(Found(actual)) =>
          Err(
            "unordered-set-equals target at '\{pointer}' is \{json_type_name(actual)}, not an array",
          )
      }
    NumericClose(pointer, value, absolute, ulp, relative) => {
      let actual = match resolve_pointer(output, pointer) {
        Err(e) => return Err(e)
        Ok(Missing) => return Ok(Failed)
        Ok(Found(v)) => v
      }
      let lex_a = match json_number_lexeme(actual) {
        Ok(s) => s
        Err(_) =>
          return Err(
            "numeric-close target at '\{pointer}' is \{json_type_name(actual)}, not a number",
          )
      }
      let lex_b = match json_number_lexeme(value) {
        Ok(s) => s
        Err(e) => return Err(e)
      }
      match numeric_close(lex_a, lex_b, absolute, ulp, relative) {
        Ok(eq) => Ok(as_bool(eq))
        Err(e) => Err(e)
      }
    }
  }
}

///|
fn status_of_output(output : Json) -> Result[Int32, String] {
  let j = match output {
    Json::Number(_, ..) => Some(output)
    Json::Object(_) => obj_get(output, "status")
    _ => None
  }
  match j {
    Some(v) => int_of_number(v)
    None => Err("no status found in step output")
  }
}

///|
fn error_code_of_output(output : Json) -> Result[String, String] {
  let candidate : Json? = match output {
    Json::Object(_) =>
      match obj_get(output, "code") {
        Some(v) => Some(v)
        None =>
          match obj_get(output, "error") {
            Some(Json::Object(m)) => m.get("code")
            _ => None
          }
      }
    _ => None
  }
  match candidate {
    Some(Json::String(s)) => Ok(s)
    _ => Err("no error code found in step output")
  }
}

///|
/// Evaluate all assertions: first error wins; all must pass.
pub fn eval_assertions(
  list : Array[Assertion],
  output : Json,
) -> Result[AssertionOutcome, String] {
  for a in list {
    match eval_assertion(a, output) {
      Ok(Passed) => ()
      Ok(other) => return Ok(other)
      Err(e) => return Err(e)
    }
  }
  Ok(Passed)
}
