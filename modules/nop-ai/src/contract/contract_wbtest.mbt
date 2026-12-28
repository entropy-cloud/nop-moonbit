/// contract 包白盒测试：struct 构造/缺省校验、InMemory 向量库 add/query、
/// DSL 计划校验（缺失必填 fail-loud）、tool 契约 trait 投影。

///|
///==== tool/MCP 契约 ====

///|
test "IToolDefinition trait projection on ToolDefinition" {
  let tool : ToolDefinition = {
    name: "search_files",
    description: "Search files by pattern",
    tags: ["fs", "read"],
  }
  assert_eq(IToolDefinition::name(tool), "search_files")
  assert_eq(IToolDefinition::description(tool), "Search files by pattern")
  assert_eq(IToolDefinition::tags(tool), ["fs", "read"])
  // 空 tags = 无标签 = 全可见（getTags 默认空集语义）
  let untagged : ToolDefinition = { name: "t", description: "d", tags: [], }
  assert_eq(IToolDefinition::tags(untagged), [])
}

///|
test "ChatToolDefinition parameters carry JSON-Schema shape as Value" {
  let params : Map[String, @value.Value] = Map::from_array([
    ("type", @value.VStr("object")),
    (
      "properties",
      @value.VMap(
        Map::from_array([
          (
            "path",
            @value.VMap(Map::from_array([("type", @value.VStr("string"))])),
          ),
        ]),
      ),
    ),
    ("required", @value.VList([@value.VStr("path")])),
  ])
  let chat_tool : ChatToolDefinition = {
    tool_type: "function",
    name: "read_file",
    description: "Read a file",
    parameters: params,
  }
  assert_eq(chat_tool.tool_type, "function")
  assert_eq(chat_tool.name, "read_file")
  match chat_tool.parameters.get("type") {
    Some(@value.VStr("object")) => ()
    _ => fail("parameters.type should be VStr(object)")
  }
}

///|
test "ChatToolCall / ChatToolResponseMessage struct face" {
  let call : ChatToolCall = {
    id: "call_1",
    name: "read_file",
    arguments: "{\"path\":\"a.txt\"}",
  }
  let response : ChatToolResponseMessage = {
    role: "tool",
    name: Some("read_file"),
    content: "file body",
  }
  assert_eq(call.id, "call_1")
  assert_eq(response.role, "tool")
  assert_eq(response.name, Some("read_file"))
}

///|
///==== agent DSL 声明式 struct 契约 ====

///|
fn sample_plan() -> AgentPlan {
  {
    name: "wi-plan",
    goal: "deliver nop-ai gateway",
    model: Some({ provider: Some("openai"), model_name: "gpt-4o", }),
    scope: None,
    targets: [{ name: "gateway", kind: Some("package"), }],
    trigger: Some({ kind: "manual", expression: None, }),
    gate_on_fail: None,
    closure: Some({ summary: Some("done"), artifacts: ["modules/nop-ai"], }),
    success_criteria: [{ description: "all gates exit 0", check: None, }],
    non_goals: [{ name: "llm-http", reason: Some("host"), }],
    errors: [{ name: "gate-fail", policy: Some("abort"), retry_limit: None, }],
  }
}

///|
test "plan_with_defaults fills gate_on_fail=abort and scope(max_steps=10)" {
  let plan = plan_with_defaults(sample_plan())
  assert_eq(plan.gate_on_fail, Some({ policy: "abort", }))
  assert_eq(plan.scope, Some({ workspace: None, max_steps: 10, }))
  // GateOnFail::default / AgentPlanScope::default 逐字缺省
  assert_eq(GateOnFail::default(), { policy: "abort", })
  assert_eq(AgentPlanScope::default(), { workspace: None, max_steps: 10, })
}

///|
test "valid plan passes validation" {
  validate_plan(sample_plan())
}

///|
fn catch_ai_err(body : () -> Unit raise @gateway.AiError) -> @gateway.AiError? {
  try {
    let _ = body()
    None
  } catch {
    err => Some(err)
  }
}

