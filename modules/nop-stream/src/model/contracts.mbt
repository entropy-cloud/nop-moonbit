/// GraphIRContracts — typed validation entry (upstream core/model/
/// GraphIRContracts.java). The graph package stays pure data; the typed
/// failures (unknown enum names, dangling/duplicate state references,
/// unsatisfiable requirement combinations) are raised here.

///|
/// String boundary (DSL / config face) → requirement enum; unknown names
/// typed-fail, no silent ignoring.
pub fn parse_requirement(name : String) -> GraphRequirement raise GraphIRError {
  if name.is_empty() {
    raise EInvalidRequirement(
      "GraphIR requirements contract: requirement name is blank",
    )
  }
  let all = [
    StatefulProcessing,
    KeyedStateProcessing,
    SplittableSource,
    BundleFinalization,
    StableInput,
    TimeSortedInput,
    StrictExactlyOnce,
    EffectivelyOnce,
    AtLeastOnce,
    DurableCheckpoint,
    IncrementalCheckpoint,
    UnalignedCheckpoint,
    TwoPhaseCommitSink,
    StagedAtomicCommitSink,
    OutboxEpochLogSink,
    DistributedExecution,
    RemoteStateService,
    RescalableState,
    ProtocolLevelMetrics,
    SampledDataTracing,
  ]
  for r in all {
    if r.name() == name {
      return r
    }
  }
  let known = StringBuilder()
  let mut sep = ""
  for r in all {
    known.write_string(sep)
    sep = ", "
    known.write_string(r.name())
  }
  raise EInvalidRequirement(
    "GraphIR requirements contract: unknown StreamRequirement name '\{name}' (known values: \{known.to_string()})",
  )
}

///|
/// Canonical requirement collection: dedup + declaration-order sort (the
/// single canonical set — no second requirement semantics source).
pub fn canonical_requirements(
  reqs : Array[GraphRequirement],
) -> Array[GraphRequirement] {
  let seen : Map[Int32, Bool] = Map([])
  let out : Array[GraphRequirement] = []
  for r in reqs {
    let ord = r.ordinal()
    if seen.get(ord) is None {
      seen.set(ord, true)
      out.push(r)
    }
  }
  insertion_sort(out, fn(a, b) { a.ordinal() - b.ordinal() })
  out
}

///|
/// Requirement combination validation: the three processing guarantees are
/// pairwise mutually exclusive; INCREMENTAL/UNALIGNED checkpoint require
/// DURABLE_CHECKPOINT.
pub fn validate_requirements(
  reqs : Array[GraphRequirement],
) -> Array[GraphRequirement] raise GraphIRError {
  let canonical = canonical_requirements(reqs)
  let mut guarantees = 0
  for r in canonical {
    match r {
      StrictExactlyOnce | EffectivelyOnce | AtLeastOnce => guarantees += 1
      _ => ()
    }
  }
  if guarantees > 1 {
    raise EInvalidState(
      "GraphIR state decl contract: incompatible processing-guarantee requirements declared (STRICT_EXACTLY_ONCE / EFFECTIVELY_ONCE / AT_LEAST_ONCE are mutually exclusive)",
    )
  }
  let mut has_durable = false
  let mut has_incremental_or_unaligned = false
  for r in canonical {
    match r {
      DurableCheckpoint => has_durable = true
      IncrementalCheckpoint | UnalignedCheckpoint =>
        has_incremental_or_unaligned = true
      _ => ()
    }
  }
  if has_incremental_or_unaligned && !has_durable {
    raise EInvalidState(
      "GraphIR state decl contract: INCREMENTAL_CHECKPOINT / UNALIGNED_CHECKPOINT require DURABLE_CHECKPOINT to be declared",
    )
  }
  canonical
}

///|
fn is_stateful_kind(kind : String?) -> Bool {
  let k = match kind {
    Some(s) => s.to_lower()
    None => return false
  }
  k.contains("window") ||
  k.contains("aggregate") ||
  k.contains("reduce") ||
  k.contains("join") ||
  k.contains("cep") ||
  k.contains("pattern")
}

///|
/// State-declaration closure validation: unique operator/source/sink ids,
/// unique state names, known + declared scope, live owner references, and
/// bidirectional node↔state closure (stateful nodes with empty states[] are a
/// typed fail, not a silent pass).
pub fn validate_state_decls(ir : GraphIR) -> Unit raise GraphIRError {
  let node_ids : Map[String, String] = Map([])
  for node in ir.operators {
    if node_ids.contains(node.id) {
      raise EInvalidState(
        "GraphIR state decl contract: duplicate operator id '\{node.id}' (deterministic stateName derivation requires unique ids)",
      )
    }
    node_ids.set(node.id, node.kind.unwrap_or(""))
  }
  for src in ir.sources {
    if node_ids.contains(src.id) {
      raise EInvalidState(
        "GraphIR state decl contract: source id '\{src.id}' duplicates an already declared node id",
      )
    }
    node_ids.set(src.id, "source")
  }
  for sink in ir.sinks {
    if node_ids.contains(sink.id) {
      raise EInvalidState(
        "GraphIR state decl contract: sink id '\{sink.id}' duplicates an already declared node id",
      )
    }
    node_ids.set(sink.id, "sink")
  }
  let declared : Map[String, Bool] = Map([])
  for d in ir.states {
    declared.set(d.name, true)
  }
  let seen : Map[String, Bool] = Map([])
  for d in ir.states {
    if d.name.is_empty() {
      raise EInvalidState(
        "GraphIR state decl contract: state decl is missing its name",
      )
    }
    if seen.contains(d.name) {
      raise EInvalidState(
        "GraphIR state decl contract: duplicate state decl name '\{d.name}'",
      )
    }
    seen.set(d.name, true)
    match d.scope {
      None =>
        raise EInvalidState(
          "GraphIR state decl contract: state '\{d.name}' declares no scope (WI2: every durable state declares its GraphStateScope)",
        )
      Some(_) => ignore(parse_state_scope(d.scope.unwrap_or("")))
    }
    let owner = match d.owner {
      Some(o) if !o.is_empty() => o
      _ =>
        raise EInvalidState(
          "GraphIR state decl contract: state '\{d.name}' is missing its owner node reference (WI2: every durable state declares its owning node id)",
        )
    }
    if node_ids.get(owner) is None {
      raise EInvalidState(
        "GraphIR state decl contract: state '\{d.name}' references unknown owner node '\{owner}' (dangling state reference)",
      )
    }
  }
  for node in ir.operators {
    if is_stateful_kind(node.kind) && node.states.is_empty() {
      raise EInvalidState(
        "GraphIR state decl contract: stateful node '\{node.id}' (kind '\{node.kind.unwrap_or("")}') declares no state refs — an empty states[] must not stand in for a complete durable-state declaration",
      )
    }
    for sname in node.states {
      if declared.get(sname) is None {
        raise EInvalidState(
          "GraphIR state decl contract: node '\{node.id}' references state '\{sname}' which is not declared in states[] (dangling node→state reference)",
        )
      }
    }
  }
}
