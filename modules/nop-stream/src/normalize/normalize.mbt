/// StreamModelNormalizer projection — stream.xml declaration tree → GraphIR
/// (upstream nop-stream-flow/.../normalize/StreamModelNormalizer.java,
/// @5b0e96ca). Pure: same input always produces the same GraphIR.
///
/// Ported normalization rules (bounded subset, Closed Adjudication (b)):
/// - <keyBy> flattening: keyBy vertices never become nodes; X→keyBy edges
///   fan out to HASH edges per downstream (deterministic downstream-id
///   expansion; derived edge ids collide = typed fail); keyBy→Y edges must
///   not declare partition/outputTag/flow-control attrs.
/// - named stream bindings (as=/input=): channel producer uniqueness, sink
///   without as, keyBy without as/input, source without input=, channel
///   aliasing a transform id, missing producer, explicit-edge + input
///   conflict; synthetic edge id = channel (first consumer) / channel@consumer.
/// - virtual <window> build point: collapses into its single aggregate/reduce
///   consumer with the registry-inlined WindowSpec.
/// - checkpointParticipants → participant flags (dangling id = typed fail).
/// - edge flow-control attrs = typed reject (no execution carrier).
/// - HASH edge into union/join = typed reject (multi-input nodes own keying).
/// - operator params per kind (map/flatMap/filter/reduce source+bean; custom
///   bean + <params> reject; timestampsAndWatermarks watermarkInterval
///   (default 200); aggregate aggregatorRef/bean; join joinRef + edge side
///   binding; cep patternRef/<pattern> children; sideOutput tag/condition;
///   process bean; union; sqlTransform = unsupported typed reject).
/// - source/sink endpoint contracts: <params> reject, outputType/inputType
///   reject, maxParallelism>0 reject, negative rateLimit reject,
///   consistencyCapability → commitProtocol canonical name, source
///   <source>/<script> body exclusivity.
/// - cep pattern specs from the top-level <patterns> registry; duplicate
///   pattern spec id = typed fail.
/// - canonical form: every list sorted by id; GraphIRRuntimeFace.derive +
///   typed contract validation at the end.
///
/// NOT ported (README degradation): sideInputs broadcast injection,
/// joinSpec window strategy inlining into params (windowed join window spec),
/// join timeout duration parsing (carried as declared text).

///|
pub(all) struct XNode {
  tag : String
  attrs : Map[String, String]
  children : Array[XNode]
  text : String
}

///|
pub fn XNode::new(tag : String) -> XNode {
  { tag, attrs: Map([]), children: [], text: "", }
}

///|
pub fn XNode::attr(self : XNode, name : String) -> String? {
  self.attrs.get(name)
}

///|
pub fn XNode::attr_or(self : XNode, name : String, dft : String) -> String {
  match self.attrs.get(name) {
    Some(v) if !v.is_empty() => v
    _ => dft
  }
}

///|
fn str_or_empty(v : String?) -> String {
  match v {
    Some(s) => s
    None => ""
  }
}

///|
pub fn XNode::child_by_tag(self : XNode, tag : String) -> XNode? {
  for c in self.children {
    if c.tag == tag {
      return Some(c)
    }
  }
  None
}

///|
pub fn XNode::child_text(self : XNode, tag : String) -> String? {
  match self.child_by_tag(tag) {
    Some(c) => Some(c.text)
    None => None
  }
}

///|
/// Canonical XML text (pattern spec payload retained as pure data, upstream
/// patternNode.xml()).
pub fn XNode::xml(self : XNode) -> String {
  let buf = StringBuilder()
  buf.write_char('<')
  buf.write_string(self.tag)
  let keys : Array[String] = []
  for k, _ in self.attrs {
    keys.push(k)
  }
  @model.sort_strs(keys)
  for k in keys {
    buf.write_string(" \{k}=\"\{self.attrs.get(k).unwrap_or("")}\"")
  }
  buf.write_char('>')
  buf.write_string(self.text)
  for c in self.children {
    buf.write_string(c.xml())
  }
  buf.write_string("</\{self.tag}>")
  buf.to_string()
}

///|
pub(all) suberror NormalizeError {
  /// typed boundary failure (upstream ERR_STREAM_INVALID_ARG + ARG_DETAIL)
  EInvalidArg(String)
  /// declared-but-unsupported surface (top-level <sql>, <sqlTransform>)
  EUnsupported(String)
}

///|
fn invalid(msg : String) -> NormalizeError {
  EInvalidArg(msg)
}

///|
let transform_kinds : Array[String] = [
  "source", "sink", "keyBy", "map", "flatMap", "filter", "window", "aggregate", "join",
  "reduce", "process", "cep", "timestampsAndWatermarks", "union", "sideOutput", "custom",
  "sqlTransform",
]

///|
fn is_transform_kind(tag : String) -> Bool {
  for k in transform_kinds {
    if k == tag {
      return true
    }
  }
  false
}

///|
fn ir_kind(tag : String) -> String {
  if tag == "timestampsAndWatermarks" {
    "timestamps-and-watermarks"
  } else {
    tag
  }
}

///|
priv struct NormCtx {
  root : XNode
  transforms : Array[(String, XNode)]
  transform_tags : Array[(String, String)]
  edges : Array[(String, XNode)]
  participants : Array[String]
  operators : Array[@model.GraphNode]
  streams : Array[@model.GraphStream]
  sources : Array[@model.GraphSourceSpec]
  sinks : Array[@model.GraphSinkSpec]
  patterns : Array[@model.GraphPatternSpec]
  states : Array[@model.GraphStateDecl]
  lifecycle : Map[String, @model.Jv]
  key_by_exprs : Array[(String, String)]
  mut resolved_edges : Array[(String, String)]
  resolved_key_exprs : Array[(String, String)]
  resolved_join_sides : Array[(String, String)]
  resolved_edge_meta : Array[(String, XNode)]
  virtual_windows : Array[(String, @model.WindowSpec)]
}

///|
fn NormCtx::tag_of(self : NormCtx, id : String) -> String? {
  for pair in self.transform_tags {
    if pair.0 == id {
      return Some(pair.1)
    }
  }
  None
}

///|
fn NormCtx::transform_of(self : NormCtx, id : String) -> XNode? {
  for pair in self.transforms {
    if pair.0 == id {
      return Some(pair.1)
    }
  }
  None
}

///|
fn NormCtx::has_edge_id(self : NormCtx, id : String) -> Bool {
  for pair in self.edges {
    if pair.0 == id {
      return true
    }
  }
  false
}

///|
fn NormCtx::put_edge(self : NormCtx, id : String, node : XNode) -> Unit {
  self.edges.push((id, node))
}

