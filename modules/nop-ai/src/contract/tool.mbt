/// tool.mbt：tool/MCP 契约 struct 面（裁决 2）。
///
/// 上游锚：nop-ai-api/src/main/java/io/nop/ai/api/tool/IToolDefinition.java
/// （name/description/tags，getTags 默认空集）+ ChatToolDefinition.java:41-56
/// （type/name/description/parameters JSON-Schema 形 Map<String,Object>）。
/// MCP 服务端（mcp-server=0 文件、spring-mcp-server 仅 3）= 宿主，仅契约定名。

///|
/// 可呈递给 LLM 的可调用工具轻量契约（IToolDefinition 投影；tags 缺省空集语义由
/// 实现方保证——空集 = 无标签 = 全可见）。
pub(open) trait IToolDefinition {
  fn name(self : Self) -> String
  fn description(self : Self) -> String
  /// 工具可见性标签（可空集；AgentModel.activeTags 过滤输入）。
  fn tags(self : Self) -> Array[String]
}

///|
/// IToolDefinition 直配实现（tags Set<String> → Array[String] 有序投影，偏差声明）。
#derive(Eq, Debug)
pub(all) struct ToolDefinition {
  name : String
  description : String
  tags : Array[String]
}

///|
pub impl IToolDefinition for ToolDefinition with fn name(self) -> String {
  self.name
}

///|
pub impl IToolDefinition for ToolDefinition with fn description(self) -> String {
  self.description
}

///|
pub impl IToolDefinition for ToolDefinition with fn tags(self) -> Array[String] {
  let out : Array[String] = []
  for tag in self.tags {
    out.push(tag)
  }
  out
}

///|
/// ChatToolDefinition 投影：runtime tool descriptor（发往 LLM provider）。
/// - `tool_type`：上游 `type` 字段（保留关键字映射偏差，README 载）
/// - `parameters`：JSON-Schema 形对象，以 nop-core `Value` 承载（deps 裁决唯一消费点）
#derive(Eq, Debug)
pub(all) struct ChatToolDefinition {
  tool_type : String
  name : String
  description : String
  parameters : Map[String, @value.Value]
}

///|
/// ChatToolCall 投影（LLM 发起的工具调用：id/name/arguments JSON 文本）。
#derive(Eq, Debug)
pub(all) struct ChatToolCall {
  id : String
  name : String
  arguments : String
}

///|
/// ChatToolResponseMessage 投影（工具执行结果回传消息：role=tool 声明词汇）。
#derive(Eq, Debug)
pub(all) struct ChatToolResponseMessage {
  role : String
  name : String?
  content : String
}