///|
test "missing required name/goal/targets fails loud (EBadConfig)" {
  let no_name : AgentPlan = {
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
  assert_eq(
    catch_ai_err(fn() raise @gateway.AiError { validate_plan(no_name) }),
    Some(@gateway.EBadConfig("AgentPlan.name is required")),
  )
  let no_goal : AgentPlan = { ..no_name, name: "p", goal: "", }
  assert_eq(
    catch_ai_err(fn() raise @gateway.AiError { validate_plan(no_goal) }),
    Some(@gateway.EBadConfig("AgentPlan.goal is required")),
  )
  let no_targets : AgentPlan = { ..no_goal, goal: "g", targets: [], }
  assert_eq(
    catch_ai_err(fn() raise @gateway.AiError { validate_plan(no_targets) }),
    Some(@gateway.EBadConfig("AgentPlan.targets must not be empty")),
  )
}

///|
test "GateOnFail.policy outside closed vocabulary fails loud" {
  let plan : AgentPlan = {
    ..sample_plan(),
    gate_on_fail: Some({ policy: "yolo", }),
  }
  assert_eq(
    catch_ai_err(fn() raise @gateway.AiError { validate_plan(plan) }),
    Some(
      @gateway.EBadConfig(
        "GateOnFail.policy must be abort|continue|retry, got: yolo",
      ),
    ),
  )
  // 缺省（None）经 plan_with_defaults 补 abort 后通过
  let defaulted : AgentPlan = { ..sample_plan(), gate_on_fail: None, }
  validate_plan(defaulted)
}

///|
test "unnamed non-goal / error declaration fails loud" {
  let plan : AgentPlan = {
    ..sample_plan(),
    non_goals: [{ name: "", reason: None, }],
  }
  assert_eq(
    catch_ai_err(fn() raise @gateway.AiError { validate_plan(plan) }),
    Some(@gateway.EBadConfig("AgentPlanNonGoalItem.name is required")),
  )
  let plan2 : AgentPlan = {
    ..sample_plan(),
    errors: [{ name: "", policy: None, retry_limit: None, }],
  }
  assert_eq(
    catch_ai_err(fn() raise @gateway.AiError { validate_plan(plan2) }),
    Some(@gateway.EBadConfig("AgentPlanError.name is required")),
  )
}

///|
///==== RAG 数据模型 ====

///|
test "cosine_similarity: identical/orthogonal/dim-mismatch/zero" {
  assert_eq(cosine_similarity([1.0, 0.0], [1.0, 0.0]), Some(1.0))
  assert_eq(cosine_similarity([1.0, 0.0], [0.0, 1.0]), Some(0.0))
  assert_eq(cosine_similarity([1.0], [1.0, 0.0]), None)
  assert_eq(cosine_similarity([0.0, 0.0], [1.0, 0.0]), None)
}

///|
fn default_options() -> VectorStoreOptions {
  {
    collection_name: "col",
    index_name: None,
    partition_names: [],
    tenant_id: None,
  }
}

///|
test "InMemoryVectorStore add/query ranks by cosine, min_score, max_results" {
  let store = InMemoryVectorStore::new()
  IVectorStore::add(
    store,
    "a",
    "close to query",
    [1.0, 0.0],
    options=default_options(),
  )
  IVectorStore::add(
    store,
    "b",
    "orthogonal",
    [0.0, 1.0],
    options=default_options(),
  )
  IVectorStore::add(
    store,
    "c",
    "medium",
    [0.7071067811865476, 0.7071067811865476],
    options=default_options(),
  )
  assert_eq(store.size(), 3)
  let results = IVectorStore::query(
    store,
    VectorQueryBean::default([1.0, 0.0]),
    options=default_options(),
  )
  // 降序：a(1.0) > c(~0.707) > b(0.0)
  assert_eq(results.length(), 3)
  assert_eq(results[0].ids, ["a"])
  assert_eq(results[0].score, 1.0)
  assert_eq(results[1].ids, ["c"])
  assert_eq(results[2].ids, ["b"])
  // min_score 过滤
  let filtered = IVectorStore::query(
    store,
    { ..VectorQueryBean::default([1.0, 0.0]), min_score: Some(0.5), },
    options=default_options(),
  )
  assert_eq(filtered.length(), 2)
  assert_eq(filtered[0].ids, ["a"])
  assert_eq(filtered[1].ids, ["c"])
  // max_results 截断
  let truncated = IVectorStore::query(
    store,
    { ..VectorQueryBean::default([1.0, 0.0]), max_results: 1, },
    options=default_options(),
  )
  assert_eq(truncated.length(), 1)
  assert_eq(truncated[0].ids, ["a"])
  assert_eq(DEFAULT_MAX_RESULTS, 10)
}

///|
test "InMemoryVectorStore upsert by id (same id replaces)" {
  let store = InMemoryVectorStore::new()
  IVectorStore::add(store, "a", "v1", [1.0, 0.0], options=default_options())
  IVectorStore::add(store, "a", "v2", [0.0, 1.0], options=default_options())
  assert_eq(store.size(), 1)
  let results = IVectorStore::query(
    store,
    VectorQueryBean::default([0.0, 1.0]),
    options=default_options(),
  )
  assert_eq(results[0].ids, ["a"])
  assert_eq(results[0].content, Some("v2"))
}

///|
test "dimension-mismatch docs are skipped (uncomparable -> not silently 0)" {
  let store = InMemoryVectorStore::new()
  IVectorStore::add(
    store,
    "ok",
    "two-dim",
    [1.0, 0.0],
    options=default_options(),
  )
  IVectorStore::add(
    store,
    "bad",
    "three-dim",
    [1.0, 0.0, 0.0],
    options=default_options(),
  )
  let results = IVectorStore::query(
    store,
    VectorQueryBean::default([1.0, 0.0]),
    options=default_options(),
  )
  assert_eq(results.length(), 1)
  assert_eq(results[0].ids, ["ok"])
}

///|
test "store_add_checked fails loud on empty id / empty vector" {
  let store = InMemoryVectorStore::new()
  assert_eq(
    catch_ai_err(fn() raise @gateway.AiError {
      store_add_checked(store, "", "content", [1.0], options=default_options())
    }),
    Some(@gateway.EBadConfig("vector doc id is required")),
  )
  assert_eq(
    catch_ai_err(fn() raise @gateway.AiError {
      store_add_checked(store, "a", "content", [], options=default_options())
    }),
    Some(@gateway.EBadConfig("vector must not be empty")),
  )
  store_add_checked(store, "a", "content", [1.0], options=default_options())
  assert_eq(store.size(), 1)
}

///|
test "classifier struct face: ScoredLabel/ClassificationResult/EmbeddingExampleConfig + trait" {
  let example : EmbeddingExampleConfig = { text: "hello", label: "greeting", }
  assert_eq(example.label, "greeting")
  // ITextClassifier 注入 stub（实现 = 宿主；此处证明 trait 面可插拔）
  let result = classify_with_stub("hello world")
  assert_eq(result.labels[0].label, "greeting")
  assert_eq(result.labels[0].score, 0.9)
}

///|
/// 最近邻 stub 分类器：示例表前缀匹配。
struct StubClassifier {
  examples : Array[EmbeddingExampleConfig]
}

///|
impl ITextClassifier for StubClassifier with fn classify(
  self : StubClassifier,
  text : String,
) -> ClassificationResult {
  let labels : Array[ScoredLabel] = []
  for example in self.examples {
    if text.has_prefix(example.text) {
      labels.push({ label: example.label, score: 0.9, })
    }
  }
  { labels, }
}

///|
fn classify_with_stub(text : String) -> ClassificationResult {
  ITextClassifier::classify(
    StubClassifier::{ examples: [{ text: "hello", label: "greeting", }], },
    text,
  )
}