///|
fn NormCtx::key_expr_of(self : NormCtx, key_by_id : String) -> String? {
  for pair in self.key_by_exprs {
    if pair.0 == key_by_id {
      return Some(pair.1)
    }
  }
  None
}

///|
fn NormCtx::set_key_expr(self : NormCtx, id : String, expr : String) -> Unit {
  self.key_by_exprs.push((id, expr))
}

///|
/// resolved edge endpoints (from, to)
fn NormCtx::edge_from(self : NormCtx, id : String) -> String? {
  for pair in self.resolved_edges {
    if pair.0 == id {
      let parts = pair.1
      return Some(split_pair(parts).0)
    }
  }
  None
}

///|
fn NormCtx::edge_to(self : NormCtx, id : String) -> String? {
  for pair in self.resolved_edges {
    if pair.0 == id {
      return Some(split_pair(pair.1).1)
    }
  }
  None
}

///|
fn NormCtx::set_resolved_edge(
  self : NormCtx,
  id : String,
  from : String,
  to : String,
) -> Unit {
  let mut found = false
  for pair in self.resolved_edges {
    if pair.0 == id {
      found = true
    }
  }
  if found {
    let out : Array[(String, String)] = []
    for pair in self.resolved_edges {
      if pair.0 == id {
        out.push((id, pair_key(from, to)))
      } else {
        out.push(pair)
      }
    }
    self.resolved_edges = out
  } else {
    self.resolved_edges.push((id, pair_key(from, to)))
  }
}

///|
fn NormCtx::drop_resolved_edge(self : NormCtx, id : String) -> Unit {
  let out : Array[(String, String)] = []
  for pair in self.resolved_edges {
    if pair.0 != id {
      out.push(pair)
    }
  }
  self.resolved_edges = out
}

///|
fn pair_key(from : String, to : String) -> String {
  "\{from}\u{1F}\{to}"
}

///|
fn split_pair(s : String) -> (String, String) {
  let n = s.char_length()
  let mut i = 0
  while i < n {
    if code_at(s, i) == 31 {
      return (substring_range(s, 0, i), substring_range(s, i + 1, n))
    }
    i += 1
  }
  (s, "")
}

///|
fn substring_range(s : String, start : Int32, end_ : Int32) -> String {
  let buf = StringBuilder()
  for i in start..<end_ {
    match s.get_char(i) {
      Some(c) => buf.write_char(c)
      None => ()
    }
  }
  buf.to_string()
}

///|
fn code_at(s : String, i : Int32) -> Int32 {
  match s.get_char(i) {
    Some(c) => c.to_int()
    None => 0
  }
}

///|
fn NormCtx::resolved_key(self : NormCtx, id : String) -> String? {
  for pair in self.resolved_key_exprs {
    if pair.0 == id {
      return Some(pair.1)
    }
  }
  None
}

///|
fn NormCtx::set_resolved_key(
  self : NormCtx,
  id : String,
  expr : String,
) -> Unit {
  self.resolved_key_exprs.push((id, expr))
}

///|
fn NormCtx::set_edge_meta(self : NormCtx, id : String, node : XNode) -> Unit {
  self.resolved_edge_meta.push((id, node))
}

///|
fn NormCtx::edge_meta(self : NormCtx, id : String) -> XNode? {
  for pair in self.resolved_edge_meta {
    if pair.0 == id {
      return Some(pair.1)
    }
  }
  None
}

///|
fn NormCtx::set_join_side(self : NormCtx, id : String, side : String) -> Unit {
  self.resolved_join_sides.push((id, side))
}

///|
fn NormCtx::join_side(self : NormCtx, id : String) -> String? {
  for pair in self.resolved_join_sides {
    if pair.0 == id {
      return Some(pair.1)
    }
  }
  None
}

///|
/// outgoing resolved edge ids of a transform (sorted, canonical order)
fn NormCtx::outgoing(self : NormCtx, transform_id : String) -> Array[String] {
  let out : Array[String] = []
  for pair in self.resolved_edges {
    if split_pair(pair.1).0 == transform_id {
      out.push(pair.0)
    }
  }
  @model.sort_strs(out)
  out
}

///|
/// incoming resolved edge ids of a transform (sorted, canonical order)
fn NormCtx::incoming(self : NormCtx, transform_id : String) -> Array[String] {
  let out : Array[String] = []
  for pair in self.resolved_edges {
    if split_pair(pair.1).1 == transform_id {
      out.push(pair.0)
    }
  }
  @model.sort_strs(out)
  out
}

///|
fn NormCtx::is_key_by(self : NormCtx, id : String) -> Bool {
  match self.key_expr_of(id) {
    Some(_) => true
    None => false
  }
}

///|
fn NormCtx::set_virtual_window(
  self : NormCtx,
  consumer : String,
  spec : @model.WindowSpec,
) -> Unit {
  self.virtual_windows.push((consumer, spec))
}

///|
fn NormCtx::virtual_window(self : NormCtx, id : String) -> @model.WindowSpec? {
  for pair in self.virtual_windows {
    if pair.0 == id {
      return Some(pair.1)
    }
  }
  None
}

///|
fn map_contract_error(
  body : () -> Unit raise @model.GraphIRError,
) -> Unit raise NormalizeError {
  body() catch {
    e =>
      match e {
        @model.EInvalidState(msg) => raise invalid(msg)
        @model.EInvalidRequirement(msg) => raise invalid(msg)
        @model.EFailClosed(msg) => raise invalid(msg)
      }
  }
}

