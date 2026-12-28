/// Canonical JSON value + serializer for the GraphIR fingerprint hash face.
/// Upstream serializes hashFace via JsonTool with TreeMap key order (GraphIR
/// canonical form); here object keys are sorted at serialization time so the
/// canonical result is byte-identical regardless of construction order.

///|
pub(all) enum Jv {
  JNull
  JBool(Bool)
  JInt(Int64)
  JStr(String)
  JArr(Array[Jv])
  JObj(Map[String, Jv])
}

///|
fn escape_json_string(s : String) -> String {
  let buf = StringBuilder()
  buf.write_char('"')
  for ch in s {
    match ch {
      '"' => buf.write_string("\\\"")
      '\\' => buf.write_string("\\\\")
      '\n' => buf.write_string("\\n")
      '\r' => buf.write_string("\\r")
      '\t' => buf.write_string("\\t")
      c => {
        let code = c.to_int()
        if code < 32 {
          buf.write_string("\\u")
          let hex = "0123456789abcdef"
          buf.write_char(
            Int32::unsafe_to_char(code_at(hex, (code >> 12) & 0xF)),
          )
          buf.write_char(Int32::unsafe_to_char(code_at(hex, (code >> 8) & 0xF)))
          buf.write_char(Int32::unsafe_to_char(code_at(hex, (code >> 4) & 0xF)))
          buf.write_char(Int32::unsafe_to_char(code_at(hex, code & 0xF)))
        } else {
          buf.write_char(c)
        }
      }
    }
  }
  buf.write_char('"')
  buf.to_string()
}

///|
/// Canonical serialization: object keys sorted lexicographically, no
/// insignificant whitespace (upstream TreeMap-canonical form).
pub fn Jv::canonical_json(self : Jv) -> String {
  let buf = StringBuilder()
  let mut sep = ""
  match self {
    JNull => buf.write_string("null")
    JBool(true) => buf.write_string("true")
    JBool(false) => buf.write_string("false")
    JInt(n) => buf.write_string(n.to_string())
    JStr(s) => buf.write_string(escape_json_string(s))
    JArr(items) => {
      buf.write_char('[')
      for i, item in items {
        if i > 0 {
          buf.write_char(',')
        }
        buf.write_string(item.canonical_json())
      }
      buf.write_char(']')
    }
    JObj(entries) => {
      buf.write_char('{')
      let keys : Array[String] = []
      for k, _ in entries {
        keys.push(k)
      }
      sort_strs(keys)
      for k in keys {
        buf.write_string(sep)
        sep = ","
        buf.write_string(escape_json_string(k))
        buf.write_char(':')
        buf.write_string(entries.get(k).unwrap_or(JNull).canonical_json())
      }
      buf.write_char('}')
    }
  }
  buf.to_string()
}

///|
/// Recursive canonicalization: maps are rebuilt with sorted key iteration
/// order (idempotent re-sort under the canonical serializer), lists keep
/// order and canonicalize elements (upstream GraphIRFingerprint.canonicalize).
pub fn Jv::canonicalize(self : Jv) -> Jv {
  match self {
    JObj(entries) => {
      let keys : Array[String] = []
      for k, _ in entries {
        keys.push(k)
      }
      sort_strs(keys)
      let out : Array[(String, Jv)] = []
      for k in keys {
        out.push((k, entries.get(k).unwrap_or(JNull).canonicalize()))
      }
      JObj(Map(out))
    }
    JArr(items) => {
      let out : Array[Jv] = []
      for item in items {
        out.push(item.canonicalize())
      }
      JArr(out)
    }
    other => other
  }
}
