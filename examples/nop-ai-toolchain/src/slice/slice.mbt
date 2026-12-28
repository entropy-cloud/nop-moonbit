///|
// wi7at 竖切片（M3-WI7）：离线链路 code → jq → ai 的组装面。
// 全链零宿主依赖：表达式文本内置、JSON 投影经 nop-serialization、向量仅由
// CodeIndex/AnalysisReport 计数派生（禁外部 embedding——plan Draft Review
// Record 裁决④）。

///|
// 链路输入：XLang 表达式文本（unit id = 可调用名 → finish() 按 id 重解边）。
// 依赖链：order_flow → apply_tax → calc_total；legacy_helper → legacy_step
// （无 legacy_step 单元 = 未解析边 + 死单元）。
pub fn unit_texts() -> Array[(String, String)] {
  [
    ("calc_total", "price * qty"),
    ("apply_tax", "calc_total(amount, rate) + shipping"),
    ("order_flow", "apply_tax(order_total, tax_rate)"),
    ("legacy_helper", "legacy_step(x)"),
  ]
}

///|
// ① 索引：XLang 表达式文本 → parse_call_expr → IndexBuilder → CodeIndex。
pub fn build_index() -> @index.CodeIndex raise {
  let builder = @index.IndexBuilder::new()
  for entry in unit_texts() {
    builder.add_unit_text(entry.0, entry.1)
  }
  builder.finish()
}

///|
// ② 分析：entries 出发的可达/死单元/环。
pub fn analyze_index(
  idx : @index.CodeIndex,
  entries : Array[String],
) -> @analysis.AnalysisReport raise {
  @analysis.analyze(idx, entries, @analysis.MAX_DEPTH)
}

///|
// SymbolKind → 投影名（与 jq 查询面约定的封闭词表）。
pub fn kind_name(kind : @index.SymbolKind) -> String {
  match kind {
    @index.CallTarget => "CallTarget"
    @index.Variable => "Variable"
    @index.Member => "Member"
    @index.Unit => "Unit"
  }
}

///|
// ③ JSON 投影：索引/分析统计 → nop-serialization `Value`（@value = nop-core/value，
// 与 nop-jq eval 同域）→ to_json 文本。全部字段纯由 CodeIndex/AnalysisReport 派生。
pub fn project_stats(
  idx : @index.CodeIndex,
  report : @analysis.AnalysisReport,
) -> @value.Value {
  let mut call_targets = 0
  let mut variables = 0
  let mut members = 0
  let mut units = 0
  for s in idx.symbols {
    match s.kind {
      @index.CallTarget => call_targets = call_targets + 1
      @index.Variable => variables = variables + 1
      @index.Member => members = members + 1
      @index.Unit => units = units + 1
    }
  }
  let mut resolved_edges = 0
  for e in idx.call_edges {
    if e.resolved {
      resolved_edges = resolved_edges + 1
    }
  }
  let symbol_rows : Array[@value.Value] = []
  for s in idx.symbols {
    symbol_rows.push(
      @value.VMap({
        "id": @value.VStr(s.id),
        "name": @value.VStr(s.name),
        "kind": @value.VStr(kind_name(s.kind)),
        "unit_id": @value.VStr(s.unit_id),
      }),
    )
  }
  let dead_values : Array[@value.Value] = []
  for d in report.dead_units {
    dead_values.push(@value.VStr(d))
  }
  @value.VMap({
    "unit_count": @value.VInt(units.to_int64()),
    "symbol_count": @value.VInt(idx.symbols.length().to_int64()),
    "call_target_count": @value.VInt(call_targets.to_int64()),
    "variable_count": @value.VInt(variables.to_int64()),
    "member_count": @value.VInt(members.to_int64()),
    "call_edge_count": @value.VInt(idx.call_edges.length().to_int64()),
    "resolved_edge_count": @value.VInt(resolved_edges.to_int64()),
    "dead_count": @value.VInt(report.dead_units.length().to_int64()),
    "dead_units": @value.VList(dead_values),
    "symbols": @value.VList(symbol_rows),
  })
}

///|
// 投影 Value → JSON 文本（nop-serialization to_json → stringify）。
pub fn stats_json_text(stats : @value.Value) -> String {
  @json.to_json(stats).stringify()
}

///|
// ④ 向量派生（裁决④）：仅由索引面计数投影 Array[Double]——
// [units, symbols, call_targets, call_edges, resolved_edges, dead_count]。
pub fn derive_vector(
  idx : @index.CodeIndex,
  report : @analysis.AnalysisReport,
) -> Array[Double] {
  let mut units = 0
  let mut call_targets = 0
  for s in idx.symbols {
    match s.kind {
      @index.Unit => units = units + 1
      @index.CallTarget => call_targets = call_targets + 1
      _ => ()
    }
  }
  let mut resolved_edges = 0
  for e in idx.call_edges {
    if e.resolved {
      resolved_edges = resolved_edges + 1
    }
  }
  [
    units.to_double(),
    idx.symbols.length().to_double(),
    call_targets.to_double(),
    idx.call_edges.length().to_double(),
    resolved_edges.to_double(),
    report.dead_units.length().to_double(),
  ]
}

///|
// ⑤ ai 契约：查询结果计数注入 AgentPlan（SUCCESS/NonGoal 数据引用 jq 面值）。
pub fn build_plan(jq_call_target_count : Int32) -> @contract.AgentPlan {
  {
    name: "wi7-toolchain-slice",
    goal: "Offline toolchain slice: index XLang texts, project stats, query with jq, retrieve with index-derived vectors",
    model: None,
    scope: None,
    targets: [{ name: "examples/nop-ai-toolchain", kind: Some("example"), }],
    trigger: None,
    gate_on_fail: None,
    closure: Some({
      summary: Some("slice chain validated offline"),
      artifacts: [],
    }),
    success_criteria: [
      {
        description: "jq CallTarget filter returns exactly " +
        jq_call_target_count.to_string() +
        " rows",
        check: Some("jq"),
      },
    ],
    non_goals: [
      {
        name: "llm-http-live-call",
        reason: Some("host face per plan Non-Goals"),
      },
    ],
    errors: [],
  }
}

///|
// 收集 AiError 文本（失败路径断言辅助）。
pub fn ai_error_text(err : @gateway.AiError) -> String {
  match err {
    @gateway.ENoCandidate(msg) => "ENoCandidate:" + msg
    @gateway.EBadConfig(msg) => "EBadConfig:" + msg
    @gateway.ERetryBudgetExhausted(msg) => "ERetryBudgetExhausted:" + msg
    @gateway.EUnknown(msg) => "EUnknown:" + msg
  }
}

///|
// ②' 冒烟（独立断言，非链路面）：nop-codec crc32 校验投影 JSON 文本。
pub fn crc32_of_text(text : String) -> UInt32 {
  let bytes : FixedArray[Byte] = FixedArray::makei(text.length(), fn(_) {
    b'\x00'
  })
  let mut i = 0
  for c in text {
    bytes[i] = (c.to_int() & 0xFF).to_byte()
    i = i + 1
  }
  @prims.crc32(bytes)
}

///|
// ③' 冒烟（独立断言，非链路面）：nop-http 二进制上传 header 组装纯函数。
pub fn binary_upload_request(
  file_name : String,
  file_length : Int64,
  sha256_hex : String,
) -> @http.HttpRequest {
  @http.assemble_binary_upload(
    @http.default_upload_options(),
    file_name,
    file_length,
    sha256_hex,
  )
}
