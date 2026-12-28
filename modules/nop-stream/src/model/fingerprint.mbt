/// GraphIRFingerprint — SHA-256(canonicalJson(hashFace)) over the structural
/// projection of the GraphIR (upstream core/model/graph/GraphIRFingerprint.java,
/// hash face version ir-fp-4).
/// Hashed: topology (node id/kind/parallelism flags/edges), keying, window
/// decls, state schemas (name/kind/keySchema/valueSchema — TTL excluded),
/// sink/source participant/commitProtocol/consistencyCapability + per-kind
/// structural param whitelist projection, CEP patterns (spec minus the "bean"
/// logical-ref key), join typed spec, sorted requirements.
/// NOT hashed: bean names & xpl sources, flow-control/deployment tuning,
/// lifecycle callbacks, addresses/credentials, state TTL.

///|
pub const HASH_FACE_VERSION : String = "ir-fp-4"

///|
/// Immutable fingerprint value: version + digest + projection original text
/// (+ the parsed face for structural diffing — MoonBit projection keeps the
/// parsed form instead of re-parsing the stored JSON).
pub(all) struct GraphIRFingerprint {
  hash_face_version : String
  digest : String
  hash_face_json : String
  face : Jv
}

///|
fn[T] arr_copy(a : Array[T]) -> Array[T] {
  let out : Array[T] = []
  for x in a {
    out.push(x)
  }
  out
}

///|
fn string_compare(a : String, b : String) -> Int32 {
  let la = a.char_length()
  let lb = b.char_length()
  let n = if la < lb { la } else { lb }
  for i in 0..<n {
    let ca = code_at(a, i)
    let cb = code_at(b, i)
    if ca != cb {
      return ca - cb
    }
  }
  la - lb
}

///|
fn str_or_null(v : String?) -> Jv {
  match v {
    Some(s) => JStr(s)
    None => JNull
  }
}

///|
fn int64_or_null(v : Int64?) -> Jv {
  match v {
    Some(x) => JInt(x)
    None => JNull
  }
}

///|
/// Minimal canonical-JSON reader for stored-face rebuild.
pub fn parse_jv(text : String) -> Jv? {
  let pos = [0]
  parse_value(text, pos)
}

///|
fn skip_ws(s : String, pos : Array[Int32]) -> Unit {
  while pos[0] < s.char_length() && code_at(s, pos[0]) == 32 {
    pos[0] = pos[0] + 1
  }
}

///|
fn parse_int_raw(raw : String) -> Int64? {
  if raw.is_empty() {
    return None
  }
  let mut i = 0
  let mut neg = false
  if code_at(raw, 0) == 45 {
    neg = true
    i = 1
  }
  if i >= raw.char_length() {
    return None
  }
  let mut acc : Int64 = 0
  while i < raw.char_length() {
    let c = code_at(raw, i)
    if c < 48 || c > 57 {
      return None
    }
    acc = acc * 10L + (c - 48).to_int64()
    i += 1
  }
  Some(if neg { -acc } else { acc })
}

///|
fn parse_value(s : String, pos : Array[Int32]) -> Jv? {
  skip_ws(s, pos)
  if pos[0] >= s.char_length() {
    return None
  }
  let c = code_at(s, pos[0])
  if c == 123 {
    // '{'
    return parse_obj(s, pos)
  }
  if c == 91 {
    // '['
    pos[0] += 1
    let items : Array[Jv] = []
    skip_ws(s, pos)
    if pos[0] < s.char_length() && code_at(s, pos[0]) == 93 {
      pos[0] += 1
      return Some(JArr(items))
    }
    while pos[0] < s.char_length() {
      match parse_value(s, pos) {
        Some(v) => items.push(v)
        None => return None
      }
      skip_ws(s, pos)
      if pos[0] < s.char_length() && code_at(s, pos[0]) == 44 {
        pos[0] += 1
        continue
      }
      break
    }
    skip_ws(s, pos)
    if pos[0] < s.char_length() && code_at(s, pos[0]) == 93 {
      pos[0] += 1
      return Some(JArr(items))
    }
    return None
  }
  if c == 34 {
    // '"'
    return parse_str(s, pos)
  }
  let start = pos[0]
  while pos[0] < s.char_length() {
    let cc = code_at(s, pos[0])
    if cc == 44 || cc == 125 || cc == 93 || cc == 32 {
      break
    }
    pos[0] += 1
  }
  let raw = substring_range(s, start, pos[0])
  if raw == "null" {
    return Some(JNull)
  }
  if raw == "true" {
    return Some(JBool(true))
  }
  if raw == "false" {
    return Some(JBool(false))
  }
  match parse_int_raw(raw) {
    Some(n) => Some(JInt(n))
    None => None
  }
}

