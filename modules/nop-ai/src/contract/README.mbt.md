# contract — tool/MCP 契约 + RAG 数据模型 + agent DSL 声明式 struct 契约面

`entropy-cloud/nop-ai/contract` 是 nop-ai 裁决 2 最小封闭面的 MoonBit 落地：tool/MCP
契约定名、RAG 数据模型 struct 面 + InMemory 测试替身、agent DSL 声明式 struct 契约
（裁决已定：XDef 文法引擎 = 降级宿主）。

## 契约来源

- 上游只读探针锚（path@commit 5b0e96ca…，ISS-0045 形；本 WI 执行者复钉 ANCESTOR-OK）：
  - `nop-ai-api/src/main/java/io/nop/ai/api/tool/IToolDefinition.java`（name/description/tags 默认空集 + activeTags 过滤 javadoc）
  - `nop-ai-api/src/main/java/io/nop/ai/api/chat/ChatToolDefinition.java`（type/name/description/parameters JSON-Schema 形 Map）
  - `nop-ai-rag/src/main/java/io/nop/ai/core/api/vectorstore/{IVectorStore,VectorQueryBean,VectorStoreOptions,VectorStoreResult}.java`（字段面：text/maxResults=DEFAULT 10/minScore/withVector/condition；collectionName/indexName/partitionNames/tenantId；ids）
  - `nop-ai-agent/src/main/java/io/nop/ai/agent/plan/model/`（AgentPlan/_gen 族：goal/purpose/phases/nonGoals/errors/closure/currentBaseline 等字段面）
- MCP 服务端（`nop-ai-mcp-server`=0 文件、`nop-spring-mcp-server-support`=0、`nop-spring-mcp-server`=3）= 宿主，仅契约定名。
- 裁决文本：本计划 Draft Review Record 裁决 2（binding）。

## 文件面（INV）

- `agent.mbt`（INV-C1）：声明式 struct 契约——`AgentPlan`（name/goal/model/scope/targets/trigger/gate_on_fail/closure/success_criteria/non_goals/errors）+ `AgentPlanModel`/`AgentPlanScope`（max_steps 缺省 10）/`AgentPlanTarget`/`TriggerRule`/`GateOnFail`（policy 缺省 abort，闭集 abort|continue|retry）/`AgentPlanClosure`/`AgentPlanSuccessCriterion`/`AgentPlanNonGoalItem`/`AgentPlanError`；`plan_with_defaults` 不可变缺省补全；`validate_plan` 缺失必填 fail-loud（`AiError::EBadConfig`——跨包消费 gateway 错误域）。
- `tool.mbt`（INV-C2）：`IToolDefinition` trait（name/description/tags，tags 空集=全可见）+ `ToolDefinition` 直配实现；`ChatToolDefinition`（`tool_type` 承载上游 `type` 保留字映射；`parameters` JSON-Schema 形对象以 nop-core `Value` 承载 = deps 裁决唯一消费点）；`ChatToolCall`/`ChatToolResponseMessage` struct 投影。
- `rag.mbt`（INV-C3）：`cosine_similarity`（维度不等/零向量 → None——不可比显式化投影）；`IVectorStore` trait + `VectorQueryBean`（DEFAULT_MAX_RESULTS=10 实态）/`VectorStoreOptions`/`VectorStoreResult`；`InMemoryVectorStore`（Upsert by id、余弦降序、min_score 过滤、max_results 截断、不可比文档跳过）+ `store_add_checked` fail-loud 门面；classifier struct 契约 `ITextClassifier`/`ClassificationResult`/`ScoredLabel`/`EmbeddingExampleConfig`。

## 保真 / 降级

| 面 | 语义 | 与上游对齐 |
| --- | --- | --- |
| IToolDefinition tags | Array 有序承载（Set 等值面降级声明） | getTags 默认空集语义保留 |
| ChatToolDefinition.type | `tool_type` 字段映射 | `type` 保留关键字（工具链事实） |
| parameters | nop-core `Value` map | JSON-Schema 形 Map<String,Object>；JSON 编解码只在宿主传输边界（deps 裁决） |
| agent DSL | 声明式 struct 契约 | 完整 XLang XDef 文法引擎 = 裁决降级宿主；phases/createdAt/currentBaseline 运行期记账面不落 |
| 向量后端 | InMemory 测试替身 | PgVector = 宿主；condition TreeBean/outputFields 查询树面 = 降级声明 |
| classifier | struct 契约 + trait 注入 | 实现 = 宿主 |
| VectorStoreResult.ids | Array[String] 有序投影 | List<Object> → String id 投影（偏差声明） |
| 余弦不可比 | None（不静默 0） | 上游 NaN 语义类型化 |

## 测试

`contract_wbtest.mbt` 14 测试：tool trait 投影/tags 空集、parameters Value 承载、call/response
struct、计划缺省补全 + 校验通过、缺失 name/goal/targets fail-loud、policy 闭集、非目标/错误
声明具名、cosine 四向、向量库排序/min_score/截断/Upsert/不可比跳过/add_checked、classifier
trait 可插拔。
