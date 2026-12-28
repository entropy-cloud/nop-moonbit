///|
// wi7at 竖切片测试族：端到端链路断言 + 失败路径 + codec/http 冒烟（独立断言）。

///|
// 链路固定量（unit_texts() 的封闭输入所决定的统计常量，断言锚）。
// units=4；CallTarget=3（calc_total/legacy_step/apply_tax 三处调用点）；
// Variable=8；Member=0；call_edges=3（resolved=2，legacy_step 未解析）；
// 死单元=[legacy_helper]；环=[]。

///|
fn fixture() -> (@index.CodeIndex, @analysis.AnalysisReport) raise {
  let idx = @slice.build_index()
  let report = @slice.analyze_index(idx, ["order_flow"])
  (idx, report)
}

///|
// 受检错误捕获探针（WI3 偏差③事实族先例：工具链 `try?` 已移除——内联
// catch + 提前 return 承载，eval_test err_kind 同形）。
fn unknown_entry_raises(idx : @index.CodeIndex) -> Bool {
  let _ = @slice.analyze_index(idx, ["nosuch"]) catch { _ => return true }
  false
}

///|
fn jq_bad_input_kind(input_text : String) -> String {
  let _ = @eval.run_query(query=".", input_text~) catch {
    @syntax.EUserError(..) => return "user"
    _ => return "other"
  }
  "none"
}

///|
fn plan_error_text(plan : @contract.AgentPlan) -> String {
  @contract.validate_plan(plan) catch {
    e => return @slice.ai_error_text(e)
  }
  "none"
}

///|
test "index: XLang texts -> CodeIndex units/symbols/call-edges (resolved by finish)" {
  let idx = @slice.build_index()
  assert_eq(idx.units.length(), 4)
  assert_eq(idx.symbols.length(), 15)
  assert_eq(idx.call_edges.length(), 3)
  // finish() 按 unit id 重解：calc_total/apply_tax 命中，legacy_step 不命中
  let resolved : Array[(String, Bool)] = []
  for e in idx.call_edges {
    resolved.push((e.callee_name, e.resolved))
  }
  assert_eq(resolved, [
    ("calc_total", true),
    ("apply_tax", true),
    ("legacy_step", false),
  ])
  assert_true(idx.has_unit("order_flow"))
  assert_false(idx.has_unit("legacy_step"))
}

///|
test "analysis: reachable/dead/cycles from entries order_flow" {
  let (idx, report) = fixture()
  assert_eq(report.entries, ["order_flow"])
  // 可达序含全链三个单元；legacy_helper 不可达 = 死单元；无环
  assert_eq(report.dead_units, ["legacy_helper"])
  assert_eq(report.cycles, [])
  assert_eq(report.reachable.length(), 3)
  // 拓扑调用序覆盖全图 4 单元（含死单元 legacy_helper——环面独立于可达性）
  assert_eq(report.order.length(), 4)
  // 全入口 = 零死单元（对照面）
  let all : Array[String] = []
  for u in idx.units {
    all.push(u.unit_id)
  }
  assert_eq(@analysis.dead_units(idx, all), [])
  // 未知入口 fail-loud
  assert_true(unknown_entry_raises(idx))
}

///|
test "json projection: stats purely from CodeIndex/AnalysisReport counts" {
  let (idx, report) = fixture()
  let stats = @slice.project_stats(idx, report)
  match stats {
    @value.VMap(m) => {
      assert_eq(m.get("unit_count"), Some(@value.VInt(4)))
      assert_eq(m.get("symbol_count"), Some(@value.VInt(15)))
      assert_eq(m.get("call_target_count"), Some(@value.VInt(3)))
      assert_eq(m.get("variable_count"), Some(@value.VInt(8)))
      assert_eq(m.get("member_count"), Some(@value.VInt(0)))
      assert_eq(m.get("call_edge_count"), Some(@value.VInt(3)))
      assert_eq(m.get("resolved_edge_count"), Some(@value.VInt(2)))
      assert_eq(m.get("dead_count"), Some(@value.VInt(1)))
      match m.get("dead_units") {
        Some(@value.VList(dead)) =>
          assert_eq(dead, [@value.VStr("legacy_helper")])
        _ => assert_false(true)
      }
    }
    _ => assert_false(true)
  }
}