///|
/// Normalize a stream.xml declaration tree root (tag `<stream>`) into the
/// canonical GraphIR. Typed fail on every grammar error — no silent skips.
pub fn normalize(root : XNode) -> @model.GraphIR raise NormalizeError {
  match root.child_by_tag("sql") {
    Some(_) =>
      raise EUnsupported(
        "normalize: top-level <sql> is a model generator whose compilation produces a stream model, not IR entries — SQL-to-IR direct compilation arrives with a future WI; not silently skipped",
      )
    None => ()
  }
  let ctx = {
    root,
    transforms: [],
    transform_tags: [],
    edges: [],
    participants: [],
    operators: [],
    streams: [],
    sources: [],
    sinks: [],
    patterns: [],
    states: [],
    lifecycle: Map([]),
    key_by_exprs: [],
    resolved_edges: [],
    resolved_key_exprs: [],
    resolved_join_sides: [],
    resolved_edge_meta: [],
    virtual_windows: [],
  }
  collect_transforms(ctx)
  collect_edges(ctx)
  resolve_named_bindings(ctx)
  collapse_key_by(ctx)
  collapse_virtual_window(ctx)
  build_streams(ctx)
  reject_hash_into_multi_input(ctx)
  build_operators(ctx)
  build_sources(ctx)
  build_sinks(ctx)
  build_patterns(ctx)
  build_lifecycle(ctx)
  let ir = @model.GraphIR::new()
  ir.operators = sorted_nodes(ctx.operators)
  ir.streams = sorted_streams(ctx.streams)
  ir.sources = sorted_sources(ctx.sources)
  ir.sinks = sorted_sinks(ctx.sinks)
  ir.patterns = sorted_patterns(ctx.patterns)
  ir.states = sorted_states(ctx.states)
  if ctx.lifecycle.length() > 0 {
    ir.lifecycle = Some(ctx.lifecycle)
  }
  // patterns[] id uniqueness (E3 R2 m7 / WI8)
  let seen_patterns : Map[String, Bool] = Map([])
  for p in ctx.patterns {
    if seen_patterns.contains(p.id) {
      raise invalid(
        "normalize: duplicate pattern spec id \{p.id} — single-pattern patternRef and the multi-pattern expansion share one id space, which must be globally unique",
      )
    }
    seen_patterns.set(p.id, true)
  }
  ignore(@model.derive_ir(ir))
  map_contract_error(fn() raise @model.GraphIRError {
    ignore(@model.validate_state_decls(ir))
  })
  map_contract_error(fn() raise @model.GraphIRError {
    ignore(@model.validate_requirements(ir.requirements))
  })
  ir
}

///|
fn collect_transforms(ctx : NormCtx) -> Unit raise NormalizeError {
  match ctx.root.child_by_tag("transforms") {
    None => ()
    Some(transforms) =>
      for t in transforms.children {
        let id = str_or_empty(t.attr("id"))
        if !is_transform_kind(t.tag) {
          raise invalid(
            "normalize: unknown transform kind <\{t.tag}> (id=\{id})",
          )
        }
        for pair in ctx.transforms {
          if pair.0 == id {
            raise invalid("normalize: duplicate transform id \{id}")
          }
        }
        ctx.transforms.push((id, t))
        ctx.transform_tags.push((id, t.tag))
        if t.tag == "keyBy" {
          let key_expr = str_or_empty(t.attr("keyExpr"))
          if key_expr.is_empty() {
            raise invalid("normalize: <keyBy id=\{id}> missing keyExpr")
          }
          ctx.set_key_expr(id, key_expr)
        }
      }
  }
  match ctx.root.child_by_tag("checkpointParticipants") {
    None => ()
    Some(parts) =>
      for p in parts.children {
        let value = str_or_empty(p.attr("value"))
        if ctx.transform_of(value) is None {
          raise invalid(
            "normalize: checkpointParticipant '\{value}' does not reference an existing transform",
          )
        }
        ctx.participants.push(value)
      }
  }
}

///|
fn collect_edges(ctx : NormCtx) -> Unit raise NormalizeError {
  match ctx.root.child_by_tag("edges") {
    None => ()
    Some(edges) =>
      for e in edges.children {
        let id = str_or_empty(e.attr("id"))
        if ctx.has_edge_id(id) {
          raise invalid("normalize: duplicate edge id \{id}")
        }
        // FDP-6: flow-control attrs have no execution carrier — typed reject
        for
          attr in [
            "flowControlPolicy", "queueCapacity", "receiveWindow", "packetSize",
          ] {
          if e.attr(attr) is Some(_) {
            raise invalid(
              "normalize: edge \{id} declares flow-control attribute '\{attr}' — the declarative wiring has no execution carrier on either build path (WI14 adjudicated keep-reject)",
            )
          }
        }
        ctx.put_edge(id, e)
      }
  }
}

///|
fn resolve_named_bindings(ctx : NormCtx) -> Unit raise NormalizeError {
  // channel → producer (as=)
  let channel_producer : Array[(String, String)] = []
  let set_channel = fn(
    channel : String,
    producer : String,
  ) -> Unit raise NormalizeError {
    for pair in channel_producer {
      if pair.0 == channel {
        raise invalid(
          "normalize: named stream channel '\{channel}' has duplicate producers (\{pair.1}, \{producer})",
        )
      }
    }
    channel_producer.push((channel, producer))
  }
  for entry in ctx.transforms {
    let id = entry.0
    let t = entry.1
    let as_ = str_or_empty(t.attr("as"))
    if as_.is_empty() {
      continue
    }
    let tag = ctx.tag_of(id).unwrap_or("")
    if tag == "keyBy" {
      raise invalid(
        "normalize: keyBy \{id} cannot declare as= — keyBy flattens into edge partitioning",
      )
    }
    if tag == "sink" {
      raise invalid(
        "normalize: sink \{id} cannot declare as= — a sink has no output stream",
      )
    }
    if ctx.transform_of(as_) is Some(_) {
      raise invalid(
        "normalize: named stream channel '\{as_}' collides with a transform id — channel identity must not alias a node identity",
      )
    }
    set_channel(as_, id)
  }
  for entry in ctx.transforms {
    let id = entry.0
    let t = entry.1
    if ctx.tag_of(id).unwrap_or("") != "cep" {
      continue
    }
    match t.child_by_tag("patterns") {
      None => ()
      Some(children) =>
        for child in children.children {
          let as_ = str_or_empty(child.attr("as"))
          if as_.is_empty() {
            continue
          }
          if ctx.transform_of(as_) is Some(_) {
            raise invalid(
              "normalize: named stream channel '\{as_}' collides with a transform id — channel identity must not alias a node identity",
            )
          }
          set_channel(as_, id)
        }
    }
  }
  for entry in ctx.transforms {
    let node_id = entry.0
    let t = entry.1
    let input = str_or_empty(t.attr("input"))
    if input.is_empty() {
      continue
    }
    let tag = ctx.tag_of(node_id).unwrap_or("")
    if tag == "keyBy" {
      raise invalid(
        "normalize: keyBy \{node_id} cannot declare input= — keyBy flattens into edge partitioning",
      )
    }
    if tag == "source" {
      raise invalid(
        "normalize: source \{node_id} cannot declare input= — a source has no upstream",
      )
    }
    let producer = match lookup(channel_producer, input) {
      Some(p) => p
      None =>
        raise invalid(
          "normalize: <\{tag} id=\{node_id}> binds input='\{input}' but no producer declares as='\{input}'",
        )
    }
    // explicit incoming edge + input binding = ambiguous
    for pair in ctx.edges {
      if str_or_empty(pair.1.attr("to")) == node_id {
        raise invalid(
          "normalize: <\{tag} id=\{node_id}> declares both an explicit incoming edge and input='\{input}' — use one binding style",
        )
      }
    }
    let edge_id = if ctx.has_edge_id(input) {
      input + "@" + node_id
    } else {
      input
    }
    if ctx.has_edge_id(edge_id) {
      raise invalid(
        "normalize: derived named-binding edge id \{edge_id} collides with an existing edge",
      )
    }
    let synthetic = XNode::new("edge")
    synthetic.attrs.set("id", edge_id)
    synthetic.attrs.set("from", producer)
    synthetic.attrs.set("to", node_id)
    ctx.put_edge(edge_id, synthetic)
  }
}

