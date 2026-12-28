/// GraphIRRuntimeFace — deterministic derivation of framework-owned durable
/// state declarations and runtime requirements from GraphIR declaration
/// features (upstream core/model/graph/GraphIRRuntimeFace.java). Single
/// implementation shared by all three entry points (DSL normalize,
/// programmatic builder, Java ApiIrGraph).
/// stateName = node id + "-" + purpose suffix; derivation is deterministic
/// and self-consistent by construction (typed contract checks run separately
/// via validate_state_decls / validate_requirements).

///|
/// Framework-state kind family → state-name suffix; None for non-framework
/// operators (user stateful UDF declarations are a Provider-setup concern).
pub fn state_family(kind : String?) -> String? {
  let k = match kind {
    Some(s) => s.to_lower()
    None => return None
  }
  if k.contains("window") || k.contains("aggregate") || k.contains("reduce") {
    return Some("keyed-state")
  }
  if k.contains("join") {
    return Some("join-state")
  }
  if k.contains("cep") || k.contains("pattern") {
    return Some("pattern-state")
  }
  None
}

///|
fn commit_requirement(commit_protocol : String?) -> GraphRequirement? {
  match commit_protocol {
    Some("two-phase-commit") => Some(TwoPhaseCommitSink)
    Some("staged-atomic-commit") => Some(StagedAtomicCommitSink)
    Some("outbox-epoch-log") => Some(OutboxEpochLogSink)
    _ => None
  }
}

///|
/// Derive framework state declarations + runtime requirements in place and
/// return the same IR (states sorted by name; requirements canonicalized to
/// declaration order after dedup).
pub fn derive_ir(ir : GraphIR) -> GraphIR {
  let by_name : Map[String, GraphStateDecl] = Map([])
  for d in ir.states {
    by_name.set(d.name, d)
  }
  let mut has_operator_state = false
  let mut has_keyed_state = false
  let mut has_commit_state = false
  let ensure = fn(name : String) -> GraphStateDecl {
    match by_name.get(name) {
      Some(d) => d
      None => {
        let d = {
          name,
          kind: "MAP",
          scope: None,
          owner: None,
          key_schema: None,
          value_schema: None,
          ttl_ms: None,
        }
        by_name.set(name, d)
        d
      }
    }
  }
  for src in ir.sources {
    has_operator_state = true
    let enumerator = ensure(src.id + "-enumerator-state")
    enumerator.scope = Some(Enumerator.name())
    enumerator.kind = "MAP"
    enumerator.owner = Some(src.id)
    let reader = ensure(src.id + "-reader-state")
    reader.scope = Some(Reader.name())
    reader.kind = "MAP"
    reader.owner = Some(src.id)
  }
  for node in ir.operators {
    let family = match state_family(node.kind) {
      Some(f) => f
      None => continue
    }
    has_operator_state = true
    let name = node.id + "-" + family
    let decl = ensure(name)
    decl.owner = Some(node.id)
    if family == "keyed-state" || family == "join-state" {
      decl.scope = Some(Keyed.name())
      has_keyed_state = true
    } else {
      decl.scope = Some(Operator.name())
    }
    let mut present = false
    for s in node.states {
      if s == name {
        present = true
      }
    }
    if !present {
      node.states.push(name)
    }
  }
  for sink in ir.sinks {
    let protocol = match sink.commit_protocol {
      Some(p) => p
      None => continue
    }
    if protocol == "none" {
      continue
    }
    has_operator_state = true
    has_commit_state = true
    let decl = ensure(sink.id + "-commit-state")
    decl.scope = Some(Participant.name())
    decl.kind = "VALUE"
    decl.owner = Some(sink.id)
  }
  let states : Array[GraphStateDecl] = []
  for _, d in by_name {
    states.push(d)
  }
  insertion_sort(states, fn(a, b) { string_compare(a.name, b.name) })
  ir.states = states
  let reqs = arr_copy(ir.requirements)
  let add_req = fn(r : GraphRequirement) -> Unit {
    let mut present = false
    for x in reqs {
      if x.ordinal() == r.ordinal() {
        present = true
      }
    }
    if !present {
      reqs.push(r)
    }
  }
  if has_operator_state {
    add_req(StatefulProcessing)
  }
  if has_keyed_state {
    add_req(KeyedStateProcessing)
  }
  if has_commit_state {
    add_req(DurableCheckpoint)
  }
  for sink in ir.sinks {
    match commit_requirement(sink.commit_protocol) {
      Some(r) => add_req(r)
      None => ()
    }
  }
  ir.requirements = canonical_requirements(reqs)
  ir
}