///|
fn substring_range(s : String, start : Int32, end_ : Int32) -> String {
  let buf = StringBuilder()
  for i in start..<end_ {
    buf.write_char(Int32::unsafe_to_char(code_at(s, i)))
  }
  buf.to_string()
}

///|
fn parse_obj(s : String, pos : Array[Int32]) -> Jv? {
  pos[0] += 1
  let entries : Array[(String, Jv)] = []
  skip_ws(s, pos)
  if pos[0] < s.char_length() && code_at(s, pos[0]) == 125 {
    pos[0] += 1
    return Some(JObj(Map(entries)))
  }
  while pos[0] < s.char_length() {
    skip_ws(s, pos)
    let key = match parse_str(s, pos) {
      Some(JStr(k)) => k
      _ => return None
    }
    skip_ws(s, pos)
    if pos[0] >= s.char_length() || code_at(s, pos[0]) != 58 {
      return None
    }
    pos[0] += 1
    match parse_value(s, pos) {
      Some(v) => entries.push((key, v))
      None => return None
    }
    skip_ws(s, pos)
    if pos[0] < s.char_length() && code_at(s, pos[0]) == 44 {
      pos[0] += 1
      continue
    }
    break
  }
  skip_ws(s, pos)
  if pos[0] < s.char_length() && code_at(s, pos[0]) == 125 {
    pos[0] += 1
    return Some(JObj(Map(entries)))
  }
  None
}

///|
fn parse_str(s : String, pos : Array[Int32]) -> Jv? {
  if code_at(s, pos[0]) != 34 {
    return None
  }
  pos[0] += 1
  let buf = StringBuilder()
  while pos[0] < s.char_length() {
    let c = code_at(s, pos[0])
    pos[0] += 1
    if c == 92 {
      let esc = code_at(s, pos[0])
      pos[0] += 1
      match esc {
        34 => buf.write_char('"')
        92 => buf.write_char('\\')
        47 => buf.write_char('/')
        110 => buf.write_char('\n')
        114 => buf.write_char('\r')
        116 => buf.write_char('\t')
        _ => return None
      }
      continue
    }
    if c == 34 {
      return Some(JStr(buf.to_string()))
    }
    buf.write_char(Int32::unsafe_to_char(c))
  }
  None
}

///|
/// Stored-form rebuild (epoch manifest serde): hash_face_json may be None
/// when storage keeps the digest only; structural diff then reports
/// digest-only and skips entity-level comparison.
fn empty_jobj() -> Jv {
  JObj(Map([]))
}

///|
pub fn fingerprint_from_stored(
  hash_face_version : String,
  digest : String,
  hash_face_json : String?,
) -> GraphIRFingerprint {
  let face : Jv = match hash_face_json {
    Some(json) =>
      match parse_jv(json) {
        Some(v) => v
        None => empty_jobj()
      }
    None => empty_jobj()
  }
  {
    hash_face_version,
    digest,
    hash_face_json: hash_face_json.unwrap_or(""),
    face,
  }
}

///|

///|
fn face_id(m : Map[String, Jv]) -> String {
  match m.get("id") {
    Some(JStr(s)) => s
    _ =>
      match m.get("name") {
        Some(JStr(s)) => s
        _ => ""
      }
  }
}

///|

///|
fn by_id_map(section : Jv?) -> Map[String, Jv] {
  let out : Map[String, Jv] = Map([])
  match section {
    Some(JArr(items)) =>
      for item in items {
        match item {
          JObj(m) => {
            let id = face_id(m)
            if !id.is_empty() {
              out.set(id, item)
            }
          }
          _ => ()
        }
      }
    _ => ()
  }
  out
}