///|
fn find_downs(
  entries : Array[(String, Array[String])],
  key : String,
) -> Array[String]? {
  for pair in entries {
    if pair.0 == key {
      return Some(pair.1)
    }
  }
  None
}

///|
fn lookup(entries : Array[(String, String)], key : String) -> String? {
  for pair in entries {
    if pair.0 == key {
      return Some(pair.1)
    }
  }
  None
}

///|
fn lookup_xnode(entries : Array[(String, XNode)], key : String) -> XNode? {
  for pair in entries {
    if pair.0 == key {
      return Some(pair.1)
    }
  }
  None
}

///|
fn collapse_key_by(ctx : NormCtx) -> Unit raise NormalizeError {
  // keyBy id → downstream set (deterministic downstream-id expansion)
  let key_by_downstream : Array[(String, Array[String])] = []
  for pair in ctx.edges {
    let from = str_or_empty(pair.1.attr("from"))
    let to = str_or_empty(pair.1.attr("to"))
    if ctx.is_key_by(from) {
      let mut entry : Array[String]? = None
      for kv in key_by_downstream {
        if kv.0 == from {
          entry = Some(kv.1)
        }
      }
      match entry {
        Some(list) => if !list.contains(to) { list.push(to) }
        None => key_by_downstream.push((from, [to]))
      }
    }
  }
  let fan_out : Array[String] = []
  let key_by_consumer : Array[String] = []
  let plain : Array[String] = []
  for pair in ctx.edges {
    let to = str_or_empty(pair.1.attr("to"))
    let from = str_or_empty(pair.1.attr("from"))
    if ctx.is_key_by(to) {
      fan_out.push(pair.0)
    } else if ctx.is_key_by(from) {
      key_by_consumer.push(pair.0)
    } else {
      plain.push(pair.0)
    }
  }
  @model.sort_strs(fan_out)
  for id in fan_out {
    let e = lookup_xnode(ctx.edges, id).unwrap()
    let from = str_or_empty(e.attr("from"))
    let key_by_id = str_or_empty(e.attr("to"))
    let downs : Array[String] = match find_downs(key_by_downstream, key_by_id) {
      Some(d) if d.length() > 0 => d
      _ => raise invalid("normalize: keyBy \{key_by_id} has no outgoing edge")
    }
    let key_expr = ctx.key_expr_of(key_by_id).unwrap_or("")
    @model.sort_strs(downs)
    for i, down in downs {
      let edge_id = if i == 0 { id } else { id + "@" + down }
      if i > 0 && ctx.has_edge_id(edge_id) {
        raise invalid(
          "normalize: derived edge id \{edge_id} collides with an existing edge",
        )
      }
      ctx.set_resolved_edge(edge_id, from, down)
      ctx.set_resolved_key(edge_id, key_expr)
      // WI6 canonical: derived edge inherits the X→keyBy physical edge meta
      ctx.set_edge_meta(edge_id, e)
    }
  }
  for id in key_by_consumer {
    let e = lookup_xnode(ctx.edges, id).unwrap()
    let from = str_or_empty(e.attr("from"))
    let to = str_or_empty(e.attr("to"))
    // E3 R2 M2 (WI8): non-FORWARD partition on keyBy→consumer = typed reject
    let declared = e.attr_or("partition", "FORWARD")
    if declared.to_lower() != "forward" {
      raise invalid(
        "normalize: edge \{id} (\{from} -> \{to}) declares partition=\{declared} on a keyBy-to-consumer edge — keyBy flattening enforces HASH+keyExpr; silently dropping a declared partitioning is a grammar error",
      )
    }
    for
      meta in [
        "outputTag", "flowControlPolicy", "queueCapacity", "receiveWindow", "packetSize",
      ] {
      if e.attr(meta) is Some(_) {
        raise invalid(
          "normalize: edge \{id} (\{from} -> \{to}) declares \{meta} on a keyBy-to-consumer edge — fan-out expands to N derived HASH edges where per-edge metadata cannot be uniquely attributed; declare it on the X-to-keyBy physical edge instead",
        )
      }
    }
  }
  for id in plain {
    let e = lookup_xnode(ctx.edges, id).unwrap()
    ctx.set_resolved_edge(
      id,
      str_or_empty(e.attr("from")),
      str_or_empty(e.attr("to")),
    )
    ctx.set_edge_meta(id, e)
  }
}

///|
/// Virtual <window> build point: collapses into its single aggregate/reduce
/// consumer with the inlined WindowSpec (window never becomes a node).
fn collapse_virtual_window(ctx : NormCtx) -> Unit raise NormalizeError {
  let window_ids : Array[String] = []
  for pair in ctx.transform_tags {
    if pair.1 == "window" {
      window_ids.push(pair.0)
    }
  }
  for win_id in window_ids {
    let win_node = ctx.transform_of(win_id).unwrap()
    let outs = ctx.outgoing(win_id)
    if outs.length() != 1 {
      raise invalid(
        "normalize: window \{win_id} must feed exactly one aggregate/reduce consumer, found \{outs.length()}",
      )
    }
    let consumer = ctx.edge_to(outs[0]).unwrap_or("")
    let consumer_tag = ctx.tag_of(consumer).unwrap_or("")
    if consumer_tag != "aggregate" && consumer_tag != "reduce" {
      raise invalid(
        "normalize: window \{win_id} must feed an <aggregate>/<reduce> consumer, found <\{consumer_tag} id=\{consumer}>",
      )
    }
    let ins = ctx.incoming(win_id)
    if ins.length() != 1 {
      raise invalid(
        "normalize: window \{win_id} must have exactly one input, found \{ins.length()}",
      )
    }
    let spec = inline_window(
      ctx,
      str_or_empty(win_node.attr("strategyRef")),
      win_node,
    )
    ctx.set_virtual_window(consumer, spec)
    let in_edge_id = ins[0]
    let in_from = ctx.edge_from(in_edge_id).unwrap_or("")
    ctx.set_resolved_edge(in_edge_id, in_from, consumer)
    ctx.drop_resolved_edge(outs[0])
  }
}

