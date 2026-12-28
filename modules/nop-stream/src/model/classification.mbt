/// StructuralParamClassification — versioned per-kind classification table
/// (upstream core/model/graph/StructuralParamClassification.java, v2).
/// STRUCTURAL keys enter the fingerprint projection; EXCLUDED keys (logical
/// refs / display names / tuning / addresses / credentials) do not; UNKNOWN
/// keys type-fail on stateful kinds and connectors (fail-closed).

///|
pub const CLASSIFICATION_VERSION : Int32 = 2

///|
#derive(Eq, Debug)
pub(all) enum ParamCategory {
  Structural
  Excluded
  UnknownParam
}

///|
let stateless_excluded : Array[String] = [
  "bean", "script", "source", "name", "displayName", "description", "outputName",
]

///|
let source_structural : Array[String] = [
  "topic", "partitions", "startOffset", "startupMode", "splitBounds", "ledgerNamespace",
  "ledgerTable", "groupId",
]

///|
let connector_excluded : Array[String] = [
  "bootstrapServers", "endpoint", "url", "address", "host", "port", "username", "password",
  "credential", "secret", "certPath", "token", "retry", "poolSize", "timeoutMs",
  "requestTimeoutMs", "name", "displayName", "description", "bean", "sinkBean", "declaredTableId",
  "source", "outputType", "inputType",
]

///|
let sink_structural : Array[String] = [
  "topic", "partitions", "ledgerNamespace", "ledgerTable", "commitOrdering", "transactionBoundary",
  "table", "schemaVersion",
]

///|
let join_structural : Array[String] = [
  "windowMs", "timeoutMs", "window", "timeout", "joinType", "leftKeyExprs", "rightKeyExprs",
  "leftKey", "rightKey", "leftTimeout", "rightTimeout", "leftInput", "rightInput",
]

///|
let stateful_excluded : Array[String] = [
  "bean", "script", "name", "displayName", "description", "source", "function", "fn",
  "windowFn", "aggFn", "keySelector", "expr", "fnId", "schemaId", "patternRef", "keyExprs",
  "side",
]

///|
let global_structural : Array[String] = ["watermarkInterval"]

///|
fn in_set(set : Array[String], key : String) -> Bool {
  for s in set {
    if s == key {
      return true
    }
  }
  false
}

///|
fn is_join_family(k : String) -> Bool {
  k.contains("join")
}

///|
/// Key classification. kind is the node kind or connector kind; the connector
/// flags are true only on the connector face. UnknownParam = unclassifiable —
/// the caller must type-fail on stateful kinds.
pub fn classify_param(
  kind : String?,
  key : String,
  is_connector_source : Bool,
  is_connector_sink : Bool,
) -> ParamCategory {
  let k = match kind {
    Some(s) => s.to_lower()
    None => ""
  }
  if is_connector_source || is_connector_sink {
    if in_set(connector_excluded, key) {
      return Excluded
    }
    if is_connector_source && in_set(source_structural, key) {
      return Structural
    }
    if is_connector_sink && in_set(sink_structural, key) {
      return Structural
    }
    return UnknownParam
  }
  if is_join_family(k) {
    if in_set(join_structural, key) || in_set(global_structural, key) {
      return Structural
    }
    if in_set(stateful_excluded, key) {
      return Excluded
    }
    return UnknownParam
  }
  if in_set(global_structural, key) {
    return Structural
  }
  if in_set(source_structural, key) || in_set(sink_structural, key) {
    // connector structural key misused on a non-connector kind
    return UnknownParam
  }
  if in_set(stateful_excluded, key) || in_set(stateless_excluded, key) {
    return Excluded
  }
  UnknownParam
}

///|
/// Structural-param whitelist for a kind's retained params (join family gets
/// the join whitelist + global structural keys; everything else global only).
pub fn structural_whitelist(kind : String?) -> Array[String] {
  let k = match kind {
    Some(s) => s.to_lower()
    None => ""
  }
  let out : Array[String] = []
  if is_join_family(k) {
    for s in join_structural {
      out.push(s)
    }
  }
  for s in global_structural {
    out.push(s)
  }
  out
}
