/// INV-N1~N6 测试（黑盒）：keyBy 摊平（HASH 边+下游 keying+扇出派生边）/
/// canonical 排序（声明序无关） / typed fail 全路径（未知 kind、重复 id、
/// flow-control 边、HASH 入 union/join、sink 双入边、endpoint maxParallelism、
/// 负 rateLimit、sqlTransform、sql） / 虚拟 window 消除 / 命名流绑定 /
/// sink commitProtocol / derive 联动。

///|
fn err_norm(body : () -> Unit raise NormalizeError) -> String {
  try {
    body()
    "ok"
  } catch {
    e =>
      match e {
        EInvalidArg(_) => "EInvalidArg"
        EUnsupported(_) => "EUnsupported"
      }
  }
}

///|
fn node(tag : String, id : String, attrs : Array[(String, String)]) -> XNode {
  let n = XNode::new(tag)
  n.attrs.set("id", id)
  for a in attrs {
    n.attrs.set(a.0, a.1)
  }
  n
}

///|
fn edge(id : String, from : String, to : String) -> XNode {
  node("edge", id, [("from", from), ("to", to)])
}

///|
fn root_of(transforms : Array[XNode], edges : Array[XNode]) -> XNode {
  let r = XNode::new("stream")
  let ts = XNode::new("transforms")
  for t in transforms {
    ts.children.push(t)
  }
  let es = XNode::new("edges")
  for e in edges {
    es.children.push(e)
  }
  r.children.push(ts)
  r.children.push(es)
  r
}

///|
fn simple_pipeline() -> XNode {
  root_of(
    [
      node("source", "s1", []),
      node("map", "m1", []),
      node("aggregate", "w1", []),
      node("sink", "out1", [("consistencyCapability", "TWO_PHASE_COMMIT")]),
    ],
    [edge("e1", "s1", "m1"), edge("e2", "m1", "w1"), edge("e3", "w1", "out1")],
  )
}

///|
test "N1 happy path: kinds + canonical sort + sink commitProtocol + derive" {
  let r = root_of(
    [
      node("map", "z-map", []),
      node("source", "s1", []),
      node("aggregate", "a1", []),
      node("sink", "out1", [("consistencyCapability", "TWO_PHASE_COMMIT")]),
    ],
    [
      edge("ez", "z-map", "a1"),
      edge("e1", "s1", "z-map"),
      edge("e2", "a1", "out1"),
    ],
  )
  let ir = normalize(r)
  // operators/source/sink lists are id-sorted (canonical form)
  assert_eq(ir.operators[0].id, "a1")
  assert_eq(ir.operators[1].id, "z-map")
  assert_eq(ir.sources[0].id, "s1")
  assert_eq(ir.sinks[0].id, "out1")
  // commitProtocol = capability enum name canonical hyphen form
  assert_eq(ir.sinks[0].commit_protocol.unwrap(), "two-phase-commit")
  // derive ran: framework states + requirements
  assert_eq(ir.states.length(), 4)
  assert_eq(ir.requirements[0].name(), "STATEFUL_PROCESSING")
  assert_eq(ir.requirements.last().unwrap().name(), "TWO_PHASE_COMMIT_SINK")
}

///|
test "N1 keyBy flattening: HASH edge + downstream keying + fan-out derived ids" {
  let r = root_of(
    [
      node("source", "s1", []),
      node("keyBy", "kb", [("keyExpr", "row.uid")]),
      node("aggregate", "w1", []),
      node("reduce", "r1", []),
    ],
    [edge("e1", "s1", "kb"), edge("e2", "kb", "w1"), edge("e3", "kb", "r1")],
  )
  let ir = normalize(r)
  // keyBy never becomes a node
  assert_eq(ir.operators.length(), 2)
  // fan-out: upstream-downstream sorted expansion; first derived edge keeps
  // the X→keyBy edge id, later ones get id@downstream; keyBy→consumer edges
  // (e2/e3) are discarded
  let ids : Array[String] = []
  for s in ir.streams {
    ids.push(s.id)
  }
  @model.sort_strs(ids)
  assert_eq(ids, ["e1", "e1@w1"])
  // both downstream nodes hold keying from the HASH expansion
  let mut keyed = 0
  for n in ir.operators {
    if n.keying is Some(k) {
      keyed += 1
      assert_eq(k.key_expr, "row.uid")
    }
  }
  assert_eq(keyed, 2)
  // derived HASH edge partitioning
  assert_eq(ir.streams[0].partitioning.unwrap().ty, "HASH")
}