///|
fn jv_string_array(items : Array[String]) -> Jv {
  let arr : Array[Jv] = []
  for s in items {
    arr.push(JStr(s))
  }
  JArr(arr)
}

///|
fn window_jv(w : WindowSpec) -> Jv {
  JObj(
    Map([
      ("type", JStr(w.ty)),
      ("config", JObj(w.config)),
      ("emit", JStr(w.emit)),
      ("allowedLatenessMs", int64_or_null(w.allowed_lateness_ms)),
      ("watermark", JObj(w.watermark)),
    ]),
  )
}

///|
/// Node params structural whitelist projection; UNKNOWN params on stateful
/// kinds fail closed (design §3.3) — no "currently unprojected" passes.
pub fn structural_params(
  kind : String?,
  params : Map[String, Jv],
) -> Map[String, Jv] raise GraphIRError {
  let out : Map[String, Jv] = Map([])
  let stateful = is_stateful_kind(kind)
  for pair in params {
    let key = pair.0
    let value = pair.1
    match classify_param(kind, key, false, false) {
      Structural => out.set(key, value)
      Excluded => ()
      UnknownParam =>
        if stateful {
          raise EFailClosed(
            "unclassifiable param '\{key}' on stateful kind '\{kind.unwrap_or("")}' — fail-closed (design §3.3): classify it in StructuralParamClassification or promote it to a typed spec",
          )
        }
    }
  }
  out
}

///|
/// Connector params whitelist projection (recovery/commit boundary hashes;
/// addresses/credentials excluded; nested "params" flattens into the same
/// classification).
pub fn connector_params(
  connector : String?,
  params : Map[String, Jv],
  is_source : Bool,
) -> Map[String, Jv] raise GraphIRError {
  let out : Map[String, Jv] = Map([])
  for pair in params {
    let key = pair.0
    let value = pair.1
    if key == "consistencyCapability" ||
      key == "maxParallelism" ||
      key == "rateLimitRowsPerSecond" ||
      key == "rateLimitBytesPerSecond" {
      continue
    }
    if key == "params" {
      match value {
        JObj(nested) => {
          let inner = connector_params(connector, nested, is_source)
          for p2 in inner {
            out.set(p2.0, p2.1)
          }
        }
        _ => ()
      }
      continue
    }
    match classify_param(connector, key, is_source, !is_source) {
      Structural => out.set(key, value)
      Excluded => ()
      UnknownParam =>
        raise EFailClosed(
          "unclassifiable connector param '\{key}' on connector '\{connector.unwrap_or("")}' — fail-closed (design §3.3)",
        )
    }
  }
  out
}