///|
/// strategyRef registry inlining (windowingStrategies) + child overrides →
/// full WindowSpec; declaration values retained as strings.
fn inline_window(
  ctx : NormCtx,
  strategy_ref : String,
  window_node : XNode,
) -> @model.WindowSpec raise NormalizeError {
  let win_id = str_or_empty(window_node.attr("id"))
  let strategies = ctx.root.child_by_tag("windowingStrategies")
  let strategy : XNode? = None
  match strategies {
    Some(s) =>
      for c in s.children {
        if str_or_empty(c.attr("strategyId")) == strategy_ref {
          return inline_window_from(c, window_node)
        }
      }
    None => ()
  }
  let _ = strategy
  raise invalid(
    "normalize: window \{win_id} references unknown strategy \{strategy_ref}",
  )
}

///|
fn inline_window_from(
  strategy : XNode,
  window_node : XNode,
) -> @model.WindowSpec {
  let w : @model.WindowSpec = {
    ty: str_or_empty(strategy.attr("windowFnId")),
    config: Map([]),
    emit: strategy.attr_or("emit", "CLOSE"),
    allowed_lateness_ms: Some(
      parse_long_or(str_or_empty(strategy.attr("allowedLateness")), 0L),
    ),
    watermark: Map([]),
  }
  put_cfg(w, "duration", strategy.attr("duration"))
  put_cfg(w, "slide", strategy.attr("slide"))
  put_cfg(w, "maxDelay", strategy.attr("maxDelay"))
  put_cfg(w, "triggerId", strategy.attr("triggerId"))
  put_cfg(w, "evictorId", strategy.attr("evictorId"))
  put_cfg(w, "earlyResultsPeriod", strategy.attr("earlyResultsPeriod"))
  w.config.set(
    "accumulationMode",
    @model.JStr(strategy.attr_or("accumulationMode", "DISCARDING")),
  )
  put_cfg(w, "triggerId", window_node.child_text("triggerId"))
  put_cfg(w, "evictorId", window_node.child_text("evictorId"))
  put_cfg(w, "earlyResultsPeriod", window_node.child_text("earlyResultsPeriod"))
  match window_node.child_by_tag("allowedLateness") {
    Some(late) => w.allowed_lateness_ms = Some(parse_long_or(late.text, 0L))
    None => ()
  }
  put_cfg(w, "lateData", window_node.attr("lateData"))
  w
}

///|
fn put_cfg(w : @model.WindowSpec, key : String, value : String?) -> Unit {
  match value {
    Some(v) if !v.is_empty() => w.config.set(key, @model.JStr(v))
    _ => ()
  }
}

///|
fn parse_long_or(raw : String, dft : Int64) -> Int64 {
  let mut acc : Int64 = 0
  let mut i = 0
  let n = raw.char_length()
  let mut neg = false
  if n > 0 && code_at(raw, 0) == 45 {
    neg = true
    i = 1
  }
  let mut ok = i < n
  while i < n {
    let c = code_at(raw, i)
    if c < 48 || c > 57 {
      ok = false
      break
    }
    acc = acc * 10L + (c - 48).to_int64()
    i += 1
  }
  if ok {
    if neg {
      -acc
    } else {
      acc
    }
  } else {
    dft
  }
}

///|
fn parse_int_or(raw : String, dft : Int32) -> Int32 {
  let v = parse_long_or(raw, dft.to_int64())
  v.to_int()
}

///|
fn build_streams(ctx : NormCtx) -> Unit raise NormalizeError {
  for pair in ctx.resolved_edges {
    let id = pair.0
    let (from, to) = split_pair(pair.1)
    let e = match ctx.edge_meta(id) {
      Some(m) => m
      None => lookup_xnode(ctx.edges, id).unwrap_or(XNode::new("edge"))
    }
    let s = @model.GraphStream::new(id, from, to)
    let part : @model.EdgePartitioning = match ctx.resolved_key(id) {
      Some(key) => { ty: "HASH", key_expr: Some(key), }
      None =>
        {
          ty: e.attr_or("partition", "FORWARD"),
          key_expr: match e.attr("keyExpr") {
            Some(k) if !k.is_empty() => Some(k)
            _ => None
          },
        }
    }
    s.partitioning = Some(part)
    match e.attr("outputTag") {
      Some(t) if !t.is_empty() => s.output_tag = Some(t)
      _ => ()
    }
    match e.attr("flowControlPolicy") {
      Some(f) if !f.is_empty() => s.flow_control_policy = Some(f)
      _ => ()
    }
    match e.attr("queueCapacity") {
      Some(v) if !v.is_empty() => s.queue_capacity = Some(parse_int_or(v, 0))
      _ => ()
    }
    match e.attr("receiveWindow") {
      Some(v) if !v.is_empty() => s.receive_window = Some(parse_int_or(v, 0))
      _ => ()
    }
    match e.attr("packetSize") {
      Some(v) if !v.is_empty() => s.packet_size = Some(parse_int_or(v, 0))
      _ => ()
    }
    match e.attr("side") {
      Some(side) if !side.is_empty() => {
        let normalized = side.to_lower()
        if normalized != "left" && normalized != "right" {
          let from_e = str_or_empty(e.attr("from"))
          let to_e = str_or_empty(e.attr("to"))
          raise invalid(
            "normalize: edge \{id} (\{from_e} -> \{to_e}) declares side='\{side}' — only 'left'/'right' are valid join sides",
          )
        }
        ctx.set_join_side(id, normalized)
      }
      _ => ()
    }
    ctx.streams.push(s)
  }
}

///|
/// Explicit HASH+keyExpr edge into union/join = typed reject (FDP-8): union
/// carries no keyBy and a join's keys are owned by its joinSpec.
fn reject_hash_into_multi_input(ctx : NormCtx) -> Unit raise NormalizeError {
  for s in ctx.streams {
    let part = match s.partitioning {
      Some(p) => p
      None => continue
    }
    if part.ty != "HASH" {
      continue
    }
    match part.key_expr {
      None => continue
      Some(_) => ()
    }
    let to_tag = ctx.tag_of(s.to_operator).unwrap_or("")
    if to_tag == "union" || to_tag == "join" {
      raise invalid(
        "normalize: stream \{s.id} declares HASH partitioning into <\{to_tag} id=\{s.to_operator}> — a HASH edge into a multi-input node is redundant: union carries no keyBy and a join's keys are owned by its joinSpec (declared keyExpr would be silently replaced)",
      )
    }
  }
}

///|
fn is_participant(ctx : NormCtx, id : String) -> Bool {
  for p in ctx.participants {
    if p == id {
      return true
    }
  }
  false
}

///|
fn has_declared_params(t : XNode) -> Bool {
  match t.child_by_tag("params") {
    Some(p) => p.children.length() > 0
    None => false
  }
}

///|
fn count_key_exprs(exprs : String?) -> Int32 {
  let s = match exprs {
    Some(e) => e
    None => return 0
  }
  if s.is_empty() {
    return 0
  }
  let mut count = 1
  for ch in s {
    if ch.to_int() == 44 {
      count += 1
    }
  }
  count
}