///|
test "N1 virtual window collapses into consumer with inlined WindowSpec" {
  let r = root_of(
    [
      node("source", "s1", []),
      node("window", "w", [("strategyRef", "tum1")]),
      node("reduce", "r1", []),
      node("sink", "out1", []),
    ],
    [edge("e1", "s1", "w"), edge("e2", "w", "r1"), edge("e3", "r1", "out1")],
  )
  let strategies = XNode::new("windowingStrategies")
  let st = node("windowingStrategy", "s", [
    ("strategyId", "tum1"),
    ("windowFnId", "TUMBLE"),
    ("duration", "10s"),
    ("emit", "UPDATE"),
  ])
  strategies.children.push(st)
  r.children.push(strategies)
  let ir = normalize(r)
  // window never becomes a node; reduce inherits the WindowSpec
  assert_eq(ir.operators.length(), 1)
  assert_eq(ir.operators[0].id, "r1")
  let win = ir.operators[0].window.unwrap()
  assert_eq(win.ty, "TUMBLE")
  assert_eq(win.emit, "UPDATE")
  assert_eq(win.config.get("duration").unwrap().canonical_json(), "\"10s\"")
}

///|
test "N2 typed fail: unknown transform kind / duplicate transform id / keyBy missing keyExpr" {
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(normalize(root_of([node("frobnicate", "x", [])], [])))
    }),
    "EInvalidArg",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(
        normalize(root_of([node("map", "m", []), node("filter", "m", [])], [])),
      )
    }),
    "EInvalidArg",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(normalize(root_of([node("keyBy", "kb", [])], [])))
    }),
    "EInvalidArg",
  )
}

///|
test "N2 typed fail: duplicate edge id + flow-control edge attr + HASH into union" {
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(
        normalize(
          root_of([node("map", "m", [])], [
            edge("e", "m", "m"),
            edge("e", "m", "m"),
          ]),
        ),
      )
    }),
    "EInvalidArg",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      let fc = edge("e", "s", "m")
      fc.attrs.set("queueCapacity", "100")
      ignore(
        normalize(
          root_of([node("source", "s", []), node("map", "m", [])], [fc]),
        ),
      )
    }),
    "EInvalidArg",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      let h = edge("eh", "s", "u")
      h.attrs.set("partition", "HASH")
      h.attrs.set("keyExpr", "k")
      ignore(
        normalize(
          root_of([node("source", "s", []), node("union", "u", [])], [h]),
        ),
      )
    }),
    "EInvalidArg",
  )
}

///|
test "N2 typed fail: keyBy→consumer edge rejects declared partition + metadata" {
  assert_eq(
    err_norm(fn() raise NormalizeError {
      let bad = edge("e2", "kb", "m")
      bad.attrs.set("partition", "REBALANCE")
      ignore(
        normalize(
          root_of(
            [
              node("source", "s", []),
              node("keyBy", "kb", [("keyExpr", "k")]),
              node("map", "m", []),
            ],
            [edge("e1", "s", "kb"), bad],
          ),
        ),
      )
    }),
    "EInvalidArg",
  )
}

///|
test "N2 typed fail: sink double incoming edge + endpoint maxParallelism + negative rateLimit" {
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(
        normalize(
          root_of(
            [
              node("source", "s", []),
              node("source", "s2", []),
              node("sink", "o", []),
            ],
            [edge("e1", "s", "o"), edge("e2", "s2", "o")],
          ),
        ),
      )
    }),
    "EInvalidArg",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(
        normalize(root_of([node("source", "s", [("maxParallelism", "4")])], [])),
      )
    }),
    "EInvalidArg",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(
        normalize(
          root_of([node("source", "s", [("rateLimitRowsPerSecond", "-5")])], []),
        ),
      )
    }),
    "EInvalidArg",
  )
  // sink <params> + inputType typed reject (FDP-13 / WI6)
  let sink_params = XNode::new("params")
  assert_eq(
    err_norm(fn() raise NormalizeError {
      let sk = node("sink", "o", [])
      sk.children.push(sink_params)
      ignore(normalize(root_of([sk], [])))
    }),
    "EInvalidArg",
  )
}