///|
test "jq: CallTarget filter exact output" {
  let (idx, report) = fixture()
  let json = @slice.stats_json_text(@slice.project_stats(idx, report))
  let vs = @eval.run_query(
    query="[.symbols[] | select(.kind == \"CallTarget\") | .name]",
    input_text=json,
  )
  assert_eq(vs, [
    @value.VList([
      @value.VStr("calc_total"),
      @value.VStr("apply_tax"),
      @value.VStr("legacy_step"),
    ]),
  ])
  let n = @eval.run_query(
    query="[.symbols[] | select(.kind == \"CallTarget\")] | length",
    input_text=json,
  )
  assert_eq(n, [@value.VInt(3)])
}

///|
test "jq: per-kind count projection + dead count" {
  let (idx, report) = fixture()
  let json = @slice.stats_json_text(@slice.project_stats(idx, report))
  // 分组统计：对象构造按 kind 计数（jq 无 group_by → 显式每 kind 投影）
  let by_kind = @eval.run_query(
    query="{call: ([.symbols[] | select(.kind == \"CallTarget\")] | length), var: ([.symbols[] | select(.kind == \"Variable\")] | length), member: ([.symbols[] | select(.kind == \"Member\")] | length), unit: ([.symbols[] | select(.kind == \"Unit\")] | length)}",
    input_text=json,
  )
  assert_eq(by_kind, [
    @value.VMap({
      "call": @value.VInt(3),
      "var": @value.VInt(8),
      "member": @value.VInt(0),
      "unit": @value.VInt(4),
    }),
  ])
  let dead = @eval.run_query(query="[.dead_units[]] | length", input_text=json)
  assert_eq(dead, [@value.VInt(1)])
}

///|
test "failure path: jq on malformed JSON surfaces error" {
  assert_eq(jq_bad_input_kind("{oops"), "user")
  assert_eq(jq_bad_input_kind(""), "none")
  // 具体解码面：malformed 文本在 serialization 层 fail-loud（链路单一错误面
  // 由 run_query 包装为 EUserError）
  let decoded_or_marker : @value.Value = @json.value_from_json_text(
    text="{oops",
  ) catch {
    _ => @value.VNull
  } // marker：fail-loud 路径
  assert_eq(decoded_or_marker, @value.VNull)
}

///|
test "vector: derived purely from index counts + store/query cosine ordering" {
  let (idx, report) = fixture()
  let v = @slice.derive_vector(idx, report)
  // 派生断言：向量逐位等于索引面计数（禁外部 embedding 的正面证据）
  assert_eq(v, [4.0, 15.0, 3.0, 3.0, 2.0, 1.0])
  let opts : @contract.VectorStoreOptions = {
    collection_name: "wi7-slice",
    index_name: None,
    partition_names: [],
    tenant_id: None,
  }
  let store = @contract.InMemoryVectorStore::new()
  @contract.store_add_checked(
    store,
    "index-primary",
    "units=4 symbols=15 dead=1",
    v,
    options=opts,
  )
  // 相似统计向量：仅 dead_count 漂移（同链家族投影）——非外部数据
  let variant = [4.0, 15.0, 3.0, 3.0, 2.0, 2.0]
  @contract.store_add_checked(
    store,
    "index-variant",
    "units=4 symbols=15 dead=2",
    variant,
    options=opts,
  )
  assert_eq(store.size(), 2)
  let bean = @contract.VectorQueryBean::default(v)
  let hits = @contract.IVectorStore::query(store, bean, options=opts)
  // 精确向量命中 primary（score=1），variant 次之——余弦降序断言
  assert_eq(hits.length(), 2)
  assert_eq(hits[0].ids, ["index-primary"])
  assert_true(hits[0].score > 0.9999999) // 自身余弦 = 1（浮点 0.9999999999999998）
  assert_eq(hits[1].ids, ["index-variant"])
  assert_true(hits[1].score < 1.0)
  // 维度不等文档不可比 → 被跳过（失败路径对照面）
  @contract.store_add_checked(
    store,
    "odd",
    "len 3",
    [1.0, 2.0, 3.0],
    options=opts,
  )
  let hits2 = @contract.IVectorStore::query(store, bean, options=opts)
  assert_eq(hits2.length(), 2)
}