///|
fn build_operators(ctx : NormCtx) -> Unit raise NormalizeError {
  for entry in ctx.transforms {
    let id = entry.0
    let t = entry.1
    let tag = ctx.tag_of(id).unwrap_or("")
    if tag == "source" || tag == "sink" || tag == "keyBy" || tag == "window" {
      continue
    }
    if tag == "sqlTransform" {
      raise EUnsupported(
        "normalize: <sqlTransform id=\{id}> requires SQL-to-IR direct compilation (future WI); not silently skipped",
      )
    }
    let n = @model.GraphNode::new(id, Some(ir_kind(tag)))
    n.parallelism = parse_int_or(t.attr_or("parallelism", "1"), 1)
    n.participant = is_participant(ctx, id)
    match tag {
      "map" | "flatMap" | "filter" | "reduce" => {
        match t.child_text("source") {
          Some(src) if !src.is_empty() =>
            n.params.set("source", @model.JStr(src))
          _ => ()
        }
        put_str_param(n, "bean", t.attr("bean"))
      }
      "custom" => {
        // FDP-13: <params> on <custom> has no execution consumer
        if has_declared_params(t) {
          raise invalid(
            "normalize: <custom id=\{id}> declares <params> — <params> has no execution consumer; configure the custom operator bean instead",
          )
        }
        // R5-AR-02: the execution face is the customType bean
        put_str_param(n, "bean", t.attr("customType"))
      }
      "timestampsAndWatermarks" => {
        put_str_param(
          n,
          "watermarkStrategyBean",
          t.attr("watermarkStrategyBean"),
        )
        match t.child_text("timestampAssigner") {
          Some(v) if !v.is_empty() =>
            n.params.set("timestampAssigner", @model.JStr(v))
          _ => ()
        }
        match t.child_text("watermarkGenerator") {
          Some(v) if !v.is_empty() =>
            n.params.set("watermarkGenerator", @model.JStr(v))
          _ => ()
        }
        n.params.set(
          "watermarkInterval",
          @model.JInt(
            parse_long_or(t.attr_or("watermarkInterval", "200"), 200L),
          ),
        )
      }
      "aggregate" => {
        let aggregator_ref = str_or_empty(t.attr("aggregatorRef"))
        if !aggregator_ref.is_empty() {
          let aggregators = ctx.root.child_by_tag("aggregators")
          let mut agg : XNode? = None
          match aggregators {
            Some(list) =>
              for a in list.children {
                if str_or_empty(a.attr("aggregatorId")) == aggregator_ref {
                  agg = Some(a)
                }
              }
            None => ()
          }
          match agg {
            None =>
              raise invalid(
                "normalize: aggregate \{id} references unknown aggregator \{aggregator_ref}",
              )
            Some(a) => {
              put_str_param(n, "fnId", a.attr("fnId"))
              put_str_param(n, "expr", a.attr("expr"))
              put_str_param(n, "schemaId", a.attr("schemaId"))
            }
          }
        }
        put_str_param(n, "bean", t.attr("bean"))
      }
      "join" => inline_join(ctx, t, n)
      "cep" => {
        put_str_param(n, "patternRef", t.attr("patternRef"))
        put_str_param(n, "bean", t.attr("bean"))
      }
      "sideOutput" => {
        put_str_param(n, "tag", t.attr("tag"))
        put_str_param(n, "condition", t.attr("condition"))
      }
      "process" => put_str_param(n, "bean", t.attr("bean"))
      _ => () // union: no params
    }
    match ctx.virtual_window(id) {
      Some(spec) =>
        if n.window is Some(_) {
          raise invalid(
            "normalize: node \{id} inherits a virtual window but already carries an inline window",
          )
        } else {
          n.window = Some(spec)
        }
      None => ()
    }
    attach_bindings(ctx, n)
    ctx.operators.push(n)
  }
}

///|
fn put_str_param(n : @model.GraphNode, key : String, value : String?) -> Unit {
  match value {
    Some(v) if !v.is_empty() => n.params.set(key, @model.JStr(v))
    _ => ()
  }
}

///|
/// join inline (bounded): joinType required, key arity equal, windowed join
/// INNER/LEFT only, timeout forms mutually exclusive, explicit edge side
/// binding contract (Plan 2648 F-flow-01). Window strategy inlining into
/// params and duration typed parsing = degraded (README).
fn inline_join(
  ctx : NormCtx,
  t : XNode,
  n : @model.GraphNode,
) -> Unit raise NormalizeError {
  let join_node_id = str_or_empty(t.attr("id"))
  let join_ref = str_or_empty(t.attr("joinRef"))
  let joins = ctx.root.child_by_tag("joins")
  let mut join : XNode? = None
  match joins {
    Some(list) =>
      for j in list.children {
        if str_or_empty(j.attr("joinId")) == join_ref {
          join = Some(j)
        }
      }
    None => ()
  }
  let join = match join {
    Some(j) => j
    None =>
      raise invalid(
        "normalize: join \{join_node_id} references unknown joinSpec \{join_ref}",
      )
  }
  let join_type = str_or_empty(join.attr("joinType"))
  if join_type.is_empty() {
    raise invalid(
      "normalize: join spec '\{join_ref}' must declare joinType (INNER/LEFT/RIGHT/FULL)",
    )
  }
  let left_keys = count_key_exprs(join.attr("leftKeyExprs"))
  let right_keys = count_key_exprs(join.attr("rightKeyExprs"))
  if left_keys == 0 || right_keys == 0 {
    raise invalid(
      "normalize: join spec '\{join_ref}' requires non-empty leftKeyExprs and rightKeyExprs (equi-join)",
    )
  }
  if left_keys != right_keys {
    raise invalid(
      "normalize: join spec '\{join_ref}' key count mismatch: leftKeyExprs has \{left_keys}, rightKeyExprs has \{right_keys} (equi-join requires equal arity)",
    )
  }
  let ws_ref = str_or_empty(join.attr("windowStrategyRef"))
  let windowed = !ws_ref.is_empty()
  if windowed && join_type != "INNER" && join_type != "LEFT" {
    raise invalid(
      "normalize: window join '\{join_ref}' supports joinType INNER/LEFT only; \{join_type} window completion is a future evaluation item",
    )
  }
  let symmetric = join.attr("timeout") is Some(_)
  let asymmetric = join.attr("leftTimeout") is Some(_) ||
    join.attr("rightTimeout") is Some(_)
  if windowed && symmetric && asymmetric {
    raise invalid(
      "normalize: join spec '\{join_ref}' declares timeout together with leftTimeout/rightTimeout; use the symmetric timeout or the per-side pair, not both",
    )
  }
  if !windowed && (symmetric || asymmetric) {
    raise invalid(
      "normalize: join spec '\{join_ref}' declares a timeout but no windowStrategyRef; timeouts only apply to window joins",
    )
  }
  n.params.set("joinType", @model.JStr(join_type))
  put_str_param(n, "leftKeyExprs", join.attr("leftKeyExprs"))
  put_str_param(n, "rightKeyExprs", join.attr("rightKeyExprs"))
  // Plan 2648 (F-flow-01): join side contract = explicit edge side binding
  let node_id = str_or_empty(t.attr("id"))
  let in_edges = ctx.incoming(node_id)
  if in_edges.length() != 2 {
    raise invalid(
      "normalize: join \{node_id} requires exactly two incoming edges, found \{in_edges.length()}",
    )
  }
  let mut left_edge : String? = None
  let mut right_edge : String? = None
  for edge_id in in_edges {
    let side = ctx.join_side(edge_id)
    match side {
      None =>
        raise invalid(
          "normalize: join \{node_id} edge \{edge_id} does not declare side=\"left|right\" — the join side contract is the explicit edge side binding (declaration order is not preserved in the canonically id-sorted IR)",
        )
      Some(s) =>
        if s == "left" {
          if left_edge is Some(_) {
            raise invalid(
              "normalize: join \{node_id} declares side='left' on both edges \{left_edge.unwrap_or("")} and \{edge_id}",
            )
          }
          left_edge = Some(edge_id)
        } else {
          if right_edge is Some(_) {
            raise invalid(
              "normalize: join \{node_id} declares side='right' on both edges \{right_edge.unwrap_or("")} and \{edge_id}",
            )
          }
          right_edge = Some(edge_id)
        }
    }
  }
  n.params.set("leftInput", @model.JStr(left_edge.unwrap_or("")))
  n.params.set("rightInput", @model.JStr(right_edge.unwrap_or("")))
  put_str_param(n, "timeout", join.attr("timeout"))
  put_str_param(n, "leftTimeout", join.attr("leftTimeout"))
  put_str_param(n, "rightTimeout", join.attr("rightTimeout"))
}