///|
/// Structural projection of the GraphIR (upstream hashFace). Collections are
/// id-sorted defensively; node `inputs` keep edge order (union multi-input
/// order is semantic); `outputs` sort (no semantic order).
pub fn hash_face(ir : GraphIR) -> Jv raise GraphIRError {
  let ops : Array[Jv] = []
  let sorted_ops = arr_copy(ir.operators)
  insertion_sort(sorted_ops, fn(a, b) { string_compare(a.id, b.id) })
  for n in sorted_ops {
    let o : Array[(String, Jv)] = [
      ("id", JStr(n.id)),
      ("kind", str_or_null(n.kind)),
      ("parallelism", JInt(n.parallelism.to_int64())),
      ("parallelismLocked", JBool(n.parallelism_locked)),
      ("participant", JBool(n.participant)),
    ]
    match n.shardable {
      Some(s) => o.push(("shardable", JBool(s)))
      None => ()
    }
    match n.keying {
      Some(k) =>
        o.push(
          (
            "keying",
            JObj(
              Map([
                ("keyExpr", JStr(k.key_expr)),
                ("maxParallelism", JInt(k.max_parallelism.to_int64())),
              ]),
            ),
          ),
        )
      None => ()
    }
    match n.window {
      Some(w) => o.push(("window", window_jv(w).canonicalize()))
      None => ()
    }
    if !n.states.is_empty() {
      let refs = arr_copy(n.states)
      sort_strs(refs)
      o.push(("states", jv_string_array(refs)))
    }
    match n.join {
      Some(j) =>
        o.push(
          (
            "join",
            JObj(
              Map([
                ("windowMs", int64_or_null(j.window_ms)),
                ("timeoutMs", int64_or_null(j.timeout_ms)),
              ]),
            ),
          ),
        )
      None => ()
    }
    let structural = structural_params(n.kind, n.params)
    if structural.length() > 0 {
      o.push(("structuralParams", JObj(structural)))
    }
    o.push(("inputs", jv_string_array(n.inputs)))
    let outputs = arr_copy(n.outputs)
    sort_strs(outputs)
    o.push(("outputs", jv_string_array(outputs)))
    ops.push(JObj(Map(o)))
  }
  let streams_arr : Array[Jv] = []
  let sorted_streams = arr_copy(ir.streams)
  insertion_sort(sorted_streams, fn(a, b) { string_compare(a.id, b.id) })
  for s in sorted_streams {
    let e : Array[(String, Jv)] = [
      ("id", JStr(s.id)),
      ("from", JStr(s.from_operator)),
      ("to", JStr(s.to_operator)),
    ]
    let p : Map[String, Jv] = match s.partitioning {
      Some(part) =>
        Map([("type", JStr(part.ty)), ("keyExpr", str_or_null(part.key_expr))])
      None => Map([("type", JStr("FORWARD")), ("keyExpr", JNull)])
    }
    e.push(("partitioning", JObj(p)))
    match s.output_tag {
      Some(t) => e.push(("outputTag", JStr(t)))
      None => ()
    }
    streams_arr.push(JObj(Map(e)))
  }
  let sinks_arr : Array[Jv] = []
  let sorted_sinks = arr_copy(ir.sinks)
  insertion_sort(sorted_sinks, fn(a, b) { string_compare(a.id, b.id) })
  for s in sorted_sinks {
    let k : Array[(String, Jv)] = [
      ("id", JStr(s.id)),
      ("parallelism", JInt(s.parallelism.to_int64())),
      ("participant", JBool(s.participant)),
      ("commitProtocol", str_or_null(s.commit_protocol)),
    ]
    match s.params.get("consistencyCapability") {
      Some(cap) => k.push(("consistencyCapability", cap))
      None => ()
    }
    let structural = connector_params(s.connector, s.params, false)
    if structural.length() > 0 {
      k.push(("structuralParams", JObj(structural)))
    }
    sinks_arr.push(JObj(Map(k)))
  }
  let sources_arr : Array[Jv] = []
  let sorted_sources = arr_copy(ir.sources)
  insertion_sort(sorted_sources, fn(a, b) { string_compare(a.id, b.id) })
  for s in sorted_sources {
    let k : Array[(String, Jv)] = [
      ("id", JStr(s.id)),
      ("parallelism", JInt(s.parallelism.to_int64())),
      ("shardable", JBool(s.shardable)),
    ]
    match s.params.get("consistencyCapability") {
      Some(cap) => k.push(("consistencyCapability", cap))
      None => ()
    }
    let structural = connector_params(s.connector, s.params, true)
    if structural.length() > 0 {
      k.push(("structuralParams", JObj(structural)))
    }
    sources_arr.push(JObj(Map(k)))
  }
  let patterns_arr : Array[Jv] = []
  let sorted_patterns = arr_copy(ir.patterns)
  insertion_sort(sorted_patterns, fn(a, b) { string_compare(a.id, b.id) })
  for p in sorted_patterns {
    let k : Array[(String, Jv)] = [
      ("id", JStr(p.id)),
      ("operatorId", str_or_null(p.operator_id)),
      ("output", str_or_null(p.output)),
    ]
    // "bean" is a logical-ref face — excluded (bean-not-in-hash contract);
    // nested map/list values canonicalize recursively (E3 R1 m3)
    let spec_face : Array[(String, Jv)] = []
    for key, value in p.spec {
      if key != "bean" {
        spec_face.push((key, value))
      }
    }
    k.push(("spec", JObj(Map(spec_face)).canonicalize()))
    patterns_arr.push(JObj(Map(k)))
  }
  let req_names : Array[String] = []
  for r in ir.requirements {
    req_names.push(r.name())
  }
  sort_strs(req_names)
  let states_arr : Array[Jv] = []
  let sorted_states = arr_copy(ir.states)
  insertion_sort(sorted_states, fn(a, b) { string_compare(a.name, b.name) })
  for s in sorted_states {
    states_arr.push(
      JObj(
        Map([
          ("name", JStr(s.name)),
          ("kind", JStr(s.kind)),
          ("keySchema", str_or_null(s.key_schema)),
          ("valueSchema", str_or_null(s.value_schema)),
        ]),
      ),
    )
  }
  JObj(
    Map([
      ("hashFaceVersion", JStr(HASH_FACE_VERSION)),
      ("irVersion", JInt(ir.version.to_int64())),
      ("operators", JArr(ops)),
      ("streams", JArr(streams_arr)),
      ("sinks", JArr(sinks_arr)),
      ("sources", JArr(sources_arr)),
      ("patterns", JArr(patterns_arr)),
      ("requirements", jv_string_array(req_names)),
      ("stateDecls", JArr(states_arr)),
    ]),
  )
}

