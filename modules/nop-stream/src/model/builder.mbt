/// GraphIRBuilder — programmatic construction path (upstream
/// core/model/graph/GraphIRBuilder.java). Produces the same IR as the DSL
/// normalize path: build order is irrelevant (lists sort by id), bindings
/// derive from flattened edges, and GraphIRRuntimeFace.derive runs at the
/// end (same deterministic derivation).

///|
pub(all) struct GraphIRBuilder {
  operators : Array[GraphNode]
  streams : Array[GraphStream]
  sources : Array[GraphSourceSpec]
  sinks : Array[GraphSinkSpec]
  states : Array[GraphStateDecl]
  patterns : Array[GraphPatternSpec]
  mut lifecycle : Map[String, Jv]?
}

///|
pub fn GraphIRBuilder::new() -> GraphIRBuilder {
  {
    operators: [],
    streams: [],
    sources: [],
    sinks: [],
    states: [],
    patterns: [],
    lifecycle: None,
  }
}

///|
pub fn GraphIRBuilder::operator(
  self : GraphIRBuilder,
  id : String,
  kind : String,
  config : (GraphNode) -> Unit,
) -> Unit {
  let n = GraphNode::new(id, Some(kind))
  config(n)
  self.operators.push(n)
}

///|
pub fn GraphIRBuilder::add_source(
  self : GraphIRBuilder,
  id : String,
  config : (GraphSourceSpec) -> Unit,
) -> Unit {
  let s = {
    id,
    connector: None,
    params: Map([]),
    parallelism: 1,
    shardable: false,
    outputs: [],
  }
  config(s)
  self.sources.push(s)
}

///|
pub fn GraphIRBuilder::add_sink(
  self : GraphIRBuilder,
  id : String,
  config : (GraphSinkSpec) -> Unit,
) -> Unit {
  let s = {
    id,
    connector: None,
    params: Map([]),
    parallelism: 1,
    input: None,
    participant: false,
    commit_protocol: None,
  }
  config(s)
  self.sinks.push(s)
}

///|
/// Named edge with explicit partitioning; keyBy semantics = HASH partition +
/// downstream keying (no keyBy nodes exist). Defaults to FORWARD when unset.
pub fn GraphIRBuilder::stream(
  self : GraphIRBuilder,
  id : String,
  from : String,
  to : String,
  config : (GraphStream) -> Unit,
) -> Unit {
  let s = GraphStream::new(id, from, to)
  match s.partitioning {
    None => s.partitioning = Some({ ty: "FORWARD", key_expr: None, })
    Some(_) => ()
  }
  config(s)
  self.streams.push(s)
}

///|
pub fn GraphIRBuilder::add_state(
  self : GraphIRBuilder,
  name : String,
  config : (GraphStateDecl) -> Unit,
) -> Unit {
  let s = {
    name,
    kind: "MAP",
    scope: None,
    owner: None,
    key_schema: None,
    value_schema: None,
    ttl_ms: None,
  }
  config(s)
  self.states.push(s)
}

///|
pub fn GraphIRBuilder::add_pattern(
  self : GraphIRBuilder,
  id : String,
  operator_id : String,
  config : (GraphPatternSpec) -> Unit,
) -> Unit {
  let p = { id, operator_id: Some(operator_id), spec: Map([]), output: None, }
  config(p)
  self.patterns.push(p)
}

///|
pub fn GraphIRBuilder::add_lifecycle(
  self : GraphIRBuilder,
  hook : String,
  xpl_source : String,
) -> Unit {
  match self.lifecycle {
    Some(m) => m.set(hook, JStr(xpl_source))
    None => {
      let m : Map[String, Jv] = Map([(hook, JStr(xpl_source))])
      self.lifecycle = Some(m)
    }
  }
}

///|
/// Build: derive bindings from flattened edges (single source of truth —
/// same rule as the normalizer attachBindings), sort all lists by id, run
/// the shared deterministic derivation. Typed-fail on empty ids.
pub fn GraphIRBuilder::build(
  self : GraphIRBuilder,
) -> GraphIR raise GraphIRError {
  for n in self.operators {
    if n.id.is_empty() {
      raise EInvalidState(
        "GraphIRBuilder: operator id is required (kind=\{n.kind.unwrap_or("")})",
      )
    }
    let incoming : Array[String] = []
    let outgoing : Array[String] = []
    for s in self.streams {
      if n.id == s.to_operator {
        incoming.push(s.id)
      }
      if n.id == s.from_operator {
        outgoing.push(s.id)
      }
    }
    if n.inputs.is_empty() && !incoming.is_empty() {
      n.inputs = incoming
      if incoming.length() == 1 {
        n.input = Some(incoming[0])
      }
    }
    if n.outputs.is_empty() && !outgoing.is_empty() {
      n.outputs = outgoing
    }
    if n.keying is None {
      for sid in incoming {
        for s in self.streams {
          if s.id == sid {
            match s.partitioning {
              Some(p) =>
                if p.ty == "HASH" {
                  match p.key_expr {
                    Some(k) =>
                      n.keying = Some({ key_expr: k, max_parallelism: -1, })
                    None => ()
                  }
                }
              None => ()
            }
          }
        }
      }
    }
  }
  for s in self.streams {
    if s.id.is_empty() || s.from_operator.is_empty() || s.to_operator.is_empty() {
      raise EInvalidState(
        "GraphIRBuilder: stream requires non-empty id/from/to (id=\{s.id}, from=\{s.from_operator}, to=\{s.to_operator})",
      )
    }
  }
  for s in self.sources {
    if s.id.is_empty() {
      raise EInvalidState("GraphIRBuilder: source id is required")
    }
  }
  for s in self.sinks {
    if s.id.is_empty() {
      raise EInvalidState("GraphIRBuilder: sink id is required")
    }
  }
  let ir = GraphIR::new()
  ir.operators = sorted_by_id(self.operators, fn(n) { n.id })
  ir.streams = sorted_by_id(self.streams, fn(s) { s.id })
  ir.sources = sorted_by_id(self.sources, fn(s) { s.id })
  ir.sinks = sorted_by_id(self.sinks, fn(s) { s.id })
  ir.states = sorted_by_id(self.states, fn(s) { s.name })
  ir.patterns = sorted_by_id(self.patterns, fn(p) { p.id })
  ir.lifecycle = self.lifecycle
  let _ = derive_ir(ir)
  ir
}

///|
fn[T] sorted_by_id(items : Array[T], key : (T) -> String) -> Array[T] {
  let out = arr_copy(items)
  insertion_sort(out, fn(a, b) { string_compare(key(a), key(b)) })
  out
}