///|
/// Node input/inputs/outputs/keying binding — the flattened edges are the
/// single source of truth (same rule as GraphIRBuilder.build).
fn attach_bindings(ctx : NormCtx, n : @model.GraphNode) -> Unit {
  let ins = ctx.incoming(n.id)
  let outs = ctx.outgoing(n.id)
  n.outputs = outs
  n.inputs = ins
  n.input = if ins.length() == 1 { Some(ins[0]) } else { None }
  for s in ctx.streams {
    let mut is_in = false
    for sid in ins {
      if sid == s.id {
        is_in = true
      }
    }
    if !is_in {
      continue
    }
    match s.partitioning {
      Some(p) =>
        if p.ty == "HASH" {
          match p.key_expr {
            Some(k) => n.keying = Some({ key_expr: k, max_parallelism: -1, })
            None => ()
          }
        }
      None => ()
    }
  }
}

///|
fn endpoint_max_parallelism(
  id : String,
  t : XNode,
) -> Int32 raise NormalizeError {
  let mp = parse_int_or(t.attr_or("maxParallelism", "0"), 0)
  if mp > 0 {
    raise invalid(
      "normalize: endpoint id=\{id} declares maxParallelism=\{mp} — endpoint maxParallelism has no IR execution consumer (declaration would be silently dropped)",
    )
  }
  mp
}

///|
fn build_sources(ctx : NormCtx) -> Unit raise NormalizeError {
  for entry in ctx.transforms {
    let id = entry.0
    let t = entry.1
    if ctx.tag_of(id).unwrap_or("") != "source" {
      continue
    }
    let s : @model.GraphSourceSpec = {
      id,
      connector: None,
      params: Map([]),
      parallelism: parse_int_or(t.attr_or("parallelism", "1"), 1),
      shardable: false,
      outputs: [],
    }
    put_src_param(s, "bean", t.attr("bean"))
    let source_body = child_text_or_empty(t, "source")
    let script_body = child_text_or_empty(t, "script")
    if !source_body.is_empty() && !script_body.is_empty() {
      raise invalid(
        "normalize: <source id=\{id}> declares both <source> and <script> connector bodies — DSL v2 renames the body to <script>; declare exactly one",
      )
    }
    let body = if !source_body.is_empty() { source_body } else { script_body }
    put_src_param(s, "source", Some(body))
    // WI6: outputType has no IR consumer — typed reject
    match t.child_text("outputType") {
      Some(v) if !v.is_empty() =>
        raise invalid(
          "normalize: <source id=\{id}> declares outputType — it has no IR execution consumer (declaration would be silently dropped)",
        )
      _ => ()
    }
    if has_declared_params(t) {
      raise invalid(
        "normalize: <source id=\{id}> declares <params> — <params> has no execution consumer; configure the source bean constructor/xpl body instead",
      )
    }
    s.params.set(
      "consistencyCapability",
      @model.JStr(t.attr_or("consistencyCapability", "AT_LEAST_ONCE")),
    )
    let rate_rows = parse_long_or(t.attr_or("rateLimitRowsPerSecond", "0"), 0L)
    let rate_bytes = parse_long_or(
      t.attr_or("rateLimitBytesPerSecond", "0"),
      0L,
    )
    if rate_rows < 0L || rate_bytes < 0L {
      raise invalid(
        "normalize: <source id=\{id}> declares a negative rateLimit (rows=\{rate_rows}, bytes=\{rate_bytes}) — rate limits must be >= 0",
      )
    }
    s.params.set("rateLimitRowsPerSecond", @model.JInt(rate_rows))
    s.params.set("rateLimitBytesPerSecond", @model.JInt(rate_bytes))
    let table_id = str_or_empty(t.attr("tableId"))
    if !table_id.is_empty() {
      s.params.set("declaredTableId", @model.JStr(table_id))
    }
    s.params.set(
      "maxParallelism",
      @model.JInt(endpoint_max_parallelism(id, t).to_int64()),
    )
    s.outputs = ctx.outgoing(id)
    ctx.sources.push(s)
  }
}

///|
fn put_src_param(
  s : @model.GraphSourceSpec,
  key : String,
  value : String?,
) -> Unit {
  match value {
    Some(v) if !v.is_empty() => s.params.set(key, @model.JStr(v))
    _ => ()
  }
}

///|
fn put_sink_param(
  s : @model.GraphSinkSpec,
  key : String,
  value : String?,
) -> Unit {
  match value {
    Some(v) if !v.is_empty() => s.params.set(key, @model.JStr(v))
    _ => ()
  }
}