///|
/// Fingerprint of the IR: canonical JSON of the hash face + SHA-256 hex
/// (lowercase, byte-stable).
pub fn fingerprint_of(ir : GraphIR) -> GraphIRFingerprint raise GraphIRError {
  let face = hash_face(ir)
  let json = face.canonical_json()
  {
    hash_face_version: HASH_FACE_VERSION,
    digest: sha256_hex(json),
    hash_face_json: json,
    face,
  }
}

///|
/// Compatibility: same hash-face version AND same digest; anything else is
/// an explicit incompatibility (recovery gate fails fast, no silent compat).
pub fn GraphIRFingerprint::is_compatible_with(
  self : GraphIRFingerprint,
  other : GraphIRFingerprint?,
) -> Bool {
  match other {
    None => false
    Some(o) =>
      self.hash_face_version == o.hash_face_version && self.digest == o.digest
  }
}

///|
/// Structural diff summary for the recovery-rejection message: added /
/// removed / changed entities per section; cross-version and digest-only
/// sides report explicitly instead of a bogus entity diff.
pub fn GraphIRFingerprint::diff_summary(
  self : GraphIRFingerprint,
  other : GraphIRFingerprint?,
) -> String {
  let other = match other {
    None => return "cannot diff against a null fingerprint"
    Some(o) => o
  }
  if self.hash_face_version != other.hash_face_version {
    return "hashFaceVersion mismatch: carried=\{self.hash_face_version} current=\{other.hash_face_version} — explicit migration required"
  }
  if self.hash_face_json.is_empty() || other.hash_face_json.is_empty() {
    return "digest-only fingerprint side; structural diff unavailable (digests differ)"
  }
  let diffs : Array[String] = []
  let sections : Array[(String, String)] = [
    ("operators", "operator"),
    ("streams", "stream"),
    ("sinks", "sink"),
    ("sources", "source"),
    ("stateDecls", "state"),
  ]
  for entry in sections {
    let section = entry.0
    let kind = entry.1
    let ma = by_id_map(section_field(self.face, section))
    let mb = by_id_map(section_field(other.face, section))
    let added : Array[String] = []
    let removed : Array[String] = []
    for id, _ in mb {
      if ma.get(id) is None {
        added.push(id)
      }
    }
    for id, _ in ma {
      if mb.get(id) is None {
        removed.push(id)
      }
    }
    if !added.is_empty() {
      diffs.push("added \{kind}(s) \{jv_string_array(added).canonical_json()}")
    }
    if !removed.is_empty() {
      diffs.push(
        "removed \{kind}(s) \{jv_string_array(removed).canonical_json()}",
      )
    }
    for id, va in ma {
      match mb.get(id) {
        Some(vb) =>
          if va.canonical_json() != vb.canonical_json() {
            diffs.push("changed \{kind} \{id}")
          }
        None => ()
      }
    }
  }
  if diffs.is_empty() {
    "no structural diff (digests differ by hash-face content)"
  } else {
    diffs.join("; ")
  }
}

///|
fn section_field(face : Jv, section : String) -> Jv? {
  match face {
    JObj(m) => m.get(section)
    _ => None
  }
}