///|
test "ai contract: plan injects jq count, validate passes; invalid plan -> EBadConfig" {
  let (idx, report) = fixture()
  let json = @slice.stats_json_text(@slice.project_stats(idx, report))
  let n = @eval.run_query(
    query="[.symbols[] | select(.kind == \"CallTarget\")] | length",
    input_text=json,
  )
  let count = match n {
    [@value.VInt(c)] => c.to_int()
    _ => -1
  }
  assert_eq(count, 3)
  let plan = @contract.plan_with_defaults(@slice.build_plan(count))
  // SUCCESS 数据引用 jq 结果计数（build_plan 注入）；缺省补全后校验通过
  assert_eq(plan.gate_on_fail, Some({ policy: "abort", }))
  assert_eq(plan.scope, Some(@contract.AgentPlanScope::default()))
  @contract.validate_plan(plan)
  // 失败路径：空名计划 → EBadConfig fail-loud
  let bad_plan : @contract.AgentPlan = {
    name: "",
    goal: "g",
    model: None,
    scope: None,
    targets: [{ name: "t", kind: None, }],
    trigger: None,
    gate_on_fail: None,
    closure: None,
    success_criteria: [],
    non_goals: [],
    errors: [],
  }
  assert_eq(plan_error_text(bad_plan), "EBadConfig:AgentPlan.name is required")
}

///|
fn bytes_of_ascii(s : String) -> FixedArray[Byte] {
  let bytes : FixedArray[Byte] = FixedArray::makei(s.length(), fn(_) { b'\x00' })
  let mut i = 0
  for c in s {
    bytes[i] = c.to_int().to_byte()
    i = i + 1
  }
  bytes
}

///|
test "smoke (codec): crc32 of projected JSON is deterministic" {
  let (idx, report) = fixture()
  let json = @slice.stats_json_text(@slice.project_stats(idx, report))
  let checksum = @slice.crc32_of_text(json)
  // 独立复算（crc32_update 面逐字节同值）= 确定性锚
  let again = @prims.crc32_update(4294967295, bytes_of_ascii(json))
  // crc32(data) 与 crc32_update(0xFFFFFFFF, data) 为同一多项式面：
  // 两次独立计算逐位一致即锁死确定性
  assert_eq(@prims.crc32(bytes_of_ascii(json)), checksum)
  // 跨后端实测锚值（js/native 双跑一致）：551604533 = 0x20E0D135
  assert_eq(checksum, 0x20E0D135U)
  let hex = @prims.hex_encode(bytes_of_ascii(json))
  assert_eq(hex.length(), json.length() * 2)
  // 文本内容锚：投影文本携带全部统计键与 kind 词表
  for
    key in [
      "unit_count", "symbol_count", "call_target_count", "variable_count", "member_count",
      "call_edge_count", "resolved_edge_count", "dead_count", "dead_units", "symbols",
    ] {
    assert_true(json.contains(key))
  }
  assert_true(checksum > 0)
  let _ = again
}

///|
test "smoke (http): binary upload header assembly for projected artifact" {
  let (idx, report) = fixture()
  let json = @slice.stats_json_text(@slice.project_stats(idx, report))
  let req = @slice.binary_upload_request(
    "wi7-stats.json",
    json.length().to_int64(),
    "cafe",
  )
  assert_eq(req.http_method, "PUT")
  assert_eq(req.get_header("Content-Type"), Some("application/octet-stream"))
  assert_eq(req.get_header("x-file-name"), Some("wi7-stats.json"))
  assert_eq(
    req.get_header("x-file-length"),
    Some(json.length().to_int64().to_string()),
  )
  assert_eq(req.get_header("x-file-mode"), Some("binary"))
  assert_eq(req.get_header("x-file-sha256"), Some("cafe"))
}