///|
fn child_text_or_empty(t : XNode, tag : String) -> String {
  match t.child_text(tag) {
    Some(v) => v
    None => ""
  }
}

///|
fn build_sinks(ctx : NormCtx) -> Unit raise NormalizeError {
  for entry in ctx.transforms {
    let id = entry.0
    let t = entry.1
    if ctx.tag_of(id).unwrap_or("") != "sink" {
      continue
    }
    let s : @model.GraphSinkSpec = {
      id,
      connector: None,
      params: Map([]),
      parallelism: parse_int_or(t.attr_or("parallelism", "1"), 1),
      input: None,
      participant: is_participant(ctx, id),
      commit_protocol: None,
    }
    put_sink_param(s, "bean", t.attr("bean"))
    put_sink_param(s, "source", t.child_text("source"))
    match t.child_text("inputType") {
      Some(v) if !v.is_empty() =>
        raise invalid(
          "normalize: <sink id=\{id}> declares inputType — it has no IR execution consumer (declaration would be silently dropped)",
        )
      _ => ()
    }
    if has_declared_params(t) {
      raise invalid(
        "normalize: <sink id=\{id}> declares <params> — <params> has no execution consumer; configure the sink bean constructor/xpl body instead",
      )
    }
    let capability = t.attr_or("consistencyCapability", "AT_LEAST_ONCE")
    s.params.set("consistencyCapability", @model.JStr(capability))
    s.params.set(
      "maxParallelism",
      @model.JInt(endpoint_max_parallelism(id, t).to_int64()),
    )
    // commitProtocol = canonical hyphen form of the capability enum name
    let mut protocol = capability.to_lower()
    protocol = protocol.replace_all(old="_", new="-")
    s.commit_protocol = Some(protocol)
    let ins = ctx.incoming(id)
    if ins.length() != 1 {
      raise invalid(
        "normalize: sink \{id} must have exactly one incoming edge, got \{ins.length()}",
      )
    }
    s.input = Some(ins[0])
    ctx.sinks.push(s)
  }
}

///|
fn build_patterns(ctx : NormCtx) -> Unit raise NormalizeError {
  let registry : Array[(String, XNode)] = []
  match ctx.root.child_by_tag("patterns") {
    Some(list) =>
      for p in list.children {
        registry.push((str_or_empty(p.attr("name")), p))
      }
    None => ()
  }
  let find_pattern = fn(name : String) -> XNode? {
    for pair in registry {
      if pair.0 == name {
        return Some(pair.1)
      }
    }
    None
  }
  for entry in ctx.transforms {
    let id = entry.0
    let t = entry.1
    if ctx.tag_of(id).unwrap_or("") != "cep" {
      continue
    }
    match t.child_by_tag("patterns") {
      Some(children) if children.children.length() > 0 => {
        let pattern_ref = str_or_empty(t.attr("patternRef"))
        if !pattern_ref.is_empty() {
          raise invalid(
            "normalize: cep \{id} declares both patternRef and <pattern> children — mutually exclusive shapes",
          )
        }
        for child in children.children {
          let name = str_or_empty(child.attr("name"))
          let pattern_node = match find_pattern(name) {
            Some(p) => p
            None =>
              raise invalid(
                "normalize: cep \{id} references unknown pattern \{name}",
              )
          }
          let spec : @model.GraphPatternSpec = {
            id: id + "@" + name,
            operator_id: Some(id),
            spec: Map([("xml", @model.JStr(pattern_node.xml()))]),
            output: opt_str(child.attr("as")),
          }
          let child_bean = str_or_empty(child.attr("bean"))
          if !child_bean.is_empty() {
            spec.spec.set("bean", @model.JStr(child_bean))
          }
          ctx.patterns.push(spec)
        }
      }
      _ => {
        let pattern_ref = str_or_empty(t.attr("patternRef"))
        if pattern_ref.is_empty() {
          raise invalid(
            "normalize: cep \{id} declares neither patternRef nor <pattern> children — one of the two shapes is required",
          )
        }
        let pattern_node = match find_pattern(pattern_ref) {
          Some(p) => p
          None =>
            raise invalid(
              "normalize: cep \{id} references unknown pattern \{pattern_ref}",
            )
        }
        let spec : @model.GraphPatternSpec = {
          id: pattern_ref,
          operator_id: Some(id),
          spec: Map([("xml", @model.JStr(pattern_node.xml()))]),
          output: None,
        }
        let outs = ctx.outgoing(id)
        if outs.length() > 0 {
          spec.output = Some(outs[0])
        }
        ctx.patterns.push(spec)
      }
    }
  }
}

///|
fn opt_str(v : String?) -> String? {
  match v {
    Some(s) if !s.is_empty() => Some(s)
    _ => None
  }
}

///|
fn build_lifecycle(ctx : NormCtx) -> Unit {
  for tag in ["onStart", "onEnd", "onError"] {
    match ctx.root.child_by_tag(tag) {
      Some(n) => ctx.lifecycle.set(tag, @model.JStr(n.text))
      None => ()
    }
  }
}

///|
fn sorted_nodes(items : Array[@model.GraphNode]) -> Array[@model.GraphNode] {
  let out = copy_arr(items)
  @model.insertion_sort(out, fn(a, b) { string_compare(a.id, b.id) })
  out
}

///|
fn sorted_streams(
  items : Array[@model.GraphStream],
) -> Array[@model.GraphStream] {
  let out = copy_arr(items)
  @model.insertion_sort(out, fn(a, b) { string_compare(a.id, b.id) })
  out
}

///|
fn sorted_sources(
  items : Array[@model.GraphSourceSpec],
) -> Array[@model.GraphSourceSpec] {
  let out = copy_arr(items)
  @model.insertion_sort(out, fn(a, b) { string_compare(a.id, b.id) })
  out
}

///|
fn sorted_sinks(
  items : Array[@model.GraphSinkSpec],
) -> Array[@model.GraphSinkSpec] {
  let out = copy_arr(items)
  @model.insertion_sort(out, fn(a, b) { string_compare(a.id, b.id) })
  out
}

///|
fn sorted_patterns(
  items : Array[@model.GraphPatternSpec],
) -> Array[@model.GraphPatternSpec] {
  let out = copy_arr(items)
  @model.insertion_sort(out, fn(a, b) { string_compare(a.id, b.id) })
  out
}

///|
fn sorted_states(
  items : Array[@model.GraphStateDecl],
) -> Array[@model.GraphStateDecl] {
  let out = copy_arr(items)
  @model.insertion_sort(out, fn(a, b) { string_compare(a.name, b.name) })
  out
}

///|
fn[T] copy_arr(items : Array[T]) -> Array[T] {
  let out : Array[T] = []
  for x in items {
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