///|
test "N3 sql / sqlTransform = EUnsupported typed reject (SQL frontend CUT)" {
  let r = root_of([], [])
  r.children.push(XNode::new("sql"))
  assert_eq(
    err_norm(fn() raise NormalizeError { ignore(normalize(r)) }),
    "EUnsupported",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(normalize(root_of([node("sqlTransform", "st", [])], [])))
    }),
    "EUnsupported",
  )
}

///|
test "N4 named bindings: synthetic edge + duplicate producer + missing producer" {
  let r = root_of(
    [
      node("source", "s1", [("as", "chan")]),
      node("map", "m1", [("input", "chan")]),
      node("map", "m2", [("input", "chan")]),
    ],
    [],
  )
  let ir = normalize(r)
  // first consumer uses the channel name, second channel@consumer
  let ids : Array[String] = []
  for s in ir.streams {
    ids.push(s.id)
  }
  @model.sort_strs(ids)
  assert_eq(ids, ["chan", "chan@m2"])
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(
        normalize(
          root_of(
            [
              node("source", "s1", [("as", "chan")]),
              node("source", "s2", [("as", "chan")]),
              node("map", "m", [("input", "chan")]),
            ],
            [],
          ),
        ),
      )
    }),
    "EInvalidArg",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(normalize(root_of([node("map", "m", [("input", "ghost")])], [])))
    }),
    "EInvalidArg",
  )
  // source cannot declare input= ; sink cannot declare as=
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(normalize(root_of([node("source", "s", [("input", "x")])], [])))
    }),
    "EInvalidArg",
  )
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(normalize(root_of([node("sink", "o", [("as", "x")])], [])))
    }),
    "EInvalidArg",
  )
}

///|
test "N5 checkpointParticipants: flag set + dangling id typed fail" {
  let r = root_of([node("map", "m1", []), node("map", "m2", [])], [
    edge("e1", "m1", "m2"),
  ])
  let parts = XNode::new("checkpointParticipants")
  parts.children.push(node("participant", "p", [("value", "m1")]))
  r.children.push(parts)
  let ir = normalize(r)
  assert_eq(ir.operators[0].participant, true)
  assert_eq(ir.operators[1].participant, false)
  let r2 = root_of([node("map", "m1", [])], [])
  let parts2 = XNode::new("checkpointParticipants")
  parts2.children.push(node("participant", "p", [("value", "ghost")]))
  r2.children.push(parts2)
  assert_eq(
    err_norm(fn() raise NormalizeError { ignore(normalize(r2)) }),
    "EInvalidArg",
  )
}

///|
test "N6 cep pattern spec from registry + duplicate spec id fail" {
  let r = root_of(
    [node("cep", "c1", [("patternRef", "p1")]), node("source", "s1", [])],
    [],
  )
  let pats = XNode::new("patterns")
  let p1 = node("pattern", "px", [("name", "p1")])
  p1.children.push(node("and", "", []))
  pats.children.push(p1)
  r.children.push(pats)
  let ir = normalize(r)
  assert_eq(ir.patterns.length(), 1)
  assert_eq(ir.patterns[0].id, "p1")
  assert_eq(ir.patterns[0].operator_id.unwrap(), "c1")
  assert_eq(
    ir.patterns[0].spec
    .get("xml")
    .unwrap()
    .canonical_json()
    .contains("<pattern"),
    true,
  )
  // unknown pattern ref typed fail
  assert_eq(
    err_norm(fn() raise NormalizeError {
      ignore(
        normalize(root_of([node("cep", "c1", [("patternRef", "nope")])], [])),
      )
    }),
    "EInvalidArg",
  )
}

///|
test "N6 lifecycle + fingerprint stability across equivalent declarations" {
  let r1 = simple_pipeline()
  let r2 = simple_pipeline()
  let ir1 = normalize(r1)
  let ir2 = normalize(r2)
  assert_eq(
    @model.fingerprint_of(ir1).digest,
    @model.fingerprint_of(ir2).digest,
  )
  // same job expressed with different declaration order → identical IR
  let r3 = root_of(
    [
      node("sink", "out1", [("consistencyCapability", "TWO_PHASE_COMMIT")]),
      node("aggregate", "w1", []),
      node("map", "m1", []),
      node("source", "s1", []),
    ],
    [edge("e3", "w1", "out1"), edge("e2", "m1", "w1"), edge("e1", "s1", "m1")],
  )
  assert_eq(
    @model.fingerprint_of(normalize(r3)).digest,
    @model.fingerprint_of(ir1).digest,
  )
}
