/// inventory `i18n` family 全量语料（252 items = src 126 +
/// 构建副本 126（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct I18nCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 i18n_text_0
let i18n_text_0 : String = "entity:\n" +
  "  label:\n" +
  "    NopAiChannelSession: Channel Session\n" +
  "    NopAiChatRequest: Chat Request\n" +
  "    NopAiChatResponse: Response Result\n" +
  "    NopAiEvent: Agent Event\n" +
  "    NopAiGatewayToken: Gateway Token\n" +
  "    NopAiGenFile: Generated File\n" +
  "    NopAiGenFileHistory: File History\n" +
  "    NopAiKnowledge: Knowledge Base\n" +
  "    NopAiModel: AI Model\n" +
  "    NopAiProject: AI Project\n" +
  "    NopAiProjectConfig: Project Config\n" +
  "    NopAiProjectRule: Project Rule\n" +
  "    NopAiPromptTemplate: Prompt Template\n" +
  "    NopAiPromptTemplateHistory: Template History\n" +
  "    NopAiQuotaWallet: Quota Wallet\n" +
  "    NopAiRequirement: Requirement Item\n" +
  "    NopAiRequirementHistory: Requirement History\n" +
  "    NopAiSession: Agent Session\n" +
  "    NopAiSessionContext: Session Context\n" +
  "    NopAiSessionInput: Session Input\n" +
  "    NopAiSessionMessage: Session Message\n" +
  "    NopAiTestCase: Test Case\n" +
  "    NopAiTestResult: Test Result\n" +
  "    NopAiTodo: Agent Todo\n" +
  "    NopAiUsageAggregate: AI Usage Aggregate\n" +
  "    NopAiUserAccount: User Account Binding\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopAiChannelSession:\n" +
  "      id: Id\n" +
  "      channelType: Channel Type\n" +
  "      channelId: Channel Id\n" +
  "      sessionId: Session Id\n" +
  "      agentName: Agent Name\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      lastActiveAt: Last Active At\n" +
  "    NopAiChatRequest:\n" +
  "      id: null\n" +
  "      templateId: null\n" +
  "      sessionId: null\n" +
  "      systemPrompt: null\n" +
  "      userPrompt: null\n" +
  "      messageType: null\n" +
  "      messageType_label: null\n" +
  "      requestTimestamp: null\n" +
  "      hash: null\n" +
  "      metadata: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      template: null\n" +
  "      responses: null\n" +
  "    NopAiChatResponse:\n" +
  "      id: null\n" +
  "      requestId: null\n" +
  "      sessionId: null\n" +
  "      modelId: null\n" +
  "      aiProvider: null\n" +
  "      aiProvider_label: null\n" +
  "      aiModel: null\n" +
  "      responseContent: null\n" +
  "      responseTimestamp: null\n" +
  "      promptTokens: null\n" +
  "      completionTokens: null\n" +
  "      responseDurationMs: null\n" +
  "      correctnessScore: null\n" +
  "      performanceScore: null\n" +
  "      readabilityScore: null\n" +
  "      complianceScore: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      request: null\n" +
  "      model: null\n" +
  "      generatedFiles: null\n" +
  "      testCases: null\n" +
  "    NopAiEvent:\n" +
  "      id: Event Id\n" +
  "      sessionId: Session Id\n" +
  "      seq: Sequence\n" +
  "      eventType: Event Type\n" +
  "      eventType_label: null\n" +
  "      data: Event Data\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      session: null\n" +
  "      dataComponent: null\n" +
  "    NopAiGatewayToken:\n" +
  "      id: Id\n" +
  "      tokenHash: Token Hash\n" +
  "      userId: User Id\n" +
  "      scope: Scope\n" +
  "      expireTime: Expire Time\n" +
  "      quotaLimit: Quota Limit\n" +
  "      enabled: Enabled\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      quotaUnit: Quota Unit\n" +
  "    NopAiGenFile:\n" +
  "      id: null\n" +
  "      projectId: null\n" +
  "      requirementId: null\n" +
  "      moduleType: null\n" +
  "      moduleType_label: null\n" +
  "      content: null\n" +
  "      filePath: null\n" +
  "      chatResponseId: null\n" +
  "      status: null\n" +
  "      status_label: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      project: null\n" +
  "      requirement: null\n" +
  "      chatResponse: null\n" +
  "      historyRecords: null\n" +
  "      testCases: null\n" +
  "    NopAiGenFileHistory:\n" +
  "      id: null\n" +
  "      genFileId: null\n" +
  "      version: null\n" +
  "      content: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      genFile: null\n" +
  "    NopAiKnowledge:\n" +
  "      id: null\n" +
  "      title: null\n" +
  "      content: null\n" +
  "      format: null\n" +
  "      format_label: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      relatedRules: null\n" +
  "    NopAiModel:\n" +
  "      id: null\n" +
  "      provider: null\n" +
  "      provider_label: null\n" +
  "      modelName: null\n" +
  "      baseUrl: null\n" +
  "      apiKey: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      inputPricePer1m: null\n" +
  "      outputPricePer1m: null\n" +
  "      reasoningPricePer1m: null\n" +
  "      cacheReadPricePer1m: null\n" +
  "      cacheWritePricePer1m: null\n" +
  "      currency: null\n" +
  "      credentialId: Credential ID\n" +
  "      responses: null\n" +
  "    NopAiProject:\n" +
  "      id: null\n" +
  "      language: null\n" +
  "      language_label: null\n" +
  "      name: null\n" +
  "      prototypeId: null\n" +
  "      projectDir: null\n" +
  "      runtimeMetadata: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      prototype: null\n" +
  "      projectRules: null\n" +
  "      configs: null\n" +
  "      requirements: null\n" +
  "      generatedFiles: null\n" +
  "      sessions: null\n" +
  "      runtimeMetadataComponent: null\n" +
  "    NopAiProjectConfig:\n" +
  "      id: null\n" +
  "      projectId: null\n" +
  "      configName: null\n" +
  "      configValue: null\n" +
  "      configType: null\n" +
  "      configType_label: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      project: null\n" +
  "    NopAiProjectRule:\n" +
  "      id: null\n" +
  "      projectId: null\n" +
  "      knowledgeId: null\n" +
  "      ruleName: null\n" +
  "      ruleContent: null\n" +
  "      ruleType: null\n" +
  "      ruleType_label: null\n" +
  "      isActive: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      project: null\n" +
  "      knowledge: null\n" +
  "    NopAiPromptTemplate:\n" +
  "      id: null\n" +
  "      name: null\n" +
  "      content: null\n" +
  "      category: null\n" +
  "      inputs: null\n" +
  "      outputs: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      historyRecords: null\n" +
  "      requests: null\n" +
  "    NopAiPromptTemplateHistory:\n" +
  "      id: null\n" +
  "      templateId: null\n" +
  "      version: null\n" +
  "      content: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      template: null\n" +
  "    NopAiQuotaWallet:\n" +
  "      id: Id\n" +
  "      userId: User Id\n" +
  "      periodType: Period Type\n" +
  "      periodStart: Period Start\n" +
  "      creditLimit: Credit Limit\n" +
  "      creditUsed: Credit Used\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopAiRequirement:\n" +
  "      id: null\n" +
  "      projectId: null\n" +
  "      reqNumber: null\n" +
  "      title: null\n" +
  "      content: null\n" +
  "      version: null\n" +
  "      parentId: null\n" +
  "      type: null\n" +
  "      type_label: null\n" +
  "      aiSummary: null\n" +
  "      status: null\n" +
  "      status_label: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      project: null\n" +
  "      parent: null\n" +
  "      children: null\n" +
  "      historyRecords: null\n" +
  "      generatedFiles: null\n" +
  "      testCases: null\n" +
  "    NopAiRequirementHistory:\n" +
  "      id: null\n" +
  "      requirementId: null\n" +
  "      version: null\n" +
  "      content: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      requirement: null\n" +
  "    NopAiSession:\n" +
  "      id: Session Id\n" +
  "      projectId: Project Id\n" +
  "      parentSessionId: Parent Session Id\n" +
  "      agentName: Agent Name\n" +
  "      modelProvider: Model Provider\n" +
  "      modelProvider_label: null\n" +
  "      modelName: Model Name\n" +
  "      slug: Session Slug\n" +
  "      title: Session Title\n" +
  "      directory: Working Directory\n" +
  "      status: Session Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      cost: Cost\n" +
  "      tokensInput: Input Tokens\n" +
  "      tokensOutput: Output Tokens\n" +
  "      tokensReasoning: Reasoning Tokens\n" +
  "      tokensCacheRead: Cache Read Tokens\n" +
  "      tokensCacheWrite: Cache Write Tokens\n" +
  "      totalBytes: Total Bytes\n" +
  "      contextMetadata: Context Metadata\n" +
  "      metadata: Metadata\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      compactedAt: Compacted At\n" +
  "      archivedAt: Archived At\n" +
  "      project: null\n" +
  "      parentSession: null\n" +
  "      childSessions: null\n" +
  "      messages: null\n" +
  "      contexts: null\n" +
  "      inputs: null\n" +
  "      todos: null\n" +
  "      events: null\n" +
  "      contextMetadataComponent: null\n" +
  "      metadataComponent: null\n" +
  "    NopAiSessionContext:\n" +
  "      id: Context Id\n" +
  "      sessionId: Session Id\n" +
  "      baseline: Baseline\n" +
  "      snapshot: Snapshot\n" +
  "      baselineSeq: Baseline Seq\n" +
  "      replacementSeq: Replacement Seq\n" +
  "      revision: Revision\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      session: null\n" +
  "    NopAiSessionInput:\n" +
  "      id: Input Id\n" +
  "      sessionId: Session Id\n" +
  "      prompt: Prompt\n" +
  "      delivery: Delivery\n" +
  "      delivery_label: null\n" +
  "      admittedSeq: Admitted Seq\n" +
  "      promotedSeq: Promoted Seq\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      session: null\n" +
  "    NopAiSessionMessage:\n" +
  "      id: Message Id\n" +
  "      sessionId: Session Id\n" +
  "      role: Message Role\n" +
  "      role_label: null\n" +
  "      seq: Sequence\n" +
  "      content: Content\n" +
  "      toolDetails: Tool Details\n" +
  "      reasoning: Reasoning\n" +
  "      metadata: Metadata\n" +
  "      parentId: Parent Message Id\n" +
  "      finishReason: Finish Reason\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      session: null\n" +
  "      parentMessage: null\n" +
  "      childMessages: null\n" +
  "      toolDetailsComponent: null\n" +
  "      metadataComponent: null\n" +
  "    NopAiTestCase:\n" +
  "      id: null\n" +
  "      requirementId: null\n" +
  "      testContent: null\n" +
  "      testData: null\n" +
  "      genFileId: null\n" +
  "      chatResponseId: null\n" +
  "      status: null\n" +
  "      status_label: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      requirement: null\n" +
  "      genFile: null\n" +
  "      chatResponse: null\n" +
  "      testResults: null\n" +
  "    NopAiTestResult:\n" +
  "      id: null\n" +
  "      testCaseId: null\n" +
  "      executionTime: null\n" +
  "      success: null\n" +
  "      errorLog: null\n" +
  "      version: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      testCase: null\n" +
  "    NopAiTodo:\n" +
  "      id: Todo Id\n" +
  "      sessionId: Session Id\n" +
  "      planId: Plan Id\n" +
  "      content: Content\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      priority: Priority\n" +
  "      priority_label: null\n" +
  "      position: Position\n" +
  "      dependsOn: Depends On\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      session: null\n" +
  "      dependsOnComponent: null\n" +
  "    NopAiUsageAggregate:\n" +
  "      id: Id\n" +
  "      userId: User Id\n" +
  "      accountKey: Account Key\n" +
  "      model: Model\n" +
  "      windowStart: Window Start\n" +
  "      promptTokens: Prompt Tokens\n" +
  "      completionTokens: Completion Tokens\n" +
  "      totalTokens: Total Tokens\n" +
  "      requestCount: Request Count\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      costCredit: Cost Credit\n" +
  "    NopAiUserAccount:\n" +
  "      id: Id\n" +
  "      userId: User Id\n" +
  "      provider: Provider\n" +
  "      modelClass: Model Class\n" +
  "      model: Model\n" +
  "      accountKey: Account Key\n" +
  "      accountBaseUrl: Account Base Url\n" +
  "      priority: Priority\n" +
  "      enabled: Enabled\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "dict:\n" +
  "  label:\n" +
  "    ai/message-type: Message Type\n" +
  "    ai/project-language: Project Language\n" +
  "    ai/rule-type: Rule Type\n" +
  "    ai/config-type: Config Type\n" +
  "    ai/model-provider: Model Provider\n" +
  "    ai/requirement-type: Requirement Type\n" +
  "    ai/status-type: Status Type\n" +
  "    ai/file-format: File Format\n" +
  "    ai/module-type: Module Type\n" +
  "    ai/session-status: Session Status\n" +
  "    ai/todo-status: Todo Status\n" +
  "    ai/todo-priority: Todo Priority\n" +
  "    ai/input-delivery: Input Delivery\n" +
  "    ai/event-type: Event Type\n" +
  "    ai/compaction-type: Compaction Type\n" +
  ""

///|
///文本常量 i18n_text_1
let i18n_text_1 : String = "\n" +
  "\"x:extends\": _nop-ai.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_2
let i18n_text_2 : String = "entity:\n" +
  "  label:\n" +
  "    NopAiChannelSession: 信道会话映射\n" +
  "    NopAiChatRequest: 对话请求\n" +
  "    NopAiChatResponse: 响应结果\n" +
  "    NopAiEvent: Agent事件\n" +
  "    NopAiGatewayToken: 网关虚拟key\n" +
  "    NopAiGenFile: 生成文件\n" +
  "    NopAiGenFileHistory: 文件历史\n" +
  "    NopAiKnowledge: 知识库\n" +
  "    NopAiModel: AI模型\n" +
  "    NopAiProject: AI项目\n" +
  "    NopAiProjectConfig: 项目配置\n" +
  "    NopAiProjectRule: 项目规则\n" +
  "    NopAiPromptTemplate: 提示词模板\n" +
  "    NopAiPromptTemplateHistory: 模板历史\n" +
  "    NopAiQuotaWallet: 订阅钱包\n" +
  "    NopAiRequirement: 需求条目\n" +
  "    NopAiRequirementHistory: 需求历史\n" +
  "    NopAiSession: Agent会话\n" +
  "    NopAiSessionContext: 上下文快照\n" +
  "    NopAiSessionInput: 会话输入\n" +
  "    NopAiSessionMessage: 会话消息\n" +
  "    NopAiTestCase: 测试用例\n" +
  "    NopAiTestResult: 测试结果\n" +
  "    NopAiTodo: Agent待办\n" +
  "    NopAiUsageAggregate: AI用量聚合\n" +
  "    NopAiUserAccount: 用户后端账号绑定\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopAiChannelSession:\n" +
  "      agentName: Agent名称\n" +
  "      channelId: 信道会话ID\n" +
  "      channelType: 信道类型\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      id: 主键\n" +
  "      lastActiveAt: 最近活跃时间\n" +
  "      sessionId: 引擎会话ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiChatRequest:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      hash: 内容哈希\n" +
  "      id: 主键\n" +
  "      messageType: 消息类型\n" +
  "      messageType_label: 消息类型\n" +
  "      metadata: 元数据\n" +
  "      requestTimestamp: 请求时间戳\n" +
  "      responses: 响应列表\n" +
  "      sessionId: 会话ID\n" +
  "      systemPrompt: 系统提示词\n" +
  "      template: null\n" +
  "      templateId: 模板ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userPrompt: 用户提示词\n" +
  "      version: 数据版本\n" +
  "    NopAiChatResponse:\n" +
  "      aiModel: 模型名称\n" +
  "      aiProvider: 供应商\n" +
  "      aiProvider_label: 供应商\n" +
  "      completionTokens: 响应Token数\n" +
  "      complianceScore: 合规性分\n" +
  "      correctnessScore: 正确性分\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      generatedFiles: 生成产物\n" +
  "      id: 主键\n" +
  "      model: null\n" +
  "      modelId: 模型ID\n" +
  "      performanceScore: 性能分\n" +
  "      promptTokens: 请求Token数\n" +
  "      readabilityScore: 可读性分\n" +
  "      request: null\n" +
  "      requestId: 请求ID\n" +
  "      responseContent: 响应内容\n" +
  "      responseDurationMs: 响应耗时(毫秒)\n" +
  "      responseTimestamp: 响应时间戳\n" +
  "      sessionId: 会话ID\n" +
  "      testCases: 生成用例\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiEvent:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      data: 事件数据\n" +
  "      dataComponent: null\n" +
  "      eventType: 事件类型\n" +
  "      eventType_label: 事件类型\n" +
  "      id: 主键\n" +
  "      seq: 序号\n" +
  "      session: null\n" +
  "      sessionId: 会话ID\n" +
  "    NopAiGatewayToken:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      enabled: 启用\n" +
  "      expireTime: 过期时间\n" +
  "      id: 主键\n" +
  "      quotaLimit: 配额上限\n" +
  "      quotaUnit: 配额单位\n" +
  "      scope: Scope\n" +
  "      tokenHash: Token哈希\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "    NopAiGenFile:\n" +
  "      chatResponse: null\n" +
  "      chatResponseId: 响应ID\n" +
  "      content: 文件内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      filePath: 文件路径\n" +
  "      historyRecords: 历史版本\n" +
  "      id: 主键\n" +
  "      moduleType: 模块类型\n" +
  "      moduleType_label: 模块类型\n" +
  "      project: null\n" +
  "      projectId: 项目ID\n" +
  "      requirement: null\n" +
  "      requirementId: 需求ID\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      testCases: 测试用例\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiGenFileHistory:\n" +
  "      content: 文件内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      genFile: null\n" +
  "      genFileId: 文件ID\n" +
  "      id: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 版本号\n" +
  "    NopAiKnowledge:\n" +
  "      content: 内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      format: 格式类型\n" +
  "      format_label: 格式类型\n" +
  "      id: 主键\n" +
  "      relatedRules: 关联规则\n" +
  "      title: 标题\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiModel:\n" +
  "      apiKey: API密钥\n" +
  "      baseUrl: API地址\n" +
  "      cacheReadPricePer1m: 缓存读单价\n" +
  "      cacheWritePricePer1m: 缓存写单价\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      credentialId: 凭证ID\n" +
  "      currency: 币种\n" +
  "      id: 主键\n" +
  "      inputPricePer1m: 输入单价\n" +
  "      modelName: 模型名称\n" +
  "      outputPricePer1m: 输出单价\n" +
  "      provider: 供应商\n" +
  "      provider_label: 供应商\n" +
  "      reasoningPricePer1m: 推理单价\n" +
  "      responses: 调用记录\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiProject:\n" +
  "      configs: 配置项\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      generatedFiles: 生成文件\n" +
  "      id: 主键\n" +
  "      language: 项目语言\n" +
  "      language_label: 项目语言\n" +
  "      name: 项目名称\n" +
  "      projectDir: 项目目录\n" +
  "      projectRules: 项目规则\n" +
  "      prototype: null\n" +
  "      prototypeId: 模板项目ID\n" +
  "      requirements: 需求列表\n" +
  "      runtimeMetadata: 运行时元数据\n" +
  "      runtimeMetadataComponent: null\n" +
  "      sessions: 会话列表\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiProjectConfig:\n" +
  "      configName: 配置名称\n" +
  "      configType: 配置类型\n" +
  "      configType_label: 配置类型\n" +
  "      configValue: 配置值\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      id: 主键\n" +
  "      project: null\n" +
  "      projectId: 项目ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiProjectRule:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      id: 主键\n" +
  "      isActive: 是否启用\n" +
  "      knowledge: null\n" +
  "      knowledgeId: 知识库ID\n" +
  "      project: null\n" +
  "      projectId: 项目ID\n" +
  "      ruleContent: 规则内容\n" +
  "      ruleName: 规则名称\n" +
  "      ruleType: 规则类型\n" +
  "      ruleType_label: 规则类型\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiPromptTemplate:\n" +
  "      category: 分类\n" +
  "      content: 模板内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      historyRecords: 历史版本\n" +
  "      id: 主键\n" +
  "      inputs: 输入规范\n" +
  "      name: 模板名称\n" +
  "      outputs: 输出规范\n" +
  "      requests: 测试请求\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiPromptTemplateHistory:\n" +
  "      content: 模板内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      id: 主键\n" +
  "      template: null\n" +
  "      templateId: 模板ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 版本号\n" +
  "    NopAiQuotaWallet:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      creditLimit: Credit上限\n" +
  "      creditUsed: 已用Credit\n" +
  "      id: 主键\n" +
  "      periodStart: 周期起点\n" +
  "      periodType: 周期类型\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "    NopAiRequirement:\n" +
  "      aiSummary: AI摘要\n" +
  "      children: 子需求\n" +
  "      content: 需求内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      generatedFiles: 关联文件\n" +
  "      historyRecords: 历史版本\n" +
  "      id: 主键\n" +
  "      parent: null\n" +
  "      parentId: 父需求ID\n" +
  "      project: null\n" +
  "      projectId: 项目ID\n" +
  "      reqNumber: 需求编号\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      testCases: 测试用例\n" +
  "      title: 需求标题\n" +
  "      type: 需求类型\n" +
  "      type_label: 需求类型\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 当前版本\n" +
  "    NopAiRequirementHistory:\n" +
  "      content: 需求内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      id: 主键\n" +
  "      requirement: null\n" +
  "      requirementId: 需求ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 版本号\n" +
  "    NopAiSession:\n" +
  "      agentName: Agent名称\n" +
  "      archivedAt: 归档时间\n" +
  "      childSessions: 子会话\n" +
  "      compactedAt: 压缩时间\n" +
  "      contextMetadata: 上下文元数据\n" +
  "      contextMetadataComponent: null\n" +
  "      contexts: 上下文快照\n" +
  "      cost: 费用\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      directory: 工作目录\n" +
  "      events: 事件日志\n" +
  "      id: 主键\n" +
  "      inputs: 输入队列\n" +
  "      messages: 消息列表\n" +
  "      metadata: 元数据\n" +
  "      metadataComponent: null\n" +
  "      modelName: 模型名称\n" +
  "      modelProvider: 模型供应商\n" +
  "      modelProvider_label: 模型供应商\n" +
  "      parentSession: null\n" +
  "      parentSessionId: 父会话ID\n" +
  "      project: null\n" +
  "      projectId: 项目ID\n" +
  "      slug: 会话Slug\n" +
  "      status: 会话状态\n" +
  "      status_label: 会话状态\n" +
  "      title: 会话标题\n" +
  "      todos: 待办列表\n" +
  "      tokensCacheRead: 缓存读取Token数\n" +
  "      tokensCacheWrite: 缓存写入Token数\n" +
  "      tokensInput: 输入Token数\n" +
  "      tokensOutput: 输出Token数\n" +
  "      tokensReasoning: 推理Token数\n" +
  "      totalBytes: 总字节数\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiSessionContext:\n" +
  "      baseline: 基线内容\n" +
  "      baselineSeq: 基线序号\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      id: 主键\n" +
  "      replacementSeq: 替换序号\n" +
  "      revision: 版本\n" +
  "      session: null\n" +
  "      sessionId: 会话ID\n" +
  "      snapshot: 上下文快照\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "    NopAiSessionInput:\n" +
  "      admittedSeq: 接纳序号\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delivery: 投递方式\n" +
  "      delivery_label: 投递方式\n" +
  "      id: 主键\n" +
  "      promotedSeq: 提升序号\n" +
  "      prompt: 输入提示\n" +
  "      session: null\n" +
  "      sessionId: 会话ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiSessionMessage:\n" +
  "      childMessages: 子消息\n" +
  "      content: 消息内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      finishReason: 停止原因\n" +
  "      id: 主键\n" +
  "      metadata: 元数据\n" +
  "      metadataComponent: null\n" +
  "      parentId: 父消息ID\n" +
  "      parentMessage: null\n" +
  "      reasoning: 推理内容\n" +
  "      role: 消息角色\n" +
  "      role_label: 消息角色\n" +
  "      seq: 序号\n" +
  "      session: null\n" +
  "      sessionId: 会话ID\n" +
  "      toolDetails: 工具详情\n" +
  "      toolDetailsComponent: null\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiTestCase:\n" +
  "      chatResponse: null\n" +
  "      chatResponseId: 响应ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      genFile: null\n" +
  "      genFileId: 关联文件ID\n" +
  "      id: 主键\n" +
  "      requirement: null\n" +
  "      requirementId: 需求ID\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      testContent: 测试内容\n" +
  "      testData: 测试数据\n" +
  "      testResults: 执行结果\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiTestResult:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      errorLog: 错误日志\n" +
  "      executionTime: 执行时间\n" +
  "      id: 主键\n" +
  "      success: 是否成功\n" +
  "      testCase: null\n" +
  "      testCaseId: 测试用例ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiTodo:\n" +
  "      content: 待办内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dependsOn: 依赖项\n" +
  "      dependsOnComponent: null\n" +
  "      id: 主键\n" +
  "      planId: 计划ID\n" +
  "      position: 位置\n" +
  "      priority: 优先级\n" +
  "      priority_label: 优先级\n" +
  "      session: null\n" +
  "      sessionId: 会话ID\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAiUsageAggregate:\n" +
  "      accountKey: 账号键\n" +
  "      completionTokens: Completion Tokens\n" +
  "      costCredit: Cost Credit\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      id: 主键\n" +
  "      model: 模型名\n" +
  "      promptTokens: Prompt Tokens\n" +
  "      requestCount: 请求次数\n" +
  "      totalTokens: Total Tokens\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "      windowStart: 窗口起始\n" +
  "    NopAiUserAccount:\n" +
  "      accountBaseUrl: 账号BaseUrl\n" +
  "      accountKey: 账号Key\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      enabled: 启用\n" +
  "      id: 主键\n" +
  "      model: 模型名\n" +
  "      modelClass: 模型类\n" +
  "      priority: 优先级\n" +
  "      provider: Provider\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  ""

///|
///文本常量 i18n_text_3
let i18n_text_3 : String = "\n" +
  "\"x:extends\": _nop-ai.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_4
let i18n_text_4 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopAiChannelSession:mutation:\n" +
  "      displayName: Modify Channel Session\n" +
  "    FNPT:NopAiChannelSession:query:\n" +
  "      displayName: Query Channel Session\n" +
  "    FNPT:NopAiChatRequest:mutation:\n" +
  "      displayName: Modify Chat Request\n" +
  "    FNPT:NopAiChatRequest:query:\n" +
  "      displayName: Query Chat Request\n" +
  "    FNPT:NopAiChatResponse:mutation:\n" +
  "      displayName: Modify Response Result\n" +
  "    FNPT:NopAiChatResponse:query:\n" +
  "      displayName: Query Response Result\n" +
  "    FNPT:NopAiEvent:mutation:\n" +
  "      displayName: Modify Agent Event\n" +
  "    FNPT:NopAiEvent:query:\n" +
  "      displayName: Query Agent Event\n" +
  "    FNPT:NopAiGatewayToken:mutation:\n" +
  "      displayName: Modify Gateway Token\n" +
  "    FNPT:NopAiGatewayToken:query:\n" +
  "      displayName: Query Gateway Token\n" +
  "    FNPT:NopAiGenFile:mutation:\n" +
  "      displayName: Modify Generated File\n" +
  "    FNPT:NopAiGenFile:query:\n" +
  "      displayName: Query Generated File\n" +
  "    FNPT:NopAiGenFileHistory:mutation:\n" +
  "      displayName: Modify File History\n" +
  "    FNPT:NopAiGenFileHistory:query:\n" +
  "      displayName: Query File History\n" +
  "    FNPT:NopAiKnowledge:mutation:\n" +
  "      displayName: Modify Knowledge Base\n" +
  "    FNPT:NopAiKnowledge:query:\n" +
  "      displayName: Query Knowledge Base\n" +
  "    FNPT:NopAiModel:mutation:\n" +
  "      displayName: Modify AI Model\n" +
  "    FNPT:NopAiModel:query:\n" +
  "      displayName: Query AI Model\n" +
  "    FNPT:NopAiProject:mutation:\n" +
  "      displayName: Modify AI Project\n" +
  "    FNPT:NopAiProject:query:\n" +
  "      displayName: Query AI Project\n" +
  "    FNPT:NopAiProjectConfig:mutation:\n" +
  "      displayName: Modify Project Config\n" +
  "    FNPT:NopAiProjectConfig:query:\n" +
  "      displayName: Query Project Config\n" +
  "    FNPT:NopAiProjectRule:mutation:\n" +
  "      displayName: Modify Project Rule\n" +
  "    FNPT:NopAiProjectRule:query:\n" +
  "      displayName: Query Project Rule\n" +
  "    FNPT:NopAiPromptTemplate:mutation:\n" +
  "      displayName: Modify Prompt Template\n" +
  "    FNPT:NopAiPromptTemplate:query:\n" +
  "      displayName: Query Prompt Template\n" +
  "    FNPT:NopAiPromptTemplateHistory:mutation:\n" +
  "      displayName: Modify Template History\n" +
  "    FNPT:NopAiPromptTemplateHistory:query:\n" +
  "      displayName: Query Template History\n" +
  "    FNPT:NopAiQuotaWallet:mutation:\n" +
  "      displayName: Modify Quota Wallet\n" +
  "    FNPT:NopAiQuotaWallet:query:\n" +
  "      displayName: Query Quota Wallet\n" +
  "    FNPT:NopAiRequirement:mutation:\n" +
  "      displayName: Modify Requirement Item\n" +
  "    FNPT:NopAiRequirement:query:\n" +
  "      displayName: Query Requirement Item\n" +
  "    FNPT:NopAiRequirementHistory:mutation:\n" +
  "      displayName: Modify Requirement History\n" +
  "    FNPT:NopAiRequirementHistory:query:\n" +
  "      displayName: Query Requirement History\n" +
  "    FNPT:NopAiSession:mutation:\n" +
  "      displayName: Modify Agent Session\n" +
  "    FNPT:NopAiSession:query:\n" +
  "      displayName: Query Agent Session\n" +
  "    FNPT:NopAiSessionContext:mutation:\n" +
  "      displayName: Modify Session Context\n" +
  "    FNPT:NopAiSessionContext:query:\n" +
  "      displayName: Query Session Context\n" +
  "    FNPT:NopAiSessionInput:mutation:\n" +
  "      displayName: Modify Session Input\n" +
  "    FNPT:NopAiSessionInput:query:\n" +
  "      displayName: Query Session Input\n" +
  "    FNPT:NopAiSessionMessage:mutation:\n" +
  "      displayName: Modify Session Message\n" +
  "    FNPT:NopAiSessionMessage:query:\n" +
  "      displayName: Query Session Message\n" +
  "    FNPT:NopAiTestCase:mutation:\n" +
  "      displayName: Modify Test Case\n" +
  "    FNPT:NopAiTestCase:query:\n" +
  "      displayName: Query Test Case\n" +
  "    FNPT:NopAiTestResult:mutation:\n" +
  "      displayName: Modify Test Result\n" +
  "    FNPT:NopAiTestResult:query:\n" +
  "      displayName: Query Test Result\n" +
  "    FNPT:NopAiTodo:mutation:\n" +
  "      displayName: Modify Agent Todo\n" +
  "    FNPT:NopAiTodo:query:\n" +
  "      displayName: Query Agent Todo\n" +
  "    FNPT:NopAiUsageAggregate:mutation:\n" +
  "      displayName: Modify AI Usage Aggregate\n" +
  "    FNPT:NopAiUsageAggregate:query:\n" +
  "      displayName: Query AI Usage Aggregate\n" +
  "    FNPT:NopAiUserAccount:mutation:\n" +
  "      displayName: Modify User Account Binding\n" +
  "    FNPT:NopAiUserAccount:query:\n" +
  "      displayName: Query User Account Binding\n" +
  "    NopAiChannelSession-main:\n" +
  "      displayName: Channel Session\n" +
  "    NopAiChatRequest-main:\n" +
  "      displayName: Chat Request\n" +
  "    NopAiChatResponse-main:\n" +
  "      displayName: Response Result\n" +
  "    NopAiEvent-main:\n" +
  "      displayName: Agent Event\n" +
  "    NopAiGatewayToken-main:\n" +
  "      displayName: Gateway Token\n" +
  "    NopAiGenFile-main:\n" +
  "      displayName: Generated File\n" +
  "    NopAiGenFileHistory-main:\n" +
  "      displayName: File History\n" +
  "    NopAiKnowledge-main:\n" +
  "      displayName: Knowledge Base\n" +
  "    NopAiModel-main:\n" +
  "      displayName: AI Model\n" +
  "    NopAiProject-main:\n" +
  "      displayName: AI Project\n" +
  "    NopAiProjectConfig-main:\n" +
  "      displayName: Project Config\n" +
  "    NopAiProjectRule-main:\n" +
  "      displayName: Project Rule\n" +
  "    NopAiPromptTemplate-main:\n" +
  "      displayName: Prompt Template\n" +
  "    NopAiPromptTemplateHistory-main:\n" +
  "      displayName: Template History\n" +
  "    NopAiQuotaWallet-main:\n" +
  "      displayName: Quota Wallet\n" +
  "    NopAiRequirement-main:\n" +
  "      displayName: Requirement Item\n" +
  "    NopAiRequirementHistory-main:\n" +
  "      displayName: Requirement History\n" +
  "    NopAiSession-main:\n" +
  "      displayName: Agent Session\n" +
  "    NopAiSessionContext-main:\n" +
  "      displayName: Session Context\n" +
  "    NopAiSessionInput-main:\n" +
  "      displayName: Session Input\n" +
  "    NopAiSessionMessage-main:\n" +
  "      displayName: Session Message\n" +
  "    NopAiTestCase-main:\n" +
  "      displayName: Test Case\n" +
  "    NopAiTestResult-main:\n" +
  "      displayName: Test Result\n" +
  "    NopAiTodo-main:\n" +
  "      displayName: Agent Todo\n" +
  "    NopAiUsageAggregate-main:\n" +
  "      displayName: AI Usage Aggregate\n" +
  "    NopAiUserAccount-main:\n" +
  "      displayName: User Account Binding\n" +
  "    test-orm-nop-ai:\n" +
  "      displayName: Test nop-ai\n" +
  ""

///|
///文本常量 i18n_text_5
let i18n_text_5 : String = "\n" +
  "\"x:extends\": _nop-ai-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_6
let i18n_text_6 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopAiChatRequest:mutation:\n" +
  "      displayName: 修改对话请求\n" +
  "    FNPT:NopAiChatRequest:query:\n" +
  "      displayName: 查询对话请求\n" +
  "    FNPT:NopAiChatResponse:mutation:\n" +
  "      displayName: 修改响应结果\n" +
  "    FNPT:NopAiChatResponse:query:\n" +
  "      displayName: 查询响应结果\n" +
  "    FNPT:NopAiEvent:mutation:\n" +
  "      displayName: 修改Agent事件\n" +
  "    FNPT:NopAiEvent:query:\n" +
  "      displayName: 查询Agent事件\n" +
  "    FNPT:NopAiGenFile:mutation:\n" +
  "      displayName: 修改生成文件\n" +
  "    FNPT:NopAiGenFile:query:\n" +
  "      displayName: 查询生成文件\n" +
  "    FNPT:NopAiGenFileHistory:mutation:\n" +
  "      displayName: 修改文件历史\n" +
  "    FNPT:NopAiGenFileHistory:query:\n" +
  "      displayName: 查询文件历史\n" +
  "    FNPT:NopAiKnowledge:mutation:\n" +
  "      displayName: 修改知识库\n" +
  "    FNPT:NopAiKnowledge:query:\n" +
  "      displayName: 查询知识库\n" +
  "    FNPT:NopAiModel:mutation:\n" +
  "      displayName: 修改AI模型\n" +
  "    FNPT:NopAiModel:query:\n" +
  "      displayName: 查询AI模型\n" +
  "    FNPT:NopAiProject:mutation:\n" +
  "      displayName: 修改AI项目\n" +
  "    FNPT:NopAiProject:query:\n" +
  "      displayName: 查询AI项目\n" +
  "    FNPT:NopAiProjectConfig:mutation:\n" +
  "      displayName: 修改项目配置\n" +
  "    FNPT:NopAiProjectConfig:query:\n" +
  "      displayName: 查询项目配置\n" +
  "    FNPT:NopAiProjectRule:mutation:\n" +
  "      displayName: 修改项目规则\n" +
  "    FNPT:NopAiProjectRule:query:\n" +
  "      displayName: 查询项目规则\n" +
  "    FNPT:NopAiPromptTemplate:mutation:\n" +
  "      displayName: 修改提示词模板\n" +
  "    FNPT:NopAiPromptTemplate:query:\n" +
  "      displayName: 查询提示词模板\n" +
  "    FNPT:NopAiPromptTemplateHistory:mutation:\n" +
  "      displayName: 修改模板历史\n" +
  "    FNPT:NopAiPromptTemplateHistory:query:\n" +
  "      displayName: 查询模板历史\n" +
  "    FNPT:NopAiRequirement:mutation:\n" +
  "      displayName: 修改需求条目\n" +
  "    FNPT:NopAiRequirement:query:\n" +
  "      displayName: 查询需求条目\n" +
  "    FNPT:NopAiRequirementHistory:mutation:\n" +
  "      displayName: 修改需求历史\n" +
  "    FNPT:NopAiRequirementHistory:query:\n" +
  "      displayName: 查询需求历史\n" +
  "    FNPT:NopAiSession:mutation:\n" +
  "      displayName: 修改Agent会话\n" +
  "    FNPT:NopAiSession:query:\n" +
  "      displayName: 查询Agent会话\n" +
  "    FNPT:NopAiSessionContext:mutation:\n" +
  "      displayName: 修改会话上下文\n" +
  "    FNPT:NopAiSessionContext:query:\n" +
  "      displayName: 查询会话上下文\n" +
  "    FNPT:NopAiSessionInput:mutation:\n" +
  "      displayName: 修改会话输入\n" +
  "    FNPT:NopAiSessionInput:query:\n" +
  "      displayName: 查询会话输入\n" +
  "    FNPT:NopAiSessionMessage:mutation:\n" +
  "      displayName: 修改会话消息\n" +
  "    FNPT:NopAiSessionMessage:query:\n" +
  "      displayName: 查询会话消息\n" +
  "    FNPT:NopAiTestCase:mutation:\n" +
  "      displayName: 修改测试用例\n" +
  "    FNPT:NopAiTestCase:query:\n" +
  "      displayName: 查询测试用例\n" +
  "    FNPT:NopAiTestResult:mutation:\n" +
  "      displayName: 修改测试结果\n" +
  "    FNPT:NopAiTestResult:query:\n" +
  "      displayName: 查询测试结果\n" +
  "    FNPT:NopAiTodo:mutation:\n" +
  "      displayName: 修改Agent待办\n" +
  "    FNPT:NopAiTodo:query:\n" +
  "      displayName: 查询Agent待办\n" +
  "    NopAiChatRequest-main:\n" +
  "      displayName: 对话请求\n" +
  "    NopAiChatResponse-main:\n" +
  "      displayName: 响应结果\n" +
  "    NopAiEvent-main:\n" +
  "      displayName: Agent事件\n" +
  "    NopAiGenFile-main:\n" +
  "      displayName: 生成文件\n" +
  "    NopAiGenFileHistory-main:\n" +
  "      displayName: 文件历史\n" +
  "    NopAiKnowledge-main:\n" +
  "      displayName: 知识库\n" +
  "    NopAiModel-main:\n" +
  "      displayName: AI模型\n" +
  "    NopAiProject-main:\n" +
  "      displayName: AI项目\n" +
  "    NopAiProjectConfig-main:\n" +
  "      displayName: 项目配置\n" +
  "    NopAiProjectRule-main:\n" +
  "      displayName: 项目规则\n" +
  "    NopAiPromptTemplate-main:\n" +
  "      displayName: 提示词模板\n" +
  "    NopAiPromptTemplateHistory-main:\n" +
  "      displayName: 模板历史\n" +
  "    NopAiRequirement-main:\n" +
  "      displayName: 需求条目\n" +
  "    NopAiRequirementHistory-main:\n" +
  "      displayName: 需求历史\n" +
  "    NopAiSession-main:\n" +
  "      displayName: Agent会话\n" +
  "    NopAiSessionContext-main:\n" +
  "      displayName: 会话上下文\n" +
  "    NopAiSessionInput-main:\n" +
  "      displayName: 会话输入\n" +
  "    NopAiSessionMessage-main:\n" +
  "      displayName: 会话消息\n" +
  "    NopAiTestCase-main:\n" +
  "      displayName: 测试用例\n" +
  "    NopAiTestResult-main:\n" +
  "      displayName: 测试结果\n" +
  "    NopAiTodo-main:\n" +
  "      displayName: Agent待办\n" +
  "    test-orm-nop-ai:\n" +
  "      displayName: 测试nop-ai\n" +
  ""

///|
///文本常量 i18n_text_7
let i18n_text_7 : String = "\n" +
  "\"x:extends\": _nop-ai-web.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_8
let i18n_text_8 : String = "entity:\n" +
  "  label:\n" +
  "    NopAuthDept: Department\n" +
  "    NopAuthEmailCode: Email Code\n" +
  "    NopAuthExtLogin: Ext Login\n" +
  "    NopAuthGroup: User Group\n" +
  "    NopAuthGroupDept: Group Department\n" +
  "    NopAuthGroupUser: Group User\n" +
  "    NopAuthLoginAttempt: Login Attempt\n" +
  "    NopAuthMfaChallenge: MFA Challenge\n" +
  "    NopAuthMfaCredential: WebAuthn Credential\n" +
  "    NopAuthMfaRecoveryCode: MFA Recovery Code\n" +
  "    NopAuthMfaSetting: MFA Setting\n" +
  "    NopAuthMfaTrustedDevice: MFA Trusted Device\n" +
  "    NopAuthOpLog: Operation Log\n" +
  "    NopAuthPosition: Position\n" +
  "    NopAuthRateLimitCounter: Send Code Rate Limit Counter\n" +
  "    NopAuthResource: Menu Resource\n" +
  "    NopAuthResource_main: Menu Resource\n" +
  "    NopAuthRole: Role\n" +
  "    NopAuthRoleDataAuth: Role Data Auth\n" +
  "    NopAuthRoleMfaPolicy: Role MFA Policy\n" +
  "    NopAuthRoleResource: Role Resource\n" +
  "    NopAuthSession: Session\n" +
  "    NopAuthSite: Sub Site\n" +
  "    NopAuthSmsCode: SMS Code\n" +
  "    NopAuthTenant: Tenant\n" +
  "    NopAuthUser: User\n" +
  "    NopAuthUser_tenant: User\n" +
  "    NopAuthUserRole: User Role\n" +
  "    NopAuthUserSubstitution: User Substitution\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopAuthDept:\n" +
  "      deptId: Dept ID\n" +
  "      deptName: Name\n" +
  "      parentId: Parent ID\n" +
  "      orderNum: Order Number\n" +
  "      deptType: Type\n" +
  "      managerId: Manager\n" +
  "      email: Email\n" +
  "      phone: Phone\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      extFlags: Ext Flags\n" +
  "      parent: Parent\n" +
  "      parent.deptName: Parent\n" +
  "      manager: Manager\n" +
  "      manager.userName: Manager\n" +
  "      deptUsers: Users\n" +
  "      children: Children\n" +
  "      groupMappings: GroupMappings\n" +
  "      relatedGroupList: null\n" +
  "      relatedGroupList_ids: null\n" +
  "      relatedGroupList_label: null\n" +
  "    NopAuthEmailCode:\n" +
  "      codeKey: Code Key\n" +
  "      email: Email\n" +
  "      code: Code\n" +
  "      expireAt: Expire At\n" +
  "      failCount: Fail Count\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopAuthExtLogin:\n" +
  "      sid: ID\n" +
  "      userId: User ID\n" +
  "      loginType: Login Type\n" +
  "      loginType_label: null\n" +
  "      extId: External ID\n" +
  "      credential: Credential\n" +
  "      verified: Verified\n" +
  "      lastLoginTime: Last Login Time\n" +
  "      lastLoginIp: Last Login IP\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      user: User\n" +
  "    NopAuthGroup:\n" +
  "      groupId: Group ID\n" +
  "      name: Name\n" +
  "      parentId: Parent ID\n" +
  "      ownerId: Owner ID\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      parent: Parent\n" +
  "      parent.name: Parent\n" +
  "      owner: Owner\n" +
  "      owner.userName: Owner\n" +
  "      children: Children\n" +
  "      deptMappings: Department Mappings\n" +
  "      userMappings: UserMappings\n" +
  "      relatedDeptList: null\n" +
  "      relatedDeptList_ids: null\n" +
  "      relatedDeptList_label: null\n" +
  "      relatedUserList: null\n" +
  "      relatedUserList_ids: null\n" +
  "      relatedUserList_label: null\n" +
  "    NopAuthGroupDept:\n" +
  "      deptId: Department ID\n" +
  "      groupId: Group ID\n" +
  "      includeChild: Include Child\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dept: User\n" +
  "      dept.deptName: User\n" +
  "      group: Group\n" +
  "      group.name: Group\n" +
  "    NopAuthGroupUser:\n" +
  "      userId: USER ID\n" +
  "      groupId: Group ID\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      user: User\n" +
  "      user.userName: User\n" +
  "      group: Group\n" +
  "      group.name: Group\n" +
  "    NopAuthLoginAttempt:\n" +
  "      attemptKey: Attempt Key\n" +
  "      expireAt: Expire At\n" +
  "      failCount: Fail Count\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopAuthMfaChallenge:\n" +
  "      challengeToken: Challenge Token\n" +
  "      userId: User ID\n" +
  "      mfaType: MFA Type\n" +
  "      loginType: Login Type\n" +
  "      tenantId: Tenant ID\n" +
  "      phone: Phone\n" +
  "      expireAt: Expire At\n" +
  "      failCount: Fail Count\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      scene: Scene\n" +
  "      payload: Payload\n" +
  "      verifiedAt: Verified At\n" +
  "    NopAuthMfaCredential:\n" +
  "      sid: SID\n" +
  "      userId: User ID\n" +
  "      credentialId: Credential ID\n" +
  "      publicKey: Public Key\n" +
  "      signCount: Sign Count\n" +
  "      transports: Transports\n" +
  "      name: Name\n" +
  "      status: Status\n" +
  "      lastUsedAt: Last Used At\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      tenantId: Tenant ID\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      user: User\n" +
  "      user.userName: User\n" +
  "    NopAuthMfaRecoveryCode:\n" +
  "      sid: SID\n" +
  "      userId: User ID\n" +
  "      codeHash: Code Hash\n" +
  "      used: Used\n" +
  "      usedAt: Used At\n" +
  "      expireAt: Expire At\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      user: User\n" +
  "      user.userName: User\n" +
  "      setting: MFA Setting\n" +
  "    NopAuthMfaSetting:\n" +
  "      userId: User ID\n" +
  "      mfaType: MFA Type\n" +
  "      secret: Secret\n" +
  "      status: Status\n" +
  "      bindToken: Bind Token\n" +
  "      phone: MFA Phone\n" +
  "      lastVerifiedWindow: Last Verified Window\n" +
  "      lastVerifiedAt: Last Verified At\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      tenantId: Tenant ID\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      totpFailCount: TOTP Fail Count\n" +
  "      totpFailAt: TOTP Fail At\n" +
  "      user: User\n" +
  "      user.userName: User\n" +
  "      recoveryCodes: Recovery Codes\n" +
  "    NopAuthMfaTrustedDevice:\n" +
  "      sid: SID\n" +
  "      userId: User ID\n" +
  "      deviceHash: Device Hash\n" +
  "      deviceName: Device Name\n" +
  "      expireAt: Expire At\n" +
  "      lastUsedAt: Last Used At\n" +
  "      tenantId: Tenant ID\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopAuthOpLog:\n" +
  "      logId: LOG_ID\n" +
  "      userName: USER_NAME\n" +
  "      userId: USER_ID\n" +
  "      sessionId: Session ID\n" +
  "      operation: Operation\n" +
  "      description: Description\n" +
  "      actionTime: Action Time\n" +
  "      usedTime: Used Time\n" +
  "      resultStatus: Result Status\n" +
  "      errorCode: ErrorCode\n" +
  "      retMessage: Return Message\n" +
  "      opRequest: Request\n" +
  "      opResponse: Response\n" +
  "      session: Session\n" +
  "      user: User\n" +
  "      user.userName: User\n" +
  "      session.loginAddr: null\n" +
  "      session.loginDevice: null\n" +
  "    NopAuthPosition:\n" +
  "      positionId: Position ID\n" +
  "      name: Name\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopAuthRateLimitCounter:\n" +
  "      counterKey: Counter Key\n" +
  "      counterCount: Counter Count\n" +
  "      expireAt: Expire At\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopAuthResource:\n" +
  "      resourceId: Resource ID\n" +
  "      siteId: Site Id\n" +
  "      siteId_label: null\n" +
  "      displayName: Display Name\n" +
  "      orderNo: Order NO\n" +
  "      resourceType: Resource Type\n" +
  "      resourceType_label: null\n" +
  "      parentId: Parent Resource\n" +
  "      icon: Icon\n" +
  "      routePath: Route Path\n" +
  "      url: URL\n" +
  "      component: Component\n" +
  "      target: Link Target\n" +
  "      hidden: Hidden\n" +
  "      keepAlive: Keep Alive\n" +
  "      permissions: Permissions\n" +
  "      noAuth: No Auth\n" +
  "      depends: Depends\n" +
  "      isLeaf: Is Leaf\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      authCascadeUp: Auth Cascade Up\n" +
  "      metaConfig: Meta\n" +
  "      propsConfig: Props\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      parent: Parent\n" +
  "      parent.displayName: Parent\n" +
  "      site: Site\n" +
  "      site.displayName: Site\n" +
  "      children: Children\n" +
  "      roleMappings: Roles\n" +
  "      metaConfigComponent: null\n" +
  "      propsConfigComponent: null\n" +
  "      relatedRoleList: null\n" +
  "      relatedRoleList_ids: null\n" +
  "      relatedRoleList_label: null\n" +
  "    NopAuthResource_main:\n" +
  "      resourceId: Resource ID\n" +
  "      siteId: Site Id\n" +
  "      siteId_label: null\n" +
  "      displayName: Display Name\n" +
  "      orderNo: Order NO\n" +
  "      resourceType: Resource Type\n" +
  "      resourceType_label: null\n" +
  "      parentId: Parent Resource\n" +
  "      icon: Icon\n" +
  "      routePath: Route Path\n" +
  "      url: URL\n" +
  "      component: Component\n" +
  "      target: Link Target\n" +
  "      hidden: Hidden\n" +
  "      keepAlive: Keep Alive\n" +
  "      permissions: Permissions\n" +
  "      noAuth: No Auth\n" +
  "      depends: Depends\n" +
  "      isLeaf: Is Leaf\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      authCascadeUp: Auth Cascade Up\n" +
  "      metaConfig: Meta\n" +
  "      propsConfig: Props\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      parent: Parent\n" +
  "      parent.displayName: Parent\n" +
  "      site: Site\n" +
  "      site.displayName: Site\n" +
  "      children: Children\n" +
  "      roleMappings: Roles\n" +
  "      metaConfigComponent: null\n" +
  "      propsConfigComponent: null\n" +
  "      relatedRoleList: null\n" +
  "      relatedRoleList_ids: null\n" +
  "      relatedRoleList_label: null\n" +
  "    NopAuthRole:\n" +
  "      roleId: Role ID\n" +
  "      roleName: Role Name\n" +
  "      childRoleIds: Child Role IDs\n" +
  "      isPrimary: Is Primary\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      userMappings: UserMappings\n" +
  "      resourceMappings: Resources\n" +
  "      relatedUserList: null\n" +
  "      relatedUserList_ids: null\n" +
  "      relatedUserList_label: null\n" +
  "      relatedResourceList: null\n" +
  "      relatedResourceList_ids: null\n" +
  "      relatedResourceList_label: null\n" +
  "      roleUsers: null\n" +
  "      roleResourceIds: null\n" +
  "    NopAuthRoleDataAuth:\n" +
  "      sid: SID\n" +
  "      roleIds: ROLE_IDS\n" +
  "      bizObj: Biz Object\n" +
  "      priority: Priority\n" +
  "      filterConfig: Filter Config\n" +
  "      whenConfig: When Config\n" +
  "      description: Description\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopAuthRoleMfaPolicy:\n" +
  "      roleId: Role ID\n" +
  "      minMfaLevel: Min MFA Level\n" +
  "      allowTrustedDevice: Allow Trusted Device\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      tenantId: Tenant ID\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopAuthRoleResource:\n" +
  "      sid: SID\n" +
  "      roleId: ROLE_ID\n" +
  "      resourceId: Resource ID\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      role: Role\n" +
  "      role.roleName: Role\n" +
  "      resource: Resource\n" +
  "      resource.displayName: Resource\n" +
  "    NopAuthSession:\n" +
  "      sessionId: Session ID\n" +
  "      userId: User ID\n" +
  "      userName: User Name\n" +
  "      tenantId: Tenant ID\n" +
  "      loginAddr: Login Addr\n" +
  "      loginDevice: Login Device\n" +
  "      loginApp: Application\n" +
  "      loginOs: OS\n" +
  "      loginTime: Login Time\n" +
  "      loginType: Login Type\n" +
  "      loginType_label: null\n" +
  "      logoutTime: Logout Time\n" +
  "      logoutType: Logout Type\n" +
  "      logoutType_label: null\n" +
  "      logoutBy: Logout By\n" +
  "      lastAccessTime: Last Access Time\n" +
  "      accessToken: Access Token\n" +
  "      refreshToken: Refresh Token\n" +
  "      cacheData: Cache Data\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      remark: Remark\n" +
  "      user: User\n" +
  "      user.userName: User\n" +
  "    NopAuthSite:\n" +
  "      siteId: Site ID\n" +
  "      displayName: Display Name\n" +
  "      orderNo: Order NO\n" +
  "      url: URL\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      extConfig: Ext Config\n" +
  "      configVersion: Config Version\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      resources: Resources\n" +
  "      resourcesConnection: null\n" +
  "      extConfigComponent: null\n" +
  "      resourcesList: null\n" +
  "    NopAuthSmsCode:\n" +
  "      codeKey: Code Key\n" +
  "      phone: Phone\n" +
  "      code: Code\n" +
  "      expireAt: Expire At\n" +
  "      failCount: Fail Count\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopAuthTenant:\n" +
  "      tenantId: Tenant ID\n" +
  "      name: Name\n" +
  "      beginTime: Begin Time\n" +
  "      endTime: End Time\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopAuthUser:\n" +
  "      userId: User ID\n" +
  "      userName: User Name\n" +
  "      password: Password\n" +
  "      salt: Salt\n" +
  "      nickName: Nick Name\n" +
  "      deptId: Department\n" +
  "      openId: OpenId\n" +
  "      relDeptId: Related Department\n" +
  "      gender: Gender\n" +
  "      gender_label: null\n" +
  "      avatar: Avatar\n" +
  "      email: Email\n" +
  "      emailVerified: Email Verified\n" +
  "      phone: Phone\n" +
  "      phoneVerified: Phone Verified\n" +
  "      birthday: Birthday\n" +
  "      userType: User Type\n" +
  "      userType_label: null\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      idType: ID Type\n" +
  "      idNbr: ID Number\n" +
  "      expireAt: Expire At\n" +
  "      pwdUpdateTime: Password Update Time\n" +
  "      changePwdAtLogin: Change Password At Logon\n" +
  "      realName: Real Name\n" +
  "      managerId: Manager\n" +
  "      workNo: Work NO\n" +
  "      positionId: Position\n" +
  "      telephone: Telephone\n" +
  "      clientId: Client Id\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      tenantId: Tenant ID\n" +
  "      tenantId_label: null\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      extFlags: Ext Flags\n" +
  "      dept: Department\n" +
  "      dept.deptName: Department\n" +
  "      relatedDept: Related Department\n" +
  "      relatedDept.deptName: Related Department\n" +
  "      position: Position\n" +
  "      position.name: Position\n" +
  "      manager: Manager\n" +
  "      manager.userName: Manager\n" +
  "      roleMappings: RoleMappings\n" +
  "      substitutionMappings: Substitution Mappings\n" +
  "      groupMappings: GroupMappings\n" +
  "      avatarComponentFileStatus: null\n" +
  "      relatedRoleList: null\n" +
  "      relatedRoleList_ids: null\n" +
  "      relatedRoleList_label: null\n" +
  "      relatedGroupList: null\n" +
  "      relatedGroupList_ids: null\n" +
  "      relatedGroupList_label: null\n" +
  "    NopAuthUser_tenant:\n" +
  "      userId: User ID\n" +
  "      userName: User Name\n" +
  "      password: Password\n" +
  "      salt: Salt\n" +
  "      nickName: Nick Name\n" +
  "      deptId: Department\n" +
  "      openId: OpenId\n" +
  "      relDeptId: Related Department\n" +
  "      gender: Gender\n" +
  "      gender_label: null\n" +
  "      avatar: Avatar\n" +
  "      email: Email\n" +
  "      emailVerified: Email Verified\n" +
  "      phone: Phone\n" +
  "      phoneVerified: Phone Verified\n" +
  "      birthday: Birthday\n" +
  "      userType: User Type\n" +
  "      userType_label: null\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      idType: ID Type\n" +
  "      idNbr: ID Number\n" +
  "      expireAt: Expire At\n" +
  "      pwdUpdateTime: Password Update Time\n" +
  "      changePwdAtLogin: Change Password At Logon\n" +
  "      realName: Real Name\n" +
  "      managerId: Manager\n" +
  "      workNo: Work NO\n" +
  "      positionId: Position\n" +
  "      telephone: Telephone\n" +
  "      clientId: Client Id\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      tenantId: Tenant ID\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      extFlags: Ext Flags\n" +
  "      dept: Department\n" +
  "      dept.deptName: Department\n" +
  "      relatedDept: Related Department\n" +
  "      relatedDept.deptName: Related Department\n" +
  "      position: Position\n" +
  "      position.name: Position\n" +
  "      manager: Manager\n" +
  "      manager.userName: Manager\n" +
  "      roleMappings: RoleMappings\n" +
  "      substitutionMappings: Substitution Mappings\n" +
  "      groupMappings: GroupMappings\n" +
  "      avatarComponentFileStatus: null\n" +
  "      relatedRoleList: null\n" +
  "      relatedRoleList_ids: null\n" +
  "      relatedRoleList_label: null\n" +
  "      relatedGroupList: null\n" +
  "      relatedGroupList_ids: null\n" +
  "      relatedGroupList_label: null\n" +
  "    NopAuthUserRole:\n" +
  "      userId: User ID\n" +
  "      roleId: Role ID\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      user: User\n" +
  "      user.userName: User\n" +
  "      role: Role\n" +
  "      role.roleName: Role\n" +
  "    NopAuthUserSubstitution:\n" +
  "      sid: SID\n" +
  "      userId: User ID\n" +
  "      substitutedUserId: Substituted User\n" +
  "      workScope: Work Scope\n" +
  "      startTime: Start Time\n" +
  "      endTime: End Time\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      user: User\n" +
  "      user.userName: User\n" +
  "      substitutedUser: Substituted User\n" +
  "      substitutedUser.userName: Substituted User\n" +
  ""

///|
///文本常量 i18n_text_9
let i18n_text_9 : String = "\"x:extends\": _nop-auth.i18n.yaml\n" +
  "\n" +
  "# key: \"value\""

///|
///文本常量 i18n_text_10
let i18n_text_10 : String = "entity:\n" +
  "  label:\n" +
  "    NopAuthDept: 部门\n" +
  "    NopAuthEmailCode: 邮件验证码\n" +
  "    NopAuthExtLogin: 扩展登录方式\n" +
  "    NopAuthGroup: 用户组\n" +
  "    NopAuthGroupDept: 分组部门\n" +
  "    NopAuthGroupUser: 分组用户\n" +
  "    NopAuthLoginAttempt: 登录失败计数\n" +
  "    NopAuthMfaChallenge: MFA挑战码\n" +
  "    NopAuthMfaCredential: WebAuthn凭证\n" +
  "    NopAuthMfaRecoveryCode: MFA恢复码\n" +
  "    NopAuthMfaSetting: 用户MFA配置\n" +
  "    NopAuthMfaTrustedDevice: MFA可信设备\n" +
  "    NopAuthOpLog: 操作日志\n" +
  "    NopAuthPosition: 岗位\n" +
  "    NopAuthRateLimitCounter: 发码限流计数\n" +
  "    NopAuthResource: 菜单资源\n" +
  "    NopAuthResource_main: 菜单资源\n" +
  "    NopAuthRole: 角色\n" +
  "    NopAuthRoleDataAuth: 角色数据权限\n" +
  "    NopAuthRoleMfaPolicy: 角色MFA策略\n" +
  "    NopAuthRoleResource: 角色可访问资源\n" +
  "    NopAuthSession: 会话日志\n" +
  "    NopAuthSite: 子站点\n" +
  "    NopAuthSmsCode: 短信验证码\n" +
  "    NopAuthTenant: 租户\n" +
  "    NopAuthUser: 用户\n" +
  "    NopAuthUserRole: 用户角色\n" +
  "    NopAuthUserSubstitution: 用户代理\n" +
  "    NopAuthUser_tenant: 用户\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopAuthDept:\n" +
  "      children: 子资源\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      deptId: 主键\n" +
  "      deptName: 名称\n" +
  "      deptType: 类型\n" +
  "      deptUsers: 部门用户\n" +
  "      email: 邮件\n" +
  "      extFlags: 扩展标记\n" +
  "      groupMappings: 分组映射\n" +
  "      manager: 部门负责人\n" +
  "      manager.userName: 部门负责人\n" +
  "      managerId: 部门负责人\n" +
  "      orderNum: 排序\n" +
  "      parent: 父资源\n" +
  "      parent.deptName: 父资源\n" +
  "      parentId: 父ID\n" +
  "      phone: 电话\n" +
  "      relatedGroupList: relatedGroupList\n" +
  "      relatedGroupList_ids: relatedGroupList\n" +
  "      relatedGroupList_label: relatedGroupList\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAuthEmailCode:\n" +
  "      code: 验证码\n" +
  "      codeKey: 验证码Key\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      email: 邮箱\n" +
  "      expireAt: 过期时间\n" +
  "      failCount: 失败计数\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "    NopAuthExtLogin:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      credential: 登录密码\n" +
  "      delFlag: 删除标识\n" +
  "      extId: 登录标识\n" +
  "      lastLoginIp: 上次登录IP\n" +
  "      lastLoginTime: 上次登录时间\n" +
  "      loginType: 登录类型\n" +
  "      loginType_label: 登录类型\n" +
  "      remark: 备注\n" +
  "      sid: ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      user: 用户\n" +
  "      userId: 用户ID\n" +
  "      verified: 是否已验证\n" +
  "      version: 数据版本\n" +
  "    NopAuthGroup:\n" +
  "      children: 子分组\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      deptMappings: 部门映射\n" +
  "      groupId: 主键\n" +
  "      name: 名称\n" +
  "      owner: 所有者\n" +
  "      owner.userName: 所有者\n" +
  "      ownerId: 所有者ID\n" +
  "      parent: 父分组\n" +
  "      parent.name: 父分组\n" +
  "      parentId: 父ID\n" +
  "      relatedDeptList: relatedDeptList\n" +
  "      relatedDeptList_ids: relatedDeptList\n" +
  "      relatedDeptList_label: relatedDeptList\n" +
  "      relatedUserList: relatedUserList\n" +
  "      relatedUserList_ids: relatedUserList\n" +
  "      relatedUserList_label: relatedUserList\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userMappings: 用户映射\n" +
  "      version: 数据版本\n" +
  "    NopAuthGroupDept:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dept: 部门\n" +
  "      dept.deptName: 部门\n" +
  "      deptId: 部门ID\n" +
  "      group: 分组\n" +
  "      group.name: 分组\n" +
  "      groupId: 分组ID\n" +
  "      includeChild: 是否包含下级\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAuthGroupUser:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      group: 分组\n" +
  "      group.name: 分组\n" +
  "      groupId: 分组ID\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      user: 用户\n" +
  "      user.userName: 用户\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "    NopAuthLoginAttempt:\n" +
  "      attemptKey: 尝试Key\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      expireAt: 过期时间\n" +
  "      failCount: 失败计数\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "    NopAuthMfaChallenge:\n" +
  "      challengeToken: 挑战令牌\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      expireAt: 过期时间\n" +
  "      failCount: 失败计数\n" +
  "      loginType: 登录方式\n" +
  "      mfaType: MFA类型\n" +
  "      payload: 场景数据\n" +
  "      phone: 手机号\n" +
  "      scene: 场景\n" +
  "      tenantId: 租户ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "      verifiedAt: 验证时间\n" +
  "    NopAuthMfaCredential:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      credentialId: 凭证ID\n" +
  "      delFlag: 删除标识\n" +
  "      lastUsedAt: 最近使用时间\n" +
  "      name: 设备名称\n" +
  "      publicKey: COSE公钥\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      signCount: 签名计数\n" +
  "      status: 凭证状态\n" +
  "      tenantId: 租户ID\n" +
  "      transports: 传输方式\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      user: 用户\n" +
  "      user.userName: 用户\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "    NopAuthMfaRecoveryCode:\n" +
  "      codeHash: 恢复码哈希\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      expireAt: 过期时间\n" +
  "      setting: MFA配置\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      used: 已使用\n" +
  "      usedAt: 使用时间\n" +
  "      user: 用户\n" +
  "      user.userName: 用户\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "    NopAuthMfaSetting:\n" +
  "      bindToken: 绑定令牌\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      lastVerifiedAt: 最近验证时间\n" +
  "      lastVerifiedWindow: 最近验证窗口\n" +
  "      mfaType: MFA类型\n" +
  "      phone: MFA手机号\n" +
  "      recoveryCodes: 恢复码\n" +
  "      remark: 备注\n" +
  "      secret: TOTP密钥\n" +
  "      status: 绑定状态\n" +
  "      tenantId: 租户ID\n" +
  "      totpFailAt: TOTP失败时间\n" +
  "      totpFailCount: TOTP失败计数\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      user: 用户\n" +
  "      user.userName: 用户\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "    NopAuthMfaTrustedDevice:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      deviceHash: 设备指纹\n" +
  "      deviceName: 设备名称\n" +
  "      expireAt: 到期时间\n" +
  "      lastUsedAt: 最近使用时间\n" +
  "      sid: 主键\n" +
  "      tenantId: 租户ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "    NopAuthOpLog:\n" +
  "      actionTime: 操作时间\n" +
  "      description: 操作描述\n" +
  "      errorCode: 错误码\n" +
  "      logId: 主键\n" +
  "      opRequest: 请求参数\n" +
  "      opResponse: 响应数据\n" +
  "      operation: 业务操作\n" +
  "      resultStatus: 操作状态\n" +
  "      retMessage: 返回消息\n" +
  "      session: 会话\n" +
  "      session.loginAddr: 登录地址\n" +
  "      session.loginDevice: 登录设备\n" +
  "      sessionId: 会话ID\n" +
  "      usedTime: 操作时长\n" +
  "      user: 用户\n" +
  "      user.userName: 用户\n" +
  "      userId: 用户ID\n" +
  "      userName: 用户名\n" +
  "    NopAuthPosition:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      name: 名称\n" +
  "      positionId: 主键\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAuthRateLimitCounter:\n" +
  "      counterCount: 计数\n" +
  "      counterKey: 限流Key\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      expireAt: 过期时间\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "    NopAuthResource:\n" +
  "      authCascadeUp: 自动更新父节点的权限\n" +
  "      children: 子资源\n" +
  "      component: 组件名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      depends: 依赖资源\n" +
  "      displayName: 显示名称\n" +
  "      hidden: 是否隐藏\n" +
  "      icon: 图标\n" +
  "      isLeaf: 是否叶子节点\n" +
  "      keepAlive: 隐藏时保持状态\n" +
  "      metaConfig: 扩展配置\n" +
  "      metaConfigComponent: null\n" +
  "      noAuth: 不检查权限\n" +
  "      orderNo: 排序\n" +
  "      parent: 父资源\n" +
  "      parent.displayName: 父资源\n" +
  "      parentId: 父资源ID\n" +
  "      permissions: 权限标识\n" +
  "      propsConfig: 组件属性\n" +
  "      propsConfigComponent: null\n" +
  "      relatedRoleList: relatedRoleList\n" +
  "      relatedRoleList_ids: relatedRoleList\n" +
  "      relatedRoleList_label: relatedRoleList\n" +
  "      remark: 备注\n" +
  "      resourceId: 资源ID\n" +
  "      resourceType: 资源类型\n" +
  "      resourceType_label: 资源类型\n" +
  "      roleMappings: 角色映射\n" +
  "      routePath: 前端路由\n" +
  "      site: 子系统\n" +
  "      site.displayName: 子系统\n" +
  "      siteId: 站点ID\n" +
  "      siteId_label: 站点ID\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      target: 链接目标\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      url: 链接\n" +
  "      version: 数据版本\n" +
  "    NopAuthResource_main:\n" +
  "      authCascadeUp: 自动更新父节点的权限\n" +
  "      children: 子资源\n" +
  "      component: 组件名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      depends: 依赖资源\n" +
  "      displayName: 显示名称\n" +
  "      hidden: 是否隐藏\n" +
  "      icon: 图标\n" +
  "      isLeaf: 是否叶子节点\n" +
  "      keepAlive: 隐藏时保持状态\n" +
  "      metaConfig: 扩展配置\n" +
  "      metaConfigComponent: null\n" +
  "      noAuth: 不检查权限\n" +
  "      orderNo: 排序\n" +
  "      parent: 父资源\n" +
  "      parent.displayName: 父资源\n" +
  "      parentId: 父资源ID\n" +
  "      permissions: 权限标识\n" +
  "      propsConfig: 组件属性\n" +
  "      propsConfigComponent: null\n" +
  "      relatedRoleList: relatedRoleList\n" +
  "      relatedRoleList_ids: relatedRoleList\n" +
  "      relatedRoleList_label: relatedRoleList\n" +
  "      remark: 备注\n" +
  "      resourceId: 资源ID\n" +
  "      resourceType: 资源类型\n" +
  "      resourceType_label: 资源类型\n" +
  "      roleMappings: 角色映射\n" +
  "      routePath: 前端路由\n" +
  "      site: 子系统\n" +
  "      site.displayName: 子系统\n" +
  "      siteId: 站点ID\n" +
  "      siteId_label: 站点ID\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      target: 链接目标\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      url: 链接\n" +
  "      version: 数据版本\n" +
  "    NopAuthRole:\n" +
  "      childRoleIds: 子角色\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      isPrimary: 是否主角色\n" +
  "      relatedResourceList: relatedResourceList\n" +
  "      relatedResourceList_ids: relatedResourceList\n" +
  "      relatedResourceList_label: relatedResourceList\n" +
  "      relatedUserList: relatedUserList\n" +
  "      relatedUserList_ids: relatedUserList\n" +
  "      relatedUserList_label: relatedUserList\n" +
  "      remark: 备注\n" +
  "      resourceMappings: 资源映射\n" +
  "      roleId: 角色ID\n" +
  "      roleName: 角色名\n" +
  "      roleResourceIds: 角色拥有的资源\n" +
  "      roleUsers: 具有此角色的用户\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userMappings: 用户映射\n" +
  "      version: 数据版本\n" +
  "    NopAuthRoleDataAuth:\n" +
  "      bizObj: 业务对象名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      description: 描述\n" +
  "      filterConfig: 业务过滤条件\n" +
  "      priority: 优先级\n" +
  "      remark: 备注\n" +
  "      roleIds: 角色ID\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      whenConfig: 权限应用条件\n" +
  "    NopAuthRoleMfaPolicy:\n" +
  "      allowTrustedDevice: 允许可信设备\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      minMfaLevel: 最低MFA强度\n" +
  "      remark: 备注\n" +
  "      roleId: 角色ID\n" +
  "      tenantId: 租户ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAuthRoleResource:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      remark: 备注\n" +
  "      resource: 资源\n" +
  "      resource.displayName: 资源\n" +
  "      resourceId: 资源ID\n" +
  "      role: 角色\n" +
  "      role.roleName: 角色\n" +
  "      roleId: 角色ID\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAuthSession:\n" +
  "      accessToken: 访问令牌\n" +
  "      cacheData: 缓存数据\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      lastAccessTime: 最后访问时间\n" +
  "      loginAddr: 登录地址\n" +
  "      loginApp: 应用程序\n" +
  "      loginDevice: 登录设备\n" +
  "      loginOs: 操作系统\n" +
  "      loginTime: 登录时间\n" +
  "      loginType: 登录方式\n" +
  "      loginType_label: 登录方式\n" +
  "      logoutBy: 退出操作人\n" +
  "      logoutTime: 退出时间\n" +
  "      logoutType: 退出方式\n" +
  "      logoutType_label: 退出方式\n" +
  "      refreshToken: 刷新令牌\n" +
  "      remark: 备注\n" +
  "      sessionId: 会话ID\n" +
  "      tenantId: 租户ID\n" +
  "      user: 用户\n" +
  "      user.userName: 用户\n" +
  "      userId: 用户ID\n" +
  "      userName: 用户名\n" +
  "    NopAuthSite:\n" +
  "      configVersion: 配置版本\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名称\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      orderNo: 排序\n" +
  "      remark: 备注\n" +
  "      resources: 资源列表\n" +
  "      resourcesConnection: 资源列表\n" +
  "      resourcesList: 资源列表\n" +
  "      siteId: 站点ID\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      url: 链接\n" +
  "      version: 数据版本\n" +
  "    NopAuthSmsCode:\n" +
  "      code: 验证码\n" +
  "      codeKey: 验证码Key\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      expireAt: 过期时间\n" +
  "      failCount: 失败计数\n" +
  "      phone: 手机号\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "    NopAuthTenant:\n" +
  "      beginTime: 开始时间\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      endTime: 结束时间\n" +
  "      name: 名称\n" +
  "      remark: 备注\n" +
  "      status: 租户状态\n" +
  "      status_label: 租户状态\n" +
  "      tenantId: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopAuthUser:\n" +
  "      avatar: 头像\n" +
  "      avatarComponentFileStatus: null\n" +
  "      birthday: 生日\n" +
  "      changePwdAtLogin: 登陆后立刻修改密码\n" +
  "      clientId: 设备ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      dept: 部门\n" +
  "      dept.deptName: 部门\n" +
  "      deptId: 所属部门\n" +
  "      email: 邮件\n" +
  "      emailVerified: 邮件已验证\n" +
  "      expireAt: 用户过期时间\n" +
  "      extFlags: 扩展标记\n" +
  "      gender: 性别\n" +
  "      gender_label: 性别\n" +
  "      groupMappings: 分组映射\n" +
  "      idNbr: 证件号\n" +
  "      idType: 证件类型\n" +
  "      manager: 上级\n" +
  "      manager.userName: 上级\n" +
  "      managerId: 上级\n" +
  "      nickName: 昵称\n" +
  "      openId: 用户外部标识\n" +
  "      password: 密码\n" +
  "      phone: 电话\n" +
  "      phoneVerified: 电话已验证\n" +
  "      position: 岗位\n" +
  "      position.name: 岗位\n" +
  "      positionId: 职务\n" +
  "      pwdUpdateTime: 上次密码更新时间\n" +
  "      realName: 真实姓名\n" +
  "      relDeptId: 相关部门\n" +
  "      relatedDept: 部门\n" +
  "      relatedDept.deptName: 部门\n" +
  "      relatedGroupList: relatedGroupList\n" +
  "      relatedGroupList_ids: relatedGroupList\n" +
  "      relatedGroupList_label: relatedGroupList\n" +
  "      relatedRoleList: relatedRoleList\n" +
  "      relatedRoleList_ids: relatedRoleList\n" +
  "      relatedRoleList_label: relatedRoleList\n" +
  "      remark: 备注\n" +
  "      roleMappings: 角色映射\n" +
  "      salt: 密码加盐\n" +
  "      status: 用户状态\n" +
  "      status_label: 用户状态\n" +
  "      substitutionMappings: 代理人映射\n" +
  "      telephone: 座机\n" +
  "      tenantId: 租户ID\n" +
  "      tenantId_label: 租户ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "      userName: 用户名\n" +
  "      userType: 用户类型\n" +
  "      userType_label: 用户类型\n" +
  "      version: 数据版本\n" +
  "      workNo: 工号\n" +
  "    NopAuthUserRole:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      remark: 备注\n" +
  "      role: 角色\n" +
  "      role.roleName: 角色\n" +
  "      roleId: 角色ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      user: 用户\n" +
  "      user.userName: 用户\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "    NopAuthUserSubstitution:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      endTime: 结束时间\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      startTime: 开始时间\n" +
  "      substitutedUser: 被代理的用户\n" +
  "      substitutedUser.userName: 被代理的用户\n" +
  "      substitutedUserId: 被代理的用户ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      user: 用户\n" +
  "      user.userName: 用户\n" +
  "      userId: 用户ID\n" +
  "      version: 数据版本\n" +
  "      workScope: 工作范围\n" +
  "    NopAuthUser_tenant:\n" +
  "      avatar: 头像\n" +
  "      avatarComponentFileStatus: null\n" +
  "      birthday: 生日\n" +
  "      changePwdAtLogin: 登陆后立刻修改密码\n" +
  "      clientId: 设备ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      dept: 部门\n" +
  "      dept.deptName: 部门\n" +
  "      deptId: 所属部门\n" +
  "      email: 邮件\n" +
  "      emailVerified: 邮件已验证\n" +
  "      expireAt: 用户过期时间\n" +
  "      extFlags: 扩展标记\n" +
  "      gender: 性别\n" +
  "      gender_label: 性别\n" +
  "      groupMappings: 分组映射\n" +
  "      idNbr: 证件号\n" +
  "      idType: 证件类型\n" +
  "      manager: 上级\n" +
  "      manager.userName: 上级\n" +
  "      managerId: 上级\n" +
  "      nickName: 昵称\n" +
  "      openId: 用户外部标识\n" +
  "      password: 密码\n" +
  "      phone: 电话\n" +
  "      phoneVerified: 电话已验证\n" +
  "      position: 岗位\n" +
  "      position.name: 岗位\n" +
  "      positionId: 职务\n" +
  "      pwdUpdateTime: 上次密码更新时间\n" +
  "      realName: 真实姓名\n" +
  "      relDeptId: 相关部门\n" +
  "      relatedDept: 部门\n" +
  "      relatedDept.deptName: 部门\n" +
  "      relatedGroupList: relatedGroupList\n" +
  "      relatedGroupList_ids: relatedGroupList\n" +
  "      relatedGroupList_label: relatedGroupList\n" +
  "      relatedRoleList: relatedRoleList\n" +
  "      relatedRoleList_ids: relatedRoleList\n" +
  "      relatedRoleList_label: relatedRoleList\n" +
  "      remark: 备注\n" +
  "      roleMappings: 角色映射\n" +
  "      salt: 密码加盐\n" +
  "      status: 用户状态\n" +
  "      status_label: 用户状态\n" +
  "      substitutionMappings: 代理人映射\n" +
  "      telephone: 座机\n" +
  "      tenantId: 租户ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "      userName: 用户名\n" +
  "      userType: 用户类型\n" +
  "      userType_label: 用户类型\n" +
  "      version: 数据版本\n" +
  "      workNo: 工号\n" +
  ""

///|
///文本常量 i18n_text_11
let i18n_text_11 : String = "\"x:extends\": _nop-auth.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_12
let i18n_text_12 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopAuthDept:mutation:\n" +
  "      displayName: Modify Department\n" +
  "    FNPT:NopAuthDept:query:\n" +
  "      displayName: Query Department\n" +
  "    FNPT:NopAuthEmailCode:mutation:\n" +
  "      displayName: Modify Email Code\n" +
  "    FNPT:NopAuthEmailCode:query:\n" +
  "      displayName: Query Email Code\n" +
  "    FNPT:NopAuthExtLogin:mutation:\n" +
  "      displayName: Modify Ext Login\n" +
  "    FNPT:NopAuthExtLogin:query:\n" +
  "      displayName: Query Ext Login\n" +
  "    FNPT:NopAuthGroup:mutation:\n" +
  "      displayName: Modify User Group\n" +
  "    FNPT:NopAuthGroup:query:\n" +
  "      displayName: Query User Group\n" +
  "    FNPT:NopAuthLoginAttempt:mutation:\n" +
  "      displayName: Modify Login Attempt\n" +
  "    FNPT:NopAuthLoginAttempt:query:\n" +
  "      displayName: Query Login Attempt\n" +
  "    FNPT:NopAuthMfaChallenge:mutation:\n" +
  "      displayName: Modify MFA Challenge\n" +
  "    FNPT:NopAuthMfaChallenge:query:\n" +
  "      displayName: Query MFA Challenge\n" +
  "    FNPT:NopAuthMfaCredential:mutation:\n" +
  "      displayName: Modify WebAuthn Credential\n" +
  "    FNPT:NopAuthMfaCredential:query:\n" +
  "      displayName: Query WebAuthn Credential\n" +
  "    FNPT:NopAuthMfaRecoveryCode:mutation:\n" +
  "      displayName: Modify MFA Recovery Code\n" +
  "    FNPT:NopAuthMfaRecoveryCode:query:\n" +
  "      displayName: Query MFA Recovery Code\n" +
  "    FNPT:NopAuthMfaSetting:mutation:\n" +
  "      displayName: Modify MFA Setting\n" +
  "    FNPT:NopAuthMfaSetting:query:\n" +
  "      displayName: Query MFA Setting\n" +
  "    FNPT:NopAuthMfaTrustedDevice:mutation:\n" +
  "      displayName: Modify MFA Trusted Device\n" +
  "    FNPT:NopAuthMfaTrustedDevice:query:\n" +
  "      displayName: Query MFA Trusted Device\n" +
  "    FNPT:NopAuthOpLog:mutation:\n" +
  "      displayName: Modify Operation Log\n" +
  "    FNPT:NopAuthOpLog:query:\n" +
  "      displayName: Query Operation Log\n" +
  "    FNPT:NopAuthPosition:mutation:\n" +
  "      displayName: Modify Position\n" +
  "    FNPT:NopAuthPosition:query:\n" +
  "      displayName: Query Position\n" +
  "    FNPT:NopAuthRateLimitCounter:mutation:\n" +
  "      displayName: Modify Send Code Rate Limit Counter\n" +
  "    FNPT:NopAuthRateLimitCounter:query:\n" +
  "      displayName: Query Send Code Rate Limit Counter\n" +
  "    FNPT:NopAuthResource:mutation:\n" +
  "      displayName: Modify Menu Resource\n" +
  "    FNPT:NopAuthResource:query:\n" +
  "      displayName: Query Menu Resource\n" +
  "    FNPT:NopAuthResource_main:mutation:\n" +
  "      displayName: Modify Menu Resource\n" +
  "    FNPT:NopAuthResource_main:query:\n" +
  "      displayName: Query Menu Resource\n" +
  "    FNPT:NopAuthRole:mutation:\n" +
  "      displayName: Modify Role\n" +
  "    FNPT:NopAuthRole:query:\n" +
  "      displayName: Query Role\n" +
  "    FNPT:NopAuthRoleDataAuth:mutation:\n" +
  "      displayName: Modify Role Data Auth\n" +
  "    FNPT:NopAuthRoleDataAuth:query:\n" +
  "      displayName: Query Role Data Auth\n" +
  "    FNPT:NopAuthRoleMfaPolicy:mutation:\n" +
  "      displayName: Modify Role MFA Policy\n" +
  "    FNPT:NopAuthRoleMfaPolicy:query:\n" +
  "      displayName: Query Role MFA Policy\n" +
  "    FNPT:NopAuthSession:mutation:\n" +
  "      displayName: Modify Session\n" +
  "    FNPT:NopAuthSession:query:\n" +
  "      displayName: Query Session\n" +
  "    FNPT:NopAuthSite:mutation:\n" +
  "      displayName: Modify Sub Site\n" +
  "    FNPT:NopAuthSite:query:\n" +
  "      displayName: Query Sub Site\n" +
  "    FNPT:NopAuthSmsCode:mutation:\n" +
  "      displayName: Modify SMS Code\n" +
  "    FNPT:NopAuthSmsCode:query:\n" +
  "      displayName: Query SMS Code\n" +
  "    FNPT:NopAuthTenant:mutation:\n" +
  "      displayName: Modify Tenant\n" +
  "    FNPT:NopAuthTenant:query:\n" +
  "      displayName: Query Tenant\n" +
  "    FNPT:NopAuthUser:mutation:\n" +
  "      displayName: Modify User\n" +
  "    FNPT:NopAuthUser:query:\n" +
  "      displayName: Query User\n" +
  "    FNPT:NopAuthUserSubstitution:mutation:\n" +
  "      displayName: Modify User Substitution\n" +
  "    FNPT:NopAuthUserSubstitution:query:\n" +
  "      displayName: Query User Substitution\n" +
  "    FNPT:NopAuthUser_tenant:mutation:\n" +
  "      displayName: Modify User\n" +
  "    FNPT:NopAuthUser_tenant:query:\n" +
  "      displayName: Query User\n" +
  "    NopAuthDept-deleted:\n" +
  "      displayName: Deleted User\n" +
  "    NopAuthDept-main:\n" +
  "      displayName: Department\n" +
  "    NopAuthDept-tabsView:\n" +
  "      displayName: Department\n" +
  "    NopAuthEmailCode-main:\n" +
  "      displayName: Email Code\n" +
  "    NopAuthExtLogin-main:\n" +
  "      displayName: Ext Login\n" +
  "    NopAuthGroup-main:\n" +
  "      displayName: User Group\n" +
  "    NopAuthLoginAttempt-main:\n" +
  "      displayName: Login Attempt\n" +
  "    NopAuthMfaChallenge-main:\n" +
  "      displayName: MFA Challenge\n" +
  "    NopAuthMfaCredential-main:\n" +
  "      displayName: WebAuthn Credential\n" +
  "    NopAuthMfaRecoveryCode-main:\n" +
  "      displayName: MFA Recovery Code\n" +
  "    NopAuthMfaSetting-main:\n" +
  "      displayName: MFA Setting\n" +
  "    NopAuthMfaTrustedDevice-main:\n" +
  "      displayName: MFA Trusted Device\n" +
  "    NopAuthOpLog-main:\n" +
  "      displayName: Operation Log\n" +
  "    NopAuthPosition-main:\n" +
  "      displayName: Position\n" +
  "    NopAuthRateLimitCounter-main:\n" +
  "      displayName: Send Code Rate Limit Counter\n" +
  "    NopAuthResource-main:\n" +
  "      displayName: Menu Resource\n" +
  "    NopAuthResource_main-main:\n" +
  "      displayName: Menu Resource\n" +
  "    NopAuthRole-main:\n" +
  "      displayName: Role\n" +
  "    NopAuthRoleDataAuth-main:\n" +
  "      displayName: Role Data Auth\n" +
  "    NopAuthRoleMfaPolicy-main:\n" +
  "      displayName: Role MFA Policy\n" +
  "    NopAuthSession-main:\n" +
  "      displayName: Session\n" +
  "    NopAuthSite-main:\n" +
  "      displayName: Sub Site\n" +
  "    NopAuthSmsCode-main:\n" +
  "      displayName: SMS Code\n" +
  "    NopAuthTenant-main:\n" +
  "      displayName: Tenant\n" +
  "    NopAuthUser-changeSelfPass:\n" +
  "      displayName: Change Password\n" +
  "    NopAuthUser-main:\n" +
  "      displayName: User\n" +
  "    NopAuthUserSubstitution-main:\n" +
  "      displayName: User Substitution\n" +
  "    NopAuthUser_tenant-main:\n" +
  "      displayName: User\n" +
  "    test-orm-nop-auth:\n" +
  "      displayName: Test nop-auth\n" +
  ""

///|
///文本常量 i18n_text_13
let i18n_text_13 : String = "\n" +
  "\"x:extends\": _nop-auth-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_14
let i18n_text_14 : String = "entity:\n" +
  "  label:\n" +
  "    NopOauthAuthorization: OAuth Authorization\n" +
  "    NopOauthAuthorizationConsent: OAuth Authorization Consent\n" +
  "    NopOauthRegisteredClient: OAuth Registered Client\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopOauthAuthorization:\n" +
  "      sid: SID\n" +
  "      registeredClientId: Registered Client Id\n" +
  "      principalName: Principal Name\n" +
  "      authorizationGrantType: Authorization Grant Type\n" +
  "      authorizedScopes: Authorization Scope\n" +
  "      attributes: Attributes\n" +
  "      state: State\n" +
  "      authorizationCodeValue: Authorization Code Value\n" +
  "      authorizationCodeIssuedAt: Authorization Code Issued At\n" +
  "      authorizationCodeExpiresAt: Authorization Code Expires At\n" +
  "      authorizationCodeMetadata: Authorization Code Meta\n" +
  "      accessTokenValue: Access Token Value\n" +
  "      accessTokenIssuedAt: Access Token Issued At\n" +
  "      accessTokenExpiresAt: Access Token Expires At\n" +
  "      accessTokenMetadata: Access Token Meta Data\n" +
  "      accessTokenType: Access Token Type\n" +
  "      accessTokenScopes: Access Token Scope\n" +
  "      oidcIdTokenValue: OIDC ID Token Value\n" +
  "      oidcIdTokenIssuedAt: OIDC ID Token Issued At\n" +
  "      oidcIdTokenExpiresAt: OIDC ID Token Expires At\n" +
  "      oidcIdTokenMetadata: OIDC ID Token Meta Data\n" +
  "      refreshTokenValue: Refresh Token Value\n" +
  "      refreshTokenIssuedAt: Refresh Token Issued At\n" +
  "      refreshTokenExpiresAt: Refresh Token Expires At\n" +
  "      refreshTokenMetadata: Refresh Token Meta Data\n" +
  "      userCodeValue: User Code Value\n" +
  "      userCodeIssuedAt: User Code Issued At\n" +
  "      userCodeExpiresAt: User Code Expires At\n" +
  "      userCodeMetadata: User Code Meta Data\n" +
  "      deviceCodeValue: Device Code Value\n" +
  "      deviceCodeIssuedAt: Device Code Issued At\n" +
  "      deviceCodeExpiresAt: Device Code Expires At\n" +
  "      deviceCodeMetadata: Device Code Meta Data\n" +
  "    NopOauthAuthorizationConsent:\n" +
  "      registeredClientId: Registered Client Id\n" +
  "      principalName: Principal Name\n" +
  "      authorities: Authorities\n" +
  "    NopOauthRegisteredClient:\n" +
  "      sid: SID\n" +
  "      clientId: Client Id\n" +
  "      clientIdIssuedAt: Client Id Issued At\n" +
  "      clientSecret: Client Secret\n" +
  "      clientSecretExpiresAt: Client Secret Expires At\n" +
  "      clientName: Client Name\n" +
  "      clientAuthenticationMethods: Client Authentication Method\n" +
  "      authorizationGrantTypes: Authorization Grant Types\n" +
  "      redirectUris: Redirect Uris\n" +
  "      postLogoutRedirectUris: Post Logout Redirect Uris\n" +
  "      scopes: Scopes\n" +
  "      clientSettings: Client Settings\n" +
  "      tokenSettings: Token Settings\n" +
  ""

///|
///文本常量 i18n_text_15
let i18n_text_15 : String = "\n" +
  "\"x:extends\": _nop-oauth.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_16
let i18n_text_16 : String = "entity:\n" +
  "  label:\n" +
  "    NopOauthAuthorization: Oauth认证记录\n" +
  "    NopOauthAuthorizationConsent: Oauth许可\n" +
  "    NopOauthRegisteredClient: Oauth注册客户端\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopOauthAuthorization:\n" +
  "      accessTokenExpiresAt: AccessToken过期时间\n" +
  "      accessTokenIssuedAt: AccessToken发放时间\n" +
  "      accessTokenMetadata: AccessToken元数据\n" +
  "      accessTokenScopes: AccessToken权限范围\n" +
  "      accessTokenType: AccessToken类型\n" +
  "      accessTokenValue: AccessToken\n" +
  "      attributes: 扩展属性\n" +
  "      authorizationCodeExpiresAt: AuthorizationCode过期时间\n" +
  "      authorizationCodeIssuedAt: AuthorizationCode发放时间\n" +
  "      authorizationCodeMetadata: AuthorizationCode元数据\n" +
  "      authorizationCodeValue: AuthorizationCode值\n" +
  "      authorizationGrantType: 授权类型\n" +
  "      authorizedScopes: 授权范围\n" +
  "      deviceCodeExpiresAt: DeviceCode过期时间\n" +
  "      deviceCodeIssuedAt: DeviceCode发放时间\n" +
  "      deviceCodeMetadata: DeviceCode元数据\n" +
  "      deviceCodeValue: DeviceCode值\n" +
  "      oidcIdTokenExpiresAt: OidcIdToken过期时间\n" +
  "      oidcIdTokenIssuedAt: OidcIdToken发放时间\n" +
  "      oidcIdTokenMetadata: OidcIdToken元数据\n" +
  "      oidcIdTokenValue: OidcIdToken值\n" +
  "      principalName: 客户端名称\n" +
  "      refreshTokenExpiresAt: RefreshToken过期时间\n" +
  "      refreshTokenIssuedAt: RefreshToken发放时间\n" +
  "      refreshTokenMetadata: RefreshToken元数据\n" +
  "      refreshTokenValue: RefreshToken值\n" +
  "      registeredClientId: 客户端ID\n" +
  "      sid: Id\n" +
  "      state: 状态码\n" +
  "      userCodeExpiresAt: UserCode过期时间\n" +
  "      userCodeIssuedAt: UserCode发放时间\n" +
  "      userCodeMetadata: UserCode元数据\n" +
  "      userCodeValue: UserCode值\n" +
  "    NopOauthAuthorizationConsent:\n" +
  "      authorities: 扩展属性\n" +
  "      principalName: 客户端名称\n" +
  "      registeredClientId: 注册客户端ID\n" +
  "    NopOauthRegisteredClient:\n" +
  "      authorizationGrantTypes: 客户端认证类型\n" +
  "      clientAuthenticationMethods: 客户端授权方法\n" +
  "      clientId: 客户端ID\n" +
  "      clientIdIssuedAt: 客户端ID发放时间\n" +
  "      clientName: 客户端名称\n" +
  "      clientSecret: 客户端密码\n" +
  "      clientSecretExpiresAt: 客户端密码过期时间\n" +
  "      clientSettings: 客户端设置\n" +
  "      postLogoutRedirectUris: Logout重定向URI\n" +
  "      redirectUris: 重定向URI\n" +
  "      scopes: 授权范围\n" +
  "      sid: Id\n" +
  "      tokenSettings: Token设置\n" +
  ""

///|
///文本常量 i18n_text_17
let i18n_text_17 : String = "\n" +
  "\"x:extends\": _nop-oauth.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_18
let i18n_text_18 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopOauthAuthorization:mutation:\n" +
  "      displayName: Modify OAuth Authorization\n" +
  "    FNPT:NopOauthAuthorization:query:\n" +
  "      displayName: Query OAuth Authorization\n" +
  "    FNPT:NopOauthAuthorizationConsent:mutation:\n" +
  "      displayName: Modify OAuth Authorization Consent\n" +
  "    FNPT:NopOauthAuthorizationConsent:query:\n" +
  "      displayName: Query OAuth Authorization Consent\n" +
  "    FNPT:NopOauthRegisteredClient:mutation:\n" +
  "      displayName: Modify OAuth Registered Client\n" +
  "    FNPT:NopOauthRegisteredClient:query:\n" +
  "      displayName: Query OAuth Registered Client\n" +
  "    NopOauthAuthorization-main:\n" +
  "      displayName: OAuth Authorization\n" +
  "    NopOauthAuthorizationConsent-main:\n" +
  "      displayName: OAuth Authorization Consent\n" +
  "    NopOauthRegisteredClient-main:\n" +
  "      displayName: OAuth Registered Client\n" +
  "    test-orm-nop-oauth:\n" +
  "      displayName: Test nop-oauth\n" +
  ""

///|
///文本常量 i18n_text_19
let i18n_text_19 : String = "\n" +
  "\"x:extends\": _nop-oauth-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_20
let i18n_text_20 : String = "entity:\n" +
  "  label:\n" +
  "    NopBatchFile: Batch File\n" +
  "    NopBatchRecordResult: Batch Record Result\n" +
  "    NopBatchTask: Batch Task\n" +
  "    NopBatchTaskVar: Batch Task Variable\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopBatchFile:\n" +
  "      sid: SID\n" +
  "      fileName: File Name\n" +
  "      filePath: File Path\n" +
  "      fileLength: File Length\n" +
  "      fileCategory: File Category\n" +
  "      fileSource: File Source\n" +
  "      batchTaskId: Batch Task ID\n" +
  "      processState: Process State\n" +
  "      acceptDate: Accept Date\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopBatchRecordResult:\n" +
  "      batchTaskId: Batch Task ID\n" +
  "      recordKey: Record Key\n" +
  "      resultStatus: Result Status\n" +
  "      resultCode: Result Code\n" +
  "      resultMsg: Result Message\n" +
  "      errorStack: Error Stack\n" +
  "      recordInfo: Record Info\n" +
  "      retryCount: Retry Count\n" +
  "      batchSize: Batch Size\n" +
  "      handleStatus: Handle Status\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      task: Batch Task\n" +
  "    NopBatchTask:\n" +
  "      sid: SID\n" +
  "      taskName: Task Name\n" +
  "      taskKey: Task Key\n" +
  "      taskStatus: Task Status\n" +
  "      taskStatus_label: null\n" +
  "      startTime: Start Time\n" +
  "      endTime: End Time\n" +
  "      taskParams: Task Params\n" +
  "      execCount: Exec Count\n" +
  "      workerId: Worker ID\n" +
  "      inputFileId: Input File\n" +
  "      flowStepId: Flow Step ID\n" +
  "      flowId: Flow ID\n" +
  "      restartTime: Restart Time\n" +
  "      resultStatus: Result Status\n" +
  "      resultCode: Result Code\n" +
  "      resultMsg: Result Message\n" +
  "      errorStack: Error Stack\n" +
  "      completedIndex: Completed Index\n" +
  "      completeItemCount: Complete Item Count\n" +
  "      loadRetryCount: Load Retry Count\n" +
  "      loadSkipCount: Load Skip Count\n" +
  "      retryItemCount: Retry Item Count\n" +
  "      processItemCount: Process Item Count\n" +
  "      skipItemCount: Skip Item Count\n" +
  "      writeItemCount: Write Item Count\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      inputFile: Input File\n" +
  "      taskVars: Task State Vars\n" +
  "      taskParamsComponent: null\n" +
  "    NopBatchTaskVar:\n" +
  "      batchTaskId: Batch Task Id\n" +
  "      fieldName: Field Name\n" +
  "      fieldType: Field Type\n" +
  "      stringValue: String Value\n" +
  "      decimalValue: Decimal Value\n" +
  "      longValue: Long Value\n" +
  "      dateValue: Date Value\n" +
  "      timestampValue: Timestamp Value\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      task: Batch Task\n" +
  "dict:\n" +
  "  label:\n" +
  "    batch/task-status: Batch Task Status\n" +
  "dict.option.label:\n" +
  "  batch/task-status:\n" +
  "    '0': Created\n" +
  "    '10': Running\n" +
  "    '20': Suspended\n" +
  "    '30': Completed\n" +
  "    '40': Failed\n" +
  "    '50': Cancelled\n" +
  "    '60': Killed\n" +
  ""

///|
///文本常量 i18n_text_21
let i18n_text_21 : String = "\n" +
  "“x:extends”: _nop-batch.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_22
let i18n_text_22 : String = "entity:\n" +
  "  label:\n" +
  "    NopBatchFile: 批处理文件\n" +
  "    NopBatchRecordResult: 批处理记录结果\n" +
  "    NopBatchTask: 批处理任务\n" +
  "    NopBatchTaskVar: 批处理任务状态变量\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopBatchFile:\n" +
  "      acceptDate: 文件接收时间\n" +
  "      batchTaskId: 批处理任务\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      fileCategory: 文件分类\n" +
  "      fileLength: 文件长度\n" +
  "      fileName: 文件名\n" +
  "      filePath: 文件路径\n" +
  "      fileSource: 文件来源\n" +
  "      processState: 处理状态\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopBatchRecordResult:\n" +
  "      batchSize: 批次大小\n" +
  "      batchTaskId: 主键\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      errorStack: 错误堆栈\n" +
  "      handleStatus: 处理状态\n" +
  "      recordInfo: 记录信息\n" +
  "      recordKey: 记录唯一键\n" +
  "      resultCode: 返回码\n" +
  "      resultMsg: 返回消息\n" +
  "      resultStatus: 返回状态码\n" +
  "      retryCount: 重试次数\n" +
  "      task: 批处理任务\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopBatchTask:\n" +
  "      completeItemCount: 完成条目数量\n" +
  "      completedIndex: 已完成记录下标\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      endTime: 任务结束时间\n" +
  "      errorStack: 错误堆栈\n" +
  "      execCount: 执行次数\n" +
  "      flowId: 关联流程ID\n" +
  "      flowStepId: 关联流程步骤ID\n" +
  "      inputFile: 批处理文件\n" +
  "      inputFileId: 输入文件\n" +
  "      loadRetryCount: 重试加载次数\n" +
  "      loadSkipCount: 加载跳过数量\n" +
  "      processItemCount: 处理条目数量\n" +
  "      remark: 备注\n" +
  "      restartTime: 重启时间\n" +
  "      resultCode: 返回码\n" +
  "      resultMsg: 返回消息\n" +
  "      resultStatus: 返回状态码\n" +
  "      retryItemCount: 重试条目次数\n" +
  "      sid: SID\n" +
  "      skipItemCount: 跳过条目数量\n" +
  "      startTime: 任务启动时间\n" +
  "      taskKey: 唯一Key\n" +
  "      taskName: 任务名\n" +
  "      taskParams: 任务参数\n" +
  "      taskParamsComponent: null\n" +
  "      taskStatus: 任务状态\n" +
  "      taskStatus_label: 任务状态\n" +
  "      taskVars: 任务状态变量\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      workerId: 执行者\n" +
  "      writeItemCount: 写入条目数量\n" +
  "    NopBatchTaskVar:\n" +
  "      batchTaskId: 主键\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dateValue: 日期值\n" +
  "      decimalValue: 浮点值\n" +
  "      fieldName: 变量名\n" +
  "      fieldType: 变量类型\n" +
  "      longValue: 整数型\n" +
  "      stringValue: 字符串值\n" +
  "      task: 批处理任务\n" +
  "      timestampValue: 时间点值\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  ""

///|
///文本常量 i18n_text_23
let i18n_text_23 : String = "\n" +
  "\"x:extends\": _nop-batch.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_24
let i18n_text_24 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopBatchFile:mutation:\n" +
  "      displayName: Modify Batch File\n" +
  "    FNPT:NopBatchFile:query:\n" +
  "      displayName: Query Batch File\n" +
  "    FNPT:NopBatchRecordResult:mutation:\n" +
  "      displayName: Modify Batch Record Result\n" +
  "    FNPT:NopBatchRecordResult:query:\n" +
  "      displayName: Query Batch Record Result\n" +
  "    FNPT:NopBatchTask:mutation:\n" +
  "      displayName: Modify Batch Task\n" +
  "    FNPT:NopBatchTask:query:\n" +
  "      displayName: Query Batch Task\n" +
  "    NopBatchFile-main:\n" +
  "      displayName: Batch File\n" +
  "    NopBatchRecordResult-main:\n" +
  "      displayName: Batch Record Result\n" +
  "    NopBatchTask-main:\n" +
  "      displayName: Batch Task\n" +
  "    test-nop-batch:\n" +
  "      displayName: ''\n" +
  "    test-orm-nop-batch:\n" +
  "      displayName: Test nop-batch\n" +
  ""

///|
///文本常量 i18n_text_25
let i18n_text_25 : String = "\n" +
  "\"x:extends\": _nop-batch-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_26
let i18n_text_26 : String = "entity:\n" +
  "  label:\n" +
  "    NopCodeAnnotationUsage: Annotation Usage\n" +
  "    NopCodeCall: Method Call\n" +
  "    NopCodeDataFlow: Data Flow\n" +
  "    NopCodeDependency: File Dependency\n" +
  "    NopCodeFile: Code File\n" +
  "    NopCodeFlow: Execution Flow\n" +
  "    NopCodeFlowMembership: Execution Flow Membership\n" +
  "    NopCodeGraphMetric: Graph Metric\n" +
  "    NopCodeIndex: Code Index\n" +
  "    NopCodeInheritance: Inheritance\n" +
  "    NopCodeSemanticEdge: Semantic Edge\n" +
  "    NopCodeShardLedger: Shard Ledger\n" +
  "    NopCodeSymbol: Symbol\n" +
  "    NopCodeSymbolAlias: Symbol Alias\n" +
  "    NopCodeUnresolvedRef: Unresolved Reference\n" +
  "    NopCodeUsage: Symbol Usage\n" +
  "    NopResourceDependency: Resource Dependency\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopCodeAnnotationUsage:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      annotationTypeId: null\n" +
  "      annotatedSymbolId: null\n" +
  "      line: null\n" +
  "      column: null\n" +
  "      attributes: null\n" +
  "      provenance: null\n" +
  "      index: null\n" +
  "      annotationType: null\n" +
  "      annotationType.name: null\n" +
  "      annotatedSymbol: null\n" +
  "      annotatedSymbol.name: null\n" +
  "      attributesComponent: null\n" +
  "    NopCodeCall:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      callerId: null\n" +
  "      calleeId: null\n" +
  "      fileId: null\n" +
  "      line: null\n" +
  "      column: null\n" +
  "      callType: null\n" +
  "      callType_label: null\n" +
  "      context: null\n" +
  "      provenance: null\n" +
  "      metadata: null\n" +
  "      confidence: null\n" +
  "      index: null\n" +
  "      caller: null\n" +
  "      caller.name: null\n" +
  "      callee: null\n" +
  "      callee.name: null\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      metadataComponent: null\n" +
  "    NopCodeDataFlow:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      enclosingSymbolId: null\n" +
  "      fileId: null\n" +
  "      varName: null\n" +
  "      defSiteKind: null\n" +
  "      defSiteKind_label: null\n" +
  "      defSymbolId: null\n" +
  "      defLine: null\n" +
  "      defColumn: null\n" +
  "      useSymbolId: null\n" +
  "      useLine: null\n" +
  "      useColumn: null\n" +
  "      flowKind: null\n" +
  "      flowKind_label: null\n" +
  "      provenance: null\n" +
  "      index: null\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      enclosingSymbol: null\n" +
  "      enclosingSymbol.name: null\n" +
  "    NopCodeDependency:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      sourceFilePath: null\n" +
  "      targetFilePath: null\n" +
  "      importStatement: null\n" +
  "      resolved: null\n" +
  "      dependencyKeyHash: null\n" +
  "      index: null\n" +
  "    NopCodeFile:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      filePath: null\n" +
  "      packageName: null\n" +
  "      language: null\n" +
  "      lineCount: null\n" +
  "      imports: null\n" +
  "      sourceCode: null\n" +
  "      fileHash: null\n" +
  "      lastModified: null\n" +
  "      fileSize: null\n" +
  "      index: null\n" +
  "      symbols: null\n" +
  "      usages: null\n" +
  "      calls: null\n" +
  "      unresolvedRefs: null\n" +
  "      dataFlows: null\n" +
  "      importsComponent: null\n" +
  "    NopCodeFlow:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      name: null\n" +
  "      entryPointId: null\n" +
  "      entryPointQualifiedName: null\n" +
  "      depth: null\n" +
  "      symbolCount: null\n" +
  "      fileSpread: null\n" +
  "      externalScore: null\n" +
  "      securityScore: null\n" +
  "      testGap: null\n" +
  "      depthScore: null\n" +
  "      overallScore: null\n" +
  "      status: null\n" +
  "      status_label: null\n" +
  "      createTime: null\n" +
  "      updateTime: null\n" +
  "      createdBy: null\n" +
  "      updatedBy: null\n" +
  "      index: null\n" +
  "      entryPoint: null\n" +
  "      entryPoint.name: null\n" +
  "      memberships: null\n" +
  "    NopCodeFlowMembership:\n" +
  "      id: null\n" +
  "      flowId: null\n" +
  "      symbolId: null\n" +
  "      depth: null\n" +
  "      isEntry: null\n" +
  "      createTime: null\n" +
  "      createdBy: null\n" +
  "      updateTime: null\n" +
  "      updatedBy: null\n" +
  "      indexId: null\n" +
  "      flow: null\n" +
  "      flow.name: null\n" +
  "      symbol: null\n" +
  "      symbol.name: null\n" +
  "    NopCodeGraphMetric:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      metricType: null\n" +
  "      metricType_label: null\n" +
  "      symbolId: null\n" +
  "      communityId: null\n" +
  "      score: null\n" +
  "      rankNo: null\n" +
  "      entryPointType: null\n" +
  "      computedAt: null\n" +
  "      extData: null\n" +
  "      createTime: null\n" +
  "      updateTime: null\n" +
  "      extDataComponent: null\n" +
  "    NopCodeIndex:\n" +
  "      id: null\n" +
  "      name: null\n" +
  "      rootPath: null\n" +
  "      language: null\n" +
  "      symbolCount: null\n" +
  "      fileCount: null\n" +
  "      status: null\n" +
  "      status_label: null\n" +
  "      lastIndexed: null\n" +
  "      indexVersion: null\n" +
  "      createTime: null\n" +
  "      updateTime: null\n" +
  "      graphFingerprint: null\n" +
  "      graphExtractors: null\n" +
  "      files: null\n" +
  "      symbols: null\n" +
  "      dependencies: null\n" +
  "      resourceDependencies: null\n" +
  "      flows: null\n" +
  "      usages: null\n" +
  "      calls: null\n" +
  "      inheritances: null\n" +
  "      annotationUsages: null\n" +
  "      semanticEdges: null\n" +
  "      unresolvedRefs: null\n" +
  "      dataFlows: null\n" +
  "    NopCodeInheritance:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      subTypeId: null\n" +
  "      superTypeId: null\n" +
  "      relationType: null\n" +
  "      relationType_label: null\n" +
  "      provenance: null\n" +
  "      index: null\n" +
  "      subType: null\n" +
  "      subType.name: null\n" +
  "      superType: null\n" +
  "      superType.name: null\n" +
  "    NopCodeSemanticEdge:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      sourceSymbolId: null\n" +
  "      targetSymbolId: null\n" +
  "      directed: null\n" +
  "      relationType: null\n" +
  "      relationType_label: null\n" +
  "      confidence: null\n" +
  "      confidenceScore: null\n" +
  "      rationale: null\n" +
  "      extractorId: null\n" +
  "      extData: null\n" +
  "      createdBy: null\n" +
  "      createTime: null\n" +
  "      provenance: null\n" +
  "      updatedBy: null\n" +
  "      updateTime: null\n" +
  "      index: null\n" +
  "      sourceSymbol: null\n" +
  "      sourceSymbol.name: null\n" +
  "      targetSymbol: null\n" +
  "      targetSymbol.name: null\n" +
  "      extDataComponent: null\n" +
  "    NopCodeShardLedger:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      shardId: null\n" +
  "      status: null\n" +
  "      completedAt: null\n" +
  "    NopCodeSymbol:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      fileId: null\n" +
  "      query: null\n" +
  "      kind: null\n" +
  "      kind_label: null\n" +
  "      packageName: null\n" +
  "      name: null\n" +
  "      qualifiedName: null\n" +
  "      accessModifier: null\n" +
  "      accessModifier_label: null\n" +
  "      deprecated: null\n" +
  "      documentation: null\n" +
  "      line: null\n" +
  "      column: null\n" +
  "      endLine: null\n" +
  "      endColumn: null\n" +
  "      usageCount: null\n" +
  "      parentId: null\n" +
  "      declaringSymbolId: null\n" +
  "      superClassName: null\n" +
  "      modifiers: null\n" +
  "      signature: null\n" +
  "      returnType: null\n" +
  "      fieldType: null\n" +
  "      extData: null\n" +
  "      rawReturnType: null\n" +
  "      rawFieldType: null\n" +
  "      filePath: null\n" +
  "      language: null\n" +
  "      isExported: null\n" +
  "      isAsync: null\n" +
  "      typeParameters: null\n" +
  "      symbolKey: null\n" +
  "      symbolKeyVersion: null\n" +
  "      legacyId: null\n" +
  "      index: null\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      parent: null\n" +
  "      parent.name: null\n" +
  "      declaringSymbol: null\n" +
  "      declaringSymbol.name: null\n" +
  "      children: null\n" +
  "      members: null\n" +
  "      usages: null\n" +
  "      annotations: null\n" +
  "      entryFlows: null\n" +
  "      flowMemberships: null\n" +
  "      callees: null\n" +
  "      callers: null\n" +
  "      superTypes: null\n" +
  "      subTypes: null\n" +
  "      enclosingUsages: null\n" +
  "      annotationUsages: null\n" +
  "      dataFlows: null\n" +
  "      extDataComponent: null\n" +
  "    NopCodeSymbolAlias:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      oldKey: null\n" +
  "      newKey: null\n" +
  "      reason: null\n" +
  "      status: null\n" +
  "      oldSymbolId: null\n" +
  "      newSymbolId: null\n" +
  "      createdAt: null\n" +
  "      validFrom: null\n" +
  "      validTo: null\n" +
  "      deletedAt: null\n" +
  "      deleteReason: null\n" +
  "    NopCodeUnresolvedRef:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      fromSymbolId: null\n" +
  "      fileId: null\n" +
  "      referenceName: null\n" +
  "      referenceKind: null\n" +
  "      referenceKind_label: null\n" +
  "      line: null\n" +
  "      column: null\n" +
  "      candidates: null\n" +
  "      status: null\n" +
  "      status_label: null\n" +
  "      resolvedTargetId: null\n" +
  "      attemptCount: null\n" +
  "      lastAttemptAt: null\n" +
  "      index: null\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      candidatesComponent: null\n" +
  "    NopCodeUsage:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      symbolId: null\n" +
  "      fileId: null\n" +
  "      kind: null\n" +
  "      kind_label: null\n" +
  "      line: null\n" +
  "      column: null\n" +
  "      enclosingSymbolId: null\n" +
  "      context: null\n" +
  "      provenance: null\n" +
  "      metadata: null\n" +
  "      channel: null\n" +
  "      nature: null\n" +
  "      index: null\n" +
  "      symbol: null\n" +
  "      symbol.name: null\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      enclosingSymbol: null\n" +
  "      enclosingSymbol.name: null\n" +
  "      metadataComponent: null\n" +
  "    NopResourceDependency:\n" +
  "      id: null\n" +
  "      indexId: null\n" +
  "      fromPath: null\n" +
  "      toPath: null\n" +
  "      edgeType: null\n" +
  "      edgeType_label: null\n" +
  "      deltaLayer: null\n" +
  "      layerPriority: null\n" +
  "      moduleId: null\n" +
  "      resolved: null\n" +
  "      heuristic: null\n" +
  "      extractorId: null\n" +
  "      version: null\n" +
  "      createTime: null\n" +
  "      updateTime: null\n" +
  "      extData: null\n" +
  "      index: null\n" +
  "      extDataComponent: null\n" +
  ""

///|
///文本常量 i18n_text_27
let i18n_text_27 : String = "\n" +
  "\"x:extends\": _nop-code.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_28
let i18n_text_28 : String = "entity:\n" +
  "  label:\n" +
  "    NopCodeAnnotationUsage: 注解使用\n" +
  "    NopCodeCall: 方法调用\n" +
  "    NopCodeDataFlow: 数据流\n" +
  "    NopCodeDependency: 文件依赖\n" +
  "    NopCodeFile: 代码文件\n" +
  "    NopCodeFlow: 执行流\n" +
  "    NopCodeFlowMembership: 执行流成员\n" +
  "    NopCodeGraphMetric: 图度量\n" +
  "    NopCodeIndex: 代码索引\n" +
  "    NopCodeInheritance: 继承关系\n" +
  "    NopCodeSemanticEdge: 语义边\n" +
  "    NopCodeShardLedger: 分片构建登记\n" +
  "    NopCodeSymbol: 符号\n" +
  "    NopCodeSymbolAlias: 符号身份别名\n" +
  "    NopCodeUnresolvedRef: 未解析引用\n" +
  "    NopCodeUsage: 符号引用\n" +
  "    NopResourceDependency: 资源依赖\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopCodeAnnotationUsage:\n" +
  "      annotatedSymbol: null\n" +
  "      annotatedSymbol.name: null\n" +
  "      annotatedSymbolId: 被注解符号ID\n" +
  "      annotationType: null\n" +
  "      annotationType.name: null\n" +
  "      annotationTypeId: 注解类型ID\n" +
  "      attributes: 属性值\n" +
  "      attributesComponent: null\n" +
  "      column: 列号\n" +
  "      id: ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      line: 行号\n" +
  "      provenance: 来源\n" +
  "    NopCodeCall:\n" +
  "      callType: 调用类型\n" +
  "      callType_label: 调用类型\n" +
  "      callee: null\n" +
  "      callee.name: null\n" +
  "      calleeId: 被调用方ID\n" +
  "      caller: null\n" +
  "      caller.name: null\n" +
  "      callerId: 调用方ID\n" +
  "      column: 列号\n" +
  "      confidence: 置信度\n" +
  "      context: 上下文\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      fileId: 文件ID\n" +
  "      id: ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      line: 行号\n" +
  "      metadata: 元数据\n" +
  "      metadataComponent: null\n" +
  "      provenance: 来源\n" +
  "    NopCodeDataFlow:\n" +
  "      defColumn: 定义列\n" +
  "      defLine: 定义行\n" +
  "      defSiteKind: 定义点类型\n" +
  "      defSiteKind_label: 定义点类型\n" +
  "      defSymbolId: 定义点符号ID\n" +
  "      enclosingSymbol: null\n" +
  "      enclosingSymbol.name: null\n" +
  "      enclosingSymbolId: 所在符号ID\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      fileId: 文件ID\n" +
  "      flowKind: 流类型\n" +
  "      flowKind_label: 流类型\n" +
  "      id: ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      provenance: 来源\n" +
  "      useColumn: 消费列\n" +
  "      useLine: 消费行\n" +
  "      useSymbolId: 消费点符号ID\n" +
  "      varName: 变量名\n" +
  "    NopCodeDependency:\n" +
  "      dependencyKeyHash: 依赖键哈希\n" +
  "      id: 依赖ID\n" +
  "      importStatement: 导入语句\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      resolved: 是否已解析\n" +
  "      sourceFilePath: 源文件路径\n" +
  "      targetFilePath: 目标文件路径\n" +
  "    NopCodeFile:\n" +
  "      calls: 调用\n" +
  "      dataFlows: 数据流\n" +
  "      fileHash: 文件内容哈希\n" +
  "      filePath: 文件路径\n" +
  "      fileSize: 文件大小\n" +
  "      id: 文件ID\n" +
  "      imports: 导入列表\n" +
  "      importsComponent: null\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      language: 语言\n" +
  "      lastModified: 最后修改时间\n" +
  "      lineCount: 行数\n" +
  "      packageName: 包名\n" +
  "      sourceCode: 源代码\n" +
  "      symbols: 符号列表\n" +
  "      unresolvedRefs: 未解析引用\n" +
  "      usages: 引用\n" +
  "    NopCodeFlow:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      depth: 最大追踪深度\n" +
  "      depthScore: 深度复杂度评分\n" +
  "      entryPoint: null\n" +
  "      entryPoint.name: null\n" +
  "      entryPointId: 入口符号ID\n" +
  "      entryPointQualifiedName: 入口全限定名\n" +
  "      externalScore: 外部调用评分\n" +
  "      fileSpread: 文件扩散评分\n" +
  "      id: 流ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      memberships: 成员\n" +
  "      name: 流名称\n" +
  "      overallScore: 综合关键度评分\n" +
  "      securityScore: 安全敏感评分\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      symbolCount: 符号总数\n" +
  "      testGap: 测试覆盖缺口评分\n" +
  "      updateTime: 更新时间\n" +
  "      updatedBy: 更新人\n" +
  "    NopCodeFlowMembership:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      depth: 深度\n" +
  "      flow: null\n" +
  "      flow.name: null\n" +
  "      flowId: 流ID\n" +
  "      id: ID\n" +
  "      indexId: 索引ID\n" +
  "      isEntry: 是否入口\n" +
  "      symbol: null\n" +
  "      symbol.name: null\n" +
  "      symbolId: 符号ID\n" +
  "      updateTime: 更新时间\n" +
  "      updatedBy: 更新人\n" +
  "    NopCodeGraphMetric:\n" +
  "      communityId: 社区ID\n" +
  "      computedAt: 计算时间\n" +
  "      createTime: 创建时间\n" +
  "      entryPointType: 入口点类型\n" +
  "      extData: 扩展数据\n" +
  "      extDataComponent: null\n" +
  "      id: 行ID\n" +
  "      indexId: 索引ID\n" +
  "      metricType: 度量类型\n" +
  "      metricType_label: 度量类型\n" +
  "      rankNo: 排名\n" +
  "      score: 评分\n" +
  "      symbolId: 符号ID\n" +
  "      updateTime: 更新时间\n" +
  "    NopCodeIndex:\n" +
  "      annotationUsages: 注解使用\n" +
  "      calls: 调用\n" +
  "      createTime: 创建时间\n" +
  "      dataFlows: 数据流\n" +
  "      dependencies: 依赖列表\n" +
  "      fileCount: 文件数量\n" +
  "      files: 文件列表\n" +
  "      flows: 执行流\n" +
  "      graphExtractors: 提取器集合\n" +
  "      graphFingerprint: 图指纹\n" +
  "      id: 索引ID\n" +
  "      indexVersion: 索引版本\n" +
  "      inheritances: 继承\n" +
  "      language: 编程语言\n" +
  "      lastIndexed: 最后索引时间\n" +
  "      name: 索引名称\n" +
  "      resourceDependencies: 资源依赖列表\n" +
  "      rootPath: 根路径\n" +
  "      semanticEdges: 语义边\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      symbolCount: 符号数量\n" +
  "      symbols: 符号列表\n" +
  "      unresolvedRefs: 未解析引用\n" +
  "      updateTime: 更新时间\n" +
  "      usages: 引用\n" +
  "    NopCodeInheritance:\n" +
  "      id: ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      provenance: 来源\n" +
  "      relationType: 关系类型\n" +
  "      relationType_label: 关系类型\n" +
  "      subType: null\n" +
  "      subType.name: null\n" +
  "      subTypeId: 子类型ID\n" +
  "      superType: null\n" +
  "      superType.name: null\n" +
  "      superTypeId: 父类型ID\n" +
  "    NopCodeSemanticEdge:\n" +
  "      confidence: 置信度级别\n" +
  "      confidenceScore: 置信度分数\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      directed: 有向\n" +
  "      extData: 扩展数据\n" +
  "      extDataComponent: null\n" +
  "      extractorId: 提取器ID\n" +
  "      id: 边ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      provenance: 来源\n" +
  "      rationale: 原因\n" +
  "      relationType: 关系类型\n" +
  "      relationType_label: 关系类型\n" +
  "      sourceSymbol: null\n" +
  "      sourceSymbol.name: null\n" +
  "      sourceSymbolId: 源符号ID\n" +
  "      targetSymbol: null\n" +
  "      targetSymbol.name: null\n" +
  "      targetSymbolId: 目标符号ID\n" +
  "      updateTime: 更新时间\n" +
  "      updatedBy: 更新人\n" +
  "    NopCodeShardLedger:\n" +
  "      completedAt: 完成时间\n" +
  "      id: 主键\n" +
  "      indexId: 索引ID\n" +
  "      shardId: 分片ID\n" +
  "      status: 状态\n" +
  "    NopCodeSymbol:\n" +
  "      accessModifier: 访问修饰符\n" +
  "      accessModifier_label: 访问修饰符\n" +
  "      annotationUsages: 注解使用\n" +
  "      annotations: 注解使用\n" +
  "      callees: 被调用\n" +
  "      callers: 调用\n" +
  "      children: 子符号\n" +
  "      column: 起始列\n" +
  "      dataFlows: 数据流\n" +
  "      declaringSymbol: null\n" +
  "      declaringSymbol.name: null\n" +
  "      declaringSymbolId: 所属类型ID\n" +
  "      deprecated: 已废弃\n" +
  "      documentation: 文档注释\n" +
  "      enclosingUsages: 引用\n" +
  "      endColumn: 结束列\n" +
  "      endLine: 结束行\n" +
  "      entryFlows: 入口执行流\n" +
  "      extData: 扩展数据\n" +
  "      extDataComponent: null\n" +
  "      fieldType: 字段类型\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      fileId: 文件ID\n" +
  "      filePath: 文件路径(反规范化)\n" +
  "      flowMemberships: 流成员\n" +
  "      id: 符号ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      isAsync: 是否异步\n" +
  "      isExported: 是否导出\n" +
  "      kind: 符号类型\n" +
  "      kind_label: 符号类型\n" +
  "      language: 语言(反规范化)\n" +
  "      legacyId: 旧符号ID\n" +
  "      line: 起始行\n" +
  "      members: 成员\n" +
  "      modifiers: 修饰符\n" +
  "      name: 名称\n" +
  "      packageName: 包名\n" +
  "      parent: null\n" +
  "      parent.name: null\n" +
  "      parentId: 父符号ID\n" +
  "      qualifiedName: 全限定名\n" +
  "      query: 名称关键词\n" +
  "      rawFieldType: 原始字段类型\n" +
  "      rawReturnType: 原始返回类型\n" +
  "      returnType: 返回类型\n" +
  "      signature: 签名\n" +
  "      subTypes: 子类型\n" +
  "      superClassName: 父类名\n" +
  "      superTypes: 父类型\n" +
  "      symbolKey: 符号自然键\n" +
  "      symbolKeyVersion: 符号键版本\n" +
  "      typeParameters: 泛型参数\n" +
  "      usageCount: 使用次数\n" +
  "      usages: 引用\n" +
  "    NopCodeSymbolAlias:\n" +
  "      createdAt: 创建时间\n" +
  "      deleteReason: 删除原因\n" +
  "      deletedAt: 删除时间\n" +
  "      id: 主键\n" +
  "      indexId: 索引ID\n" +
  "      newKey: 新键\n" +
  "      newSymbolId: 新符号ID\n" +
  "      oldKey: 旧键\n" +
  "      oldSymbolId: 旧符号ID\n" +
  "      reason: 原因\n" +
  "      status: 状态\n" +
  "      validFrom: 生效时间\n" +
  "      validTo: 失效时间\n" +
  "    NopCodeUnresolvedRef:\n" +
  "      attemptCount: 重试次数\n" +
  "      candidates: 候选列表\n" +
  "      candidatesComponent: null\n" +
  "      column: 列号\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      fileId: 文件ID\n" +
  "      fromSymbolId: 来源符号ID\n" +
  "      id: ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      lastAttemptAt: 最后尝试时间\n" +
  "      line: 行号\n" +
  "      referenceKind: 引用类型\n" +
  "      referenceKind_label: 引用类型\n" +
  "      referenceName: 引用名称\n" +
  "      resolvedTargetId: 解析目标ID\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "    NopCodeUsage:\n" +
  "      channel: 使用通道\n" +
  "      column: 列号\n" +
  "      context: 上下文\n" +
  "      enclosingSymbol: null\n" +
  "      enclosingSymbol.name: null\n" +
  "      enclosingSymbolId: 所在符号ID\n" +
  "      file: null\n" +
  "      file.filePath: null\n" +
  "      fileId: 文件ID\n" +
  "      id: ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      kind: 引用类型\n" +
  "      kind_label: 引用类型\n" +
  "      line: 行号\n" +
  "      metadata: 元数据\n" +
  "      metadataComponent: null\n" +
  "      nature: 使用性质\n" +
  "      provenance: 来源\n" +
  "      symbol: null\n" +
  "      symbol.name: null\n" +
  "      symbolId: 被引用符号ID\n" +
  "    NopResourceDependency:\n" +
  "      createTime: 创建时间\n" +
  "      deltaLayer: Delta层\n" +
  "      edgeType: 边类型\n" +
  "      edgeType_label: 边类型\n" +
  "      extData: 扩展数据\n" +
  "      extDataComponent: null\n" +
  "      extractorId: 提取器标识\n" +
  "      fromPath: 源资源路径\n" +
  "      heuristic: 是否启发式\n" +
  "      id: 依赖ID\n" +
  "      index: null\n" +
  "      indexId: 索引ID\n" +
  "      layerPriority: 层序\n" +
  "      moduleId: 所属模块\n" +
  "      resolved: 是否已解析\n" +
  "      toPath: 目标资源路径\n" +
  "      updateTime: 更新时间\n" +
  "      version: 版本\n" +
  ""

///|
///文本常量 i18n_text_29
let i18n_text_29 : String = "\n" +
  "\"x:extends\": _nop-code.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_30
let i18n_text_30 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopCodeAnnotationUsage:mutation:\n" +
  "      displayName: Modify Annotation Usage\n" +
  "    FNPT:NopCodeAnnotationUsage:query:\n" +
  "      displayName: Query Annotation Usage\n" +
  "    FNPT:NopCodeCall:mutation:\n" +
  "      displayName: Modify Method Call\n" +
  "    FNPT:NopCodeCall:query:\n" +
  "      displayName: Query Method Call\n" +
  "    FNPT:NopCodeDataFlow:mutation:\n" +
  "      displayName: Modify Data Flow\n" +
  "    FNPT:NopCodeDataFlow:query:\n" +
  "      displayName: Query Data Flow\n" +
  "    FNPT:NopCodeDependency:mutation:\n" +
  "      displayName: Modify File Dependency\n" +
  "    FNPT:NopCodeDependency:query:\n" +
  "      displayName: Query File Dependency\n" +
  "    FNPT:NopCodeFile:mutation:\n" +
  "      displayName: Modify Code File\n" +
  "    FNPT:NopCodeFile:query:\n" +
  "      displayName: Query Code File\n" +
  "    FNPT:NopCodeFlow:mutation:\n" +
  "      displayName: Modify Execution Flow\n" +
  "    FNPT:NopCodeFlow:query:\n" +
  "      displayName: Query Execution Flow\n" +
  "    FNPT:NopCodeFlowMembership:mutation:\n" +
  "      displayName: Modify Execution Flow Membership\n" +
  "    FNPT:NopCodeFlowMembership:query:\n" +
  "      displayName: Query Execution Flow Membership\n" +
  "    FNPT:NopCodeGraphMetric:mutation:\n" +
  "      displayName: Modify Graph Metric\n" +
  "    FNPT:NopCodeGraphMetric:query:\n" +
  "      displayName: Query Graph Metric\n" +
  "    FNPT:NopCodeIndex:mutation:\n" +
  "      displayName: Modify Code Index\n" +
  "    FNPT:NopCodeIndex:query:\n" +
  "      displayName: Query Code Index\n" +
  "    FNPT:NopCodeInheritance:mutation:\n" +
  "      displayName: Modify Inheritance\n" +
  "    FNPT:NopCodeInheritance:query:\n" +
  "      displayName: Query Inheritance\n" +
  "    FNPT:NopCodeSemanticEdge:mutation:\n" +
  "      displayName: Modify Semantic Edge\n" +
  "    FNPT:NopCodeSemanticEdge:query:\n" +
  "      displayName: Query Semantic Edge\n" +
  "    FNPT:NopCodeShardLedger:mutation:\n" +
  "      displayName: Modify Shard Ledger\n" +
  "    FNPT:NopCodeShardLedger:query:\n" +
  "      displayName: Query Shard Ledger\n" +
  "    FNPT:NopCodeSymbol:mutation:\n" +
  "      displayName: Modify Symbols\n" +
  "    FNPT:NopCodeSymbol:query:\n" +
  "      displayName: Query Symbols\n" +
  "    FNPT:NopCodeSymbolAlias:mutation:\n" +
  "      displayName: Modify Symbol Alias\n" +
  "    FNPT:NopCodeSymbolAlias:query:\n" +
  "      displayName: Query Symbol Alias\n" +
  "    FNPT:NopCodeUnresolvedRef:mutation:\n" +
  "      displayName: Modify Unresolved Reference\n" +
  "    FNPT:NopCodeUnresolvedRef:query:\n" +
  "      displayName: Query Unresolved Reference\n" +
  "    FNPT:NopCodeUsage:mutation:\n" +
  "      displayName: Modify Symbol Usage\n" +
  "    FNPT:NopCodeUsage:query:\n" +
  "      displayName: Query Symbol Usage\n" +
  "    FNPT:NopResourceDependency:mutation:\n" +
  "      displayName: Modify Resource Dependency\n" +
  "    FNPT:NopResourceDependency:query:\n" +
  "      displayName: Query Resource Dependency\n" +
  "    FNPT:call-hierarchy:query:\n" +
  "      displayName: Query Call Hierarchy\n" +
  "    FNPT:code-browser:query:\n" +
  "      displayName: Browse Code\n" +
  "    FNPT:dashboard:query:\n" +
  "      displayName: Query Dashboard\n" +
  "    FNPT:type-hierarchy:query:\n" +
  "      displayName: Query Type Hierarchy\n" +
  "    NopCodeAnnotationUsage-main:\n" +
  "      displayName: Annotation Usage\n" +
  "    NopCodeCall-main:\n" +
  "      displayName: Method Call\n" +
  "    NopCodeDataFlow-main:\n" +
  "      displayName: Data Flow\n" +
  "    NopCodeDependency-main:\n" +
  "      displayName: File Dependency\n" +
  "    NopCodeFile-main:\n" +
  "      displayName: Code File\n" +
  "    NopCodeFlow-main:\n" +
  "      displayName: Execution Flow\n" +
  "    NopCodeFlowMembership-main:\n" +
  "      displayName: Execution Flow Membership\n" +
  "    NopCodeGraphMetric-main:\n" +
  "      displayName: Graph Metric\n" +
  "    NopCodeIndex-main:\n" +
  "      displayName: Index Management\n" +
  "    NopCodeInheritance-main:\n" +
  "      displayName: Inheritance\n" +
  "    NopCodeSemanticEdge-main:\n" +
  "      displayName: Semantic Edge\n" +
  "    NopCodeShardLedger-main:\n" +
  "      displayName: Shard Ledger\n" +
  "    NopCodeSymbol-main:\n" +
  "      displayName: Symbol Search\n" +
  "    NopCodeSymbolAlias-main:\n" +
  "      displayName: Symbol Alias\n" +
  "    NopCodeUnresolvedRef-main:\n" +
  "      displayName: Unresolved Reference\n" +
  "    NopCodeUsage-main:\n" +
  "      displayName: Symbol Usage\n" +
  "    NopResourceDependency-main:\n" +
  "      displayName: Resource Dependency\n" +
  "    call-hierarchy-main:\n" +
  "      displayName: Call Hierarchy\n" +
  "    code-browser-main:\n" +
  "      displayName: Code Browser\n" +
  "    dashboard-main:\n" +
  "      displayName: Overview Dashboard\n" +
  "    test-orm-nop-code:\n" +
  "      displayName: Code Index\n" +
  "    type-hierarchy-main:\n" +
  "      displayName: Type Hierarchy\n" +
  ""

///|
///文本常量 i18n_text_31
let i18n_text_31 : String = "\n" +
  "\"x:extends\": _nop-code-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_32
let i18n_text_32 : String = "entity:\n" +
  "  label:\n" +
  "    NopCredential: Credential\n" +
  "    NopCredentialAuth: Credential Use Authorization\n" +
  "    NopCredentialOauthState: OAuth State\n" +
  "    NopCredentialUsage: Credential Usage\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopCredential:\n" +
  "      credentialId: Credential ID\n" +
  "      name: Name\n" +
  "      typeName: Type Name\n" +
  "      data: Encrypted Data\n" +
  "      status: Status\n" +
  "      delFlag: Deleted\n" +
  "      usageScope: Usage Scope (deprecated)\n" +
  "      lastUsedAt: Last Used At\n" +
  "      expireAt: Expire At\n" +
  "      testResult: Test Result\n" +
  "      version: Version\n" +
  "      createTime: Create Time\n" +
  "      createdBy: Created By\n" +
  "      updateTime: Update Time\n" +
  "      updatedBy: Updated By\n" +
  "      remark: Remark\n" +
  "      scope: Scope\n" +
  "      scope_label: null\n" +
  "      ownerId: Owner ID\n" +
  "      usages: Usages\n" +
  "      auths: Use Authorizations\n" +
  "    NopCredentialAuth:\n" +
  "      authId: Auth ID\n" +
  "      credentialId: Credential ID\n" +
  "      roleId: Role ID\n" +
  "      createTime: Create Time\n" +
  "      createdBy: Created By\n" +
  "      credential: Credential\n" +
  "    NopCredentialOauthState:\n" +
  "      state: State Token\n" +
  "      credentialId: Credential ID\n" +
  "      userId: Initiator User ID\n" +
  "      expireAt: Expire At\n" +
  "      consumed: Consumed\n" +
  "      createTime: Create Time\n" +
  "      createdBy: Created By\n" +
  "    NopCredentialUsage:\n" +
  "      usageId: Usage ID\n" +
  "      credentialId: Credential ID\n" +
  "      consumerRef: Consumer Ref\n" +
  "      createTime: Create Time\n" +
  "      credential: Credential\n" +
  ""

///|
///文本常量 i18n_text_33
let i18n_text_33 : String = "\n" +
  "\"x:extends\": _nop-credential.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_34
let i18n_text_34 : String = "entity:\n" +
  "  label:\n" +
  "    NopCredential: 加密凭证\n" +
  "    NopCredentialAuth: 凭证取用授权\n" +
  "    NopCredentialOauthState: OAuth授权State绑定\n" +
  "    NopCredentialUsage: 凭证使用记录\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopCredential:\n" +
  "      auths: 凭证取用授权\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      credentialId: 凭证ID\n" +
  "      data: 加密数据\n" +
  "      delFlag: 删除标识\n" +
  "      expireAt: 过期时间\n" +
  "      lastUsedAt: 最后使用时间\n" +
  "      name: 凭证名\n" +
  "      ownerId: 归属用户\n" +
  "      remark: 备注\n" +
  "      scope: 凭证归属\n" +
  "      scope_label: 凭证归属\n" +
  "      status: 状态\n" +
  "      testResult: 连通性测试结果\n" +
  "      typeName: 凭证类型\n" +
  "      updateTime: 更新时间\n" +
  "      updatedBy: 更新人\n" +
  "      usageScope: 使用范围\n" +
  "      usages: 凭证使用记录\n" +
  "      version: 版本\n" +
  "    NopCredentialAuth:\n" +
  "      authId: 授权ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      credential: 凭证\n" +
  "      credentialId: 凭证ID\n" +
  "      roleId: 角色ID\n" +
  "    NopCredentialOauthState:\n" +
  "      consumed: 已消费\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      credentialId: 凭证ID\n" +
  "      expireAt: 过期时间\n" +
  "      state: State令牌\n" +
  "      userId: 发起人\n" +
  "    NopCredentialUsage:\n" +
  "      consumerRef: 消费者引用\n" +
  "      createTime: 创建时间\n" +
  "      credential: 凭证\n" +
  "      credentialId: 凭证ID\n" +
  "      usageId: 使用记录ID\n" +
  ""

///|
///文本常量 i18n_text_35
let i18n_text_35 : String = "\n" +
  "\"x:extends\": _nop-credential.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_36
let i18n_text_36 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopCredential:delete:\n" +
  "      displayName: Delete Credential\n" +
  "    FNPT:NopCredential:mutation:\n" +
  "      displayName: Modify Credential\n" +
  "    FNPT:NopCredential:query:\n" +
  "      displayName: Query Credential\n" +
  "    FNPT:NopCredential:reencryptAll:\n" +
  "      displayName: Batch Re-encrypt\n" +
  "    FNPT:NopCredential:saveCredential:\n" +
  "      displayName: Save Credential (Plaintext Entry)\n" +
  "    FNPT:NopCredentialAuth:mutation:\n" +
  "      displayName: Modify Credential Use Authorization\n" +
  "    FNPT:NopCredentialAuth:query:\n" +
  "      displayName: Query Credential Use Authorization\n" +
  "    FNPT:NopCredentialOauthState:mutation:\n" +
  "      displayName: Modify OAuth State\n" +
  "    FNPT:NopCredentialOauthState:query:\n" +
  "      displayName: Query OAuth State\n" +
  "    FNPT:NopCredentialUsage:mutation:\n" +
  "      displayName: Modify Credential Usage\n" +
  "    FNPT:NopCredentialUsage:query:\n" +
  "      displayName: Query Credential Usage\n" +
  "    NopCredential-main:\n" +
  "      displayName: Credential\n" +
  "    NopCredentialAuth-main:\n" +
  "      displayName: Credential Use Authorization\n" +
  "    NopCredentialOauthState-main:\n" +
  "      displayName: OAuth State\n" +
  "    NopCredentialUsage-main:\n" +
  "      displayName: Credential Usage\n" +
  "    test-orm-nop-credential:\n" +
  "      displayName: Test nop-credential\n" +
  ""

///|
///文本常量 i18n_text_37
let i18n_text_37 : String = "\n" +
  "\"x:extends\": _nop-credential-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_38
let i18n_text_38 : String = "entity:\n" +
  "  label:\n" +
  "    NopDatavAlertRule: Alert Rule\n" +
  "    NopDatavAlertState: Alert State\n" +
  "    NopDatavChatMessage: ChatBI Session Message\n" +
  "    NopDatavChatSession: ChatBI Session\n" +
  "    NopDatavDashboard: Dashboard\n" +
  "    NopDatavDashboardShare: Dashboard Share\n" +
  "    NopDatavDashboardSnapshot: Dashboard Snapshot\n" +
  "    NopDatavDashboardTab: Dashboard Tab\n" +
  "    NopDatavDatasetRef: Dataset Ref\n" +
  "    NopDatavExportTask: Export Task\n" +
  "    NopDatavFilterState: Filter State\n" +
  "    NopDatavPanel: Panel\n" +
  "    NopDatavReportDelivery: Report Delivery\n" +
  "    NopDatavReportTask: Report Task\n" +
  "    NopDatavScreen: Screen\n" +
  "    NopDatavScreenSnapshot: Screen Snapshot\n" +
  "    NopDatavScreenWidget: Screen Widget\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopDatavAlertRule:\n" +
  "      alertRuleId: Alert Rule Id\n" +
  "      ruleName: Rule Name\n" +
  "      displayName: Display Name\n" +
  "      panelId: Panel Id\n" +
  "      valueField: Value Field\n" +
  "      aggregation: Aggregation\n" +
  "      aggregation_label: null\n" +
  "      operator: Operator\n" +
  "      operator_label: null\n" +
  "      thresholdValue: Threshold Value\n" +
  "      thresholdValue2: Threshold Value2\n" +
  "      rearmSeconds: Rearm Seconds\n" +
  "      notifyChannels: Notify Channels\n" +
  "      recipients: Recipients\n" +
  "      cronExpr: Cron Expr\n" +
  "      params: Params\n" +
  "      templateKey: Template Key\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      panel: Panel\n" +
  "      panel.displayName: Panel\n" +
  "      notifyChannelsComponent: null\n" +
  "      recipientsComponent: null\n" +
  "      paramsComponent: null\n" +
  "    NopDatavAlertState:\n" +
  "      alertStateId: Alert State Id\n" +
  "      alertRuleId: Alert Rule Id\n" +
  "      state: State\n" +
  "      state_label: null\n" +
  "      lastEvalTime: Last Eval Time\n" +
  "      lastTriggeredTime: Last Triggered Time\n" +
  "      lastResolvedTime: Last Resolved Time\n" +
  "      lastNotifiedTime: Last Notified Time\n" +
  "      consecutiveEvalCount: Consecutive Eval Count\n" +
  "      errorMsg: Error Msg\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      alertRule: Alert Rule\n" +
  "      alertRule.displayName: Alert Rule\n" +
  "    NopDatavChatMessage:\n" +
  "      messageId: Message Id\n" +
  "      sessionId: Session Id\n" +
  "      seq: Seq\n" +
  "      role: Role\n" +
  "      role_label: null\n" +
  "      content: Content\n" +
  "      resultJson: Result Json\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      session: Session\n" +
  "      resultJsonComponent: null\n" +
  "    NopDatavChatSession:\n" +
  "      sessionId: Session Id\n" +
  "      userName: User Name\n" +
  "      sessionTitle: Session Title\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      messages: Messages\n" +
  "    NopDatavDashboard:\n" +
  "      dashboardId: Dashboard Id\n" +
  "      dashboardName: Dashboard Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      dashboardType: Dashboard Type\n" +
  "      dashboardType_label: null\n" +
  "      publishStatus: Publish Status\n" +
  "      publishStatus_label: null\n" +
  "      publishedVersion: Published Version\n" +
  "      publishedBy: Published By\n" +
  "      publishedTime: Published Time\n" +
  "      layoutConfig: Layout Config\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      paramConfig: Param Config\n" +
  "      layoutConfigComponent: null\n" +
  "      paramConfigComponent: null\n" +
  "    NopDatavDashboardShare:\n" +
  "      shareId: Share Id\n" +
  "      shareToken: Share Token\n" +
  "      dashboardId: Dashboard Id\n" +
  "      passwordHash: Password Hash\n" +
  "      expireTime: Expire Time\n" +
  "      enabled: Enabled\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      visitCount: Visit Count\n" +
  "      lastVisitTime: Last Visit Time\n" +
  "      dashboard: Dashboard\n" +
  "      dashboard.displayName: Dashboard\n" +
  "    NopDatavDashboardSnapshot:\n" +
  "      snapshotId: Snapshot Id\n" +
  "      dashboardId: Dashboard Id\n" +
  "      snapshotVersion: Snapshot Version\n" +
  "      snapshotContent: Snapshot Content\n" +
  "      publishedBy: Published By\n" +
  "      publishedTime: Published Time\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dashboard: Dashboard\n" +
  "      dashboard.displayName: Dashboard\n" +
  "      snapshotContentComponent: null\n" +
  "    NopDatavDashboardTab:\n" +
  "      tabId: Tab Id\n" +
  "      dashboardId: Dashboard Id\n" +
  "      tabName: Tab Name\n" +
  "      displayName: Display Name\n" +
  "      sortOrder: Sort Order\n" +
  "      tabConfig: Tab Config\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dashboard: Dashboard\n" +
  "      dashboard.displayName: Dashboard\n" +
  "      tabConfigComponent: null\n" +
  "    NopDatavDatasetRef:\n" +
  "      datasetRefId: Dataset Ref Id\n" +
  "      dashboardId: Dashboard Id\n" +
  "      refDatasetId: Ref Dataset Id\n" +
  "      refDatasetName: Ref Dataset Name\n" +
  "      paramMapping: Param Mapping\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dashboard: Dashboard\n" +
  "      dashboard.displayName: Dashboard\n" +
  "      paramMappingComponent: null\n" +
  "    NopDatavExportTask:\n" +
  "      taskId: Task Id\n" +
  "      sourceType: Source Type\n" +
  "      sourceType_label: null\n" +
  "      sourceId: Source Id\n" +
  "      format: Format\n" +
  "      format_label: null\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      params: Params\n" +
  "      fileRecordId: File Record Id\n" +
  "      rowCount: Row Count\n" +
  "      errorMsg: Error Msg\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      paramsComponent: null\n" +
  "    NopDatavFilterState:\n" +
  "      stateId: State Id\n" +
  "      userName: User Name\n" +
  "      dashboardId: Dashboard Id\n" +
  "      stateContent: State Content\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dashboard: Dashboard\n" +
  "      dashboard.displayName: Dashboard\n" +
  "      stateContentComponent: null\n" +
  "    NopDatavPanel:\n" +
  "      panelId: Panel Id\n" +
  "      dashboardId: Dashboard Id\n" +
  "      panelName: Panel Name\n" +
  "      displayName: Display Name\n" +
  "      panelType: Panel Type\n" +
  "      panelType_label: null\n" +
  "      datasetRefId: Dataset Ref Id\n" +
  "      tabId: Tab Id\n" +
  "      sortOrder: Sort Order\n" +
  "      panelConfig: Panel Config\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dashboard: Dashboard\n" +
  "      dashboard.displayName: Dashboard\n" +
  "      panelConfigComponent: null\n" +
  "    NopDatavReportDelivery:\n" +
  "      deliveryId: Delivery Id\n" +
  "      reportTaskId: Report Task Id\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      generatedFileRecordId: Generated File Record Id\n" +
  "      deliveredChannels: Delivered Channels\n" +
  "      rowCount: Row Count\n" +
  "      errorMsg: Error Msg\n" +
  "      triggeredBy: Triggered By\n" +
  "      triggeredBy_label: null\n" +
  "      startTime: Start Time\n" +
  "      endTime: End Time\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      reportTask: Report Task\n" +
  "      reportTask.displayName: Report Task\n" +
  "    NopDatavReportTask:\n" +
  "      reportTaskId: Report Task Id\n" +
  "      taskName: Task Name\n" +
  "      displayName: Display Name\n" +
  "      dashboardId: Dashboard Id\n" +
  "      cronExpr: Cron Expr\n" +
  "      format: Format\n" +
  "      format_label: null\n" +
  "      recipients: Recipients\n" +
  "      notifyChannels: Notify Channels\n" +
  "      params: Params\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      graceMinutes: Grace Minutes\n" +
  "      templateKey: Template Key\n" +
  "      lastRunTime: Last Run Time\n" +
  "      lastRunStatus: Last Run Status\n" +
  "      lastRunError: Last Run Error\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dashboard: Dashboard\n" +
  "      dashboard.displayName: Dashboard\n" +
  "      recipientsComponent: null\n" +
  "      notifyChannelsComponent: null\n" +
  "      paramsComponent: null\n" +
  "    NopDatavScreen:\n" +
  "      screenId: Screen Id\n" +
  "      screenName: Screen Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      screenWidth: Screen Width\n" +
  "      screenHeight: Screen Height\n" +
  "      adaptorMode: Adaptor Mode\n" +
  "      adaptorMode_label: null\n" +
  "      backgroundConfig: Background Config\n" +
  "      publishStatus: Publish Status\n" +
  "      publishStatus_label: null\n" +
  "      publishedVersion: Published Version\n" +
  "      publishedBy: Published By\n" +
  "      publishedTime: Published Time\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      thumbnail: Thumbnail\n" +
  "      backgroundConfigComponent: null\n" +
  "    NopDatavScreenSnapshot:\n" +
  "      snapshotId: Snapshot Id\n" +
  "      screenId: Screen Id\n" +
  "      snapshotVersion: Snapshot Version\n" +
  "      snapshotContent: Snapshot Content\n" +
  "      publishedBy: Published By\n" +
  "      publishedTime: Published Time\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      screen: Screen\n" +
  "      screen.displayName: Screen\n" +
  "      snapshotContentComponent: null\n" +
  "    NopDatavScreenWidget:\n" +
  "      widgetId: Widget Id\n" +
  "      screenId: Screen Id\n" +
  "      widgetName: Widget Name\n" +
  "      displayName: Display Name\n" +
  "      componentType: Component Type\n" +
  "      datasetRefId: Dataset Ref Id\n" +
  "      x: X\n" +
  "      y: Y\n" +
  "      w: Width\n" +
  "      h: Height\n" +
  "      z: Z-Index\n" +
  "      widgetConfig: Widget Config\n" +
  "      delFlag: Del Flag\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      screen: Screen\n" +
  "      screen.displayName: Screen\n" +
  "      widgetConfigComponent: null\n" +
  "dict:\n" +
  "  label:\n" +
  "    datav/dashboard-type: Dashboard Type\n" +
  "    datav/publish-status: Publish Status\n" +
  "    datav/panel-type: Panel Type\n" +
  "    datav/export-source: Export Source\n" +
  "    datav/export-format: Export Format\n" +
  "    datav/export-status: Export Status\n" +
  "    datav/screen-adaptor: Screen Adaptor\n" +
  "    datav/report-task-status: Report Task Status\n" +
  "    datav/delivery-status: Delivery Status\n" +
  "    datav/report-trigger-source: Report Trigger Source\n" +
  "    datav/notify-channel: Notify Channel\n" +
  "    datav/alert-operator: Alert Operator\n" +
  "    datav/alert-aggregation: Alert Aggregation\n" +
  "    datav/alert-state: Alert State\n" +
  "    datav/chat-msg-role: Chat Message Role\n" +
  "dict.option.label:\n" +
  "  datav/dashboard-type:\n" +
  "    '0': Dashboard\n" +
  "    '10': Report\n" +
  "  datav/publish-status:\n" +
  "    '0': Draft\n" +
  "    '10': Published\n" +
  "  datav/panel-type:\n" +
  "    '0': Chart\n" +
  "    '10': Table\n" +
  "    '20': Metric\n" +
  "    '30': Text\n" +
  "    '40': Container\n" +
  "    '50': Pivot Table\n" +
  "    '60': Map\n" +
  "    '70': IFrame\n" +
  "  datav/export-source:\n" +
  "    panel: Panel\n" +
  "    dashboard: Dashboard\n" +
  "  datav/export-format:\n" +
  "    csv: CSV\n" +
  "    xlsx: Excel\n" +
  "  datav/export-status:\n" +
  "    '0': Pending\n" +
  "    '10': Running\n" +
  "    '20': Succeeded\n" +
  "    '30': Failed\n" +
  "    '40': Cancelled\n" +
  "  datav/screen-adaptor:\n" +
  "    '0': Height First\n" +
  "    '10': Full\n" +
  "    '20': Keep\n" +
  "  datav/report-task-status:\n" +
  "    '0': Disabled\n" +
  "    '10': Enabled\n" +
  "  datav/delivery-status:\n" +
  "    '0': Pending\n" +
  "    '10': Running\n" +
  "    '20': Succeeded\n" +
  "    '30': Failed\n" +
  "    '40': Skipped\n" +
  "  datav/report-trigger-source:\n" +
  "    schedule: Schedule\n" +
  "    manual: Manual\n" +
  "  datav/notify-channel:\n" +
  "    email: Email\n" +
  "    im: IM\n" +
  "  datav/alert-operator:\n" +
  "    gt: Greater Than\n" +
  "    gte: Greater Than or Equal\n" +
  "    lt: Less Than\n" +
  "    lte: Less Than or Equal\n" +
  "    eq: Equal\n" +
  "    neq: Not Equal\n" +
  "    between: Between\n" +
  "  datav/alert-aggregation:\n" +
  "    none: None\n" +
  "    first: First\n" +
  "    sum: Sum\n" +
  "    avg: Average\n" +
  "    min: Min\n" +
  "    max: Max\n" +
  "    count: Count\n" +
  "  datav/alert-state:\n" +
  "    OK: OK\n" +
  "    TRIGGERED: Triggered\n" +
  "  datav/chat-msg-role:\n" +
  "    user: User\n" +
  "    assistant: Assistant\n" +
  ""

///|
///文本常量 i18n_text_39
let i18n_text_39 : String = "# nop-datav error code English translations (P1-07, plan 2026-08-15-2146-3 Phase 4).\n" +
  "# Mechanism: I18nMessageManager resolves exception descriptions by error code string from\n" +
  "# /i18n/{locale}/*.i18n.yaml; missing key falls back to the Chinese define() default in\n" +
  "# NopDatavErrors.java. Keys and {param} placeholders mirror the Java definitions exactly.\n" +
  "nop.err.datav.dashboard-not-found: \"Dashboard not found: {dashboardId}\"\n" +
  "nop.err.datav.snapshot-not-found: \"Published snapshot not found for dashboard: {dashboardId}\"\n" +
  "nop.err.datav.snapshot-version-not-found: \"Snapshot version {snapshotVersion} not found for dashboard: {dashboardId}\"\n" +
  "nop.err.datav.panel-not-found: \"Panel not found: {panelId}\"\n" +
  "nop.err.datav.dataset-ref-not-found: \"Dataset reference not found: {datasetRefId}\"\n" +
  "nop.err.datav.dataset-not-found: \"Referenced nop-report dataset not found: {refDatasetId}\"\n" +
  "nop.err.datav.unsupported-dataset-type: \"Unsupported dataset type: {dsType}. Only 'sql' is supported.\"\n" +
  "nop.err.datav.query-failed: \"Dataset query execution failed for panel: {panelId}\"\n" +
  "nop.err.datav.panel-not-in-dashboard: \"Panel not found in dashboard: {panelId} (dashboardId: {dashboardId})\"\n" +
  "nop.err.datav.dashboard-panel-limit-exceeded: \"Dashboard panel count {panelCount} exceeds maximum {maxPanels}\"\n" +
  "nop.err.datav.unknown-component-type: \"Unknown panel component type: {componentType}\"\n" +
  "nop.err.datav.invalid-panel-config: \"Invalid panelConfig JSON for panel: {panelId}\"\n" +
  "nop.err.datav.invalid-layout: \"Invalid dashboard layout: {reason}\"\n" +
  "nop.err.datav.layout-duplicate-panel-id: \"Duplicate panel id in layout payload: {panelId}\"\n" +
  "nop.err.datav.layout-foreign-panel-id: \"Panel id belongs to another dashboard: {panelId} (dashboardId: {dashboardId})\"\n" +
  "nop.err.datav.layout-config-overflow: \"Serialized layoutConfig length {length} exceeds column maximum {maxLength}\"\n" +
  "nop.err.datav.panel-config-overflow: \"Serialized panelConfig for panel {panelId} length {length} exceeds column maximum {maxLength}\"\n" +
  "nop.err.datav.invalid-param-config: \"Invalid param config: {reason}\"\n" +
  "nop.err.datav.unknown-param-name: \"Unknown dashboard parameter: {paramName}\"\n" +
  "nop.err.datav.param-type-mismatch: \"Parameter {paramName} value '{value}' does not match expected type {expectedType}\"\n" +
  "nop.err.datav.filter-def-unknown-widget: \"Unknown filter widget '{widget}' for parameter '{paramName}' (supported: dropdown, date-picker)\"\n" +
  "nop.err.datav.filter-def-widget-type-mismatch: \"Filter widget '{widget}' is not applicable to parameter types {expectedType} (parameter: {paramName})\"\n" +
  "nop.err.datav.invalid-linkage-config: \"Invalid linkage config JSON for panel: {panelId}, reason: {reason}\"\n" +
  "nop.err.datav.invalid-jump-config: \"Invalid jump config JSON for panel: {panelId}, reason: {reason}\"\n" +
  "nop.err.datav.linkage-target-panel-not-found: \"Linkage target panel not found: {targetPanelId} (source panel: {panelId})\"\n" +
  "nop.err.datav.invalid-jump-target: \"Invalid jump target: targetType={targetType}, targetId={targetId} (panel: {panelId})\"\n" +
  "nop.err.datav.linkage-field-not-matched: \"Linkage click context is missing required non-empty 'field' (panel: {panelId}, sourceField={sourceField})\"\n" +
  "nop.err.datav.invalid-filter-state: \"Invalid filter state content for dashboard: {dashboardId}, reason: {reason}\"\n" +
  "nop.err.datav.not-dashboard-owner: \"User {userName} is not the owner of dashboard: {dashboardId}\"\n" +
  "nop.err.datav.share-token-generate-failed: \"Failed to generate a unique share token after retries\"\n" +
  "nop.err.datav.share-not-found: \"Share link not found for shareId: {shareId}\"\n" +
  "nop.err.datav.share-token-not-found: \"Share link not found for token: {shareToken}\"\n" +
  "nop.err.datav.share-disabled: \"Share link is disabled: {shareToken}\"\n" +
  "nop.err.datav.share-expired: \"Share link has expired: {shareToken}\"\n" +
  "nop.err.datav.share-password-required: \"Password is required for share link: {shareToken}\"\n" +
  "nop.err.datav.share-password-mismatch: \"Password does not match for share link: {shareToken}\"\n" +
  "nop.err.datav.share-dashboard-not-found: \"Dashboard of share link has been deleted: {shareToken} (dashboardId: {dashboardId})\"\n" +
  "nop.err.datav.share-rate-limited: \"Too many requests for share link: {shareToken}, retry after {retryAfterSeconds} seconds\"\n" +
  "nop.err.datav.share-password-locked: \"Share link is temporarily locked due to repeated password failures: {shareToken}, retry after {retryAfterSeconds} seconds\"\n" +
  "nop.err.datav.export-task-not-found: \"Export task not found: {taskId}\"\n" +
  "nop.err.datav.export-missing-source: \"Export source is missing: sourceType={sourceType}, sourceId={sourceId}\"\n" +
  "nop.err.datav.export-type-not-supported: \"Export format not supported: {format}. Supported: csv, xlsx.\"\n" +
  "nop.err.datav.export-row-limit-exceeded: \"Export row count {rowCount} exceeds maximum {maxRows}\"\n" +
  "nop.err.datav.export-concurrency-limit: \"Concurrent export task count {currentConcurrent} exceeds maximum {maxConcurrent}\"\n" +
  "nop.err.datav.export-not-owner: \"User {userName} is not the owner of export task: {taskId}\"\n" +
  "nop.err.datav.export-not-finished: \"Export task is not finished (current status prevents download): {taskId}\"\n" +
  "nop.err.datav.export-failed: \"Export task failed: {taskId}, reason: {reason}\"\n" +
  "nop.err.datav.export-no-exportable-panels: \"Dashboard has no exportable (needsDataset) panels: {dashboardId}\"\n" +
  "nop.err.datav.screen-not-found: \"Screen not found: {screenId}\"\n" +
  "nop.err.datav.screen-snapshot-not-found: \"Published snapshot not found for screen: {screenId}\"\n" +
  "nop.err.datav.screen-snapshot-version-not-found: \"Snapshot version {snapshotVersion} not found for screen: {screenId}\"\n" +
  "nop.err.datav.invalid-screen-layout: \"Invalid screen layout JSON for screen: {screenId}, reason: {reason}\"\n" +
  "nop.err.datav.screen-widget-unknown-component: \"Screen widget references unknown component type: {componentType} (widget: {widgetId})\"\n" +
  "nop.err.datav.screen-widget-out-of-bounds: \"Screen widget out of canvas bounds: widget={widgetId}, canvas={canvasWidth}x{canvasHeight}\"\n" +
  "nop.err.datav.invalid-theme-config: \"Invalid screen theme config for screen: {screenId}, field: {themeField}, reason: {reason}\"\n" +
  "nop.err.datav.report-task-not-found: \"Report task not found: {reportTaskId}\"\n" +
  "nop.err.datav.report-cron-invalid: \"Invalid cron expression: {cronExpr}\"\n" +
  "nop.err.datav.report-no-publishable-dashboard: \"Dashboard has no published snapshot, cannot render report: {dashboardId}\"\n" +
  "nop.err.datav.report-delivery-failed: \"Report delivery failed for task: {reportTaskId}, reason: {reason}\"\n" +
  "nop.err.datav.report-no-notifiable-channel: \"No notifiable channel configured for report task: {reportTaskId} (notifyChannels is empty)\"\n" +
  "nop.err.datav.report-sender-not-configured: \"Email sender not configured (nop.datav.report.default-sender is empty), cannot send email for report task: {reportTaskId}\"\n" +
  "nop.err.datav.report-template-not-found: \"Notice template not found for templateKey: {templateKey} (expected NopSysNoticeTemplate.name match)\"\n" +
  "nop.err.datav.report-not-dashboard-owner: \"User {userName} is not the owner of dashboard {dashboardId}, cannot manage report task\"\n" +
  "nop.err.datav.report-channel-service-not-configured: \"Channel message service (IChannelMessageService) is not configured, cannot send IM notification for report task: {reportTaskId}\"\n" +
  "nop.err.datav.report-all-notify-failed: \"All notification channels failed for report task: {reportTaskId} (notifyChannels={notifyChannels}, noBindingCount={noBindingCount})\"\n" +
  "nop.err.datav.alert-rule-not-found: \"Alert rule not found: {alertRuleId}\"\n" +
  "nop.err.datav.alert-value-field-not-found: \"Value field not found in panel result columns: {valueField} (alertRule: {alertRuleId})\"\n" +
  "nop.err.datav.alert-value-not-numeric: \"Aggregated value is not numeric: {currentValue} (valueField: {valueField}, alertRule: {alertRuleId})\"\n" +
  "nop.err.datav.alert-invalid-threshold: \"Invalid threshold config: operator=between requires thresholdValue2 not null (alertRule: {alertRuleId}, thresholdValue: {thresholdValue})\"\n" +
  "nop.err.datav.alert-value-required: \"Alert evaluation requires non-null currentValue and thresholdValue (alertRule: {alertRuleId})\"\n" +
  "nop.err.datav.alert-unsupported-operator: \"Unsupported alert operator: {operator} (alertRule: {alertRuleId})\"\n" +
  "nop.err.datav.alert-unsupported-aggregation: \"Unsupported alert aggregation: {aggregation} (alertRule: {alertRuleId})\"\n" +
  "nop.err.datav.alert-template-not-found: \"Notice template not found for templateKey: {templateKey} (expected NopSysNoticeTemplate.name match)\"\n" +
  "nop.err.datav.alert-sender-not-configured: \"Email sender not configured (nop.datav.report.default-sender is empty), cannot send email for alert rule: {alertRuleId}\"\n" +
  "nop.err.datav.alert-no-notifiable-channel: \"No notifiable channel configured for alert rule: {alertRuleId} (notifyChannels is empty)\"\n" +
  "nop.err.datav.alert-panel-not-found: \"Alert rule references a panel that no longer exists: {panelId} (alertRule: {alertRuleId})\"\n" +
  "nop.err.datav.alert-not-owner: \"User {userName} is not the owner of alert rule: {alertRuleId}\"\n" +
  "nop.err.datav.alert-channel-service-not-configured: \"Channel message service (IChannelMessageService) is not configured, cannot send IM notification for alert rule: {alertRuleId}\"\n" +
  "nop.err.datav.alert-all-notify-failed: \"All notification channels failed for alert rule: {alertRuleId} (notifyChannels={notifyChannels}, noBindingCount={noBindingCount})\"\n" +
  "nop.err.datav.chatbi-ai-not-available: \"ChatBI AI service is not available (nop-ai IChatService/IToolManager not registered). Question: {question}\"\n" +
  "nop.err.datav.chatbi-max-iterations-exceeded: \"ChatBI tool-calling exceeded max iterations ({maxIterations}) without a final answer. Question: {question}\"\n" +
  "nop.err.datav.chatbi-tool-execution-failed: \"ChatBI tool execution failed for tool: {toolName}, reason: {reason}\"\n" +
  "nop.err.datav.chatbi-no-result: \"ChatBI produced no result for question: {question}\"\n" +
  "nop.err.datav.chatbi-dataset-not-found: \"ChatBI dataset not found: {datasetSid}\"\n" +
  "nop.err.datav.chatbi-dataset-not-sql: \"ChatBI dataset is not a SQL dataset (dsType must be 'sql'): {datasetSid}\"\n" +
  "nop.err.datav.chatbi-dataset-no-access: \"ChatBI dataset is not visible to the current user: {datasetSid} (userName: {userName})\"\n" +
  "nop.err.datav.chatbi-dataset-query-failed: \"ChatBI dataset query execution failed for dataset: {datasetSid}, reason: {reason}\"\n" +
  "nop.err.datav.snapshot-std-mutation-not-allowed: \"Standard CRUD mutation is not allowed for snapshot entities (action: {action}); snapshots are append-only and publish/rollback actions are the only write points\"\n" +
  "nop.err.datav.alert-state-std-mutation-not-allowed: \"Standard CRUD mutation is not allowed for alert state (action: {action}); the alert evaluator is the only writer\"\n" +
  "nop.err.datav.chatbi-generate-invalid-spec: \"ChatBI generate-dashboard received an invalid spec: {reason}\"\n" +
  "nop.err.datav.chatbi-generate-dataset-not-found: \"ChatBI generate-dashboard referenced a dataset that does not exist or is not active: {datasetSid}\"\n" +
  "nop.err.datav.chatbi-generate-unsupported-component: \"ChatBI generate-dashboard received a decorative/media component type that is not allowed for dashboards (only the 8 dashboard component types are allowed): {componentType}\"\n" +
  "nop.err.datav.chatbi-generate-unknown-component: \"ChatBI generate-dashboard received an unknown component type: {componentType}\"\n" +
  "nop.err.datav.chatbi-generate-duplicate-dashboard-name: \"Dashboard name already exists: {dashboardName}\"\n" +
  "nop.err.datav.chatbi-generate-invalid-widget-position: \"ChatBI generate-screen received an invalid widget position (x/y must be non-negative, w/h must be positive): {reason}\"\n" +
  "nop.err.datav.chatbi-generate-widget-out-of-bounds: \"ChatBI generate-screen received a widget that exceeds the canvas bounds (x+w must be <= screenWidth, y+h must be <= screenHeight): {reason}\"\n" +
  "nop.err.datav.chatbi-generate-duplicate-screen-name: \"ChatBI generate-screen received a duplicate screenName (a screen with this name already exists): {screenName}\"\n" +
  "nop.err.datav.chatbi-generate-invalid-background-config: \"ChatBI generate-screen received an invalid backgroundConfig that cannot be parsed as screen theme: {reason}\"\n" +
  "nop.err.datav.chatbi-session-not-found: \"ChatBI session not found or deleted: {sessionId}\"\n" +
  "nop.err.datav.chatbi-not-session-owner: \"User {userName} is not the owner of ChatBI session: {sessionId}\"\n" +
  "nop.err.datav.duplicate-panel-component-type: \"Duplicate panel component type: {componentType}\"\n" +
  "nop.err.datav.report-task-id-missing: \"reportTaskId is missing in the report task job params\"\n" +
  "nop.err.datav.panel-query-interrupted: \"Panel query was interrupted while awaiting a parallelism permit\"\n" +
  "nop.err.datav.query-row-limit-exceeded: \"Panel query returned {rowCount} rows exceeding the limit {maxRows}\"\n" +
  ""

///|
///文本常量 i18n_text_40
let i18n_text_40 : String = "\n" +
  "\"x:extends\": _nop-datav.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_41
let i18n_text_41 : String = "entity:\n" +
  "  label:\n" +
  "    NopDatavAlertRule: 告警规则\n" +
  "    NopDatavAlertState: 告警状态\n" +
  "    NopDatavChatMessage: ChatBI会话消息\n" +
  "    NopDatavChatSession: ChatBI会话\n" +
  "    NopDatavDashboard: 看板\n" +
  "    NopDatavDashboardShare: 看板分享\n" +
  "    NopDatavDashboardSnapshot: 发布快照\n" +
  "    NopDatavDashboardTab: 页签\n" +
  "    NopDatavDatasetRef: 数据集引用\n" +
  "    NopDatavExportTask: 导出任务\n" +
  "    NopDatavFilterState: 筛选状态\n" +
  "    NopDatavPanel: 面板\n" +
  "    NopDatavReportDelivery: 报告交付历史\n" +
  "    NopDatavReportTask: 定时报告任务\n" +
  "    NopDatavScreen: 大屏\n" +
  "    NopDatavScreenSnapshot: 大屏快照\n" +
  "    NopDatavScreenWidget: 大屏组件\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopDatavAlertRule:\n" +
  "      aggregation: 聚合方式\n" +
  "      aggregation_label: 聚合方式\n" +
  "      alertRuleId: 告警规则ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      cronExpr: cron表达式\n" +
  "      delFlag: 删除标记\n" +
  "      displayName: 显示名\n" +
  "      notifyChannels: 通知渠道\n" +
  "      notifyChannelsComponent: null\n" +
  "      operator: 比较运算符\n" +
  "      operator_label: 比较运算符\n" +
  "      panel: 面板\n" +
  "      panel.displayName: 面板\n" +
  "      panelId: 面板ID\n" +
  "      params: 查询参数\n" +
  "      paramsComponent: null\n" +
  "      rearmSeconds: 冷静期秒数\n" +
  "      recipients: 收件人\n" +
  "      recipientsComponent: null\n" +
  "      remark: 备注\n" +
  "      ruleName: 规则名\n" +
  "      status: 规则状态\n" +
  "      status_label: 规则状态\n" +
  "      templateKey: 模板键\n" +
  "      thresholdValue: 阈值\n" +
  "      thresholdValue2: 阈值上限\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      valueField: 取值字段\n" +
  "      version: 数据版本\n" +
  "    NopDatavAlertState:\n" +
  "      alertRule: 告警规则\n" +
  "      alertRule.displayName: 告警规则\n" +
  "      alertRuleId: 告警规则ID\n" +
  "      alertStateId: 状态ID\n" +
  "      consecutiveEvalCount: 连续评估满足次数\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标记\n" +
  "      errorMsg: 错误信息\n" +
  "      lastEvalTime: 最后评估时间\n" +
  "      lastNotifiedTime: 最后通知时间\n" +
  "      lastResolvedTime: 最后恢复时间\n" +
  "      lastTriggeredTime: 最后触发时间\n" +
  "      remark: 备注\n" +
  "      state: 告警状态\n" +
  "      state_label: 告警状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavChatMessage:\n" +
  "      content: 消息内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标记\n" +
  "      messageId: 消息ID\n" +
  "      remark: 备注\n" +
  "      resultJson: 结构化结果JSON\n" +
  "      resultJsonComponent: null\n" +
  "      role: 消息角色\n" +
  "      role_label: 消息角色\n" +
  "      seq: 消息序号\n" +
  "      session: 会话\n" +
  "      sessionId: 会话ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavChatSession:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标记\n" +
  "      messages: 消息列表\n" +
  "      remark: 备注\n" +
  "      sessionId: 会话ID\n" +
  "      sessionTitle: 会话标题\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userName: 用户名\n" +
  "      version: 数据版本\n" +
  "    NopDatavDashboard:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dashboardId: 看板ID\n" +
  "      dashboardName: 看板名\n" +
  "      dashboardType: 看板类型\n" +
  "      dashboardType_label: 看板类型\n" +
  "      delFlag: 删除标记\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      layoutConfig: 布局配置\n" +
  "      layoutConfigComponent: null\n" +
  "      paramConfig: 参数定义\n" +
  "      paramConfigComponent: null\n" +
  "      publishStatus: 发布状态\n" +
  "      publishStatus_label: 发布状态\n" +
  "      publishedBy: 发布人\n" +
  "      publishedTime: 发布时间\n" +
  "      publishedVersion: 已发布版本\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavDashboardShare:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dashboard: 看板\n" +
  "      dashboard.displayName: 看板\n" +
  "      dashboardId: 看板ID\n" +
  "      delFlag: 删除标记\n" +
  "      enabled: 启用标记\n" +
  "      expireTime: 过期时间\n" +
  "      lastVisitTime: 最近访问时间\n" +
  "      passwordHash: 密码哈希\n" +
  "      remark: 备注\n" +
  "      shareId: 分享ID\n" +
  "      shareToken: 分享令牌\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      visitCount: 访问计数\n" +
  "    NopDatavDashboardSnapshot:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dashboard: 看板\n" +
  "      dashboard.displayName: 看板\n" +
  "      dashboardId: 看板ID\n" +
  "      delFlag: 删除标记\n" +
  "      publishedBy: 发布人\n" +
  "      publishedTime: 发布时间\n" +
  "      remark: 备注\n" +
  "      snapshotContent: 快照内容\n" +
  "      snapshotContentComponent: null\n" +
  "      snapshotId: 快照ID\n" +
  "      snapshotVersion: 快照版本\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavDashboardTab:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dashboard: 看板\n" +
  "      dashboard.displayName: 看板\n" +
  "      dashboardId: 看板ID\n" +
  "      delFlag: 删除标记\n" +
  "      displayName: 显示名\n" +
  "      remark: 备注\n" +
  "      sortOrder: 排序\n" +
  "      tabConfig: 页签配置\n" +
  "      tabConfigComponent: null\n" +
  "      tabId: 页签ID\n" +
  "      tabName: 页签名\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavDatasetRef:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dashboard: 看板\n" +
  "      dashboard.displayName: 看板\n" +
  "      dashboardId: 看板ID\n" +
  "      datasetRefId: 数据集引用ID\n" +
  "      delFlag: 删除标记\n" +
  "      paramMapping: 参数映射\n" +
  "      paramMappingComponent: null\n" +
  "      refDatasetId: 引用数据集ID\n" +
  "      refDatasetName: 引用数据集名\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavExportTask:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标记\n" +
  "      errorMsg: 错误信息\n" +
  "      fileRecordId: 文件记录ID\n" +
  "      format: 导出格式\n" +
  "      format_label: 导出格式\n" +
  "      params: 导出参数\n" +
  "      paramsComponent: null\n" +
  "      remark: 备注\n" +
  "      rowCount: 导出行数\n" +
  "      sourceId: 来源ID\n" +
  "      sourceType: 来源类型\n" +
  "      sourceType_label: 来源类型\n" +
  "      status: 任务状态\n" +
  "      status_label: 任务状态\n" +
  "      taskId: 任务ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavFilterState:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dashboard: 看板\n" +
  "      dashboard.displayName: 看板\n" +
  "      dashboardId: 看板ID\n" +
  "      delFlag: 删除标记\n" +
  "      remark: 备注\n" +
  "      stateContent: 状态内容\n" +
  "      stateContentComponent: null\n" +
  "      stateId: 状态ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userName: 用户名\n" +
  "      version: 数据版本\n" +
  "    NopDatavPanel:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dashboard: 看板\n" +
  "      dashboard.displayName: 看板\n" +
  "      dashboardId: 看板ID\n" +
  "      datasetRefId: 数据集引用ID\n" +
  "      delFlag: 删除标记\n" +
  "      displayName: 显示名\n" +
  "      panelConfig: 面板配置\n" +
  "      panelConfigComponent: null\n" +
  "      panelId: 面板ID\n" +
  "      panelName: 面板名\n" +
  "      panelType: 面板类型\n" +
  "      panelType_label: 面板类型\n" +
  "      remark: 备注\n" +
  "      sortOrder: 排序\n" +
  "      tabId: 页签ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavReportDelivery:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标记\n" +
  "      deliveredChannels: 已送达渠道\n" +
  "      deliveryId: 交付ID\n" +
  "      endTime: 结束时间\n" +
  "      errorMsg: 错误信息\n" +
  "      generatedFileRecordId: 生成文件记录ID\n" +
  "      remark: 备注\n" +
  "      reportTask: 报告任务\n" +
  "      reportTask.displayName: 报告任务\n" +
  "      reportTaskId: 报告任务ID\n" +
  "      rowCount: 导出行数\n" +
  "      startTime: 开始时间\n" +
  "      status: 交付状态\n" +
  "      status_label: 交付状态\n" +
  "      triggeredBy: 触发来源\n" +
  "      triggeredBy_label: 触发来源\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavReportTask:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      cronExpr: cron表达式\n" +
  "      dashboard: 看板\n" +
  "      dashboard.displayName: 看板\n" +
  "      dashboardId: 看板ID\n" +
  "      delFlag: 删除标记\n" +
  "      displayName: 显示名\n" +
  "      format: 导出格式\n" +
  "      format_label: 导出格式\n" +
  "      graceMinutes: grace期(分钟)\n" +
  "      lastRunError: 最后执行错误\n" +
  "      lastRunStatus: 最后执行状态\n" +
  "      lastRunTime: 最后执行时间\n" +
  "      notifyChannels: 通知渠道\n" +
  "      notifyChannelsComponent: null\n" +
  "      params: 报告参数\n" +
  "      paramsComponent: null\n" +
  "      recipients: 收件人\n" +
  "      recipientsComponent: null\n" +
  "      remark: 备注\n" +
  "      reportTaskId: 报告任务ID\n" +
  "      status: 任务状态\n" +
  "      status_label: 任务状态\n" +
  "      taskName: 任务名\n" +
  "      templateKey: 模板键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavScreen:\n" +
  "      adaptorMode: 适配模式\n" +
  "      adaptorMode_label: 适配模式\n" +
  "      backgroundConfig: 背景配置\n" +
  "      backgroundConfigComponent: null\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标记\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      publishStatus: 发布状态\n" +
  "      publishStatus_label: 发布状态\n" +
  "      publishedBy: 发布人\n" +
  "      publishedTime: 发布时间\n" +
  "      publishedVersion: 已发布版本\n" +
  "      remark: 备注\n" +
  "      screenHeight: 画布高度\n" +
  "      screenId: 大屏ID\n" +
  "      screenName: 大屏名\n" +
  "      screenWidth: 画布宽度\n" +
  "      thumbnail: 缩略图\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavScreenSnapshot:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标记\n" +
  "      publishedBy: 发布人\n" +
  "      publishedTime: 发布时间\n" +
  "      remark: 备注\n" +
  "      screen: 大屏\n" +
  "      screen.displayName: 大屏\n" +
  "      screenId: 大屏ID\n" +
  "      snapshotContent: 快照内容\n" +
  "      snapshotContentComponent: null\n" +
  "      snapshotId: 快照ID\n" +
  "      snapshotVersion: 快照版本\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDatavScreenWidget:\n" +
  "      componentType: 组件类型\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      datasetRefId: 数据集引用ID\n" +
  "      delFlag: 删除标记\n" +
  "      displayName: 显示名\n" +
  "      h: 高度\n" +
  "      remark: 备注\n" +
  "      screen: 大屏\n" +
  "      screen.displayName: 大屏\n" +
  "      screenId: 大屏ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      w: 宽度\n" +
  "      widgetConfig: 组件配置\n" +
  "      widgetConfigComponent: null\n" +
  "      widgetId: 组件ID\n" +
  "      widgetName: 组件名\n" +
  "      x: X坐标\n" +
  "      y: Y坐标\n" +
  "      z: 层级\n" +
  ""

///|
///文本常量 i18n_text_42
let i18n_text_42 : String = "\n" +
  "\"x:extends\": _nop-datav.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_43
let i18n_text_43 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopDatavAlertRule:disableAlertRule:\n" +
  "      displayName: Disable Alert Rule\n" +
  "    FNPT:NopDatavAlertRule:enableAlertRule:\n" +
  "      displayName: Enable Alert Rule\n" +
  "    FNPT:NopDatavAlertRule:evaluateAlertNow:\n" +
  "      displayName: Evaluate Alert Now\n" +
  "    FNPT:NopDatavAlertRule:getAlertState:\n" +
  "      displayName: Get Alert State\n" +
  "    FNPT:NopDatavAlertRule:mutation:\n" +
  "      displayName: Modify Alert Rule\n" +
  "    FNPT:NopDatavAlertRule:query:\n" +
  "      displayName: Query Alert Rule\n" +
  "    FNPT:NopDatavAlertState:mutation:\n" +
  "      displayName: Modify Alert State\n" +
  "    FNPT:NopDatavAlertState:query:\n" +
  "      displayName: Query Alert State\n" +
  "    FNPT:NopDatavChatBi:chatToDashboard:\n" +
  "      displayName: ChatBI Dashboard Generation\n" +
  "    FNPT:NopDatavChatBi:chatToQuery:\n" +
  "      displayName: ChatBI Query\n" +
  "    FNPT:NopDatavChatBi:chatToScreen:\n" +
  "      displayName: ChatBI Screen Generation\n" +
  "    FNPT:NopDatavChatBi:createChatSession:\n" +
  "      displayName: Create ChatBI Session\n" +
  "    FNPT:NopDatavChatBi:deleteChatSession:\n" +
  "      displayName: Delete ChatBI Session\n" +
  "    FNPT:NopDatavChatBi:getChatSessionHistory:\n" +
  "      displayName: Get ChatBI Session History\n" +
  "    FNPT:NopDatavChatBi:listChatSessions:\n" +
  "      displayName: List ChatBI Sessions\n" +
  "    FNPT:NopDatavChatMessage:mutation:\n" +
  "      displayName: Modify ChatBI Session Message\n" +
  "    FNPT:NopDatavChatMessage:query:\n" +
  "      displayName: Query ChatBI Session Message\n" +
  "    FNPT:NopDatavChatSession:mutation:\n" +
  "      displayName: Modify ChatBI Session\n" +
  "    FNPT:NopDatavChatSession:query:\n" +
  "      displayName: Query ChatBI Session\n" +
  "    FNPT:NopDatavDashboard:exportDashboardFilter:\n" +
  "      displayName: Export Dashboard Filter\n" +
  "    FNPT:NopDatavDashboard:exportDashboardLayout:\n" +
  "      displayName: Export Dashboard Layout\n" +
  "    FNPT:NopDatavDashboard:getDashboardData:\n" +
  "      displayName: Get Dashboard Data\n" +
  "    FNPT:NopDatavDashboard:getPublishedDashboard:\n" +
  "      displayName: Get Published Dashboard\n" +
  "    FNPT:NopDatavDashboard:mutation:\n" +
  "      displayName: Modify Dashboard\n" +
  "    FNPT:NopDatavDashboard:parseFilterFromUrl:\n" +
  "      displayName: Parse Filter From URL\n" +
  "    FNPT:NopDatavDashboard:publishDashboard:\n" +
  "      displayName: Publish Dashboard\n" +
  "    FNPT:NopDatavDashboard:query:\n" +
  "      displayName: Query Dashboard\n" +
  "    FNPT:NopDatavDashboard:resolveFilterValues:\n" +
  "      displayName: Resolve Filter Values\n" +
  "    FNPT:NopDatavDashboard:rollbackDashboard:\n" +
  "      displayName: Rollback Dashboard\n" +
  "    FNPT:NopDatavDashboard:saveDashboardLayout:\n" +
  "      displayName: Save Dashboard Layout\n" +
  "    FNPT:NopDatavDashboardShare:createShare:\n" +
  "      displayName: Create Share\n" +
  "    FNPT:NopDatavDashboardShare:listShares:\n" +
  "      displayName: List Shares\n" +
  "    FNPT:NopDatavDashboardShare:mutation:\n" +
  "      displayName: Modify Dashboard Share\n" +
  "    FNPT:NopDatavDashboardShare:query:\n" +
  "      displayName: Query Dashboard Share\n" +
  "    FNPT:NopDatavDashboardShare:revokeShare:\n" +
  "      displayName: Revoke Share\n" +
  "    FNPT:NopDatavDashboardShare:toggleShare:\n" +
  "      displayName: Toggle Share\n" +
  "    FNPT:NopDatavDashboardSnapshot:mutation:\n" +
  "      displayName: Modify Dashboard Snapshot\n" +
  "    FNPT:NopDatavDashboardSnapshot:query:\n" +
  "      displayName: Query Dashboard Snapshot\n" +
  "    FNPT:NopDatavDashboardTab:mutation:\n" +
  "      displayName: Modify Dashboard Tab\n" +
  "    FNPT:NopDatavDashboardTab:query:\n" +
  "      displayName: Query Dashboard Tab\n" +
  "    FNPT:NopDatavDatasetRef:mutation:\n" +
  "      displayName: Modify Dataset Ref\n" +
  "    FNPT:NopDatavDatasetRef:query:\n" +
  "      displayName: Query Dataset Ref\n" +
  "    FNPT:NopDatavExportTask:cancelExportTask:\n" +
  "      displayName: Cancel Export Task\n" +
  "    FNPT:NopDatavExportTask:createExportTask:\n" +
  "      displayName: Create Export Task\n" +
  "    FNPT:NopDatavExportTask:downloadExportFile:\n" +
  "      displayName: Download Export File\n" +
  "    FNPT:NopDatavExportTask:getExportTask:\n" +
  "      displayName: Get Export Task\n" +
  "    FNPT:NopDatavExportTask:mutation:\n" +
  "      displayName: Modify Export Task\n" +
  "    FNPT:NopDatavExportTask:query:\n" +
  "      displayName: Query Export Task\n" +
  "    FNPT:NopDatavFilterState:getFilterState:\n" +
  "      displayName: Get Filter State\n" +
  "    FNPT:NopDatavFilterState:mutation:\n" +
  "      displayName: Modify Filter State\n" +
  "    FNPT:NopDatavFilterState:query:\n" +
  "      displayName: Query Filter State\n" +
  "    FNPT:NopDatavFilterState:saveFilterState:\n" +
  "      displayName: Save Filter State\n" +
  "    FNPT:NopDatavPanel:getPanelData:\n" +
  "      displayName: Get Panel Data\n" +
  "    FNPT:NopDatavPanel:mutation:\n" +
  "      displayName: Modify Panel\n" +
  "    FNPT:NopDatavPanel:query:\n" +
  "      displayName: Query Panel\n" +
  "    FNPT:NopDatavPanel:refreshPanel:\n" +
  "      displayName: Refresh Panel\n" +
  "    FNPT:NopDatavPanel:resolveJump:\n" +
  "      displayName: Resolve Jump\n" +
  "    FNPT:NopDatavPanel:resolveLinkage:\n" +
  "      displayName: Resolve Linkage\n" +
  "    FNPT:NopDatavReportDelivery:mutation:\n" +
  "      displayName: Modify Report Delivery\n" +
  "    FNPT:NopDatavReportDelivery:query:\n" +
  "      displayName: Query Report Delivery\n" +
  "    FNPT:NopDatavReportTask:disableReportTask:\n" +
  "      displayName: Disable Report Task\n" +
  "    FNPT:NopDatavReportTask:enableReportTask:\n" +
  "      displayName: Enable Report Task\n" +
  "    FNPT:NopDatavReportTask:getReportDeliveryHistory:\n" +
  "      displayName: Get Report Delivery History\n" +
  "    FNPT:NopDatavReportTask:mutation:\n" +
  "      displayName: Modify Report Task\n" +
  "    FNPT:NopDatavReportTask:query:\n" +
  "      displayName: Query Report Task\n" +
  "    FNPT:NopDatavReportTask:triggerReportNow:\n" +
  "      displayName: Trigger Report Now\n" +
  "    FNPT:NopDatavScreen:getComponentTypes:\n" +
  "      displayName: Get Component Types\n" +
  "    FNPT:NopDatavScreen:getPublishedScreen:\n" +
  "      displayName: Get Published Screen\n" +
  "    FNPT:NopDatavScreen:getScreenDraftLayout:\n" +
  "      displayName: Get Screen Draft Layout\n" +
  "    FNPT:NopDatavScreen:getScreenLayout:\n" +
  "      displayName: Get Screen Layout\n" +
  "    FNPT:NopDatavScreen:getScreenLayoutByVersion:\n" +
  "      displayName: Get Screen Layout By Version\n" +
  "    FNPT:NopDatavScreen:getScreenSnapshotHistory:\n" +
  "      displayName: Get Screen Snapshot History\n" +
  "    FNPT:NopDatavScreen:mutation:\n" +
  "      displayName: Modify Screen\n" +
  "    FNPT:NopDatavScreen:publishScreen:\n" +
  "      displayName: Publish Screen\n" +
  "    FNPT:NopDatavScreen:query:\n" +
  "      displayName: Query Screen\n" +
  "    FNPT:NopDatavScreen:rollbackScreen:\n" +
  "      displayName: Rollback Screen\n" +
  "    FNPT:NopDatavScreen:setScreenThumbnail:\n" +
  "      displayName: Set Screen Thumbnail\n" +
  "    FNPT:NopDatavScreenSnapshot:mutation:\n" +
  "      displayName: Modify Screen Snapshot\n" +
  "    FNPT:NopDatavScreenSnapshot:query:\n" +
  "      displayName: Query Screen Snapshot\n" +
  "    FNPT:NopDatavScreenWidget:mutation:\n" +
  "      displayName: Modify Screen Widget\n" +
  "    FNPT:NopDatavScreenWidget:query:\n" +
  "      displayName: Query Screen Widget\n" +
  "    NopDatavAlertRule-main:\n" +
  "      displayName: Alert Rule\n" +
  "    NopDatavAlertState-main:\n" +
  "      displayName: Alert State\n" +
  "    NopDatavChatBi-main:\n" +
  "      displayName: ''\n" +
  "    NopDatavChatMessage-main:\n" +
  "      displayName: ChatBI Session Message\n" +
  "    NopDatavChatSession-main:\n" +
  "      displayName: ChatBI Session\n" +
  "    NopDatavDashboard-main:\n" +
  "      displayName: Dashboard\n" +
  "    NopDatavDashboardShare-main:\n" +
  "      displayName: Dashboard Share\n" +
  "    NopDatavDashboardSnapshot-main:\n" +
  "      displayName: Dashboard Snapshot\n" +
  "    NopDatavDashboardTab-main:\n" +
  "      displayName: Dashboard Tab\n" +
  "    NopDatavDatasetRef-main:\n" +
  "      displayName: Dataset Ref\n" +
  "    NopDatavExportTask-main:\n" +
  "      displayName: Export Task\n" +
  "    NopDatavFilterState-main:\n" +
  "      displayName: Filter State\n" +
  "    NopDatavPanel-main:\n" +
  "      displayName: Panel\n" +
  "    NopDatavReportDelivery-main:\n" +
  "      displayName: Report Delivery\n" +
  "    NopDatavReportTask-main:\n" +
  "      displayName: Report Task\n" +
  "    NopDatavScreen-main:\n" +
  "      displayName: Screen\n" +
  "    NopDatavScreenSnapshot-main:\n" +
  "      displayName: Screen Snapshot\n" +
  "    NopDatavScreenWidget-main:\n" +
  "      displayName: Screen Widget\n" +
  "    test-orm-nop-datav:\n" +
  "      displayName: Test nop-datav\n" +
  ""

///|
///文本常量 i18n_text_44
let i18n_text_44 : String = "\n" +
  "\"x:extends\": _nop-datav-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_45
let i18n_text_45 : String = "entity:\n" +
  "  label:\n" +
  "    Cargo: Cargo\n" +
  "    CarrierMovement: Carrier Movement\n" +
  "    HandlingEvent: Handling Event\n" +
  "    Leg: Leg\n" +
  "    Location: Location\n" +
  "    Voyage: Voyage\n" +
  "prop:\n" +
  "  label:\n" +
  "    Cargo:\n" +
  "      id: Id\n" +
  "      calculatedAt: CalculatedAt\n" +
  "      eta: Eta\n" +
  "      unloadedAtDest: UnloadedAtDest\n" +
  "      misdirected: Misdirected\n" +
  "      nextExpectedHandlingEventType: NextExpectedHandlingEventType\n" +
  "      routingStatus: RoutingStatus\n" +
  "      transportStatus: TransportStatus\n" +
  "      specArrivalDeadline: SpecArrivalDeadline\n" +
  "      trackingId: TrackingId\n" +
  "      currentVoyageId: CurrentVoyageId\n" +
  "      lastEventId: LastEventId\n" +
  "      lastKnownLocationId: LastKnownLocationId\n" +
  "      nextExpectedLocationId: NextExpectedLocationId\n" +
  "      nextExpectedVoyageId: NextExpectedVoyageId\n" +
  "      originId: OriginId\n" +
  "      specDestinationId: SpecDestinationId\n" +
  "      specOriginId: SpecOriginId\n" +
  "      nextExpectedVoyage: Next Expected Voyage\n" +
  "      specDestination: Spec Destination\n" +
  "      origin: Origin\n" +
  "      lastEvent: Last Event\n" +
  "      lastKnownLocation: Last Known Location\n" +
  "      currentVoyage: Current Voyage\n" +
  "      nextExpectedLocation: Next Expected Location\n" +
  "      specOrigin: Spec Origin\n" +
  "    CarrierMovement:\n" +
  "      id: Id\n" +
  "      arrivalTime: ArrivalTime\n" +
  "      departureTime: DepartureTime\n" +
  "      arrivalLocationId: ArrivalLocationId\n" +
  "      departureLocationId: DepartureLocationId\n" +
  "      voyageId: VoyageId\n" +
  "      voyage: Voyage\n" +
  "      departureLocation: Departure Location\n" +
  "      arrivalLocation: Arrival Location\n" +
  "    HandlingEvent:\n" +
  "      id: Id\n" +
  "      completionTime: CompletionTime\n" +
  "      registrationTime: RegistrationTime\n" +
  "      type: Type\n" +
  "      cargoId: CargoId\n" +
  "      locationId: LocationId\n" +
  "      voyageId: VoyageId\n" +
  "      cargo: Cargo\n" +
  "      voyage: Voyage\n" +
  "      location: Location\n" +
  "    Leg:\n" +
  "      id: Id\n" +
  "      loadTime: LoadTime\n" +
  "      unloadTime: UnloadTime\n" +
  "      loadLocationId: LoadLocationId\n" +
  "      unloadLocationId: UnloadLocationId\n" +
  "      voyageId: VoyageId\n" +
  "      cargoId: CargoId\n" +
  "      loadLocation: Load Location\n" +
  "      cargo: Cargo\n" +
  "      voyage: Voyage\n" +
  "      unloadLocation: Unload Location\n" +
  "    Location:\n" +
  "      id: Id\n" +
  "      name: Name\n" +
  "      unlocode: Unlocode\n" +
  "    Voyage:\n" +
  "      id: Id\n" +
  "      voyageNumber: VoyageNumber\n" +
  "dict:\n" +
  "  label:\n" +
  "    ddd/routing-status: Routing Status\n" +
  "    ddd/transport-status: Transport Status\n" +
  "dict.option.label:\n" +
  "  ddd/routing-status:\n" +
  "    NOT_ROUTED: Not Routed\n" +
  "    ROUTED: Routed\n" +
  "    MISROUTED: Misrouted\n" +
  "  ddd/transport-status:\n" +
  "    NOT_RECEIVED: Not Received\n" +
  "    IN_PORT: In Port\n" +
  "    ONBOARD_CARRIER: Onboard Carrier\n" +
  "    CLAIMED: Claimed\n" +
  "    UNKNOWN: Unknown\n" +
  ""

///|
///文本常量 i18n_text_46
let i18n_text_46 : String = "\n" +
  "\"x:extends\": _demo-ddd.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_47
let i18n_text_47 : String = "entity:\n" +
  "  label:\n" +
  "    Cargo: 货物\n" +
  "    CarrierMovement: 运输动作\n" +
  "    HandlingEvent: 业务时间\n" +
  "    Leg: 航段\n" +
  "    Location: 位置\n" +
  "    Voyage: 航程\n" +
  "prop:\n" +
  "  label:\n" +
  "    Cargo:\n" +
  "      calculatedAt: 计算时间\n" +
  "      currentVoyage: 当前航程\n" +
  "      currentVoyageId: 当前航程ID\n" +
  "      eta: 预计到达时间\n" +
  "      id: Id\n" +
  "      lastEvent: 最后事件\n" +
  "      lastEventId: 最后事件ID\n" +
  "      lastKnownLocation: 最后已知位置\n" +
  "      lastKnownLocationId: 最后已知位置ID\n" +
  "      misdirected: 路线错误\n" +
  "      nextExpectedHandlingEventType: 下一步预期处理事件类型\n" +
  "      nextExpectedLocation: 下一个预期位置\n" +
  "      nextExpectedLocationId: 下一个预期位置ID\n" +
  "      nextExpectedVoyage: 下一个预期航程\n" +
  "      nextExpectedVoyageId: 下一个预期航程ID\n" +
  "      origin: 出发地\n" +
  "      originId: 出发地ID\n" +
  "      routingStatus: 路由状态\n" +
  "      specArrivalDeadline: 指定到达期限\n" +
  "      specDestination: 指定目的地\n" +
  "      specDestinationId: 指定目的地ID\n" +
  "      specOrigin: 指定出发地\n" +
  "      specOriginId: 指定出发地ID\n" +
  "      trackingId: 跟踪ID\n" +
  "      transportStatus: 运输状态\n" +
  "      unloadedAtDest: 目的地卸载时间\n" +
  "    CarrierMovement:\n" +
  "      arrivalLocation: 到达地点\n" +
  "      arrivalLocationId: 到达地点ID\n" +
  "      arrivalTime: 到达时间\n" +
  "      departureLocation: 出发地点\n" +
  "      departureLocationId: 出发地点ID\n" +
  "      departureTime: 出发时间\n" +
  "      id: Id\n" +
  "      voyage: 航程\n" +
  "      voyageId: 航程ID\n" +
  "    HandlingEvent:\n" +
  "      cargo: 货物\n" +
  "      cargoId: 货物ID\n" +
  "      completionTime: 完成时间\n" +
  "      id: Id\n" +
  "      location: 位置\n" +
  "      locationId: 位置ID\n" +
  "      registrationTime: 注册时间\n" +
  "      type: 类型\n" +
  "      voyage: 航程\n" +
  "      voyageId: 航程ID\n" +
  "    Leg:\n" +
  "      cargo: 货物\n" +
  "      cargoId: 货物ID\n" +
  "      id: Id\n" +
  "      loadLocation: 装货地点\n" +
  "      loadLocationId: 装货地点\n" +
  "      loadTime: 装货时间\n" +
  "      unloadLocation: 卸载地点\n" +
  "      unloadLocationId: 卸货地点\n" +
  "      unloadTime: 卸货时间\n" +
  "      voyage: 航程\n" +
  "      voyageId: 航程ID\n" +
  "    Location:\n" +
  "      id: Id\n" +
  "      name: 名称\n" +
  "      unlocode: UN编码\n" +
  "    Voyage:\n" +
  "      id: Id\n" +
  "      voyageNumber: 航程号\n" +
  ""

///|
///文本常量 i18n_text_48
let i18n_text_48 : String = "\n" +
  "\"x:extends\": _demo-ddd.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_49
let i18n_text_49 : String = "site:\n" +
  "  resource:\n" +
  "    Cargo-main:\n" +
  "      displayName: Cargo\n" +
  "    CarrierMovement-main:\n" +
  "      displayName: Carrier Movement\n" +
  "    FNPT:Cargo:mutation:\n" +
  "      displayName: Modify Cargo\n" +
  "    FNPT:Cargo:query:\n" +
  "      displayName: Query Cargo\n" +
  "    FNPT:CarrierMovement:mutation:\n" +
  "      displayName: Modify Carrier Movement\n" +
  "    FNPT:CarrierMovement:query:\n" +
  "      displayName: Query Carrier Movement\n" +
  "    FNPT:HandlingEvent:mutation:\n" +
  "      displayName: Modify Handling Event\n" +
  "    FNPT:HandlingEvent:query:\n" +
  "      displayName: Query Handling Event\n" +
  "    FNPT:Leg:mutation:\n" +
  "      displayName: Modify Leg\n" +
  "    FNPT:Leg:query:\n" +
  "      displayName: Query Leg\n" +
  "    FNPT:Location:mutation:\n" +
  "      displayName: Modify Location\n" +
  "    FNPT:Location:query:\n" +
  "      displayName: Query Location\n" +
  "    FNPT:Voyage:mutation:\n" +
  "      displayName: Modify Voyage\n" +
  "    FNPT:Voyage:query:\n" +
  "      displayName: Query Voyage\n" +
  "    HandlingEvent-main:\n" +
  "      displayName: Handling Event\n" +
  "    Leg-main:\n" +
  "      displayName: Leg\n" +
  "    Location-main:\n" +
  "      displayName: Location\n" +
  "    Voyage-main:\n" +
  "      displayName: Voyage\n" +
  "    test-orm-demo-ddd:\n" +
  "      displayName: Test demo-ddd\n" +
  ""

///|
///文本常量 i18n_text_50
let i18n_text_50 : String = "\n" +
  "\"x:extends\": _demo-ddd-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_51
let i18n_text_51 : String = "site:\n" +
  "  resource:\n" +
  "    test-demo:\n" +
  "      displayName: Feature Demo\n" +
  "    report-demo:\n" +
  "      displayName: Report Demo\n" +
  "    report-demo2:\n" +
  "      displayName: Report Demo With Params\n" +
  "    validator-demo:\n" +
  "      displayName: Validator Demo\n" +
  ""

///|
///文本常量 i18n_text_52
let i18n_text_52 : String = "site:\n" +
  "  resource:\n" +
  "    test-demo:\n" +
  "      displayName: Feature Demo\n" +
  "    report-demo:\n" +
  "      displayName: Report Demo\n" +
  "    report-demo2:\n" +
  "      displayName: Report Demo With Params\n" +
  "    validator-demo:\n" +
  "      displayName: Validator Demo\n" +
  ""

///|
///文本常量 i18n_text_53
let i18n_text_53 : String = "entity:\n" +
  "  label:\n" +
  "    NopDynApp: App Definition\n" +
  "    NopDynAppModule: App Module Mapping\n" +
  "    NopDynDomain: Domain\n" +
  "    NopDynEntity: Dynamic Entity\n" +
  "    NopDynEntityMeta: Entity Meta\n" +
  "    NopDynEntityRelation: Entity Relation\n" +
  "    NopDynEntityRelationMeta: Entity Relation Meta\n" +
  "    NopDynFile: Module File\n" +
  "    NopDynFunctionMeta: Function Meta\n" +
  "    NopDynModule: Module Definition\n" +
  "    NopDynModuleDep: Module Dependency\n" +
  "    NopDynPage: Page Definition\n" +
  "    NopDynPatchFile: Patch File\n" +
  "    NopDynPropMeta: Property Meta\n" +
  "    NopDynSql: Module SQL\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopDynApp:\n" +
  "      appId: App ID\n" +
  "      appName: App Name\n" +
  "      displayName: Display Name\n" +
  "      appVersion: App Version\n" +
  "      sortOrder: Sort Order\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      patchFiles: Patch Files\n" +
  "      moduleMappings: null\n" +
  "      relatedModuleList: null\n" +
  "      relatedModuleList_ids: null\n" +
  "      relatedModuleList_label: null\n" +
  "    NopDynAppModule:\n" +
  "      appId: App ID\n" +
  "      moduleId: Module ID\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      app: App\n" +
  "      app.displayName: App\n" +
  "      module: Module\n" +
  "      module.displayName: Module\n" +
  "    NopDynDomain:\n" +
  "      domainId: Domain ID\n" +
  "      moduleId: Module ID\n" +
  "      domainName: Domain Name\n" +
  "      displayName: Display Name\n" +
  "      stdDomainName: Std Domain Name\n" +
  "      stdDomainName_label: null\n" +
  "      stdSqlType: Standard SQL Type\n" +
  "      stdSqlType_label: null\n" +
  "      precision: Precision\n" +
  "      scale: Scale\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      module: Module\n" +
  "      module.displayName: Module\n" +
  "    NopDynEntity:\n" +
  "      sid: SID\n" +
  "      nopObjType: Object Type\n" +
  "      nopName: Name\n" +
  "      nopDisplayName: Display Name\n" +
  "      nopSortOrder: Sort Order\n" +
  "      nopFlowId: Workflow ID\n" +
  "      nopStatus: Biz Status\n" +
  "      nopBizState: Biz State\n" +
  "      nopParentId: Parent ID\n" +
  "      nopOwnerName: Owner Name\n" +
  "      nopOwnerId: Owner ID\n" +
  "      nopDeptId: Department ID\n" +
  "      nopStringFld1: String Field1\n" +
  "      nopDecimalFld1: Decimal Field1\n" +
  "      nopIntFld1: Integer Field1\n" +
  "      nopLongFld1: Long Field1\n" +
  "      nopDateFld1: Date Field1\n" +
  "      nopTimestampFld1: Timestamp Field1\n" +
  "      nopFileFld1: File Field1\n" +
  "      nopStringFld2: String Field2\n" +
  "      nopDecimalFld2: Decimal Field2\n" +
  "      nopIntFld2: Integer Field2\n" +
  "      nopLongFld2: Long Field2\n" +
  "      nopDateFld2: Date Field2\n" +
  "      nopTimestampFld2: Timestamp Field2\n" +
  "      nopFileFld2: File Field2\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      nopParent: Parent\n" +
  "      nopParent.nopDisplayName: Parent\n" +
  "      nopChildren: Children\n" +
  "      extFields: null\n" +
  "      nopFileFld1ComponentFileStatus: null\n" +
  "      nopFileFld2ComponentFileStatus: null\n" +
  "    NopDynEntityMeta:\n" +
  "      entityMetaId: Entity Meta ID\n" +
  "      moduleId: Module ID\n" +
  "      entityName: Entity Name\n" +
  "      displayName: Display Name\n" +
  "      tableName: Table Name\n" +
  "      querySpace: Query Space\n" +
  "      storeType: Store Type\n" +
  "      storeType_label: null\n" +
  "      tagsText: Tag Set\n" +
  "      isExternal: Is External\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      mainPagePath: null\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      module: Module\n" +
  "      module.displayName: Module\n" +
  "      propMetas: null\n" +
  "      relationMetasForEntity: Relation Metas\n" +
  "      relationMetasForRefEntity: Relation Metas For Ref Entity\n" +
  "      functionMetas: Function Metas\n" +
  "      extConfigComponent: null\n" +
  "    NopDynEntityRelation:\n" +
  "      sid: SID\n" +
  "      relationName: Relation Name\n" +
  "      entityName1: Entity Name1\n" +
  "      entityId1: Entity Id1\n" +
  "      entityName2: Entity Name2\n" +
  "      entityId2: Entity ID 2\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopDynEntityRelationMeta:\n" +
  "      relMetaId: Relation Meta ID\n" +
  "      entityMetaId: Entity Meta ID\n" +
  "      refEntityMetaId: Ref Entity Meta ID\n" +
  "      relationName: Relation Name\n" +
  "      relationDisplayName: Relation Display Name\n" +
  "      relationType: Relation Type\n" +
  "      relationType_label: null\n" +
  "      middleTableName: Middle Table Name\n" +
  "      middleEntityName: Middle Entity Name\n" +
  "      leftPropName: Left Prop Name\n" +
  "      rightPropName: Right Prop Name\n" +
  "      refSetKeyProp: Key Prop\n" +
  "      refSetSort: Sort\n" +
  "      status: Status\n" +
  "      tagsText: Tag Set\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      entityMeta: Entity Meta\n" +
  "      entityMeta.displayName: Entity Meta\n" +
  "      refEntityMeta: Ref Entity Meta\n" +
  "      refEntityMeta.displayName: Ref Entity Meta\n" +
  "      extConfigComponent: null\n" +
  "    NopDynFile:\n" +
  "      fileId: File ID\n" +
  "      moduleId: Module ID\n" +
  "      fileName: File Name\n" +
  "      filePath: File Path\n" +
  "      fileType: File Type\n" +
  "      fileLength: File Length\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      module: Module\n" +
  "      module.displayName: Module\n" +
  "    NopDynFunctionMeta:\n" +
  "      funcMetaId: Function Meta ID\n" +
  "      entityMetaId: Entity Meta ID\n" +
  "      name: Name\n" +
  "      displayName: Display Name\n" +
  "      functionType: Function Type\n" +
  "      functionType_label: null\n" +
  "      returnType: Return Type\n" +
  "      returnGqlType: Return GraphQL Type\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      tagsText: Tag Set\n" +
  "      scriptLang: Language\n" +
  "      scriptLang_label: null\n" +
  "      funcMeta: Function Meta\n" +
  "      source: Source\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      entityMeta: Module\n" +
  "      entityMeta.displayName: Module\n" +
  "      funcMetaComponent: null\n" +
  "      args: null\n" +
  "    NopDynModule:\n" +
  "      moduleId: Module ID\n" +
  "      moduleName: Module Name\n" +
  "      moduleVersion: Module Version\n" +
  "      displayName: Display Name\n" +
  "      baseModuleId: Base Module ID\n" +
  "      basePackageName: Base Package Name\n" +
  "      entityPackageName: Entity Package Name\n" +
  "      mavenGroupId: Maven Group Id\n" +
  "      importFile: null\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      baseModule: Base Module\n" +
  "      baseModule.displayName: Base Module\n" +
  "      derivedModules: Derived Modules\n" +
  "      appMappings: null\n" +
  "      sqls: SQL Definitions\n" +
  "      files: Module Files\n" +
  "      pages: Module Pages\n" +
  "      entityMetas: Entity Metas\n" +
  "      domains: Domains\n" +
  "      relatedAppList: null\n" +
  "      relatedAppList_ids: null\n" +
  "      relatedAppList_label: null\n" +
  "    NopDynModuleDep:\n" +
  "      moduleId: Module ID\n" +
  "      depModuleId: Dependent Module ID\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      module: Module\n" +
  "      module.displayName: Module\n" +
  "      depModule: Dependent Module\n" +
  "      depModule.displayName: Dependent Module\n" +
  "    NopDynPage:\n" +
  "      pageId: Page ID\n" +
  "      moduleId: Module ID\n" +
  "      pageName: Page Name\n" +
  "      pageGroup: Page Group\n" +
  "      pageSchemaType: Page Schema Type\n" +
  "      pageSchemaType_label: null\n" +
  "      pageContent: Page Content\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      module: Module\n" +
  "      module.displayName: Module\n" +
  "      pageContentComponent: null\n" +
  "    NopDynPatchFile:\n" +
  "      fileId: File ID\n" +
  "      appId: App ID\n" +
  "      moduleId: Module ID\n" +
  "      filePath: File Path\n" +
  "      fileName: File Name\n" +
  "      fileType: File Type\n" +
  "      fileLength: File Length\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      module: Module\n" +
  "      module.displayName: Module\n" +
  "      app: App\n" +
  "      app.displayName: App\n" +
  "    NopDynPropMeta:\n" +
  "      propMetaId: Prop Meta ID\n" +
  "      entityMetaId: Entity Meta ID\n" +
  "      isMandatory: Is Mandatory\n" +
  "      propName: Property Name\n" +
  "      displayName: Display Name\n" +
  "      stdSqlType: Standard SQL Type\n" +
  "      stdSqlType_label: null\n" +
  "      precision: PRECISION\n" +
  "      scale: Scale\n" +
  "      propId: Prop Id\n" +
  "      uiShow: UI Show\n" +
  "      uiControl: UI Control\n" +
  "      domainId: Domain ID\n" +
  "      domainId_label: null\n" +
  "      stdDomainName: Std Domain Name\n" +
  "      stdDomainName_label: null\n" +
  "      dictName: Dict Name\n" +
  "      dynPropMapping: Dynamic Property Mapping\n" +
  "      tagsText: Tag Set\n" +
  "      defaultValue: Default Value\n" +
  "      extConfig: Ext Config\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      entityMeta: Module\n" +
  "      entityMeta.displayName: Module\n" +
  "      domain: Domain\n" +
  "      domain.displayName: Domain\n" +
  "      extConfigComponent: null\n" +
  "    NopDynSql:\n" +
  "      sqlId: SQL ID\n" +
  "      moduleId: Module ID\n" +
  "      name: Name\n" +
  "      displayName: Display Name\n" +
  "      sqlMethod: SQL Method\n" +
  "      sqlMethod_label: null\n" +
  "      rowType: Row Type\n" +
  "      description: Description\n" +
  "      cacheName: Cache Name\n" +
  "      cacheKeyExpr: Cache Key Expr\n" +
  "      batchLoadSelection: Batch Load Selection\n" +
  "      sqlKind: Kind\n" +
  "      sqlKind_label: null\n" +
  "      querySpace: Query Space\n" +
  "      source: Source\n" +
  "      fetchSize: Fetch Size\n" +
  "      timeout: Timeout\n" +
  "      disableLogicalDelete: Disable Logical Delete\n" +
  "      enableFilter: Enable Filter\n" +
  "      refreshBehavior: Refresh Behavior\n" +
  "      refreshBehavior_label: null\n" +
  "      colNameCamelCase: Column Name CamelCase\n" +
  "      args: Args\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      module: Module\n" +
  "      module.displayName: Module\n" +
  "      argsComponent: null\n" +
  "dict:\n" +
  "  label:\n" +
  "    dyn/app-status: App Status\n" +
  "    dyn/module-status: Module Status\n" +
  "    dyn/page-schema-type: Page Schema Type\n" +
  "    dyn/entity-store-type: Entity Store Type\n" +
  "    dyn/function-type: Function Type\n" +
  ""

///|
///文本常量 i18n_text_54
let i18n_text_54 : String = "\n" +
  "\"x:extends\": _nop-dyn.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_55
let i18n_text_55 : String = "entity:\n" +
  "  label:\n" +
  "    NopDynApp: 应用定义\n" +
  "    NopDynAppModule: 应用模块映射\n" +
  "    NopDynDomain: 数据域\n" +
  "    NopDynEntity: 动态实体\n" +
  "    NopDynEntityMeta: 实体元数据\n" +
  "    NopDynEntityRelation: 实体关联\n" +
  "    NopDynEntityRelationMeta: 实体关联属性定义\n" +
  "    NopDynFile: 模块文件\n" +
  "    NopDynFunctionMeta: 实体函数定义\n" +
  "    NopDynModule: 模块定义\n" +
  "    NopDynModuleDep: 模块依赖\n" +
  "    NopDynPage: 页面定义\n" +
  "    NopDynPatchFile: 补丁文件\n" +
  "    NopDynPropMeta: 属性元数据\n" +
  "    NopDynSql: SQL定义\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopDynApp:\n" +
  "      appId: 应用ID\n" +
  "      appName: 应用名\n" +
  "      appVersion: 应用版本\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      moduleMappings: null\n" +
  "      patchFiles: 补丁文件\n" +
  "      relatedModuleList: relatedModuleList\n" +
  "      relatedModuleList_ids: 应用模块\n" +
  "      relatedModuleList_label: relatedModuleList\n" +
  "      sortOrder: 排序\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynAppModule:\n" +
  "      app: 所属应用\n" +
  "      app.displayName: 所属应用\n" +
  "      appId: 应用ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      module: 关联模块\n" +
  "      module.displayName: 关联模块\n" +
  "      moduleId: 模块ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynDomain:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      domainId: 数据域ID\n" +
  "      domainName: 数据域名称\n" +
  "      module: 所属模块\n" +
  "      module.displayName: 所属模块\n" +
  "      moduleId: 模块ID\n" +
  "      precision: 长度\n" +
  "      remark: 备注\n" +
  "      scale: 小数位数\n" +
  "      stdDomainName: 标准域\n" +
  "      stdDomainName_label: 标准域\n" +
  "      stdSqlType: 标准SQL数据类型\n" +
  "      stdSqlType_label: 标准SQL数据类型\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynEntity:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      extFields: null\n" +
  "      nopBizState: 业务状态\n" +
  "      nopChildren: 子对象\n" +
  "      nopDateFld1: 日期字段1\n" +
  "      nopDateFld2: 日期字段2\n" +
  "      nopDecimalFld1: 浮点型字段1\n" +
  "      nopDecimalFld2: 浮点型字段2\n" +
  "      nopDeptId: 部门ID\n" +
  "      nopDisplayName: 显示名称\n" +
  "      nopFileFld1: 文件字段1\n" +
  "      nopFileFld1ComponentFileStatus: null\n" +
  "      nopFileFld2: 文件字段2\n" +
  "      nopFileFld2ComponentFileStatus: null\n" +
  "      nopFlowId: 工作流实例ID\n" +
  "      nopIntFld1: 整数型字段1\n" +
  "      nopIntFld2: 整数型字段2\n" +
  "      nopLongFld1: 长整型字段1\n" +
  "      nopLongFld2: 长整型字段2\n" +
  "      nopName: 名称\n" +
  "      nopObjType: 对象类型\n" +
  "      nopOwnerId: 拥有者ID\n" +
  "      nopOwnerName: 拥有者姓名\n" +
  "      nopParent: 父对象\n" +
  "      nopParent.nopDisplayName: 父对象\n" +
  "      nopParentId: 父ID\n" +
  "      nopSortOrder: 排序\n" +
  "      nopStatus: 业务状态码\n" +
  "      nopStringFld1: 字符串字段1\n" +
  "      nopStringFld2: 字符串字段2\n" +
  "      nopTimestampFld1: 时间戳字段1\n" +
  "      nopTimestampFld2: 时间戳字段2\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynEntityMeta:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      entityMetaId: 实体定义ID\n" +
  "      entityName: 实体名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      functionMetas: 函数定义\n" +
  "      isExternal: 是否外部实体\n" +
  "      mainPagePath: 测试页面\n" +
  "      module: 所属模块\n" +
  "      module.displayName: 所属模块\n" +
  "      moduleId: 模块ID\n" +
  "      propMetas: null\n" +
  "      querySpace: 查询空间\n" +
  "      relationMetasForEntity: 关联属性元数据\n" +
  "      relationMetasForRefEntity: 引用本实体的关联属性\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      storeType: 存储类型\n" +
  "      storeType_label: 存储类型\n" +
  "      tableName: 表名\n" +
  "      tagsText: 标签\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynEntityRelation:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      entityId1: 实体ID1\n" +
  "      entityId2: 实体ID2\n" +
  "      entityName1: 实体名称1\n" +
  "      entityName2: 实体名称2\n" +
  "      relationName: 关联名称\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynEntityRelationMeta:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      entityMeta: 实体元数据\n" +
  "      entityMeta.displayName: 实体元数据\n" +
  "      entityMetaId: 实体元数据\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      leftPropName: 左属性名\n" +
  "      middleEntityName: 中间表实体名\n" +
  "      middleTableName: 中间表表名\n" +
  "      refEntityMeta: 关联实体元数据\n" +
  "      refEntityMeta.displayName: 关联实体元数据\n" +
  "      refEntityMetaId: 关联实体\n" +
  "      refSetKeyProp: 集合内唯一标识\n" +
  "      refSetSort: 集合排序条件\n" +
  "      relMetaId: 关联定义ID\n" +
  "      relationDisplayName: 关联显示名\n" +
  "      relationName: 关联名\n" +
  "      relationType: 关联类型\n" +
  "      relationType_label: 关联类型\n" +
  "      remark: 备注\n" +
  "      rightPropName: 右属性名\n" +
  "      status: 状态\n" +
  "      tagsText: 标签\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynFile:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      fileId: 文件ID\n" +
  "      fileLength: 文件大小\n" +
  "      fileName: 文件名称\n" +
  "      filePath: 文件路径\n" +
  "      fileType: 文件类型\n" +
  "      module: 所属模块\n" +
  "      module.displayName: 所属模块\n" +
  "      moduleId: 模块ID\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynFunctionMeta:\n" +
  "      args: 参数定义\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      entityMeta: 所属模块\n" +
  "      entityMeta.displayName: 所属模块\n" +
  "      entityMetaId: 实体定义ID\n" +
  "      funcMeta: 函数元数据\n" +
  "      funcMetaComponent: null\n" +
  "      funcMetaId: 函数定义ID\n" +
  "      functionType: 函数类型\n" +
  "      functionType_label: 函数类型\n" +
  "      name: 函数名\n" +
  "      remark: 备注\n" +
  "      returnGqlType: GraphQL返回类型\n" +
  "      returnType: 返回类型\n" +
  "      scriptLang: 脚本语言\n" +
  "      scriptLang_label: 脚本语言\n" +
  "      source: 源码\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      tagsText: 标签\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynModule:\n" +
  "      appMappings: null\n" +
  "      baseModule: 基础模块\n" +
  "      baseModule.displayName: 基础模块\n" +
  "      baseModuleId: 基础模块ID\n" +
  "      basePackageName: Java包名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      derivedModules: 派生模块\n" +
  "      displayName: 显示名\n" +
  "      domains: 数据域定义\n" +
  "      entityMetas: 模块实体定义\n" +
  "      entityPackageName: 实体包名\n" +
  "      files: 模块文件\n" +
  "      importFile: 导入文件\n" +
  "      mavenGroupId: Maven组名\n" +
  "      moduleId: 模块ID\n" +
  "      moduleName: 模块名\n" +
  "      moduleVersion: 模块版本\n" +
  "      pages: 模块页面\n" +
  "      relatedAppList: relatedAppList\n" +
  "      relatedAppList_ids: relatedAppList\n" +
  "      relatedAppList_label: relatedAppList\n" +
  "      sqls: SQL语句\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynModuleDep:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      depModule: 基础模块\n" +
  "      depModule.displayName: 基础模块\n" +
  "      depModuleId: 被依赖模块ID\n" +
  "      module: 模块\n" +
  "      module.displayName: 模块\n" +
  "      moduleId: 模块ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynPage:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      module: 所属模块\n" +
  "      module.displayName: 所属模块\n" +
  "      moduleId: 模块ID\n" +
  "      pageContent: 页面内容\n" +
  "      pageContentComponent: null\n" +
  "      pageGroup: 页面分组\n" +
  "      pageId: 页面ID\n" +
  "      pageName: 页面名称\n" +
  "      pageSchemaType: 页面类型\n" +
  "      pageSchemaType_label: 页面类型\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynPatchFile:\n" +
  "      app: 所属应用\n" +
  "      app.displayName: 所属应用\n" +
  "      appId: App ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      fileId: 文件ID\n" +
  "      fileLength: 文件大小\n" +
  "      fileName: 文件名称\n" +
  "      filePath: 文件路径\n" +
  "      fileType: 文件类型\n" +
  "      module: 所属模块\n" +
  "      module.displayName: 所属模块\n" +
  "      moduleId: 模块ID\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynPropMeta:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      defaultValue: 缺省值\n" +
  "      dictName: 数据字典\n" +
  "      displayName: 显示名\n" +
  "      domain: 数据域\n" +
  "      domain.displayName: 数据域\n" +
  "      domainId: 数据域ID\n" +
  "      domainId_label: 数据域ID\n" +
  "      dynPropMapping: 动态字段映射\n" +
  "      entityMeta: 所属模块\n" +
  "      entityMeta.displayName: 所属模块\n" +
  "      entityMetaId: 实体定义ID\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      isMandatory: 是否非空\n" +
  "      precision: 长度\n" +
  "      propId: 属性编号\n" +
  "      propMetaId: 属性定义ID\n" +
  "      propName: 属性名\n" +
  "      remark: 备注\n" +
  "      scale: 小数位数\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      stdDomainName: 标准域\n" +
  "      stdDomainName_label: 标准域\n" +
  "      stdSqlType: 标准SQL数据类型\n" +
  "      stdSqlType_label: 标准SQL数据类型\n" +
  "      tagsText: 标签\n" +
  "      uiControl: 显示控件\n" +
  "      uiShow: 显示控制\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopDynSql:\n" +
  "      args: 参数列表\n" +
  "      argsComponent: null\n" +
  "      batchLoadSelection: 批量加载选择集\n" +
  "      cacheKeyExpr: 缓存键表达式\n" +
  "      cacheName: 缓存名称\n" +
  "      colNameCamelCase: 列名需要转换为驼峰\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      description: 描述\n" +
  "      disableLogicalDelete: 禁用逻辑删除\n" +
  "      displayName: 显示名称\n" +
  "      enableFilter: 启用数据权限\n" +
  "      fetchSize: 读取块大小\n" +
  "      module: 所属模块\n" +
  "      module.displayName: 所属模块\n" +
  "      moduleId: 模块ID\n" +
  "      name: SQL名称\n" +
  "      querySpace: 查询空间\n" +
  "      refreshBehavior: 实体刷新规则\n" +
  "      refreshBehavior_label: 实体刷新规则\n" +
  "      remark: 备注\n" +
  "      rowType: 行类型\n" +
  "      source: SQL文本\n" +
  "      sqlId: SQL ID\n" +
  "      sqlKind: 类型\n" +
  "      sqlKind_label: 类型\n" +
  "      sqlMethod: SQL方法\n" +
  "      sqlMethod_label: SQL方法\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      timeout: 超时时间\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  ""

///|
///文本常量 i18n_text_56
let i18n_text_56 : String = "\n" +
  "\"x:extends\": _nop-dyn.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_57
let i18n_text_57 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopDynApp:mutation:\n" +
  "      displayName: Modify App Definition\n" +
  "    FNPT:NopDynApp:query:\n" +
  "      displayName: Query App Definition\n" +
  "    FNPT:NopDynDomain:mutation:\n" +
  "      displayName: Modify Domain\n" +
  "    FNPT:NopDynDomain:query:\n" +
  "      displayName: Query Domain\n" +
  "    FNPT:NopDynEntity:mutation:\n" +
  "      displayName: Modify Dynamic Entity\n" +
  "    FNPT:NopDynEntity:query:\n" +
  "      displayName: Query Dynamic Entity\n" +
  "    FNPT:NopDynEntityMeta:mutation:\n" +
  "      displayName: Modify Entity Meta\n" +
  "    FNPT:NopDynEntityMeta:query:\n" +
  "      displayName: Query Entity Meta\n" +
  "    FNPT:NopDynEntityRelation:mutation:\n" +
  "      displayName: Modify Entity Relation\n" +
  "    FNPT:NopDynEntityRelation:query:\n" +
  "      displayName: Query Entity Relation\n" +
  "    FNPT:NopDynEntityRelationMeta:mutation:\n" +
  "      displayName: Modify Entity Relation Meta\n" +
  "    FNPT:NopDynEntityRelationMeta:query:\n" +
  "      displayName: Query Entity Relation Meta\n" +
  "    FNPT:NopDynFile:mutation:\n" +
  "      displayName: Modify Module File\n" +
  "    FNPT:NopDynFile:query:\n" +
  "      displayName: Query Module File\n" +
  "    FNPT:NopDynFunctionMeta:mutation:\n" +
  "      displayName: Modify Function Meta\n" +
  "    FNPT:NopDynFunctionMeta:query:\n" +
  "      displayName: Query Function Meta\n" +
  "    FNPT:NopDynModule:mutation:\n" +
  "      displayName: Modify Module Definition\n" +
  "    FNPT:NopDynModule:query:\n" +
  "      displayName: Query Module Definition\n" +
  "    FNPT:NopDynPage:mutation:\n" +
  "      displayName: Modify Page Definition\n" +
  "    FNPT:NopDynPage:query:\n" +
  "      displayName: Query Page Definition\n" +
  "    FNPT:NopDynPatchFile:mutation:\n" +
  "      displayName: Modify Patch File\n" +
  "    FNPT:NopDynPatchFile:query:\n" +
  "      displayName: Query Patch File\n" +
  "    FNPT:NopDynPropMeta:mutation:\n" +
  "      displayName: Modify Property Meta\n" +
  "    FNPT:NopDynPropMeta:query:\n" +
  "      displayName: Query Property Meta\n" +
  "    FNPT:NopDynSql:mutation:\n" +
  "      displayName: Modify Module SQL\n" +
  "    FNPT:NopDynSql:query:\n" +
  "      displayName: Query Module SQL\n" +
  "    NopDynApp-main:\n" +
  "      displayName: App Definition\n" +
  "    NopDynDomain-main:\n" +
  "      displayName: Domain\n" +
  "    NopDynEntity-main:\n" +
  "      displayName: Dynamic Entity\n" +
  "    NopDynEntityMeta-main:\n" +
  "      displayName: Entity Meta\n" +
  "    NopDynEntityRelation-main:\n" +
  "      displayName: Entity Relation\n" +
  "    NopDynEntityRelationMeta-main:\n" +
  "      displayName: Entity Relation Meta\n" +
  "    NopDynFile-main:\n" +
  "      displayName: Module File\n" +
  "    NopDynFunctionMeta-main:\n" +
  "      displayName: Function Meta\n" +
  "    NopDynModule-main:\n" +
  "      displayName: Module Definition\n" +
  "    NopDynPage-main:\n" +
  "      displayName: Page Definition\n" +
  "    NopDynPatchFile-main:\n" +
  "      displayName: Patch File\n" +
  "    NopDynPropMeta-main:\n" +
  "      displayName: Property Meta\n" +
  "    NopDynSql-main:\n" +
  "      displayName: Module SQL\n" +
  "    test-orm-nop-dyn:\n" +
  "      displayName: Test nop-dyn\n" +
  ""

///|
///文本常量 i18n_text_58
let i18n_text_58 : String = "\n" +
  "\"x:extends\": _nop-dyn-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_59
let i18n_text_59 : String = "entity:\n" +
  "  label:\n" +
  "    NopFileRecord: File Record\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopFileRecord:\n" +
  "      fileId: File ID\n" +
  "      fileName: File Name\n" +
  "      filePath: File Path\n" +
  "      fileExt: File Ext\n" +
  "      mimeType: Mime Type\n" +
  "      fileLength: File Length\n" +
  "      fileLastModified: Last Modified\n" +
  "      bizObjName: BizObjName\n" +
  "      bizObjId: BizObjId\n" +
  "      fieldName: Field Name\n" +
  "      fileHash: File Hash\n" +
  "      originFileId: Original File ID\n" +
  "      isPublic: Is Public\n" +
  "      delFlag: Deleted\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      remark: Remark\n" +
  ""

///|
///文本常量 i18n_text_60
let i18n_text_60 : String = "\n" +
  "\"x:extends\": _nop-file.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_61
let i18n_text_61 : String = "entity:\n" +
  "  label:\n" +
  "    NopFileRecord: 文件记录\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopFileRecord:\n" +
  "      bizObjId: 对象ID\n" +
  "      bizObjName: 对象名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      fieldName: 字段名\n" +
  "      fileExt: 扩展名\n" +
  "      fileHash: 文件摘要\n" +
  "      fileId: 文件ID\n" +
  "      fileLastModified: 文件修改时间\n" +
  "      fileLength: 文件长度\n" +
  "      fileName: 文件名\n" +
  "      filePath: 文件路径\n" +
  "      isPublic: 是否允许公开访问\n" +
  "      mimeType: 内容类型\n" +
  "      originFileId: 原始文件ID\n" +
  "      remark: 备注\n" +
  ""

///|
///文本常量 i18n_text_62
let i18n_text_62 : String = "\n" +
  "\"x:extends\": _nop-file.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_63
let i18n_text_63 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopFileRecord:mutation:\n" +
  "      displayName: Modify File Record\n" +
  "    FNPT:NopFileRecord:query:\n" +
  "      displayName: Query File Record\n" +
  "    NopFileRecord-main:\n" +
  "      displayName: File Record\n" +
  "    test-orm-nop-file:\n" +
  "      displayName: Test nop-file\n" +
  ""

///|
///文本常量 i18n_text_64
let i18n_text_64 : String = "\n" +
  "\"x:extends\": _nop-file-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_65
let i18n_text_65 : String = "common:\n" +
  "  view: View\n" +
  "  copy: Copy\n" +
  "  add: Save\n" +
  "  update: Update\n" +
  "  edit: Edit\n" +
  "  delete: Delete\n" +
  "  batchDelete: Delete\n" +
  "  search: Search\n" +
  "  query: Query\n" +
  "  queryCondition: Query Condition\n" +
  "  copyForNew: Copy For New\n" +
  "  submit: Submit\n" +
  "  reset: Reset\n" +
  "  operation: Operation\n" +
  "  index: Index\n" +
  "  cancel: Cancel\n" +
  "  confirm: Confirm\n" +
  "  confirmDelete: Confirm Deleted?\n" +
  "  confirmBatchDelete: Confirm Delete Selected?\n" +
  "  refreshCache: Refresh Cache\n" +
  "  more: More\n" +
  "  yes: \"Yes\"\n" +
  "  no: \"No\"\n" +
  "  executeSucceed: Execute Succeed\n" +
  "  executeFailed: Execute Failed\n" +
  "  addChild: Add Child\n" +
  "  confirmCascadeDelete: Confirm Delete This Record And All Of Its Children?\n" +
  "  treeView: Tree View\n" +
  "  listView: List View\n" +
  "  recoverDeleted: Recover Deleted\n" +
  "  confirmRecoverDeleted: Confirm Recover Deleted Record?\n" +
  "  resetUserPassword: Reset Password\n" +
  "  enableUser: Enable User\n" +
  "  disableUser: Disable User\n" +
  "  confirmDisableUser: Confirm Disable User?\n" +
  "  confirmEnableUser: Confirm Enable User?\n" +
  "  confirmPublish: Confirm Publish?\n" +
  "  confirmUnpublish: Confirm Unpublish?\n" +
  "  confirmCopyForNew: Confirm Copy Current Record?\n" +
  "  user: User\n" +
  "  authorization: Authorization\n" +
  "  selectUser: Select User\n" +
  "  oldPassword: Old Password\n" +
  "  newPassword: New Password\n" +
  "  repeatPassword: Repeat Password\n" +
  "  passwordNotMatch: The two passwords do not match\n" +
  "  changePassword: Change Password\n" +
  "  publish: Publish\n" +
  "  unpublish: Unpublish\n" +
  "  design: Design\n" +
  "  flowDesigner: Flow Designer"

///|
///文本常量 i18n_text_66
let i18n_text_66 : String = "common:\n" +
  "  view: 查看\n" +
  "  copy: 复制\n" +
  "  add: 新增\n" +
  "  update: 修改\n" +
  "  edit: 编辑\n" +
  "  delete: 删除\n" +
  "  batchDelete: 批量删除\n" +
  "  query: 查询\n" +
  "  search: 搜索\n" +
  "  queryCondition: 条件查询\n" +
  "  copyForNew: 复制新建\n" +
  "  submit: 提交\n" +
  "  reset: 重置\n" +
  "  operation: 操作\n" +
  "  index: 序号\n" +
  "  cancel: 取消\n" +
  "  confirm: 确定\n" +
  "  confirmDelete: 确认删除吗？\n" +
  "  confirmBatchDelete: 确认删除选中的记录吗？\n" +
  "  refreshCache: 刷新缓存\n" +
  "  more: 更多\n" +
  "  yes: 是\n" +
  "  no: 否\n" +
  "  executeSucceed: 执行成功\n" +
  "  executeFailed: 执行失败\n" +
  "  addChild: 添加下级\n" +
  "  confirmCascadeDelete: 确认删除选中记录以及它所有的下级子记录吗？\n" +
  "  treeView: 树形视图\n" +
  "  listView: 列表视图\n" +
  "  recoverDeleted: 恢复已删除记录\n" +
  "  confirmRecoverDeleted: 确认恢复已删除的记录吗？\n" +
  "  resetUserPassword: 重置密码\n" +
  "  enableUser: 启用用户\n" +
  "  disableUser: 禁用用户\n" +
  "  confirmDisableUser: 确认禁用用户吗？\n" +
  "  confirmEnableUser: 确认启用用户吗？\n" +
  "  confirmPublish: 确认发布吗？\n" +
  "  confirmUnpublish: 确认取消发布吗？\n" +
  "  confirmCopyForNew: 确认复制当前记录吗？\n" +
  "  user: 用户\n" +
  "  authorization: 授权\n" +
  "  selectUser: 选择用户\n" +
  "  oldPassword: 旧密码\n" +
  "  newPassword: 新密码\n" +
  "  repeatPassword: 重复密码\n" +
  "  passwordNotMatch: 两次输入的密码不一致\n" +
  "  changePassword: 修改密码\n" +
  "  publish: 发布\n" +
  "  unpublish: 取消发布\n" +
  "  design: 设计\n" +
  "  flowDesigner: 流程设计器"

///|
///文本常量 i18n_text_67
let i18n_text_67 : String = "entity:\n" +
  "  label:\n" +
  "    NopJobFire: Job Fire\n" +
  "    NopJobSchedule: Job Schedule\n" +
  "    NopJobTask: Job Task\n" +
  "    NopJobTaskLog: Job Task Log\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopJobFire:\n" +
  "      jobFireId: Job Fire Id\n" +
  "      fireStatus: Fire Status\n" +
  "      fireStatus_label: null\n" +
  "      plannerInstanceId: Planner Instance Id\n" +
  "      dispatchInstanceId: Dispatch Instance Id\n" +
  "      startTime: Start Time\n" +
  "      endTime: End Time\n" +
  "      durationMs: Duration Ms\n" +
  "      errorCode: Error Code\n" +
  "      errorMessage: Error Message\n" +
  "      triggerSource: Trigger Source\n" +
  "      triggerSource_label: null\n" +
  "      scheduledFireTime: Scheduled Fire Time\n" +
  "      triggeredBy: Triggered By\n" +
  "      retryPolicyId: Retry Policy Id\n" +
  "      partitionIndex: Partition Index\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      sourceFireId: Source Fire Id\n" +
  "      dispatchMode: Dispatch Mode\n" +
  "      dispatchMode_label: null\n" +
  "      jobSchedule: Job Schedule\n" +
  "      jobSchedule.displayName: Job Schedule\n" +
  "      jobParamsSnapshotComponent: null\n" +
  "      jobScheduleId: Job Schedule Id\n" +
  "      namespaceId: Namespace Id\n" +
  "      groupId: Group Id\n" +
  "      jobName: Job Name\n" +
  "      jobParamsSnapshot: Job Params Snapshot\n" +
  "      executorKind: Executor Kind\n" +
  "      executorKind_label: null\n" +
  "    NopJobSchedule:\n" +
  "      jobScheduleId: Job Schedule Id\n" +
  "      namespaceId: Namespace Id\n" +
  "      groupId: Group Id\n" +
  "      jobName: Job Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      scheduleStatus: Schedule Status\n" +
  "      scheduleStatus_label: null\n" +
  "      executorKind: Executor Kind\n" +
  "      executorKind_label: null\n" +
  "      jobParams: Job Params\n" +
  "      triggerType: Trigger Type\n" +
  "      triggerType_label: null\n" +
  "      cronExpr: Cron Expr\n" +
  "      repeatIntervalMs: Repeat Interval Ms\n" +
  "      maxExecutionCount: Max Execution Count\n" +
  "      minScheduleTime: Min Schedule Time\n" +
  "      maxScheduleTime: Max Schedule Time\n" +
  "      misfireThresholdMs: Misfire Threshold Ms\n" +
  "      useDefaultCalendar: Use Default Calendar\n" +
  "      pauseCalendarSpec: Pause Calendar Spec\n" +
  "      blockStrategy: Block Strategy\n" +
  "      blockStrategy_label: null\n" +
  "      timeoutSeconds: Timeout Seconds\n" +
  "      retryPolicyId: Retry Policy Id\n" +
  "      partitionIndex: Partition Index\n" +
  "      fireCount: Fire Count\n" +
  "      activeFireCount: Active Fire Count\n" +
  "      lastFireTime: Last Fire Time\n" +
  "      lastEndTime: Last End Time\n" +
  "      nextFireTime: Next Fire Time\n" +
  "      lastFireStatus: Last Fire Status\n" +
  "      lastFireStatus_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      lastDurationMs: Last Duration Ms\n" +
  "      totalFireCount: Total Fire Count\n" +
  "      successFireCount: Success Fire Count\n" +
  "      failFireCount: Fail Fire Count\n" +
  "      taskCostCpu: Task Cost Cpu(Millicore)\n" +
  "      taskCostMemory: Task Cost Memory(MB)\n" +
  "      dispatchMode: Dispatch Mode\n" +
  "      dispatchMode_label: null\n" +
  "      partitionCount: Partition Count\n" +
  "      priority: Priority\n" +
  "      repeatAnchorEvery: Repeat Anchor Every\n" +
  "      repeatAnchorUnit: Repeat Anchor Unit\n" +
  "      repeatAnchorUnit_label: null\n" +
  "      repeatAnchorDate: Repeat Anchor Date\n" +
  "      jobParamsComponent: null\n" +
  "      pauseCalendarSpecComponent: null\n" +
  "    NopJobTask:\n" +
  "      jobTaskId: Job Task Id\n" +
  "      jobFireId: Job Fire Id\n" +
  "      shardingIndex: Sharding Index\n" +
  "      shardingTotal: Sharding Total\n" +
  "      costCpu: Cost Cpu(Millicore)\n" +
  "      costMemory: Cost Memory(MB)\n" +
  "      partitionRange: Partition Range\n" +
  "      priority: Priority\n" +
  "      jobFire: Job Fire\n" +
  "      taskPayloadComponent: null\n" +
  "      resultPayloadComponent: null\n" +
  "      taskStatus: Task Status\n" +
  "      taskStatus_label: null\n" +
  "      workerInstanceId: Worker Instance Id\n" +
  "      startTime: Start Time\n" +
  "      endTime: End Time\n" +
  "      durationMs: Duration Ms\n" +
  "      resultPayload: Result Payload\n" +
  "      errorCode: Error Code\n" +
  "      errorMessage: Error Message\n" +
  "      taskPayload: Task Payload\n" +
  "      taskNo: Task No\n" +
  "      partitionIndex: Partition Index\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      targetHost: Target Host\n" +
  "    NopJobTaskLog:\n" +
  "      jobTaskLogId: Job Task Log Id\n" +
  "      jobTaskId: Job Task Id\n" +
  "      jobFireId: Job Fire Id\n" +
  "      jobScheduleId: Job Schedule Id\n" +
  "      jobName: Job Name\n" +
  "      groupId: Group Id\n" +
  "      logTime: Log Time\n" +
  "      logLevel: Log Level\n" +
  "      logLevel_label: null\n" +
  "      logMessage: Log Message\n" +
  "      logPayload: Log Payload\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      logPayloadComponent: null\n" +
  "dict:\n" +
  "  label:\n" +
  "    job/schedule-status: Schedule Status\n" +
  "    job/fire-status: Fire Status\n" +
  "    job/task-status: Task Status\n" +
  "    job/trigger-source: Trigger Source\n" +
  "    job/executor-kind: Executor Kind\n" +
  "    job/block-strategy: Block Strategy\n" +
  "    job/trigger-type: Trigger Type\n" +
  "    job/repeat-anchor-unit: Repeat Anchor Unit\n" +
  "dict.option.label:\n" +
  "  job/task-status:\n" +
  "    '15': Suspicious\n" +
  "  job/executor-kind:\n" +
  "    test: Test Executor\n" +
  "    rpc: RPC Executor\n" +
  "    rpcPoll: RPC Poll Executor\n" +
  "  job/repeat-anchor-unit:\n" +
  "    day: Day\n" +
  "    week: Week\n" +
  ""

///|
///文本常量 i18n_text_68
let i18n_text_68 : String = "\n" +
  "\"x:extends\": _nop-job.i18n.yaml\n" +
  "\n" +
  "common:\n" +
  "  viewSchedule: View Schedule\n" +
  "  viewFire: View Fire\n" +
  "  parentFire: Parent Fire\n" +
  "  runtimeSummary: Runtime Summary\n" +
  "  overview: Overview\n" +
  "  relatedFires: Related Fires\n" +
  "  relatedTasks: Related Tasks\n" +
  "  viewFires: View Fires\n" +
  "  viewTasks: View Tasks\n" +
  "  triggerNow: Trigger Now\n" +
  "  confirmTriggerNow: Confirm Trigger Now?\n" +
  "  enableSchedule: Enable Schedule\n" +
  "  confirmEnableSchedule: Confirm Enable Schedule?\n" +
  "  disableSchedule: Disable Schedule\n" +
  "  confirmDisableSchedule: Confirm Disable Schedule?\n" +
  "  pauseSchedule: Pause Schedule\n" +
  "  confirmPauseSchedule: Confirm Pause Schedule?\n" +
  "  resumeSchedule: Resume Schedule\n" +
  "  confirmResumeSchedule: Confirm Resume Schedule?\n" +
  "  archiveSchedule: Archive Schedule\n" +
  "  confirmArchiveSchedule: Confirm Archive Schedule?\n" +
  "  cancelFire: Cancel Fire\n" +
  "  confirmCancelFire: Confirm Cancel Fire?\n" +
  "  rerunFire: Rerun Fire\n" +
  "  confirmRerunFire: Confirm Rerun Fire?\n" +
  ""

///|
///文本常量 i18n_text_69
let i18n_text_69 : String = "entity:\n" +
  "  label:\n" +
  "    NopJobFire: 触发批次\n" +
  "    NopJobSchedule: 调度定义\n" +
  "    NopJobTask: 执行任务\n" +
  "    NopJobTaskLog: 执行日志\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopJobFire:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dispatchInstanceId: 分发节点ID\n" +
  "      dispatchMode: 派发模式\n" +
  "      dispatchMode_label: 派发模式\n" +
  "      durationMs: 执行时长(毫秒)\n" +
  "      endTime: 结束时间\n" +
  "      errorCode: 错误码\n" +
  "      errorMessage: 错误消息\n" +
  "      executorKind: 执行器类型\n" +
  "      executorKind_label: 执行器类型\n" +
  "      fireStatus: 批次状态\n" +
  "      fireStatus_label: 批次状态\n" +
  "      groupId: 分组\n" +
  "      jobFireId: 触发批次ID\n" +
  "      jobName: 作业名\n" +
  "      jobParamsSnapshot: 参数快照\n" +
  "      jobParamsSnapshotComponent: null\n" +
  "      jobSchedule: 调度定义\n" +
  "      jobSchedule.displayName: 调度定义\n" +
  "      jobScheduleId: 调度ID\n" +
  "      namespaceId: 命名空间\n" +
  "      partitionIndex: 分区索引\n" +
  "      plannerInstanceId: 计划节点ID\n" +
  "      remark: 备注\n" +
  "      retryPolicyId: 重试策略ID\n" +
  "      scheduledFireTime: 计划触发时间\n" +
  "      sourceFireId: 源触发批次ID\n" +
  "      startTime: 开始时间\n" +
  "      triggerSource: 触发来源\n" +
  "      triggerSource_label: 触发来源\n" +
  "      triggeredBy: 触发人\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopJobSchedule:\n" +
  "      activeFireCount: 活跃触发数\n" +
  "      blockStrategy: 阻塞策略\n" +
  "      blockStrategy_label: 阻塞策略\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      cronExpr: CRON表达式\n" +
  "      description: 描述\n" +
  "      dispatchMode: 派发模式\n" +
  "      dispatchMode_label: 派发模式\n" +
  "      displayName: 显示名\n" +
  "      executorKind: 执行器类型\n" +
  "      executorKind_label: 执行器类型\n" +
  "      failFireCount: 失败触发次数\n" +
  "      fireCount: 已触发次数\n" +
  "      groupId: 分组\n" +
  "      jobName: 作业名\n" +
  "      jobParams: 任务参数\n" +
  "      jobParamsComponent: null\n" +
  "      jobScheduleId: 调度ID\n" +
  "      lastDurationMs: 上次执行耗时(毫秒)\n" +
  "      lastEndTime: 上次结束时间\n" +
  "      lastFireStatus: 上次触发状态\n" +
  "      lastFireStatus_label: 上次触发状态\n" +
  "      lastFireTime: 上次触发时间\n" +
  "      maxExecutionCount: 最大执行次数\n" +
  "      maxScheduleTime: 最晚调度时间\n" +
  "      minScheduleTime: 最早调度时间\n" +
  "      misfireThresholdMs: Misfire阈值(毫秒)\n" +
  "      namespaceId: 命名空间\n" +
  "      nextFireTime: 下次触发时间\n" +
  "      partitionCount: 分片数量\n" +
  "      partitionIndex: 分区索引\n" +
  "      pauseCalendarSpec: 暂停日历配置\n" +
  "      pauseCalendarSpecComponent: null\n" +
  "      priority: 优先级\n" +
  "      remark: 备注\n" +
  "      repeatAnchorDate: 锚点日期\n" +
  "      repeatAnchorEvery: 锚点周期\n" +
  "      repeatAnchorUnit: 锚点周期单位\n" +
  "      repeatAnchorUnit_label: 锚点周期单位\n" +
  "      repeatIntervalMs: 重复间隔(毫秒)\n" +
  "      retryPolicyId: 重试策略ID\n" +
  "      scheduleStatus: 调度状态\n" +
  "      scheduleStatus_label: 调度状态\n" +
  "      successFireCount: 成功触发次数\n" +
  "      taskCostCpu: 任务CPU开销(毫核)\n" +
  "      taskCostMemory: 任务内存开销(MB)\n" +
  "      timeoutSeconds: 超时时间(秒)\n" +
  "      totalFireCount: 总触发次数\n" +
  "      triggerType: 触发器类型\n" +
  "      triggerType_label: 触发器类型\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      useDefaultCalendar: 使用默认日历\n" +
  "      version: 数据版本\n" +
  "    NopJobTask:\n" +
  "      costCpu: CPU开销(毫核)\n" +
  "      costMemory: 内存开销(MB)\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      durationMs: 执行时长(毫秒)\n" +
  "      endTime: 结束时间\n" +
  "      errorCode: 错误码\n" +
  "      errorMessage: 错误消息\n" +
  "      jobFire: 触发批次\n" +
  "      jobFireId: 批次ID\n" +
  "      jobTaskId: 任务ID\n" +
  "      partitionIndex: 分区索引\n" +
  "      partitionRange: 分片范围\n" +
  "      priority: 优先级\n" +
  "      remark: 备注\n" +
  "      resultPayload: 执行结果\n" +
  "      resultPayloadComponent: null\n" +
  "      shardingIndex: 分片索引\n" +
  "      shardingTotal: 总分片数\n" +
  "      startTime: 开始时间\n" +
  "      targetHost: 目标节点地址\n" +
  "      taskNo: 任务序号\n" +
  "      taskPayload: 投递参数\n" +
  "      taskPayloadComponent: null\n" +
  "      taskStatus: 任务状态\n" +
  "      taskStatus_label: 任务状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      workerInstanceId: 执行节点ID\n" +
  "    NopJobTaskLog:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      groupId: 分组\n" +
  "      jobFireId: 批次ID\n" +
  "      jobName: 作业名\n" +
  "      jobScheduleId: 调度ID\n" +
  "      jobTaskId: 任务ID\n" +
  "      jobTaskLogId: 日志ID\n" +
  "      logLevel: 日志级别\n" +
  "      logLevel_label: 日志级别\n" +
  "      logMessage: 日志内容\n" +
  "      logPayload: 日志扩展信息\n" +
  "      logPayloadComponent: null\n" +
  "      logTime: 日志时间\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  ""

///|
///文本常量 i18n_text_70
let i18n_text_70 : String = "\n" +
  "\"x:extends\": _nop-job.i18n.yaml\n" +
  "common:\n" +
  "  viewSchedule: 查看所属调度\n" +
  "  viewFire: 查看所属触发批次\n" +
  "  parentFire: 所属触发批次\n" +
  "  runtimeSummary: 运行态摘要\n" +
  "  overview: 概览\n" +
  "  relatedFires: 关联触发批次\n" +
  "  relatedTasks: 关联执行任务\n" +
  "  viewFires: 查看触发批次\n" +
  "  viewTasks: 查看执行任务\n" +
  "  triggerNow: 立即触发\n" +
  "  confirmTriggerNow: 确认立即触发吗？\n" +
  "  enableSchedule: 启用调度\n" +
  "  confirmEnableSchedule: 确认启用调度吗？\n" +
  "  disableSchedule: 禁用调度\n" +
  "  confirmDisableSchedule: 确认禁用调度吗？\n" +
  "  pauseSchedule: 暂停调度\n" +
  "  confirmPauseSchedule: 确认暂停调度吗？\n" +
  "  resumeSchedule: 恢复调度\n" +
  "  confirmResumeSchedule: 确认恢复调度吗？\n" +
  "  archiveSchedule: 归档调度\n" +
  "  confirmArchiveSchedule: 确认归档调度吗？\n" +
  "  cancelFire: 取消触发\n" +
  "  confirmCancelFire: 确认取消触发吗？\n" +
  "  rerunFire: 重跑触发\n" +
  "  confirmRerunFire: 确认重跑触发吗？\n" +
  ""

///|
///文本常量 i18n_text_71
let i18n_text_71 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopJobFire:cancelFire:\n" +
  "      displayName: Cancel Trigger\n" +
  "    FNPT:NopJobFire:mutation:\n" +
  "      displayName: Modify Job Fire\n" +
  "    FNPT:NopJobFire:query:\n" +
  "      displayName: Query Trigger Batch\n" +
  "    FNPT:NopJobFire:rerunFire:\n" +
  "      displayName: Rerun Trigger\n" +
  "    FNPT:NopJobSchedule:archiveSchedule:\n" +
  "      displayName: Archive Schedule\n" +
  "    FNPT:NopJobSchedule:disableSchedule:\n" +
  "      displayName: Disable Schedule\n" +
  "    FNPT:NopJobSchedule:enableSchedule:\n" +
  "      displayName: Enable Schedule\n" +
  "    FNPT:NopJobSchedule:mutation:\n" +
  "      displayName: Modify Schedule Definition\n" +
  "    FNPT:NopJobSchedule:pauseSchedule:\n" +
  "      displayName: Pause Schedule\n" +
  "    FNPT:NopJobSchedule:query:\n" +
  "      displayName: Query Schedule Definition\n" +
  "    FNPT:NopJobSchedule:resumeSchedule:\n" +
  "      displayName: Resume Schedule\n" +
  "    FNPT:NopJobSchedule:triggerNow:\n" +
  "      displayName: Trigger Now\n" +
  "    FNPT:NopJobTask:mutation:\n" +
  "      displayName: Modify Job Task\n" +
  "    FNPT:NopJobTask:query:\n" +
  "      displayName: Query Execution Task\n" +
  "    FNPT:NopJobTaskLog:mutation:\n" +
  "      displayName: Modify Job Task Log\n" +
  "    FNPT:NopJobTaskLog:query:\n" +
  "      displayName: Query Job Task Log\n" +
  "    NopJobFire-main:\n" +
  "      displayName: Trigger Batch\n" +
  "    NopJobSchedule-main:\n" +
  "      displayName: Schedule Definition\n" +
  "    NopJobTask-main:\n" +
  "      displayName: Execution Task\n" +
  "    NopJobTaskLog-main:\n" +
  "      displayName: Job Task Log\n" +
  "    test-orm-nop-job:\n" +
  "      displayName: Test nop-job\n" +
  ""

///|
///文本常量 i18n_text_72
let i18n_text_72 : String = "\n" +
  "\"x:extends\": _nop-job-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_73
let i18n_text_73 : String = "dict:\n" +
  "  label:\n" +
  "    core/active-status: Active Status\n" +
  "    core/bool-flag: Bool Flag\n" +
  "    core/entity-relation-type: Entity Relation Type\n" +
  "\n" +
  "dict.option.label:\n" +
  "  core/active-status:\n" +
  "    1: Active\n" +
  "    0: Disabled\n" +
  "\n" +
  "  core/bool-flag:\n" +
  "    0: \"No\"\n" +
  "    1: \"Yes\"\n" +
  "\n" +
  "  core/entity-relation-type:\n" +
  "    to-many: To Many\n" +
  "    to-one: To One"

///|
///文本常量 i18n_text_74
let i18n_text_74 : String = "dict.option.test.my:\n" +
  "  1: Item1\n" +
  "  2: Item2"

///|
///文本常量 i18n_text_75
let i18n_text_75 : String = "entity:\n" +
  "  label:\n" +
  "    NopMetaBusinessDomain: Meta Business Domain\n" +
  "    NopMetaCatalog: Meta Catalog\n" +
  "    NopMetaClassification: Meta Classification\n" +
  "    NopMetaDataContract: Meta Data Contract\n" +
  "    NopMetaDataProduct: Meta Data Product\n" +
  "    NopMetaDataSource: Meta Datasource\n" +
  "    NopMetaDict: Meta Dict\n" +
  "    NopMetaDictItem: Meta Dict Item\n" +
  "    NopMetaDomain: Meta Domain\n" +
  "    NopMetaEntity: Meta Entity\n" +
  "    NopMetaEntityDimension: Meta Entity Dimension\n" +
  "    NopMetaEntityField: Meta Entity Field\n" +
  "    NopMetaEntityFilter: Meta Entity Filter\n" +
  "    NopMetaEntityIndex: Meta Entity Index\n" +
  "    NopMetaEntityJoin: Meta Entity Join\n" +
  "    NopMetaEntityMeasure: Meta Entity Measure\n" +
  "    NopMetaEntityMethod: Meta Entity Method\n" +
  "    NopMetaEntityRelation: Meta Entity Relation\n" +
  "    NopMetaEntityUniqueKey: Meta Entity Unique Key\n" +
  "    NopMetaGlossary: Meta Glossary\n" +
  "    NopMetaGlossaryTerm: Meta Glossary Term\n" +
  "    NopMetaLineageEdge: Meta Lineage Edge\n" +
  "    NopMetaManifest: Meta Manifest\n" +
  "    NopMetaMethodArg: Meta Method Arg\n" +
  "    NopMetaModelChangedEvent: Meta Model Changed Event\n" +
  "    NopMetaModule: Meta Module\n" +
  "    NopMetaOrmModel: Meta ORM Model\n" +
  "    NopMetaPipeline: Meta Pipeline\n" +
  "    NopMetaProfilingResult: Meta Profiling Result\n" +
  "    NopMetaProfilingRule: Meta Profiling Rule\n" +
  "    NopMetaQualityCheckpoint: Meta Quality Checkpoint\n" +
  "    NopMetaQualityResult: Meta Quality Result\n" +
  "    NopMetaQualityRule: Meta Quality Rule\n" +
  "    NopMetaQualityScore: Meta Quality Score\n" +
  "    NopMetaReconciliationConfig: Meta Reconciliation Config\n" +
  "    NopMetaReconciliationEntity: Meta Reconciliation Entity\n" +
  "    NopMetaReconciliationResult: Meta Reconciliation Result\n" +
  "    NopMetaSemanticType: Meta Semantic Type\n" +
  "    NopMetaTag: Meta Tag\n" +
  "    NopMetaTagLabel: Meta Tag Label\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopMetaBusinessDomain:\n" +
  "      businessDomainId: Business Domain Id\n" +
  "      parentDomainId: Parent Domain Id\n" +
  "      name: Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      domainType: Domain Type\n" +
  "      domainType_label: null\n" +
  "      experts: Experts\n" +
  "      owners: Owners\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      parentDomain: Parent Domain\n" +
  "      parentDomain.displayName: Parent Domain\n" +
  "      childDomains: Child Domains\n" +
  "      dataProducts: Data Products\n" +
  "      expertsComponent: null\n" +
  "      ownersComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaCatalog:\n" +
  "      metaCatalogId: Meta Catalog Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      rowCount: Row Count\n" +
  "      sizeBytes: Size Bytes\n" +
  "      indexCount: Index Count\n" +
  "      partitionCount: Partition Count\n" +
  "      lastModified: Last Modified\n" +
  "      details: Details\n" +
  "      collectedAt: Collected At\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      detailsComponent: null\n" +
  "    NopMetaClassification:\n" +
  "      classificationId: Classification Id\n" +
  "      name: Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      mutuallyExclusive: Mutually Exclusive\n" +
  "      provider: Provider\n" +
  "      provider_label: null\n" +
  "      disabled: Disabled\n" +
  "      autoClassificationConfig: Auto Classification Config\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      tags: Tags\n" +
  "      autoClassificationConfigComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaDataContract:\n" +
  "      contractId: Contract Id\n" +
  "      contractName: Contract Name\n" +
  "      displayName: Display Name\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      ownerUserId: Owner User Id\n" +
  "      schema: Schema\n" +
  "      sla: Sla\n" +
  "      qualityExpectations: Quality Expectations\n" +
  "      security: Security\n" +
  "      latestResult: Latest Result\n" +
  "      tagSet: Tag Set\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      approveStatus: Approve Status\n" +
  "      approveStatus_label: null\n" +
  "      approvedBy: Approved By\n" +
  "      approvedAt: Approved At\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      schemaComponent: null\n" +
  "      slaComponent: null\n" +
  "      qualityExpectationsComponent: null\n" +
  "      securityComponent: null\n" +
  "      latestResultComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaDataProduct:\n" +
  "      dataProductId: Data Product Id\n" +
  "      businessDomainId: Business Domain Id\n" +
  "      name: Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      lifecycleStage: Lifecycle Stage\n" +
  "      lifecycleStage_label: null\n" +
  "      dataProductType: Data Product Type\n" +
  "      dataProductType_label: null\n" +
  "      visibility: Visibility\n" +
  "      visibility_label: null\n" +
  "      portfolioPriority: Portfolio Priority\n" +
  "      portfolioPriority_label: null\n" +
  "      sla: SLA\n" +
  "      consumesFrom: Consumes From\n" +
  "      providesTo: Provides To\n" +
  "      experts: Experts\n" +
  "      assets: Assets\n" +
  "      ports: Ports\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      businessDomain: Business Domain\n" +
  "      businessDomain.displayName: Business Domain\n" +
  "      slaComponent: null\n" +
  "      consumesFromComponent: null\n" +
  "      providesToComponent: null\n" +
  "      expertsComponent: null\n" +
  "      assetsComponent: null\n" +
  "      portsComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaDataSource:\n" +
  "      dataSourceId: Datasource Id\n" +
  "      querySpace: Query Space\n" +
  "      name: Name\n" +
  "      displayName: Display Name\n" +
  "      datasourceType: Datasource Type\n" +
  "      datasourceType_label: null\n" +
  "      connectionConfig: Connection Config\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      connectionConfigComponent: null\n" +
  "    NopMetaDict:\n" +
  "      metaDictId: Meta Dict Id\n" +
  "      ormModelId: ORM Model Id\n" +
  "      isDelta: Is Delta\n" +
  "      dictName: Dict Name\n" +
  "      label: Label\n" +
  "      valueType: Value Type\n" +
  "      locale: Locale\n" +
  "      staticDict: Static\n" +
  "      normalized: Normalized\n" +
  "      deprecated: Deprecated\n" +
  "      internal: Internal\n" +
  "      tagSet: Tag Set\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      ormModel: ORM Model\n" +
  "      dictItems: Dict Items\n" +
  "    NopMetaDictItem:\n" +
  "      dictItemId: Dict Item Id\n" +
  "      metaDictId: Meta Dict Id\n" +
  "      itemValue: Item Value\n" +
  "      itemLabel: Item Label\n" +
  "      itemCode: Item Code\n" +
  "      itemGroup: Item Group\n" +
  "      description: Description\n" +
  "      sortOrder: Sort Order\n" +
  "      deprecated: Deprecated\n" +
  "      internal: Internal\n" +
  "      isDelta: Is Delta\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaDict: Meta Dict\n" +
  "    NopMetaDomain:\n" +
  "      metaDomainId: Meta Domain Id\n" +
  "      ormModelId: ORM Model Id\n" +
  "      isDelta: Is Delta\n" +
  "      domainName: Domain Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      stdDomain: Std Domain\n" +
  "      stdDataType: Std Data Type\n" +
  "      stdSqlType: Std Sql Type\n" +
  "      precision: Precision\n" +
  "      scale: Scale\n" +
  "      validationPattern: Validation Pattern\n" +
  "      defaultValue: Default Value\n" +
  "      isGlobal: Is Global\n" +
  "      sourceModuleId: Source Module Id\n" +
  "      tagSet: Tag Set\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      ormModel: ORM Model\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaEntity:\n" +
  "      metaEntityId: Meta Entity Id\n" +
  "      ormModelId: ORM Model Id\n" +
  "      isDelta: Is Delta\n" +
  "      entityName: Entity Name\n" +
  "      tableName: Table Name\n" +
  "      displayName: Display Name\n" +
  "      className: Class Name\n" +
  "      tagSet: Tag Set\n" +
  "      querySpace: Query Space\n" +
  "      persistDriver: Persist Driver\n" +
  "      useTenant: Use Tenant\n" +
  "      useRevision: Use Revision\n" +
  "      useLogicalDelete: Use Logical Delete\n" +
  "      notGenCode: Not Gen Code\n" +
  "      createrProp: Creater Prop\n" +
  "      createTimeProp: Create Time Prop\n" +
  "      updaterProp: Updater Prop\n" +
  "      updateTimeProp: Update Time Prop\n" +
  "      versionProp: Version Prop\n" +
  "      delFlagProp: Del Flag Prop\n" +
  "      delVersionProp: Del Version Prop\n" +
  "      dbCatalog: DB Catalog\n" +
  "      dbSchema: DB Schema\n" +
  "      businessDomainId: Business Domain Id\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      entityKind: Entity Kind\n" +
  "      entityKind_label: null\n" +
  "      sourceSql: Source Sql\n" +
  "      externalColumns: External Columns\n" +
  "      metaModuleId: Meta Module Id\n" +
  "      ormModel: ORM Model\n" +
  "      entityFields: Entity Fields\n" +
  "      entityRelations: Entity Relations\n" +
  "      entityUniqueKeys: Entity Unique Keys\n" +
  "      entityIndexes: Entity Indexes\n" +
  "      joinAsLeft: Joins As Left\n" +
  "      joinAsRight: Joins As Right\n" +
  "      metaModule: Meta Module\n" +
  "      metaModule.displayName: Meta Module\n" +
  "      dimensions: Entity Dimensions\n" +
  "      measures: Entity Measures\n" +
  "      filters: Entity Filters\n" +
  "      joins: Entity Joins\n" +
  "      lineageAsSource: Lineage Edges As Source\n" +
  "      lineageAsTarget: Lineage Edges As Target\n" +
  "      catalogs: Catalogs\n" +
  "      profilingRules: Profiling Rules\n" +
  "      profilingResults: Profiling Results\n" +
  "      qualityScores: Quality Scores\n" +
  "      dataContracts: Data Contracts\n" +
  "      reconciliationConfigs: Reconciliation Configs\n" +
  "      reconciliationResults: Reconciliation Results\n" +
  "      methods: Entity Methods\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaEntityDimension:\n" +
  "      dimensionId: Dimension Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      dimensionName: Dimension Name\n" +
  "      displayName: Display Name\n" +
  "      entityFieldId: Entity Field Id\n" +
  "      dimensionType: Dimension Type\n" +
  "      dimensionType_label: null\n" +
  "      granularity: Granularity\n" +
  "      format: Format\n" +
  "      sortOrder: Sort Order\n" +
  "      businessDomainId: Business Domain Id\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      side: Join Side\n" +
  "      side_label: null\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaEntityField:\n" +
  "      entityFieldId: Entity Field Id\n" +
  "      metaEntityId: Meta Entity Id\n" +
  "      isDelta: Is Delta\n" +
  "      fieldName: Field Name\n" +
  "      columnCode: Column Code\n" +
  "      propId: Prop Id\n" +
  "      stdDataType: Std Data Type\n" +
  "      stdSqlType: Std Sql Type\n" +
  "      precision: Precision\n" +
  "      scale: Scale\n" +
  "      mandatory: Mandatory\n" +
  "      primaryField: Primary\n" +
  "      lazy: Lazy\n" +
  "      insertable: Insertable\n" +
  "      updatable: Updatable\n" +
  "      domain: Domain\n" +
  "      stdDomain: Std Domain\n" +
  "      fixedValue: Fixed Value\n" +
  "      defaultValue: Default Value\n" +
  "      semanticType: Semantic Type\n" +
  "      tagSet: Tag Set\n" +
  "      displayName: Display Name\n" +
  "      comment: Comment\n" +
  "      nativeSqlType: Native Sql Type\n" +
  "      businessDomainId: Business Domain Id\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      fieldKind: Field Kind\n" +
  "      fieldKind_label: null\n" +
  "      computeExpr: Compute Expr\n" +
  "      mapToProp: Map To Prop\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaEntityFilter:\n" +
  "      filterId: Filter Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      filterName: Filter Name\n" +
  "      displayName: Display Name\n" +
  "      definition: Definition\n" +
  "      description: Description\n" +
  "      isDefault: Is Default\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      definitionComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaEntityIndex:\n" +
  "      indexId: Index Id\n" +
  "      metaEntityId: Meta Entity Id\n" +
  "      isDelta: Is Delta\n" +
  "      indexName: Index Name\n" +
  "      displayName: Display Name\n" +
  "      indexType: Index Type\n" +
  "      uniqueIndex: Unique\n" +
  "      indexColumns: Index Columns\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      indexColumnsComponent: null\n" +
  "    NopMetaEntityJoin:\n" +
  "      joinId: Join Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      joinType: Join Type\n" +
  "      joinType_label: null\n" +
  "      leftEntityId: Left Entity Id\n" +
  "      rightEntityId: Right Entity Id\n" +
  "      leftField: Left Field\n" +
  "      rightField: Right Field\n" +
  "      alias: Alias\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      leftEntity: Left Entity\n" +
  "      leftEntity.displayName: Left Entity\n" +
  "      rightEntity: Right Entity\n" +
  "      rightEntity.displayName: Right Entity\n" +
  "    NopMetaEntityMeasure:\n" +
  "      measureId: Measure Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      measureName: Measure Name\n" +
  "      displayName: Display Name\n" +
  "      entityFieldId: Entity Field Id\n" +
  "      aggFunc: Aggregate Function\n" +
  "      aggFunc_label: null\n" +
  "      expression: Expression\n" +
  "      format: Format\n" +
  "      currencyUnit: Currency Unit\n" +
  "      description: Description\n" +
  "      businessDomainId: Business Domain Id\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      side: Join Side\n" +
  "      side_label: null\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaEntityMethod:\n" +
  "      methodId: Method Id\n" +
  "      metaEntityId: Meta Entity Id\n" +
  "      isDelta: Is Delta\n" +
  "      methodName: Method Name\n" +
  "      methodKind: Method Kind\n" +
  "      methodKind_label: null\n" +
  "      sourceKind: Source Kind\n" +
  "      sourceKind_label: null\n" +
  "      implKind: Impl Kind\n" +
  "      implKind_label: null\n" +
  "      implSource: Impl Source\n" +
  "      returnType: Return Type\n" +
  "      roles: Roles\n" +
  "      disabled: Disabled\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      args: Method Args\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaEntityRelation:\n" +
  "      relationId: Relation Id\n" +
  "      metaEntityId: Meta Entity Id\n" +
  "      isDelta: Is Delta\n" +
  "      relationName: Relation Name\n" +
  "      relationType: Relation Type\n" +
  "      relationType_label: null\n" +
  "      refEntityName: Ref Entity Name\n" +
  "      refPropName: Ref Prop Name\n" +
  "      cascadeDelete: Cascade Delete\n" +
  "      autoCascadeDelete: Auto Cascade Delete\n" +
  "      queryable: Queryable\n" +
  "      embedded: Embedded\n" +
  "      notGenCode: Not Gen Code\n" +
  "      tagSet: Tag Set\n" +
  "      joinConditions: Join Conditions\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      joinConditionsComponent: null\n" +
  "    NopMetaEntityUniqueKey:\n" +
  "      uniqueKeyId: Unique Key Id\n" +
  "      metaEntityId: Meta Entity Id\n" +
  "      isDelta: Is Delta\n" +
  "      ukName: UK Name\n" +
  "      displayName: Display Name\n" +
  "      columns: Columns\n" +
  "      constraintName: Constraint Name\n" +
  "      tagSet: Tag Set\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "    NopMetaGlossary:\n" +
  "      glossaryId: Glossary Id\n" +
  "      name: Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      owner: Owner\n" +
  "      reviewers: Reviewers\n" +
  "      mutuallyExclusive: Mutually Exclusive\n" +
  "      namespaces: Namespaces\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      childTerms: Child Terms\n" +
  "      reviewersComponent: null\n" +
  "      namespacesComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaGlossaryTerm:\n" +
  "      glossaryTermId: Glossary Term Id\n" +
  "      glossaryId: Glossary Id\n" +
  "      parentTermId: Parent Term Id\n" +
  "      name: Name\n" +
  "      fullyQualifiedName: Fully Qualified Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      synonyms: Synonyms\n" +
  "      relatedTerms: Related Terms\n" +
  "      references: References\n" +
  "      conceptMappings: Concept Mappings\n" +
  "      iri: Iri\n" +
  "      mutuallyExclusive: Mutually Exclusive\n" +
  "      tags: Tags\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      glossary: Glossary\n" +
  "      glossary.displayName: Glossary\n" +
  "      parentTerm: Parent Term\n" +
  "      parentTerm.displayName: Parent Term\n" +
  "      childTerms: Child Terms\n" +
  "      tagLabels: Term Labels\n" +
  "      synonymsComponent: null\n" +
  "      relatedTermsComponent: null\n" +
  "      referencesComponent: null\n" +
  "      conceptMappingsComponent: null\n" +
  "      tagsComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaLineageEdge:\n" +
  "      lineageEdgeId: Lineage Edge Id\n" +
  "      sourceEntityId: Source Table Id\n" +
  "      targetEntityId: Target Table Id\n" +
  "      sourceColumn: Source Column\n" +
  "      targetColumn: Target Column\n" +
  "      transformType: Transform Type\n" +
  "      transformType_label: null\n" +
  "      transformExpr: Transform Expression\n" +
  "      lineageSource: Lineage Source\n" +
  "      lineageSource_label: null\n" +
  "      pipelineId: Pipeline Id\n" +
  "      confidence: Confidence\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      sourceEntity: Source Table\n" +
  "      sourceEntity.displayName: Source Table\n" +
  "      targetEntity: Target Table\n" +
  "      targetEntity.displayName: Target Table\n" +
  "      pipeline: Pipeline\n" +
  "      pipeline.displayName: Pipeline\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaManifest:\n" +
  "      manifestId: Manifest Id\n" +
  "      metaModuleId: Meta Module Id\n" +
  "      manifestVersion: Manifest Version\n" +
  "      generatedAt: Generated At\n" +
  "      nopMetadataVersion: Nop Metadata Version\n" +
  "      content: Content\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaModule: Meta Module\n" +
  "      metaModule.displayName: Meta Module\n" +
  "      contentComponent: null\n" +
  "    NopMetaMethodArg:\n" +
  "      argId: Arg Id\n" +
  "      methodId: Method Id\n" +
  "      argName: Arg Name\n" +
  "      argType: Arg Type\n" +
  "      mandatory: Mandatory\n" +
  "      defaultValue: Default Value\n" +
  "      displayName: Display Name\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      method: Entity Method\n" +
  "    NopMetaModelChangedEvent:\n" +
  "      modelChangedEventId: Model Changed Event Id\n" +
  "      eventType: Event Type\n" +
  "      eventType_label: null\n" +
  "      entityType: Entity Type\n" +
  "      entityId: Entity Id\n" +
  "      entityName: Entity Name\n" +
  "      changeSource: Change Source\n" +
  "      changeSource_label: null\n" +
  "      beforeSnapshot: Before Snapshot\n" +
  "      afterSnapshot: After Snapshot\n" +
  "      changedBy: Changed By\n" +
  "      changeTime: Change Time\n" +
  "      transactionId: Transaction Id\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      beforeSnapshotComponent: null\n" +
  "      afterSnapshotComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaModule:\n" +
  "      metaModuleId: Meta Module Id\n" +
  "      moduleId: Module Id\n" +
  "      moduleName: Module Name\n" +
  "      displayName: Display Name\n" +
  "      moduleVersion: Module Version\n" +
  "      baseModuleId: Base Module Id\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      mavenGroupId: Maven Group Id\n" +
  "      mavenArtifactId: Maven Artifact Id\n" +
  "      mavenVersion: Maven Version\n" +
  "      gitRepoPath: Git Repo Path\n" +
  "      gitBranch: Git Branch\n" +
  "      gitCommitId: Git Commit Id\n" +
  "      importedAt: Imported At\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      baseModule: Base Module\n" +
  "      baseModule.displayName: Base Module\n" +
  "      ormModels: ORM Models\n" +
  "      entities: Tables\n" +
  "      pipelines: Pipelines\n" +
  "      qualityCheckpoints: Quality Checkpoints\n" +
  "      manifests: Manifests\n" +
  "      reconciliationConfigs: Reconciliation Configs\n" +
  "      baseModules: Base Modules\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaOrmModel:\n" +
  "      ormModelId: ORM Model Id\n" +
  "      metaModuleId: Meta Module Id\n" +
  "      modelName: Model Name\n" +
  "      isDelta: Is Delta\n" +
  "      sourceContent: Source Content\n" +
  "      importedAt: Imported At\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaModule: Meta Module\n" +
  "      metaModule.displayName: Meta Module\n" +
  "      entities: Entities\n" +
  "      domains: Domains\n" +
  "      dicts: Dicts\n" +
  "    NopMetaPipeline:\n" +
  "      pipelineId: Pipeline Id\n" +
  "      metaModuleId: Meta Module Id\n" +
  "      pipelineName: Pipeline Name\n" +
  "      displayName: Display Name\n" +
  "      pipelineType: Pipeline Type\n" +
  "      pipelineType_label: null\n" +
  "      sourceSql: Source Sql\n" +
  "      schedule: Schedule\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaModule: Meta Module\n" +
  "      metaModule.displayName: Meta Module\n" +
  "      lineageEdges: Lineage Edges\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaProfilingResult:\n" +
  "      profilingResultId: Profiling Result Id\n" +
  "      profilingRuleId: Profiling Rule Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      snapshotTime: Snapshot Time\n" +
  "      tableStats: Table Stats\n" +
  "      columnStats: Column Stats\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      profilingRule: Profiling Rule\n" +
  "      profilingRule.displayName: Profiling Rule\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      tableStatsComponent: null\n" +
  "      columnStatsComponent: null\n" +
  "    NopMetaProfilingRule:\n" +
  "      profilingRuleId: Profiling Rule Id\n" +
  "      ruleName: Rule Name\n" +
  "      displayName: Display Name\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      columns: Columns\n" +
  "      stats: Stats\n" +
  "      sampleSize: Sample Size\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      results: Profiling Results\n" +
  "      columnsComponent: null\n" +
  "      statsComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaQualityCheckpoint:\n" +
  "      checkpointId: Checkpoint Id\n" +
  "      checkpointName: Checkpoint Name\n" +
  "      displayName: Display Name\n" +
  "      metaModuleId: Meta Module Id\n" +
  "      description: Description\n" +
  "      validations: Validations\n" +
  "      actions: Actions\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaModule: Meta Module\n" +
  "      metaModule.displayName: Meta Module\n" +
  "      qualityResults: Quality Results\n" +
  "      validationsComponent: null\n" +
  "      actionsComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaQualityResult:\n" +
  "      qualityResultId: Quality Result Id\n" +
  "      qualityRuleId: Quality Rule Id\n" +
  "      executeTime: Execute Time\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      actualValue: Actual Value\n" +
  "      expectedValue: Expected Value\n" +
  "      message: Message\n" +
  "      details: Details\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      isFalsePositive: Is False Positive\n" +
  "      checkpointId: Checkpoint Id\n" +
  "      runId: Run Id\n" +
  "      qualityRule: Quality Rule\n" +
  "      qualityRule.displayName: Quality Rule\n" +
  "      checkpoint: Quality Checkpoint\n" +
  "      checkpoint.displayName: Quality Checkpoint\n" +
  "      detailsComponent: null\n" +
  "    NopMetaQualityRule:\n" +
  "      qualityRuleId: Quality Rule Id\n" +
  "      ruleName: Rule Name\n" +
  "      displayName: Display Name\n" +
  "      ruleType: Rule Type\n" +
  "      ruleType_label: null\n" +
  "      entityType: Entity Type\n" +
  "      entityType_label: null\n" +
  "      entityId: Entity Id\n" +
  "      severity: Severity\n" +
  "      severity_label: null\n" +
  "      sqlExpression: Sql Expression\n" +
  "      threshold: Threshold\n" +
  "      params: Params\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      results: Quality Results\n" +
  "      paramsComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaQualityScore:\n" +
  "      qualityScoreId: Quality Score Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      scoreTime: Score Time\n" +
  "      overallScore: Overall Score\n" +
  "      dimensionScores: Dimension Scores\n" +
  "      ruleSummary: Rule Summary\n" +
  "      trend: Trend\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      dimensionScoresComponent: null\n" +
  "      ruleSummaryComponent: null\n" +
  "      trendComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaReconciliationConfig:\n" +
  "      configId: Config Id\n" +
  "      configName: Config Name\n" +
  "      displayName: Display Name\n" +
  "      metaModuleId: Meta Module Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      columnName: Column Name\n" +
  "      identifierSpace: Identifier Space\n" +
  "      targetEntityType: Target Entity Type\n" +
  "      matchStrategy: Match Strategy\n" +
  "      matchStrategy_label: null\n" +
  "      autoMatch: Auto Match\n" +
  "      autoMatchThreshold: Auto Match Threshold\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      metaModule: Meta Module\n" +
  "      metaModule.displayName: Meta Module\n" +
  "      results: Reconciliation Results\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaReconciliationEntity:\n" +
  "      reconEntityId: Recon Entity Id\n" +
  "      entityId: Entity Id\n" +
  "      entityName: Entity Name\n" +
  "      entityType: Entity Type\n" +
  "      identifierSpace: Identifier Space\n" +
  "      properties: Properties\n" +
  "      lastSyncedAt: Last Synced At\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      propertiesComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaReconciliationResult:\n" +
  "      resultId: Result Id\n" +
  "      configId: Config Id\n" +
  "      metaEntityId: Meta Table Id\n" +
  "      executeTime: Execute Time\n" +
  "      statistics: Statistics\n" +
  "      details: Details\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      config: Reconciliation Config\n" +
  "      config.displayName: Reconciliation Config\n" +
  "      metaEntity: Meta Entity\n" +
  "      metaEntity.displayName: Meta Entity\n" +
  "      statisticsComponent: null\n" +
  "      detailsComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaSemanticType:\n" +
  "      semanticTypeId: Semantic Type Id\n" +
  "      typeName: Type Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      applicableTo: Applicable To\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      applicableToComponent: null\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaTag:\n" +
  "      tagId: Tag Id\n" +
  "      classificationId: Classification Id\n" +
  "      parentTagId: Parent Tag Id\n" +
  "      name: Name\n" +
  "      fullyQualifiedName: Fully Qualified Name\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      deprecated: Deprecated\n" +
  "      mutuallyExclusive: Mutually Exclusive\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      classification: Classification\n" +
  "      classification.displayName: Classification\n" +
  "      parentTag: Parent Tag\n" +
  "      parentTag.displayName: Parent Tag\n" +
  "      children: Children\n" +
  "      tagLabels: Tag Labels\n" +
  "      extConfigComponent: null\n" +
  "    NopMetaTagLabel:\n" +
  "      tagLabelId: Tag Label Id\n" +
  "      source: Source\n" +
  "      source_label: null\n" +
  "      tagId: Tag Id\n" +
  "      glossaryTermId: Glossary Term Id\n" +
  "      labelType: Label Type\n" +
  "      labelType_label: null\n" +
  "      state: State\n" +
  "      state_label: null\n" +
  "      entityType: Entity Type\n" +
  "      entityId: Entity Id\n" +
  "      appliedBy: Applied By\n" +
  "      appliedAt: Applied At\n" +
  "      reason: Reason\n" +
  "      metadata: Metadata\n" +
  "      extConfig: Ext Config\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      approveStatus: Approve Status\n" +
  "      approveStatus_label: null\n" +
  "      approvedBy: Approved By\n" +
  "      approvedAt: Approved At\n" +
  "      tag: Tag\n" +
  "      tag.displayName: Tag\n" +
  "      glossaryTerm: Glossary Term\n" +
  "      glossaryTerm.displayName: Glossary Term\n" +
  "      metadataComponent: null\n" +
  "      extConfigComponent: null\n" +
  "dict:\n" +
  "  label:\n" +
  "    meta/module-status: Module Status\n" +
  "    meta/datasource-status: Datasource Status\n" +
  "    meta/datasource-type: Datasource Type\n" +
  "    meta/entity-kind: Entity Kind\n" +
  "    meta/relation-type: Relation Type\n" +
  "    meta/dimension-type: Dimension Type\n" +
  "    meta/agg-func: Aggregate Function\n" +
  "    meta/join-type: Join Type\n" +
  "    meta/join-side: Join Side\n" +
  "    meta/lineage-transform: Lineage Transform Type\n" +
  "    meta/lineage-source: Lineage Source\n" +
  "    meta/pipeline-type: Pipeline Type\n" +
  "    meta/quality-rule-type: Quality Rule Type\n" +
  "    meta/quality-entity-type: Quality Entity Type\n" +
  "    meta/quality-severity: Quality Severity\n" +
  "    meta/quality-result-status: Quality Result Status\n" +
  "    meta/checkpoint-status: Checkpoint Status\n" +
  "    meta/checkpoint-action-type: Checkpoint Action Type\n" +
  "    meta/quality-trend-direction: Quality Trend Direction\n" +
  "    meta/contract-status: Data Contract Status\n" +
  "    meta/reconciliation-status: Reconciliation Status\n" +
  "    meta/match-strategy: Match Strategy\n" +
  "    meta/change-event-type: Meta Change Event Type\n" +
  "    meta/tag-label-source: Tag Label Source\n" +
  "    meta/tag-label-type: Tag Label Type\n" +
  "    meta/tag-label-state: Tag Label State\n" +
  "    meta/tag-provider: Tag Provider\n" +
  "    meta/business-domain-type: Business Domain Type\n" +
  "    meta/data-product-lifecycle: Data Product Lifecycle\n" +
  "    meta/data-product-type: Data Product Type\n" +
  "    meta/data-product-visibility: Data Product Visibility\n" +
  "    meta/data-product-priority: Data Product Priority\n" +
  "    meta/change-source: Change Source\n" +
  "    meta/approve-status: Approve Status\n" +
  "dict.option.label:\n" +
  "  meta/module-status:\n" +
  "    DRAFTING: Drafting\n" +
  "    RELEASED: Released\n" +
  "    DEPRECATED: Deprecated\n" +
  "  meta/datasource-status:\n" +
  "    DISABLED: Disabled\n" +
  "    ACTIVE: Active\n" +
  "  meta/datasource-type:\n" +
  "    jdbc: JDBC\n" +
  "    http: HTTP\n" +
  "    rest: REST\n" +
  "    file: File\n" +
  "  meta/entity-kind:\n" +
  "    PHYSICAL: Physical\n" +
  "    SQL_VIEW: SQL View\n" +
  "    EXTERNAL: External\n" +
  "  meta/relation-type:\n" +
  "    to-one: To-One\n" +
  "    to-many: To-Many\n" +
  "  meta/dimension-type:\n" +
  "    categorical: Categorical\n" +
  "    temporal: Temporal\n" +
  "    geographical: Geographical\n" +
  "  meta/agg-func:\n" +
  "    sum: Sum\n" +
  "    count: Count\n" +
  "    avg: Average\n" +
  "    min: Minimum\n" +
  "    max: Maximum\n" +
  "    count_distinct: Count Distinct\n" +
  "  meta/join-type:\n" +
  "    inner: Inner\n" +
  "    left: Left\n" +
  "    right: Right\n" +
  "  meta/join-side:\n" +
  "    left: Left\n" +
  "    right: Right\n" +
  "  meta/lineage-transform:\n" +
  "    direct: Direct\n" +
  "    derived: Derived\n" +
  "    aggregated: Aggregated\n" +
  "  meta/lineage-source:\n" +
  "    manual: Manual\n" +
  "    sql_parse: SQL Parse\n" +
  "    open_lineage: OpenLineage\n" +
  "    hook: Hook\n" +
  "    measure_parse: Measure Parse\n" +
  "  meta/pipeline-type:\n" +
  "    etl: ETL\n" +
  "    sql: SQL\n" +
  "    api: API\n" +
  "    manual: Manual\n" +
  "  meta/quality-rule-type:\n" +
  "    not_null: Not Null\n" +
  "    unique: Unique\n" +
  "    range: Range\n" +
  "    regex: Regex\n" +
  "    custom_sql: Custom SQL\n" +
  "    freshness: Freshness\n" +
  "    volume: Volume\n" +
  "  meta/quality-entity-type:\n" +
  "    field: Field\n" +
  "    entity: Entity\n" +
  "    database: Database\n" +
  "  meta/quality-severity:\n" +
  "    INFO: Info\n" +
  "    WARNING: Warning\n" +
  "    ERROR: Error\n" +
  "  meta/quality-result-status:\n" +
  "    PASS: Pass\n" +
  "    FAIL: Fail\n" +
  "    ERROR: Error\n" +
  "    SKIP: Skip\n" +
  "  meta/checkpoint-status:\n" +
  "    ACTIVE: Active\n" +
  "    PAUSED: Paused\n" +
  "    DISABLED: Disabled\n" +
  "  meta/checkpoint-action-type:\n" +
  "    store: Store\n" +
  "    webhook: Webhook\n" +
  "    notify: Notify\n" +
  "  meta/quality-trend-direction:\n" +
  "    improving: Improving\n" +
  "    stable: Stable\n" +
  "    degrading: Degrading\n" +
  "  meta/contract-status:\n" +
  "    DRAFT: Draft\n" +
  "    ACTIVE: Active\n" +
  "    DEPRECATED: Deprecated\n" +
  "    RETIRED: Retired\n" +
  "  meta/reconciliation-status:\n" +
  "    MATCHED: Matched\n" +
  "    UNMATCHED: Unmatched\n" +
  "    MULTIPLE: Multiple\n" +
  "    MANUAL: Manual\n" +
  "  meta/match-strategy:\n" +
  "    exact: Exact\n" +
  "    fuzzy: Fuzzy\n" +
  "  meta/change-event-type:\n" +
  "    ENTITY_CREATED: Entity Created\n" +
  "    ENTITY_UPDATED: Entity Updated\n" +
  "    ENTITY_DELETED: Entity Deleted\n" +
  "  meta/tag-label-source:\n" +
  "    Classification: Classification\n" +
  "    Glossary: Glossary\n" +
  "    lineage-propagation: Lineage Propagation\n" +
  "    auto-classify: Auto Classification\n" +
  "  meta/tag-label-type:\n" +
  "    Manual: Manual\n" +
  "    Propagated: Propagated\n" +
  "    Automated: Automated\n" +
  "    Derived: Derived\n" +
  "    Generated: Generated\n" +
  "  meta/tag-label-state:\n" +
  "    Suggested: Suggested\n" +
  "    Confirmed: Confirmed\n" +
  "  meta/tag-provider:\n" +
  "    system: System\n" +
  "    user: User\n" +
  "  meta/business-domain-type:\n" +
  "    SourceAligned: Source Aligned\n" +
  "    ConsumerAligned: Consumer Aligned\n" +
  "    Aggregate: Aggregate\n" +
  "  meta/data-product-lifecycle:\n" +
  "    IDEATION: Ideation\n" +
  "    DESIGN: Design\n" +
  "    DEVELOPMENT: Development\n" +
  "    TESTING: Testing\n" +
  "    PRODUCTION: Production\n" +
  "    DEPRECATED: Deprecated\n" +
  "    RETIRED: Retired\n" +
  "  meta/data-product-type:\n" +
  "    RAW_DATA: Raw Data\n" +
  "    DERIVED_DATA: Derived Data\n" +
  "    DATASET: Dataset\n" +
  "    REPORTS: Reports\n" +
  "    ANALYTIC_VIEW: Analytic View\n" +
  "    ALGORITHM: Algorithm\n" +
  "  meta/data-product-visibility:\n" +
  "    PRIVATE: Private\n" +
  "    INVITATION: Invitation\n" +
  "    ORGANISATION: Organisation\n" +
  "    DATASPACE: Dataspace\n" +
  "    PUBLIC: Public\n" +
  "  meta/data-product-priority:\n" +
  "    CRITICAL: Critical\n" +
  "    HIGH: High\n" +
  "    MEDIUM: Medium\n" +
  "    LOW: Low\n" +
  "  meta/change-source:\n" +
  "    IMPORT: Import\n" +
  "    UI: UI\n" +
  "    API: API\n" +
  "    SYNC: Sync\n" +
  "  meta/approve-status:\n" +
  "    UNSUBMITTED: Unsubmitted\n" +
  "    SUBMITTED: Submitted\n" +
  "    APPROVED: Approved\n" +
  "    REJECTED: Rejected\n" +
  ""

///|
///文本常量 i18n_text_76
let i18n_text_76 : String = "\n" +
  "\"x:extends\": _nop-metadata.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_77
let i18n_text_77 : String = "entity:\n" +
  "  label:\n" +
  "    NopMetaBusinessDomain: 业务组织域\n" +
  "    NopMetaCatalog: 运行时统计快照\n" +
  "    NopMetaClassification: 分类体系\n" +
  "    NopMetaDataContract: 数据契约\n" +
  "    NopMetaDataProduct: 数据产品\n" +
  "    NopMetaDataSource: 数据源\n" +
  "    NopMetaDict: 元数据字典\n" +
  "    NopMetaDictItem: 字典项\n" +
  "    NopMetaDomain: 域定义\n" +
  "    NopMetaEntity: 元数据实体\n" +
  "    NopMetaEntityDimension: 实体维度\n" +
  "    NopMetaEntityField: 实体字段\n" +
  "    NopMetaEntityFilter: 实体过滤器\n" +
  "    NopMetaEntityIndex: 实体索引\n" +
  "    NopMetaEntityJoin: 实体关联\n" +
  "    NopMetaEntityMeasure: 实体指标\n" +
  "    NopMetaEntityMethod: 实体方法\n" +
  "    NopMetaEntityRelation: 实体关系\n" +
  "    NopMetaEntityUniqueKey: 实体唯一键\n" +
  "    NopMetaGlossary: 词汇表\n" +
  "    NopMetaGlossaryTerm: 词汇表术语\n" +
  "    NopMetaLineageEdge: 血缘边\n" +
  "    NopMetaManifest: 元数据快照\n" +
  "    NopMetaMethodArg: 方法参数\n" +
  "    NopMetaModelChangedEvent: 元数据变更事件\n" +
  "    NopMetaModule: 元数据模块\n" +
  "    NopMetaOrmModel: ORM模型\n" +
  "    NopMetaPipeline: 数据管道\n" +
  "    NopMetaProfilingResult: 数据剖析结果\n" +
  "    NopMetaProfilingRule: 数据剖析规则\n" +
  "    NopMetaQualityCheckpoint: 质量检查点\n" +
  "    NopMetaQualityResult: 质量结果\n" +
  "    NopMetaQualityRule: 质量规则\n" +
  "    NopMetaQualityScore: 质量评分\n" +
  "    NopMetaReconciliationConfig: 对账配置\n" +
  "    NopMetaReconciliationEntity: 对账实体\n" +
  "    NopMetaReconciliationResult: 对账结果\n" +
  "    NopMetaSemanticType: 语义类型\n" +
  "    NopMetaTag: 分类标签\n" +
  "    NopMetaTagLabel: 语义标注\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopMetaBusinessDomain:\n" +
  "      businessDomainId: 业务域ID\n" +
  "      childDomains: 子域集\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dataProducts: 数据产品集\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      domainType: 业务域类型\n" +
  "      domainType_label: 业务域类型\n" +
  "      experts: 专家列表\n" +
  "      expertsComponent: null\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      name: 域名\n" +
  "      owners: 负责人列表\n" +
  "      ownersComponent: null\n" +
  "      parentDomain: 父域\n" +
  "      parentDomain.displayName: 父域\n" +
  "      parentDomainId: 父域ID\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaCatalog:\n" +
  "      collectedAt: 收集时间\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      details: 扩展详情\n" +
  "      detailsComponent: null\n" +
  "      indexCount: 索引数量\n" +
  "      lastModified: 最后修改时间\n" +
  "      metaCatalogId: 统计快照ID\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      partitionCount: 分区数\n" +
  "      remark: 备注\n" +
  "      rowCount: 行数\n" +
  "      sizeBytes: 表物理大小\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaClassification:\n" +
  "      autoClassificationConfig: 自动识别配置\n" +
  "      autoClassificationConfigComponent: null\n" +
  "      classificationId: 分类ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      description: 描述\n" +
  "      disabled: 是否禁用\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      mutuallyExclusive: 是否互斥\n" +
  "      name: 分类名\n" +
  "      provider: 提供者\n" +
  "      provider_label: 提供者\n" +
  "      remark: 备注\n" +
  "      tags: 标签集\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaDataContract:\n" +
  "      approveStatus: 审批状态\n" +
  "      approveStatus_label: 审批状态\n" +
  "      approvedAt: 审批时间\n" +
  "      approvedBy: 审批人\n" +
  "      contractId: 契约ID\n" +
  "      contractName: 契约名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      latestResult: 最新执行结果\n" +
  "      latestResultComponent: null\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 关联数据表ID\n" +
  "      ownerUserId: 契约所有者\n" +
  "      qualityExpectations: 质量期望\n" +
  "      qualityExpectationsComponent: null\n" +
  "      remark: 备注\n" +
  "      schema: JSON Schema 定义\n" +
  "      schemaComponent: null\n" +
  "      security: 安全策略\n" +
  "      securityComponent: null\n" +
  "      sla: SLA 定义\n" +
  "      slaComponent: null\n" +
  "      status: 契约状态\n" +
  "      status_label: 契约状态\n" +
  "      tagSet: 标签集合\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaDataProduct:\n" +
  "      assets: 关联资产列表\n" +
  "      assetsComponent: null\n" +
  "      businessDomain: 所属业务域\n" +
  "      businessDomain.displayName: 所属业务域\n" +
  "      businessDomainId: 所属业务域ID\n" +
  "      consumesFrom: 依赖产品列表\n" +
  "      consumesFromComponent: null\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dataProductId: 数据产品ID\n" +
  "      dataProductType: 数据产品类型\n" +
  "      dataProductType_label: 数据产品类型\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      experts: 专家列表\n" +
  "      expertsComponent: null\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      lifecycleStage: 生命周期阶段\n" +
  "      lifecycleStage_label: 生命周期阶段\n" +
  "      name: 产品名\n" +
  "      portfolioPriority: 投资组合优先级\n" +
  "      portfolioPriority_label: 投资组合优先级\n" +
  "      ports: 数据端口列表\n" +
  "      portsComponent: null\n" +
  "      providesTo: 被依赖产品列表\n" +
  "      providesToComponent: null\n" +
  "      remark: 备注\n" +
  "      sla: SLA定义\n" +
  "      slaComponent: null\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      visibility: 可见性\n" +
  "      visibility_label: 可见性\n" +
  "    NopMetaDataSource:\n" +
  "      connectionConfig: 连接配置\n" +
  "      connectionConfigComponent: null\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dataSourceId: 数据源ID\n" +
  "      datasourceType: 数据源类型\n" +
  "      datasourceType_label: 数据源类型\n" +
  "      displayName: 显示名\n" +
  "      name: 名称\n" +
  "      querySpace: 查询空间\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaDict:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      deprecated: 已废弃\n" +
  "      dictItems: 字典项集\n" +
  "      dictName: 字典名\n" +
  "      internal: 内部使用\n" +
  "      isDelta: 是否Delta\n" +
  "      label: 字典标签\n" +
  "      locale: 区域\n" +
  "      metaDictId: 字典ID\n" +
  "      normalized: 已标准化\n" +
  "      ormModel: ORM模型\n" +
  "      ormModelId: 模型ID\n" +
  "      remark: 备注\n" +
  "      staticDict: 静态字典\n" +
  "      tagSet: 标签集\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      valueType: 值类型\n" +
  "      version: 数据版本\n" +
  "    NopMetaDictItem:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      deprecated: 已废弃\n" +
  "      description: 描述\n" +
  "      dictItemId: 字典项ID\n" +
  "      internal: 内部使用\n" +
  "      isDelta: 是否Delta\n" +
  "      itemCode: 字典编码\n" +
  "      itemGroup: 分组\n" +
  "      itemLabel: 字典标签\n" +
  "      itemValue: 字典值\n" +
  "      metaDict: 元数据字典\n" +
  "      metaDictId: 字典ID\n" +
  "      remark: 备注\n" +
  "      sortOrder: 排序\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaDomain:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      defaultValue: 默认值\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      domainName: 域名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      isDelta: 是否Delta\n" +
  "      isGlobal: 全局通用域\n" +
  "      metaDomainId: 域ID\n" +
  "      ormModel: ORM模型\n" +
  "      ormModelId: 模型ID\n" +
  "      precision: 精度\n" +
  "      remark: 备注\n" +
  "      scale: 标度\n" +
  "      sourceModuleId: 来源模块版本ID\n" +
  "      stdDataType: 数据类型\n" +
  "      stdDomain: 标准域\n" +
  "      stdSqlType: SQL类型\n" +
  "      tagSet: 标签集\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      validationPattern: 校验正则\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntity:\n" +
  "      businessDomainId: 业务域ID\n" +
  "      catalogs: 运行时统计快照集\n" +
  "      className: 类名\n" +
  "      createTime: 创建时间\n" +
  "      createTimeProp: 创建时间属性\n" +
  "      createdBy: 创建人\n" +
  "      createrProp: 创建人属性\n" +
  "      dataContracts: 数据契约集\n" +
  "      dbCatalog: 数据库目录\n" +
  "      dbSchema: 数据库Schema\n" +
  "      delFlagProp: 删除标记属性\n" +
  "      delVersionProp: 删除版本属性\n" +
  "      dimensions: 实体维度集\n" +
  "      displayName: 显示名\n" +
  "      entityFields: 实体字段集\n" +
  "      entityIndexes: 实体索引集\n" +
  "      entityKind: 实体类型\n" +
  "      entityKind_label: 实体类型\n" +
  "      entityName: 实体名\n" +
  "      entityRelations: 实体关系集\n" +
  "      entityUniqueKeys: 实体唯一键集\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      externalColumns: 外部列结构\n" +
  "      filters: 实体过滤器集\n" +
  "      isDelta: 是否Delta\n" +
  "      joinAsLeft: 作为左实体的关联集\n" +
  "      joinAsRight: 作为右实体的关联集\n" +
  "      joins: 实体关联集\n" +
  "      lineageAsSource: 作为血缘源实体的边集\n" +
  "      lineageAsTarget: 作为血缘目标实体的边集\n" +
  "      measures: 实体指标集\n" +
  "      metaEntityId: 实体ID\n" +
  "      metaModule: 元数据模块\n" +
  "      metaModule.displayName: 元数据模块\n" +
  "      metaModuleId: 模块ID\n" +
  "      methods: 实体方法集\n" +
  "      notGenCode: 不生成代码\n" +
  "      ormModel: ORM模型\n" +
  "      ormModelId: 模型ID\n" +
  "      persistDriver: 持久化驱动\n" +
  "      profilingResults: 数据剖析结果集\n" +
  "      profilingRules: 数据剖析规则集\n" +
  "      qualityScores: 质量评分集\n" +
  "      querySpace: 查询空间\n" +
  "      reconciliationConfigs: 对账配置集\n" +
  "      reconciliationResults: 对账结果集\n" +
  "      remark: 备注\n" +
  "      sourceSql: 来源SQL\n" +
  "      tableName: 表名\n" +
  "      tagSet: 标签集\n" +
  "      updateTime: 修改时间\n" +
  "      updateTimeProp: 修改时间属性\n" +
  "      updatedBy: 修改人\n" +
  "      updaterProp: 修改人属性\n" +
  "      useLogicalDelete: 逻辑删除\n" +
  "      useRevision: 使用版本\n" +
  "      useTenant: 使用租户\n" +
  "      version: 数据版本\n" +
  "      versionProp: 版本属性\n" +
  "    NopMetaEntityDimension:\n" +
  "      businessDomainId: 业务域ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dimensionId: 维度ID\n" +
  "      dimensionName: 维度名\n" +
  "      dimensionType: 维度类型\n" +
  "      dimensionType_label: 维度类型\n" +
  "      displayName: 显示名\n" +
  "      entityFieldId: 实体字段ID\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      format: 显示格式\n" +
  "      granularity: 时间粒度\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      remark: 备注\n" +
  "      side: 侧别\n" +
  "      side_label: 侧别\n" +
  "      sortOrder: 排序\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntityField:\n" +
  "      businessDomainId: 业务域ID\n" +
  "      columnCode: 列名\n" +
  "      comment: 注释\n" +
  "      computeExpr: 计算表达式\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      defaultValue: 默认值\n" +
  "      displayName: 显示名\n" +
  "      domain: 域\n" +
  "      entityFieldId: 字段ID\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      fieldKind: 字段类别\n" +
  "      fieldKind_label: 字段类别\n" +
  "      fieldName: 属性名\n" +
  "      fixedValue: 固定值\n" +
  "      insertable: 可插入\n" +
  "      isDelta: 是否Delta\n" +
  "      lazy: 懒加载\n" +
  "      mandatory: 必填\n" +
  "      mapToProp: 别名目标\n" +
  "      metaEntity: 元数据实体\n" +
  "      metaEntity.displayName: 元数据实体\n" +
  "      metaEntityId: 实体ID\n" +
  "      nativeSqlType: 原生SQL类型\n" +
  "      precision: 精度\n" +
  "      primaryField: 主键\n" +
  "      propId: 属性序号\n" +
  "      remark: 备注\n" +
  "      scale: 标度\n" +
  "      semanticType: 语义类型\n" +
  "      stdDataType: 数据类型\n" +
  "      stdDomain: 标准域\n" +
  "      stdSqlType: SQL类型\n" +
  "      tagSet: 标签集\n" +
  "      updatable: 可更新\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntityFilter:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      definition: 筛选条件\n" +
  "      definitionComponent: null\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      filterId: 过滤器ID\n" +
  "      filterName: 过滤器名\n" +
  "      isDefault: 默认过滤器\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntityIndex:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      indexColumns: 索引列\n" +
  "      indexColumnsComponent: null\n" +
  "      indexId: 索引ID\n" +
  "      indexName: 索引名\n" +
  "      indexType: 索引类型\n" +
  "      isDelta: 是否Delta\n" +
  "      metaEntity: 元数据实体\n" +
  "      metaEntity.displayName: 元数据实体\n" +
  "      metaEntityId: 实体ID\n" +
  "      remark: 备注\n" +
  "      uniqueIndex: 唯一索引\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntityJoin:\n" +
  "      alias: 右表别名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      joinId: 关联ID\n" +
  "      joinType: 关联类型\n" +
  "      joinType_label: 关联类型\n" +
  "      leftEntity: 左实体\n" +
  "      leftEntity.displayName: 左实体\n" +
  "      leftEntityId: 左实体ID\n" +
  "      leftField: 左关联字段\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      remark: 备注\n" +
  "      rightEntity: 右实体\n" +
  "      rightEntity.displayName: 右实体\n" +
  "      rightEntityId: 右实体ID\n" +
  "      rightField: 右关联字段\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntityMeasure:\n" +
  "      aggFunc: 聚合函数\n" +
  "      aggFunc_label: 聚合函数\n" +
  "      businessDomainId: 业务域ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      currencyUnit: 货币单位\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      entityFieldId: 实体字段ID\n" +
  "      expression: 表达式\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      format: 显示格式\n" +
  "      measureId: 指标ID\n" +
  "      measureName: 指标名\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      remark: 备注\n" +
  "      side: 侧别\n" +
  "      side_label: 侧别\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntityMethod:\n" +
  "      args: 方法参数集\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      disabled: 禁用\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      implKind: 实现类别\n" +
  "      implKind_label: 实现类别\n" +
  "      implSource: 实现体\n" +
  "      isDelta: 是否Delta\n" +
  "      metaEntity: 元数据实体\n" +
  "      metaEntity.displayName: 元数据实体\n" +
  "      metaEntityId: 实体ID\n" +
  "      methodId: 方法ID\n" +
  "      methodKind: 方法类别\n" +
  "      methodKind_label: 方法类别\n" +
  "      methodName: 方法名\n" +
  "      remark: 备注\n" +
  "      returnType: 返回类型\n" +
  "      roles: 行级角色\n" +
  "      sourceKind: 来源类别\n" +
  "      sourceKind_label: 来源类别\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntityRelation:\n" +
  "      autoCascadeDelete: 自动级联删除\n" +
  "      cascadeDelete: 级联删除\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      embedded: 内嵌\n" +
  "      isDelta: 是否Delta\n" +
  "      joinConditions: 关联条件\n" +
  "      joinConditionsComponent: null\n" +
  "      metaEntity: 元数据实体\n" +
  "      metaEntity.displayName: 元数据实体\n" +
  "      metaEntityId: 实体ID\n" +
  "      notGenCode: 不生成代码\n" +
  "      queryable: 可查询\n" +
  "      refEntityName: 引用实体名\n" +
  "      refPropName: 引用属性名\n" +
  "      relationId: 关系ID\n" +
  "      relationName: 关系名\n" +
  "      relationType: 关系类型\n" +
  "      relationType_label: 关系类型\n" +
  "      remark: 备注\n" +
  "      tagSet: 标签集\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaEntityUniqueKey:\n" +
  "      columns: 字段列表\n" +
  "      constraintName: 约束名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      isDelta: 是否Delta\n" +
  "      metaEntity: 元数据实体\n" +
  "      metaEntity.displayName: 元数据实体\n" +
  "      metaEntityId: 实体ID\n" +
  "      remark: 备注\n" +
  "      tagSet: 标签集\n" +
  "      ukName: 唯一键名\n" +
  "      uniqueKeyId: 唯一键ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaGlossary:\n" +
  "      childTerms: 术语集\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      glossaryId: 词汇表ID\n" +
  "      mutuallyExclusive: 是否互斥\n" +
  "      name: 词汇表名\n" +
  "      namespaces: 命名空间列表\n" +
  "      namespacesComponent: null\n" +
  "      owner: 负责人\n" +
  "      remark: 备注\n" +
  "      reviewers: 审核人列表\n" +
  "      reviewersComponent: null\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaGlossaryTerm:\n" +
  "      childTerms: 子术语集\n" +
  "      conceptMappings: 概念映射\n" +
  "      conceptMappingsComponent: null\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      fullyQualifiedName: 全限定名\n" +
  "      glossary: 所属词汇表\n" +
  "      glossary.displayName: 所属词汇表\n" +
  "      glossaryId: 词汇表ID\n" +
  "      glossaryTermId: 术语ID\n" +
  "      iri: IRI标识\n" +
  "      mutuallyExclusive: 是否互斥\n" +
  "      name: 术语名\n" +
  "      parentTerm: 父术语\n" +
  "      parentTerm.displayName: 父术语\n" +
  "      parentTermId: 父术语ID\n" +
  "      references: 引用信息\n" +
  "      referencesComponent: null\n" +
  "      relatedTerms: 相关术语\n" +
  "      relatedTermsComponent: null\n" +
  "      remark: 备注\n" +
  "      synonyms: 同义词\n" +
  "      synonymsComponent: null\n" +
  "      tagLabels: 术语标注集\n" +
  "      tags: 标签\n" +
  "      tagsComponent: null\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaLineageEdge:\n" +
  "      confidence: 置信度\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      lineageEdgeId: 血缘边ID\n" +
  "      lineageSource: 血缘来源\n" +
  "      lineageSource_label: 血缘来源\n" +
  "      pipeline: 数据管道\n" +
  "      pipeline.displayName: 数据管道\n" +
  "      pipelineId: 管道ID\n" +
  "      remark: 备注\n" +
  "      sourceColumn: 源列名\n" +
  "      sourceEntity: 源表\n" +
  "      sourceEntity.displayName: 源表\n" +
  "      sourceEntityId: 源表ID\n" +
  "      targetColumn: 目标列名\n" +
  "      targetEntity: 目标表\n" +
  "      targetEntity.displayName: 目标表\n" +
  "      targetEntityId: 目标表ID\n" +
  "      transformExpr: 转换表达式\n" +
  "      transformType: 转换类型\n" +
  "      transformType_label: 转换类型\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaManifest:\n" +
  "      content: 快照内容\n" +
  "      contentComponent: null\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      generatedAt: 生成时间\n" +
  "      manifestId: 快照ID\n" +
  "      manifestVersion: 快照版本号\n" +
  "      metaModule: 元数据模块\n" +
  "      metaModule.displayName: 元数据模块\n" +
  "      metaModuleId: 模块版本ID\n" +
  "      nopMetadataVersion: 平台版本\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaMethodArg:\n" +
  "      argId: 参数ID\n" +
  "      argName: 参数名\n" +
  "      argType: 参数类型\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      defaultValue: 默认值\n" +
  "      displayName: 显示名\n" +
  "      mandatory: 必填\n" +
  "      method: 实体方法\n" +
  "      methodId: 方法ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaModelChangedEvent:\n" +
  "      afterSnapshot: 变更后快照\n" +
  "      afterSnapshotComponent: null\n" +
  "      beforeSnapshot: 变更前快照\n" +
  "      beforeSnapshotComponent: null\n" +
  "      changeSource: 变更来源\n" +
  "      changeSource_label: 变更来源\n" +
  "      changeTime: 变更时间\n" +
  "      changedBy: 操作人\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      entityId: 实体ID\n" +
  "      entityName: 实体名称\n" +
  "      entityType: 实体类型\n" +
  "      eventType: 事件类型\n" +
  "      eventType_label: 事件类型\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      modelChangedEventId: 事件ID\n" +
  "      remark: 备注\n" +
  "      transactionId: 事务ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaModule:\n" +
  "      baseModule: 基线模块\n" +
  "      baseModule.displayName: 基线模块\n" +
  "      baseModuleId: 基线模块版本ID\n" +
  "      baseModules: 基线模块集\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      entities: 实体集\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      gitBranch: Git分支\n" +
  "      gitCommitId: Git提交\n" +
  "      gitRepoPath: Git仓库路径\n" +
  "      importedAt: 导入时间\n" +
  "      manifests: 元数据快照集\n" +
  "      mavenArtifactId: Maven ArtifactId\n" +
  "      mavenGroupId: Maven GroupId\n" +
  "      mavenVersion: Maven版本\n" +
  "      metaModuleId: 模块版本ID\n" +
  "      moduleId: 模块标识\n" +
  "      moduleName: 模块名\n" +
  "      moduleVersion: 模块版本号\n" +
  "      ormModels: ORM模型集\n" +
  "      pipelines: 数据管道集\n" +
  "      qualityCheckpoints: 质量检查点集\n" +
  "      reconciliationConfigs: 对账配置集\n" +
  "      remark: 备注\n" +
  "      status: 模块状态\n" +
  "      status_label: 模块状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaOrmModel:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dicts: 字典集\n" +
  "      domains: 域定义集\n" +
  "      entities: 元数据实体集\n" +
  "      importedAt: 导入时间\n" +
  "      isDelta: 是否Delta\n" +
  "      metaModule: 元数据模块\n" +
  "      metaModule.displayName: 元数据模块\n" +
  "      metaModuleId: 模块版本ID\n" +
  "      modelName: 模型名\n" +
  "      ormModelId: 模型ID\n" +
  "      remark: 备注\n" +
  "      sourceContent: 原始内容\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaPipeline:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      lineageEdges: 血缘边集\n" +
  "      metaModule: 元数据模块\n" +
  "      metaModule.displayName: 元数据模块\n" +
  "      metaModuleId: 模块版本ID\n" +
  "      pipelineId: 管道ID\n" +
  "      pipelineName: 管道名\n" +
  "      pipelineType: 管道类型\n" +
  "      pipelineType_label: 管道类型\n" +
  "      remark: 备注\n" +
  "      schedule: 调度表达式\n" +
  "      sourceSql: 处理SQL\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaProfilingResult:\n" +
  "      columnStats: 列级统计\n" +
  "      columnStatsComponent: null\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      profilingResultId: 剖析结果ID\n" +
  "      profilingRule: 剖析规则\n" +
  "      profilingRule.displayName: 剖析规则\n" +
  "      profilingRuleId: 剖析规则ID\n" +
  "      remark: 备注\n" +
  "      snapshotTime: 快照时间\n" +
  "      tableStats: 表级统计\n" +
  "      tableStatsComponent: null\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaProfilingRule:\n" +
  "      columns: 剖析列\n" +
  "      columnsComponent: null\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 剖析表ID\n" +
  "      profilingRuleId: 剖析规则ID\n" +
  "      remark: 备注\n" +
  "      results: 剖析结果集\n" +
  "      ruleName: 规则名\n" +
  "      sampleSize: 采样大小\n" +
  "      stats: 统计指标\n" +
  "      statsComponent: null\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaQualityCheckpoint:\n" +
  "      actions: 执行动作\n" +
  "      actionsComponent: null\n" +
  "      checkpointId: 检查点ID\n" +
  "      checkpointName: 检查点名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      metaModule: 元数据模块\n" +
  "      metaModule.displayName: 元数据模块\n" +
  "      metaModuleId: 模块版本ID\n" +
  "      qualityResults: 质量结果集\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      validations: 验证配置\n" +
  "      validationsComponent: null\n" +
  "      version: 数据版本\n" +
  "    NopMetaQualityResult:\n" +
  "      actualValue: 实际值\n" +
  "      checkpoint: 质量检查点\n" +
  "      checkpoint.displayName: 质量检查点\n" +
  "      checkpointId: 检查点ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      details: 详情\n" +
  "      detailsComponent: null\n" +
  "      executeTime: 执行时间\n" +
  "      expectedValue: 期望值\n" +
  "      isFalsePositive: 是否误报\n" +
  "      message: 结果描述\n" +
  "      qualityResultId: 结果ID\n" +
  "      qualityRule: 质量规则\n" +
  "      qualityRule.displayName: 质量规则\n" +
  "      qualityRuleId: 规则ID\n" +
  "      remark: 备注\n" +
  "      runId: 执行批次ID\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaQualityRule:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      entityId: 挂载对象ID\n" +
  "      entityType: 对象类型\n" +
  "      entityType_label: 对象类型\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      params: 参数\n" +
  "      paramsComponent: null\n" +
  "      qualityRuleId: 规则ID\n" +
  "      remark: 备注\n" +
  "      results: 质量结果集\n" +
  "      ruleName: 规则名\n" +
  "      ruleType: 规则类型\n" +
  "      ruleType_label: 规则类型\n" +
  "      severity: 严重级别\n" +
  "      severity_label: 严重级别\n" +
  "      sqlExpression: SQL表达式\n" +
  "      threshold: 阈值\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaQualityScore:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dimensionScores: 维度评分\n" +
  "      dimensionScoresComponent: null\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      overallScore: 总分\n" +
  "      qualityScoreId: 评分ID\n" +
  "      remark: 备注\n" +
  "      ruleSummary: 规则汇总\n" +
  "      ruleSummaryComponent: null\n" +
  "      scoreTime: 评分时间\n" +
  "      trend: 趋势\n" +
  "      trendComponent: null\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaReconciliationConfig:\n" +
  "      autoMatch: 是否自动匹配\n" +
  "      autoMatchThreshold: 自动匹配阈值\n" +
  "      columnName: 待对账列名\n" +
  "      configId: 配置ID\n" +
  "      configName: 配置名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      identifierSpace: 标识符空间\n" +
  "      matchStrategy: 匹配策略\n" +
  "      matchStrategy_label: 匹配策略\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      metaModule: 元数据模块\n" +
  "      metaModule.displayName: 元数据模块\n" +
  "      metaModuleId: 模块版本ID\n" +
  "      remark: 备注\n" +
  "      results: 对账结果集\n" +
  "      targetEntityType: 目标实体类型\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaReconciliationEntity:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      entityId: 实体ID\n" +
  "      entityName: 实体名\n" +
  "      entityType: 实体类型\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      identifierSpace: 标识符空间\n" +
  "      lastSyncedAt: 最后同步时间\n" +
  "      properties: 实体属性\n" +
  "      propertiesComponent: null\n" +
  "      reconEntityId: 对账实体ID\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaReconciliationResult:\n" +
  "      config: 对账配置\n" +
  "      config.displayName: 对账配置\n" +
  "      configId: 配置ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      details: 明细\n" +
  "      detailsComponent: null\n" +
  "      executeTime: 执行时间\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      metaEntity: 实体\n" +
  "      metaEntity.displayName: 实体\n" +
  "      metaEntityId: 逻辑表ID\n" +
  "      remark: 备注\n" +
  "      resultId: 结果ID\n" +
  "      statistics: 统计信息\n" +
  "      statisticsComponent: null\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaSemanticType:\n" +
  "      applicableTo: 适用数据类型\n" +
  "      applicableToComponent: null\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      remark: 备注\n" +
  "      semanticTypeId: 语义类型ID\n" +
  "      typeName: 类型名\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaTag:\n" +
  "      children: 子标签集\n" +
  "      classification: 所属分类\n" +
  "      classification.displayName: 所属分类\n" +
  "      classificationId: 分类ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      deprecated: 是否废弃\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      fullyQualifiedName: 全限定名\n" +
  "      mutuallyExclusive: 子标签互斥\n" +
  "      name: 标签名\n" +
  "      parentTag: 父标签\n" +
  "      parentTag.displayName: 父标签\n" +
  "      parentTagId: 父标签ID\n" +
  "      remark: 备注\n" +
  "      tagId: 标签ID\n" +
  "      tagLabels: 标签标注集\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopMetaTagLabel:\n" +
  "      appliedAt: 标注时间\n" +
  "      appliedBy: 标注人\n" +
  "      approveStatus: 审批状态\n" +
  "      approveStatus_label: 审批状态\n" +
  "      approvedAt: 审批时间\n" +
  "      approvedBy: 审批人\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      entityId: 资产ID\n" +
  "      entityType: 资产类型\n" +
  "      extConfig: 扩展配置\n" +
  "      extConfigComponent: null\n" +
  "      glossaryTerm: 业务术语\n" +
  "      glossaryTerm.displayName: 业务术语\n" +
  "      glossaryTermId: 业务术语ID\n" +
  "      labelType: 标注类型\n" +
  "      labelType_label: 标注类型\n" +
  "      metadata: 扩展元数据\n" +
  "      metadataComponent: null\n" +
  "      reason: 标注理由\n" +
  "      remark: 备注\n" +
  "      source: 标注来源\n" +
  "      source_label: 标注来源\n" +
  "      state: 标注状态\n" +
  "      state_label: 标注状态\n" +
  "      tag: 标签\n" +
  "      tag.displayName: 标签\n" +
  "      tagId: 标签ID\n" +
  "      tagLabelId: 标注ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  ""

///|
///文本常量 i18n_text_78
let i18n_text_78 : String = "\n" +
  "\"x:extends\": _nop-metadata.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_79
let i18n_text_79 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopMetaBusinessDomain:mutation:\n" +
  "      displayName: Modify Meta Business Domain\n" +
  "    FNPT:NopMetaBusinessDomain:query:\n" +
  "      displayName: Query Meta Business Domain\n" +
  "    FNPT:NopMetaCatalog:mutation:\n" +
  "      displayName: Modify Meta Catalog\n" +
  "    FNPT:NopMetaCatalog:query:\n" +
  "      displayName: Query Meta Catalog\n" +
  "    FNPT:NopMetaClassification:mutation:\n" +
  "      displayName: Modify Meta Classification\n" +
  "    FNPT:NopMetaClassification:query:\n" +
  "      displayName: Query Meta Classification\n" +
  "    FNPT:NopMetaDataContract:mutation:\n" +
  "      displayName: Modify Meta Data Contract\n" +
  "    FNPT:NopMetaDataContract:query:\n" +
  "      displayName: Query Meta Data Contract\n" +
  "    FNPT:NopMetaDataProduct:mutation:\n" +
  "      displayName: Modify Meta Data Product\n" +
  "    FNPT:NopMetaDataProduct:query:\n" +
  "      displayName: Query Meta Data Product\n" +
  "    FNPT:NopMetaDataSource:mutation:\n" +
  "      displayName: Modify Meta Datasource\n" +
  "    FNPT:NopMetaDataSource:query:\n" +
  "      displayName: Query Meta Datasource\n" +
  "    FNPT:NopMetaDict:mutation:\n" +
  "      displayName: Modify Meta Dict\n" +
  "    FNPT:NopMetaDict:query:\n" +
  "      displayName: Query Meta Dict\n" +
  "    FNPT:NopMetaDictItem:mutation:\n" +
  "      displayName: Modify Meta Dict Item\n" +
  "    FNPT:NopMetaDictItem:query:\n" +
  "      displayName: Query Meta Dict Item\n" +
  "    FNPT:NopMetaDomain:mutation:\n" +
  "      displayName: Modify Meta Domain\n" +
  "    FNPT:NopMetaDomain:query:\n" +
  "      displayName: Query Meta Domain\n" +
  "    FNPT:NopMetaEntity:mutation:\n" +
  "      displayName: Modify Meta Entity\n" +
  "    FNPT:NopMetaEntity:query:\n" +
  "      displayName: Query Meta Entity\n" +
  "    FNPT:NopMetaEntityDimension:mutation:\n" +
  "      displayName: Modify Meta Entity Dimension\n" +
  "    FNPT:NopMetaEntityDimension:query:\n" +
  "      displayName: Query Meta Entity Dimension\n" +
  "    FNPT:NopMetaEntityField:mutation:\n" +
  "      displayName: Modify Meta Entity Field\n" +
  "    FNPT:NopMetaEntityField:query:\n" +
  "      displayName: Query Meta Entity Field\n" +
  "    FNPT:NopMetaEntityFilter:mutation:\n" +
  "      displayName: Modify Meta Entity Filter\n" +
  "    FNPT:NopMetaEntityFilter:query:\n" +
  "      displayName: Query Meta Entity Filter\n" +
  "    FNPT:NopMetaEntityIndex:mutation:\n" +
  "      displayName: Modify Meta Entity Index\n" +
  "    FNPT:NopMetaEntityIndex:query:\n" +
  "      displayName: Query Meta Entity Index\n" +
  "    FNPT:NopMetaEntityJoin:mutation:\n" +
  "      displayName: Modify Meta Entity Join\n" +
  "    FNPT:NopMetaEntityJoin:query:\n" +
  "      displayName: Query Meta Entity Join\n" +
  "    FNPT:NopMetaEntityMeasure:mutation:\n" +
  "      displayName: Modify Meta Entity Measure\n" +
  "    FNPT:NopMetaEntityMeasure:query:\n" +
  "      displayName: Query Meta Entity Measure\n" +
  "    FNPT:NopMetaEntityMethod:mutation:\n" +
  "      displayName: Modify Meta Entity Method\n" +
  "    FNPT:NopMetaEntityMethod:query:\n" +
  "      displayName: Query Meta Entity Method\n" +
  "    FNPT:NopMetaEntityRelation:mutation:\n" +
  "      displayName: Modify Meta Entity Relation\n" +
  "    FNPT:NopMetaEntityRelation:query:\n" +
  "      displayName: Query Meta Entity Relation\n" +
  "    FNPT:NopMetaEntityUniqueKey:mutation:\n" +
  "      displayName: Modify Meta Entity Unique Key\n" +
  "    FNPT:NopMetaEntityUniqueKey:query:\n" +
  "      displayName: Query Meta Entity Unique Key\n" +
  "    FNPT:NopMetaGlossary:mutation:\n" +
  "      displayName: Modify Meta Glossary\n" +
  "    FNPT:NopMetaGlossary:query:\n" +
  "      displayName: Query Meta Glossary\n" +
  "    FNPT:NopMetaGlossaryTerm:mutation:\n" +
  "      displayName: Modify Meta Glossary Term\n" +
  "    FNPT:NopMetaGlossaryTerm:query:\n" +
  "      displayName: Query Meta Glossary Term\n" +
  "    FNPT:NopMetaLineageEdge:mutation:\n" +
  "      displayName: Modify Meta Lineage Edge\n" +
  "    FNPT:NopMetaLineageEdge:query:\n" +
  "      displayName: Query Meta Lineage Edge\n" +
  "    FNPT:NopMetaManifest:mutation:\n" +
  "      displayName: Modify Meta Manifest\n" +
  "    FNPT:NopMetaManifest:query:\n" +
  "      displayName: Query Meta Manifest\n" +
  "    FNPT:NopMetaMethodArg:mutation:\n" +
  "      displayName: Modify Meta Method Arg\n" +
  "    FNPT:NopMetaMethodArg:query:\n" +
  "      displayName: Query Meta Method Arg\n" +
  "    FNPT:NopMetaModelChangedEvent:mutation:\n" +
  "      displayName: Modify Meta Model Changed Event\n" +
  "    FNPT:NopMetaModelChangedEvent:query:\n" +
  "      displayName: Query Meta Model Changed Event\n" +
  "    FNPT:NopMetaModule:mutation:\n" +
  "      displayName: Modify Meta Module\n" +
  "    FNPT:NopMetaModule:query:\n" +
  "      displayName: Query Meta Module\n" +
  "    FNPT:NopMetaOrmModel:mutation:\n" +
  "      displayName: Modify Meta ORM Model\n" +
  "    FNPT:NopMetaOrmModel:query:\n" +
  "      displayName: Query Meta ORM Model\n" +
  "    FNPT:NopMetaPipeline:mutation:\n" +
  "      displayName: Modify Meta Pipeline\n" +
  "    FNPT:NopMetaPipeline:query:\n" +
  "      displayName: Query Meta Pipeline\n" +
  "    FNPT:NopMetaProfilingResult:mutation:\n" +
  "      displayName: Modify Meta Profiling Result\n" +
  "    FNPT:NopMetaProfilingResult:query:\n" +
  "      displayName: Query Meta Profiling Result\n" +
  "    FNPT:NopMetaProfilingRule:mutation:\n" +
  "      displayName: Modify Meta Profiling Rule\n" +
  "    FNPT:NopMetaProfilingRule:query:\n" +
  "      displayName: Query Meta Profiling Rule\n" +
  "    FNPT:NopMetaQualityCheckpoint:mutation:\n" +
  "      displayName: Modify Meta Quality Checkpoint\n" +
  "    FNPT:NopMetaQualityCheckpoint:query:\n" +
  "      displayName: Query Meta Quality Checkpoint\n" +
  "    FNPT:NopMetaQualityResult:mutation:\n" +
  "      displayName: Modify Meta Quality Result\n" +
  "    FNPT:NopMetaQualityResult:query:\n" +
  "      displayName: Query Meta Quality Result\n" +
  "    FNPT:NopMetaQualityRule:mutation:\n" +
  "      displayName: Modify Meta Quality Rule\n" +
  "    FNPT:NopMetaQualityRule:query:\n" +
  "      displayName: Query Meta Quality Rule\n" +
  "    FNPT:NopMetaQualityScore:mutation:\n" +
  "      displayName: Modify Meta Quality Score\n" +
  "    FNPT:NopMetaQualityScore:query:\n" +
  "      displayName: Query Meta Quality Score\n" +
  "    FNPT:NopMetaReconciliationConfig:mutation:\n" +
  "      displayName: Modify Meta Reconciliation Config\n" +
  "    FNPT:NopMetaReconciliationConfig:query:\n" +
  "      displayName: Query Meta Reconciliation Config\n" +
  "    FNPT:NopMetaReconciliationEntity:mutation:\n" +
  "      displayName: Modify Meta Reconciliation Entity\n" +
  "    FNPT:NopMetaReconciliationEntity:query:\n" +
  "      displayName: Query Meta Reconciliation Entity\n" +
  "    FNPT:NopMetaReconciliationResult:mutation:\n" +
  "      displayName: Modify Meta Reconciliation Result\n" +
  "    FNPT:NopMetaReconciliationResult:query:\n" +
  "      displayName: Query Meta Reconciliation Result\n" +
  "    FNPT:NopMetaSemanticType:mutation:\n" +
  "      displayName: Modify Meta Semantic Type\n" +
  "    FNPT:NopMetaSemanticType:query:\n" +
  "      displayName: Query Meta Semantic Type\n" +
  "    FNPT:NopMetaTag:mutation:\n" +
  "      displayName: Modify Meta Tag\n" +
  "    FNPT:NopMetaTag:query:\n" +
  "      displayName: Query Meta Tag\n" +
  "    FNPT:NopMetaTagLabel:mutation:\n" +
  "      displayName: Modify Meta Tag Label\n" +
  "    FNPT:NopMetaTagLabel:query:\n" +
  "      displayName: Query Meta Tag Label\n" +
  "    NopMetaBusinessDomain-main:\n" +
  "      displayName: Meta Business Domain\n" +
  "    NopMetaCatalog-main:\n" +
  "      displayName: Meta Catalog\n" +
  "    NopMetaClassification-main:\n" +
  "      displayName: Meta Classification\n" +
  "    NopMetaDataContract-main:\n" +
  "      displayName: Meta Data Contract\n" +
  "    NopMetaDataProduct-main:\n" +
  "      displayName: Meta Data Product\n" +
  "    NopMetaDataSource-main:\n" +
  "      displayName: Meta Datasource\n" +
  "    NopMetaDict-main:\n" +
  "      displayName: Meta Dict\n" +
  "    NopMetaDictItem-main:\n" +
  "      displayName: Meta Dict Item\n" +
  "    NopMetaDomain-main:\n" +
  "      displayName: Meta Domain\n" +
  "    NopMetaEntity-main:\n" +
  "      displayName: Meta Entity\n" +
  "    NopMetaEntityDimension-main:\n" +
  "      displayName: Meta Entity Dimension\n" +
  "    NopMetaEntityField-main:\n" +
  "      displayName: Meta Entity Field\n" +
  "    NopMetaEntityFilter-main:\n" +
  "      displayName: Meta Entity Filter\n" +
  "    NopMetaEntityIndex-main:\n" +
  "      displayName: Meta Entity Index\n" +
  "    NopMetaEntityJoin-main:\n" +
  "      displayName: Meta Entity Join\n" +
  "    NopMetaEntityMeasure-main:\n" +
  "      displayName: Meta Entity Measure\n" +
  "    NopMetaEntityMethod-main:\n" +
  "      displayName: Meta Entity Method\n" +
  "    NopMetaEntityRelation-main:\n" +
  "      displayName: Meta Entity Relation\n" +
  "    NopMetaEntityUniqueKey-main:\n" +
  "      displayName: Meta Entity Unique Key\n" +
  "    NopMetaGlossary-main:\n" +
  "      displayName: Meta Glossary\n" +
  "    NopMetaGlossaryTerm-main:\n" +
  "      displayName: Meta Glossary Term\n" +
  "    NopMetaLineageEdge-main:\n" +
  "      displayName: Meta Lineage Edge\n" +
  "    NopMetaManifest-main:\n" +
  "      displayName: Meta Manifest\n" +
  "    NopMetaMethodArg-main:\n" +
  "      displayName: Meta Method Arg\n" +
  "    NopMetaModelChangedEvent-main:\n" +
  "      displayName: Meta Model Changed Event\n" +
  "    NopMetaModule-main:\n" +
  "      displayName: Meta Module\n" +
  "    NopMetaOrmModel-main:\n" +
  "      displayName: Meta ORM Model\n" +
  "    NopMetaPipeline-main:\n" +
  "      displayName: Meta Pipeline\n" +
  "    NopMetaProfilingResult-main:\n" +
  "      displayName: Meta Profiling Result\n" +
  "    NopMetaProfilingRule-main:\n" +
  "      displayName: Meta Profiling Rule\n" +
  "    NopMetaQualityCheckpoint-main:\n" +
  "      displayName: Meta Quality Checkpoint\n" +
  "    NopMetaQualityResult-main:\n" +
  "      displayName: Meta Quality Result\n" +
  "    NopMetaQualityRule-main:\n" +
  "      displayName: Meta Quality Rule\n" +
  "    NopMetaQualityScore-main:\n" +
  "      displayName: Meta Quality Score\n" +
  "    NopMetaReconciliationConfig-main:\n" +
  "      displayName: Meta Reconciliation Config\n" +
  "    NopMetaReconciliationEntity-main:\n" +
  "      displayName: Meta Reconciliation Entity\n" +
  "    NopMetaReconciliationResult-main:\n" +
  "      displayName: Meta Reconciliation Result\n" +
  "    NopMetaSemanticType-main:\n" +
  "      displayName: Meta Semantic Type\n" +
  "    NopMetaTag-main:\n" +
  "      displayName: Meta Tag\n" +
  "    NopMetaTagLabel-main:\n" +
  "      displayName: Meta Tag Label\n" +
  "    test-orm-nop-metadata:\n" +
  "      displayName: Test nop-metadata\n" +
  ""

///|
///文本常量 i18n_text_80
let i18n_text_80 : String = "\n" +
  "\"x:extends\": _nop-metadata-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_81
let i18n_text_81 : String = "entity:\n" +
  "  label:\n" +
  "    NopReportDataset: Dataset\n" +
  "    NopReportDatasetAuth: Dataset Auth\n" +
  "    NopReportDatasetRef: Dataset Ref\n" +
  "    NopReportDatasource: Report DataSource\n" +
  "    NopReportDatasourceAuth: Datasource Auth\n" +
  "    NopReportDefinition: Report Definition\n" +
  "    NopReportDefinitionAuth: Report Auth\n" +
  "    NopReportResultFile: Report Result File\n" +
  "    NopReportSubDataset: Sub Dataset\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopReportDataset:\n" +
  "      sid: Dataset ID\n" +
  "      dsName: Dataset Name\n" +
  "      isSingleRow: Is Single Row\n" +
  "      description: Description\n" +
  "      dsType: Dataset Type\n" +
  "      datasourceId: Datasource ID\n" +
  "      dsText: Dataset Text\n" +
  "      dsMeta: Dataset Meta\n" +
  "      dsConfig: Dataset Config\n" +
  "      filterRule: Filter Rule\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dsTextComponent: null\n" +
  "      dsMetaComponent: null\n" +
  "      dsConfigComponent: null\n" +
  "    NopReportDatasetAuth:\n" +
  "      dsId: Dataset ID\n" +
  "      roleId: Role Id\n" +
  "      permissions: Permissions\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopReportDatasetRef:\n" +
  "      rptId: Report ID\n" +
  "      dsId: Dataset ID\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      reportDefinition: Report Definition\n" +
  "      reportDefinition.rptNo: Report Definition\n" +
  "    NopReportDatasource:\n" +
  "      sid: SID\n" +
  "      name: Name\n" +
  "      datasourceType: Type\n" +
  "      datasourceConfig: Config\n" +
  "      status: Status\n" +
  "      remark: Remark\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      datasourceAuths: DataSource Auths\n" +
  "    NopReportDatasourceAuth:\n" +
  "      sid: SID\n" +
  "      datasourceId: DataSource ID\n" +
  "      roleId: Role Id\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      reportDatasource: Report Datasource\n" +
  "    NopReportDefinition:\n" +
  "      rptId: Report ID\n" +
  "      rptNo: Report No.\n" +
  "      rptName: Report Name\n" +
  "      description: Description\n" +
  "      rptText: Report Text\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      reportAuths: Report Auths\n" +
  "      datasetRefs: Dataset Refs\n" +
  "    NopReportDefinitionAuth:\n" +
  "      sid: SID\n" +
  "      rptId: Report ID\n" +
  "      roleId: Role Id\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      reportDefinition: Report Definition\n" +
  "      reportDefinition.rptNo: Report Definition\n" +
  "    NopReportResultFile:\n" +
  "      sid: SID\n" +
  "      fileName: File Name\n" +
  "      fileType: File Type\n" +
  "      filePath: File Path\n" +
  "      fileLength: File Length\n" +
  "      bizDate: Biz Date\n" +
  "      rptId: Report ID\n" +
  "      rptParams: Report Params\n" +
  "      status: Status\n" +
  "      description: Description\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      reportDefinition: Report Definition\n" +
  "      reportDefinition.rptNo: Report Definition\n" +
  "    NopReportSubDataset:\n" +
  "      sid: SID\n" +
  "      dsId: Dataset ID\n" +
  "      subDsId: Sub Dataset ID\n" +
  "      joinFields: Join Fields\n" +
  "      dsParams: Dataset Params\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      reportDataset: Report Dataset\n" +
  "      reportDataset.dsName: Report Dataset\n" +
  "      reportSubDataset: Sub Report Dataset\n" +
  "      reportSubDataset.dsName: Sub Report Dataset\n" +
  ""

///|
///文本常量 i18n_text_82
let i18n_text_82 : String = "\n" +
  "\"x:extends\": _nop-report.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_83
let i18n_text_83 : String = "entity:\n" +
  "  label:\n" +
  "    NopReportDataset: 数据集定义\n" +
  "    NopReportDatasetAuth: 数据集权限\n" +
  "    NopReportDatasetRef: 报表引用数据源\n" +
  "    NopReportDatasource: 数据源定义\n" +
  "    NopReportDatasourceAuth: 数据源访问权限\n" +
  "    NopReportDefinition: 报表定义\n" +
  "    NopReportDefinitionAuth: Report访问权限\n" +
  "    NopReportResultFile: 报表结果文件\n" +
  "    NopReportSubDataset: 子数据源\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopReportDataset:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      datasourceId: 数据源ID\n" +
  "      description: 描述\n" +
  "      dsConfig: 数据集配置\n" +
  "      dsConfigComponent: null\n" +
  "      dsMeta: 数据集元数据\n" +
  "      dsMetaComponent: null\n" +
  "      dsName: 数据集名称\n" +
  "      dsText: 数据集文本\n" +
  "      dsTextComponent: null\n" +
  "      dsType: 数据集类型\n" +
  "      filterRule: 过滤规则\n" +
  "      isSingleRow: 是否单行\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopReportDatasetAuth:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dsId: 主键\n" +
  "      permissions: 许可权限\n" +
  "      remark: 备注\n" +
  "      roleId: 角色ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopReportDatasetRef:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dsId: 数据集ID\n" +
  "      remark: 备注\n" +
  "      reportDefinition: 报表定义\n" +
  "      reportDefinition.rptNo: 报表定义\n" +
  "      rptId: 报表主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopReportDatasource:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      datasourceAuths: 数据源权限\n" +
  "      datasourceConfig: 数据源配置\n" +
  "      datasourceType: 数据源类型\n" +
  "      name: 数据源名称\n" +
  "      remark: 备注说明\n" +
  "      sid: 主键ID\n" +
  "      status: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopReportDatasourceAuth:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      datasourceId: 数据源ID\n" +
  "      remark: 备注\n" +
  "      reportDatasource: 数据源定义\n" +
  "      roleId: 角色ID\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopReportDefinition:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      datasetRefs: 报表引用数据源\n" +
  "      description: 描述\n" +
  "      remark: 备注\n" +
  "      reportAuths: 报表访问权限\n" +
  "      rptId: 主键\n" +
  "      rptName: 报表名称\n" +
  "      rptNo: 报表编号\n" +
  "      rptText: 报表文件\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopReportDefinitionAuth:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      remark: 备注\n" +
  "      reportDefinition: 报表定义\n" +
  "      reportDefinition.rptNo: 报表定义\n" +
  "      roleId: 角色ID\n" +
  "      rptId: 报表ID\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopReportResultFile:\n" +
  "      bizDate: 业务日期\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      description: 描述\n" +
  "      fileLength: 文件长度\n" +
  "      fileName: 文件名称\n" +
  "      filePath: 文件路径\n" +
  "      fileType: 文件类型\n" +
  "      remark: 备注\n" +
  "      reportDefinition: 报表定义\n" +
  "      reportDefinition.rptNo: 报表定义\n" +
  "      rptId: 报表ID\n" +
  "      rptParams: 报表参数\n" +
  "      sid: 主键\n" +
  "      status: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopReportSubDataset:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dsId: 数据集ID\n" +
  "      dsParams: 子数据集参数\n" +
  "      joinFields: 关联字段\n" +
  "      remark: 备注\n" +
  "      reportDataset: 数据集定义\n" +
  "      reportDataset.dsName: 数据集定义\n" +
  "      reportSubDataset: 子数据集定义\n" +
  "      reportSubDataset.dsName: 子数据集定义\n" +
  "      sid: 主键\n" +
  "      subDsId: 子数据集ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  ""

///|
///文本常量 i18n_text_84
let i18n_text_84 : String = "\n" +
  "\"x:extends\": _nop-report.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_85
let i18n_text_85 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopReportDataset:mutation:\n" +
  "      displayName: Modify Dataset\n" +
  "    FNPT:NopReportDataset:query:\n" +
  "      displayName: Query Dataset\n" +
  "    FNPT:NopReportDatasetAuth:mutation:\n" +
  "      displayName: Modify Dataset Auth\n" +
  "    FNPT:NopReportDatasetAuth:query:\n" +
  "      displayName: Query Dataset Auth\n" +
  "    FNPT:NopReportDatasetRef:mutation:\n" +
  "      displayName: Modify Dataset Ref\n" +
  "    FNPT:NopReportDatasetRef:query:\n" +
  "      displayName: Query Dataset Ref\n" +
  "    FNPT:NopReportDatasource:mutation:\n" +
  "      displayName: Modify Report DataSource\n" +
  "    FNPT:NopReportDatasource:query:\n" +
  "      displayName: Query Report DataSource\n" +
  "    FNPT:NopReportDatasourceAuth:mutation:\n" +
  "      displayName: Modify Datasource Auth\n" +
  "    FNPT:NopReportDatasourceAuth:query:\n" +
  "      displayName: Query Datasource Auth\n" +
  "    FNPT:NopReportDefinition:mutation:\n" +
  "      displayName: Modify Report Definition\n" +
  "    FNPT:NopReportDefinition:query:\n" +
  "      displayName: Query Report Definition\n" +
  "    FNPT:NopReportDefinitionAuth:mutation:\n" +
  "      displayName: Modify Report Auth\n" +
  "    FNPT:NopReportDefinitionAuth:query:\n" +
  "      displayName: Query Report Auth\n" +
  "    FNPT:NopReportResultFile:mutation:\n" +
  "      displayName: Modify Report Result File\n" +
  "    FNPT:NopReportResultFile:query:\n" +
  "      displayName: Query Report Result File\n" +
  "    FNPT:NopReportSubDataset:mutation:\n" +
  "      displayName: Modify Sub Dataset\n" +
  "    FNPT:NopReportSubDataset:query:\n" +
  "      displayName: Query Sub Dataset\n" +
  "    NopReportDataset-main:\n" +
  "      displayName: Dataset\n" +
  "    NopReportDatasetAuth-main:\n" +
  "      displayName: Dataset Auth\n" +
  "    NopReportDatasetRef-main:\n" +
  "      displayName: Dataset Ref\n" +
  "    NopReportDatasource-main:\n" +
  "      displayName: Report DataSource\n" +
  "    NopReportDatasourceAuth-main:\n" +
  "      displayName: Datasource Auth\n" +
  "    NopReportDefinition-main:\n" +
  "      displayName: Report Definition\n" +
  "    NopReportDefinitionAuth-main:\n" +
  "      displayName: Report Auth\n" +
  "    NopReportResultFile-main:\n" +
  "      displayName: Report Result File\n" +
  "    NopReportSubDataset-main:\n" +
  "      displayName: Sub Dataset\n" +
  "    test-orm-nop-report:\n" +
  "      displayName: Test nop-report\n" +
  ""

///|
///文本常量 i18n_text_86
let i18n_text_86 : String = "\n" +
  "\"x:extends\": _nop-report-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_87
let i18n_text_87 : String = "entity:\n" +
  "  label:\n" +
  "    NopRetryAttempt: Retry Attempt\n" +
  "    NopRetryDeadLetter: Retry Dead Letter\n" +
  "    NopRetryPolicy: Retry Policy\n" +
  "    NopRetryRecord: Retry Record\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopRetryAttempt:\n" +
  "      sid: Primary Key\n" +
  "      recordId: Record ID\n" +
  "      attemptNo: Attempt Number\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      startTime: Start Time\n" +
  "      endTime: End Time\n" +
  "      durationMs: Duration (Milliseconds)\n" +
  "      errorCode: Error Code\n" +
  "      errorMessage: Error Message\n" +
  "      errorStack: Error Stack\n" +
  "      clientAddress: Client Address\n" +
  "      reason: Reason\n" +
  "      requestPayloadSnapshot: Request Payload Snapshot\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      record: Record\n" +
  "      requestPayloadSnapshotComponent: null\n" +
  "    NopRetryDeadLetter:\n" +
  "      sid: Primary Key\n" +
  "      namespaceId: Namespace ID\n" +
  "      groupId: Group ID\n" +
  "      policyId: Policy ID\n" +
  "      recordId: Record ID\n" +
  "      idempotentId: Idempotent ID\n" +
  "      executorName: Executor Name\n" +
  "      requestPayload: Request Payload\n" +
  "      failureCode: Failure Code\n" +
  "      failureMessage: Failure Message\n" +
  "      errorStack: Error Stack\n" +
  "      finalStatus: Final Status\n" +
  "      finalStatus_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      serviceName: Service Name\n" +
  "      serviceMethod: Service Method\n" +
  "      record: Record\n" +
  "      requestPayloadComponent: null\n" +
  "    NopRetryPolicy:\n" +
  "      sid: Primary Key\n" +
  "      namespaceId: Namespace ID\n" +
  "      groupId: Group ID\n" +
  "      name: Policy Name\n" +
  "      status: Status\n" +
  "      immediateRetryCount: Immediate Retry Count\n" +
  "      immediateRetryIntervalMs: Immediate Retry Interval (Milliseconds)\n" +
  "      maxRetryCount: Max Retry Count\n" +
  "      backoffStrategy: Backoff Strategy\n" +
  "      backoffStrategy_label: null\n" +
  "      initialIntervalMs: Initial Interval (Milliseconds)\n" +
  "      maxIntervalMs: Max Interval (Milliseconds)\n" +
  "      jitterRatio: Jitter Ratio\n" +
  "      deadlineTimeoutMs: Deadline Timeout (Milliseconds)\n" +
  "      blockStrategy: Block Strategy\n" +
  "      blockStrategy_label: null\n" +
  "      callbackEnabled: Callback Enabled\n" +
  "      callbackTriggerType: Callback Trigger Type\n" +
  "      callbackTriggerType_label: null\n" +
  "      callbackPolicyId: Callback Policy ID\n" +
  "      ownerId: Owner ID\n" +
  "      description: Description\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      retryingTimeoutMs: Retrying Lock Timeout (Milliseconds)\n" +
  "    NopRetryRecord:\n" +
  "      sid: Primary Key\n" +
  "      namespaceId: Namespace ID\n" +
  "      groupId: Group ID\n" +
  "      policyId: Policy ID\n" +
  "      idempotentId: Idempotent ID\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      retryCount: Retry Count\n" +
  "      maxRetryCount: Max Retry Count\n" +
  "      nextTriggerTime: Next Trigger Time\n" +
  "      partitionIndex: Partition Index\n" +
  "      executorName: Executor Name\n" +
  "      requestPayload: Request Payload\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      serviceName: Service Name\n" +
  "      serviceMethod: Service Method\n" +
  "      policy: Policy\n" +
  "      requestPayloadComponent: null\n" +
  "dict:\n" +
  "  label:\n" +
  "    retry/retry-record-status: Retry Record Status\n" +
  "    retry/retry-attempt-status: Retry Attempt Status\n" +
  "    retry/backoff-strategy: Backoff Strategy\n" +
  "    retry/block-strategy: Block Strategy\n" +
  "    retry/callback-trigger-type: Callback Trigger Type\n" +
  "dict.option.label:\n" +
  "  retry/retry-record-status:\n" +
  "    '0': Pending\n" +
  "    '1': Retrying\n" +
  "    '2': Completed\n" +
  "    '4': Suspended\n" +
  "  retry/retry-attempt-status:\n" +
  "    '0': Waiting\n" +
  "    '1': Running\n" +
  "    '2': Success\n" +
  "    '3': Failed\n" +
  "    '4': Stopped\n" +
  "    '5': Canceled\n" +
  "  retry/backoff-strategy:\n" +
  "    '1': Fixed Interval\n" +
  "    '2': Exponential Backoff\n" +
  "  retry/block-strategy:\n" +
  "    '1': Discard\n" +
  "    '2': Overwrite\n" +
  "  retry/callback-trigger-type:\n" +
  "    '1': On Success\n" +
  "    '2': On Failure\n" +
  "    '3': Always\n" +
  ""

///|
///文本常量 i18n_text_88
let i18n_text_88 : String = "\n" +
  "\"x:extends\": _nop-retry.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_89
let i18n_text_89 : String = "entity:\n" +
  "  label:\n" +
  "    NopRetryAttempt: 重试尝试\n" +
  "    NopRetryDeadLetter: 重试死信\n" +
  "    NopRetryPolicy: 重试策略\n" +
  "    NopRetryRecord: 重试记录\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopRetryAttempt:\n" +
  "      attemptNo: 尝试序号\n" +
  "      clientAddress: 客户端地址\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      durationMs: 持续时间(毫秒)\n" +
  "      endTime: 结束时间\n" +
  "      errorCode: 错误码\n" +
  "      errorMessage: 错误消息\n" +
  "      errorStack: 错误堆栈\n" +
  "      reason: 原因\n" +
  "      record: 记录\n" +
  "      recordId: 记录ID\n" +
  "      requestPayloadSnapshot: 请求参数快照\n" +
  "      requestPayloadSnapshotComponent: null\n" +
  "      sid: 主键\n" +
  "      startTime: 开始时间\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 更新时间\n" +
  "      updatedBy: 更新人\n" +
  "      version: 版本\n" +
  "    NopRetryDeadLetter:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      errorStack: 错误堆栈\n" +
  "      executorName: 执行器名称\n" +
  "      failureCode: 失败码\n" +
  "      failureMessage: 失败消息\n" +
  "      finalStatus: 最终状态\n" +
  "      finalStatus_label: 最终状态\n" +
  "      groupId: 组ID\n" +
  "      idempotentId: 幂等ID\n" +
  "      namespaceId: 命名空间ID\n" +
  "      policyId: 策略ID\n" +
  "      record: 记录\n" +
  "      recordId: 记录ID\n" +
  "      requestPayload: 请求参数\n" +
  "      requestPayloadComponent: null\n" +
  "      serviceMethod: 服务方法\n" +
  "      serviceName: 服务名\n" +
  "      sid: 主键\n" +
  "      updateTime: 更新时间\n" +
  "      updatedBy: 更新人\n" +
  "      version: 版本\n" +
  "    NopRetryPolicy:\n" +
  "      backoffStrategy: 退避策略\n" +
  "      backoffStrategy_label: 退避策略\n" +
  "      blockStrategy: 阻塞策略\n" +
  "      blockStrategy_label: 阻塞策略\n" +
  "      callbackEnabled: 启用回调\n" +
  "      callbackPolicyId: 回调策略ID\n" +
  "      callbackTriggerType: 回调触发类型\n" +
  "      callbackTriggerType_label: 回调触发类型\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      deadlineTimeoutMs: 截止超时(毫秒)\n" +
  "      description: 描述\n" +
  "      groupId: 组ID\n" +
  "      immediateRetryCount: 立刻重试次数\n" +
  "      immediateRetryIntervalMs: 立刻重试间隔(毫秒)\n" +
  "      initialIntervalMs: 初始间隔(毫秒)\n" +
  "      jitterRatio: 抖动比例\n" +
  "      maxIntervalMs: 最大间隔(毫秒)\n" +
  "      maxRetryCount: 最大重试次数\n" +
  "      name: 策略名称\n" +
  "      namespaceId: 命名空间ID\n" +
  "      ownerId: 所有者ID\n" +
  "      retryingTimeoutMs: 执行中锁定超时(毫秒)\n" +
  "      sid: 主键\n" +
  "      status: 状态\n" +
  "      updateTime: 更新时间\n" +
  "      updatedBy: 更新人\n" +
  "      version: 版本\n" +
  "    NopRetryRecord:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      executorName: 执行器名称\n" +
  "      groupId: 组ID\n" +
  "      idempotentId: 幂等ID\n" +
  "      maxRetryCount: 最大重试次数\n" +
  "      namespaceId: 命名空间ID\n" +
  "      nextTriggerTime: 下次触发时间\n" +
  "      partitionIndex: 分区索引\n" +
  "      policy: 策略\n" +
  "      policyId: 策略ID\n" +
  "      requestPayload: 请求参数\n" +
  "      requestPayloadComponent: null\n" +
  "      retryCount: 重试次数\n" +
  "      serviceMethod: 服务方法\n" +
  "      serviceName: 服务名\n" +
  "      sid: 主键\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 更新时间\n" +
  "      updatedBy: 更新人\n" +
  "      version: 版本\n" +
  ""

///|
///文本常量 i18n_text_90
let i18n_text_90 : String = "\n" +
  "\"x:extends\": _nop-retry.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_91
let i18n_text_91 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopRetryAttempt:mutation:\n" +
  "      displayName: Modify Retry Attempt\n" +
  "    FNPT:NopRetryAttempt:query:\n" +
  "      displayName: Query Retry Attempt\n" +
  "    FNPT:NopRetryDeadLetter:mutation:\n" +
  "      displayName: Modify Retry Dead Letter\n" +
  "    FNPT:NopRetryDeadLetter:query:\n" +
  "      displayName: Query Retry Dead Letter\n" +
  "    FNPT:NopRetryPolicy:mutation:\n" +
  "      displayName: Modify Retry Policy\n" +
  "    FNPT:NopRetryPolicy:query:\n" +
  "      displayName: Query Retry Policy\n" +
  "    FNPT:NopRetryRecord:mutation:\n" +
  "      displayName: Modify Retry Record\n" +
  "    FNPT:NopRetryRecord:query:\n" +
  "      displayName: Query Retry Record\n" +
  "    NopRetryAttempt-main:\n" +
  "      displayName: Retry Attempt\n" +
  "    NopRetryDeadLetter-main:\n" +
  "      displayName: Retry Dead Letter\n" +
  "    NopRetryPolicy-main:\n" +
  "      displayName: Retry Policy\n" +
  "    NopRetryRecord-main:\n" +
  "      displayName: Retry Record\n" +
  "    test-orm-nop-retry:\n" +
  "      displayName: Test nop-retry\n" +
  ""

///|
///文本常量 i18n_text_92
let i18n_text_92 : String = "\n" +
  "\"x:extends\": _nop-retry-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_93
let i18n_text_93 : String = "entity:\n" +
  "  label:\n" +
  "    NopRuleDefinition: Rule Definition\n" +
  "    NopRuleInput: null\n" +
  "    NopRuleLog: Rule Log\n" +
  "    NopRuleNode: Rule Node\n" +
  "    NopRuleOutput: null\n" +
  "    NopRuleOutputValue: null\n" +
  "    NopRuleRole: Rule Role\n" +
  "    RuleKeyBean: Rule Key\n" +
  "    RuleLogMessageBean: Rule Log Message\n" +
  "    RuleMetaBean: Rule Meta\n" +
  "    RuleRequestBean: Rule Request\n" +
  "    RuleResultBean: Rule Response\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopRuleDefinition:\n" +
  "      ruleId: RULE ID\n" +
  "      ruleName: Rule Name\n" +
  "      ruleVersion: Rule Version\n" +
  "      displayName: DisplayName\n" +
  "      ruleGroup: Group Name\n" +
  "      ruleType: Rule Type\n" +
  "      ruleType_label: null\n" +
  "      description: Description\n" +
  "      modelText: Model Text\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      ruleNodes: Rule Nodes\n" +
  "      ruleRoles: Rule Roles\n" +
  "      modelTextXmlComponent: null\n" +
  "      ruleInputs: null\n" +
  "      ruleOutputs: null\n" +
  "      beforeExecute: null\n" +
  "      importFile: null\n" +
  "      rootRuleNodes: null\n" +
  "      decisionMatrix: null\n" +
  "    NopRuleInput:\n" +
  "      name: null\n" +
  "      displayName: null\n" +
  "      type: null\n" +
  "      mandatory: null\n" +
  "      computed: null\n" +
  "      defaultExpr: null\n" +
  "      description: null\n" +
  "      schema: null\n" +
  "    NopRuleLog:\n" +
  "      sid: SID\n" +
  "      ruleId: RULE ID\n" +
  "      logLevel: Log Level\n" +
  "      logLevel_label: null\n" +
  "      logMsg: Log Message\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      ruleDefinition: Rule Definition\n" +
  "      ruleDefinition.displayName: Rule Definition\n" +
  "    NopRuleNode:\n" +
  "      sid: SID\n" +
  "      ruleId: Rule ID\n" +
  "      label: Label\n" +
  "      sortNo: Sort No\n" +
  "      predicate: PREDICATE\n" +
  "      predicateMap: null\n" +
  "      predicateLabel: null\n" +
  "      outputs: Outputs\n" +
  "      outputsMap: null\n" +
  "      parentId: Parent ID\n" +
  "      isLeaf: Is Leaf\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      parent: Parent Node\n" +
  "      parent.label: Parent Node\n" +
  "      ruleDefinition: Rule Definition\n" +
  "      ruleDefinition.displayName: Rule Definition\n" +
  "      children: Children\n" +
  "      predicateComponent: null\n" +
  "      outputsComponent: null\n" +
  "    NopRuleOutput:\n" +
  "      name: null\n" +
  "      displayName: null\n" +
  "      type: null\n" +
  "      aggregate: null\n" +
  "      description: null\n" +
  "      schema: null\n" +
  "    NopRuleOutputValue:\n" +
  "      name: null\n" +
  "      valueExpr: null\n" +
  "    NopRuleRole:\n" +
  "      sid: SID\n" +
  "      ruleId: Rule ID\n" +
  "      roleId: Role ID\n" +
  "      isAdmin: Is Admin\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      ruleDefinition: Rule Definition\n" +
  "      ruleDefinition.displayName: Rule Definition\n" +
  "    RuleKeyBean:\n" +
  "      ruleName: Rule Name\n" +
  "      ruleVersion: Rule Version\n" +
  "    RuleLogMessageBean:\n" +
  "      logTime: Log Time\n" +
  "      message: Message\n" +
  "      ruleNodeId: Rule Node Id\n" +
  "      ruleNodeLabel: Rule Node Label\n" +
  "      context: Context\n" +
  "    RuleMetaBean:\n" +
  "      ruleName: Rule Name\n" +
  "      ruleVersion: Rule Version\n" +
  "      displayName: Display Name\n" +
  "      description: Description\n" +
  "      inputs: Inputs\n" +
  "      outputs: Outputs\n" +
  "    RuleRequestBean:\n" +
  "      ruleName: Rule Name\n" +
  "      ruleVersion: Rule Version\n" +
  "      inputs: Inputs\n" +
  "    RuleResultBean:\n" +
  "      ruleName: Rule Name\n" +
  "      ruleVersion: Rule Version\n" +
  "      ruleMatch: Rule Match\n" +
  "      outputs: Outputs\n" +
  "      logMessages: Log Messages\n" +
  "dict:\n" +
  "  label:\n" +
  "    rule/rule-type: Rule Type\n" +
  ""

///|
///文本常量 i18n_text_94
let i18n_text_94 : String = "\n" +
  "\"x:extends\": _nop-rule.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_95
let i18n_text_95 : String = "entity:\n" +
  "  label:\n" +
  "    NopRuleDefinition: 规则模型定义\n" +
  "    NopRuleInput: null\n" +
  "    NopRuleLog: 规则执行日志\n" +
  "    NopRuleNode: 规则节点\n" +
  "    NopRuleOutput: null\n" +
  "    NopRuleOutputValue: null\n" +
  "    NopRuleRole: 规则角色\n" +
  "    RuleKeyBean: 规则唯一标识\n" +
  "    RuleLogMessageBean: 日志消息\n" +
  "    RuleMetaBean: 规则元数据\n" +
  "    RuleRequestBean: 规则执行请求\n" +
  "    RuleResultBean: 规则执行结果\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopRuleDefinition:\n" +
  "      beforeExecute: 初始化代码\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      decisionMatrix: 决策矩阵配置\n" +
  "      description: 描述\n" +
  "      displayName: 显示名称\n" +
  "      importFile: Excel规则文件\n" +
  "      modelText: 模型文本\n" +
  "      modelTextXmlComponent: null\n" +
  "      remark: 备注\n" +
  "      rootRuleNodes: 决策树配置\n" +
  "      ruleGroup: 规则分组\n" +
  "      ruleId: 主键\n" +
  "      ruleInputs: 输入变量\n" +
  "      ruleName: 规则名称\n" +
  "      ruleNodes: 规则节点\n" +
  "      ruleOutputs: 输出变量\n" +
  "      ruleRoles: 规则角色\n" +
  "      ruleType: 规则类型\n" +
  "      ruleType_label: 规则类型\n" +
  "      ruleVersion: 规则版本\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopRuleInput:\n" +
  "      computed: 是否计算值\n" +
  "      defaultExpr: 缺省值\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      mandatory: 是否非空\n" +
  "      name: 变量名\n" +
  "      schema: null\n" +
  "      type: 类型\n" +
  "    NopRuleLog:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      logLevel: 日志级别\n" +
  "      logLevel_label: 日志级别\n" +
  "      logMsg: 日志消息\n" +
  "      ruleDefinition: 规则定义\n" +
  "      ruleDefinition.displayName: 规则定义\n" +
  "      ruleId: 规则ID\n" +
  "      sid: 日志ID\n" +
  "    NopRuleNode:\n" +
  "      children: 子节点\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      isLeaf: 是否叶子节点\n" +
  "      label: 显示标签\n" +
  "      outputs: 输出结果\n" +
  "      outputsComponent: null\n" +
  "      outputsMap: 输出值\n" +
  "      parent: 父节点\n" +
  "      parent.label: 父节点\n" +
  "      parentId: 父ID\n" +
  "      predicate: 判断条件\n" +
  "      predicateComponent: null\n" +
  "      predicateLabel: 判断条件\n" +
  "      predicateMap: 判断条件\n" +
  "      remark: 备注\n" +
  "      ruleDefinition: 规则定义\n" +
  "      ruleDefinition.displayName: 规则定义\n" +
  "      ruleId: 规则ID\n" +
  "      sid: SID\n" +
  "      sortNo: 排序序号\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopRuleOutput:\n" +
  "      aggregate: 聚合方式\n" +
  "      description: 描述\n" +
  "      displayName: 显示名\n" +
  "      name: 变量名\n" +
  "      schema: null\n" +
  "      type: 类型\n" +
  "    NopRuleOutputValue:\n" +
  "      name: 变量名\n" +
  "      valueExpr: 变量表达式\n" +
  "    NopRuleRole:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      isAdmin: 是否管理者\n" +
  "      remark: 备注\n" +
  "      roleId: Role ID\n" +
  "      ruleDefinition: 规则定义\n" +
  "      ruleDefinition.displayName: 规则定义\n" +
  "      ruleId: Rule ID\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    RuleKeyBean:\n" +
  "      ruleName: 规则名称\n" +
  "      ruleVersion: 规则版本\n" +
  "    RuleLogMessageBean:\n" +
  "      context: 上下文\n" +
  "      logTime: 日志时间\n" +
  "      message: 消息\n" +
  "      ruleNodeId: 规则节点Id\n" +
  "      ruleNodeLabel: 规则节点标题\n" +
  "    RuleMetaBean:\n" +
  "      description: 描述\n" +
  "      displayName: 显示名称\n" +
  "      inputs: 输入数据类型\n" +
  "      outputs: 输出数据类型\n" +
  "      ruleName: 规则名称\n" +
  "      ruleVersion: 规则版本\n" +
  "    RuleRequestBean:\n" +
  "      inputs: 输入参数\n" +
  "      ruleName: 规则名称\n" +
  "      ruleVersion: 规则版本\n" +
  "    RuleResultBean:\n" +
  "      logMessages: 日志消息\n" +
  "      outputs: 输出结果\n" +
  "      ruleMatch: 是否匹配\n" +
  "      ruleName: 规则名称\n" +
  "      ruleVersion: 规则版本\n" +
  ""

///|
///文本常量 i18n_text_96
let i18n_text_96 : String = "\n" +
  "\"x:extends\": _nop-rule.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_97
let i18n_text_97 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopRuleDefinition:mutation:\n" +
  "      displayName: Modify Rule Definition\n" +
  "    FNPT:NopRuleDefinition:query:\n" +
  "      displayName: Query Rule Definition\n" +
  "    FNPT:NopRuleLog:mutation:\n" +
  "      displayName: Modify Rule Log\n" +
  "    FNPT:NopRuleLog:query:\n" +
  "      displayName: Query Rule Log\n" +
  "    FNPT:NopRuleNode:mutation:\n" +
  "      displayName: Modify Rule Node\n" +
  "    FNPT:NopRuleNode:query:\n" +
  "      displayName: Query Rule Node\n" +
  "    FNPT:NopRuleRole:mutation:\n" +
  "      displayName: Modify Rule Role\n" +
  "    FNPT:NopRuleRole:query:\n" +
  "      displayName: Query Rule Role\n" +
  "    NopRuleDefinition-main:\n" +
  "      displayName: Rule Definition\n" +
  "    NopRuleLog-main:\n" +
  "      displayName: Rule Log\n" +
  "    NopRuleNode-main:\n" +
  "      displayName: Rule Node\n" +
  "    NopRuleRole-main:\n" +
  "      displayName: Rule Role\n" +
  "    test-orm-nop-rule:\n" +
  "      displayName: Test nop-rule\n" +
  ""

///|
///文本常量 i18n_text_98
let i18n_text_98 : String = "\n" +
  "\"x:extends\": _nop-rule-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_99
let i18n_text_99 : String = "nop.err.ai.coder.headers-and-data-not-match: \"The number of columns in headers and data do not match: headers={headers},data={data}\"\n" +
  "nop.err.ai.coder.unknown-sql-type: \"Unknown SQL type: {sqlType}\"\n" +
  "nop.err.ai.file-content.no-path: \"File object does not have a path attribute specified\"\n" +
  "nop.err.ai.invalid-expr-var-name: \"Invalid variable name in prompt expression: {varName}\"\n" +
  "nop.err.ai.mandatory-input-is-empty: \"Input parameter {inputName} cannot be empty\"\n" +
  "nop.err.ai.mandatory-output-is-empty: \"Output parameter {outputName} cannot be empty\"\n" +
  "nop.err.ai.no-var-in-scope: \"Variable does not exist in the context: {varName}\"\n" +
  "nop.err.ai.prompt-empty-expr: \"Prompt expression content is empty\"\n" +
  "nop.err.ai.prompt-expr-prefix-unknown: \"Undefined prompt expression prefix: {prefix}\"\n" +
  "nop.err.ai.prompt-unclosed-expr: \"Parentheses in the prompt expression are not correctly matched\"\n" +
  "nop.err.ai.prompt-var-not-defined: \"The prompt uses an undefined variable: {varName}\"\n" +
  "nop.err.ai.service.http-error: \"LLM {llmName} call failed, HTTP status code={httpStatus}\"\n" +
  "nop.err.ai.service.invalid-response: \"The result returned by the LLM is incorrect\"\n" +
  "nop.err.ai.service.no-base-url: \"LLM {llmName} has no baseUrl configuration specified\"\n" +
  "nop.err.ai.service.no-default-llms: \"No LLM was specified for the call, and no default LLM is configured via nop.ai.service.default-llm\"\n" +
  "nop.err.ai.service.option-not-set: \"Option {optionName} is not set for LLM {llmName}\"\n" +
  "nop.err.ai.service.result-invalid-end-line: \"The result line returned by the LLM does not match the expected pattern\"\n" +
  "nop.err.ai.service.result-invalid-number: \"The result returned by the LLM is not a number: name={name},value={value}\"\n" +
  "nop.err.ai.service.result-is-empty: \"The result returned by the LLM is empty\"\n" +
  "nop.err.ai.service.result-no-expected-part: \"The result returned by the LLM does not match the expected pattern, missing content: {expected}\"\n" +
  "nop.err.ai.unknown-tool-call: \"The called tool is not registered: {toolName}\"\n" +
  "nop.err.antlr.common.parse-fail: \"Parse failed\"\n" +
  "nop.err.antlr.lexer-parse-fail: \"Lexer parsing failed: {source}\"\n" +
  "nop.err.antlr.not-end-properly: \"Statement did not end properly\"\n" +
  "nop.err.antlr.string-literal-not-end: \"String literal parsing failed, end delimiter not found: {source}\"\n" +
  "nop.err.antlr4.grammar.duplicate-prop-label: \"Property name is not unique, different alternatives must specify different altLabels\"\n" +
  "nop.err.antlr4.grammar.invalid-ast-assign-option: \"The format of astAssign must be '[propertyName]' or '[propertyName]:[propertyValue]', astAssign={astAssign}\"\n" +
  "nop.err.antlr4.grammar.invalid-ast-node-name: \"Unknown AST node: {astNodeName}\"\n" +
  "nop.err.antlr4.grammar.invalid-ast-prop: \"Property [{propName}] is not defined for AST node [{astNodeName}]\"\n" +
  "nop.err.antlr4.grammar.invalid-list-element: \"List elements can only be simple RuleRef definitions\"\n" +
  "nop.err.antlr4.grammar.invalid-list-rule-name: \"The name of list rule [{ruleName}] should end with '_'. All rules not ending with '_' must return an AST node\"\n" +
  "nop.err.antlr4.grammar.list-element-not-ast-node: \"List rule [{ruleName}] only supports parsing into a list of AST nodes. The element rule name [{elementRule}] cannot end with '_'\"\n" +
  "nop.err.antlr4.grammar.list-rule-not-allow-prop: \"Rule [{ruleName}] does not support parsing property [{propName}]. As a list rule, it only supports marking list elements via the 'e' property\"\n" +
  "nop.err.antlr4.grammar.not-allow-multiple-alt: \"Multiple alternatives are not allowed within the rule\"\n" +
  "nop.err.antlr4.grammar.resource-path-not-file: \"Resource path [{path}] must correspond to a local file path\"\n" +
  "nop.err.antlr4.grammar.rule-alternative-is-not-ast-node: \"All sub-rules of [{ruleName}] must resolve to AST nodes\"\n" +
  "nop.err.antlr4.grammar.rule-with-ast-prop-must-be-ast-node: \"The parsing rule [{ruleName}] with an astProp attribute must correspond to an AST node; its name cannot end with '_'\"\n" +
  "nop.err.antlr4.grammar.rule-with-ast-prop-must-be-single-terminal: \"The parsing rule [{ruleName}] with an astProp attribute must correspond to a single terminal symbol\"\n" +
  "nop.err.antlr4.grammar.unknown-rule-ref: \"Unknown rule name: {ruleName}\"\n" +
  "nop.err.antlr4.grammar.unsupported-rule: \"[{ruleName}] corresponds to an unsupported rule type\"\n" +
  "nop.err.antlr4.invalid-grammar: \"Syntax error in grammar definition file [{path}]\"\n" +
  "nop.err.api.annotation-prop-not-allow-empty: \"Property [{propName}] of annotation [{className}] cannot be empty\"\n" +
  "nop.err.api.beans.invalid-offset-limit-string: \"Invalid format for offset,limit range string: {value}\"\n" +
  "nop.err.api.beans.source-location-string: \"Invalid SourceLocation string format: {value}\"\n" +
  "nop.err.api.check.invalid-argument: \"Invalid argument\"\n" +
  "nop.err.api.check.invalid-position-index: \"Index [{index}] is out of bounds for size {size}\"\n" +
  "nop.err.api.check.obj-is-frozen: \"Object is frozen and cannot be modified\"\n" +
  "nop.err.api.check.value-not-equals: \"Actual value [{actual}] does not equal expected value [{expected}]\"\n" +
  "nop.err.api.config.value-type-not-allow-change: \"The data type specified when getting a configuration item must be consistent with its definition and cannot be changed\"\n" +
  "nop.err.api.config.var-convert-to-type-fail: \"Configuration item ({var}) type conversion failed: value={value}, targetType={targetType}\"\n" +
  "nop.err.api.context-already-closed: \"Context object is already closed and cannot be updated: seq={seq}\"\n" +
  "nop.err.api.context-timeout: \"Context execution timed out\"\n" +
  "nop.err.api.context.provider-already-initialized: \"ContextProvider is already initialized and cannot be initialized again\"\n" +
  "nop.err.api.context.provider-not-initialized: \"ContextProvider has not been initialized or has been destroyed\"\n" +
  "nop.err.api.convert-to-type-fail: \"Data type conversion error, cannot convert value [{value}] to type [{targetType}]\"\n" +
  "nop.err.api.convert.converter-already-registered: \"A converter for the target type [{targetType}] is already registered\"\n" +
  "nop.err.api.convert.invalid-geo-point-string: \"Invalid geo point format: {value}\"\n" +
  "nop.err.api.convert.invalid-geo-point-wkt-string: \"Invalid geo point format: {value}, expected format is POINT(x y)\"\n" +
  "nop.err.api.exceptions.break: \"Break from the current function\"\n" +
  "nop.err.api.exceptions.duplicate-singleton-exception-code: \"Duplicate singleton exception code: [{errorCode}]\"\n" +
  "nop.err.api.exceptions.timeout: \"Timeout\"\n" +
  "nop.err.api.filter-bean-no-op: \"Filter bean has no operator set\"\n" +
  "nop.err.api.invalid-locale-header: \"Invalid Locale header format\"\n" +
  "nop.err.api.ioc.bean-container-not-initialized: \"IoC container has not been initialized\"\n" +
  "nop.err.api.json.provider-not-initialized: \"No JSON provider has been registered\"\n" +
  "nop.err.api.json.tree-bean-invalid-attr-name: \"The attribute name [{attrName}] for TreeBean is not a valid XML name\"\n" +
  "nop.err.api.json.tree-bean-invalid-tag-name: \"The tag name [{tagName}] for TreeBean is not a valid XML name\"\n" +
  "nop.err.api.message.invalid-integer: \"The [{header}] field in the message header is not an integer type\"\n" +
  "nop.err.api.message.invalid-timeout-out-header: \"The timeout field in the message header has an invalid format\"\n" +
  "nop.err.api.no-service-name-header: \"The request header does not contain the nop-svc-name setting\"\n" +
  "nop.err.api.selection-duplicate-field: \"Duplicate field name in selection: {propName}\"\n" +
  "nop.err.api.template-var-not-allow-null: \"The value of variable [{varName}] in template string [{message}] cannot be null\"\n" +
  "nop.err.api.timeout-expired: \"Service call timed out\"\n" +
  "nop.err.api.unknown-bean-for-name: \"No bean named [{beanName}] found\"\n" +
  "nop.err.api.unknown-bean-for-type: \"No bean of type [{beanType}] found\"\n" +
  "nop.err.api.validate.check-fail: |-\n" +
  "  \"Validation failed:\n" +
  "  {errors}\"\n" +
  "nop.err.api.wrap: \"Wrapped exception\"\n" +
  "nop.err.auth.no-data-auth: \"No permission to access the specified entity of type [{bizObjName}]\"\n" +
  "nop.err.auth.no-data-auth-after-update: \"The update operation cannot change the data permissions of the object, causing the current user to be unable to access it\"\n" +
  "nop.err.auth.no-permission: \"No access permission\"\n" +
  "nop.err.auth.no-permission-for-field: \"No access permission for field [{fieldName}]\"\n" +
  "nop.err.auth.no-role: \"No access permission\"\n" +
  "nop.err.auth.no-user-context: \"No logged-in user context, access denied\"\n" +
  "nop.err.autotest.check-deleted-row-fail: \"Data validation failed: The record with id [{id}] in table [{tableName}] was not deleted\"\n" +
  "nop.err.autotest.check-match-fail: \"Execution result does not match expectations\"\n" +
  "nop.err.autotest.check-output-fail: \"Output file [{fileName}] does not match the recorded file\"\n" +
  "nop.err.autotest.check-sql-result-fail: \"SQL validation failed: {sql}\"\n" +
  "nop.err.autotest.expect-error: \"Code should have thrown an exception and not reached this point\"\n" +
  "nop.err.autotest.no-dao-for-table: \"No DAO object found for database table [{tableName}]\"\n" +
  "nop.err.autotest.not-expect-data: \"Output [{fileName}] is not the expected result: expected={expected},output={output}\"\n" +
  "nop.err.autotest.output-row-not-exists: \"Data validation failed: The record with id [{id}] in table [{tableName}] does not exist\"\n" +
  "nop.err.autotest.row-no-id: \"Data row [{rowNumber}] in file [{file}] has no id\"\n" +
  "nop.err.autotest.snapshot-finished: \"Snapshot recording finished successfully. You can now enable the recorded snapshot data for replay testing with @EnableSnapshot\"\n" +
  "nop.err.autotest.test-class-no-local-db-annotation: \"Test method [{testMethod}] requires localDb mode, so @NopTestConfig(localDb=true) must be added to the test class [{testClass}]\"\n" +
  "nop.err.autotest.unknown-file: \"File [{filePath}] does not exist\"\n" +
  "nop.err.batch.cancel-load: \"Batch loading was canceled\"\n" +
  "nop.err.batch.cancel-process: \"Batch processing was canceled\"\n" +
  "nop.err.batch.invalid-history-store-bean: \"The historyStore bean configuration for the batch task is invalid\"\n" +
  "nop.err.batch.persist-var-convert-type-fail: \"Type conversion failed for state variable [{varName}]\"\n" +
  "nop.err.batch.processor-is-null: \"The processor configuration for the batch task cannot be null\"\n" +
  "nop.err.batch.processing-items-not-empty: \"There are still unprocessed records when the batch task completes, the record status is inconsistent with the actual processing progress\"\n" +
  "nop.err.batch.output-file-exists-on-recovery: \"The output file already exists and is not empty when resuming from a checkpoint, continuing would truncate the output of already completed records. Move or delete the output file first, or use a different output path\"\n" +
  "nop.err.batch.rate-limit-acquire-timeout: \"Failed to acquire enough permits within the rate limit timeout, the rate limit configuration may be too low\"\n" +
  "nop.err.batch.task-exceed-start-limit: \"Batch task [{taskName}-{taskKey}] has exceeded the start limit and cannot be started again\"\n" +
  "nop.err.batch.task-invalid-consumer: \"Invalid consumer type for batch task\"\n" +
  "nop.err.batch.task-invalid-loader: \"Invalid loader type for batch task\"\n" +
  "nop.err.batch.task-invalid-processor: \"Invalid processor type for batch task\"\n" +
  "nop.err.batch.task-name-empty: \"Batch task name is empty\"\n" +
  "nop.err.batch.task-no-loader: \"Batch task has no loader defined\"\n" +
  "nop.err.batch.task-null-writer: \"Batch task has no valid writer defined\"\n" +
  "nop.err.batch.task-not-allow-start-when-completed: \"Batch task [{taskName}-{taskKey}] has status [{taskStatus}], it is already completed and cannot be started again\"\n" +
  "nop.err.batch.task-not-allow-start-when-exist-running-instance: \"Batch task [{taskName}-{taskKey}] has status [{taskStatus}], it has not yet finished and cannot be started again\"\n" +
  "nop.err.batch.task-not-allow-start-when-killed: \"Batch task [{taskName}-{taskKey}] has status [{taskStatus}], it has been killed and cannot be started again\"\n" +
  "nop.err.batch.too-many-processing-items: \"Too many records being processed, there might be a memory leak\"\n" +
  "nop.err.batch.write-file-fail: \"Failed to write to file\"\n" +
  "nop.err.biz.obj-pk-not-simple: \"The primary key of object [{objName}] is not a simple type\"\n" +
  "nop.err.biz.prop-no-biz-obj-name-attr: \"Property [{propName}] of object [{bizObjName}] is not configured with the bizObjName parameter, unable to locate its associated business object\"\n" +
  "nop.err.cli.dir-not-contains-task-file: \"The directory does not contain any task files with the .xrun extension\"\n" +
  "nop.err.cli.file-not-exists: \"File does not exist: {path}\"\n" +
  "nop.err.cli.file-not-task-file: \"The extension of the task file must be .xrun\"\n" +
  "nop.err.cli.model-object-no-xdsl-schema: \"The model object does not have the x:schema attribute set, conversion to XML format is not supported\"\n" +
  "nop.err.cli.unknown-script: \"Script file not found: {path}\"\n" +
  "nop.err.cli.unregistered-component-model: \"The format of the model file is not registered in the component manager and cannot be parsed: {path}\"\n" +
  "nop.err.codegen.gen-aop-proxy-fail: \"Failed to generate AOP proxy class\"\n" +
  "nop.err.codegen.import-class-conflicted: \"Imported class names [{className1}] and [className2] conflict\"\n" +
  "nop.err.codegen.invalid-code-visibility: \"Invalid code visibility enum value: {text}\"\n" +
  "nop.err.codegen.invalid-json-type: \"The value of j:type attribute should be list: [{text}]\"\n" +
  "nop.err.codegen.method-decl-conflicted: \"Method definitions [{methodName1}] and [methodName2] conflict\"\n" +
  "nop.err.codegen.path-not-allow-starts-with-or-ends-with-blank: \"Path cannot start or end with a blank space\"\n" +
  "nop.err.codegen.static-import-conflicted: \"Static import domains [{staticImport1}] and [staticImport2] conflict\"\n" +
  "nop.err.codegen.unknown-model-type: \"The type of model file [{fileName}] is not registered. This may be due to missing dependencies. For example, parsing orm.xlsx model files requires introducing the nop-ooxml-xlsx and nop-orm packages, while parsing api.xlsx requires the nop-graphql-core package\"\n" +
  "nop.err.commons.bytes.convert-to-byte-string-fail: \"Failed to convert value of type [{srcType}] to ByteString type\"\n" +
  "nop.err.commons.cache.duplicate-registration: \"Failed to register cache, a cache with the same name already exists: {cacheName}\"\n" +
  "nop.err.commons.collections.can-not-transform-to-iterator: \"Conversion to Iterator interface is not supported\"\n" +
  "nop.err.commons.collections.iterator-eof: \"Iterator has reached the end and cannot be moved further\"\n" +
  "nop.err.commons.collections.not-list: \"Object of type [{class}] cannot be converted to a collection type\"\n" +
  "nop.err.commons.collections.not-support-stream: \"Conversion to Stream interface is not supported\"\n" +
  "nop.err.commons.concurrent.queue-full: \"Queue is full\"\n" +
  "nop.err.commons.concurrent.rate-limiter-acquire-count-must-be-less-than-high-watermark: \"The number of resources to acquire [{count}] must be less than the high watermark value [{highWatermark}]\"\n" +
  "nop.err.commons.concurrent.stop-pooled-thread: \"Stopping thread in thread pool\"\n" +
  "nop.err.commons.concurrent.unknown-thread-pool: \"Unknown thread pool [{name}]\"\n" +
  "nop.err.commons.file.acquire-lock-fail: \"Failed to acquire file lock: {path}\"\n" +
  "nop.err.commons.file.acquire-lock-timeout: \"Timed out while acquiring file lock: {path}\"\n" +
  "nop.err.commons.functional.partition-function-is-not-defined-at: \"No function definition found for the current parameter [{class}]\"\n" +
  "nop.err.commons.functional.undefined-handler-for-request-action: \"No handler defined for request [{action}]\"\n" +
  "nop.err.commons.functional.undefined-handler-for-request-type: \"No handler defined for request type [{class}]\"\n" +
  "nop.err.commons.io.copy-dest-not-directory: \"Destination for directory copy already exists and is not a directory\"\n" +
  "nop.err.commons.io.copy-dest-not-file: \"Destination for file copy already exists and is not a file, cannot be overwritten\"\n" +
  "nop.err.commons.io.create-file-fail: \"Failed to create file: {path}\"\n" +
  "nop.err.commons.io.input-size-exceed-limit: \"Input stream size exceeds the limit [{limit}]\"\n" +
  "nop.err.commons.io.not-find-expected-byte: \"End of stream reached, did not read the expected byte [{expected}]\"\n" +
  "nop.err.commons.io.peek-count-exceed-limit: \"Internal buffer does not support peeking [{peekCount}] characters ahead\"\n" +
  "nop.err.commons.io.size-exceed-limit: \"Data stream size exceeds the maximum limit: {maxSize}\"\n" +
  "nop.err.commons.io.unexpected-eof: \"Stream is closed, cannot read more data\"\n" +
  "nop.err.commons.io.url-not-resolve-to-file: \"URL cannot be resolved to a file object: {url}\"\n" +
  "nop.err.commons.lang.null-attribute-value: \"The value of attribute [{attrName}] is null\"\n" +
  "nop.err.commons.list-not-allow-duplicate-key: \"Duplicate unique keys are not allowed for list elements\"\n" +
  "nop.err.commons.list-not-allow-null-element: \"List elements cannot be null\"\n" +
  "nop.err.commons.load-class-not-expected-type: \"Loaded class [{className}] is not of the expected type: {expectedType}\"\n" +
  "nop.err.commons.lock.acquire-fail: \"Failed to acquire lock [{resourceId}]\"\n" +
  "nop.err.commons.lock.invalid-expire-time: \"Expiration time must be a positive number\"\n" +
  "nop.err.commons.lock.invalid-lease-time: \"Lease time must be a positive number\"\n" +
  "nop.err.commons.lock.invalid-wait-time: \"Wait time must be a positive number\"\n" +
  "nop.err.commons.lock.not-allow-reentrant: \"Lock is not reentrant\"\n" +
  "nop.err.commons.math.not-comparable: \"v1[{v1}] or v2[{v2}] is not a numeric type and they cannot be compared\"\n" +
  "nop.err.commons.net.invalid-ip-string: \"Invalid IP address: {ip}\"\n" +
  "nop.err.commons.net.unknown-host: \"Failed to resolve host: {host}\"\n" +
  "nop.err.commons.reflect.new-instance-fail: \"Failed to create object instance: class={class}\"\n" +
  "nop.err.commons.service.not-active: \"Service [{service}] is not in an active state and cannot provide service\"\n" +
  "nop.err.commons.service.not-allow-start-after-stopped: \"Service [{service}] cannot be restarted after being stopped\"\n" +
  "nop.err.commons.text.buf-limit-exceed-length: \"The value of parameter limit[{limit}] cannot exceed the length of the string array [{length}]\"\n" +
  "nop.err.commons.text.buf-start-exceed-limit: \"The value of parameter start cannot exceed limit[{limit}]\"\n" +
  "nop.err.commons.text.illegal-hex-string: \"Not a valid hexadecimal string\"\n" +
  "nop.err.commons.text.invalid-marker-range: \"The position of the marker object is outside the text range\"\n" +
  "nop.err.commons.text.invalid-unicode: \"Invalid unicode character encoding\"\n" +
  "nop.err.commons.text.invalid-uuid-range: \"UUID length must be between 1 and 64 bytes\"\n" +
  "nop.err.commons.text.marker-count-mismatch: \"The number of marker objects does not match the expectation\"\n" +
  "nop.err.commons.text.marker-pos-conflict: \"The positions of marker objects cannot overlap\"\n" +
  "nop.err.commons.text.number-starts-with-zero: \"Number representation starting with zero, e.g., 03\"\n" +
  "nop.err.commons.text.scan-blank-expected: \"The current character is not a whitespace separator\"\n" +
  "nop.err.commons.text.scan-comment-not-end: \"Comment end marker [{expected}] not found\"\n" +
  "nop.err.commons.text.scan-illegal-escape-char: \"Illegal escape character [{cur}], at position: {readerState}\"\n" +
  "nop.err.commons.text.scan-invalid-char: \"Invalid character [{cur}]\"\n" +
  "nop.err.commons.text.scan-invalid-double-string: \"Invalid double-precision floating-point number: {value}\"\n" +
  "nop.err.commons.text.scan-invalid-escape-unicode: \"Invalid Unicode escape character [{cur}], at position: {readerState}\"\n" +
  "nop.err.commons.text.scan-invalid-float-string: \"Invalid single-precision floating-point number: {value}\"\n" +
  "nop.err.commons.text.scan-invalid-hex-int-string: \"Invalid hexadecimal integer string: {value}\"\n" +
  "nop.err.commons.text.scan-invalid-long-string: \"Invalid integer string: {value}\"\n" +
  "nop.err.commons.text.scan-invalid-number-string: \"Invalid number string: {value}\"\n" +
  "nop.err.commons.text.scan-invalid-prop-path: \"Invalid property name [{value}], at position: {readerState}\"\n" +
  "nop.err.commons.text.scan-invalid-var: \"Invalid variable name [{value}], at position: {readerState}\"\n" +
  "nop.err.commons.text.scan-invalid-xml-name: \"Invalid XML name: {value}\"\n" +
  "nop.err.commons.text.scan-next-until-unexpected-eof: \"Matching character [{expected}] not found\"\n" +
  "nop.err.commons.text.scan-not-allow-two-separator-in-xml-name: \"Consecutive .:- separators are not allowed in Nop XML names: {value}\"\n" +
  "nop.err.commons.text.scan-not-digit: \"Not a valid digit character: {cur}\"\n" +
  "nop.err.commons.text.scan-not-end-properly: \"Encountered an invalid character, parsing failed\"\n" +
  "nop.err.commons.text.scan-not-hex-char: \"Not a valid hexadecimal digit character: {cur}\"\n" +
  "nop.err.commons.text.scan-number-not-init: \"The parsed number [{value}] is not an integer type\"\n" +
  "nop.err.commons.text.scan-read-fail: \"Failed to read data\"\n" +
  "nop.err.commons.text.scan-string-not-end: \"String did not end properly\"\n" +
  "nop.err.commons.text.scan-token-end-expected: \"Separator missing between tokens. Current position: {readerState}\"\n" +
  "nop.err.commons.text.scan-token-incomplete: \"Token did not end properly\"\n" +
  "nop.err.commons.text.scan-unexpected-char: \"The next character read is not the expected character [{expected}], at position: {readerState}\"\n" +
  "nop.err.commons.text.scan-unexpected-str: \"The following string read is not the expected string [{expected}], at position: {readerState}\"\n" +
  "nop.err.commons.text.scan-unexpected-token: \"The following string read is not the expected identifier [{expected}], at position: {readerState}\"\n" +
  "nop.err.commons.text.trie-key-already-exists: \"Trie key cannot be duplicated\"\n" +
  "nop.err.commons.type.invalid-type-index: \"Invalid type index: {index}\"\n" +
  "nop.err.commons.type.unknown-type-name: \"Unknown data type: {name}\"\n" +
  "nop.err.commons.unknown-binary-scalar-type: \"Unknown binary scalar type: {typeName}, allowed types are: {allowedNames}\"\n" +
  "nop.err.commons.utils.duplicate-param-name-is-not-allowed-in-simple-query: \"Simple Query encoding does not allow duplicate parameter names: [{paramName}]\"\n" +
  "nop.err.commons.utils.file-write-conflict: \"Concurrent file write conflict: {path}\"\n" +
  "nop.err.commons.utils.invalid-quoted-string: \"Invalid quoted string format: {str}. The string must start and end with a quote character\"\n" +
  "nop.err.commons.utils.invalid-url: \"Invalid URL format: {url}\"\n" +
  "nop.err.commons.utils.url-open-stream-fail: \"Failed to open stream from URL: {url}\"\n" +
  "nop.err.concurrent.cycle-already-begin: \"A process is already running, another one cannot be started\"\n" +
  "nop.err.config.invalid-config-bean-name: \"Invalid configuration bean name: {configName}\"\n" +
  "nop.err.config.missing-application-name: \"Missing configuration item nop.application.name\"\n" +
  "nop.err.config.missing-bootstrap-file: \"Missing configuration file: {resourcePath}\"\n" +
  "nop.err.config.value-not-allow-list: \"The value of configuration item [{configName}] cannot be a collection type, only a primitive data type or a Map type\"\n" +
  "nop.err.config.value-type-not-same-as-defined: \"The type [{valueType}] of configuration value [{configName}] is not consistent with the defined type [{defineType}]\"\n" +
  "nop.err.convert.no-converter-from-type-to-type: \"No converter from type {fromFileType} to type {toFileType}\"\n" +
  "nop.err.convert.no-document-object-builder-for-file-type: \"No document object builder defined for file type: {fileType}\"\n" +
  "nop.err.core.ast-is-read-only: \"The AST is marked as read-only and cannot be modified\"\n" +
  "nop.err.core.ast-parent-already-bound: \"The AST node is already bound to another parent. A node is not allowed to have multiple parents\"\n" +
  "nop.err.core.bean.set-by-index-not-in-range: \"The parameter [{index}] of setByIndex is out of valid range\"\n" +
  "nop.err.core.bean.unknown-prop: \"Property [{propName}] does not exist on class [{className}]\"\n" +
  "nop.err.core.class-no-default-constructor: \"Class [className] does not have a default constructor\"\n" +
  "nop.err.core.component.cache.duplicate-registration: \"Failed to register cache, a cache with the same name already exists: {cacheName}\"\n" +
  "nop.err.core.component.dep-stack-contains-loop: \"Circular dependencies between components are not allowed\"\n" +
  "nop.err.core.component.invalid-file-type: \"The file type [{fileType}] for model [{modelType}] is invalid. Only fileExt or xxx.fileExt formats are allowed\"\n" +
  "nop.err.core.component.invalid-model-path: \"Invalid model path format: {resourcePath}\"\n" +
  "nop.err.core.component.load-model-not-exist: \"Model file does not exist: {resourcePath}\"\n" +
  "nop.err.core.component.model-file-type-conflict: \"Models of type [{modelType}] and [{modelType2}] have the same file type [{fileType}]\"\n" +
  "nop.err.core.component.model-transformer-already-exists: \"A transformer from type [fromModelType] to type [toModelType] already exists\"\n" +
  "nop.err.core.component.no-component-generator: \"No component generator specified for model of type [{modelType}]\"\n" +
  "nop.err.core.component.no-exp-path-strategy: \"No component path generation strategy specified for model of type [{modelType}]\"\n" +
  "nop.err.core.component.not-allow-change: \"The model object is frozen and cannot be modified: {resourcePath}\"\n" +
  "nop.err.core.component.not-composite-component: \"The object is not a composite component type and does not support getting subcomponents via the sub parameter\"\n" +
  "nop.err.core.component.parse-missing-resource: \"The resource file to be parsed does not exist: {resourcePath}\"\n" +
  "nop.err.core.component.resource-cache-return-null: \"Loading resource file returned null: {resourcePath}\"\n" +
  "nop.err.core.component.undefined-component-model-transform: \"Component model [{modelType}] has no transform of type [{transform}] defined, cannot convert to the specified type\"\n" +
  "nop.err.core.component.unknown-component-file-type: \"Unknown component file type: {fileType}\"\n" +
  "nop.err.core.component.unknown-file-type-for-model-type: \"Model [{modelType}] does not support file type [{fileType}]\"\n" +
  "nop.err.core.component.unknown-model-file-type: \"Unknown model file type: {fileType}\"\n" +
  "nop.err.core.component.unknown-model-type: \"Unknown model type: {modelType}\"\n" +
  "nop.err.core.context.broken-context-stack: \"leaveContext and enterContext must be called in pairs\"\n" +
  "nop.err.core.delta-merge-node-not-inherit: \"The node at path [{jsonPath}] does not have a corresponding inheritable parent node\"\n" +
  "nop.err.core.dict.build-dict-from-enum-fail: \"Failed to load enum class [{className}]\"\n" +
  "nop.err.core.dict.not-valid-enum-class: \"[{className}] is not a valid enum class'\"\n" +
  "nop.err.core.dict.unknown-dict: \"Unknown dictionary: {dictName}\"\n" +
  "nop.err.core.dynamic.object-duplicate-prop: \"Duplicate properties are not allowed in dynamic objects: propName={propName},oldValue={oldValue},newValue={newValue}\"\n" +
  "nop.err.core.dynamic.object-empty-prop-name: \"The property name of a dynamic object cannot be empty\"\n" +
  "nop.err.core.dynamic.object-unknown-method: \"Dynamic object does not support method: {methodName}\"\n" +
  "nop.err.core.dynamic.object-unknown-prop: \"Dynamic object does not support property: {propName}\"\n" +
  "nop.err.core.eval.disabled-eval-scope: \"The scope has been disabled, this method cannot be accessed\"\n" +
  "nop.err.core.eval.frame.not-supported-operation: \"This operation is not supported\"\n" +
  "nop.err.core.eval.function-name-must-starts-with-lower-case: \"Function names must start with a lowercase letter\"\n" +
  "nop.err.core.eval.output-text-fail: \"Failed to output text\"\n" +
  "nop.err.core.eval.unknown-global-var: \"Undefined global variable: {name}'\"\n" +
  "nop.err.core.filter.filter-sql-op-invalid-value-type: \"The value attribute of the SQL filter condition is not a SQL data type: {value}\"\n" +
  "nop.err.core.filter.invalid-value-format: \"The value [{value}] of property [{name}] has an incorrect format\"\n" +
  "nop.err.core.filter.no-name-arg: \"The condition of type [{op}] did not specify a variable name parameter\"\n" +
  "nop.err.core.filter.op-is-null: \"The condition type is not specified\"\n" +
  "nop.err.core.filter.op-not-allow-content: \"A condition node only allows child nodes, not text content\"\n" +
  "nop.err.core.filter.unknown-op: \"Unsupported condition type: {op}\"\n" +
  "nop.err.core.i18n.duplicated-message-key: \"Duplicate definition for i18n message key [{key}]: locA={locA},valueA={valueA},locB={locB},valueB={valueB}\"\n" +
  "nop.err.core.i18n.invalid-message-value: \"The value [{value}] of i18n message key [{key}] is not a string type\"\n" +
  "nop.err.core.json-value-not-node: \"Value cannot be converted to XNode type\"\n" +
  "nop.err.core.json.bind-expr-invalid-type: \"Unrecognized binding expression type: {type}\"\n" +
  "nop.err.core.json.bind-options-not-string: \"The parameter of a binding expression of type [{type}] must be a string\"\n" +
  "nop.err.core.json.bind-options-not-valid-vpath: \"The parameter of a binding expression of type [{type}] must be a virtual file path\"\n" +
  "nop.err.core.json.doc-not-end-properly: \"JSON document did not end properly\"\n" +
  "nop.err.core.json.duplicate-key: \"Duplicate property name [{key}] in JSON object\"\n" +
  "nop.err.core.json.eval-bind-expr-fail: \"Failed to execute JSON data binding expression [{expr}] for key [{key}]\"\n" +
  "nop.err.core.json.flatten-key-conflict: \"Duplicate key [{key}] found when flattening JSON by nested key\"\n" +
  "nop.err.core.json.json-writer-is-closed: \"JsonWriter is closed\"\n" +
  "nop.err.core.json.list-is-readonly: \"Read-only list cannot be modified\"\n" +
  "nop.err.core.json.map-is-readonly: \"Read-only map cannot be modified\"\n" +
  "nop.err.core.json.match-no-pattern: \"Extra field [{valuePath}] with value [{value}] exists in the JSON data\"\n" +
  "nop.err.core.json.match-no-value: \"Missing value for field [{valuePath}], expected format is [{pattern}]\"\n" +
  "nop.err.core.json.only-data-bean-is-serializable: \"Only data types marked as DataBean are allowed for JSON serialization\"\n" +
  "nop.err.core.json.prop-not-string: \"The value of property [{propName}] is not a string type\"\n" +
  "nop.err.core.json.serialize-state-fail: \"JSON serialization state error\"\n" +
  "nop.err.core.json.strict-mode.key-not-double-quoted: \"Standard JSON syntax requires Map keys to be enclosed in double quotes\"\n" +
  "nop.err.core.json.strict-mode.string-not-double-quoted: \"Standard JSON syntax requires strings to be enclosed in double quotes\"\n" +
  "nop.err.core.json.string-not-end-properly: \"String did not end properly\"\n" +
  "nop.err.core.json.transform-to-xml-fail: \"Failed to convert JSON object to XNode format\"\n" +
  "nop.err.core.json.unexpected-char: \"Incorrect JSON file format\"\n" +
  "nop.err.core.json.unexpected-exp-extends-result-type: \"The data type generated by x:exp-extends must be List<Map> or Map, but the current result type is [{className}]\"\n" +
  "nop.err.core.json.unknown-bean-prop: \"Property [{propName}] is not defined on the JSON object\"\n" +
  "nop.err.core.json.unknown-deserializer-for-bean: \"The deserializer [{deserializer}] specified for class [{className}] is not registered\"\n" +
  "nop.err.core.json.unknown-deserializer-for-prop: \"The deserializer [{deserializer}] specified for property [{propName}] of class [{className}] is not registered\"\n" +
  "nop.err.core.json.unknown-serializer-for-bean: \"The serializer [{serializer}] specified for class [{className}] is not registered\"\n" +
  "nop.err.core.json.unknown-serializer-for-prop: \"The serializer [{serializer}] specified for property [{propName}] of class [{className}] is not registered\"\n" +
  "nop.err.core.json.value-not-match: \"The value [{value}] of field [{valuePath}] is not the expected value [{expected}]\"\n" +
  "nop.err.core.json.value-not-serializable: \"JSON serialization failed, encountered a non-serializable value\"\n" +
  "nop.err.core.json.value-pattern-not-match: \"The value [{value}] of field [{valuePath}] does not match the pattern [{expected}]\"\n" +
  "nop.err.core.json.value-size-not-match: \"The collection size [{size}] for field [{valuePath}] is not the expected value [{expected}]\"\n" +
  "nop.err.core.lang.ast-node-invalid-identifier: \"[{identifier}] is not a valid variable identifier'\"\n" +
  "nop.err.core.lang.ast-node-not-allow-multiple-parent: \"An AST node is not allowed to have multiple parent nodes\"\n" +
  "nop.err.core.lang.ast-node-not-allow-parent: \"An AST node should not have a parent node\"\n" +
  "nop.err.core.lang.ast-node-prop-no-enough-items: \"The minimum number of items for property [{propName}] of AST node [{astNode}] must be greater than {minItems}\"\n" +
  "nop.err.core.lang.ast-node-prop-not-allow-empty: \"Property [{propName}] of AST node [{astNode}] cannot be empty\"\n" +
  "nop.err.core.lang.ast-node-prop-too-many-items: \"The maximum number of items for property [{propName}] of AST node [{astNode}] exceeds the limit: {maxItems}\"\n" +
  "nop.err.core.lang.handler-exceed-max-nested-level: \"Nesting level exceeds the limit: maxLevel={maxLevel}\"\n" +
  "nop.err.core.lang.handler-state-already-completed: \"The handler has already entered the completed state and cannot continue processing\"\n" +
  "nop.err.core.lang.handler-state-incomplete: \"Incorrect processing state, did not end normally\"\n" +
  "nop.err.core.loop.same-var-and-src: \"The loop variable name [{varName}] and the source variable name [{srcName}] cannot be the same\"\n" +
  "nop.err.core.loop.src-var-not-defined: \"The source variable [{srcName}] has not been defined\"\n" +
  "nop.err.core.loop.var-is-already-define: \"The variable [{varName}] is already defined and cannot be redefined\"\n" +
  "nop.err.core.loop.var-not-defined: \"The loop variable [{varName}] is not defined in NestedLoop\"\n" +
  "nop.err.core.no-api-service-context: \"Missing API service context\"\n" +
  "nop.err.core.no-tenant-id: \"Tenant ID is not set in the context environment\"\n" +
  "nop.err.core.query.invalid-order-by-sql: \"Invalid order by statement format\"\n" +
  "nop.err.core.reflect.aop-init-method-model-fail: \"Failed to init method models for AOP proxy class [{className}]\"\n" +
  "nop.err.core.reflect.bean-class-no-factory-method: \"{className} class has no factory method defined and is not an enum class'\"\n" +
  "nop.err.core.reflect.bean-no-class-for-type: \"No implementation class found for type {typeValue}'\"\n" +
  "nop.err.core.reflect.bean-no-default-constructor: \"Class [{className}] has no default constructor\"\n" +
  "nop.err.core.reflect.bean-not-collection-for-getter: \"Failed to get collection element, {bean} is not a collection type object\"\n" +
  "nop.err.core.reflect.bean-not-collection-for-setter: \"Failed to set collection element, {bean} is not a collection type object\"\n" +
  "nop.err.core.reflect.bean-prop-alias-conflict: \"The alias [{alias}] of property [{propName}] conflicts with an existing alias\"\n" +
  "nop.err.core.reflect.bean-prop-not-readable: \"Property [{propName}] of class [{className}] is not readable\"\n" +
  "nop.err.core.reflect.bean-prop-not-writable: \"Property [{propName}] of class [{className}] is not writable\"\n" +
  "nop.err.core.reflect.cast-value-not-target-type: \"Failed to convert value of type [{srcType}] to target type [{targetType}]\"\n" +
  "nop.err.core.reflect.class-model-already-registered: \"The reflection model for class [{className}] already exists and cannot be registered again\"\n" +
  "nop.err.core.reflect.copy-bean-array-length-not-match: \"The lengths of the source and target arrays for array copy do not match: src={srcLength},target={targetLength}\"\n" +
  "nop.err.core.reflect.invalid-ext-prop-name: \"Invalid extension property name [{name}]. The name cannot contain the character '.', which is reserved as a separator for complex properties like a.b.c\"\n" +
  "nop.err.core.reflect.invalid-macro-method: \"The method [{methodName}] in class [{className}] is annotated with @Macro, but its declaration does not meet the requirements for a Macro method'\"\n" +
  "nop.err.core.reflect.invalid-template-string-method: \"The method [{methodName}] in class [{className}] is annotated with @TemplateStringMethod, but its declaration does not meet the requirements for a template string method'\"\n" +
  "nop.err.core.reflect.invalid-value-text-for-bean: \"{text} is not a valid value defined in class {className}'\"\n" +
  "nop.err.core.reflect.invoke-with-arg-count: \"The number of arguments for invoking function [{className}.{methodName}] does not match\"\n" +
  "nop.err.core.reflect.model-is-readonly: \"Read-only model cannot be modified\"\n" +
  "nop.err.core.reflect.multiple-factory-method: \"Multiple methods are not allowed to be marked as FactoryMethod\"\n" +
  "nop.err.core.reflect.no-method-for-given-name-and-arg-count: \"No function with name [{methodName}] and argument count [{count}] exists in class [{className}], or multiple exist, making it ambiguous\"\n" +
  "nop.err.core.reflect.not-collection-type: \"Not a collection or array type: {className}\"\n" +
  "nop.err.core.reflect.not-support-array-class-model: \"Getting ClassModel for an array type is not supported\"\n" +
  "nop.err.core.reflect.not-support-get-by-index: \"[{className}] is not an array or list type, getting by index is not supported'\"\n" +
  "nop.err.core.reflect.not-support-set-by-index: \"[{className}] is not an array or list type, setting by index is not supported'\"\n" +
  "nop.err.core.reflect.not-supported-method-for-synthesized-annotation: \"Annotation class [{className}] does not support the annotation method [{methodName}]\"\n" +
  "nop.err.core.reflect.parse-prop-path-fail: \"Invalid property path\"\n" +
  "nop.err.core.reflect.set-prop-fail: \"Failed to set property: {propPath}\"\n" +
  "nop.err.core.reflect.set-prop-on-null-obj: \"Failed to set property [{propName}], the object is null\"\n" +
  "nop.err.core.reflect.tree-bean-not-simple-value: \"TreeBean has properties or child nodes, it is not a simple data type: {bean}\"\n" +
  "nop.err.core.reflect.type-invalid-arg: \"Mismatched arguments for generic type\"\n" +
  "nop.err.core.reflect.unknown-bean-class: \"Unknown bean type: {className}\"\n" +
  "nop.err.core.reflect.unknown-bean-prop: \"Object of type [{className}] does not support property: {propName}\"\n" +
  "nop.err.core.reflect.unknown-prop: \"Object [{obj}] has no property [{prop}]\"\n" +
  "nop.err.core.reflect.unresolved-type: \"Undefined type: {typeName}\"\n" +
  "nop.err.core.resource.create-new-file-fail: \"Failed to create new file: {resource}\"\n" +
  "nop.err.core.resource.create-temp-file-fail: \"Failed to create temporary file in directory {resource}\"\n" +
  "nop.err.core.resource.current-path-contains-invalid-delta-layer-id: \"The deltaLayerId of the current path [{currentPath}] does not match the current system configuration\"\n" +
  "nop.err.core.resource.dir-not-support-read-write: \"Directory resource does not support read/write operations\"\n" +
  "nop.err.core.resource.dir-not-support-stream: \"Directory object does not support stream operations: {resource}\"\n" +
  "nop.err.core.resource.dir-path-should-end-with-slash: \"The path of a directory object must end with /: {resourcePath}\"\n" +
  "nop.err.core.resource.duplicate-vfs-resource: \"Multiple jar files contain the same virtual file path [{path}]\"\n" +
  "nop.err.core.resource.exceed-max-deps-stack-size: \"File may have a circular dependency: path={resourcePath},root={rootPath}\"\n" +
  "nop.err.core.resource.get-input-stream-fail: \"Failed to open input stream for resource [{resource}]\"\n" +
  "nop.err.core.resource.get-output-stream-fail: \"Failed to open output stream for resource [{resource}]\"\n" +
  "nop.err.core.resource.in-memory-store-not-allow-save: \"In-memory file store does not support save operations\"\n" +
  "nop.err.core.resource.invalid-delta-id: \"The deltaLayerId of path [{resourcePath}] does not match the current system configuration\"\n" +
  "nop.err.core.resource.invalid-file-name: \"Invalid file name, relative path segments such as .. are not allowed: {fileName}\"\n" +
  "nop.err.core.resource.invalid-file-path-pattern: \"File path pattern only allows * and filenames, other symbols are not supported\"\n" +
  "nop.err.core.resource.invalid-module-id: \"Module ID must be in the format A/B, but it is: {moduleId}\"\n" +
  "nop.err.core.resource.invalid-module-name: \"Module name must be in the format A-B, but it is: {moduleName}\"\n" +
  "nop.err.core.resource.invalid-path: \"Resource path can only use / as a separator, cannot end with /, cannot contain ../ or other relative paths, and cannot contain special characters disallowed in Windows paths: {resourcePath}\"\n" +
  "nop.err.core.resource.invalid-path-for-classpath-resource: \"Invalid classpath resource path\"\n" +
  "nop.err.core.resource.invalid-relative-name: \"Relative path cannot start with /, can only use / as a separator, cannot contain ../ or other relative paths, and cannot contain special characters disallowed in Windows paths: {resourcePath}\"\n" +
  "nop.err.core.resource.invalid-versioned-path: \"Resource path format does not meet requirements: {path}\"\n" +
  "nop.err.core.resource.invalid-dir-zip-entry-name: \"ZipEntry directory name must end with /: {name}\"\n" +
  "nop.err.core.resource.is-readonly-file: \"Read-only file does not support write operations\"\n" +
  "nop.err.core.resource.module-path-resolve-to-multi-file: \"Virtual file path [{stdPath}] resolves to multiple module files: {path}, {otherPath}\"\n" +
  "nop.err.core.resource.no-current-path: \"currentPath is not set in the context environment\"\n" +
  "nop.err.core.resource.no-length: \"File has no length property: {resource}\"\n" +
  "nop.err.core.resource.not-allow-parent-path: \"Accessing parent directory via relative path [{resourcePath}] is not allowed\"\n" +
  "nop.err.core.resource.not-allow-path: \"Access to resource path [{resourcePath}] is not allowed\"\n" +
  "nop.err.core.resource.not-contains-file-range: \"File [{resource}] has length {length}, cannot locate file range: [{range}]\"\n" +
  "nop.err.core.resource.not-dir: \"Resource object [{resource}] does not correspond to a directory\"\n" +
  "nop.err.core.resource.not-exists: \"Resource file [{resourcePath}] does not exist\"\n" +
  "nop.err.core.resource.not-file: \"Resource object is not a file object: {resource}\"\n" +
  "nop.err.core.resource.now-allow-access-internal-path: \"Direct access to internal path is not allowed: {resourcePath}\"\n" +
  "nop.err.core.resource.open-input-stream-fail: \"Failed to open file input stream: {resource}\"\n" +
  "nop.err.core.resource.open-output-stream-fail: \"Failed to open file output stream: {resource}\"\n" +
  "nop.err.core.resource.path-not-in-namespace: \"Resource path [{resourcePath}] does not belong to namespace [{namespace}]\"\n" +
  "nop.err.core.resource.read-bytes-too-large: \"Resource [{resource}] has length {length} which exceeds int range and cannot be read into memory at once\"\n" +
  "nop.err.core.resource.read-csv-row-fail: \"Failed to read row {readCount} of CSV file [{resourcePath}]\"\n" +
  "nop.err.core.resource.save-from-stream-fail: \"Failed to save data stream to resource file [{resourcePath}]\"\n" +
  "nop.err.core.resource.save-to-resource-fail: \"Failed to save resource [{src}] to destination [{dest}]\"\n" +
  "nop.err.core.resource.store-not-support-tenant-delta: \"File storage has not enabled tenant Delta support\"\n" +
  "nop.err.core.resource.store.path-not-supported: \"Unsupported resource storage path: {resourcePath}\"\n" +
  "nop.err.core.resource.store.zip-to-dir-fail: \"Failed to zip directory [{dir}] to file [{targetFile}]\"\n" +
  "nop.err.core.resource.stream-skip-to-pos-failed: \"Failed to skip to specified position [pos] in file: {resource}\"\n" +
  "nop.err.core.resource.tpl-not-exists: \"Template file does not exist: {tpl}\"\n" +
  "nop.err.core.resource.unknown-namespace: \"Resource file [{resourcePath}] contains an unknown namespace: {namespace}\"\n" +
  "nop.err.core.resource.unknown-resource-not-allow-operation: \"Unknown resource object [{resourcePath}] does not support this operation\"\n" +
  "nop.err.core.resource.versioned-path-no-version: \"The filename of the versioned resource path does not contain version information\"\n" +
  "nop.err.core.resource.virtual-file-system-not-initialized: \"Virtual file system has not been initialized\"\n" +
  "nop.err.core.resource.write-to-stream-fail: \"Failed to save resource file [{src}] to a data stream\"\n" +
  "nop.err.core.resource.zip.unzip-to-dir-fail: \"Failed to unzip to directory [{dir}]\"\n" +
  "nop.err.core.rpc.prev-call-not-completed: \"The previously initiated RPC call has not completed, a new call cannot be initiated\"\n" +
  "nop.err.core.selection.invalid-arg-name: \"Parameter name [{name}] is invalid, it must conform to Java syntax and not be prefixed with \u{24}\"\n" +
  "nop.err.core.sql.like-invalid-escape-char: \"Escape character in LIKE/SIMILAR pattern must be a single character: {escapeChar}\"\n" +
  "nop.err.core.sql.like-invalid-escape-sequence: \"Invalid escape sequence in LIKE/SIMILAR pattern: {pattern}, position: {pos}\"\n" +
  "nop.err.core.sql.similar-invalid-regex: \"SIMILAR pattern is not a valid regular expression: {pattern}\"\n" +
  "nop.err.core.sql.sql-filter-invalid-field-name: \"Invalid SQL field name: {name}\"\n" +
  "nop.err.core.sql.sql-param-count-mismatch: \"SQL parameter count mismatch\"\n" +
  "nop.err.core.table.invalid-cell-position: \"Invalid cell position expression: rowIndex={rowIndex},colIndex={colIndex}\"\n" +
  "nop.err.core.table.invalid-proxy-cell: \"Invalid ProxyCell at position ({rowIndex},{colIndex})\"\n" +
  "nop.err.core.table.invalid-range: \"Invalid table range expression\"\n" +
  "nop.err.core.table.invalid-row-range: \"Invalid row range expression\"\n" +
  "nop.err.core.table.merge-cell-empty-or-proxy-cell: \"Merged cell cannot be null or a ProxyCell\"\n" +
  "nop.err.core.table.no-enough-free-space: \"Not enough unoccupied space at table position ({rowIndex},{colIndex}): mergeDown={mergeDown},mergeAcross={mergeAcross}\"\n" +
  "nop.err.core.table.not-proxy-cell: \"The cell at position ({rowIndex},{colIndex}) is not a ProxyCell\"\n" +
  "nop.err.core.table.not-tree-cell: \"Cell [{cellPos}] must be within the range of its parent cell\"\n" +
  "nop.err.core.table.null-row: \"Row at index [{rowIndex}] is null\"\n" +
  "nop.err.core.table.row-not-bind-to-table: \"The Row must be added to a table before this operation can be performed\"\n" +
  "nop.err.core.tpl.output-bytes-fail: \"Failed to generate template output\"\n" +
  "nop.err.core.tpl.output-text-fail: \"Failed to generate text\"\n" +
  "nop.err.core.tpl.output-to-resource-fail: \"Failed to generate to file\"\n" +
  "nop.err.core.tree.illegal-visit-state: \"Incorrect state during tree traversal\"\n" +
  "nop.err.core.tree.table.unsupported-child-pos: \"Unsupported child node position\"\n" +
  "nop.err.core.type.multiple-raw-type-has-same-name: \"The same class name [{className}] cannot correspond to multiple RawType objects\"\n" +
  "nop.err.core.type.not-allow-function-type-array: \"{typeName} is a function type, arrays of function types are not supported'\"\n" +
  "nop.err.core.type.not-array-or-list-type: \"{typeName} is not an array or list type'\"\n" +
  "nop.err.core.type.not-function-type: \"{typeName} is not a function type'\"\n" +
  "nop.err.core.type.not-map-type: \"{typeName} is not a Map type'\"\n" +
  "nop.err.core.type.not-predefined-type: \"{typeName} is not a predefined generic type'\"\n" +
  "nop.err.core.type.not-structure-type: \"{typeName} is not a Union/Intersection/Tuple type'\"\n" +
  "nop.err.core.type.not-tuple-type: \"{typeName} is not a Tuple type'\"\n" +
  "nop.err.core.type.not-type-variable: \"[{typeName}] is not a type variable'\"\n" +
  "nop.err.core.type.redefine-type-variable: \"Type variable [{varName}] already exists and cannot be redefined\"\n" +
  "nop.err.core.type.type-reference-not-resolved: \"Referenced an undefined type variable: {typeName}\"\n" +
  "nop.err.core.type.type-string-not-end-properly: \"Type definition did not end properly\"\n" +
  "nop.err.core.type.unsupported-java-type: \"Unsupported Java type\"\n" +
  "nop.err.core.unittest.exception-expected: \"The test case should throw an exception, expected exception message is [{exception}]\"\n" +
  "nop.err.core.unittest.invalid-markdown-test-section: \"Failed to parse test case file\"\n" +
  "nop.err.core.unittest.return-value-mismatch: \"The return value of the test case does not match the expectation, expected result is [{value}]\"\n" +
  "nop.err.core.unittest.unknown-markdown-section: \"Section with title [{title}] not found in Markdown test file [{fileName}]\"\n" +
  "nop.err.core.validate.check-fail: \"Validation failed\"\n" +
  "nop.err.core.xml-to-json-output-not-support-mix-text-node: \"Mixed text nodes are not supported when converting XML to JSON\"\n" +
  "nop.err.core.xml-to-json-output-only-support-simple-text-node: \"Only simple nodes allow text content when converting XML to JSON\"\n" +
  "nop.err.core.xml.attach-child-not-allow-null: \"Appended XML child node cannot be null\"\n" +
  "nop.err.core.xml.attach-child-should-not-has-parent: \"The parent of an appended XML child node must be null, a node can only have one parent\"\n" +
  "nop.err.core.xml.attr-is-empty: \"XNode attribute [{attrName}] cannot be empty\"\n" +
  "nop.err.core.xml.attr-value-not-quoted: \"XML attribute value must be enclosed in quotes\"\n" +
  "nop.err.core.xml.doc-not-end-properly: \"XML document did not end properly\"\n" +
  "nop.err.core.xml.duplicate-attr-name: \"Duplicate attribute name in XML node: attrName={attrName}\"\n" +
  "nop.err.core.xml.exceed-max-nested-level: \"XML nesting level exceeds the limit\"\n" +
  "nop.err.core.xml.handler-begin-end-mismatch: \"beginNode and endNode must be called in pairs\"\n" +
  "nop.err.core.xml.invalid-child-index: \"Child node index [{index}] is out of range\"\n" +
  "nop.err.core.xml.invalid-instruction: \"Invalid XML instruction format\"\n" +
  "nop.err.core.xml.invalid-node-json-type: \"Invalid value [{attrValue}] for attribute [{attrName}], possible values are map, list, value'\"\n" +
  "nop.err.core.xml.invalid-xml-prolog: \"Invalid XML prolog format\"\n" +
  "nop.err.core.xml.is-empty: \"XML text content is empty\"\n" +
  "nop.err.core.xml.multiple-child-with-same-tag-name: \"Multiple child nodes of XML node [{node}] have the same tag name [{tagName}]\"\n" +
  "nop.err.core.xml.no-xpath-provider: \"No XPath provider registered\"\n" +
  "nop.err.core.xml.node-is-readonly: \"Attempting to modify a read-only node\"\n" +
  "nop.err.core.xml.not-allow-both-content-and-child: \"XNode cannot have both content value and child nodes\"\n" +
  "nop.err.core.xml.not-allow-compile-phase-expr: \"Compile-time expressions are not allowed: {expr}\"\n" +
  "nop.err.core.xml.not-allow-custom-namespace: \"[{xmlName}] does not allow a custom namespace, allowed namespaces are: {allowedNs}'\"\n" +
  "nop.err.core.xml.not-allow-empty-prop-name: \"Property name cannot be empty when accessing an XNode's property\"\n" +
  "nop.err.core.xml.not-allow-expr: \"Expressions are not allowed: {expr}\"\n" +
  "nop.err.core.xml.not-allow-multiple-root: \"XML file cannot have multiple root nodes\"\n" +
  "nop.err.core.xml.not-node-value: \"The value is not an XNode type: {value}\"\n" +
  "nop.err.core.xml.parse-escape-char-fail: \"Failed to parse XML escape character\"\n" +
  "nop.err.core.xml.parse-resource-fail: \"Failed to parse XML file\"\n" +
  "nop.err.core.xml.parse-xml-entity-fail: \"Failed to parse XML entity\"\n" +
  "nop.err.core.xml.string-not-end-properly: \"String did not end properly\"\n" +
  "nop.err.core.xml.tag-end-not-match-tag-start: \"XML tag not closed properly, expected character is {expected}\"\n" +
  "nop.err.core.xml.transform-to-json-fail: \"Failed to convert XNode to JSON format\"\n" +
  "nop.err.core.xml.unexpected-char: \"Failed to parse XML, the next character is not the expected one\"\n" +
  "nop.err.core.xml.unexpected-eof: \"Incomplete XML structure parsed\"\n" +
  "nop.err.core.xml.unknown-xml-entity: \"Unknown XML entity\"\n" +
  "nop.err.dao.dataset.is-read-only: \"Read-only dataset cannot be modified\"\n" +
  "nop.err.dao.dataset.unknown-column: \"Unknown data column: {colName}\"\n" +
  "nop.err.dao.dialect.data-type-not-supported: \"Unsupported data type: {dataType}, allowed data types are: {allowedTypes}\"\n" +
  "nop.err.dao.dialect.invalid-tpl-param: \"Invalid template variable: {name}, allowed variables are: {allowedNames}\"\n" +
  "nop.err.dao.dialect.std-data-type-not-supported: \"Unsupported standard data type: {dataType}, allowed data types are: {allowedTypes}\"\n" +
  "nop.err.dao.dialect.tpl-param-no-arg: \"Template variable format must be name:arg\"\n" +
  "nop.err.dao.func-invalid-arg-count: \"The number of arguments for function [{funcName}] must be {argCount}\"\n" +
  "nop.err.dao.func-too-few-args: \"The number of arguments for function [{funcName}] is less than the minimum {minArgCount}\"\n" +
  "nop.err.dao.func-too-many-args: \"The number of arguments for function [{funcName}] exceeds the maximum {maxArgCount}\"\n" +
  "nop.err.dao.invalid-snowflake-timestamp: \"Invalid timestamp, system clock is not allowed to go backwards; ts={ts},lastTs={lastTs}\"\n" +
  "nop.err.dao.invalid-sql-data-type: \"Invalid SQL data type: {sqlDataType}\"\n" +
  "nop.err.dao.missing-driver-class-name: \"SimpleDataSource requires driverClassName to be configured\"\n" +
  "nop.err.dao.missing-entity-with-props: \"Record of type [{entityName}] does not exist\"\n" +
  "nop.err.dao.no-data-source-available: \"No available data source\"\n" +
  "nop.err.dao.no-dialect-for-datasource: \"No dialect available for database [{productName}]\"\n" +
  "nop.err.dao.query-space-not-jdbc-connection: \"The connection object for querySpace[{querySpace}] is not a JDBC connection\"\n" +
  "nop.err.dao.sql.bad-sql-grammar: \"Bad SQL grammar or database object does not exist\"\n" +
  "nop.err.dao.sql.cannot-serialize-transaction: \"Database transaction serialization failed\"\n" +
  "nop.err.dao.sql.concurrency-failure: \"Database concurrency conflict resulted in a rollback\"\n" +
  "nop.err.dao.sql.data-access: \"Database access failed\"\n" +
  "nop.err.dao.sql.data-exception: \"Data exception\"\n" +
  "nop.err.dao.sql.data-integrity-violation: \"Database integrity constraint violation\"\n" +
  "nop.err.dao.sql.data-type-conversion-fail: \"Data type conversion error\"\n" +
  "nop.err.dao.sql.dead-lock: \"Database deadlock\"\n" +
  "nop.err.dao.sql.duplicate-key: \"Duplicate key value in database record\"\n" +
  "nop.err.dao.sql.feature-not-supported: \"Unsupported database feature\"\n" +
  "nop.err.dao.sql.invalid-authorization: \"Database authorization failed\"\n" +
  "nop.err.dao.sql.invalid-resultset-access: \"Failed to access result set\"\n" +
  "nop.err.dao.sql.recoverable-data-access: \"Data access failed, can be retried with a new connection\"\n" +
  "nop.err.dao.sql.timeout: \"Database operation timed out\"\n" +
  "nop.err.dao.sql.transient-connection-fail: \"Transient database connection failure, can be retried\"\n" +
  "nop.err.dao.sql.uncategorized-failure: \"Uncategorized database exception\"\n" +
  "nop.err.dao.txn.already-finished: \"Transaction has already finished, this operation is not allowed\"\n" +
  "nop.err.dao.txn.already-started: \"Transaction has already started, cannot be started again\"\n" +
  "nop.err.dao.txn.commit-fail: \"Transaction commit failed\"\n" +
  "nop.err.dao.txn.duplicate-sub-transaction: \"Not allowed to register multiple sub-transactions with the same txnGroup: {txnGroup}\"\n" +
  "nop.err.dao.txn.not-allow-transaction: \"An already started transaction is not allowed in the context\"\n" +
  "nop.err.dao.txn.not-in-transaction: \"An already started transaction is required in the context: {querySpace}\"\n" +
  "nop.err.dao.txn.not-registered: \"No registered transaction object in the context: {txn}\"\n" +
  "nop.err.dao.txn.rollback-fail: \"Transaction rollback failed\"\n" +
  "nop.err.dao.txn.rollback-only-not-allow-commit: \"Transaction is marked for rollback-only, so it cannot be committed: {txnGroup}\"\n" +
  "nop.err.dao.unknown-entity: \"Record of type [{entityName}] with id [{entityId}] does not exist\"\n" +
  "nop.err.dao.unknown-query-space: \"Undefined data source: {querySpace}\"\n" +
  "nop.err.eql.decorator-arg-count-is-not-expected: \"The number of arguments for decorator [{decorator}] must be {expectedCount}\"\n" +
  "nop.err.eql.decorator-arg-type-is-not-expected: \"The type of argument [{argIndex}] for decorator [{decorator}] is not the expected data type: {expected}\"\n" +
  "nop.err.eql.dialect-not-support-feature: \"Database dialect [{dialect}] does not support feature [{feature}]\"\n" +
  "nop.err.eql.duplicate-table-alias: \"Data sources [{table1}] and [{table2}] have the same alias [{alias}]\"\n" +
  "nop.err.eql.field-not-in-subquery: \"The query result does not include the field: {fieldName}\"\n" +
  "nop.err.eql.field-not-prop: \"The field is not a property of the entity: {fieldName}\"\n" +
  "nop.err.eql.func-only-allow-in-window-expr: \"Function [{funcName}] is only allowed in a window expression\"\n" +
  "nop.err.eql.func-too-few-args: \"Not enough arguments for function [{funcName}]\"\n" +
  "nop.err.eql.func-too-many-args: \"Too many arguments for function [{funcName}]\"\n" +
  "nop.err.eql.invalid-bit-literal: \"Invalid binary literal: {value}\"\n" +
  "nop.err.eql.invalid-collection-operator-path: \"Invalid collection operator path: {propPath}\"\n" +
  "nop.err.eql.invalid-datetime-type: \"Datetime type can only be t, s, or ts\"\n" +
  "nop.err.eql.invalid-hex-literal: \"Invalid hexadecimal literal: {value}\"\n" +
  "nop.err.eql.invalid-interval-unit: \"Interval unit can only be MICROSECOND/SECOND/MINUTE/HOUR/DAY/WEEK/MONTH/QUARTER/YEAR\"\n" +
  "nop.err.eql.invalid-sql-type: \"Undefined SQL data type [{sqlType}]. Only constants defined in StdSqlType are allowed: {allowedNames}\"\n" +
  "nop.err.eql.join-no-condition: \"Table join has no join condition specified\"\n" +
  "nop.err.eql.join-prop-path-is-duplicated: \"The same join property expression [{propPath}] cannot be defined multiple times in a join statement\"\n" +
  "nop.err.eql.join-right-source-must-be-prop-path-of-left-source: \"If the right side of a join is not an entity object, it must be a join property of the left object, e.g., UserInfo u left join u.dept\"\n" +
  "nop.err.eql.not-allow-multiple-query-space: \"All tables in a single SQL statement must correspond to the same querySpace\"\n" +
  "nop.err.eql.not-single-expr: \"Not a valid SQL expression\"\n" +
  "nop.err.eql.not-support-ilike-operator: \"The database does not support the ilike operator\"\n" +
  "nop.err.eql.not-support-multi-join-on-alias: \"Table join does not support multiple alias field join conditions\"\n" +
  "nop.err.eql.not-support-multiple-statement: \"Only one SQL statement is allowed per call\"\n" +
  "nop.err.eql.only-support-single-table-source: \"Only entity table data sources are supported\"\n" +
  "nop.err.eql.owner-not-ref-to-entity: \"The owner of a property expression must be an entity object\"\n" +
  "nop.err.eql.param-not-component: \"Parameter [{paramIndex}] is not of type IOrmComponent [{expected}]\"\n" +
  "nop.err.eql.param-not-expected-entity: \"Parameter [{paramIndex}] is not of the expected entity type [{expected}]\"\n" +
  "nop.err.eql.precision-not-positive-int: \"The precision value [{value}] is not a positive integer\"\n" +
  "nop.err.eql.prop-path-join-not-allow-condition: \"Join conditions are not allowed for a join property expression [{propPath}]. The specific join condition should be automatically inferred from the entity model's property definition\"\n" +
  "nop.err.eql.prop-path-not-valid-to-one-reference: \"The join property expression [{propName}] is not a many-to-one join property of the [{entityName}] object\"\n" +
  "nop.err.eql.query-no-from-clause: \"SQL statement lacks a from clause\"\n" +
  "nop.err.eql.returning-no-projections: \"The returning statement has no projection list specified\"\n" +
  "nop.err.eql.scale-not-non-negative-int: \"The scale value [{value}] is not a non-negative integer\"\n" +
  "nop.err.eql.select-no-projections: \"The select statement has no projection list specified\"\n" +
  "nop.err.eql.table-source-must-has-alias: \"Data source must have an alias\"\n" +
  "nop.err.eql.table-source-not-resolved: \"tableSource was not successfully resolved, its specific source cannot be determined\"\n" +
  "nop.err.eql.unknown-alias: \"Unknown entity alias [{alias}]\"\n" +
  "nop.err.eql.unknown-column-name: \"SQL statement uses an unknown column name [{colName}]\"\n" +
  "nop.err.eql.unknown-entity-name: \"Unknown entity name [{entityName}]\"\n" +
  "nop.err.eql.unknown-field-in-entity: \"Entity [{entityName}] has no property: {propName}\"\n" +
  "nop.err.eql.unknown-field-in-selection: \"The selection list has no property: {propName}\"\n" +
  "nop.err.eql.unknown-function: \"Unknown function [{funcName}]\"\n" +
  "nop.err.eql.unknown-query-space: \"SQL statement uses an unknown querySpace[{querySpace}]\"\n" +
  "nop.err.eql.unsupported-eval-expr: \"Unsupported expression type\"\n" +
  "nop.err.eql.unsupported-op: \"Unsupported operator: {op}\"\n" +
  "nop.err.excel.export.invalid-config-name: \"Undefined configuration item name: {name}\"\n" +
  "nop.err.excel.import-sheet-with-duplicate-key-prop: \"Duplicate key property [{keyProp}] when importing sheet [{sheetName}]\"\n" +
  "nop.err.excel.import.field-value-not-in-dict: \"The value of cell [{cellPos}] in sheet [{sheetName}] is not in dictionary [{dictName}]\"\n" +
  "nop.err.excel.import.field-value-validate-fail: \"Validation failed for the value of cell [{cellPos}] in sheet [{sheetName}]: {errorDesc}'\"\n" +
  "nop.err.excel.import.invalid-data-row: \"Row [{rowNumber}] of sheet [{sheetName}] cannot be parsed\"\n" +
  "nop.err.excel.import.list-sheet-model-must-has-field-attr: \"Sheet [{sheetName}] has list=true set, so its field attribute must be set\"\n" +
  "nop.err.excel.import.mandatory-field-is-empty: \"The value of mandatory field [{fieldName}:{displayName}] in sheet [{sheetName}] is empty, at cell position: {cellPos}\"\n" +
  "nop.err.excel.import.missing-mandatory-field: \"Missing mandatory field [{fieldName}({fieldLabel})] in sheet [{sheetName}]\"\n" +
  "nop.err.excel.import.missing-mandatory-sheet: \"Missing sheet [{sheetName}] with name pattern [{namePattern}]\"\n" +
  "nop.err.excel.import.multiple-item-with-same-key: \"Multiple items in list property [{fieldName}] have the same value for key property [{keyProp}]: {key}\"\n" +
  "nop.err.excel.import.unknown-field: \"The field name [{fieldName}] specified in cell [{cellPos}] of sheet [{sheetName}] is not defined, allowed field names are {allowedNames}\"\n" +
  "nop.err.excel.import.unknown-group-field: \"Unknown grouping field: {fieldName}\"\n" +
  "nop.err.excel.import.unknown-sheet: \"Undefined Excel sheet: [{sheetName}], allowed names are {allowedNames}\"\n" +
  "nop.err.excel.invalid-paper-size: \"Page size [{paperSize}] is not an allowed value\"\n" +
  "nop.err.excel.unknown-sheet: \"Sheet not found in Excel file: [{sheetName}]\"\n" +
  "nop.err.exp.invalid-export-format: \"Unsupported export format: {format}\"\n" +
  "nop.err.exp.undefined-table: \"Undefined database table: {tableName}\"\n" +
  "nop.err.exp.unknown-key-field: \"Database table [{tableName}] has no unique key field defined: {fieldName}, defined field names are: {fieldNames}\"\n" +
  "nop.err.file.already-exists: \"File already exists: {path}\"\n" +
  "nop.err.file.copy-fail: \"Failed to copy file: from {sourcePath} to {targetPath}'\"\n" +
  "nop.err.file.delete-fail: \"Failed to delete file: {path}'\"\n" +
  "nop.err.file.invalid-path: \"Invalid path format\"\n" +
  "nop.err.file.invalid-regex-pattern: \"Invalid file matching regular expression format: {regex}\"\n" +
  "nop.err.file.move-fail: \"Failed to move file: from {sourcePath} to {targetPath}'\"\n" +
  "nop.err.file.not-found: \"File not found: {path}'\"\n" +
  "nop.err.file.read-fail: \"Failed to read file: {path}'\"\n" +
  "nop.err.file.write-fail: \"Failed to write to file: {path}'\"\n" +
  "nop.err.filter.not-allow-expr: \"Unsupported expression in Filter\"\n" +
  "nop.err.graph.duplicate-vertex: \"Graph vertex already exists\"\n" +
  "nop.err.graph.nodes-not-reachable: \"The following nodes are not reachable from the start node: {nodeNames}\"\n" +
  "nop.err.graph.unknown-node: \"Unknown node: {name}\"\n" +
  "nop.err.graphql.action-arg-type-not-obj-type: \"The type of argument [{argName}] for action [{actionName}] is not an object type: {type}\"\n" +
  "nop.err.graphql.action-invalid-arg-type: \"Incorrect type for argument [{argName}] passed to [{actionName}], expected type is: {expectedType}\"\n" +
  "nop.err.graphql.action-return-type-must-not-be-api-response: \"The return type of NopGraphQL service method [{methodName}] should not be wrapped with ApiResponse, return the inner result type directly\"\n" +
  "nop.err.graphql.action-with-empty-id-arg: \"The id parameter cannot be empty when executing action [{actionName}]\"\n" +
  "nop.err.graphql.action-with-empty-ids-arg: \"The ids parameter cannot be empty when executing action [{actionName}]\"\n" +
  "nop.err.graphql.arg-max-must-be-positive: \"Parameter 'max' must be a positive integer\"\n" +
  "nop.err.graphql.batch-load-method-must-return-list: \"Batch load method [{methodName}] must return a list data type\"\n" +
  "nop.err.graphql.field-list-value-not-collection: \"Field [{fieldName}] is declared as a list type, but the fetcher returned a non-collection value: {actualType}\"\n" +
  "nop.err.graphql.class-no-biz-model: \"Class [{class}] has no @BizModel annotation\"\n" +
  "nop.err.graphql.doc-not-operation: \"GraphQL request is not a query/mutation/subscription operation\"\n" +
  "nop.err.graphql.doc-operation-size-not-one: \"GraphQL request text can only contain a single operation statement\"\n" +
  "nop.err.graphql.duplicate-action: \"Methods [{method}] and [{oldMethod}] have a duplicate action name: [{actionName}]\"\n" +
  "nop.err.graphql.duplicate-directive-def: \"Directive definition already exists: {directiveName}\"\n" +
  "nop.err.graphql.duplicate-field-def: \"Duplicate field definition [{fieldName}] in object [{objName}]\"\n" +
  "nop.err.graphql.duplicate-fragment-def: \"Fragment definition already exists: {fragmentName}\"\n" +
  "nop.err.graphql.duplicate-obj-def: \"Object definition already exists: {objName}\"\n" +
  "nop.err.graphql.duplicate-type-def: \"Type definition already exists: {typeName}\"\n" +
  "nop.err.graphql.duplicated-loader: \"Loader name cannot be duplicated: {loaderName}\"\n" +
  "nop.err.graphql.empty-biz-obj-name: \"bizObjName of the BizModel bean must not be empty: {class}\"\n" +
  "nop.err.graphql.exceed-max-directive-per-request: \"The number of directives in the current request exceeds the limit, maximum allowed is {maxCount}\"\n" +
  "nop.err.graphql.field-complex-type-no-selection: \"Field [{fieldName}] of object [{objName}] is not a simple type, a selection of fields to return must be specified\"\n" +
  "nop.err.graphql.field-empty-arg: \"Argument [{argName}] of function [{fieldName}] cannot be empty\"\n" +
  "nop.err.graphql.field-extend-type-mismatch: \"The type specified when extending field [{fieldName}] of object [{objName}] does not match the original type\"\n" +
  "nop.err.graphql.field-fetcher-already-set: \"A fetcher is already specified for field [{fieldName}] of object [{objName}], it cannot be set again\"\n" +
  "nop.err.graphql.field-fetcher-is-already-defined: \"Multiple loader definitions exist for field [{fieldName}] of object [{objName}]\"\n" +
  "nop.err.graphql.field-name-duplicated: \"GraphQL field name cannot be duplicated: {fieldName}, parent={parentName}\"\n" +
  "nop.err.graphql.field-no-type: \"Field [{fieldName}] in object [{objName}] has no data type defined\"\n" +
  "nop.err.graphql.field-not-allow-selection: \"Field [{fieldName}] in object [{objName}] is not an object type, field selection is not allowed\"\n" +
  "nop.err.graphql.field-not-scalar: \"Field [{fieldName}] of object [{objName}] is not a scalar data type\"\n" +
  "nop.err.graphql.field-null-arg: \"Argument [{argName}] of function [{fieldName}] cannot be null\"\n" +
  "nop.err.graphql.field-prop-id-conflict: \"The propId [{propId}] of field [{fieldName}] of object [{objType}] conflicts with an existing propId\"\n" +
  "nop.err.graphql.fragment-not-resolved: \"GraphQL fragment is not resolved: {fragmentName}\"\n" +
  "nop.err.graphql.introspection-not-enabled: \"GraphQL introspection is not enabled, access to system objects is not allowed\"\n" +
  "nop.err.graphql.invalid-directive-location: \"[{name}] is not a valid directive location name, see the GraphQLDirectiveLocation enum definition'\"\n" +
  "nop.err.graphql.invalid-fragment: \"Invalid GraphQL fragment: {fragmentName}\"\n" +
  "nop.err.graphql.invalid-fragment-selection-name: \"Invalid GraphQL fragment selection name: {fragmentName}\"\n" +
  "nop.err.graphql.invalid-operation-name: \"Invalid operation name format: {operationName}\"\n" +
  "nop.err.graphql.method-arg-type-not-obj-type: \"The type of argument [{argName}] for method [{methodName}] is not an object type: {type}\"\n" +
  "nop.err.graphql.method-param-no-reflection-name-annotation: \"Parameter [{argName}] of method [{methodName}] has no @Name annotation and is not a recognizable internal parameter\"\n" +
  "nop.err.graphql.missing-field-arg: \"Argument [{argName}] is required for field [{fieldName}] of object [{objName}]\"\n" +
  "nop.err.graphql.multi-biz-file-for-biz-obj: \"Multiple biz files correspond to the same object [{bizObjName}]: pathA={pathA},pathB={pathB}\"\n" +
  "nop.err.graphql.multi-class-has-same-biz-obj-name: \"Classes [{class}] and [{otherClass}] are marked with the same object name [{bizObjName}]\"\n" +
  "nop.err.graphql.multi-meta-file-for-biz-obj: \"Multiple meta files correspond to the same object [{bizObjName}]: pathA={pathA},pathB={pathB}\"\n" +
  "nop.err.graphql.not-allow-directive-at-location: \"GraphQL directive [{directive}] is not allowed at location [{location}]\"\n" +
  "nop.err.graphql.not-obj-type: \"[{type}] is not an object type, field selection is not supported'\"\n" +
  "nop.err.graphql.not-obj-type-for-field: \"The type [{type}] of field [{fieldName}] of object [{objType}] is not defined\"\n" +
  "nop.err.graphql.null-operation-fetcher: \"Operation [{fieldName}] has no fetcher configured\"\n" +
  "nop.err.graphql.null-request: \"GraphQL request body is empty\"\n" +
  "nop.err.graphql.only-allow-one-context-source-param: \"At most one parameter of method [{methodName}] can have the @ContextSource annotation\"\n" +
  "nop.err.graphql.parse.empty-string: \"GraphQL query string is empty\"\n" +
  "nop.err.graphql.parse.exceed-max-length: \"GraphQL query string is too long, exceeds length limit\"\n" +
  "nop.err.graphql.parse.invalid-arg-name: \"Invalid argument name: {name}\"\n" +
  "nop.err.graphql.parse.invalid-extend-syntax: \"Invalid extend syntax, only extend type is supported\"\n" +
  "nop.err.graphql.parse.invalid-var-name: \"Invalid variable name: {name}\"\n" +
  "nop.err.graphql.parse.unexpected-char: \"Invalid character\"\n" +
  "nop.err.graphql.parse.unsupported-inline-fragment: \"Inline fragment syntax (... on Type) is not supported, please use named fragments\"\n" +
  "nop.err.graphql.query.exceed-max-depth: \"GraphQL query nesting level is too deep, exceeds maximum depth limit. Max depth is {maxDepth}\"\n" +
  "nop.err.graphql.query.exceed-max-operation-count: \"GraphQL query contains too many operations, exceeds maximum operation count limit. Max count is {maxCount}\"\n" +
  "nop.err.graphql.query.no-operation: \"GraphQL query string cannot be empty, must contain a specific operation\"\n" +
  "nop.err.graphql.sub-type-of-union-must-be-obj-type: \"Subtypes of a Union type must be object types\"\n" +
  "nop.err.graphql.undefined-field: \"Field [{fieldName}] is not defined on object [{objName}]\"\n" +
  "nop.err.graphql.undefined-field-arg: \"Argument [{argName}] is not defined for field [{fieldName}] of object [{objName}]\"\n" +
  "nop.err.graphql.undefined-object: \"Undefined object: {objName}\"\n" +
  "nop.err.graphql.undefined-operation: \"Operation [{operationName}] is not defined in schema [{operationType}]\"\n" +
  "nop.err.graphql.undefined-type: \"Undefined type: {typeName}\"\n" +
  "nop.err.graphql.unexpected-operation-type: \"The type [{operationType}] of operation [{operationName}] is not the expected type [{expectedOperationType}]\"\n" +
  "nop.err.graphql.unknown-arg-for-directive: \"Argument [{argName}] is not defined for directive [{directive}]\"\n" +
  "nop.err.graphql.unknown-builtin-type: \"Unsupported built-in type: {typeName}\"\n" +
  "nop.err.graphql.unknown-dict: \"Dictionary not defined: {dictName}\"\n" +
  "nop.err.graphql.unknown-dict-value-prop: \"The [{valueProp}] field specified on property [{propName}] of object [{objName}] is not defined\"\n" +
  "nop.err.graphql.unknown-directive: \"GraphQL directive not defined\"\n" +
  "nop.err.graphql.unknown-fragment: \"Undefined GraphQL fragment: {fragmentName}\"\n" +
  "nop.err.graphql.unknown-fragment-selection: \"Fragment selector named [{fragmentName}] is not defined in the object metadata\"\n" +
  "nop.err.graphql.unknown-loader: \"Undefined Loader: {loaderName}\"\n" +
  "nop.err.graphql.unknown-obj-type: \"Undefined GraphQL type: {type}\"\n" +
  "nop.err.graphql.unknown-operation: \"Unknown request: {operationName}\"\n" +
  "nop.err.graphql.unknown-operation-arg: \"Operation [{operationName}] has no parameter [{argName}] defined, allowed parameters are: {allowedNames}\"\n" +
  "nop.err.graphql.unknown-cancel-method: \"The tryMethod [{cancelMethod}] defined on the business method [{operationName}] of object [{bizObjName}] does not exist\"\n" +
  "nop.err.graphql.unknown-var: \"Undefined variable: {varName}\"\n" +
  "nop.err.graphql.unsupported-ast: \"Currently unsupported syntax node: {astNode}\"\n" +
  "nop.err.http.connect-fail: \"Unable to establish HTTP connection\"\n" +
  "nop.err.http.init-ssl-fail: \"SSL initialization failed\"\n" +
  "nop.err.http.response-error: \"HTTP response error: httpStatus={httpStatus}\"\n" +
  "nop.err.http.response-format-not-expected: \"The response content format does not match expectations\"\n" +
  "nop.err.http.response-text-not-json: \"The response content is not in JSON format\"\n" +
  "nop.err.http.timeout: \"HTTP request timed out\"\n" +
  "nop.err.imp.duplicate-sheet-alias: \"Duplicate sheet alias found: alias '{alias}' is used by both sheet '{oldName}' and '{newName}'\"\n" +
  "nop.err.integration.send-sms-fail: \"Failed to send SMS, number: {mobile}, error code: {errorCode}, message: {msg}\"\n" +
  "nop.err.ioc..invalid-bean-config-value: \"The configuration value [{value}] for bean [{beanName}] is invalid\"\n" +
  "nop.err.ioc.alias-conflict: \"Bean alias [{name}] is already in use and cannot be redefined: locA={locA},locB={locB}\"\n" +
  "nop.err.ioc.aop-bean-no-bean-class: \"Bean [{beanName}] with ioc:aop=true or ioc:interceptor must have a class attribute\"\n" +
  "nop.err.ioc.aop-class-no-constructor: \"The AOP proxy class for bean [{beanName}] does not have a constructor with {argCount} arguments\"\n" +
  "nop.err.ioc.bean-aop-proxy-not-generated: \"Bean [{beanName}] specified an interceptor, but no corresponding AOP proxy class was generated\"\n" +
  "nop.err.ioc.bean-depend-on-high-order-bean: \"Bean [{beanName}] depends on a bean [{depend}] with a higher priority than its own\"\n" +
  "nop.err.ioc.bean-depends-graph-contains-loop: \"Bean dependency graph cannot contain circular dependencies. If necessary, use ioc:ignore-depends on the relevant node\"\n" +
  "nop.err.ioc.bean-scope-already-closed: \"Scope [{beanScope}] is already closed\"\n" +
  "nop.err.ioc.class-no-field: \"Static field [{staticField}] configuration is incorrect, field [{fieldName}] does not exist on class [className]\"\n" +
  "nop.err.ioc.class-not-annotation: \"The class [{className}] used in the pointcut configuration of bean [{beanName}] is not an annotation type\"\n" +
  "nop.err.ioc.class-not-found: \"Class [{className}] not found\"\n" +
  "nop.err.ioc.container-already-started: \"Dependency injection container [{containerId}] has already started and the start method cannot be called again\"\n" +
  "nop.err.ioc.container-not-initialized: \"IoC container has not been initialized\"\n" +
  "nop.err.ioc.container-not-started: \"Bean container [{containerId}] is not started, beans defined within it cannot be accessed\"\n" +
  "nop.err.ioc.duplicate-bean-definition: \"The name [{beanName}] of the bean conflicts with an existing bean name or alias and cannot be redefined: locA={locA},locB={locB}\"\n" +
  "nop.err.ioc.empty-class-name: \"The class attribute of bean [{beanName}] cannot be empty\"\n" +
  "nop.err.ioc.empty-config-var: \"The value of configuration [{configVars}] is empty\"\n" +
  "nop.err.ioc.factory-bean-must-be-used-with-factory-method: \"The factory-bean attribute must be used together with the factory-method attribute\"\n" +
  "nop.err.ioc.interceptor-bean-no-pointcut: \"Bean [{interceptorName}] has no pointcut configured and cannot be used as an interceptor\"\n" +
  "nop.err.ioc.invalid-bind-expr: \"Undefined expression type: {expr}\"\n" +
  "nop.err.ioc.invalid-constructor-arg-index: \"Incorrect constructor argument order\"\n" +
  "nop.err.ioc.invalid-prop-value-type: \"Unsupported value type [{value}] for bean property [{propName}] of bean [{beanName}]\"\n" +
  "nop.err.ioc.invalid-static-field: \"Invalid static field format: {staticField}\"\n" +
  "nop.err.ioc.load-aop-class-fail: \"Failed to load proxy class [{className}]\"\n" +
  "nop.err.ioc.load-class-fail-for-bean: \"Failed to load class [{className}] required for bean [{beanName}] initialization\"\n" +
  "nop.err.ioc.missing-constructor: \"Bean with id [{beanName}] is missing a constructor with {paramCount} parameters\"\n" +
  "nop.err.ioc.multiple-bean-with-type: \"Multiple beans of type [{beanType}] exist\"\n" +
  "nop.err.ioc.multiple-bean-with-type-when-for-prop: \"Property [{propName}] of bean [{beanName}] requires a bean of type [{beanType}], but multiple beans satisfy the requirement\"\n" +
  "nop.err.ioc.multiple-primary-bean: \"Property [{propName}] of bean [{beanName}] requires a bean of type [{beanType}], but multiple beans are marked as primary, causing a conflict\"\n" +
  "nop.err.ioc.no-config-with-prefix: \"No configuration items found with the prefix [{configPrefix}]\"\n" +
  "nop.err.ioc.not-allow-bean-id-type: \"Bean [{beanName}] is an embedded declaration, setting ioc:type=@bean:id is not allowed\"\n" +
  "nop.err.ioc.not-allow-both-delay-method-and-bean-method: \"The definition of bean [{beanName}] does not allow both bean-method and delay-method attributes\"\n" +
  "nop.err.ioc.not-allow-both-factory-method-and-bean-method: \"The definition of bean [{beanName}] does not allow both bean-method and factory-method attributes\"\n" +
  "nop.err.ioc.not-find-bean-with-type: \"Property [{propName}] of bean [{beanName}] requires a bean of type [{beanType}], but no registered bean was found\"\n" +
  "nop.err.ioc.not-producer-bean: \"Not a factory object, the & syntax is not supported\"\n" +
  "nop.err.ioc.parent-ref-contains-loop: \"The parent reference [{parent}] of bean [{beanName}] contains a circular reference\"\n" +
  "nop.err.ioc.producer-bean-not-inited: \"Bean [{beanName}] has not completed initialization and cannot be accessed\"\n" +
  "nop.err.ioc.proxy-bean-class-not-invocation-handler: \"A bean marked with ioc:proxy=true must implement the InvocationHandler interface, but the type of bean [{beanName}] is [{beanClass}], which does not meet the requirement\"\n" +
  "nop.err.ioc.proxy-bean-type-not-interface: \"For a bean [{beanName}] marked with ioc:proxy=true, the ioc:type must be set to an interface type\"\n" +
  "nop.err.ioc.ref-factory-bean-no-bean-type: \"The referenced factoryBean [{beanRef}] does not have a definite beanType\"\n" +
  "nop.err.ioc.scope-already-exists: \"Scope [{scope}] already exists\"\n" +
  "nop.err.ioc.scope-not-opened: \"Scope [{scope}] is not open, beans within it cannot be accessed\"\n" +
  "nop.err.ioc.unknown-bean-method: \"Method [{methodName}] is not defined on class [{className}]\"\n" +
  "nop.err.ioc.unknown-bean-prop: \"Bean with id [{beanName}] has no property [{propName}] defined\"\n" +
  "nop.err.ioc.unknown-bean-ref: \"Reference name [{beanRef}] does not point to a defined bean\"\n" +
  "nop.err.ioc.unknown-concrete-bean-ref: \"Reference name [{beanRef}] does not point to a defined concrete bean\"\n" +
  "nop.err.ioc.unknown-depend-ref: \"The dependency [{depend}] of [{beanName}] does not point to a defined bean'\"\n" +
  "nop.err.ioc.unknown-ioc-after: \"The dependency [{after}] specified by ioc:after for bean [{beanName}] is not defined\"\n" +
  "nop.err.ioc.unknown-ioc-before: \"The dependency [{before}] specified by ioc:before for bean [{beanName}] is not defined\"\n" +
  "nop.err.ioc.unknown-parent-ref: \"The parent attribute value [{parent}] of bean [{beanName}] does not point to a defined bean\"\n" +
  "nop.err.ioc.unresolved-alias: \"The bean [{beanName}] corresponding to alias [{alias}] is not defined\"\n" +
  "nop.err.javac.compile-fail: \"Java compilation failed: {detail}\"\n" +
  "nop.err.javac.compiler-not-acquired: \"The compiler has not been acquired, or has already been released; cannot release it\"\n" +
  "nop.err.javac.invalid-class-name: \"Invalid Java class name: {className}\"\n" +
  "nop.err.javac.invalid-encoding: \"Unsupported source encoding: {encoding}\"\n" +
  "nop.err.javac.invalid-option-value: \"Invalid compiler option value: {option}={value}\"\n" +
  "nop.err.javac.invalid-output-dir: \"Invalid compiler output directory: {path}\"\n" +
  "nop.err.javac.not-support-transform-to-xlang-ast-fail: \"Conversion to XLang AST node is not supported\"\n" +
  "nop.err.javac.parse-fail: \"Failed to parse java file\"\n" +
  "nop.err.javac.source-not-decodable: \"Source file cannot be decoded with the given encoding: {sourceFile}, encoding={encoding}\"\n" +
  "nop.err.javaparser.parse-failed: \"Java parsing failed: {parseResult}\"\n" +
  "nop.err.json.unknown-bind-expr-type: \"Unknown binding expression type: {type}\"\n" +
  "nop.err.json.unknown-value-pattern-type: \"Unknown pattern type: {type}\"\n" +
  "nop.err.jsonrpc.exceed-max-command-count: \"A single JsonRpc request contains too many commands, exceeding the maximum limit. Max count is {maxCount}\"\n" +
  "nop.err.lang.decode.invalid-message: \"Invalid message format, cannot decode\"\n" +
  "nop.err.layout.invalid-line: \"Line description does not meet requirements\"\n" +
  "nop.err.layout.unknown-layer-number: \"Only up to ##### five layers of structure are supported\"\n" +
  "nop.err.log.configurator-not-initialized: \"LOG provider has not been initialized\"\n" +
  "nop.err.markdown.invalid-name-value-line: \"Not in the name:value format\"\n" +
  "nop.err.markdown.missing-section: \"Required section is missing from Markdown text: {title}'\"\n" +
  "nop.err.markdown.no-section: \"Markdown text is empty\"\n" +
  "nop.err.markdown.not-all-child-ordered: \"Not all child nodes are ordered nodes\"\n" +
  "nop.err.markdown.not-all-child-section-ordered: \"Not all child items are ordered nodes\"\n" +
  "nop.err.markdown.pos-list-size-not-match: \"The number of position ranges does not match the number of replacement values: expected={expectedCount},actual={actualCount}\"\n" +
  "nop.err.markdown.section-not-defined-in-tpl: \"Section defined in Markdown text is not defined in the template: {title}'\"\n" +
  "nop.err.match.assert-op-match-fail: \"The value [{value}] at [{jsonPath}] does not satisfy the match condition: filterOp={filterOp}\"\n" +
  "nop.err.match.between-check-fail: \"The value [{value}] at [{jsonPath}] is not within the valid range: filterOp={filterOp},min={min},max={max}'\"\n" +
  "nop.err.match.check-match-fail: \"The value [{value}] at [{jsonPath}] does not satisfy the match condition\"\n" +
  "nop.err.match.compare-op-match-fail: \"The value [{value}] at [{jsonPath}] does not satisfy the match condition: filterOp={filterOp},pattern={pattern}\"\n" +
  "nop.err.match.config-options-not-map: \"Configuration object must be a Map type or a JSON text that can be parsed into a Map\"\n" +
  "nop.err.match.expr-match-fail: \"The value [{value}] at [{jsonPath}] does not satisfy the match condition: expected={expected}'\"\n" +
  "nop.err.match.field-not-exists: \"The field at [{jsonPath}] does not exist in the data'\"\n" +
  "nop.err.match.field-not-list: \"The value at [{jsonPath}] is not a list type'\"\n" +
  "nop.err.match.field-not-object: \"The value at [{jsonPath}] is not an object type'\"\n" +
  "nop.err.match.field-value-not-expected: \"The value at [{jsonPath}] does not match the expected value: value={value},expected={expected}'\"\n" +
  "nop.err.match.field-value-not-null: \"The value at [{jsonPath}] should be null, but it is [{value}]'\"\n" +
  "nop.err.match.invalid-range-expr: \"Invalid range expression, should be in the format min,max\"\n" +
  "nop.err.match.invalid-var-name: \"Invalid variable name format: {varName}\"\n" +
  "nop.err.match.list-size-not-match: \"The size of the list at [{jsonPath}] is {size}, which is not the expected value: {expected}'\"\n" +
  "nop.err.match.not-equals-var-value: \"The value [{value}] at [{jsonPath}] does not match the value of variable [{varName}]: {varValue}'\"\n" +
  "nop.err.match.null-pattern-prop: \"The property [{name}] of match pattern [{patternName}] is null\"\n" +
  "nop.err.match.object-is-null: \"The value at [{jsonPath}] should not be null'\"\n" +
  "nop.err.match.unknown-pattern: \"Undefined pattern match: {patternName}\"\n" +
  "nop.err.ooxml.docx.xpl-begin-end-not-match: \"The start and end parts [{endTagName}] of the xpl tag [{tagName}] marked by a hyperlink do not match: {label}\"\n" +
  "nop.err.ooxml.docx.xpl-begin-no-end: \"The xpl tag [{tagName}] marked by a hyperlink has no end part: {label}\"\n" +
  "nop.err.ooxml.docx.xpl-end-no-begin: \"The xpl tag [{tagName}] marked by a hyperlink has no start part: {label}\"\n" +
  "nop.err.ooxml.file-path-no-ext: \"File must have an extension: {path}\"\n" +
  "nop.err.ooxml.invalid-format: \"Invalid file format, parsing failed\"\n" +
  "nop.err.ooxml.lib-namespace-conflict-with-internal-namespace: \"The namespace [{namespace}] of tag library [{libPath}] conflicts with an internal namespace. The following namespaces are occupied: {nsList}\"\n" +
  "nop.err.ooxml.link-source-not-xml: \"The content of the hyperlink is not in XML format: source={source},label={label}\"\n" +
  "nop.err.ooxml.unsupported-content-type: \"Unsupported file type: {path}\"\n" +
  "nop.err.orm.add-null-element-to-collection: \"Collection elements cannot be null\"\n" +
  "nop.err.orm.alias-must-ref-to-column-or-reference: \"Alias [{propName}] must reference a column or a reference in the object model [{entityName}]\"\n" +
  "nop.err.orm.bean-not-prototype-scope: \"Bean's scope must be prototype: {scope}\"\n" +
  "nop.err.orm.collection-element-not-allow-multiple-owner: \"The [{ownerProp}] property must be set to null before it can be added to the [{collectionName}] collection\"\n" +
  "nop.err.orm.collection-is-readonly: \"Read-only collection cannot be modified: collectionName={collectionName},owner={owner}\"\n" +
  "nop.err.orm.collection-not-allow-null: \"The collection property [{propName}] of object [{entityName}] cannot be null\"\n" +
  "nop.err.orm.collection-not-in-session: \"The collection object does not belong to the current session: collectionName={entityName},owner={owner}\"\n" +
  "nop.err.orm.copy-entity-prop-not-collection: \"The value's type is [{propClass}], it cannot be copied to the collection property [{propName}] of the entity\"\n" +
  "nop.err.orm.dao.entity-name-not-for-dao: \"[{entityName}] is not the object class [{daoEntityName}] managed by OrmEntityDao'\"\n" +
  "nop.err.orm.dao.prop-not-to-one-relation: \"The property [{propName}] on entity [{entityName}] is not an object reference\"\n" +
  "nop.err.orm.dao.query-example-prop-not-inited: \"No query conditions are set, query execution is not allowed\"\n" +
  "nop.err.orm.dao.update-entity-no-current-session: \"An open OrmSession must exist in the context when updating an entity\"\n" +
  "nop.err.orm.dao.update-entity-not-managed: \"Only objects successfully loaded from the database can be updated. New entities can only call save or saveOrUpdate, not update\"\n" +
  "nop.err.orm.dim-fields-mismatch: \"The number of dimension fields in {sourceName} and {subSourceName} do not match'\"\n" +
  "nop.err.orm.dirty-entity-set-not-allow-change-tenant: \"Collection [{collectionName}] contains uncommitted changes, switching to a different tenant is not allowed: oldTenant={tenantId},currentTenant={currentTenant}\"\n" +
  "nop.err.orm.duplicate-short-entity-name: \"The short name of entity [{entityName}] duplicates the short name of entity [{otherEntityName}]\"\n" +
  "nop.err.orm.entity-already-exists: \"Entity object [{entityName}:{entityId}] already exists, inserting duplicate records is not allowed\"\n" +
  "nop.err.orm.entity-id-not-set: \"The primary key field [{propName}] of the entity is not set, and there is no seq tag on the primary key field for automatic generation\"\n" +
  "nop.err.orm.entity-is-readonly: \"Read-only object cannot be modified: {entity}\"\n" +
  "nop.err.orm.entity-no-content-prop: \"The entity model [{entityName}] does not have a field marked as content\"\n" +
  "nop.err.orm.entity-no-id-prop: \"Object [{entityName}] does not have a primary key property defined, loading by id is not supported\"\n" +
  "nop.err.orm.entity-not-detached: \"Before executing the attach function, the entity object [{entityName}] must first be evicted from its original session\"\n" +
  "nop.err.orm.entity-not-in-session: \"Object does not belong to the current session: entityName={entityName},id={entityId}'\"\n" +
  "nop.err.orm.entity-pk-nop-prop: \"The composite primary key of the entity does not contain property [{propName}]\"\n" +
  "nop.err.orm.entity-prop-id-not-match-def-in-model: \"The property ID order in entity [{entityName}] does not match the definition order in the model: property with ID [{propId}] corresponds to property [{entityPropName}] in the entity, and property [{propName}] in the model. Code regeneration may be required\"\n" +
  "nop.err.orm.entity-prop-is-dirty: \"Property [{propName}] of entity [{entityName}] has been modified, reloading is not allowed\"\n" +
  "nop.err.orm.entity-prop-not-allow-set: \"Property [{propName}] of entity object [{entityName}:{entityId}] does not support the set method\"\n" +
  "nop.err.orm.entity-prop-not-ref-collection: \"Property [{propName}] of object [{entityName}] is not a collection property\"\n" +
  "nop.err.orm.entity-prop-not-ref-entity: \"Property [{propName}] of object [{entityName}] is not an object reference\"\n" +
  "nop.err.orm.entity-prop-not-updatable: \"Property [{propName}] of entity object [{entityName}] does not support modification\"\n" +
  "nop.err.orm.entity-prop-type-conversion-fail: \"Type conversion failed. The type of property [{propName}] of entity [{entityName}] is [{targetType}], while the type of value [{value}] is [{srcType}]\"\n" +
  "nop.err.orm.entity-rev-ver-is-less-than-his-ver: \"The new revision version {revVer} of entity object [{entityName}:{entityId}] must be greater than the historical revision version {revBeginVer}\"\n" +
  "nop.err.orm.entity-set-element-not-kv-table: \"The elements of collection [{collectionName}] are not of type IOrmKeyValueTable, setting dynamic properties is not supported\"\n" +
  "nop.err.orm.entity-set-no-key-prop: \"Collection object [{collectionName}] has no keyProp defined, access as an extension property is not supported\"\n" +
  "nop.err.orm.entity-unknown-prop: \"Entity object [{entityName}:{entityId}] does not support property [{propName}]\"\n" +
  "nop.err.orm.entity-version-changed: \"The optimistic lock version on entity object [{entityName}:{entityId}] has changed: {oldVersion}=>{version}\"\n" +
  "nop.err.orm.entity.already-has-entity-model: \"The entity's metadata object has already been initialized and cannot be set again\"\n" +
  "nop.err.orm.entity.null-entity-model: \"The entity's metadata object has not been initialized\"\n" +
  "nop.err.orm.entity.prop-change-not-allow-dirty: \"Fields that have already been modified are not allowed to be delta updated\"\n" +
  "nop.err.orm.flush-loop-count-exceed-limit: \"The number of flush loop executions has exceeded the maximum limit\"\n" +
  "nop.err.orm.invalid-composite-pk-part: \"Part [{value}] of the composite primary key [{entityId}] of object [{entityName}] is not of the expected data type [{targetType}]\"\n" +
  "nop.err.orm.invalid-composite-pk-part-count: \"The composite primary key [{entityId}] of object [{entityName}] should consist of {count} parts\"\n" +
  "nop.err.orm.invalid-entity-id: \"The ID [{entityId}] of entity object [{entityName}] has an incorrect type\"\n" +
  "nop.err.orm.invalid-entity-name: \"Invalid object name: {entityName}\"\n" +
  "nop.err.orm.invalid-field-name: \"Invalid field name: {fieldName}\"\n" +
  "nop.err.orm.invalid-func-name: \"Invalid function name: {funcName}\"\n" +
  "nop.err.orm.invalid-owner-name: \"Invalid owner name: {owner}\"\n" +
  "nop.err.orm.invalid-prop-id: \"The propId of entity object [{entityName}:{entityId}] must be between 1 and {propIdBound}: {propId}\"\n" +
  "nop.err.orm.lock-entity-fail: \"Failed to lock object [{entityName}:{entityId}]\"\n" +
  "nop.err.orm.lock-entity-must-not-be-dirty: \"The object must be locked before it can be modified; locking an already modified object is not allowed\"\n" +
  "nop.err.orm.lock-must-run-in-txn: \"The lock statement must be executed within a transaction\"\n" +
  "nop.err.orm.mandatory-prop-is-null: \"The non-null property [{propName}] of entity object [{entityName}:{entityId}] is null\"\n" +
  "nop.err.orm.missing-tenant-id: \"The tenant property [{propName}] is not set for entity object [{entityName}:{entityId}]\"\n" +
  "nop.err.orm.missing-tenant-id-in-context: \"Tenant is not set in the context when accessing entity object [{entityName}:{entityId}]\"\n" +
  "nop.err.orm.model.col-data-type-not-match-domain-definition: \"The data type definition [{dataType}] of column [{colName}] on entity [{entityName}] does not match the type definition [domainDataType] on the data domain\"\n" +
  "nop.err.orm.model.col-no-std-sql-type: \"Column [{colName}] on entity [{entityName}] has no SQL data type set and no data domain specified\"\n" +
  "nop.err.orm.model.compute-prop-no-getter: \"Computed property [{propName}] of entity [{entityName}] has no getter defined, getting the value is not supported\"\n" +
  "nop.err.orm.model.compute-prop-no-setter: \"Computed property [{propName}] of entity [{entityName}] has no setter defined, setting the value is not supported\"\n" +
  "nop.err.orm.model.duplicate-col-code: \"Columns [{propName}] and [{otherPropName}] of object model [{entityName}] both have the code [{colCode}]\"\n" +
  "nop.err.orm.model.duplicate-entity-short-name: \"The short name of entity [{entityName}] conflicts with the short name of entity [{otherEntityName}]\"\n" +
  "nop.err.orm.model.duplicate-prop: \"Duplicate property [{propName}] in object model [{entityName}]\"\n" +
  "nop.err.orm.model.duplicate-prop-id: \"Columns [{propName}] and [{otherPropName}] of object model [{entityName}] both have the ID [{propId}]\"\n" +
  "nop.err.orm.model.entity-model-no-pk: \"Object model [{entityName}] has no primary key defined\"\n" +
  "nop.err.orm.model.entity-name-conflicted: \"Entity name cannot be duplicated: {entityName}\"\n" +
  "nop.err.orm.model.invalid-column-domain: \"The data domain [{domain}] set on column [{colName}] of entity [{entityName}] is not defined in the model\"\n" +
  "nop.err.orm.model.invalid-prop-id: \"The ID of column [{propName}] in object model [{entityName}] must be greater than 0 and less than 2000\"\n" +
  "nop.err.orm.model.invalid-prop-name: \"The property name [{propName}] of entity [{entityName}] is invalid\"\n" +
  "nop.err.orm.model.invalid-sql-type: \"Invalid SQL data type format\"\n" +
  "nop.err.orm.model.join-column-count-less-than-pk-column-count: \"The number of join conditions for the reference property [{propName}] of entity [{entityName}] is less than the number of primary key columns of the referenced entity. Only primary-foreign key joins are supported.\"\n" +
  "nop.err.orm.model.join-columns-not-match-pk: \"The join conditions of reference property [{propName}] on entity [{entityName}] do not match primary key column [{colName}] of referenced entity [{refEntityName}]. Only primary-foreign key joins are supported.\"\n" +
  "nop.err.orm.model.multiple-label-prop: \"Multiple fields in entity [{entityName}] are marked as label fields: {propName}, {otherPropName}\"\n" +
  "nop.err.orm.model.multiple-state-prop: \"Multiple fields in entity [{entityName}] are marked as state fields: {propName}, {otherPropName}\"\n" +
  "nop.err.orm.model.multiple-version-prop: \"Multiple fields in entity [{entityName}] are marked as optimistic lock fields: {propName}, {otherPropName}\"\n" +
  "nop.err.orm.model.no-col-with-tag: \"No column with tag [{tag}] is defined in entity [{entityName}]\"\n" +
  "nop.err.orm.model.ref-depends-contains-loop: \"The dependency relationship of the object model cannot contain circular dependencies\"\n" +
  "nop.err.orm.model.ref-entity-no-prop: \"Property [{propName}] is not defined on the referenced object [{refEntityName}]\"\n" +
  "nop.err.orm.model.ref-entity-prop-not-primary-key: \"The referenced property [{propName}] is not the primary key of the referenced object [{refEntityName}], only primary-foreign key joins are supported\"\n" +
  "nop.err.orm.model.ref-join-must-be-on-columns-or-id: \"The join condition of reference property [{refName}] must be defined on data columns or the primary key property\"\n" +
  "nop.err.orm.model.ref-join-no-condition: \"The join condition for reference property [{refName}] on object [{entityName}] is empty\"\n" +
  "nop.err.orm.model.ref-prop-not-column: \"The reference property [{propName}] of entity [{entityName}] is not a column in the database, only primary-foreign key joins are supported\"\n" +
  "nop.err.orm.model.ref-unknown-entity: \"The property [{refName}] of object model [{entityName}] references an unknown object [{refEntityName}]\"\n" +
  "nop.err.orm.model.relation-join-is-empty: \"The join condition for property [{refName}] of object [{entityName}] is empty\"\n" +
  "nop.err.orm.model.unknown-collection-name: \"Undefined object collection: {collectionName}\"\n" +
  "nop.err.orm.model.unknown-column: \"Column [{colName}] is not defined on entity [{entityName}], note this is the Java property name, not the database column name\"\n" +
  "nop.err.orm.model.unknown-column-code: \"No column with code [{colCode}] is defined on entity [{entityName}]\"\n" +
  "nop.err.orm.model.unknown-column-prop-id: \"No column with ID [{propId}] is defined on entity [{entityName}]\"\n" +
  "nop.err.orm.model.unknown-component-prop: \"Property [{propName}] is not defined on component object [{componentClass}]\"\n" +
  "nop.err.orm.model.unknown-entity-model-for-table: \"No entity model defined for database table: {tableName}\"\n" +
  "nop.err.orm.model.unknown-entity-name: \"Undefined object name: {entityName}\"\n" +
  "nop.err.orm.model.unknown-prop: \"Property [{propName}] is not defined on entity [{entityName}]\"\n" +
  "nop.err.orm.model.unknown-prop-id: \"No column with ID [{propId}] is defined on entity [{entityName}]\"\n" +
  "nop.err.orm.no-permission-for-sql: \"No permission\"\n" +
  "nop.err.orm.nop-update-time-col: \"Entity [{entityName}] does not have a modification time field defined\"\n" +
  "nop.err.orm.not-allow-process-entity-in-other-tenant: \"Accessing data in other tenants is not allowed\"\n" +
  "nop.err.orm.not-current-revision: \"The version [{revEndVer}] of entity object [{entityName}:{entityId}] is not the latest version\"\n" +
  "nop.err.orm.not-in-session: \"No open ORM session in the context\"\n" +
  "nop.err.orm.not-singleton-set: \"The number of elements in collection [{collectionName}] is not 1, it is not a singleton collection\"\n" +
  "nop.err.orm.not-support-compute: \"Object [{entityName}:{entityId}] does not support computed property [{propName}]\"\n" +
  "nop.err.orm.not-support-multiple-query-space-in-one-sql: \"A single SQL statement can only access one data source: sql={sql},querySpace={querySpace}\"\n" +
  "nop.err.orm.null-binder-for-column: \"No corresponding data binding interface found for the type [{sqlType}] of column [{colName}] of object [{entityName}]\"\n" +
  "nop.err.orm.prop-id-is-reserved: \"The property name of object model [{entityName}] cannot be 'id', as 'id' is a reserved system name\"\n" +
  "nop.err.orm.query-invalid-join: \"Unsupported join type\"\n" +
  "nop.err.orm.query-no-dim-fields: \"The query object has no dimFields property specified\"\n" +
  "nop.err.orm.query-not-allow-group-by: \"Group by is not supported when the query list contains fields from associated sub-tables\"\n" +
  "nop.err.orm.query-duplicate-field-label: \"Duplicate result field name [{label}] (main-table and sub-table fields are written into the same result map), please set an alias on one of them\"\n" +
  "nop.err.orm.query-unsupported-field-attr: \"MDX queries do not support the field attribute [{attr}], it will be silently ignored\"\n" +
  "nop.err.orm.query-timeout: \"Query execution timed out\"\n" +
  "nop.err.orm.read-only-session-not-allow-update: \"Read-only session does not support modification operations\"\n" +
  "nop.err.orm.save-entity-not-transient: \"The current entity state is [{status}], saving is not allowed. Only entities in the TRANSIENT state can be saved\"\n" +
  "nop.err.orm.save-entity-replace-existing-entity: \"An entity of type [{entityName}] with primary key [{entityId}] already exists in the session, inserting an entity with the same primary key is not allowed\"\n" +
  "nop.err.orm.session-closed: \"Session is closed\"\n" +
  "nop.err.orm.session-not-run-on-context: \"ORM session can only be accessed on a single thread, concurrent access is not supported\"\n" +
  "nop.err.orm.session.not-attached: \"The entity is not attached to a session, it cannot be accessed\"\n" +
  "nop.err.orm.sql-lib.convert-return-type-fail: \"Result type conversion error\"\n" +
  "nop.err.orm.sql-lib.invalid-col-index: \"The index of the column configuration in the SQL statement must be between 0 and 1000\"\n" +
  "nop.err.orm.sql-lib.invalid-sql-name: \"sqlName[{sqlName}] format is invalid, the required format is sqlLibName.sqlItemName\"\n" +
  "nop.err.orm.sql-lib.unknown-sql-item: \"Item [{sqlItemName}] is not defined in the SQL library file [{path}]\"\n" +
  "nop.err.orm.sql-param-count-mismatch: \"The number of parameters in the SQL statement is incorrect, current value: {count}, expected: {expected}\"\n" +
  "nop.err.orm.tenant-id-not-allow-change: \"Tenant ID cannot be changed\"\n" +
  "nop.err.orm.unknown-collection-persister: \"Undefined collection persister class: {collectionName}\"\n" +
  "nop.err.orm.unknown-compute-prop-arg: \"Computed property [{propName}] of object [{entityName}] does not support argument [{argName}]\"\n" +
  "nop.err.orm.unknown-entity-persister: \"Undefined entity persister class: {entityName}\"\n" +
  "nop.err.orm.unknown-fragment: \"Unknown SQL fragment: {fragmentId}\"\n" +
  "nop.err.orm.unsupported-data-type: \"Unsupported data type: {dataType}\"\n" +
  "nop.err.orm.update-entity-multiple-rows: \"Multiple duplicate records found when updating entity [{entityName}:{entityId}]\"\n" +
  "nop.err.orm.update-entity-not-found: \"Failed to update entity [{entityName}:{entityId}], no matching record found, possibly due to optimistic lock failure\"\n" +
  "nop.err.orm.visit-loop-count-exceed-limit: \"The number of entity traversal loop executions has exceeded the maximum limit\"\n" +
  "nop.err.pom.reference-contains-loop: \"Maven does not allow circular dependencies\"\n" +
  "nop.err.proto.not-support-data-type: \"Unsupported type: {dataType}\"\n" +
  "nop.err.record.case-value-map-to-unknown-type: \"The case value of field [{fieldName}] maps to an undefined type: {caseValue}=>{typeName}\"\n" +
  "nop.err.record.decode-length-is-too-long: \"length\"\n" +
  "nop.err.record.field-is-mandatory: \"The value of field [{fieldName}] cannot be empty\"\n" +
  "nop.err.record.field-length-greater-than-max-value: \"fieldName\"\n" +
  "nop.err.record.field-length-is-negative: \"The length of field [{fieldName}] is negative: {length}\"\n" +
  "nop.err.record.field-length-is-too-large: \"The length of field [{fieldName}] exceeds the maximum value: {length}\"\n" +
  "nop.err.record.field-length-is-too-small: \"The length of field [{fieldName}] is less than the minimum value: {length}\"\n" +
  "nop.err.record.field-length-less-than-min-value: \"fieldName\"\n" +
  "nop.err.record.field-mapping-not-found: \"Field mapping not found: {mappingName}\"\n" +
  "nop.err.record.field-not-collection-type: \"The value of field [{fieldName}] is not a valid collection type\"\n" +
  "nop.err.record.field-value-not-in-dict: \"The value of field [{fieldName}] is not in the dictionary: {value}\"\n" +
  "nop.err.record.list-duplicate-item: \"Duplicate items are not allowed in field [{fieldName}]: key={keyValue}\"\n" +
  "nop.err.record.mapping-not-found: \"Mapping not found: {mappingName}\"\n" +
  "nop.err.record.md-list-item-not-simple-value: \"List item is not a simple value\"\n" +
  "nop.err.record.md-missing-field-not-optional: \"Missing field [{fieldName}]\"\n" +
  "nop.err.record.md-section-content-not-table: \"The content of the Markdown section must be a table: {content}\"\n" +
  "nop.err.record.md-section-not-allow-sub-section: \"Markdown section does not support sub-sections\"\n" +
  "nop.err.record.md-table-field-no-item-mapping: \"Markdown table field [{fieldName}] has no item mapping (itemMapping) configured\"\n" +
  "nop.err.record.no-enough-data: \"Not enough data to read\"\n" +
  "nop.err.record.no-enough-items: \"Only [{readCount}] items read, expected [{totalCount}]\"\n" +
  "nop.err.record.no-match-for-case-value: \"No matching type found for the case value of field [{fieldName}]: {caseValue}\"\n" +
  "nop.err.record.no-switch-on-field: \"Cannot determine type value for switch on field: {fieldName}\"\n" +
  "nop.err.record.not-enough-of-line: \"Not a newline character\"\n" +
  "nop.err.record.null-mapping-name: \"The Markdown DSL loader requires mappingName to be configured in attributes, but it is empty. Model type: {modelType}\"\n" +
  "nop.err.record.pos-not-in-cache: \"Position {pos} is not in cache\"\n" +
  "nop.err.record.type-no-fields: \"Struct has no fields defined\"\n" +
  "nop.err.record.unknown-field: \"Undefined field: {fieldName}\"\n" +
  "nop.err.record.unknown-field-codec:{codec}: \"fieldName\"\n" +
  "nop.err.record.unknown-field-type: \"Unknown field type: {typeName}\"\n" +
  "nop.err.record.unknown-from-field: \"Unknown field [{fieldName}]\"\n" +
  "nop.err.record.unknown-obj-type: \"Unknown object type: {typeName}\"\n" +
  "nop.err.record.unsupported-packet-field-length-field: \"Unsupported packet length field length: {lengthFieldLength} (expected: 1, 2, 3, 4, or 8)'\"\n" +
  "nop.err.record.value-not-match-string: \"Value does not match expectation: pos={pos},expected={expected}\"\n" +
  "nop.err.rpc.cancelled: \"RPC call canceled, reason: {reason}\"\n" +
  "nop.err.rpc.channel-closed: \"RPC channel closed\"\n" +
  "nop.err.rpc.empty-request: \"Request object is empty\"\n" +
  "nop.err.rpc.flow-control-reject: \"RPC call rejected by flow control\"\n" +
  "nop.err.rpc.flow-control.authority: \"Service authorization rule check failed\"\n" +
  "nop.err.rpc.flow-control.block: \"System is busy, request is blocked by flow control\"\n" +
  "nop.err.rpc.flow-control.degrade: \"Service degraded by flow control\"\n" +
  "nop.err.rpc.flow-control.sys: \"System rule blocked or degraded by flow control\"\n" +
  "nop.err.rpc.handler-is-suspended: \"Message handling is suspended\"\n" +
  "nop.err.rpc.invalid-import-path: \"Invalid import path: {path}'\"\n" +
  "nop.err.rpc.invalid-message-topic: \"Invalid RPC message topic: {topic}\"\n" +
  "nop.err.rpc.missing-service-header: \"Missing nop-service parameter\"\n" +
  "nop.err.rpc.no-handler: \"No suitable handler found for the RPC service\"\n" +
  "nop.err.rpc.not-allow-method-overload: \"Method [{serviceMethod}] of service [{serviceName}] does not support overloading\"\n" +
  "nop.err.rpc.not-allow-multiple-subscription: \"Multiple subscriptions to message topic are not allowed: {topic}'\"\n" +
  "nop.err.rpc.not-allowed-service-name: \"Unsupported service: {serviceName}\"\n" +
  "nop.err.rpc.request-args-count-mismatch: \"Request argument count mismatch for service method [{serviceMethod}]\"\n" +
  "nop.err.rpc.request-body-not-list: \"The data content of the request object must be a list type\"\n" +
  "nop.err.rpc.timeout: \"RPC call timed out\"\n" +
  "nop.err.rpc.too-many-inflight-messages: \"Too many in-flight RPC messages, exceeding the maximum limit [{maxWaitRequests}]\"\n" +
  "nop.err.rpc.unknown-service: \"Undefined service: {serviceName}\"\n" +
  "nop.err.rpc.unsupported-proto-version: \"Unsupported protocol version: {version}'\"\n" +
  "nop.err.schema.mandatory-prop-is-empty: \"Property [{propName}] cannot be empty\"\n" +
  "nop.err.schema.obj-schema-no-prop: \"The object does not have a property named [{propName}] defined\"\n" +
  "nop.err.schema.prop-convert-to-type-fail: \"The value [{value}] of property [{propName}] cannot be converted to type [{targetType}]\"\n" +
  "nop.err.schema.prop-length-greater-than-max-length: \"The length of the value [{value}] of property [{propName}] exceeds the maximum length [{maxLength}]\"\n" +
  "nop.err.schema.prop-length-greater-than-utf8-length: \"The UTF-8 length of the value [{value}] of property [{propName}] exceeds the maximum length [{maxLength}]\"\n" +
  "nop.err.schema.prop-length-less-than-min-length: \"The length of the value [{value}] of property [{propName}] is less than the minimum length [{maxLength}]\"\n" +
  "nop.err.schema.prop-not-match-pattern: \"The value of property [{propName}] does not match the required format\"\n" +
  "nop.err.schema.prop-value-not-collection: \"The value of property [{propName}] is not a collection type\"\n" +
  "nop.err.schema.prop-value-not-in-dict: \"The value [{value}] of property [{propName}] is not in the dictionary [{dictName}] definition\"\n" +
  "nop.err.schema.prop-value-not-map: \"The value of property [{propName}] is not a Map type\"\n" +
  "nop.err.schema.prop-value-too-large: \"The value [{value}] of property [{propName}] is greater than the minimum value [{minValue}]\"\n" +
  "nop.err.schema.prop-value-too-small: \"The value [{value}] of property [{propName}] is less than the minimum value [{minValue}]\"\n" +
  "nop.err.schema.std-domain-validation-fail: \"The value [{value}] of property [{propName}] does not meet the [{stdDomain}] format requirements\"\n" +
  "nop.err.script.compile-error: \"Script compilation error: {errMsg}\"\n" +
  "nop.err.shell.exec-command-fail: \"Failed to execute command line program: {command}\"\n" +
  "nop.err.shell.exec-command-timeout: \"Command line program execution timed out: command={command}, timeout={timeout}\"\n" +
  "nop.err.shell.invalid-task-name: \"The name of a Shell task cannot contain special characters and must correspond to a script file in the file system: {taskName}\"\n" +
  "nop.err.shell.not-allow-change-file-perm: \"Changing file permissions is not allowed: {file}\"\n" +
  "nop.err.socket.accept-fail: \"Network connection failed\"\n" +
  "nop.err.socket.connect-fail: \"Network connection failed\"\n" +
  "nop.err.socket.read-fail: \"Network read data failed\"\n" +
  "nop.err.socket.read-timeout: \"Read data timed out\"\n" +
  "nop.err.socket.write-fail: \"Network write data failed\"\n" +
  "nop.err.sql.unknown-lib-path: \"SQL library file does not exist: {path}\"\n" +
  "nop.err.task.cancelled: \"Task has been canceled\"\n" +
  "nop.err.task.graph-no-active-step: \"Graph [{stepPath}] has no active steps, but the process has not yet finished\"\n" +
  "nop.err.task.graph-step-contains-loop: \"Graph step [{graphStepName}] contains a loop, which is not allowed. The following connections need to be removed: {loopEdges}\"\n" +
  "nop.err.task.duplicate-step-in-graph: \"Graph step [{graphStepName}] contains a duplicate step name [{stepName}]\"\n" +
  "nop.err.task.graph-step-no-enter-steps: \"Graph step [{stepName}] must have a start step specified\"\n" +
  "nop.err.task.graph-step-no-exit-steps: \"Graph step [{stepName}] must have an exit step specified\"\n" +
  "nop.err.task.invalid-custom-type: \"The customType attribute of a node must include a namespace, e.g., customType='gpt:simple'\"\n" +
  "nop.err.task.loop-step-invalid-loop-var: \"The loop variable settings for the loop step are incorrect: begin={begin},end={end},step={step}\"\n" +
  "nop.err.task.mandatory-input-not-allow-empty: \"Input [{inputName}] of step [{stepPath}] cannot be empty\"\n" +
  "nop.err.task.nop-persist-state-store: \"No persistent task state store defined\"\n" +
  "nop.err.task.request-rate-exceed-limit: \"Access rate exceeds the limit: TPS={requestPerSecond}\"\n" +
  "nop.err.task.static-method-not-found: \"Static method [{methodName}({argCount})] not found in class [{className}]\"\n" +
  "nop.err.task.step-mandatory-output-is-empty: \"Output [{output}] of step [{stepPath}] cannot be empty\"\n" +
  "nop.err.task.step-timeout: \"Step timed out\"\n" +
  "nop.err.task.step.async-return-next-step-should-not-be-async: \"The result of an asynchronous step should not be the ASYNC marker\"\n" +
  "nop.err.task.step.not-restartable: \"Step [{stepName}] does not allow multiple executions\"\n" +
  "nop.err.task.step.null-async-promise: \"The thread-local variable [asyncPromise] for an asynchronous step should not be null\"\n" +
  "nop.err.task.step.retry-times-exceed-limit: \"Step retry count exceeds the limit\"\n" +
  "nop.err.task.throttle-timeout: \"Throttling wait timed out for step [{stepPath}] of task [{taskName}]\"\n" +
  "nop.err.task.unknown-next-step: \"Step [{stepPath}] does not support transitioning to sub-step [{nextStep}]\"\n" +
  "nop.err.task.unknown-step-in-graph: \"Step [{stepName}] is not defined in graph [{graphStepName}]\"\n" +
  "nop.err.task.unknown-step-in-lib: \"Step [{stepName}] is not defined in task library [{libName}]\"\n" +
  "nop.err.task.unknown-task-instance: \"Unknown task instance: {taskInstanceId}\"\n" +
  "nop.err.task.unknown-wait-step: \"The step [{waitStep}] that step [{stepName}] is waiting for is not defined\"\n" +
  "nop.err.task.unresolved-method-owner: \"Method reference [{methodRef}] uses an undefined class\"\n" +
  "nop.err.task.unsupported-step-type: \"Unsupported type for node [{stepName}]: {stepType}\"\n" +
  "nop.err.tree.duplicate-node-id: \"Multiple nodes have the same id: {nodeId}\"\n" +
  "nop.err.vue.duplicate-component-name: \"Component name duplicates a defined or imported component name: {componentName}'\"\n" +
  "nop.err.vue.invalid-node-type: \"Undefined node type: {type}\"\n" +
  "nop.err.vue.slot-no-allow-slot-child: \"A slot's child nodes cannot define another slot\"\n" +
  "nop.err.vue.template-no-slot-name: \"Template does not specify a slot name via v-slot:[name]\"\n" +
  "nop.err.vue.v-child-not-allow-attr: \"Child nodes prefixed with v: are an extended representation of attributes and cannot have attributes themselves\"\n" +
  "nop.err.vue.v-child-not-allow-slot: \"Child nodes prefixed with v: are an extended representation of attributes and cannot have slots\"\n" +
  "nop.err.web.dynamic-file-missing-mock-block: \"No matching @enc-mock section found\"\n" +
  "nop.err.web.invalid-page-file-types: \"The request path [{path}] is not a page file, the file extension must be {allowedFileTypes}\"\n" +
  "nop.err.web.js-comment-not-end-properly: \"JS comment did not end properly\"\n" +
  "nop.err.web.missing-resource: \"Resource file [{path}] does not exist\"\n" +
  "nop.err.web.page-not-allow-edit: \"Edit mode is not enabled, editing page files is not allowed\"\n" +
  "nop.err.web.page-resource-not-file: \"Page resource [{path}] is not a file, modification is not allowed\"\n" +
  "nop.err.web.unsupported-file-type: \"The request path [{path}] is not an allowed file type, the file extension must be {allowedFileTypes}\"\n" +
  "nop.err.xlang.break-statement-not-in-loop: \"The break statement must be inside a loop\"\n" +
  "nop.err.xlang.const-decl-no-initializer: \"Constant declaration has no initializer expression\"\n" +
  "nop.err.xlang.continue-statement-not-in-loop: \"The continue statement must be inside a loop\"\n" +
  "nop.err.xlang.debugger-already-closed: \"Debugger is already closed\"\n" +
  "nop.err.xlang.declare-var-conflicts: \"Variable definition [{varName}] has a naming conflict between [{varDecl1}] and [{varDecl2}]\"\n" +
  "nop.err.xlang.duplicate-bean-class: \"Duplicate beanClass definition for the node: {beanClass}\"\n" +
  "nop.err.xlang.exec.arg-not-throwable: \"The result of the expression is not a Throwable type: {expr}\"\n" +
  "nop.err.xlang.exec.array-binding-not-list: \"The return value [{value}] of the ArrayBinding expression is not a List type\"\n" +
  "nop.err.xlang.exec.array-not-allow-function: \"Array type does not support function: {funcName}\"\n" +
  "nop.err.xlang.exec.call-func-fail: \"Failed to call function\"\n" +
  "nop.err.xlang.exec.call-null-function: \"The function expression returned null, cannot call the function: {funcExpr}'\"\n" +
  "nop.err.xlang.exec.class-no-constructor: \"No matching constructor found on class [{className}]\"\n" +
  "nop.err.xlang.exec.class-no-static-field: \"No static property [{propName}] defined on class [{className}]\"\n" +
  "nop.err.xlang.exec.class-no-static-method: \"No static method [{methodName}] defined on class [{className}] or argument count mismatch\"\n" +
  "nop.err.xlang.exec.class-not-allow-attr-expr: \"Executing an attribute expression on a static class is not allowed: {className}\"\n" +
  "nop.err.xlang.exec.collect-result-not-single-node: \"The c:collect tag is in singleMode, but the execution result was not a single node\"\n" +
  "nop.err.xlang.exec.convert-func-only-allow-one-arg: \"Type conversion function [{funcName}] only allows one argument\"\n" +
  "nop.err.xlang.exec.expr-not-return-func: \"The result of the expression is not a function type: {funcExpr}\"\n" +
  "nop.err.xlang.exec.for-in-items-must-be-map: \"The items expression in a for-in statement must return a Map type object\"\n" +
  "nop.err.xlang.exec.get-attr-on-null-obj: \"The object expression [{objExpr}] returned null, cannot access property [{attrExpr}]\"\n" +
  "nop.err.xlang.exec.identifier-not-initialized: \"Variable [{varName}] has not been initialized\"\n" +
  "nop.err.xlang.exec.inject-param-not-name-or-type: \"The argument of the inject function must be a string or a Class type\"\n" +
  "nop.err.xlang.exec.invalid-arg-count: \"Incorrect number of arguments: expected={expected}\"\n" +
  "nop.err.xlang.exec.invoke-function-fail: \"Failed to invoke function\"\n" +
  "nop.err.xlang.exec.invoke-method-fail: \"Failed to invoke method [{funcName}] on object [{className}]\"\n" +
  "nop.err.xlang.exec.log-message-not-allow-empty: \"The first argument of the log function is a message template and it cannot be empty\"\n" +
  "nop.err.xlang.exec.loop-step-must-not-be-zero: \"The step parameter of a loop cannot be 0\"\n" +
  "nop.err.xlang.exec.make-prop-null: \"The return value of makeProperty cannot be null\"\n" +
  "nop.err.xlang.exec.make-prop-obj-null: \"The object for makeProperty is null\"\n" +
  "nop.err.xlang.exec.no-obj-method: \"No method [{funcName}({argCount})] defined on object of type [{className}]\"\n" +
  "nop.err.xlang.exec.not-literal-value: \"The expression is not a literal value, unable to get a static value\"\n" +
  "nop.err.xlang.exec.not-readable-prop: \"Property [{propName}] on class [{className}] is not readable\"\n" +
  "nop.err.xlang.exec.not-supported-node: \"Unsupported syntax node\"\n" +
  "nop.err.xlang.exec.not-supported-operator: \"Unsupported operator: {op}\"\n" +
  "nop.err.xlang.exec.not-writable-prop: \"Property [{propName}] on class [{className}] is not writable\"\n" +
  "nop.err.xlang.exec.obj-attr-is-null: \"The value of object attribute [{attrExpr}] is null\"\n" +
  "nop.err.xlang.exec.obj-prop-is-null: \"The value of object property [{propName}] is null\"\n" +
  "nop.err.xlang.exec.obj-unknown-method: \"No corresponding method definition [{methodName}] found on class [{className}] or argument count mismatch\"\n" +
  "nop.err.xlang.exec.object-binding-not-map: \"The return value [{value}] of the ObjectBinding expression is not a Map type\"\n" +
  "nop.err.xlang.exec.program-should-not-use-external-closure-var: \"Program should not use an external closure variable: {varName}\"\n" +
  "nop.err.xlang.exec.read-attr-expr-return-null: \"The return value of the attribute expression [{attrExpr}] cannot be null\"\n" +
  "nop.err.xlang.exec.read-attr-fail: \"Failed to access attribute [{attrValue}] of object [{className}]\"\n" +
  "nop.err.xlang.exec.read-attr-not-string: \"Accessing attribute [{attrValue}] on object [{className}] failed\"\n" +
  "nop.err.xlang.exec.read-prop-fail: \"Failed to access property [{propName}] of object [{className}]\"\n" +
  "nop.err.xlang.exec.scope-var-is-undefined: \"Scope variable [{varName}] is not defined\"\n" +
  "nop.err.xlang.exec.spread-item-not-map: \"The return value [{value}] of the spread expression is not a Map type\"\n" +
  "nop.err.xlang.exec.throw-exception: \"Exception thrown\"\n" +
  "nop.err.xlang.exec.throw-invalid-error: \"The exception object thrown by a throw statement can only be an error code or a Throwable type\"\n" +
  "nop.err.xlang.exec.throw-null-exception: \"The argument of the throw statement is null\"\n" +
  "nop.err.xlang.exec.too-few-args: \"Not enough arguments: minArgCount={minCount}\"\n" +
  "nop.err.xlang.exec.too-many-args: \"Too many arguments, limit exceeded: maxArgCount={maxCount}\"\n" +
  "nop.err.xlang.exec.unknown-prop: \"No property [{propName}] defined on class [{className}]\"\n" +
  "nop.err.xlang.exec.unknown-static-field: \"No static property [{propName}] defined on class [{className}]\"\n" +
  "nop.err.xlang.exec.value-not-allow-empty: \"Value cannot be empty\"\n" +
  "nop.err.xlang.exec.value-not-allow-null: \"Value cannot be null\"\n" +
  "nop.err.xlang.exec.write-attr-expr-return-null: \"The return value of the attribute expression [{attrExpr}] cannot be null\"\n" +
  "nop.err.xlang.exec.write-attr-fail: \"Failed to set attribute [{attrValue}] of object [{className}]\"\n" +
  "nop.err.xlang.exec.write-prop-fail: \"Failed to set property [{propName}] of object [{className}]\"\n" +
  "nop.err.xlang.exec.write-prop-obj-null: \"Object cannot be null when setting a property\"\n" +
  "nop.err.xlang.exec.xml-ext-attrs-not-map: \"The return value of the attrs expression is not a Map type\"\n" +
  "nop.err.xlang.expr-not-json-value: \"Expression is not in JSON format: {expr}\"\n" +
  "nop.err.xlang.expr-not-qualified-name: \"Expression is not a valid name: {expr}\"\n" +
  "nop.err.xlang.expr.binary-op-no-left-value: \"Binary operator [{op}] has no valid left-hand side expression\"\n" +
  "nop.err.xlang.expr.binary-op-no-right-value: \"Binary operator [{op}] has no valid right-hand side expression\"\n" +
  "nop.err.xlang.expr.empty-brace: \"Expression inside parentheses cannot be empty\"\n" +
  "nop.err.xlang.expr.filter-op-invalid-arg-count: \"The number of arguments [{argCount}] for filter operator [{op}] is not {expected}\"\n" +
  "nop.err.xlang.expr.invalid-attr-expr: \"Failed to parse attribute expression\"\n" +
  "nop.err.xlang.expr.json-literal-not-allow-prop-access: \"JSON literal does not allow direct property access\"\n" +
  "nop.err.xlang.expr.missing-factor: \"Missing expression part\"\n" +
  "nop.err.xlang.expr.not-allow-cp-expr: \"Compile-time expressions are not supported\"\n" +
  "nop.err.xlang.expr.not-cp-expr: \"Only compile-time expressions are allowed\"\n" +
  "nop.err.xlang.expr.not-end-properly: \"Parse failed, expression did not end properly\"\n" +
  "nop.err.xlang.expr.not-executable: \"Not an executable expression\"\n" +
  "nop.err.xlang.expr.not-expected-op: \"Not the expected operator: {expected}\"\n" +
  "nop.err.xlang.expr.not-literal: \"Expression must return a constant value\"\n" +
  "nop.err.xlang.expr.null-factor: \"The sub-expression for operator [{op}] cannot be null\"\n" +
  "nop.err.xlang.expr.token-should-not-be-keyword: \"Variable name [{token}] cannot be a keyword\"\n" +
  "nop.err.xlang.expr.unary-op-no-expr: \"No valid expression after unary operator [{op}]\"\n" +
  "nop.err.xlang.expr.unexpected-char: \"Invalid character\"\n" +
  "nop.err.xlang.expr.unsupported-op: \"Unsupported operator: {op}\"\n" +
  "nop.err.xlang.expr.xpl-duplicate-attr-name: \"Duplicate attribute name in Xpl expression\"\n" +
  "nop.err.xlang.filter.unknown-biz-var: \"Undefined prefix-guided syntax variable: {varName}\"\n" +
  "nop.err.xlang.func-decl-conflict-with-global-func: \"The name of the custom function [{funcName}] conflicts with a registered global function name\"\n" +
  "nop.err.xlang.func-decl-not-allow-prefix-g: \"The name of the custom function [{funcName}] should not be prefixed with g_, which is reserved for global functions\"\n" +
  "nop.err.xlang.global-var-not-allow-change: \"Global variables cannot be modified by assignment statements in a script\"\n" +
  "nop.err.xlang.identifier-is-keyword: \"The identifier name [{name}] cannot be a system-reserved keyword\"\n" +
  "nop.err.xlang.identifier-not-allow-change: \"Constant variable [{name}] cannot be modified\"\n" +
  "nop.err.xlang.build-composite-type-fail: \"Failed to build composite type: {typeName}\"\n" +
  "nop.err.xlang.identifier-not-function: \"Variable {varName} is not a function\"\n" +
  "nop.err.xlang.import-multiple-class-conflicts: \"Importing classes [{class1}] and [{class2}] with the same alias {alias} causes a naming conflict\"\n" +
  "nop.err.xlang.import-multiple-lib-conflicts: \"Naming conflict when importing tags [{tag1}] and [{tag2}]\"\n" +
  "nop.err.xlang.imported-class-alias-is-built-in-type-name: \"The alias of an imported class cannot be a system built-in type name: {alias}\"\n" +
  "nop.err.xlang.imported-class-alias-must-starts-with-uppercase: \"The alias of an imported class must start with an uppercase letter\"\n" +
  "nop.err.xlang.initializer-only-allow-literal: \"Default function values can only be literals, dynamic expressions are not allowed\"\n" +
  "nop.err.xlang.invalid-method-ref: \"Invalid method reference: {methodRef}\"\n" +
  "nop.err.xlang.invalid-parse-tree: \"Invalid parse tree structure\"\n" +
  "nop.err.xlang.invalid-var-name: \"Invalid variable name: {varName}\"\n" +
  "nop.err.xlang.java.not-support-class-type-parameter: \"Defining generic classes is not supported: {className}\"\n" +
  "nop.err.xlang.java.type-alias-conflicted: \"Type name conflicts with an imported class name or another class name defined in this file: {typeName}\"\n" +
  "nop.err.xlang.java.unsupported-element-value: \"Unsupported value type: {value}\"\n" +
  "nop.err.xlang.javac.parse-fail: \"Failed to parse java file\"\n" +
  "nop.err.xlang.macro.func-arg-must-be-template-literal-or-string-literal: \"The argument of a template macro function must be a template literal or a string literal type\"\n" +
  "nop.err.xlang.macro.invalid-arg-ast: \"The type of the macro function argument [{expr}] is incorrect, expected type is [{expectedType}], actual type is [{actualType}]\"\n" +
  "nop.err.xlang.param-name-conflicted: \"Parameter name conflict: {paramName}\"\n" +
  "nop.err.xlang.scope-var-definition-conflicts: \"Scope variable definition [{varName}] has a naming conflict between [{varDecl1}] and [{varDecl2}]\"\n" +
  "nop.err.xlang.template-expr-id-must-be-macro-function: \"The id of a template expression must be the function name of a macro function\"\n" +
  "nop.err.xlang.unresolved-identifier: \"Undefined variable: {varName}\"\n" +
  "nop.err.xlang.unresolved-implicit-var: \"Undefined implicit variable: {varName}\"\n" +
  "nop.err.xlang.not-supported-type-node: \"Composite type syntax not yet supported: {typeName}, node type: {className}\"\n" +
  "nop.err.xlang.unresolved-type: \"Unknown type: {typeName}\"\n" +
  "nop.err.xlang.unsupported-op: \"Unsupported operator: {op}\"\n" +
  "nop.err.xlang.use-var-before-declaration: \"Using variable [{varName}] before its declaration, declared at: {declLoc}, used at: {useLoc}\"\n" +
  "nop.err.xlang.var-decl-not-allow-binding: \"Var variable declaration does not allow destructuring expressions\"\n" +
  "nop.err.xlang.xdef.attr-not-allow-override-ref: \"Attribute [{attrName}] already exists and cannot be overridden\"\n" +
  "nop.err.xlang.xdef.child-not-allow-override-ref: \"Child node [{tagName}] already exists and cannot be overridden\"\n" +
  "nop.err.xlang.xdef.child-not-support-extends: \"This node does not support x:extends setting: {node}, see its XDefNode definition: {xdefPath}'\"\n" +
  "nop.err.xlang.xdef.duplicate-child: \"Child node names cannot be duplicated\"\n" +
  "nop.err.xlang.xdef.duplicate-local-ref: \"xdef:name reference name cannot be duplicated\"\n" +
  "nop.err.xlang.xdef.duplicate-node-id: \"xdef:id name cannot be duplicated\"\n" +
  "nop.err.xlang.xdef.enum-value-not-in-options: \"The value [{value}] of property [{propName}] is not in the options list [{options}]\"\n" +
  "nop.err.xlang.xdef.fn-no-type-decl: \"[{stdDomain}] is missing a function type declaration'\"\n" +
  "nop.err.xlang.xdef.illegal-body-value-for-std-domain: \"The content of node [{tagName}] does not meet the [{stdDomain}] format requirements\"\n" +
  "nop.err.xlang.xdef.illegal-class-name-for-enum-domain: \"[className] is not a valid java class name'\"\n" +
  "nop.err.xlang.xdef.illegal-content-value-for-std-domain: \"The value [{value}] of node [{tagName}] does not meet the [{stdDomain}] format requirements\"\n" +
  "nop.err.xlang.xdef.illegal-prop-value-for-std-domain: \"The value [{value}] of property [{propName}] does not meet the [{stdDomain}] format requirements\"\n" +
  "nop.err.xlang.xdef.internal-ref-node-not-allow-attrs: \"When xdef:ref is an internal reference, the node is not allowed to have other attributes: {node}\"\n" +
  "nop.err.xlang.xdef.invalid-enum-value: \"The value [{value}] of property [{propName}] is not a valid [{dictName}] enum value\"\n" +
  "nop.err.xlang.xdef.keyed-list-must-assign-bean-body-type-explicitly: \"When a node corresponds to a KeyedList type and has multiple child nodes, the xdef:bean-body-type attribute must be specified explicitly\"\n" +
  "nop.err.xlang.xdef.list-no-child: \"A list-type node has no element type defined\"\n" +
  "nop.err.xlang.xdef.list-node-not-allow-value: \"A list node is not allowed to have an xdef:value set\"\n" +
  "nop.err.xlang.xdef.map-no-child: \"A Map-type node has no element type defined\"\n" +
  "nop.err.xlang.xdef.map-node-not-allow-value: \"A Map node is not allowed to have an xdef:value set\"\n" +
  "nop.err.xlang.xdef.no-bean-class-attr: \"xdef definition is missing the xdef:bean-class attribute, cannot create DslModel\"\n" +
  "nop.err.xlang.xdef.node-no-bean-class-attr: \"An object node requires the x:bean-class attribute to specify the object class name\"\n" +
  "nop.err.xlang.xdef.prop-not-allow-override: \"Property [{propName}] already exists and cannot be overridden\"\n" +
  "nop.err.xlang.xdef.ref-not-allow-circular-reference: \"xdef:ref does not allow circular references: {refName}\"\n" +
  "nop.err.xlang.xdef.ref-only-allow-on-obj-node: \"Only object nodes are allowed to have the xdef:ref attribute. Nodes with a non-empty body-type may map to List/Map structures, not object classes\"\n" +
  "nop.err.xlang.xdef.set-no-child: \"A set-type node has no element type defined\"\n" +
  "nop.err.xlang.xdef.set-node-child-no-attr: \"A child node of a set node is missing the specified attribute [{attrName}]\"\n" +
  "nop.err.xlang.xdef.set-node-must-has-key-attr: \"A collection node marked with xdef:body-type=set must have an xdef:key-attr attribute\"\n" +
  "nop.err.xlang.xdef.simple-node-not-allow-attr: \"Simple nodes are not allowed to have attributes\"\n" +
  "nop.err.xlang.xdef.std-domain-not-allow-node-content: \"[{stdDomain}] does not support node text, only XML child node configuration'\"\n" +
  "nop.err.xlang.xdef.std-domain-not-support-options: \"[{stdDomain}] does not support extension options'\"\n" +
  "nop.err.xlang.xdef.std-domain-not-support-prop: \"[{stdDomain}] does not support property settings, only XML node configuration'\"\n" +
  "nop.err.xlang.xdef.std-domain-not-support-xml-child: \"[stdDomain] format does not support XML child nodes'\"\n" +
  "nop.err.xlang.xdef.tag-name-conflict-with-attr-name: \"Child node name cannot be the same as an attribute name: {tagName}\"\n" +
  "nop.err.xlang.xdef.union-element-type-is-unknown: \"The element of a union type must have a definite type\"\n" +
  "nop.err.xlang.xdef.unique-attr-not-allow-on-xdef-any-tag: \"The xdef:unique-attr attribute is not allowed on the xdef:any-tag tag\"\n" +
  "nop.err.xlang.xdef.unique-attr-value-must-be-node-attr: \"The name [{attrName}] specified by xdef:unique-attr must be a node attribute name\"\n" +
  "nop.err.xlang.xdef.unknown-definition-ref: \"xdef:ref definition not found: {refName}\"\n" +
  "nop.err.xlang.xdef.unknown-std-domain: \"Undefined stdDomain: {stdDomain}\"\n" +
  "nop.err.xlang.xdef.value-and-content-not-allow-both: \"xdef:value and node content represent the same thing and cannot be set simultaneously\"\n" +
  "nop.err.xlang.xdsl.attr-not-allowed: \"Disallowed attribute: {attrName}, allowed names are: {allowedNames}\"\n" +
  "nop.err.xlang.xdsl.attr-not-bean-prop: \"Attribute [{attrName}] is not a property of class [{className}]\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-boolean: \"The value [{attrValue}] of attribute [{attrName}] is not a valid boolean, allowed values are true/false or 1/0\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-class-name: \"The value [{attrValue}] of attribute [{attrName}] is not a valid java class name\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-def-type: \"The value [{attrValue}] of attribute [{attrName}] is not a valid xdef type definition\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-enum-value: \"The value [{attrValue}] of attribute [{attrName}] is not a valid enum value\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-generic-type: \"The value [{attrValue}] of attribute [{attrName}] is not a valid generic type definition\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-local-ref: \"The value [{attrValue}] of attribute [{attrName}] is not a valid reference name, it must be prefixed with @\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-prop-name: \"The value [{attrValue}] of attribute [{attrName}] is not a valid java property name\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-v-path: \"The value [{attrValue}] of attribute [{attrName}] is not a valid virtual file path\"\n" +
  "nop.err.xlang.xdsl.attr-not-valid-xml-name: \"The value [{attrValue}] of attribute [{attrName}] is not a valid XML attribute or tag name\"\n" +
  "nop.err.xlang.xdsl.attr-value-is-empty: \"The attribute [{attrName}] of node [{tagName}] cannot be empty'\"\n" +
  "nop.err.xlang.xdsl.config-child-must-be-import: \"The content of an x:config node must be c:import tags, other tags are not allowed\"\n" +
  "nop.err.xlang.xdsl.delta-node-not-inherit: \"The node is not participating in the inheritance merge operation: {node}\"\n" +
  "nop.err.xlang.xdsl.final-node-not-allow-override: \"A node already marked as final cannot be overridden\"\n" +
  "nop.err.xlang.xdsl.invalid-override-attr: \"The value of the override attribute is not within the defined range of the XDefOverride constant class\"\n" +
  "nop.err.xlang.xdsl.missing-mandatory-child: \"Missing mandatory child node [{tagName}]\"\n" +
  "nop.err.xlang.xdsl.model-no-name-attr: \"The model object does not have a name attribute\"\n" +
  "nop.err.xlang.xdsl.multiple-node-has-same-unique-attr-value: \"Multiple nodes have the same unique attribute value: {attrName}={attrValue}\"\n" +
  "nop.err.xlang.xdsl.multiple-node-with-same-tag: \"Multiple nodes have the same tag name\"\n" +
  "nop.err.xlang.xdsl.no-schema: \"A meta-model must be specified via the x:schema attribute\"\n" +
  "nop.err.xlang.xdsl.not-support-excel-model-loader: \"Excel model loading is not supported, the nop-ooxml-xlsx module is required\"\n" +
  "nop.err.xlang.xdsl.no-sub-schema-definition: \"No sub-object definition found for sub-type [{subTypeValue}]\"\n" +
  "nop.err.xlang.xdsl.node-content-not-allow-empty: \"Node content cannot be empty\"\n" +
  "nop.err.xlang.xdsl.node-duplicate-child: \"Duplicate child node name for the node: {tagName}\"\n" +
  "nop.err.xlang.xdsl.node-duplicate-child-for-map: \"Duplicate child node name for the Map node: {tagName}\"\n" +
  "nop.err.xlang.xdsl.node-not-allow-content: \"The node is not allowed to have text content\"\n" +
  "nop.err.xlang.xdsl.node-unexpected-tag-name: \"The node name is [{tagName}], but [{expected}] was expected\"\n" +
  "nop.err.xlang.xdsl.node-unique-key-value-not-allow-empty: \"The unique key [{attrName}] of node [{node}] cannot be empty\"\n" +
  "nop.err.xlang.xdsl.not-allow-merge-between-node: \"Merging between two nodes is not allowed as their merge operators are incompatible\"\n" +
  "nop.err.xlang.xdsl.not-allow-multiple-super: \"Multiple x:super child nodes are not allowed\"\n" +
  "nop.err.xlang.xdsl.not-find-prototype-node: \"The node corresponding to the x:prototype attribute does not exist: {value}\"\n" +
  "nop.err.xlang.xdsl.not-find-super-node: \"No x:super child node found. merge-super and replace-super operators require an x:super child node to be defined\"\n" +
  "nop.err.xlang.xdsl.not-required-schema: \"The schema [{schemaPath}] specified by the x:schema attribute is not the expected one [{requiredSchema}]\"\n" +
  "nop.err.xlang.xdsl.not-supported-schema-kind: \"Attribute [{propName}] does not support schema type [{schemaKind}]\"\n" +
  "nop.err.xlang.xdsl.prop-list-item-not-map: \"The value of property [{propName}] should be an object structure, null values are not allowed\"\n" +
  "nop.err.xlang.xdsl.prop-no-sub-schema-definition: \"The type of property [{propName}] is a union, but no sub-type definition was found for the sub-type [{subTypeValue}]\"\n" +
  "nop.err.xlang.xdsl.prop-value-not-list: \"The value [{value}] of property [{propName}] is not a list type\"\n" +
  "nop.err.xlang.xdsl.prop-value-not-map: \"The value [{value}] of property [{propName}] is not a Map type\"\n" +
  "nop.err.xlang.xdsl.run-extends-result-not-node: \"The output result of executing x:extends is not an XNode type\"\n" +
  "nop.err.xlang.xdsl.sub-type-prop-is-empty: \"The value of the sub-type property [{subTypeProp}] cannot be empty\"\n" +
  "nop.err.xlang.xdsl.sub-type-prop-value-not-string: \"The type of property [{propName}] is a union, and it must have a non-empty, text-type sub-type property [{subTypeProp}]\"\n" +
  "nop.err.xlang.xdsl.super-extends-invalid-path: \"The current node path is not a virtual file path, cannot use x:extends=super configuration\"\n" +
  "nop.err.xlang.xdsl.super-extends-no-current-path: \"The current node has no resource path, cannot determine the model file for x:extends=super\"\n" +
  "nop.err.xlang.xdsl.super-node-not-allow-body: \"The x:super child node is not allowed to have content\"\n" +
  "nop.err.xlang.xdsl.tag-name-not-allowed: \"Disallowed node name: {tagName}], allowed names are: {allowedNames}\"\n" +
  "nop.err.xlang.xdsl.undefined-child-node: \"This node [{tagName}] is not defined in the xdef model [{xdefNodeName}]\"\n" +
  "nop.err.xlang.xdsl.undefined-meta-cfg-var: \"No configuration variable defined: {configVars}\"\n" +
  "nop.err.xlang.xdsl.unknown-prop: \"Unknown property: {propName}\"\n" +
  "nop.err.xlang.xdsl.value-not-valid-def-type: \"The value [{value}] is not a valid xdef type definition\"\n" +
  "nop.err.xlang.xmeta.invalid-prop-meta-prop: \"The value [{value}] of property [{propName}] of propMeta is invalid\"\n" +
  "nop.err.xlang.xmeta.only-allow-one-top-class: \"Only one top-level class is allowed in each metadata definition file\"\n" +
  "nop.err.xlang.xmeta.package-member-must-be-class: \"Only java class definitions are allowed in metadata definition files, interfaces or enums are not allowed\"\n" +
  "nop.err.xlang.xmeta.schema-define-no-name-attr: \"The schema definition is missing the name attribute\"\n" +
  "nop.err.xlang.xmeta.union-schema-no-sub-type-prop: \"Child nodes of a union schema must have the xdef:bean-tag-prop attribute for type discrimination via tag name, or the union node must have the xdef:bean-sub-type-prop configuration\"\n" +
  "nop.err.xlang.xmeta.unknown-ref: \"Unknown reference definition: {refName}\"\n" +
  "nop.err.xlang.xmeta.unknown-type: \"Undefined type: {typeName}\"\n" +
  "nop.err.xlang.xpath.root-not-allow-parent-selector: \"The root node does not support the parent selector\"\n" +
  "nop.err.xlang.xpath.unknown-operator: \"Undefined XPath selector: {op}\"\n" +
  "nop.err.xlang.xpl-expr-bracket-not-match: \"#[ and ] must be paired'\"\n" +
  "nop.err.xlang.xpl-expr-invalid-mode: \"Invalid Lexer state\"\n" +
  "nop.err.xlang.xpl-expr-not-allow-nested: \"The arguments of a tag expression can only be normal expressions, not tag expressions\"\n" +
  "nop.err.xlang.xpl-expr-paren-not-match: \"( and ) must be paired\"\n" +
  "nop.err.xlang.xpl.assign-body-only-allow-field: \"The body parameter of the c:assign tag only allows field setting expressions\"\n" +
  "nop.err.xlang.xpl.assign-duplicate-field: \"The body parameter of the c:assign tag does not allow duplicate field setting expressions\"\n" +
  "nop.err.xlang.xpl.assign-no-fields: \"The c:assign tag has no field setting expressions specified\"\n" +
  "nop.err.xlang.xpl.attr-must-not-be-sys-identifier: \"Variable names for non-system variables cannot be prefixed with \u{24}: {value}\"\n" +
  "nop.err.xlang.xpl.attr-not-allow-expr: \"Node attribute [{attrName}] cannot be an expression: {value}\"\n" +
  "nop.err.xlang.xpl.attr-not-cp-expr: \"The value of attribute [{attrName}] is not a compile-time expression\"\n" +
  "nop.err.xlang.xpl.attr-not-identifier: \"Node attribute is not a valid variable name\"\n" +
  "nop.err.xlang.xpl.attr-not-simple-expr: \"Node attribute [{attrName}] is not a simple expression and does not need to be wrapped with \u{24}{ and }: {value}\"\n" +
  "nop.err.xlang.xpl.attr-not-valid-class-name: \"The value [{attrValue}] of attribute [{attrName}] is not a valid java class name\"\n" +
  "nop.err.xlang.xpl.attr-not-xml-name: \"Node attribute is not a valid XML name\"\n" +
  "nop.err.xlang.xpl.attrs-expr-value-not-map: \"The value of xpl:attrs must be a Map type: {className}\"\n" +
  "nop.err.xlang.xpl.choose-child-not-conditional-expr: \"Child nodes of a choose tag must be conditional expressions\"\n" +
  "nop.err.xlang.xpl.decorator-child-not-allow-multiple-decorated: \"Decorator does not allow multiple decorated child nodes\"\n" +
  "nop.err.xlang.xpl.decorator-child-not-allow-text-node: \"Decorator does not allow text nodes\"\n" +
  "nop.err.xlang.xpl.enum-no-factory-method: \"Enum has no factory method defined\"\n" +
  "nop.err.xlang.xpl.eval-invalid-lang: \"The lang attribute of the eval node is invalid: {lang}\"\n" +
  "nop.err.xlang.xpl.eval-not-allow-child: \"The eval tag does not allow child nodes, only text content\"\n" +
  "nop.err.xlang.xpl.for-tag-not-allow-both-items-and-begin-end: \"The for tag does not allow both items and begin/end attributes to be defined simultaneously\"\n" +
  "nop.err.xlang.xpl.identifier-must-not-be-keyword: \"Variable name cannot be an XLang keyword\"\n" +
  "nop.err.xlang.xpl.iif-node-child-count-not-two: \"The c:iif node must have exactly two child nodes\"\n" +
  "nop.err.xlang.xpl.import-from-and-class-both-null: \"Either the from or class attribute of an import tag must not be empty\"\n" +
  "nop.err.xlang.xpl.import-not-allow-both-lib-and-class-attr: \"An import tag cannot have both from and class attributes\"\n" +
  "nop.err.xlang.xpl.invalid-attr-expr: \"Invalid attribute expression: {attrName}\"\n" +
  "nop.err.xlang.xpl.invalid-lib-file-ext: \"The extension of a tag library file must be .xlib\"\n" +
  "nop.err.xlang.xpl.invalid-lib-namespace: \"Tag library filename is not a valid namespace\"\n" +
  "nop.err.xlang.xpl.invalid-lib-path: \"Invalid tag library path\"\n" +
  "nop.err.xlang.xpl.invalid-type-ref: \"Invalid type definition\"\n" +
  "nop.err.xlang.xpl.invalid-vpath-attr: \"The value [{value}] of attribute [attrName] is not a valid virtual path\"\n" +
  "nop.err.xlang.xpl.log-tag-not-allow-child: \"The log tag does not allow child nodes\"\n" +
  "nop.err.xlang.xpl.macro-tag-attr-not-static-value: \"The argument [{attrName}] of macro tag [{tagName}] must be a static value determinable at compile-time\"\n" +
  "nop.err.xlang.xpl.missing-attr: \"Missing required attribute: {attrName}\"\n" +
  "nop.err.xlang.xpl.missing-slot: \"Missing required child node: {slotName}\"\n" +
  "nop.err.xlang.xpl.multiple-slot-with-same-name: \"Multiple child nodes have the same name: {tagName}\"\n" +
  "nop.err.xlang.xpl.not-allow-both-return-and-output-node: \"Cannot both output an XNode and return an XNode simultaneously\"\n" +
  "nop.err.xlang.xpl.not-allow-output: \"The current output mode of xpl is [{outputMode}], outputting text content is not allowed\"\n" +
  "nop.err.xlang.xpl.not-allow-output-tag: \"The current xpl is in text output mode, outputting recognized XML nodes is not allowed\"\n" +
  "nop.err.xlang.xpl.not-allow-unknown-tag: \"Using undefined tags is not allowed: {tagName}\"\n" +
  "nop.err.xlang.xpl.not-custom-tag-func: \"Not a custom function tag: {tagName}\"\n" +
  "nop.err.xlang.xpl.not-xml-name: \"Not a valid XML name: {value}\"\n" +
  "nop.err.xlang.xpl.only-allow-one-decorator-child: \"Multiple decorator child nodes are not allowed\"\n" +
  "nop.err.xlang.xpl.out-tag-not-allow-child: \"The out tag does not allow child nodes\"\n" +
  "nop.err.xlang.xpl.parse-attr-int-fail: \"Failed to parse integer attribute: {attrName}={value}\"\n" +
  "nop.err.xlang.xpl.parse-attr-num-fail: \"Failed to parse numeric attribute: {attrName}={value}\"\n" +
  "nop.err.xlang.xpl.render-tag-only-in-tag-impl: \"The xpl:slot attribute can only be used inside a tag definition\"\n" +
  "nop.err.xlang.xpl.scope-args-must-be-map-expr: \"The content of xpl:scopeBinding must be a Map expression\"\n" +
  "nop.err.xlang.xpl.script-not-allow-child: \"The script tag does not allow child nodes, only text content\"\n" +
  "nop.err.xlang.xpl.tag-attr-is-mandatory: \"Attribute [{attrName}] of tag [{tagName}] cannot be empty\"\n" +
  "nop.err.xlang.xpl.tag-slot-not-renderer: \"The slot parameter [{slotName}] of tag [{tagName}] is not a renderer type\"\n" +
  "nop.err.xlang.xpl.tag-func-is-compiling: \"Tag [{tagName}] does not support nested calls at compile-time; it is currently being compiled and cannot be called\"\n" +
  "nop.err.xlang.xpl.tag-func-too-many-args: \"Tag function [{tagName}] has too many arguments, a maximum of [{maxCount}] is allowed\"\n" +
  "nop.err.xlang.xpl.tag-missing-attr: \"Missing required attribute: {attrName}\"\n" +
  "nop.err.xlang.xpl.tag-missing-attrs: \"Tag is missing required attributes\"\n" +
  "nop.err.xlang.xpl.tag-missing-slot: \"Missing required slot attribute: {slotName}\"\n" +
  "nop.err.xlang.xpl.tag-no-body: \"Tag [{tagName}] has no body parameter declared\"\n" +
  "nop.err.xlang.xpl.tag-no-implicit-attr: \"The implicit attribute [{attrName}] of tag [{tagName}] is empty, no variable with the same name is set in the context\"\n" +
  "nop.err.xlang.xpl.unknown-filter-op: \"Undefined filter operator: {op}\"\n" +
  "nop.err.xlang.xpl.unknown-lib-tag: \"Tag [{tagName}] is not defined in tag library [{libPath}]\"\n" +
  "nop.err.xlang.xpl.unknown-output-mode: \"Invalid XPL output mode: {outputMode}\"\n" +
  "nop.err.xlang.xpl.unknown-script-lang: \"Unknown script language: {lang}, currently registered script languages are: {scriptLangs}\"\n" +
  "nop.err.xlang.xpl.unknown-slot-arg: \"Slot [{slotName}] does not support variable [{argName}]\"\n" +
  "nop.err.xlang.xpl.unknown-tag-attr: \"Tag [{tagName}] does not support attribute: {attrName}, allowed attributes are {allowedNames}\"\n" +
  "nop.err.xlang.xpl.unknown-tag-name: \"Unknown tag: {tagName}\"\n" +
  "nop.err.xlang.xpl.unknown-tag-slot: \"Unknown child node: {slotName}, allowed node names are {allowedNames}\"\n" +
  "nop.err.xlsx.null-rel-part: \"No related part: type={type},relId={relId}\"\n" +
  "nop.err.xlsx.unknown-sheet-name: \"Cannot find sheet with name: {sheetName}\"\n" +
  "nop.err.xpl.invalid-xml-name: \"Outputting an invalid XML name is not allowed: {name}\"\n" +
  "nop.err.xpl.this-lib-ns-only-allowed-in-tag-impl: \"The thisLib namespace can only be used in the implementation code of a tag\"\n" +
  "nop.err.xpl.xlib.node-slot-not-support-arg: \"Slots with bodyType=node do not support arg configuration\"\n" +
  "nop.err.xpl.xlib.not-allow-named-slot-if-default-is-used: \"If a slot named 'default' is defined, no other slots can be defined\"\n" +
  "nop.err.xpl.xlib.slot-name-conflict-with-attr-name: \"Slot variable name [slotName] conflicts with tag attribute name [attrName]\"\n" +
  "nop.err.xpl.xlib.tag-no-source-defined: \"The tag library has no embedded source implementation defined, and no external [{resourceName}] implementation file is associated\"\n" +
  "nop.err.xpl.xlib.unknown-tag: \"Tag [{tagName}] is not defined in tag library [{libPath}]\"\n" +
  "nop.err.xpt.cell-expr-ds-name: \"Cell expansion expression must have a ds definition, format is ^dsName!fieldName: {expr}'\"\n" +
  "nop.err.xpt.cell-expr-result-not-one-cell: \"Expression [{expr}] returned [{size}] cells, not a single cell\"\n" +
  "nop.err.xpt.invalid-cell-range-expr: \"Invalid cell range expression\"\n" +
  "nop.err.xpt.invalid-ds-name: \"Invalid data source name\"\n" +
  "nop.err.xpt.invalid-excel-formula: \"Invalid Excel formula: {source}\"\n" +
  "nop.err.xpt.invalid-field-name: \"Invalid field name\"\n" +
  "nop.err.xpt.invalid-image-data: \"Image data is not a byte array or an IResource object\"\n" +
  "nop.err.xpt.invalid-col-parent: \"The column parent [{colParent}] of cell [{cellPos}] in sheet [{sheetName}] must be configured for column expansion\"\n" +
  "nop.err.xpt.missing-var-cell: \"Undefined cell variable 'cell'\"\n" +
  "nop.err.xpt.not-support-expr-in-formula: \"Expressions are not supported in Excel formulas: {expr}\"\n" +
  "nop.err.xpt.col-parent-contains-loop: \"The row parent [{colParent}] of cell [{cellPos}] in sheet [{sheetName}] cannot contain a circular reference, it must form a tree structure\"\n" +
  "nop.err.xpt.undefined-cell-model-prop: \"Undefined cell model property: {propName}\"\n" +
  "nop.err.xpt.undefined-image-model-prop: \"Undefined image model property: {propName}\"\n" +
  "nop.err.xpt.unknown-report-model: \"Unknown report model: {reportName}\"\n" +
  "nop.err.xpt.unsupported-render-type: \"Unsupported report output type: {renderType}\"\n" +
  "nop.err.xpt.unsupported-xpt-file-type: \"Unsupported report file extension: {fileType}, allowed file extensions are: {allowedFileTypes}\"\n" +
  "nop.err.xui.form.cell-not-prop: \"Field [{cellId}] of form [{formId}] is not a defined entity property\"\n" +
  "nop.err.xui.form.cell.unknown-depend: \"Field [{cellId}] of form [{formId}] depends on an undefined object property [{propName}]\"\n" +
  "nop.err.xui.form.unknown-prop: \"Form [{formId}] references an undefined object property [{propName}]\"\n" +
  "nop.err.xui.grid.col-not-prop: \"Column [{colId}] of grid [{gridId}] is not a defined entity property\"\n" +
  "nop.err.xui.grid.col-unknown-depend: \"Field [{colId}] of grid [{gridId}] depends on an undefined object property [{propName}]\"\n" +
  "nop.err.xui.invalid-relation: \"The ext:relation setting for property [{propName}] is incorrect\"\n" +
  "nop.err.xui.ref-view-must-has-page-or-grid-or-form-attr: \"View configuration must specify one of page, form, or grid attributes\"\n" +
  "nop.err.xui.ref-view-not-exists: \"View configuration does not exist: {viewPath}\"\n" +
  "nop.err.xui.ref-view-page-grid-form-only-allow-one-non-empty: \"Only one of the page, form, or grid attributes in the view configuration can be non-empty; multiple cannot be set\"\n" +
  "nop.err.xui.unknown-form: \"Undefined form: {formId}\"\n" +
  "nop.err.xui.unknown-json-component-prop: \"No corresponding json component property found: {propName}\"\n" +
  "nop.xui.unknown-grid: \"Undefined grid: {gridId}\"\n" +
  "nop.xui.unknown-page: \"Undefined page: {pageId}\""

///|
///文本常量 i18n_text_100
let i18n_text_100 : String = "nop.err.ai.agent.invalid-arg: 'invalid argument: {msg}'\n" +
  "nop.err.ai.coder.headers-and-data-not-match: 'Headers and data column count mismatch:\n" +
  "  headers={headers}, data={data}'\n" +
  "nop.err.ai.coder.method-signature-not-found: 'Method signature not found: {signature}'\n" +
  "nop.err.ai.coder.unbalanced-braces: Unbalanced braces in method body\n" +
  "nop.err.ai.coder.unknown-sql-type: 'Unknown SQL type: {sqlType}'\n" +
  "nop.err.ai.coder.unsupported-conversion: Unsupported conversion:{from}->{to}\n" +
  "nop.err.ai.core.invalid-argument: 'Invalid argument: {detail}'\n" +
  "nop.err.ai.core.invalid-state: 'Invalid state: {detail}'\n" +
  "nop.err.ai.embedding.account-chain-exhausted: LLM {llmName} backup account chain exhausted\n" +
  "  for embedding call\n" +
  "nop.err.ai.embedding.empty-response: Embedding response from LLM {llmName} contains\n" +
  "  no data entries\n" +
  "nop.err.ai.embedding.no-embed-url: LLM {llmName} has no embedUrl configured for embedding\n" +
  "  calls\n" +
  "nop.err.ai.embedding.no-provider: No embedding provider specified and no default configured\n" +
  "  via nop.ai.embedding.default-llm\n" +
  "nop.err.ai.embedding.unsupported-api-style: Embedding client supports apiStyle=openai\n" +
  "  only, LLM {llmName} has apiStyle={apiStyle}\n" +
  "nop.err.ai.file-content.no-path: The file object has no path attribute specified\n" +
  "nop.err.ai.invalid-expr-var-name: 'Invalid variable name in prompt expression: {varName}'\n" +
  "nop.err.ai.mandatory-input-is-empty: Input parameter {inputName} must not be empty\n" +
  "nop.err.ai.mandatory-output-is-empty: Output parameter {outputName} must not be empty\n" +
  "nop.err.ai.model-class.saturated: 'No candidate is currently available for model class:\n" +
  "  {modelClass}'\n" +
  "nop.err.ai.no-var-in-scope: No corresponding variable {varName} exists in the context\n" +
  "nop.err.ai.pricing-invalid-slot: 'Invalid pricing slot: {detail}'\n" +
  "nop.err.ai.pricing-slot-overlap: 'Pricing slots overlap: {detail}'\n" +
  "nop.err.ai.prompt-empty-expr: The prompt expression is empty\n" +
  "nop.err.ai.prompt-expr-prefix-unknown: 'Unknown prompt expression prefix: {prefix}'\n" +
  "nop.err.ai.prompt-template-null: prompt template is null\n" +
  "nop.err.ai.prompt-unclosed-expr: The brackets of the prompt expression are not properly\n" +
  "  matched\n" +
  "nop.err.ai.prompt-unsupported-parse-from-response: 'unsupported parseFromResponse:\n" +
  "  {parseModel}'\n" +
  "nop.err.ai.prompt-var-not-defined: The prompt uses undefined variable {varName}\n" +
  "nop.err.ai.rag.empty-document: Document {docId} is empty or blank\n" +
  "nop.err.ai.rag.empty-query: Query text must not be blank\n" +
  "nop.err.ai.rag.query-vector-required: Vector search requires query.vector (text->embedding\n" +
  "  conversion belongs to the RAG pipeline)\n" +
  "nop.err.ai.rag.synthesize-failed: 'LLM provider returned an error response for RAG\n" +
  "  synthesize: {detail}'\n" +
  "nop.err.ai.service.http-error: LLM {llmName} call failed, HTTP status={httpStatus}\n" +
  "nop.err.ai.service.invalid-response: The response returned by the LLM is invalid\n" +
  "nop.err.ai.service.no-base-url: LLM {llmName} has no baseUrl configured\n" +
  "nop.err.ai.service.no-default-llms: No LLM is specified for the call and no default\n" +
  "  LLM is configured via nop.ai.service.default-llm\n" +
  "nop.err.ai.service.option-not-set: Option {optionName} is not set for LLM {llmName}\n" +
  "nop.err.ai.service.rate-limited: LLM {llmName} call rate-limited (local quota exhausted)\n" +
  "nop.err.ai.service.result-is-empty: The result returned by the LLM is empty\n" +
  "nop.err.ai.service.result-no-expected-part: 'The result returned by the LLM does not\n" +
  "  match the expected pattern, missing content: {expected}'\n" +
  "nop.err.ai.session-id-empty: sessionId must not be null or empty (path-traversal guard)\n" +
  "nop.err.ai.session-id-invalid: 'sessionId contains invalid characters; only [A-Za-z0-9_-]\n" +
  "  are allowed (path-traversal guard): sessionId={sessionId}'\n" +
  "nop.err.ai.stream.accumulation-exceeded: 'LLM stream accumulation exceeded the configured\n" +
  "  limit: {detail}'\n" +
  "nop.err.ai.stream.buffer-overflow: 'LLM {llmName} stream buffer overflow: downstream\n" +
  "  subscriber stalled, stream terminated fail-loud (no silent drop)'\n" +
  "nop.err.ai.stream.idle-timeout: LLM {llmName} stream inactive for {timeout} ms (no\n" +
  "  chunk within the inactivity budget)\n" +
  "nop.err.ai.stream.termination-signal-missing: LLM {llmName} stream closed without\n" +
  "  a termination signal (finishReason/DONE missing); truncated content is not delivered\n" +
  "  as success, accumulatedChars={detail}\n" +
  "nop.err.ai.stream.total-timeout: LLM {llmName} stream did not finish within the total\n" +
  "  deadline (timeout={timeout} ms)\n" +
  "nop.err.ai.tools.invalid-max-results: maxResults must be positive\n" +
  "nop.err.ai.tools.invalid-project-name: projectName must be valid file directory name:{value}\n" +
  "nop.err.ai.tools.invalid-stage: 'Invalid ThoughtStage: {value}'\n" +
  "nop.err.ai.tools.invalid-thought: 'Invalid thought request: {value}'\n" +
  "nop.err.ai.tools.invalid-thought-number: Thought number must be positive\n" +
  "nop.err.ai.tools.invalid-total-thoughts: Total thoughts must be positive\n" +
  "nop.err.ai.tools.session-file-path-invalid: 'filePath must be located inside the thought-storage\n" +
  "  directory (path-traversal guard): filePath={filePath}'\n" +
  "nop.err.ai.tools.thought-empty: Thought cannot be empty\n" +
  "nop.err.ai.tools.total-thoughts-less-than-number: Total thoughts must be >= thought\n" +
  "  number\n" +
  "nop.err.ai.vector-length-mismatch: Length of vector a  must be equal to the length\n" +
  "  of vector b\n" +
  "nop.err.antlr.common.parse-fail: 解析失败\n" +
  "nop.err.antlr.lexer-parse-fail: 词法解析失败：{source}\n" +
  "nop.err.antlr.not-end-properly: 语句没有正常结束\n" +
  "nop.err.antlr.string-literal-not-end: 字符串解析失败，没有找到结束符：{source}\n" +
  "nop.err.antlr4.grammar.duplicate-prop-label: 属性名不唯一，不同的部分必须指定不同的altLabel\n" +
  "nop.err.antlr4.grammar.invalid-ast-assign-option: astAssign的格式必须为[属性名]或者[属性名]:[属性值]形式,astAssign={astAssign}\n" +
  "nop.err.antlr4.grammar.invalid-ast-node-name: '未知的AST语法树节点: {astNodeName}'\n" +
  "nop.err.antlr4.grammar.invalid-ast-prop: AST语法树节点[{astNodeName}]的属性[{propName}]未定义\n" +
  "nop.err.antlr4.grammar.invalid-list-element: 列表元素只能是简单的RuleRef定义\n" +
  "nop.err.antlr4.grammar.invalid-list-rule-name: 列表规则[{ruleName}]的规则名应该以_为后缀，所有不以_为后缀的规则都需要返回AST节点\n" +
  "nop.err.antlr4.grammar.list-element-not-ast-node: 列表规则[{ruleName}]只支持解析得到AST节点列表，规则名[{elementRule}]不能以_结尾\n" +
  "nop.err.antlr4.grammar.list-rule-not-allow-prop: 规则[{ruleName}]不支持解析属性[{propName}]，作为列表规则，它只支持通过属性e来标记列表元素\n" +
  "nop.err.antlr4.grammar.not-allow-multiple-alt: 规则内部不允许多个语法分支\n" +
  "nop.err.antlr4.grammar.resource-path-not-file: 资源路径[{path}]必须对应于本地文件路径\n" +
  "nop.err.antlr4.grammar.rule-alternative-is-not-ast-node: '[{ruleName}]的所有子规则都必须解析得到AST节点'\n" +
  "nop.err.antlr4.grammar.rule-with-ast-prop-must-be-ast-node: 指定了astProp属性的解析规则[{ruleName}]必须对应于抽象语法树节点，ruleName不能以_为后缀\n" +
  "nop.err.antlr4.grammar.rule-with-ast-prop-must-be-single-terminal: 指定了astProp属性的解析规则[{ruleName}]必须对应于单一终结符号\n" +
  "nop.err.antlr4.grammar.unknown-rule-ref: 未知的规则名:{ruleName}\n" +
  "nop.err.antlr4.grammar.unsupported-rule: '[{ruleName}]对应于不支持的规则类型'\n" +
  "nop.err.antlr4.invalid-grammar: '[{path}]语法定义文件中存在语法错误'\n" +
  "nop.err.api.annotation-prop-not-allow-empty: 注解[{className}]的属性[{propName}]不允许为空\n" +
  "nop.err.api.beans.invalid-offset-limit-string: offset,limit区间字符串格式不正确:{value}\n" +
  "nop.err.api.beans.source-location-string: SourceLocation字符串格式格式不正确:{value}\n" +
  "nop.err.api.check.invalid-argument: 非法参数\n" +
  "nop.err.api.check.invalid-position-index: 下标[{index}]超出范围，size为{size}\n" +
  "nop.err.api.check.obj-is-frozen: 对象已经被冻结，不允许被修改\n" +
  "nop.err.api.check.value-not-equals: 实际值[{actual}]不等于期待值[{expected}]\n" +
  "nop.err.api.config.value-type-not-allow-change: 获取配置项时指定的数据类型必须与定义时一致，不能发生改变\n" +
  "nop.err.api.config.var-convert-to-type-fail: 配置项({var})类型转换失败：值={value},目标类型={targetType}\n" +
  "nop.err.api.context-already-closed: 上下文对象已经被关闭，不允许再更新：seq={seq}\n" +
  "nop.err.api.context-timeout: 上下文执行时间已超时\n" +
  "nop.err.api.context.provider-already-initialized: ContextProvider已经初始化，不允许再次初始化\n" +
  "nop.err.api.context.provider-not-initialized: ContextProvider尚未初始化或者已经被销毁\n" +
  "nop.err.api.convert-to-type-fail: 数据类型转换错误，无法将值[{value}]转化到类型[{targetType}]\n" +
  "nop.err.api.convert.converter-already-registered: 目标类型[{targetType}]的类型转换器已经存在\n" +
  "nop.err.api.convert.invalid-geo-point-string: 数据点格式不正确:{value}\n" +
  "nop.err.api.convert.invalid-geo-point-wkt-string: 数据点格式不正确:{value},要求格式为POINT(x y)\n" +
  "nop.err.api.errorstats.registry-already-initialized: ErrorStatsRegistryProvider已经初始化，不允许再次初始化\n" +
  "nop.err.api.exceptions.break: 跳出当前函数\n" +
  "nop.err.api.exceptions.duplicate-singleton-exception-code: 异常码[{errorCode}]已定义\n" +
  "nop.err.api.exceptions.timeout: 超时\n" +
  "nop.err.api.filter-bean-no-op: 判断条件没有设置操作符\n" +
  "nop.err.api.invalid-locale-header: Locale的格式不正确\n" +
  "nop.err.api.ioc.bean-container-not-initialized: Ioc容器尚未初始化\n" +
  "nop.err.api.json.provider-not-initialized: 尚未注册JSON解析器\n" +
  "nop.err.api.json.tree-bean-invalid-attr-name: TreeBean对应的属性名[{attrName}]不是合法的XML名称\n" +
  "nop.err.api.json.tree-bean-invalid-tag-name: TreeBean对应的tag属性[{tagName}]不是合法的XML名称\n" +
  "nop.err.api.message.invalid-integer: 消息头中的的[{header}]字段不是整数类型\n" +
  "nop.err.api.message.invalid-timeout-out-header: 消息头中的的timeout字段格式不合法\n" +
  "nop.err.api.no-service-name-header: 请求头中没有包含nop-svc-name设置\n" +
  "nop.err.api.selection-duplicate-field: 字段选择中字段名重复:{propName}\n" +
  "nop.err.api.template-var-not-allow-null: 模板字符串[{message}]中的变量[{varName}]的值不允许为空\n" +
  "nop.err.api.timeout-expired: 服务调用已超时\n" +
  "nop.err.api.trace-index.already-initialized: TraceIdIndexProvider已经初始化，不允许再次初始化\n" +
  "nop.err.api.trace.facade-already-initialized: TraceFacadeProvider已经初始化，不允许再次初始化\n" +
  "nop.err.api.unknown-bean-for-name: 没有名称为[{beanName}]的bean\n" +
  "nop.err.api.unknown-bean-for-type: 没有类型为[{beanType}]的bean\n" +
  "nop.err.api.validate.check-fail: |-\n" +
  "  验证失败:\n" +
  "  {errors}\n" +
  "nop.err.api.wrap: 包装异常\n" +
  "nop.err.auth.no-data-auth: 没有访问类型为[{bizObjName}]的指定实体的权限\n" +
  "nop.err.auth.no-data-auth-after-update: 修改操作不能改变对象的数据权限，导致当前用户无法访问该对象\n" +
  "nop.err.auth.no-permission: 没有访问权限\n" +
  "nop.err.auth.no-permission-for-field: 没有对字段[{fieldName}]的访问权限\n" +
  "nop.err.auth.no-role: 没有访问权限\n" +
  "nop.err.auth.no-user-context: 没有登录用户信息，不允许访问\n" +
  "nop.err.autotest.check-deleted-row-fail: 数据校验失败：数据表[{tableName}]的id为[{id}]的记录没有被删除\n" +
  "nop.err.autotest.check-match-fail: 执行结果不符合预期\n" +
  "nop.err.autotest.check-output-fail: 输出结果[{fileName}]与录制的文件不匹配\n" +
  "nop.err.autotest.check-sql-result-fail: 执行SQL验证失败：{sql}\n" +
  "nop.err.autotest.executor-destroyed: 'MockScheduledExecutor is destroyed: task submission\n" +
  "  is rejected and pending tasks are drained'\n" +
  "nop.err.autotest.expect-error: 代码应该抛出异常，不应该执行到这里\n" +
  "nop.err.autotest.no-dao-for-table: 没有找到数据库表[{tableName}]所对应的DAO对象\n" +
  "nop.err.autotest.not-expect-data: 输出[{fileName}]不是期望的结果:expected={expected},output={output}\n" +
  "nop.err.autotest.output-row-not-exists: 数据校验失败：数据表[{tableName}]的id为[{id}]的记录不存在\n" +
  "nop.err.autotest.row-no-id: 文件[{file}]中的数据行[{rowNumber}]没有id\n" +
  "nop.err.autotest.snapshot-finished: 录制快照过程正常结束. 现在可以通过@NopTestConfig的snapshotTest属性来控制录制/校验快照数据\n" +
  "nop.err.autotest.test-class-no-local-db-annotation: 测试方法[{testMethod}]要求使用localDb模式，因此在测试类[{testClass}]上必须增加@NopTestConfig(localDb=true)配置\n" +
  "nop.err.autotest.unknown-file: 文件[{filePath}]不存在\n" +
  "nop.err.batch.batch-size-invalid: 批处理loader收到的batchSize={batchSize}非法：必须大于0\n" +
  "nop.err.batch.cancel-load: 批处理读取被取消\n" +
  "nop.err.batch.cancel-process: 批处理执行被取消\n" +
  "nop.err.batch.concurrency-exceeds-cap: 并发参数[{paramName}]的值[{paramValue}]超过装配期上界[{maxConcurrencyCap}]，任务不允许装配。如确需更高并发，请调大配置项nop.batch.max-concurrency-cap（同时需要评估平台共享cached池上界nop.commons.concurrent.cached-pool.maxPoolSize）\n" +
  "nop.err.batch.dispatch-factor-invalid: 批处理dispatch流控参数[{paramName}]的值[{paramValue}]非法：必须>=1。loadBatchMultiplyFactor<=0会使队列容量退化为0导致挂死\n" +
  "nop.err.batch.dispatch-load-batch-size-invalid: 批处理dispatch读取批大小[{loadBatchSize}]非法：loadBatchSize必须大于0，任务不允许装配。loadBatchSize<=0会使dispatch队列容量（capacity\n" +
  "  = loadBatchSize × loadBatchMultiplyFactor，AsyncFetch缺省×30）退化为0，orm-reader全表单页加载将对Semaphore(0)永久阻塞，其他reader会静默产出空任务导致数据丢失\n" +
  "nop.err.batch.input-mandatory-not-provided: 批处理任务的input参数{inputName}是必需的，但未提供\n" +
  "nop.err.batch.invalid-history-store-bean: 批处理任务定义的historyStore的bean配置无效\n" +
  "nop.err.batch.ledger-config-invalid: '批处理账本保留策略配置非法: {configKey}={configValue}'\n" +
  "nop.err.batch.output-file-exists-on-recovery: 断点续传时输出文件已存在且非空，继续执行会截断丢失已完成记录的产出。请先转移或删除输出文件，或者更换输出路径\n" +
  "nop.err.batch.persist-var-convert-type-fail: 状态变量[{varName}]的类型转换失败\n" +
  "nop.err.batch.processing-items-not-empty: 任务完成时仍存在未处理完毕的记录，记录状态与实际处理进度不一致\n" +
  "nop.err.batch.processor-is-null: 批处理任务的处理器配置不允许为null\n" +
  "nop.err.batch.rate-limit-acquire-timeout: 在限流超时时间内未能获取到足够的许可，限流配置可能过低\n" +
  "nop.err.batch.retry-max-count-negative: 批处理重试策略的maxRetryCount={value}非法：负值在底层RetryPolicy中语义为无限重试（与-1=禁用的惯例相反），装配期拒绝。如需禁止重试请不配置retryPolicy\n" +
  "nop.err.batch.save-state-with-dispatcher-unsupported: 批处理任务同时配置saveState（断点续传）与dispatcher.fetchThreadCount>0是不支持的组合：fetchThreadCount={fetchThreadCount}。分区派发下load与consume在时间与线程上解耦，reader的chunk级压实回调（标记processingItems完成并推进completedIndex）无法附着到实际消费该批数据的chunk上下文，会导致completedIndex永不推进、任务必然以nop.err.batch.processing-items-not-empty失败。请改用concurrency（不配置dispatcher）或关闭saveState。\n" +
  "nop.err.batch.skip-count-invalid: 批处理跳过策略的maxSkipCount={skipCount}非法：负值语义为不设上限（与-1=禁用的惯例相反）。如需不设上限请显式配置0\n" +
  "nop.err.batch.task-consumer-for-tag-no-tagger: 批处理任务的consumer配置了forTag={consumerName}，但没有配置tagger，forTag无法生效\n" +
  "nop.err.batch.task-exceed-start-limit: 批处理任务[{taskName}-{taskKey}]启动次数超过限制，不允许再次启动\n" +
  "nop.err.batch.task-invalid-consumer: 批处理的consumer类型不合法\n" +
  "nop.err.batch.task-invalid-loader: 批处理的loader类型不合法\n" +
  "nop.err.batch.task-invalid-processor: 批处理的processor类型不合法\n" +
  "nop.err.batch.task-name-empty: 批处理任务名称为空\n" +
  "nop.err.batch.task-no-loader: 批处理任务没有定义loader\n" +
  "nop.err.batch.task-not-allow-start-when-completed: 批处理任务[{taskName}-{taskKey}]的状态为[{taskStatus}],\n" +
  "  已经完成，不允许再次启动\n" +
  "nop.err.batch.task-not-allow-start-when-exist-running-instance: 批处理任务[{taskName}-{taskKey}]的状态为[{taskStatus}],\n" +
  "  尚未结束，不允许再次启动\n" +
  "nop.err.batch.task-not-allow-start-when-killed: 批处理任务[{taskName}-{taskKey}]的状态为[{taskStatus}],\n" +
  "  已经被终止，不允许再次启动\n" +
  "nop.err.batch.task-null-writer: 批处理任务没有定义有效的writer\n" +
  "nop.err.batch.too-many-processing-items: 正在处理的记录过多，程序可能存在内存泄露\n" +
  "nop.err.batch.write-file-fail: 输出到文件失败\n" +
  "nop.err.biz.obj-pk-not-simple: 对象[{objName}]的主键不是简单类型\n" +
  "nop.err.biz.prop-no-biz-obj-name-attr: 对象[{bizObjName}]的属性[{propName}]没有配置bizObjName参数，无法定位它关联的业务对象\n" +
  "nop.err.cli.dir-not-contains-task-file: 目录下不存在后缀名为xrun的任务文件\n" +
  "nop.err.cli.file-not-exists: 文件不存在:{path}\n" +
  "nop.err.cli.file-not-task-file: 任务文件的后缀名必须是xrun\n" +
  "nop.err.cli.model-object-no-xdsl-schema: 模型对象没有设置x:schema属性，不支持转换为XML格式\n" +
  "nop.err.cli.unknown-script: 未找到脚本文件:{path}\n" +
  "nop.err.cli.unregistered-component-model: 模型文件的格式没有在组件管理器中注册，无法解析:{path}\n" +
  "nop.err.codegen.gen-aop-proxy-fail: 生成AOP代理类时失败\n" +
  "nop.err.codegen.import-class-conflicted: 导入的类名[{className1}]和[className2]冲突\n" +
  "nop.err.codegen.invalid-code-visibility: 代码可见性枚举值不正确:{text}\n" +
  "nop.err.codegen.invalid-json-type: j:type属性值应该是list:[{text}]\n" +
  "nop.err.codegen.method-decl-conflicted: 方法定义[{methodName1}]和[methodName2]冲突\n" +
  "nop.err.codegen.path-not-allow-starts-with-or-ends-with-blank: 路径不允许以空白为起始或结尾\n" +
  "nop.err.codegen.static-import-conflicted: 静态导入域[{staticImport1}]和[staticImport2]冲突\n" +
  "nop.err.codegen.unknown-model-type: 模型文件[{fileName}]的类型未注册，可能是没有引入相应的依赖包。比如解析orm.xlsx模型文件需要引入nop-ooxml-xlsx和nop-orm包，而解析api.xlsx需要引入nop-graphql-core包\n" +
  "nop.err.commons.bytes.convert-to-byte-string-fail: 将类型[{srcType}]的值转换到ByteString类型失败\n" +
  "nop.err.commons.cache.duplicate-registration: 注册cache失败，同名的cache已存在:{cacheName}\n" +
  "nop.err.commons.collections.can-not-transform-to-iterator: 不支持转化为Iterator接口\n" +
  "nop.err.commons.collections.iterator-eof: 迭代器已经到达尾部，不能继续移动\n" +
  "nop.err.commons.collections.not-list: 类型为[{class}]的对象不能被转换为集合类型\n" +
  "nop.err.commons.collections.not-support-stream: 不支持转化为Stream接口\n" +
  "nop.err.commons.concurrent.cached-pool-saturated: cached线程池[{name}]的并发线程数已达上界[{maxPoolSize}]，任务提交被拒绝\n" +
  "nop.err.commons.concurrent.invalid-thread-pool-param: 线程池[{name}]的参数[{paramName}]取值非法:{value}\n" +
  "nop.err.commons.concurrent.queue-full: 队列已满\n" +
  "nop.err.commons.concurrent.rate-limit-acquire-timeout: 限流许可等待超时（permits=[{permits}]，上界[{timeout}]毫秒）\n" +
  "nop.err.commons.concurrent.rate-limiter-acquire-count-must-be-less-than-high-watermark: 尝试获取的资源数[{count}]必须比高水位值[{highWatermark}]小\n" +
  "nop.err.commons.concurrent.stop-pooled-thread: 停止线程池中的线程\n" +
  "nop.err.commons.concurrent.thread-pool-not-initialized: 线程池[{name}]尚未初始化，不能执行destroy\n" +
  "nop.err.commons.concurrent.throttle-acquire-timeout: 节流许可等待超时（上界[{timeout}]毫秒）\n" +
  "nop.err.commons.concurrent.unknown-thread-pool: 未知的线程池[{name}]\n" +
  "nop.err.commons.file.acquire-lock-fail: 获取文件锁失败:{path}\n" +
  "nop.err.commons.file.acquire-lock-timeout: 获取文件锁超时:{path}\n" +
  "nop.err.commons.functional.partition-function-is-not-defined-at: 没有找到针对当前参数[{class}]的函数定义\n" +
  "nop.err.commons.functional.undefined-handler-for-request-action: 没有找到针对请求[{action}]的函数定义\n" +
  "nop.err.commons.functional.undefined-handler-for-request-type: 没有找到针对请求类型[{class}]的函数定义\n" +
  "nop.err.commons.io.copy-dest-not-directory: 目录拷贝的目的地已经存在，且不是目录\n" +
  "nop.err.commons.io.copy-dest-not-file: 文件拷贝目标已经存在，且不是文件，无法覆盖\n" +
  "nop.err.commons.io.create-file-fail: 创建文件失败:{path}\n" +
  "nop.err.commons.io.input-size-exceed-limit: 数据流长度超过限制[{limit}]\n" +
  "nop.err.commons.io.not-find-expected-byte: 数据流已结束，没有读取到期待的字节[{expected}]\n" +
  "nop.err.commons.io.peek-count-exceed-limit: 内部缓冲区不支持向前查看[{peekCount}]个字符\n" +
  "nop.err.commons.io.size-exceed-limit: 数据流长度超过最大限制:{maxSize}\n" +
  "nop.err.commons.io.unexpected-eof: 数据流已关闭，无法读取到更多数据\n" +
  "nop.err.commons.io.url-not-resolve-to-file: URL无法被转换为文件对象:{url}\n" +
  "nop.err.commons.lang.null-attribute-value: 属性[{attrName}]的值为空\n" +
  "nop.err.commons.list-not-allow-duplicate-key: 列表元素的唯一键不允许重复\n" +
  "nop.err.commons.list-not-allow-null-element: 列表元素不允许为null\n" +
  "nop.err.commons.load-class-not-expected-type: 加载的类[{className}]不是期望的类型:{expectedType}\n" +
  "nop.err.commons.lock.acquire-fail: 获取锁[{resourceId}]失败\n" +
  "nop.err.commons.lock.invalid-expire-time: 超时时间必须为正数\n" +
  "nop.err.commons.lock.invalid-lease-time: 租期必须为正数\n" +
  "nop.err.commons.lock.invalid-wait-time: 超时时间必须为正数\n" +
  "nop.err.commons.lock.not-allow-reentrant: 锁不允许重入\n" +
  "nop.err.commons.math.not-comparable: v1[{v1}]或者v2[{v2}]非数字类型，它们之间无法比较\n" +
  "nop.err.commons.net.invalid-ip-string: 非法的ip地址:{ip}\n" +
  "nop.err.commons.net.unknown-host: 解析域名[{host}]失败\n" +
  "nop.err.commons.reflect.new-instance-fail: 创建对象实例失败：class={class}\n" +
  "nop.err.commons.service.not-active: 服务[{service}]现在不处于active状态，无法对外提供服务\n" +
  "nop.err.commons.service.not-allow-start-after-stopped: 服务[{service}]停止后不允许再次启动\n" +
  "nop.err.commons.text.buf-limit-exceed-length: 参数limit[{limit}]的值不能超过字符串数组的长度[{length}]\n" +
  "nop.err.commons.text.buf-start-exceed-limit: 参数start的值不能超过limit[{limit}]\n" +
  "nop.err.commons.text.illegal-hex-string: 不是合法的十六进制字符串\n" +
  "nop.err.commons.text.invalid-marker-range: 标记对象的位置超出了文本范围\n" +
  "nop.err.commons.text.invalid-unicode: 非法的unicode字符编码\n" +
  "nop.err.commons.text.invalid-uuid-range: uuid的长度必须是1到64字节之间\n" +
  "nop.err.commons.text.marker-count-mismatch: 标记对象的个数不符合预期\n" +
  "nop.err.commons.text.marker-pos-conflict: 标记对象的位置不能重叠\n" +
  "nop.err.commons.text.number-starts-with-zero: 第一个字符为0的数字表示，例如03\n" +
  "nop.err.commons.text.scan-blank-expected: 当前字符不是空白分隔符\n" +
  "nop.err.commons.text.scan-comment-not-end: 没有找到注释的结束标记[{expected}]\n" +
  "nop.err.commons.text.scan-illegal-escape-char: 非法的转义字符[{cur}], 当前位置:{readerState}\n" +
  "nop.err.commons.text.scan-invalid-char: 非法的字符[{cur}]\n" +
  "nop.err.commons.text.scan-invalid-double-string: 非法的双精度浮点数[{value}]\n" +
  "nop.err.commons.text.scan-invalid-escape-unicode: 非法的Unicode转义字符[{cur}], 当前位置:{readerState}\n" +
  "nop.err.commons.text.scan-invalid-float-string: 非法的单精度浮点数[{value}]\n" +
  "nop.err.commons.text.scan-invalid-hex-int-string: 非法的16进制整数字符串[{value}]\n" +
  "nop.err.commons.text.scan-invalid-long-string: 非法的整数字符串[{value}]\n" +
  "nop.err.commons.text.scan-invalid-number-string: 非法的数字字符串[{value}]\n" +
  "nop.err.commons.text.scan-invalid-prop-path: 非法的属性名称[{value}], 当前位置:{readerState}\n" +
  "nop.err.commons.text.scan-invalid-var: 非法的变量名称[{value}], 当前位置:{readerState}\n" +
  "nop.err.commons.text.scan-invalid-xml-name: 非法的XML名称[{value}]\n" +
  "nop.err.commons.text.scan-next-until-unexpected-eof: 没有找到匹配的字符[{expected}]\n" +
  "nop.err.commons.text.scan-not-allow-two-separator-in-xml-name: Nop的XML名称中不允许连续的.:-分隔符[{value}]\n" +
  "nop.err.commons.text.scan-not-digit: 不是合法的数字字符[{cur}]\n" +
  "nop.err.commons.text.scan-not-end-properly: 遇到非法字符，解析失败\n" +
  "nop.err.commons.text.scan-not-hex-char: 不是合法的十六进制数字字符[{cur}]\n" +
  "nop.err.commons.text.scan-number-not-init: 解析到的数字[{value}]不是整数类型\n" +
  "nop.err.commons.text.scan-read-fail: 读取数据失败\n" +
  "nop.err.commons.text.scan-string-not-end: 字符串没有正常结束\n" +
  "nop.err.commons.text.scan-token-end-expected: 符号之间缺少分隔符。当前位置:{readerState}\n" +
  "nop.err.commons.text.scan-token-incomplete: 符号未正常结束\n" +
  "nop.err.commons.text.scan-unexpected-char: 读取到的下一个字符不是期待的字符[{expected}], 当前位置:{readerState}\n" +
  "nop.err.commons.text.scan-unexpected-str: 读取到的后续字符串不是期待的字符串[{expected}], 当前位置:{readerState}\n" +
  "nop.err.commons.text.scan-unexpected-token: 读取到的后续字符串不是期待的标识符[{expected}], 当前位置:{readerState}\n" +
  "nop.err.commons.text.trie-key-already-exists: Trie树的key不能重复\n" +
  "nop.err.commons.type.invalid-type-index: 非法的类型索引[{index}]\n" +
  "nop.err.commons.type.unknown-type-name: 未知的数据类型:{name}\n" +
  "nop.err.commons.unknown-binary-scalar-type: 未知的二进制标量类型:{typeName}, 允许的类型为:{allowedNames}\n" +
  "nop.err.commons.utils.duplicate-param-name-is-not-allowed-in-simple-query: 简单Query编码不允许重复的参数名:[{paramName}]\n" +
  "nop.err.commons.utils.file-write-conflict: 文件并发写入冲突:{path}\n" +
  "nop.err.commons.utils.invalid-quoted-string: 转义字符串格式不合法:{str}。字符串的起始和结尾字符应该是引用字符\n" +
  "nop.err.commons.utils.invalid-url: URL格式不合法:{url}\n" +
  "nop.err.commons.utils.url-open-stream-fail: URL打开流失败:{url}\n" +
  "nop.err.concurrent.cycle-already-begin: 正在处理过程中，不能再次启动一个处理过程\n" +
  "nop.err.config.expr-circular-reference: '配置表达式存在循环引用: 属性 \u{24}{property}, 解析链: \u{24}{resolutionChain}'\n" +
  "nop.err.config.expr-unresolved: '配置表达式解析失败: 属性 \u{24}{property} 在配置值 \"\u{24}{value}\" 中未找到定义,\n" +
  "  原因: \u{24}{reason}'\n" +
  "nop.err.config.invalid-config-bean-name: 不合法的配置对象名:{configName}\n" +
  "nop.err.config.missing-application-name: 缺少nop.application.name配置项\n" +
  "nop.err.config.missing-bootstrap-file: 缺少配置文件:{resourcePath}\n" +
  "nop.err.config.source-closed: 'Config source is closed: refresh connection rebuild\n" +
  "  is not allowed after close()'\n" +
  "nop.err.config.value-not-allow-list: 配置项[{configName}]的值不能是集合类型，只能是普通数据类型或者Map类型\n" +
  "nop.err.config.value-type-not-same-as-defined: 配置值[{configName}]的类型[{valueType}]与定义类型[{defineType}]不一致\n" +
  "nop.err.convert.no-converter-from-type-to-type: 没有从类型 {fromFileType} 转换到类型 {toFileType}\n" +
  "  的转换器\n" +
  "nop.err.convert.no-document-object-builder-for-file-type: 没有为文件类型定义文档对象构建器：{fileType}\n" +
  "nop.err.core.ast-is-read-only: 语法树已经标记为只读，不允许修改\n" +
  "nop.err.core.ast-parent-already-bound: 语法树节点已经绑定到其他父节点。一个节点步允许拥有多个父节点\n" +
  "nop.err.core.bean.set-by-index-not-in-range: setByIndex的参数[{index}]不在有效范围内\n" +
  "nop.err.core.bean.unknown-prop: 类[{className}]上不存在属性[{propName}]\n" +
  "nop.err.core.class-no-default-constructor: 类[className]没有缺省构造函数\n" +
  "nop.err.core.component.cache.duplicate-registration: 注册cache失败，同名的cache已存在:{cacheName}\n" +
  "nop.err.core.component.dep-stack-contains-loop: 组件之间不允许存在循环依赖\n" +
  "nop.err.core.component.invalid-file-type: 模型[{modelType}]的文件类型[{fileType}]格式不合法，只允许fileExt或者xxx.fileExt这两种形式\n" +
  "nop.err.core.component.invalid-model-path: 模型路径格式不合法:{resourcePath}\n" +
  "nop.err.core.component.load-model-not-exist: 模型文件不存在:{resourcePath}\n" +
  "nop.err.core.component.manager-not-resource-manager: 模型触达监听器要求全局实例为 ResourceComponentManager\n" +
  "nop.err.core.component.model-file-type-conflict: 类型为[{modelType}]和[{modelType2}]的模型具有同样的文件类型[{fileType}]\n" +
  "nop.err.core.component.model-transformer-already-exists: 从类型[fromModelType]到类型[toModelType]的转换器已经存在\n" +
  "nop.err.core.component.no-component-generator: 类型为[{modelType}]的模型没有指定组件生成器\n" +
  "nop.err.core.component.no-exp-path-strategy: 类型为[{modelType}]的模型没有指定组件路径生成策略\n" +
  "nop.err.core.component.no-loader-for-path: 路径[{resourcePath}]上没有注册可用的模型加载器\n" +
  "nop.err.core.component.not-allow-change: 模型对象已经被冻结，不允许被修改:{resourcePath}\n" +
  "nop.err.core.component.not-composite-component: 对象不是复合组件类型，不支持通过sub参数来获取子组件\n" +
  "nop.err.core.component.parse-missing-resource: 待解析的资源文件不存在:{resourcePath}\n" +
  "nop.err.core.component.resource-cache-return-null: 装载资源文件返回结果为空:{resourcePath}\n" +
  "nop.err.core.component.resource-cache.load-circular-wait: 跨线程装载/编译等待形成循环依赖:{resourcePath},waitChain={depStack}\n" +
  "nop.err.core.component.resource-cache.load-mtime-changed: 资源文件在装载期间修改时间持续变化，保守重载重试超限:{resourcePath}\n" +
  "nop.err.core.component.resource-cache.load-reentrant-loop: 同一线程重入装载形成循环依赖:{resourcePath}\n" +
  "nop.err.core.component.resource-cache.load-wait-timeout: 装载/编译等待超过有界上界:{resourcePath},waitChain={depStack}\n" +
  "nop.err.core.component.undefined-component-model-transform: 组件模型[{modelType}]没有定义转换类型[{transform}]，无法转换到指定类型\n" +
  "nop.err.core.component.unknown-component-file-type: 未知的组件文件类型:{fileType}\n" +
  "nop.err.core.component.unknown-file-type-for-model-type: 模型[{modelType}]不支持文件类型[{fileType}]\n" +
  "nop.err.core.component.unknown-model-file-type: 未知的模型文件类型:{fileType}\n" +
  "nop.err.core.component.unknown-model-type: 未知的模型类型:{modelType}\n" +
  "nop.err.core.context.broken-context-stack: leaveContext和enterContext必须配对调用\n" +
  "nop.err.core.context.svc-ctx-not-bound: 当前线程未绑定IServiceContext\n" +
  "nop.err.core.delta-merge-node-not-inherit: 路径为[{jsonPath}]的节点没有对应可继承的父节点\n" +
  "nop.err.core.dict.build-dict-from-enum-fail: 装载枚举类[{className}]失败\n" +
  "nop.err.core.dict.not-valid-enum-class: '[{className}]不是合法的枚举类'\n" +
  "nop.err.core.dict.unknown-dict: 未知的字典:{dictName}\n" +
  "nop.err.core.dynamic.object-duplicate-prop: 动态对象的属性不允许重名：propName={propName},oldValue={oldValue},newValue={newValue}\n" +
  "nop.err.core.dynamic.object-empty-prop-name: 动态对象的属性名不能为空\n" +
  "nop.err.core.dynamic.object-unknown-method: 动态对象不支持方法:{methodName}\n" +
  "nop.err.core.dynamic.object-unknown-prop: 动态对象不支持属性:{propName}\n" +
  "nop.err.core.eval.disabled-eval-scope: scope已被禁用，不允许访问此方法\n" +
  "nop.err.core.eval.frame.not-supported-operation: 不支持此操作\n" +
  "nop.err.core.eval.function-name-must-starts-with-lower-case: 函数名的首字母必须小写\n" +
  "nop.err.core.eval.output-text-fail: 输出文本失败\n" +
  "nop.err.core.eval.unknown-global-var: '未定义的全局变量: {name}'\n" +
  "nop.err.core.filter.filter-sql-op-invalid-value-type: sql过滤条件的value属性不是SQL数据类型：{value}\n" +
  "nop.err.core.filter.invalid-value-format: 属性[{name}]的值[{value}]格式不正确\n" +
  "nop.err.core.filter.no-name-arg: 类型为[{op}]的判断条件没有指定变量名参数\n" +
  "nop.err.core.filter.op-is-null: 判断条件没有指定类型\n" +
  "nop.err.core.filter.op-not-allow-content: 判断节点只允许包含子节点，不允许文本内容\n" +
  "nop.err.core.filter.unknown-op: 不支持的判断条件类型:{op}\n" +
  "nop.err.core.i18n.duplicated-message-key: i18n消息字符串[{key}]的定义重复:locA={locA},valueA={valueA},locB={locB},valueB={valueB}\n" +
  "nop.err.core.i18n.invalid-message-value: i18n消息字符串[{key}]的值[{value}]不是字符串类型\n" +
  "nop.err.core.jpath.no-evaluator: JPath求值功能未启用：classpath中缺少nop-jq模块，未注册JPathEvaluator:{path}\n" +
  "nop.err.core.json-value-not-node: 值无法转换为XNode类型\n" +
  "nop.err.core.json.bind-expr-invalid-type: 未识别的绑定表达式类型：{type}\n" +
  "nop.err.core.json.bind-options-not-string: 类型[{type}]的绑定表达式的参数必须为字符串\n" +
  "nop.err.core.json.bind-options-not-valid-vpath: 类型[{type}]的绑定表达式的参数必须为虚拟文件路径\n" +
  "nop.err.core.json.doc-not-end-properly: JSON文档没有正常结束\n" +
  "nop.err.core.json.duplicate-key: JSON对象的属性名[{key}]重复\n" +
  "nop.err.core.json.eval-bind-expr-fail: 执行[{key}]对应的JSON数据绑定表达式[{expr}]失败\n" +
  "nop.err.core.json.flatten-key-conflict: 将JSON按key嵌套展平时出现重名的key:[{key}]\n" +
  "nop.err.core.json.json-writer-is-closed: JsonWriter已关闭\n" +
  "nop.err.core.json.list-is-readonly: 只读列表不允许修改\n" +
  "nop.err.core.json.map-is-readonly: 只读容器不允许修改\n" +
  "nop.err.core.json.match-no-pattern: JSON数据中存在多余的字段[{valuePath}]，它的值为[{value}]\n" +
  "nop.err.core.json.match-no-value: 缺少字段[{valuePath}]的值，格式要求为[{pattern}]\n" +
  "nop.err.core.json.only-data-bean-is-serializable: 只有标记为DataBean的数据类型才允许参与JSON序列化\n" +
  "nop.err.core.json.prop-not-string: 属性[{propName}]的值不是字符串类型\n" +
  "nop.err.core.json.serialize-state-fail: JSON序列化状态错误\n" +
  "nop.err.core.json.strict-mode.key-not-double-quoted: 标准JSON语法要求Map的key必须用双引号包裹\n" +
  "nop.err.core.json.strict-mode.string-not-double-quoted: 标准JSON语法要求字符串必须用双引号包裹\n" +
  "nop.err.core.json.string-not-end-properly: 字符串没有正常结束\n" +
  "nop.err.core.json.transform-to-xml-fail: 将JSON对象转换为XNode格式失败\n" +
  "nop.err.core.json.unexpected-char: JSON文件格式不正确\n" +
  "nop.err.core.json.unexpected-exp-extends-result-type: x:exp-extends生成的数据类型必须是List<Map>或者Map，而当前结果类型是[{className}]\n" +
  "nop.err.core.json.unknown-bean-prop: JSON对象上没有定义属性[{propName}]\n" +
  "nop.err.core.json.unknown-deserializer-for-bean: 类[{className}]指定的序列化处理器[{deserializer}]没有注册\n" +
  "nop.err.core.json.unknown-deserializer-for-prop: 类[{className}]的属性[{propName}]指定的反序列化处理器[{deserializer}]没有注册\n" +
  "nop.err.core.json.unknown-serializer-for-bean: 类[{className}]指定的序列化处理器[{serializer}]没有注册\n" +
  "nop.err.core.json.unknown-serializer-for-prop: 类[{className}]的属性[{propName}]指定的序列化处理器[{serializer}]没有注册\n" +
  "nop.err.core.json.value-not-match: 字段[{valuePath}]的值[{value}]不是期待的值[{expected}]\n" +
  "nop.err.core.json.value-not-serializable: JSON序列化失败，遇到不可序列化的值\n" +
  "nop.err.core.json.value-pattern-not-match: 字段[{valuePath}]的值[{value}]不匹配模式[{expected}]\n" +
  "nop.err.core.json.value-size-not-match: 字段[{valuePath}]对应的集合大小[{size}]不是期待的值[{expected}]\n" +
  "nop.err.core.lang.ast-node-invalid-identifier: '[{identifier}]不是合法的变量标识'\n" +
  "nop.err.core.lang.ast-node-not-allow-multiple-parent: AST语法节点不允许存在多个父节点\n" +
  "nop.err.core.lang.ast-node-not-allow-parent: AST语法节点不应该具有父节点\n" +
  "nop.err.core.lang.ast-node-prop-no-enough-items: AST语法节点[{astNode}]的属性[{propName}]最小个数必须大于{minItems}\n" +
  "nop.err.core.lang.ast-node-prop-not-allow-empty: AST语法节点[{astNode}]的属性[{propName}]不允许为空\n" +
  "nop.err.core.lang.ast-node-prop-too-many-items: AST语法节点[{astNode}]的属性[{propName}]最大个数超过限制:{maxItems}\n" +
  "nop.err.core.lang.handler-exceed-max-nested-level: 嵌套层次超过限制:maxLevel={maxLevel}\n" +
  "nop.err.core.lang.handler-state-already-completed: 处理器已进入结束状态，不能再继续处理\n" +
  "nop.err.core.lang.handler-state-incomplete: 处理状态不正确，非正常结束\n" +
  "nop.err.core.loop.same-var-and-src: 循环变量名[{varName}]和来源变量[{srcName}]名不能相同\n" +
  "nop.err.core.loop.src-var-not-defined: 来源变量[{srcName}]尚未被定义\n" +
  "nop.err.core.loop.var-is-already-define: 变量[{varName}]的定义已存在，不能被重复定义\n" +
  "nop.err.core.loop.var-not-defined: 循环变量[{varName}]没有在NestedLoop中定义\n" +
  "nop.err.core.no-api-service-context: 缺少没有Api服务上下文\n" +
  "nop.err.core.no-tenant-id: 上下文环境没有设置租户id\n" +
  "nop.err.core.query.invalid-order-by-sql: 排序语句格式不正确\n" +
  "nop.err.core.reflect.aop-init-method-model-fail: AOP代理类[{className}]初始化函数模型失败\n" +
  "nop.err.core.reflect.bean-class-is-abstract-or-interface: '{className}类是抽象类或者接口，不允许创建实例'\n" +
  "nop.err.core.reflect.bean-class-no-factory-method: '{className}类没有定义工厂方法，也不是枚举类'\n" +
  "nop.err.core.reflect.bean-duplicate-sub-type-name: 类[{className}]的子类型名称[{typeName}]重复\n" +
  "nop.err.core.reflect.bean-no-class-for-type: '{typeValue}没有对应的实现类'\n" +
  "nop.err.core.reflect.bean-no-default-constructor: 类[{className}]没有缺省构造器\n" +
  "nop.err.core.reflect.bean-not-collection-for-getter: 获取集合元素失败，{bean}不是集合类型的对象\n" +
  "nop.err.core.reflect.bean-not-collection-for-setter: 设置集合元素失败，{bean}不是集合类型的对象\n" +
  "nop.err.core.reflect.bean-prop-alias-conflict: 属性[{propName}]的别名[{alias}]与已有别名冲突\n" +
  "nop.err.core.reflect.bean-prop-not-readable: 类[{className}]的属性[{propName}]不可读\n" +
  "nop.err.core.reflect.bean-prop-not-writable: 类[{className}]的属性[{propName}]不可写\n" +
  "nop.err.core.reflect.cast-value-not-target-type: 将类型为[{srcType}]的值转换为目标类型[{targetType}]失败\n" +
  "nop.err.core.reflect.class-model-already-registered: 类[{className}]的反射模型已经存在，不允许重复注册\n" +
  "nop.err.core.reflect.copy-bean-array-length-not-match: 数组拷贝的源数组和目标数组的长度不匹配:src={srcLength},target={targetLength}\n" +
  "nop.err.core.reflect.invalid-ext-prop-name: 扩展属性名[{name}]格式不正确。属性名不允许含有字符.，字符.被保留为复杂属性的分隔符，例如a.b.c\n" +
  "nop.err.core.reflect.invalid-macro-method: '[{className}]类中的方法[{methodName}]标注了@Macro注解，但是函数声明不符合Macro方法要求'\n" +
  "nop.err.core.reflect.invalid-template-string-method: '[{className}]类中的方法[{methodName}]标注了@TemplateStringMethod注解，但是函数声明不符合模板字符串方法要求'\n" +
  "nop.err.core.reflect.invalid-value-text-for-bean: '{text}不是{className}类中定义的合法值'\n" +
  "nop.err.core.reflect.invoke-with-arg-count: 调用函数[{className}.{methodName}]的个数不匹配\n" +
  "nop.err.core.reflect.model-is-readonly: 只读模型不允许修改\n" +
  "nop.err.core.reflect.multiple-factory-method: 不允许多个方法标记为FactoryMethod\n" +
  "nop.err.core.reflect.no-method-for-given-name-and-arg-count: 类[{className}]中名称为[{methodName}]，参数个数为[{count}]的函数不存在或者存在多个无法确定使用哪一个函数\n" +
  "nop.err.core.reflect.not-collection-type: 不是集合类型或者数组类型:{className}\n" +
  "nop.err.core.reflect.not-support-array-class-model: 不支持获取数组类型的ClassModel\n" +
  "nop.err.core.reflect.not-support-get-by-index: '[{className}]不是数组或者列表类型，不支持按照下标获取'\n" +
  "nop.err.core.reflect.not-support-set-by-index: '[{className}]不是数组或者列表类型，不支持按照下标设置值'\n" +
  "nop.err.core.reflect.not-supported-method-for-synthesized-annotation: 注解类[{className}]不支持注解方法[{methodName}]\n" +
  "nop.err.core.reflect.parse-prop-path-fail: 非法的属性路径\n" +
  "nop.err.core.reflect.set-prop-fail: 设置属性失败:{propPath}\n" +
  "nop.err.core.reflect.set-prop-on-null-obj: 设置属性[{propName}]失败，对象为空\n" +
  "nop.err.core.reflect.tree-bean-not-simple-value: TreeBean具有属性或者子节点，不是简单数据类型:{bean}\n" +
  "nop.err.core.reflect.type-invalid-arg: 泛型类型的参数不匹配\n" +
  "nop.err.core.reflect.unknown-bean-class: 未知的bean类型：{className}\n" +
  "nop.err.core.reflect.unknown-bean-prop: 类型为[{className}]的对象不支持属性:{propName}\n" +
  "nop.err.core.reflect.unknown-prop: 对象[{obj}]没有属性[{prop}]\n" +
  "nop.err.core.reflect.unresolved-type: 未定义的类型：{typeName}\n" +
  "nop.err.core.resource.create-new-file-fail: 创建新文件失败：{resource}\n" +
  "nop.err.core.resource.create-temp-file-fail: 在目录{resource}下创建临时文件失败\n" +
  "nop.err.core.resource.current-path-contains-invalid-delta-layer-id: 当前路径[{currentPath}]的deltaLayerId与系统当前配置不符\n" +
  "nop.err.core.resource.dir-not-support-read-write: 目录资源不支持读写操作\n" +
  "nop.err.core.resource.dir-not-support-stream: 目录对象不支持数据流操作:{resource}\n" +
  "nop.err.core.resource.dir-path-should-end-with-slash: 目录对象的路径必须以/结尾:{resourcePath}\n" +
  "nop.err.core.resource.duplicate-vfs-resource: 多个jar包中包含同样的虚拟文件路径[{path}]\n" +
  "nop.err.core.resource.exceed-max-deps-stack-size: 文件可能存在循环依赖：path={resourcePath},root={rootPath}\n" +
  "nop.err.core.resource.get-input-stream-fail: 打开资源文件[{resource}]的输入流失败\n" +
  "nop.err.core.resource.get-output-stream-fail: 打开资源文件[{resource}]的输出流失败\n" +
  "nop.err.core.resource.in-memory-store-not-allow-save: 内存文件存储不支持保存操作\n" +
  "nop.err.core.resource.invalid-delta-id: 路径[{resourcePath}]的deltaLayerId与系统当前配置不符\n" +
  "nop.err.core.resource.invalid-dir-zip-entry-name: ZipEntry目录名必须以/结尾:{name}\n" +
  "nop.err.core.resource.invalid-file-name: 非法的文件名，不允许包含..等相对路径形式:{fileName}\n" +
  "nop.err.core.resource.invalid-file-path-pattern: 文件路径匹配模式中只允许*和文件名，不支持其他符号\n" +
  "nop.err.core.resource.invalid-module-id: 模块ID必须是A/B这种格式，而现在是：{moduleId}\n" +
  "nop.err.core.resource.invalid-module-name: 模块名必须是A-B这种格式，而现在是:{moduleName}\n" +
  "nop.err.core.resource.invalid-path: 资源路径只能使用/为路径分隔符，且不能以/结尾，不能包含../等相对路径，也不能包含windows路径所不允许的特殊字符:{resourcePath}\n" +
  "nop.err.core.resource.invalid-path-for-classpath-resource: 非法的classpath资源路径\n" +
  "nop.err.core.resource.invalid-relative-name: 相对路径不能以/开始，只能使用/为路径分隔符，不能包含../等相对路径，也不能包含windows路径所不允许的特殊字符:{resourcePath}\n" +
  "nop.err.core.resource.invalid-versioned-path: 资源路径格式不满足要求：{path}\n" +
  "nop.err.core.resource.invalid-zip-entry-name: 非法的ZipEntry名称:{name}\n" +
  "nop.err.core.resource.is-readonly-file: 只读文件不支持写操作\n" +
  "nop.err.core.resource.module-path-resolve-to-multi-file: 虚拟文件路径[{stdPath}]对应到多个模块文件:{path},{otherPath}\n" +
  "nop.err.core.resource.no-current-path: 上下文环境中没有设置currentPath\n" +
  "nop.err.core.resource.no-length: 文件没有长度属性:{resource}\n" +
  "nop.err.core.resource.not-allow-parent-path: 不允许通过相对路径[{resourcePath}]访问父目录\n" +
  "nop.err.core.resource.not-allow-path: 不允许访问资源路径[{resourcePath}]\n" +
  "nop.err.core.resource.not-contains-file-range: 文件[{resource}]长度为{length}, 无法定位文件区间：[{range}]\n" +
  "nop.err.core.resource.not-dir: 资源对象[{resource}]对应的不是目录\n" +
  "nop.err.core.resource.not-exists: 资源文件[{resourcePath}]不存在\n" +
  "nop.err.core.resource.not-file: 资源对象不是文件对象:{resource}\n" +
  "nop.err.core.resource.now-allow-access-internal-path: 不允许直接访问内部路径:{resourcePath}\n" +
  "nop.err.core.resource.open-input-stream-fail: 打开文件输入流失败：{resource}\n" +
  "nop.err.core.resource.open-output-stream-fail: 打开文件输出流失败：{resource}\n" +
  "nop.err.core.resource.path-not-in-namespace: 资源路径[{resourcePath}]不属于名字空间[{namespace}]\n" +
  "nop.err.core.resource.read-bytes-too-large: 资源文件[{resource}]长度为{length}，超过int范围，无法一次性读入内存\n" +
  "nop.err.core.resource.read-csv-row-fail: 读取CSV文件[{resourcePath}]的第{readCount}行时失败\n" +
  "nop.err.core.resource.read-jsonl-row-fail: 读取JSONL文件[{resourcePath}]的第{readCount}行时失败\n" +
  "nop.err.core.resource.save-from-stream-fail: 保存数据流到资源文件[{resourcePath}]失败\n" +
  "nop.err.core.resource.save-to-resource-fail: 保存资源文件[{src}]到目标[{dest}]失败\n" +
  "nop.err.core.resource.store-not-support-tenant-delta: 文件存储没有开启租户Delta支持\n" +
  "nop.err.core.resource.store.path-not-supported: 不支持的资源存储路径:{resourcePath}\n" +
  "nop.err.core.resource.store.zip-to-dir-fail: 压缩目录[{dir}]到文件[{targetFile}]失败\n" +
  "nop.err.core.resource.stream-skip-to-pos-failed: 跳到文件指定位置[pos]处失败:{resource}\n" +
  "nop.err.core.resource.tpl-not-exists: 模板文件不存在:{tpl}\n" +
  "nop.err.core.resource.unknown-namespace: 资源文件[{resourcePath}]包含未知的名字空间：{namespace}\n" +
  "nop.err.core.resource.unknown-resource-not-allow-operation: 未知资源对象[{resourcePath}]不支持此操作\n" +
  "nop.err.core.resource.versioned-path-no-version: 多版本资源路径的文件名没有包含版本号信息\n" +
  "nop.err.core.resource.virtual-file-system-not-initialized: 虚拟文件系统尚未初始化\n" +
  "nop.err.core.resource.write-to-stream-fail: 保存资源文件[{src}]到数据流中失败\n" +
  "nop.err.core.resource.zip.unzip-to-dir-fail: 解压缩到目录[{dir}]失败\n" +
  "nop.err.core.rpc.prev-call-not-completed: 此前发起的RPC调用尚未完成，无法再发起新的调用\n" +
  "nop.err.core.selection.invalid-arg-name: 参数名[{name}]不合法，它必须满足Java语法规范且不能以\u{24}为前缀\n" +
  "nop.err.core.sql.in-list-too-large: IN列表的元素个数[{itemCount}]超过上限[{maxItems}],语句[{name}],请分批查询或调高配置nop.core.sql.in-list-max-size\n" +
  "nop.err.core.sql.like-invalid-escape-char: LIKE/SIMILAR匹配中的转义字符必须是单个字符:{escapeChar}\n" +
  "nop.err.core.sql.like-invalid-escape-sequence: LIKE/SIMILAR匹配中的转义序列不合法:{pattern}，位置:{pos}\n" +
  "nop.err.core.sql.similar-invalid-regex: SIMILAR匹配模式不是合法的正则表达式:{pattern}\n" +
  "nop.err.core.sql.sql-filter-invalid-field-name: SQL字段名不合法:{name}\n" +
  "nop.err.core.sql.sql-param-count-mismatch: SQL参数个数不匹配\n" +
  "nop.err.core.table.invalid-cell-position: 单元格位置表达式不合法:rowIndex={rowIndex},colIndex={colIndex}\n" +
  "nop.err.core.table.invalid-proxy-cell: 位置在({rowIndex},{colIndex})的ProxyCell不合法\n" +
  "nop.err.core.table.invalid-range: 表格区域表达式不合法\n" +
  "nop.err.core.table.invalid-row-range: 行区域表达式不合法\n" +
  "nop.err.core.table.merge-cell-empty-or-proxy-cell: 合并单元格不能是null或者ProxyCell\n" +
  "nop.err.core.table.no-enough-free-space: 表格位置({rowIndex},{colIndex})处没有足够的未占用空间:mergeDown={mergeDown},mergeAcross={mergeAcross}\n" +
  "nop.err.core.table.not-proxy-cell: 位置在({rowIndex},{colIndex})的单元格不是ProxyCell\n" +
  "nop.err.core.table.not-tree-cell: 单元格[{cellPos}]必须在父单元格的范围之内\n" +
  "nop.err.core.table.null-row: 下标为[{rowIndex}]的行为null\n" +
  "nop.err.core.table.row-not-bind-to-table: Row必须加入某个表格，然后才能执行此操作\n" +
  "nop.err.core.tpl.output-bytes-fail: 生成模板输出时失败\n" +
  "nop.err.core.tpl.output-text-fail: 生成文本时失败\n" +
  "nop.err.core.tpl.output-to-resource-fail: 生成到文件时失败\n" +
  "nop.err.core.tree.illegal-visit-state: 遍历树形结构时状态不正确\n" +
  "nop.err.core.tree.table.unsupported-child-pos: 不支持的子节点位置\n" +
  "nop.err.core.type.multiple-raw-type-has-same-name: 同一个类名[{className}]不能对应多个RawType对象\n" +
  "nop.err.core.type.not-allow-function-type-array: '{typeName}是函数类型，不支持函数类型的数组'\n" +
  "nop.err.core.type.not-array-or-list-type: '{typeName}不是数组类型或者列表类型'\n" +
  "nop.err.core.type.not-function-type: '{typeName}不是函数类型'\n" +
  "nop.err.core.type.not-map-type: '{typeName}不是Map类型'\n" +
  "nop.err.core.type.not-predefined-type: '{typeName}不是预定义的泛型类型'\n" +
  "nop.err.core.type.not-structure-type: '{typeName}不是Union/Intersection/Tuple类型'\n" +
  "nop.err.core.type.not-tuple-type: '{typeName}不是Tuple类型'\n" +
  "nop.err.core.type.not-type-variable: '[{typeName}]不是类型变量'\n" +
  "nop.err.core.type.redefine-type-variable: 类型变量[{varName}]已经存在，不允许重复定义\n" +
  "nop.err.core.type.type-reference-not-resolved: 引用了未定义的类型变量:{typeName}\n" +
  "nop.err.core.type.type-string-not-end-properly: 类型定义没有正确结束\n" +
  "nop.err.core.type.unsupported-java-type: 不支持的Java类型\n" +
  "nop.err.core.unittest.exception-expected: 测试用例应该抛出异常，期待的异常消息为[{exception}]\n" +
  "nop.err.core.unittest.exception-with-error-code-expected: 测试用例应该抛出异常，期待的异常码为[{errorCode}]\n" +
  "nop.err.core.unittest.invalid-markdown-test-section: 解析测试用例文件失败\n" +
  "nop.err.core.unittest.return-value-mismatch: 测试用例的返回值不符合预期，期待的结果为[{value}]\n" +
  "nop.err.core.unittest.unknown-markdown-section: Markdown测试文件[{fileName}]中没有找到标题为[{title}]的部分\n" +
  "nop.err.core.validate.check-fail: 验证失败\n" +
  "nop.err.core.xml-to-json-output-not-support-mix-text-node: 将XML转换为JSON时不支持混合文本节点\n" +
  "nop.err.core.xml-to-json-output-only-support-simple-text-node: 将XML转换为JSON时只有简单节点允许文本内容\n" +
  "nop.err.core.xml.attach-child-not-allow-null: 追加的XML子节点不允许为null\n" +
  "nop.err.core.xml.attach-child-should-not-has-parent: 追加的XML子节点的父节点必须为null, 一个节点只能有一个父节点\n" +
  "nop.err.core.xml.attr-is-empty: XNode属性[{attrName}]不能为空\n" +
  "nop.err.core.xml.attr-value-not-quoted: XML属性必须以引号包裹\n" +
  "nop.err.core.xml.doc-not-end-properly: XML文档没有正常结束\n" +
  "nop.err.core.xml.duplicate-attr-name: XML节点的属性名重复：attrName={attrName}\n" +
  "nop.err.core.xml.exceed-max-nested-level: XML嵌套层次超过限制\n" +
  "nop.err.core.xml.handler-begin-end-mismatch: beginNode和endNode必须配对调用\n" +
  "nop.err.core.xml.invalid-child-index: 子节点下标[{index}]超出区间\n" +
  "nop.err.core.xml.invalid-instruction: XML指令格式不合法\n" +
  "nop.err.core.xml.invalid-node-json-type: '[{attrName}]的属性值[{attrValue}]不合法，可选值为map,\n" +
  "  list, value'\n" +
  "nop.err.core.xml.invalid-xml-prolog: XML文件头格式不正确\n" +
  "nop.err.core.xml.is-empty: XML文本内容为空\n" +
  "nop.err.core.xml.multiple-child-with-same-tag-name: XML节点[{node}]的多个子节点具有同样的标签名[{tagName}]\n" +
  "nop.err.core.xml.no-xpath-provider: 没有注册XPath解析器\n" +
  "nop.err.core.xml.node-is-readonly: 试图修改只读节点\n" +
  "nop.err.core.xml.not-allow-both-content-and-child: XNode不能同时具有content值和子节点\n" +
  "nop.err.core.xml.not-allow-compile-phase-expr: 不允许使用编译期表达式:{expr}\n" +
  "nop.err.core.xml.not-allow-custom-namespace: '[{xmlName}]不允许自定义的名字空间，允许的名字空间为:{allowedNs}'\n" +
  "nop.err.core.xml.not-allow-empty-prop-name: 访问XNode节点的属性时属性名不能为空\n" +
  "nop.err.core.xml.not-allow-expr: 不允许使用表达式:{expr}\n" +
  "nop.err.core.xml.not-allow-multiple-root: XML文件不允许存在多个根节点\n" +
  "nop.err.core.xml.not-node-value: 值不是XNode类型:{value}\n" +
  "nop.err.core.xml.parse-escape-char-fail: 解析XML转义字符失败\n" +
  "nop.err.core.xml.parse-resource-fail: 解析XML文件失败\n" +
  "nop.err.core.xml.parse-xml-entity-fail: 解析XML entity失败\n" +
  "nop.err.core.xml.string-not-end-properly: 字符串没有正常结束\n" +
  "nop.err.core.xml.tag-end-not-match-tag-start: XML标签没有正常关闭，期待的字符是{expected}\n" +
  "nop.err.core.xml.transform-to-json-fail: 将XNode转换为json格式失败\n" +
  "nop.err.core.xml.unexpected-char: 解析XML失败，下一个字符不是期待的字符\n" +
  "nop.err.core.xml.unexpected-eof: 解析XML结构不完整\n" +
  "nop.err.core.xml.unknown-xml-entity: 未知的XML entity\n" +
  "nop.err.dao.dataset.is-read-only: 只读数据集不允许修改\n" +
  "nop.err.dao.dataset.unknown-column: 未知的数据列:{colName}\n" +
  "nop.err.dao.dialect.data-type-not-supported: 不支持的数据类型:{dataType},允许的数据类型为:{allowedTypes}\n" +
  "nop.err.dao.dialect.invalid-interval-literal-template: 方言[{dialect}]的sqlIntervalLiteral模板包含未知占位符,仅允许{value}和{unit}:{templateSource}\n" +
  "nop.err.dao.dialect.invalid-sql-name: SQL名称不允许为空:{name}\n" +
  "nop.err.dao.dialect.invalid-tpl-param: 非法的模板变量:{name},允许的变量为:{allowedNames}\n" +
  "nop.err.dao.dialect.std-data-type-not-supported: 不支持的标准数据类型:{dataType},允许的数据类型为:{allowedTypes}\n" +
  "nop.err.dao.dialect.tpl-param-no-arg: 模板变量的格式必须为name:arg\n" +
  "nop.err.dao.find-all-row-limit-exceeded: findAll 全量物化行数[{rowCount}]超过上界[{maxRows}]，请改用\n" +
  "  findPage 或调高 nop.dao.find-all-max-rows\n" +
  "nop.err.dao.func-invalid-arg-count: 函数[{funcName}]的参数个数必须为{argCount}\n" +
  "nop.err.dao.func-template-marker-out-of-range: 函数[{funcName}]的模板中数字参数索引{markerIndex}超过参数个数范围:{templateSource}\n" +
  "nop.err.dao.func-too-few-args: 函数[{funcName}]的参数个数少于最小值{minArgCount}\n" +
  "nop.err.dao.func-too-many-args: 函数[{funcName}]的参数个数超过最大值{maxArgCount}\n" +
  "nop.err.dao.invalid-snowflake-timestamp: 非法的时间戳，系统时钟不允许回拨；ts={ts},lastTs={lastTs}\n" +
  "nop.err.dao.invalid-sql-data-type: 非法的SQL数据类型：{sqlDataType}\n" +
  "nop.err.dao.missing-driver-class-name: SimpleDataSource必须配置driverClassName\n" +
  "nop.err.dao.missing-entity-with-props: 类型为[{entityName}]的记录不存在\n" +
  "nop.err.dao.no-data-source-available: 没有可用的数据库连接池\n" +
  "nop.err.dao.no-dialect-for-datasource: 没有适用于数据库[{productName}]的Dialect\n" +
  "nop.err.dao.query-space-not-jdbc-connection: querySpace[{querySpace}]对应的连接对象不是JDBC连接\n" +
  "nop.err.dao.readwrite.config-invalid: 'Invalid readwrite-splitting config: {reason}'\n" +
  "nop.err.dao.readwrite.no-replica-available: 'No replica available for querySpace [{querySpace}].\n" +
  "  Replica status: {summary}'\n" +
  "nop.err.dao.shard.algorithm-fail: 'Shard algorithm failed: {reason}'\n" +
  "nop.err.dao.shard.config-invalid: 'Invalid sharding config: {reason}'\n" +
  "nop.err.dao.sql.bad-sql-grammar: SQL语法错误或者数据库对象不存在\n" +
  "nop.err.dao.sql.cannot-serialize-transaction: 数据库事务序列化失败\n" +
  "nop.err.dao.sql.concurrency-failure: 数据库并发冲突导致回滚\n" +
  "nop.err.dao.sql.data-access: 数据库访问失败\n" +
  "nop.err.dao.sql.data-exception: 数据异常\n" +
  "nop.err.dao.sql.data-integrity-violation: 违反数据库完整性约束\n" +
  "nop.err.dao.sql.data-type-conversion-fail: 数据类型转换错误\n" +
  "nop.err.dao.sql.dead-lock: 数据库死锁\n" +
  "nop.err.dao.sql.duplicate-key: 数据库记录的键值冲突\n" +
  "nop.err.dao.sql.feature-not-supported: 不支持的数据库特性\n" +
  "nop.err.dao.sql.invalid-authorization: 数据库权限验证失败\n" +
  "nop.err.dao.sql.invalid-resultset-access: 访问数据集失败\n" +
  "nop.err.dao.sql.recoverable-data-access: 数据访问失败，可获取新的连接再重试\n" +
  "nop.err.dao.sql.timeout: 数据库操作超时\n" +
  "nop.err.dao.sql.transient-connection-fail: 数据库连接暂时失败，可重试\n" +
  "nop.err.dao.sql.uncategorized-failure: 数据库异常\n" +
  "nop.err.dao.sql.upsert-conflict-keys-empty: upsert冲突键列集不允许为空:{name}\n" +
  "nop.err.dao.txn.already-finished: '事务已经结束，不允许此操作: state={state}'\n" +
  "nop.err.dao.txn.already-started: 事务已经启动，不允许重复启动\n" +
  "nop.err.dao.txn.commit-fail: 事务提交失败\n" +
  "nop.err.dao.txn.duplicate-sub-transaction: 不允许注册多个txnGroup相同的子事务:{txnGroup}\n" +
  "nop.err.dao.txn.late-sub-transaction: 事务已进入提交/回滚阶段，不允许再注册子事务:{txnGroup}\n" +
  "nop.err.dao.txn.not-allow-transaction: 不允许上下文环境中存在已经启动的事务\n" +
  "nop.err.dao.txn.not-in-transaction: 要求上下文环境必须存在已经启动的事务:{querySpace}\n" +
  "nop.err.dao.txn.not-registered: 上下文环境中没有注册的事务对象:{txn}\n" +
  "nop.err.dao.txn.rollback-fail: 事务回滚失败\n" +
  "nop.err.dao.txn.rollback-only-not-allow-commit: 事务标记为只允许回滚，因此不能提交此事务:{txnGroup}\n" +
  "nop.err.dao.unknown-entity: 类型为[{entityName}]，id为[{entityId}]的记录不存在\n" +
  "nop.err.dao.unknown-query-space: 未定义的数据源:{querySpace}\n" +
  "nop.err.doc.convert-unsupported-text-output: 目标类型的渲染器不支持文本输出：{fromFileType} -> {toFileType}\n" +
  "nop.err.eql.cannot-merge-collection-scopes: '无法合并集合操作符作用域: operator1={operator1},\n" +
  "  operator2={operator2}'\n" +
  "nop.err.eql.collection-operator-not-allowed-here: 集合操作符[{operator}]仅支持在select语句的where子句中使用，当前位置不支持\n" +
  "nop.err.eql.collection-prefix-mismatch: '集合操作符的collectionPrefix不匹配: scope1=[{collectionPrefix1}],\n" +
  "  scope2=[{collectionPrefix2}]'\n" +
  "nop.err.eql.cross-join-not-allow-condition: cross join不能指定连接条件\n" +
  "nop.err.eql.cte-column-name-unresolved: 递归CTE的列名无法确定：投影[{astNode}]既没有别名也没有已解析的表达式元信息。请为递归CTE的每个投影显式指定别名\n" +
  "nop.err.eql.decorator-arg-count-is-not-expected: 注解[{decorator}]的参数必须为{expectedCount}\n" +
  "nop.err.eql.decorator-arg-type-is-not-expected: 注解[{decorator}]的参数[{argIndex}]的类型不是期待的数据类型:{expected}\n" +
  "nop.err.eql.dialect-not-support-feature: 数据库方言[{dialect}]不支持特性[{feature}]\n" +
  "nop.err.eql.dml-prop-join-not-supported: update/delete语句中不支持属性路径隐式join，请改用相关子查询或显式关联条件\n" +
  "nop.err.eql.duplicate-table-alias: 数据源[{table1}]和[{table2}]的别名[{alias}]相同\n" +
  "nop.err.eql.field-not-in-subquery: 查询语句的返回结果中没有包含字段:{fieldName}\n" +
  "nop.err.eql.field-not-prop: 字段不是实体上的属性:{fieldName}\n" +
  "nop.err.eql.frozen: 编译产物已冻结，禁止变更[{sqlName}]\n" +
  "nop.err.eql.func-only-allow-in-window-expr: 函数[{funcName}]只允许在窗口表达式中使用\n" +
  "nop.err.eql.func-too-few-args: 函数[{funcName}]的参数个数不足\n" +
  "nop.err.eql.func-too-many-args: 函数[{funcName}]的参数个数过多\n" +
  "nop.err.eql.in-list-too-large: IN列表的元素个数[{itemCount}]超过上限[{maxItems}],语句[{stmtName}],方言[{dialect}],请分批查询或调高配置nop.core.sql.in-list-max-size\n" +
  "nop.err.eql.insert-select-returning-not-supported: insert ... select ... returning\n" +
  "  is not supported yet; use the values form with returning, or drop the returning\n" +
  "  clause\n" +
  "nop.err.eql.invalid-bit-literal: 非法的二进制字面量:{value}\n" +
  "nop.err.eql.invalid-collection-operator-path: 集合操作符路径不合法:{propPath}\n" +
  "nop.err.eql.invalid-conflict-columns: 'Upsert conflict columns [{conflictColumns}]\n" +
  "  are invalid for entity [{entityName}]: they must be a subset of the insert column\n" +
  "  list and must match one of the entity''s declared unique keys or its primary key'\n" +
  "nop.err.eql.invalid-datetime-type: 时间日期类型只能是t,s,或者ts\n" +
  "nop.err.eql.invalid-hex-literal: 非法的十六进制字面量:{value}\n" +
  "nop.err.eql.invalid-interval-unit: 时间区间类型只能是MICROSECOND/SECOND/MINUTE/HOUR/DAY/WEEK/MONTH/QUARTER/YEAR\n" +
  "nop.err.eql.invalid-interval-value: 非法的INTERVAL时长定义:{value}\n" +
  "nop.err.eql.invalid-sql-type: 未定义的SQL数据类型[{sqlType}]。只允许StdSqlType中定义的常量:{allowedNames}\n" +
  "nop.err.eql.invalid-window-frame: 非法的窗口frame定义:{value}\n" +
  "nop.err.eql.join-no-condition: 表关联没有指定连接条件\n" +
  "nop.err.eql.join-prop-path-is-duplicated: 同一关联属性表达式[{propPath}]不能在join语句中多次定义\n" +
  "nop.err.eql.join-right-source-must-be-prop-path-of-left-source: 关联关系的右侧如果不是实体对象，则必须是左侧对象的关联属性，例如UserInfo\n" +
  "  u left join u.dept\n" +
  "nop.err.eql.multiple-collection-in-same-branch: '同一个逻辑分支不支持多个集合表达式: collection1=[{collection1}],\n" +
  "  collection2=[{collection2}]'\n" +
  "nop.err.eql.not-allow-multiple-query-space: 一条sql语句中的所有表对应的querySpace都必须相同\n" +
  "nop.err.eql.not-single-expr: 不是合法SQL表达式\n" +
  "nop.err.eql.not-support-ilike-operator: 数据库不支持ilike运算符\n" +
  "nop.err.eql.not-support-multi-join-on-alias: 表关联不支持多个别名字段关联条件\n" +
  "nop.err.eql.not-support-multiple-statement: 一次调用只允许执行一条SQL语句\n" +
  "nop.err.eql.not-support-transaction-statement: EQL不支持事务控制语句[{statementKind}]，请使用ITransactionTemplate或连接层API\n" +
  "nop.err.eql.null-predicate-operand-has-param-marker: NULL语义谓词[{expr}]的操作数包含参数标记(?)——lowering展开会复制操作数导致参数绑定错位，请改用列或实体属性作操作数\n" +
  "nop.err.eql.nulls-order-not-supported: 当前形态无法表达NULLS {reason}（方言{dialect}）。请改写排序表达式、去掉DISTINCT，或在不支持空序修饰的窗口位置避免使用NULLS\n" +
  "  FIRST/LAST\n" +
  "nop.err.eql.only-support-single-table-source: 只支持实体表数据源\n" +
  "nop.err.eql.owner-not-ref-to-entity: 属性表达式的owner必须是实体对象\n" +
  "nop.err.eql.param-not-component: 参数[{paramIndex}]不是IOrmComponent类型[{expected}]\n" +
  "nop.err.eql.param-not-expected-entity: 参数[{paramIndex}]不是期待的实体类型[{expected}]\n" +
  "nop.err.eql.precision-not-positive-int: 数据精度的设置值[{value}]不是正整数\n" +
  "nop.err.eql.prop-path-join-not-allow-condition: 关联属性表达式[{propPath}]时不允许指定关联条件，具体关联条件应根据实体模型的属性定义来自动推定\n" +
  "nop.err.eql.prop-path-not-valid-to-one-reference: 关联属性表达式[{propName}]不是[{entityName}]对象的多对一关联属性\n" +
  "nop.err.eql.query-no-from-clause: sql语句缺乏from子句\n" +
  "nop.err.eql.returning-no-projections: returning语句没有指定选择字段列表\n" +
  "nop.err.eql.scale-not-non-negative-int: 数据小数位数的值[{value}]不是非负整数\n" +
  "nop.err.eql.select-no-projections: select语句没有指定选择字段列表\n" +
  "nop.err.eql.sql-type-clause-not-support: CAST类型表达式的[{value}]子句不支持翻译为SQL（无任何方言消费其语义），显式拒绝\n" +
  "nop.err.eql.table-source-must-has-alias: 数据源必须具有别名\n" +
  "nop.err.eql.table-source-not-resolved: tableSource没有被成功解析，无法确定它的具体来源\n" +
  "nop.err.eql.unknown-alias: 未知的实体别名[{alias}]\n" +
  "nop.err.eql.unknown-column-name: sql语句使用了未知的列名[{colName}]\n" +
  "nop.err.eql.unknown-entity-name: 未知的实体名[{entityName}]\n" +
  "nop.err.eql.unknown-field-in-entity: 实体[{entityName}]上没有属性:{propName}\n" +
  "nop.err.eql.unknown-field-in-selection: 字段选择列表中没有属性:{propName}\n" +
  "nop.err.eql.unknown-function: 未知的函数[{funcName}]\n" +
  "nop.err.eql.unknown-query-space: sql语句使用了未知的querySpace[{querySpace}]\n" +
  "nop.err.eql.unknown-window-name: 未声明的窗口名[{windowName}]\n" +
  "nop.err.eql.unsupported-eval-expr: 不支持的表达式类型\n" +
  "nop.err.eql.unsupported-op: 不支持的运算符:{op}\n" +
  "nop.err.eql.unsupported-projection-type: 无法解析的投影类型[{astNode}]：投影既不是SqlExprProjection，其表达式也没有已解析的元信息\n" +
  "nop.err.eql.values-row-arity-mismatch: VALUES 表源第{rowIndex}行的元素数量与第1行不一致\n" +
  "nop.err.excel.export.invalid-config-name: 未定义的配置项名称:{name}\n" +
  "nop.err.excel.import-sheet-with-duplicate-key-prop: 导入表格[{sheetName}]时[{keyProp}]的属性重复\n" +
  "nop.err.excel.import.field-value-not-in-dict: 表格[{sheetName}]中的单元格[{cellPos}]的值不在字典表[{dictName}]中\n" +
  "nop.err.excel.import.field-value-validate-fail: '表格[{sheetName}]中的单元格[{cellPos}]的值验证失败:\n" +
  "  {errorDesc}'\n" +
  "nop.err.excel.import.invalid-data-row: 表格[{sheetName}]的第[{rowNumber}]行无法被解析\n" +
  "nop.err.excel.import.list-sheet-model-must-has-field-attr: 表格[{sheetName}]设置了list=true，则它的field属性必须被设置\n" +
  "nop.err.excel.import.mandatory-field-is-empty: 表格[{sheetName}]的必填字段[{fieldName}:{displayName}]的值为空，单元格位置:{cellPos}\n" +
  "nop.err.excel.import.missing-mandatory-field: 表格[{sheetName}]中缺少必填字段[{fieldName}({fieldLabel})]\n" +
  "nop.err.excel.import.missing-mandatory-sheet: 缺少表格[{sheetName}]，名称模式为[{namePattern}]\n" +
  "nop.err.excel.import.multiple-item-with-same-key: 列表属性[{fieldName}]中多个条目的属性[{keyProp}]的值相同：{key}\n" +
  "nop.err.excel.import.unknown-field: 表格[{sheetName}]的单元格[{cellPos}]中指定的字段名[{fieldName}]没有定义，允许的字段名为{allowedNames}\n" +
  "nop.err.excel.import.unknown-group-field: 未知的分组字段:{fieldName}\n" +
  "nop.err.excel.import.unknown-sheet: 未定义的Excel表格:[{sheetName}],允许的名称为{allowedNames}\n" +
  "nop.err.excel.invalid-cell-ref: 非法的单元格引用：{cellRef}\n" +
  "nop.err.excel.invalid-paper-size: 页面大小[{paperSize}]不是允许的值\n" +
  "nop.err.excel.unknown-sheet: Excel文件中没有找到表格:[{sheetName}]\n" +
  "nop.err.excel.validation.boolean-required: 请输入TRUE或FALSE\n" +
  "nop.err.excel.validation.date-required: 请输入有效的日期\n" +
  "nop.err.excel.validation.datetime-required: 请输入有效的日期时间\n" +
  "nop.err.excel.validation.decimal-precision-invalid: 请输入有效的小数，最多[{precision}]位数字，其中小数位最多[{scale}]位\n" +
  "nop.err.excel.validation.decimal-required: 请输入有效的小数\n" +
  "nop.err.excel.validation.field-value-invalid: 字段[{fieldName}]的值不符合要求\n" +
  "nop.err.excel.validation.integer-required: 请输入有效的整数\n" +
  "nop.err.excel.validation.invalid-value: '[{displayName}]的值不符合要求'\n" +
  "nop.err.excel.validation.pattern-mismatch: 输入的值必须符合格式要求：[{pattern}]\n" +
  "nop.err.excel.validation.text-length-invalid: 文本长度不符合要求\n" +
  "nop.err.excel.validation.time-required: 请输入有效的时间\n" +
  "nop.err.excel.validation.title: 数据验证错误\n" +
  "nop.err.exp.invalid-export-format: 不支持的导出格式:{format}\n" +
  "nop.err.exp.undefined-table: 未定义的数据库表:{tableName}\n" +
  "nop.err.exp.unknown-key-field: 数据表[{tableName}]没有定义唯一键字段:{fieldName},已定义的字段名为：{fieldNames}\n" +
  "nop.err.file.already-exists: 文件已经存在:{path}\n" +
  "nop.err.file.copy-fail: '复制文件失败: 从 {sourcePath} 到 {targetPath}'\n" +
  "nop.err.file.delete-fail: '删除文件失败: {path}'\n" +
  "nop.err.file.invalid-path: 路径格式非法\n" +
  "nop.err.file.invalid-regex-pattern: 文件匹配正则表达式格式不正确：{regex}\n" +
  "nop.err.file.move-fail: '移动文件失败: 从 {sourcePath} 到 {targetPath}'\n" +
  "nop.err.file.not-found: '文件不存在: {path}'\n" +
  "nop.err.file.read-fail: '读取文件失败: {path}'\n" +
  "nop.err.file.write-fail: '写入文件失败: {path}'\n" +
  "nop.err.filter.not-allow-expr: Filter不支持的表达式\n" +
  "nop.err.graph.duplicate-vertex: 图节点已经存在\n" +
  "nop.err.graph.nodes-not-reachable: 从起始节点触发无法到达以下节点:{nodeNames}\n" +
  "nop.err.graph.unknown-node: 未知的节点：{name}\n" +
  "nop.err.graphql.action-arg-type-not-obj-type: 动作[{actionName}]的参数[{argName}]的类型不是对象类型:{type}\n" +
  "nop.err.graphql.action-invalid-arg-type: 执行[{actionName}]传入的参数[{argName}]的类型不正确，期待类型为:{expectedType}\n" +
  "nop.err.graphql.action-return-type-must-not-be-api-response: NopGraphQL的服务方法[{methodName}]的返回值类型不需要用ApiResponse包装，直接返回内部结果类型即可\n" +
  "nop.err.graphql.action-with-empty-id-arg: 执行[{actionName}]操作要求id参数不能为空\n" +
  "nop.err.graphql.action-with-empty-ids-arg: 执行[{actionName}]操作要求id参数不能为空\n" +
  "nop.err.graphql.arg-max-must-be-positive: 参数max必须为正整数\n" +
  "nop.err.graphql.batch-load-method-must-return-list: 批量加载方法[{methodName}]必须返回列表数据类型\n" +
  "nop.err.graphql.cancel.not-login: 取消在途请求前需要先登录\n" +
  "nop.err.graphql.cancel.not-owner: 在途请求[{reqId}]不属于当前用户，不允许取消他人的请求\n" +
  "nop.err.graphql.cancel.req-id-conflict: 请求ID[{reqId}]已被其他用户注册，不允许复用\n" +
  "nop.err.graphql.class-no-biz-model: 类[{class}]上没有@BizModel注解\n" +
  "nop.err.graphql.doc-not-operation: graphql请求不是query/mutation/subscription等操作指令\n" +
  "nop.err.graphql.doc-operation-size-not-one: graphql请求文本中只能包含唯一一个操作语句\n" +
  "nop.err.graphql.duplicate-action: 方法[{method}]和[{oldMethod}]对应的action名称重复，都是[{actionName}]\n" +
  "nop.err.graphql.duplicate-directive-def: 指令定义已存在:{directiveName}\n" +
  "nop.err.graphql.duplicate-field-def: 对象[{objName}]中出现重复定义的字段[{fieldName}]\n" +
  "nop.err.graphql.duplicate-fragment-def: 片段定义已存在:{fragmentName}\n" +
  "nop.err.graphql.duplicate-obj-def: 对象定义已存在:{objName}\n" +
  "nop.err.graphql.duplicate-type-def: 类型定义已存在:{typeName}\n" +
  "nop.err.graphql.duplicated-loader: Loader名称不允许重复:{loaderName}\n" +
  "nop.err.graphql.empty-biz-obj-name: BizModel对象的bizObjName不允许为空:{class}\n" +
  "nop.err.graphql.exceed-max-directive-per-request: 当前请求的Directive个数超出限制，最多允许{maxCount}个\n" +
  "nop.err.graphql.field-complex-type-no-selection: 对象[{objName}]的字段[{fieldName}]不是简单类型，必须指定需要返回的字段集合\n" +
  "nop.err.graphql.field-empty-arg: 函数[{fieldName}]的参数[{argName}]不允许为空\n" +
  "nop.err.graphql.field-extend-type-mismatch: 对象[{objName}]扩展字段[{fieldName}]时指定的类型与原类型不匹配\n" +
  "nop.err.graphql.field-fetcher-already-set: 对象[{objName}]的字段[{fieldName}]已经指定fetcher，不允许再次设置\n" +
  "nop.err.graphql.field-fetcher-is-already-defined: 对象[{objName}]的字段[{fieldName}]存在多个加载器定义\n" +
  "nop.err.graphql.field-list-value-not-collection: 字段[{fieldName}]声明为列表类型，但fetcher返回值不是集合类型:{actualType}\n" +
  "nop.err.graphql.field-name-duplicated: GraphQL的字段名不允许重复:{fieldName},parent={parentName}\n" +
  "nop.err.graphql.field-no-type: 对象[{objName}]中出现的字段[{fieldName}]没有定义数据类型\n" +
  "nop.err.graphql.field-not-allow-selection: 对象[{objName}]中字段[{fieldName}]不是对象类型，不允许选择字段\n" +
  "nop.err.graphql.field-not-scalar: 对象[{objName}]的字段[{fieldName}]不是标量数据类型\n" +
  "nop.err.graphql.field-null-arg: 函数[{fieldName}]的参数[{argName}]不允许为空\n" +
  "nop.err.graphql.field-prop-id-conflict: 对象[{objType}]的字段[{fieldName}]的propId[{propId}]与已存在的propId冲突\n" +
  "nop.err.graphql.fragment-not-resolved: GraphQL片段尚未解析:{fragmentName}\n" +
  "nop.err.graphql.introspection-not-enabled: 没有开启GraphQL的introspection支持，不允许访问系统对象\n" +
  "nop.err.graphql.invalid-directive-location: '[{name}]不是合法的directive位置名称，参见GraphQLDirectiveLocation枚举类的定义'\n" +
  "nop.err.graphql.invalid-fragment: 非法的GraphQL片段:{fragmentName}\n" +
  "nop.err.graphql.invalid-fragment-selection-name: GraphQL片段选择器名称不合法:{fragmentName}\n" +
  "nop.err.graphql.invalid-operation-name: 操作名称格式不正确:{operationName}\n" +
  "nop.err.graphql.method-arg-type-not-obj-type: 函数[{methodName}]的参数[{argName}]的类型不是对象类型:{type}\n" +
  "nop.err.graphql.method-param-no-reflection-name-annotation: 方法[{methodName}]上的参数[{argName}]没有@Name注解，也不是引擎可以识别的内部参数\n" +
  "nop.err.graphql.mfa-required-not-allowed-for-public-access: 对象[{bizObjName}]的业务方法[{operationName}]标注了@MfaRequired，不允许与@Auth(publicAccess=true)同用（匿名方法无会话可验）\n" +
  "nop.err.graphql.mfa-required-not-allowed-on-biz-action: 对象[{bizObjName}]的业务方法[{operationName}]标注了@MfaRequired，不允许用于@BizAction方法（内部动作不经executor操作级MFA检查点，静默忽略等于fail-open；请改标@BizMutation/@BizQuery）\n" +
  "nop.err.graphql.mfa-required-not-allowed-on-biz-loader: 对象[{bizObjName}]的业务方法[{operationName}]标注了@MfaRequired，不允许用于@BizLoader方法（字段装载器无独立操作入口，静默忽略等于fail-open）\n" +
  "nop.err.graphql.mfa-required-not-allowed-on-subscription: 对象[{bizObjName}]的业务方法[{operationName}]标注了@MfaRequired，不允许用于subscription方法（订阅路径无请求-响应语义，静默绕过等于fail-open）\n" +
  "nop.err.graphql.missing-field-arg: 对象[{objName}]的属性[{fieldName}]要求必须传入参数[{argName}]\n" +
  "nop.err.graphql.multi-biz-file-for-biz-obj: 存在多个biz文件对应于同一个对象[{bizObjName}]:pathA={pathA},pathB={pathB}\n" +
  "nop.err.graphql.multi-class-has-same-biz-obj-name: 类[{class}]和[{otherClass}]标记了同样的对象名[{bizObjName}]\n" +
  "nop.err.graphql.multi-meta-file-for-biz-obj: 存在多个meta文件对应于同一个对象[{bizObjName}]:pathA={pathA},pathB={pathB}\n" +
  "nop.err.graphql.no-action-auth-checker: 操作权限验证已启用(enable-action-auth={enableActionAuth})但IActionAuthChecker\n" +
  "  bean缺席，require-auth-checker=true时禁止fail-open跳过权限检查\n" +
  "nop.err.graphql.not-allow-directive-at-location: GraphQL扩展[{directive}]不允许出现在位置[{location}]\n" +
  "nop.err.graphql.not-obj-type: '[{type}]不是对象类型，不支持字段选择'\n" +
  "nop.err.graphql.not-obj-type-for-field: 对象[{objType}]的属性[{fieldName}]的类型[{type}]未定义\n" +
  "nop.err.graphql.null-operation-fetcher: 操作[{fieldName}]没有配置fetcher\n" +
  "nop.err.graphql.null-request: GraphQL请求内容为空\n" +
  "nop.err.graphql.obj-field-type-mismatch-interface: 对象[{objName}]的字段[{fieldName}]类型[{type}]与接口[{interfaceName}]中定义的类型[{expectedType}]不匹配\n" +
  "nop.err.graphql.obj-missing-required-interface-field: 对象[{objName}]实现接口[{interfaceName}]时缺少必需字段[{fieldName}]\n" +
  "nop.err.graphql.only-allow-one-context-source-param: 方法[{methodName}]上最多只允许一个参数具有@ContextSource注解\n" +
  "nop.err.graphql.parse.empty-string: GraphQL查询语句为空\n" +
  "nop.err.graphql.parse.exceed-max-length: GraphQL查询语句过长，超过长度限制\n" +
  "nop.err.graphql.parse.invalid-arg-name: 参数名不合法：{name}\n" +
  "nop.err.graphql.parse.invalid-extend-syntax: 非法的extend语法，仅支持extend type\n" +
  "nop.err.graphql.parse.invalid-var-name: 变量名不合法:{name}\n" +
  "nop.err.graphql.parse.unexpected-char: 非法的字符\n" +
  "nop.err.graphql.parse.unsupported-inline-fragment: 不支持inline fragment语法(... on Type)，请使用命名fragment\n" +
  "nop.err.graphql.query.exceed-max-depth: GraphQL查询语句嵌套层次过多，超过最大深度限制。最大深度为{maxDepth}\n" +
  "nop.err.graphql.query.exceed-max-operation-count: GraphQL查询语句包含操作过多，超过最大操作个数限制。最大个数为{maxCount}\n" +
  "nop.err.graphql.query.no-operation: GraphQL查询语句不能为空，必须包含具体的操作\n" +
  "nop.err.graphql.sub-type-of-union-must-be-obj-type: Union类型的子类型必须是对象类型\n" +
  "nop.err.graphql.subscription.duplicate-operation: '重复的订阅操作: {operationId}'\n" +
  "nop.err.graphql.subscription.invalid-topic: '无效的订阅主题格式: {topic}'\n" +
  "nop.err.graphql.subscription.too-many: '活跃订阅数过多，无法注册: {operationId}'\n" +
  "nop.err.graphql.tcc-no-bound-context: 异步调用TCC事务函数时当前线程没有绑定IContext，无法附着TCC事务信息（事务ID[{txnId}]）。TCC调用必须从持有请求context的线程发起\n" +
  "nop.err.graphql.undefined-field: 对象[{objName}]上没有定义字段[{fieldName}]\n" +
  "nop.err.graphql.undefined-field-arg: 对象[{objName}]的属性[{fieldName}]没有定义参数[{argName}]\n" +
  "nop.err.graphql.undefined-object: 未定义的对象:{objName}\n" +
  "nop.err.graphql.undefined-operation: schema[{operationType}]中没有定义操作:{operationName}\n" +
  "nop.err.graphql.undefined-type: 未定义的类型:{typeName}\n" +
  "nop.err.graphql.unexpected-operation-type: 操作[{operationName}]的类型[{operationType}]不是期望类型[{expectedOperationType}]\n" +
  "nop.err.graphql.unknown-arg-for-directive: directive[{directive}]的参数[{argName}]未定义\n" +
  "nop.err.graphql.unknown-builtin-type: 不支持的系统对象类型：{typeName}\n" +
  "nop.err.graphql.unknown-cancel-method: 对象[{bizObjName}]的业务方法[{operationName}]上定义的tryMethod[{cancelMethod}]不存在\n" +
  "nop.err.graphql.unknown-dict: 没有定义字典:{dictName}\n" +
  "nop.err.graphql.unknown-dict-value-prop: 对象[{objName}]的属性[{propName}]上指定的[{valueProp}]字段未定义\n" +
  "nop.err.graphql.unknown-directive: GraphQL扩展未定义\n" +
  "nop.err.graphql.unknown-fragment: 未定义的GraphQL片段:{fragmentName}\n" +
  "nop.err.graphql.unknown-fragment-selection: 对象元数据中没有定义名称为[{fragmentName}]的片段选择器\n" +
  "nop.err.graphql.unknown-loader: 未定义的Loader:{loaderName}\n" +
  "nop.err.graphql.unknown-obj-type: 未定义的GraphQL类型:{type}\n" +
  "nop.err.graphql.unknown-operation: 未知的请求:{operationName}\n" +
  "nop.err.graphql.unknown-operation-arg: 操作[{operationName}]没有定义参数[{argName}],允许的参数为:{allowedNames}\n" +
  "nop.err.graphql.unknown-try-method: 对象[{bizObjName}]的业务方法[{operationName}]上定义的tryMethod[{tryMethod}]不存在\n" +
  "nop.err.graphql.unknown-var: 未定义的变量:{varName}\n" +
  "nop.err.graphql.unsupported-ast: 目前不支持的语法节点：{astNode}\n" +
  "nop.err.http.connect-fail: 无法建立http连接\n" +
  "nop.err.http.download-checksum-mismatch: 下载内容校验失败:algorithm={algorithm}\n" +
  "nop.err.http.download-no-checksum: 要求校验下载内容但没有可用的校验来源\n" +
  "nop.err.http.init-ssl-fail: 初始化SSL失败\n" +
  "nop.err.http.response-error: http响应错误:httpStatus={httpStatus}\n" +
  "nop.err.http.response-format-not-expected: 返回的内容格式不符合预期\n" +
  "nop.err.http.response-text-not-json: 返回的内容不是JSON格式\n" +
  "nop.err.http.sse-demand-timeout: SSE subscriber demand wait exceeded the stall budget\n" +
  "  (timeout={timeout} ms); subscription terminated\n" +
  "nop.err.http.timeout: http请求超时\n" +
  "nop.err.http.upload-input-file: 读取上传文件失败\n" +
  "nop.err.imp.duplicate-sheet-alias: 发现重复的表单别名：别名'{alias}'同时被表单'{oldName}'和'{newName}'使用\n" +
  "nop.err.integration.credential-field-convert-failed: 凭证字段值类型转换失败:{credentialId},字段:{fieldName}\n" +
  "nop.err.integration.credential-field-required: 凭证必填字段缺失或为空:{credentialId},字段:{fieldName}\n" +
  "nop.err.integration.credential-provider-not-configured: credentialId 已配置但 ICredentialProvider\n" +
  "  未装配（部署不一致，fail-closed 拒绝回退静态值）:{credentialId}\n" +
  "nop.err.integration.credential-resolve-failed: 凭证解析失败（fail-closed，不回退静态值）:{credentialId}\n" +
  "nop.err.integration.credential-type-mismatch: 凭证类型与当前渠道不匹配（typeName 不在渠道允许集）:{credentialId},实际类型:{typeName},允许集:{expectedTypeNames}\n" +
  "nop.err.integration.send-sms-fail: 发送短信失败，号码:{mobile},错误码:{errorCode},消息:{msg}\n" +
  "nop.err.ioc..invalid-bean-config-value: bean[{beanName}]的配置值[{value}]格式不正确\n" +
  "nop.err.ioc.alias-conflict: bean的别名[{name}]已经被使用，无法重复定义:locA={locA},locB={locB}\n" +
  "nop.err.ioc.aop-bean-no-bean-class: bean[{beanName}]设置了ioc:aop=true或者ioc:interceptor，则它必须具有class属性\n" +
  "nop.err.ioc.aop-class-no-constructor: bean[{beanName}]对应的AOP代理类没有参数个数为{argCount}的构造函数\n" +
  "nop.err.ioc.bean-aop-proxy-not-generated: bean[{beanName}]指定了interceptor，但没有生成对应的Aop代理类\n" +
  "nop.err.ioc.bean-creation-circular-wait: 'Cross-thread creation wait for bean [{beanName}]\n" +
  "  forms a cycle: {waitChain}'\n" +
  "nop.err.ioc.bean-creation-wait-timeout: 'Timeout waiting for bean [{beanName}] creation\n" +
  "  (configure nop.ioc.bean-init.wait-timeout to adjust): {waitChain}'\n" +
  "nop.err.ioc.bean-depend-on-high-order-bean: bean[{beanName}]依赖的bean[{depend}]的优先级比自身的优先级高\n" +
  "nop.err.ioc.bean-depends-graph-contains-loop: bean依赖关系不允许包含循环依赖。如果确实存在，可以在必要的地方配置节点上标注ioc:ignore-depends\n" +
  "nop.err.ioc.bean-init-circular-wait: 'Cross-thread init wait for bean [{beanName}]\n" +
  "  forms a cycle: {waitChain}'\n" +
  "nop.err.ioc.bean-init-self-wait: bean[{beanName}]初始化过程中发生循环等待：当前线程正在等待自身的初始化阶段完成（同一线程重入或创建线程等待属性赋值）\n" +
  "nop.err.ioc.bean-init-wait-timeout: 'Timeout waiting for bean [{beanName}] initialization\n" +
  "  (configure nop.ioc.bean-init.wait-timeout to adjust): createThread={createThread},\n" +
  "  initThread={initThread}, chain={waitChain}'\n" +
  "nop.err.ioc.bean-order-constraint-violated: bean[{beanName}]的ioc:before/ioc:after顺序约束不能满足：目标bean[{depend}]的拓扑顺序违反声明\n" +
  "nop.err.ioc.bean-scope-already-closed: scope[{beanScope}]已经被关闭\n" +
  "nop.err.ioc.class-no-field: 静态字段[{staticField}]配置不正确，类[className]上不存在字段[{fieldName}]\n" +
  "nop.err.ioc.class-not-annotation: bean[{beanName}]的pointcut配置中用到的类[{className}]不是注解类型\n" +
  "nop.err.ioc.class-not-found: 类[{className}]未找到\n" +
  "nop.err.ioc.container-already-started: 依赖注入容器[{containerId}]已经启动，不允许再次调用start方法\n" +
  "nop.err.ioc.container-not-initialized: IoC容器尚未初始化\n" +
  "nop.err.ioc.container-not-started: bean容器[{containerId}]没有启动，无法访问其中定义的bean\n" +
  "nop.err.ioc.duplicate-bean-definition: bean的名称[{beanName}]与已有的bean的名称或者别名重名，不允许重复定义:locA={locA},locB={locB}\n" +
  "nop.err.ioc.empty-class-name: bean[{beanName}]的class属性必须不为空\n" +
  "nop.err.ioc.empty-config-var: 配置[{configVars}]的值为空\n" +
  "nop.err.ioc.factory-bean-must-be-used-with-factory-method: factory-bean属性必须和factory-method属性一起使用\n" +
  "nop.err.ioc.interceptor-bean-no-pointcut: bean[{interceptorName}]没有配置pointcut，不能作为interceptor使用\n" +
  "nop.err.ioc.invalid-bind-expr: 未定义的表达式[{expr}]类型\n" +
  "nop.err.ioc.invalid-constructor-arg-index: 构造函数的参数顺序不正确\n" +
  "nop.err.ioc.invalid-prop-value-type: bean[{beanName}]的属性[{propName}]的值类型[{value}]不被支持\n" +
  "nop.err.ioc.invalid-static-field: 静态字段[{staticField}]的格式不正确\n" +
  "nop.err.ioc.load-aop-class-fail: 加载代理类[{className}]失败\n" +
  "nop.err.ioc.load-class-fail-for-bean: bean[{beanName}]初始化需要使用的类[{className}]装载失败\n" +
  "nop.err.ioc.missing-constructor: id为[{beanName}]的bean缺少参数个数为{paramCount}的构造函数\n" +
  "nop.err.ioc.multiple-bean-with-type: 存在多个bean的类型都是[{beanType}]\n" +
  "nop.err.ioc.multiple-bean-with-type-when-for-prop: bean[{beanName}]的属性[{propName}]需要类型为[{beanType}]的bean，存在多个bean满足要求\n" +
  "nop.err.ioc.multiple-primary-bean: bean[{beanName}]的属性[{propName}]需要类型为[{beanType}]的bean，多个bean都标注了primary，出现冲突\n" +
  "nop.err.ioc.no-config-with-prefix: 没有以[{configPrefix}]为前缀的配置项\n" +
  "nop.err.ioc.not-allow-bean-id-type: bean[{beanName}]为嵌入声明，不允许设置ioc:type=@bean:id\n" +
  "nop.err.ioc.not-allow-both-delay-method-and-bean-method: bean[{beanName}]的定义不允许同时指定bean-method和delay-method属性\n" +
  "nop.err.ioc.not-allow-both-factory-method-and-bean-method: bean[{beanName}]的定义不允许同时指定bean-method和factory-method属性\n" +
  "nop.err.ioc.not-find-bean-with-type: bean[{beanName}]的属性[{propName}]需要类型为[{beanType}]的bean，未找到已注册的bean\n" +
  "nop.err.ioc.not-producer-bean: 不是工厂对象，不支持&语法\n" +
  "nop.err.ioc.parent-ref-contains-loop: bean[{beanName}]的parent属性[{parent}]引用包含循环引用\n" +
  "nop.err.ioc.producer-bean-not-inited: bean[{beanName}]尚未完成初始化，无法访问\n" +
  "nop.err.ioc.proxy-bean-class-not-invocation-handler: 标记了ioc:proxy=true的bean必须实现InvocationHandler接口，而bean[{beanName}]的类型是[{beanClass}],不满足要求\n" +
  "nop.err.ioc.proxy-bean-type-not-interface: bean[{beanName}]标记了ioc:proxy=true，则必须设置ioc:type为接口类型\n" +
  "nop.err.ioc.ref-factory-bean-no-bean-type: 引用的factoryBean[{beanRef}]没有确定的beanType\n" +
  "nop.err.ioc.scope-already-exists: scope[{scope}]已经存在\n" +
  "nop.err.ioc.scope-not-opened: scope[{scope}]没有打开，不能访问其中的bean\n" +
  "nop.err.ioc.start-join-timeout: Timeout waiting for concurrent startup of IoC container\n" +
  "  [{containerId}] to finish. The startup graph is permanently pending or a startup\n" +
  "  failure was not propagated. Configure nop.ioc.app-beans-container.start-join-timeout\n" +
  "  to adjust the bound\n" +
  "nop.err.ioc.unknown-bean-method: 类[{className}]上没有定义方法[{methodName}]\n" +
  "nop.err.ioc.unknown-bean-prop: id为[{beanName}]的bean没有定义属性[{propName}]\n" +
  "nop.err.ioc.unknown-bean-ref: 引用名[{beanRef}]没有指向已定义的bean\n" +
  "nop.err.ioc.unknown-concrete-bean-ref: 引用名[{beanRef}]没有指向已定义的具体的bean\n" +
  "nop.err.ioc.unknown-depend-ref: '[{beanName}]的依赖[{depend}]没有指向已定义的bean'\n" +
  "nop.err.ioc.unknown-parent-ref: bean[{beanName}]的parent属性值[{parent}]没有指向已定义的bean\n" +
  "nop.err.ioc.unresolved-alias: alias[{alias}]对应的bean[{beanName}]未定义\n" +
  "nop.err.javac.compile-fail: Java编译失败:{detail}\n" +
  "nop.err.javac.compiler-not-acquired: 编译器尚未acquire或已release，无法释放\n" +
  "nop.err.javac.invalid-class-name: 非法的Java类名:{className}\n" +
  "nop.err.javac.invalid-encoding: 不支持的源码编码:{encoding}\n" +
  "nop.err.javac.invalid-option-value: 非法的编译选项取值:{option}={value}\n" +
  "nop.err.javac.invalid-output-dir: 非法的编译输出目录:{path}\n" +
  "nop.err.javac.not-support-transform-to-xlang-ast-fail: 不支持转换到XLang AST语法树节点\n" +
  "nop.err.javac.parse-fail: 解析java文件失败\n" +
  "nop.err.javac.source-not-decodable: 源文件无法按指定编码解码:{sourceFile},encoding={encoding}\n" +
  "nop.err.javaparser.parse-failed: Java解析失败:{parseResult}\n" +
  "nop.err.json.unknown-bind-expr-type: 未知的绑定表达式类型:{type}\n" +
  "nop.err.json.unknown-value-pattern-type: 未知的模式类型:{type}\n" +
  "nop.err.jsonrpc.exceed-max-command-count: JsonRpc单次请求包含的命令过多，超过最大个数限制。最大个数为{maxCount}\n" +
  "nop.err.lang.decode.invalid-message: 消息格式不正确，无法解码\n" +
  "nop.err.layout.invalid-line: 行描述不符合要求\n" +
  "nop.err.layout.unknown-layer-number: 最多只支持#####五层结构\n" +
  "nop.err.log.configurator-not-initialized: LOG提供者没有初始化\n" +
  "nop.err.markdown.invalid-name-value-line: 不是name:value这种格式\n" +
  "nop.err.markdown.missing-section: 'Markdown文本中缺少要求的段落: {title}'\n" +
  "nop.err.markdown.no-section: Markdown文本为空\n" +
  "nop.err.markdown.not-all-child-ordered: 不是所有子节点都是有序节点\n" +
  "nop.err.markdown.not-all-child-section-ordered: 不是所有子项目都是有序节点\n" +
  "nop.err.markdown.pos-list-size-not-match: '位置区间列表与替换值列表的个数不匹配: expected={expectedCount},actual={actualCount}'\n" +
  "nop.err.markdown.section-not-defined-in-tpl: 'Markdown文本中定义的段落在模板中未定义: {title}'\n" +
  "nop.err.match.assert-op-match-fail: 匹配[{jsonPath}]处的值[{value}]不满足匹配条件:filterOp={filterOp}\n" +
  "nop.err.match.between-check-fail: '[{jsonPath}]对应的值[{value}]不在有效的区间范围内：filterOp={filterOp},min={min},max={max}'\n" +
  "nop.err.match.check-match-fail: 匹配[{jsonPath}]处的值[{value}]不满足匹配条件\n" +
  "nop.err.match.compare-op-match-fail: 匹配[{jsonPath}]处的值[{value}]不满足匹配条件:filterOp={filterOp},pattern={pattern}\n" +
  "nop.err.match.config-options-not-map: 配置对象必须是Map类型或者可以被解析为Map的JSON文本\n" +
  "nop.err.match.expr-match-fail: '匹配[{jsonPath}]处的值[{value}]不满足匹配条件: expected={expected}'\n" +
  "nop.err.match.field-not-exists: '[{jsonPath}]对应的字段在数据中不存在'\n" +
  "nop.err.match.field-not-list: '[{jsonPath}]对应的值不是列表类型'\n" +
  "nop.err.match.field-not-object: '[{jsonPath}]对应的值不是对象类型'\n" +
  "nop.err.match.field-value-not-expected: '[{jsonPath}]对应的值与期望值不匹配:value={value},expected={expected}'\n" +
  "nop.err.match.field-value-not-null: '[{jsonPath}]对应的值应该为空，但实际为[{value}]'\n" +
  "nop.err.match.invalid-range-expr: 非法的区间表达式，应该是min,max这种形式\n" +
  "nop.err.match.invalid-var-name: 变量名[{varName}]格式不合法\n" +
  "nop.err.match.list-size-not-match: '[{jsonPath}]对应的列表的大小为{size},不是期待的值：{expected}'\n" +
  "nop.err.match.not-equals-var-value: '[{jsonPath}]对应的值[{value}]与变量[{varName}]的值[{varValue}]不匹配'\n" +
  "nop.err.match.null-pattern-prop: 匹配模式[{patternName}]的属性[{name}]为空\n" +
  "nop.err.match.object-is-null: '[{jsonPath}]对应的值不应为空'\n" +
  "nop.err.match.unknown-pattern: 未定义的模式匹配：{patternName}\n" +
  "nop.err.ooxml.docx.gen-block-type-unknown: 'Unknown block type cannot be generated\n" +
  "  to docx: {blockType}'\n" +
  "nop.err.ooxml.docx.gen-image-invalid: 'Image or relationship cannot be generated to\n" +
  "  docx: {reason}, target={targetId}'\n" +
  "nop.err.ooxml.docx.gen-list-num-id-missing: 'List block has no numId and cannot be\n" +
  "  generated to docx: {targetId}'\n" +
  "nop.err.ooxml.docx.gen-run-type-unknown: 'Unknown inline run type cannot be generated\n" +
  "  to docx: {blockType}'\n" +
  "nop.err.ooxml.docx.gen-title-level-invalid: 'Title block has no style id and its titleLevel\n" +
  "  is not within 1..9: {targetId}'\n" +
  "nop.err.ooxml.docx.parse-package-invalid: docx包损坏或不是有效的zip文件:{partPath}\n" +
  "nop.err.ooxml.docx.parse-part-missing: docx包缺少必需的部件:{partPath}\n" +
  "nop.err.ooxml.docx.parse-reserved-style-id: Style id [{styleId}] uses the reserved\n" +
  "  '__' prefix for inline cell styles\n" +
  "nop.err.ooxml.docx.parse-xml-invalid: docx部件XML结构损坏，无法解析:{partPath}\n" +
  "nop.err.ooxml.docx.xpl-begin-end-not-match: 通过超链接标注的xpl标签[{tagName}]的起始部分和结束部分[{endTagName}]不匹配:{label}\n" +
  "nop.err.ooxml.docx.xpl-begin-no-end: 通过超链接标注的xpl标签[{tagName}]没有结束部分:{label}\n" +
  "nop.err.ooxml.docx.xpl-end-no-begin: 通过超链接标注的xpl标签[{tagName}]没有起始部分:{label}\n" +
  "nop.err.ooxml.file-path-no-ext: 文件必须具有扩展名:{path}\n" +
  "nop.err.ooxml.invalid-format: 文件格式不正确，解析失败\n" +
  "nop.err.ooxml.invalid-part-path: 非法的包内部件路径:{path}\n" +
  "nop.err.ooxml.lib-namespace-conflict-with-internal-namespace: 标签库[{libPath}]的namespace[{namespace}]与内置的名字空间冲突，以下名字空间已被占用:{nsList}\n" +
  "nop.err.ooxml.link-source-not-xml: 超链接的内容不是XML格式:source={source},label={label}\n" +
  "nop.err.ooxml.unsupported-content-type: 不支持的文件类型:{path}\n" +
  "nop.err.orm.add-null-element-to-collection: 集合元素不允许为null\n" +
  "nop.err.orm.alias-must-ref-to-column-or-reference: 别名[{propName}]必须引用对象模型[{entityName}]中的列或者关联对象\n" +
  "nop.err.orm.batch-flush-aborted: 批量动作队列执行失败，后续动作未被提交\n" +
  "nop.err.orm.bean-not-prototype-scope: Bean的scope必须是prototype:{scope}\n" +
  "nop.err.orm.collection-element-not-allow-multiple-owner: 需要先把[{ownerProp}]属性设置为null，然后才能加入到[{collectionName}]集合中\n" +
  "nop.err.orm.collection-is-readonly: 只读集合不允许被修改:collectionName={collectionName},owner={owner}\n" +
  "nop.err.orm.collection-not-allow-null: 对象[{entityName}]的集合属性[{propName}]不允许为null\n" +
  "nop.err.orm.collection-not-in-session: 集合对象不属于当前session:collectionName={entityName},owner={owner}\n" +
  "nop.err.orm.compute-prop-arg-missing: 实体[{entityName}]的计算属性[{propName}]缺少必需参数[{argName}]\n" +
  "nop.err.orm.copy-entity-prop-not-collection: 值的类型是[{propClass}]，不能复制到实体的集合属性[{propName}]上\n" +
  "nop.err.orm.cursor-order-by-not-column: 游标分页的排序字段[{propName}]不是实体[{entityName}]的简单列属性，无法生成游标条件\n" +
  "nop.err.orm.cursor-sort-value-null: 游标分页的排序字段[{propName}]在游标实体上的值为null，无法比较\n" +
  "nop.err.orm.dao.entity-name-not-for-dao: '[{entityName}]不是OrmEntityDao所管理的对象类[{daoEntityName}]'\n" +
  "nop.err.orm.dao.prop-not-to-one-relation: 实体上的[{entityName}]的属性[{propName}]不是对象引用\n" +
  "nop.err.orm.dao.query-example-prop-not-inited: 没有设置查询条件，不允许执行查询\n" +
  "nop.err.orm.dao.update-entity-no-current-session: 更新实体时上下文环境必须存在已经打开的OrmSession\n" +
  "nop.err.orm.dao.update-entity-not-managed: 只有从数据库中成功加载的对象才能调用更新操作。新建的实体只能调用save或者saveOrUpdate，不能调用update。\n" +
  "nop.err.orm.dim-fields-mismatch: '{sourceName}和{subSourceName}的维度字段的个数不匹配'\n" +
  "nop.err.orm.dirty-entity-set-not-allow-change-tenant: 集合[{collectionName}]中存在未提交的修改，不允许切换到其他租户访问：oldTenant={tenantId},currentTenant={currentTenant}\n" +
  "nop.err.orm.duplicate-short-entity-name: 实体名[{entityName}]和实体名[{otherEntityName}]的短名字重复\n" +
  "nop.err.orm.enc-column-not-searchable: 加密列[{entityName}.{propName}]不支持该检索谓词[{reason}]，只支持等值(=/!=)/IN/LIKE(不含escape)改写到辅助列；范围比较、ORDER\n" +
  "  BY、GROUP BY、JOIN ON 等涉及加密列一律拒绝（避免全表解密扫描）\n" +
  "nop.err.orm.enc-helper-column-readonly: 加密辅助列[{propName}]由框架自动维护，不允许业务代码直接赋值\n" +
  "nop.err.orm.entity-already-exists: 实体对象[{entityName}:{entityId}]已存在，不允许插入重复的记录\n" +
  "nop.err.orm.entity-id-not-set: 实体的主键字段[{propName}]没有被设置，而且主键字段上没有seq标签，无法自动生成\n" +
  "nop.err.orm.entity-is-readonly: 只读对象不允许被修改:{entity}\n" +
  "nop.err.orm.entity-no-content-prop: 实体模型[{entityName}]没有定义标记为content的字段\n" +
  "nop.err.orm.entity-no-id-prop: 对象[{entityName}]没有定义主键属性，不支持根据id加载\n" +
  "nop.err.orm.entity-not-detached: 执行attache函数之前，实体对象[{entityName}]已经先从原先的session中evict\n" +
  "nop.err.orm.entity-not-in-session: '对象不属于当前session: entityName={entityName},id={entityId}'\n" +
  "nop.err.orm.entity-pk-nop-prop: 实体的复合主键不包含属性[{propName}]\n" +
  "nop.err.orm.entity-prop-id-not-match-def-in-model: 实体[{entityName}]中的属性编号顺序与模型中的定义顺序不一致：编号为[{propId}]的属性在实体中对应属性[{entityPropName}],在模型中对应属性[{propName}]。可能需要重新生成代码。\n" +
  "nop.err.orm.entity-prop-is-dirty: 实体[{entityName}]的属性[{propName}]已经被修改，不允许重新加载\n" +
  "nop.err.orm.entity-prop-not-allow-set: 实体对象[{entityName}:{entityId}]的属性[{propName}]不支持set方法\n" +
  "nop.err.orm.entity-prop-not-ref-collection: 对象[{entityName}]的属性[{propName}]不是集合属性\n" +
  "nop.err.orm.entity-prop-not-ref-entity: 对象[{entityName}]的属性[{propName}]不是对象引用\n" +
  "nop.err.orm.entity-prop-not-updatable: 实体对象[{entityName}]的属性[{propName}]不支持修改\n" +
  "nop.err.orm.entity-prop-type-conversion-fail: 类型转换失败。实体[{entityName}]的属性[{propName}]的类型为[{targetType}],而值[{value}]的类型为[{srcType}]\n" +
  "nop.err.orm.entity-rev-ver-is-less-than-his-ver: 实体对象[{entityName}:{entityId}]的新版本号{revVer}必须大于历史版本号{revBeginVer}\n" +
  "nop.err.orm.entity-set-element-not-kv-table: 集合[{collectionName}]的元素不是IOrmKeyValueTable类型，不支持设置动态属性\n" +
  "nop.err.orm.entity-set-no-key-prop: 集合对象[{collectionName}]没有定义keyProp，不支持作为扩展属性访问\n" +
  "nop.err.orm.entity-unknown-prop: 实体对象[{entityName}:{entityId}]不支持属性[{propName}]\n" +
  "nop.err.orm.entity-version-changed: 实体对象[{entityName}:{entityId}]上的乐观锁版本发生了改变:{oldVersion}=>{version}\n" +
  "nop.err.orm.entity.already-has-entity-model: 实体的元数据对象已经初始化，不允许再次设置\n" +
  "nop.err.orm.entity.no-entity-name: 动态实体的实体类型无法确定\n" +
  "nop.err.orm.entity.null-entity-model: 实体的元数据对象没有初始化\n" +
  "nop.err.orm.entity.prop-change-not-allow-dirty: 已经被修改的字段不允许执行差量更新\n" +
  "nop.err.orm.flush-loop-count-exceed-limit: flush循环的执行次数超过最大限制\n" +
  "nop.err.orm.invalid-composite-pk-part: 对象[{entityName}]的复合主键[{entityId}]的组成部分[{value}]不是期待的数据类型[{targetType}]\n" +
  "nop.err.orm.invalid-composite-pk-part-count: 对象[{entityName}]的复合主键[{entityId}]应该由{count}个部分组成\n" +
  "nop.err.orm.invalid-dao-path: 非法的DAO资源路径:[{path}]\n" +
  "nop.err.orm.invalid-entity-id: 实体对象[{entityName}]的ID[{entityId}]类型不正确\n" +
  "nop.err.orm.invalid-entity-name: 非法的对象名:{entityName}\n" +
  "nop.err.orm.invalid-field-name: 非法的字段名称:{fieldName}\n" +
  "nop.err.orm.invalid-func-name: 非法的函数名:{funcName}\n" +
  "nop.err.orm.invalid-owner-name: 非法的owner名称:{owner}\n" +
  "nop.err.orm.invalid-prop-id: 实体对象[{entityName}:{entityId}]的propId必须在1和{propIdBound}之间:{propId}\n" +
  "nop.err.orm.lock-entity-fail: 锁定对象[{entityName}:{entityId}]失败\n" +
  "nop.err.orm.lock-entity-must-not-be-dirty: 必须先锁定对象然后才能修改，不允许锁定已经被修改的对象\n" +
  "nop.err.orm.lock-must-run-in-txn: lock语句必须在事务中执行\n" +
  "nop.err.orm.mandatory-prop-is-null: 实体对象[{entityName}:{entityId}]的非空属性[{propName}]为null\n" +
  "nop.err.orm.migration-write-gate-closed: 数据搬迁写停止关已关闭(nop.orm.migration.write-gate=closed)，禁止DML提交：entity={entityName},operation={operation}。读路径不受影响\n" +
  "nop.err.orm.missing-tenant-id: 实体对象[{entityName}:{entityId}]没有设置租户属性[{propName}]\n" +
  "nop.err.orm.missing-tenant-id-in-context: 访问实体对象[{entityName}:{entityId}]时上下文环境中没有设置租户\n" +
  "nop.err.orm.model-already-closed: 'orm model already closed: cannot create session'\n" +
  "nop.err.orm.model.col-data-type-not-match-domain-definition: 实体[{entityName}]上的列[{colName}]的数据类型定义[{dataType}]与数据域上的类型定义[domainDataType]不一致\n" +
  "nop.err.orm.model.col-no-std-sql-type: 实体[{entityName}]上的列[{colName}]上没有设置sql数据类型也没有指定数据域\n" +
  "nop.err.orm.model.compute-prop-no-getter: 实体[{entityName}]的计算属性[{propName}]没有定义getter，不支持获取值\n" +
  "nop.err.orm.model.compute-prop-no-setter: 实体[{entityName}]的计算属性[{propName}]没有定义setter，不支持设置值\n" +
  "nop.err.orm.model.duplicate-col-code: 对象模型[{entityName}]的列[{propName}]和[{otherPropName}]的代码都是[{colCode}]\n" +
  "nop.err.orm.model.duplicate-entity-short-name: 实体[{entityName}]的短名称和实体[{otherEntityName}]的短名称冲突\n" +
  "nop.err.orm.model.duplicate-prop: 对象模型[{entityName}]的属性[{propName}]重复\n" +
  "nop.err.orm.model.duplicate-prop-id: 对象模型[{entityName}]的列[{propName}]和[{otherPropName}]的编号都是[{propId}]\n" +
  "nop.err.orm.model.enc-assisted-not-enc: 对象模型[{entityName}]的列[{propName}]声明了加密辅助列引用，但未标记enc标签\n" +
  "nop.err.orm.model.enc-helper-chained: 对象模型[{entityName}]的加密辅助列[{colName}]不允许再声明加密辅助列引用\n" +
  "nop.err.orm.model.enc-helper-duplicate: 对象模型[{entityName}]的加密辅助列[{colName}]被多个加密主列引用\n" +
  "nop.err.orm.model.enc-helper-not-varchar: 对象模型[{entityName}]的加密辅助列[{colName}]必须为VARCHAR类型\n" +
  "nop.err.orm.model.enc-helper-primary-key: 对象模型[{entityName}]的加密辅助列[{colName}]不允许为主键列\n" +
  "nop.err.orm.model.enc-helper-tag-mismatch: 对象模型[{entityName}]的列[{colName}]被加密主列引用为辅助列，但缺少对应的角色标签[{tag}]\n" +
  "nop.err.orm.model.enc-helper-tag-orphan: 对象模型[{entityName}]的列[{colName}]标记了角色标签[{tag}]，但未被任何加密主列引用\n" +
  "nop.err.orm.model.enc-helper-unknown-column: 对象模型[{entityName}]的加密辅助列引用指向不存在的列[{colName}]\n" +
  "nop.err.orm.model.entity-model-no-pk: 对象模型[{entityName}]没有定义主键\n" +
  "nop.err.orm.model.entity-name-conflicted: 实体名称不能重复:{entityName}\n" +
  "nop.err.orm.model.invalid-column-domain: 实体[{entityName}]上的列[{colName}]上设置的数据域[{domain}]未在模型中定义\n" +
  "nop.err.orm.model.invalid-prop-id: 对象模型[{entityName}]的列[{propName}]的编号必须大于0，小于2000\n" +
  "nop.err.orm.model.invalid-prop-name: 实体[{entityName}]的属性名称[{propName}]格式不正确\n" +
  "nop.err.orm.model.invalid-sql-type: SQL数据类型格式不正确\n" +
  "nop.err.orm.model.join-column-count-less-than-pk-column-count: 实体[{entityName}]的关联引用属性[{propName}]的关联条件个数小于关联实体主键字段的个数，只支持主外键关联\n" +
  "nop.err.orm.model.join-columns-not-match-pk: 实体[{entityName}]的关联引用属性[{propName}]的关联条件没有与关联实体[{refEntityName}]的主键字段[{colName}]一一对应，只支持主外键关联\n" +
  "nop.err.orm.model.multiple-label-prop: 实体[{entityName}]上存在多个字段被标记为文本名称字段:{propName},{otherPropName}\n" +
  "nop.err.orm.model.multiple-state-prop: 实体[{entityName}]上存在多个字段被标记为状态字段:{propName},{otherPropName}\n" +
  "nop.err.orm.model.multiple-version-prop: 实体[{entityName}]上存在多个字段被标记为乐观锁字段:{propName},{otherPropName}\n" +
  "nop.err.orm.model.no-col-with-tag: 实体[{entityName}]中没有定义具有标签[{tag}]的列\n" +
  "nop.err.orm.model.ref-depends-contains-loop: 对象模型的依赖关系不能包含循环依赖\n" +
  "nop.err.orm.model.ref-entity-no-prop: 引用对象[{refEntityName}]上未定义属性[{propName}]\n" +
  "nop.err.orm.model.ref-entity-prop-not-primary-key: 关联引用的属性[{propName}]不是引用对象[{refEntityName}]的主键，只支持主外键关联\n" +
  "nop.err.orm.model.ref-join-must-be-on-columns-or-id: 关联属性[{refName}]的关联条件必须定义在数据列或者主键属性上\n" +
  "nop.err.orm.model.ref-join-no-condition: 对象[{entityName}]上的关联属性[{refName}]的关联条件为空\n" +
  "nop.err.orm.model.ref-prop-not-column: 实体[{entityName}]的关联属性[{propName}]不是数据库中的列，只支持主外键关联\n" +
  "nop.err.orm.model.ref-unknown-entity: 对象模型[{entityName}]的属性[{refName}]引用了未知的对象[{refEntityName}]\n" +
  "nop.err.orm.model.relation-join-is-empty: 对象[{entityName}]的属性[{refName}]所对应的关联条件为空\n" +
  "nop.err.orm.model.unknown-collection-name: 未定义的对象集合:{collectionName}\n" +
  "nop.err.orm.model.unknown-column: 实体[{entityName}]上没有定义列[{colName}]，注意这里是Java属性名而不是数据库字段名\n" +
  "nop.err.orm.model.unknown-column-code: 实体[{entityName}]上没有代码为[{colCode}]的列\n" +
  "nop.err.orm.model.unknown-column-prop-id: 实体[{entityName}]上没有定义编号为[{propId}]的列\n" +
  "nop.err.orm.model.unknown-component-prop: 组件对象[{componentClass}]上没有定义属性[{propName}]\n" +
  "nop.err.orm.model.unknown-entity-model-for-table: 没有定义实体模型对应于数据库表:{tableName}\n" +
  "nop.err.orm.model.unknown-entity-name: 未定义的对象名:{entityName}\n" +
  "nop.err.orm.model.unknown-prop: 实体[{entityName}]上没有定义属性[{propName}]\n" +
  "nop.err.orm.model.unknown-prop-id: 实体[{entityName}]上没有定义编号为[{propId}]的列\n" +
  "nop.err.orm.no-permission-for-sql: 没有访问权限\n" +
  "nop.err.orm.nop-update-time-col: 实体[{entityName}]没有定义修改时间字段\n" +
  "nop.err.orm.not-allow-process-entity-in-other-tenant: 不允许访问其他租户中的数据\n" +
  "nop.err.orm.not-current-revision: 实体对象[{entityName}:{entityId}]的版本[{revEndVer}]不是最新版本\n" +
  "nop.err.orm.not-in-session: 上下文环境中没有打开的ORM会话\n" +
  "nop.err.orm.not-singleton-set: 集合[{collectionName}]中的元素个数不是1，不是单例集合\n" +
  "nop.err.orm.not-support-compute: 对象[{entityName}:{entityId}]不支持计算属性[{propName}]\n" +
  "nop.err.orm.not-support-multiple-query-space-in-one-sql: 一条SQL语句只允许访问一个数据源:sql={sql},querySpace={querySpace}\n" +
  "nop.err.orm.null-binder-for-column: 对象[{entityName}]的列[{colName}]的类型为[{sqlType}],没有找到对应的数据绑定接口\n" +
  "nop.err.orm.nulls-order-not-supported: 当前方言无法表达请求的排序空序\n" +
  "nop.err.orm.prop-id-is-reserved: 对象模型[{entityName}]的属性名不能为id，id为系统保留名称\n" +
  "nop.err.orm.query-duplicate-field-label: 查询结果中字段名[{label}]重复（主表和子表字段会写入同一个结果map），请为其中一个字段设置alias\n" +
  "nop.err.orm.query-invalid-join: 不支持的join类型\n" +
  "nop.err.orm.query-no-dim-fields: 查询对象没有指定dimFields属性\n" +
  "nop.err.orm.query-not-allow-group-by: 查询列表中包含关联子表字段时不支持group by\n" +
  "nop.err.orm.query-timeout: 执行查询超时\n" +
  "nop.err.orm.query-unsupported-field-attr: MDX查询不支持字段属性[{attr}]，该属性会被静默忽略\n" +
  "nop.err.orm.read-only-session-not-allow-update: 只读的session不支持修改操作\n" +
  "nop.err.orm.save-entity-not-transient: 当前实体状态为[{status}]，不允许保存。只有处于TRANSIENT状态的实体才允许保存\n" +
  "nop.err.orm.save-entity-replace-existing-entity: session中已经存在类型为[{entityName}]，主键为[{entityId}]的实体，不允许插入主键相同的实体\n" +
  "nop.err.orm.schema-owner-conflict: schema演进路径owner冲突：owner={owner}，冲突的开关={conflictKeys}，各开关实际值={configValues}。同一querySpace只允许一个schema\n" +
  "  owner：请关闭多余开关，或显式设置与已启用开关一致的nop.orm.schema-owner\n" +
  "nop.err.orm.schema-owner-invalid: nop.orm.schema-owner的值[{owner}]非法：只允许init|auto-upgrade|migrate|none（大小写不敏感）\n" +
  "nop.err.orm.schema-owner-module-missing: schema owner[{owner}]指向的模块[{module}]不在classpath中（缺少类[{className}]）。请引入该模块，或关闭对应开关以改变/取消owner\n" +
  "nop.err.orm.session-closed: session已关闭\n" +
  "nop.err.orm.session-not-run-on-context: ORM会话只能在单线程上访问，不支持并发访问\n" +
  "nop.err.orm.session.not-attached: 实体未与session关联，不能访问\n" +
  "nop.err.orm.shard-condition-missing: 分片实体[{entityName}]的SQL缺少分片键[{propName}]的等值条件，无法路由到分片（missing-shard-policy={policy}{reason}）\n" +
  "nop.err.orm.shard-strategy-missing: 分片实体[{entityName}]未绑定任何分片策略（存在全局分片配置，须显式绑定策略或default-strategy）\n" +
  "nop.err.orm.shard.fanout-not-support: SQL语句包含分片执行引擎（missing-shard-policy=fanout）不支持跨分片归并的构造或资格越界形态：实体[{entityName}]，构造[{construct}]，排序键[{orderKey}]，原因：{reason}\n" +
  "nop.err.orm.shard.fanout-row-limit-exceeded: 分片归并行数[{count}]超过上限[{limit}]（nop.orm.shard.fanout-max-rows，逐分片增量计数），已中断后续分片且不返回部分结果\n" +
  "nop.err.orm.sql-lib.convert-return-type-fail: 结果类型转换错误\n" +
  "nop.err.orm.sql-lib.invalid-col-index: sql语句的column配置的index必须在0和1000之间\n" +
  "nop.err.orm.sql-lib.invalid-sql-name: sqlName[{sqlName}]格式不合法，要求的格式为sqlLibName.sqlItemName\n" +
  "nop.err.orm.sql-lib.unknown-sql-item: sql库文件[{path}]中没有定义条目:{sqlItemName}\n" +
  "nop.err.orm.sql-param-count-mismatch: SQL语句的参数个数不正确，当前值:{count}，期待值:{expected}\n" +
  "nop.err.orm.tenant-id-not-allow-change: 租户ID不允许被改变\n" +
  "nop.err.orm.unknown-collection-persister: 未定义的集合持久化类:{collectionName}\n" +
  "nop.err.orm.unknown-compute-prop-arg: 对象[{entityName}]的计算属性[{propName}]不支持参数[{argName}]\n" +
  "nop.err.orm.unknown-entity-persister: 未定义的实体持久化类:{entityName}\n" +
  "nop.err.orm.unknown-fragment: 未知的SQL片段:{fragmentId}\n" +
  "nop.err.orm.unsupported-data-type: 不支持的数据类型:{dataType}\n" +
  "nop.err.orm.update-entity-multiple-rows: 更新实体[{entityName}:{entityId}]时发现多条重复记录\n" +
  "nop.err.orm.update-entity-not-found: 更新实体[{entityName}:{entityId}]失败，未找到匹配记录，可能是乐观锁更新失败\n" +
  "nop.err.orm.update-retry-entity-not-allow-dirty: 执行updateWithRetry更新时传入的实体必须为未修改状态，当前实体已经被修改\n" +
  "nop.err.orm.visit-loop-count-exceed-limit: 实体遍历循环的执行次数超过最大限制\n" +
  "nop.err.pdf.cjk-requires-font: 文本包含CJK字符且未提供字体文件:failedChar={failedChar},textSample={textSample}。请通过PdfStampOptions.setFontFile提供覆盖该字符的TTF/OTF字体文件\n" +
  "nop.err.pdf.garbled-text: 第{page}页乱码字符(U+FFFD)数超过阈值:fffdCount={fffdCount}。PDF可能缺少正确的ToUnicode映射\n" +
  "nop.err.pdf.image-invalid: 无效的图片数据(null/空字节数组或无法解码的图片格式)\n" +
  "nop.err.pdf.page-count-exceeded: document has {pageCount} pages, exceeding maxPages={maxPages}\n" +
  "nop.err.pdf.page-extract-io: 'Failed to extract text of page {page} due to IO error:\n" +
  "  {cause}. This is not a scanned-page condition and must not be treated as one.'\n" +
  "nop.err.pdf.page-out-of-range: 页码越界(有效范围1..{pageCount}):page={page}\n" +
  "nop.err.pdf.scanned-page: 第{page}页无可抽取文本层(疑似扫描件)。请提供含文本层的PDF或先做OCR处理\n" +
  "nop.err.pdf.text-not-encodable: 缺省字体无法编码文本中的字符:failedChar={failedChar},textSample={textSample}。请通过PdfStampOptions.setFontFile提供覆盖该字符的字体文件\n" +
  "nop.err.pom.reference-contains-loop: Maven不允许循环依赖\n" +
  "nop.err.proto.not-support-data-type: 不支持的类型:{dataType}\n" +
  "nop.err.record.aggregate-field-no-agg-func: 汇总字段没有设置aggFunc属性:{fieldName}\n" +
  "nop.err.record.attribute-not-implemented: 记录属性[{attributeName}]尚未实现:{fieldName}\n" +
  "nop.err.record.body-not-defined: 模型没有定义body段:{typeName}\n" +
  "nop.err.record.case-value-map-to-unknown-type: 字段[{fieldName}]的条件类型映射到未定义的类型:{caseValue}=>{typeName}\n" +
  "nop.err.record.collection-no-progress: 集合元素读取零进展，检查readWhen/repeatUntil配置:field={fieldName},pos={pos}\n" +
  "nop.err.record.collection-size-exceed-limit: 集合大小超过限制:field={fieldName},size={length}\n" +
  "nop.err.record.decode-length-is-too-long: length\n" +
  "nop.err.record.field-is-mandatory: 字段[{fieldName}]的值不允许为空\n" +
  "nop.err.record.field-length-greater-than-max-value: fieldName\n" +
  "nop.err.record.field-length-is-negative: 字段[{fieldName}]的长度为负数:{length}\n" +
  "nop.err.record.field-length-is-too-large: 字段[{fieldName}]的长度超过最大值:{length}\n" +
  "nop.err.record.field-length-is-too-small: 字段[{fieldName}]的长度小于最小值:{length}\n" +
  "nop.err.record.field-length-less-than-min-value: fieldName\n" +
  "nop.err.record.field-mapping-not-found: 未找到字段映射:{mappingName}\n" +
  "nop.err.record.field-not-collection-type: 字段[{fieldName}]的值不是合法的集合类型\n" +
  "nop.err.record.field-value-not-in-dict: 字段[{fieldName}]的值不在字典中:{value}\n" +
  "nop.err.record.invalid-flatten-list-field-name: 非法的列表字段名：{fieldName}。列表字段名格式为[fromName]-[index]-[subFieldName]\n" +
  "nop.err.record.list-duplicate-item: 字段[{fieldName}]的条目不允许重复:key={keyValue}\n" +
  "nop.err.record.mapping-not-found: 未找到映射:{mappingName}\n" +
  "nop.err.record.mapping.field-is-mandatory: 字段[{fieldName}]的值不允许为空\n" +
  "nop.err.record.mapping.unknown-field: 未知的字段[{fieldName}]\n" +
  "nop.err.record.md-list-item-not-simple-value: 列表条目不是简单类型\n" +
  "nop.err.record.md-missing-field-not-optional: 缺少字段[{fieldName}]\n" +
  "nop.err.record.md-section-content-not-table: Markdown段落内容必须是表格:{content}\n" +
  "nop.err.record.md-section-not-allow-sub-section: Markdown段落不支持子段落\n" +
  "nop.err.record.md-table-field-no-item-mapping: Markdown表格字段[{fieldName}]未配置条目映射(itemMapping)\n" +
  "nop.err.record.no-enough-data: 缺少数据，无法读取\n" +
  "nop.err.record.no-enough-items: 仅读取[{readCount}]条数据，预计[{totalCount}]条\n" +
  "nop.err.record.no-match-for-case-value: 字段[{fieldName}]的条件类型没有找到匹配类型:{caseValue}\n" +
  "nop.err.record.no-switch-on-field: 条件类型无法确定类型值:{fieldName}\n" +
  "nop.err.record.not-enough-of-line: 不是换行符\n" +
  "nop.err.record.null-mapping-name: Markdown DSL加载器要求在attributes中配置mappingName，当前为空。模型类型:{modelType}\n" +
  "nop.err.record.pos-not-in-cache: 位置{pos}不在缓存中\n" +
  "nop.err.record.readwhen-not-supported-at-top-level: body 顶级类型不支持 readWhen 属性:{typeName}\n" +
  "nop.err.record.terminator-not-found: 数据结束，未找到终止符:{term}\n" +
  "nop.err.record.type-no-fields: 结构体没有定义字段\n" +
  "nop.err.record.unknown-field: 未定义的字段：{fieldName}\n" +
  "nop.err.record.unknown-field-codec:{codec}: fieldName\n" +
  "nop.err.record.unknown-field-type: 未知的字段类型:{typeName}\n" +
  "nop.err.record.unknown-from-field: 未知的字段[{fieldName}]\n" +
  "nop.err.record.unknown-obj-type: 未知的对象类型:{typeName}\n" +
  "nop.err.record.unsupported-packet-field-length-field: '不支持的包长度字段长度:{lengthFieldLength}\n" +
  "  (期望: 1, 2, 3, 4, 或 8)'\n" +
  "nop.err.record.value-not-match-string: 值与预想的情况不匹配:pos={pos},expected={expected}\n" +
  "nop.err.record.zlib-decode-fail: zlib数据解压失败:length={length}\n" +
  "nop.err.record.zlib-output-too-large: zlib解压输出超过上限:maxLength={maxLength}\n" +
  "nop.err.report.pdf.doc.image-asset-not-found: Image block references asset [{assetRef}]\n" +
  "  which is not present in doc assets\n" +
  "nop.err.report.pdf.doc.invalid-page-geometry: Section page geometry is invalid (non-positive\n" +
  "  content area) for section [{blockType}]\n" +
  "nop.err.report.pdf.doc.render-model-required: renderPdf requires a non-null, already\n" +
  "  expanded OfficeDocModel; template input must be expanded through the docx outlet\n" +
  "  model stage (WordDocTemplates.expandToModel) first\n" +
  "nop.err.report.pdf.doc.unknown-block: Unknown OfficeDocModel block type [{blockType}];\n" +
  "  the PDF renderer cannot dispatch it\n" +
  "nop.err.report.pdf.doc.unknown-run: Unknown OfficeDocModel inline run type [{blockType}];\n" +
  "  the PDF renderer cannot dispatch it\n" +
  "nop.err.report.pdf.fallback-font-not-found: 未找到可用的CJK回退字体，无法渲染包含中文字符的文本[{textSample}]。请在VFS的/fonts/default.ttf、nop.report.pdf.font-dirs配置的目录或系统字体目录中提供CJK字体文件\n" +
  "nop.err.report.pdf.font-missing-glyph: 字体[{fontName}]无法编码文本[{textSample}]中的字符[{failedChar}]，且没有可用的回退字体。请在VFS的/fonts/目录、nop.report.pdf.font-dirs配置的目录或系统字体目录中提供覆盖该字符的CJK字体文件\n" +
  "nop.err.report.pdf.invalid-page-number-scope: 无效的页码作用域配置(仅支持global/sheet):scope={scope}\n" +
  "nop.err.report.pdf.unsupported-print-titles: PDF导出仅支持从首行/首列开始的前缀Print_Titles声明(如1:2或A:B):printTitleRange={printTitleRange}\n" +
  "nop.err.rpc.cancelled: RPC调用已取消，原因:{reason}\n" +
  "nop.err.rpc.channel-closed: RPC连接已关闭\n" +
  "nop.err.rpc.empty-request: 请求对象为空\n" +
  "nop.err.rpc.flow-control-reject: RPC调用被限流\n" +
  "nop.err.rpc.flow-control.authority: 服务授权规则未通过\n" +
  "nop.err.rpc.flow-control.block: 系统繁忙，请求被限流\n" +
  "nop.err.rpc.flow-control.degrade: 服务降级限流\n" +
  "nop.err.rpc.flow-control.sys: 系统规则限流或降级\n" +
  "nop.err.rpc.handler-is-suspended: 消息处理处于暂停状态\n" +
  "nop.err.rpc.invalid-import-path: '无效的导入路径: {path}'\n" +
  "nop.err.rpc.invalid-message-topic: 非法的RPC消息主题：{topic}\n" +
  "nop.err.rpc.missing-service-header: 缺少nop-service参数\n" +
  "nop.err.rpc.no-handler: RPC服务没有找到合适的处理函数\n" +
  "nop.err.rpc.not-allow-method-overload: 服务[{serviceName}]的方法[{serviceMethod}]不支持函数重载\n" +
  "nop.err.rpc.not-allow-multiple-subscription: '不允许多次订阅消息主题: {topic}'\n" +
  "nop.err.rpc.not-allowed-service-name: 不支持的服务:{serviceName}\n" +
  "nop.err.rpc.poll-deadline-exceeded: 轮询状态在整体截止时间[{pollTimeout}]内未完成，轮询链终止\n" +
  "nop.err.rpc.request-args-count-mismatch: 服务方法[{serviceMethod}]的请求参数个数不匹配\n" +
  "nop.err.rpc.request-body-not-list: 请求对象的数据内容必须是列表类型\n" +
  "nop.err.rpc.timeout: RPC调用超时\n" +
  "nop.err.rpc.too-many-inflight-messages: 正在等待响应的RPC消息过多，超过最大限制[{maxWaitRequests}]\n" +
  "nop.err.rpc.unknown-service: 未定义的服务:{serviceName}\n" +
  "nop.err.rpc.unsupported-proto-version: '不支持的协议版本: {version}'\n" +
  "nop.err.schema.mandatory-prop-is-empty: 属性[{propName}]不能为空\n" +
  "nop.err.schema.obj-schema-no-prop: 对象没有定义名称为[{propName}]的属性\n" +
  "nop.err.schema.prop-convert-to-type-fail: 属性[{propName}]的值[{value}]不能转换为类型[{targetType}]\n" +
  "nop.err.schema.prop-length-greater-than-max-length: 属性[{propName}]的值[{value}]的长度超过最大值[{maxLength}]\n" +
  "nop.err.schema.prop-length-greater-than-utf8-length: 属性[{propName}]的值[{value}]的UTF8长度超过最大值[{maxLength}]\n" +
  "nop.err.schema.prop-length-less-than-min-length: 属性[{propName}]的值[{value}]的长度小于最小值[{maxLength}]\n" +
  "nop.err.schema.prop-not-match-pattern: 属性[{propName}]的值不满足格式要求\n" +
  "nop.err.schema.prop-value-not-collection: 属性[{propName}]的值不是集合类型\n" +
  "nop.err.schema.prop-value-not-in-dict: 属性[{propName}]的值[{value}]不在字典[{dictName}]定义中\n" +
  "nop.err.schema.prop-value-not-map: 属性[{propName}]的值不是Map类型\n" +
  "nop.err.schema.prop-value-too-large: 属性[{propName}]的值[{value}]大于最小值[{minValue}]\n" +
  "nop.err.schema.prop-value-too-small: 属性[{propName}]的值[{value}]小于最小值[{minValue}]\n" +
  "nop.err.schema.std-domain-validation-fail: 属性[{propName}]的值[{value}]不满足[{stdDomain}]格式要求\n" +
  "nop.err.schema.union-no-sub-schema-definition: 属性[{propName}]的union类型没有找到针对子类型[{subTypeValue}]的子定义\n" +
  "nop.err.schema.union-sub-type-prop-is-empty: 属性[{propName}]的union子类型属性[{subTypeProp}]的值不能为空\n" +
  "nop.err.script.compile-error: 脚本编译报错:{errMsg}\n" +
  "nop.err.shell.exec-command-fail: 执行命令行程序失败:{command}\n" +
  "nop.err.shell.exec-command-timeout: 执行命令行程序超时:command={command},超时时间为{timeout}\n" +
  "nop.err.shell.invalid-task-name: Shell任务的名称不能包含特殊字符，必须能对应到文件系统中的脚本文件:{taskName}\n" +
  "nop.err.shell.not-allow-change-file-perm: 不允许修改文件权限:{file}\n" +
  "nop.err.socket.accept-fail: 网络连接失败\n" +
  "nop.err.socket.concurrent-read: 网络连接正被其他线程读取\n" +
  "nop.err.socket.connect-fail: 网络连接失败\n" +
  "nop.err.socket.not-connected: 网络连接尚未建立\n" +
  "nop.err.socket.read-fail: 网络读取数据失败\n" +
  "nop.err.socket.read-timeout: 读取数据超时\n" +
  "nop.err.socket.start-server-fail: 启动服务端失败\n" +
  "nop.err.socket.write-fail: 网络写数据失败\n" +
  "nop.err.sql.unknown-lib-path: sql库文件不存在:{path}\n" +
  "nop.err.task.already-failed: 任务[{taskName}]在历史状态中已终态失败，恢复执行时重抛终态异常\n" +
  "nop.err.task.already-killed: 任务[{taskName}]在历史状态中已中止，恢复执行时重抛终态异常\n" +
  "nop.err.task.already-timeout: 任务[{taskName}]在历史状态中已超时，恢复执行时重抛终态异常\n" +
  "nop.err.task.cancelled: 任务已经被取消\n" +
  "nop.err.task.crud-write-disabled: 实体[{bizObjName}]为引擎独占数据，禁止CRUD写操作[{action}]\n" +
  "nop.err.task.duplicate-step-in-graph: 流程图[{graphStepName}]中存在重复的步骤名[{stepName}]\n" +
  "nop.err.task.executor-bean-invalid: executor bean[{executorBean}]的实际类型[{actualType}]不是\n" +
  "  IThreadPoolExecutor\n" +
  "nop.err.task.graph-enter-wait-overlap: 流程图[{graphStepName}]的步骤[{overlapStepNames}]同时被声明为\n" +
  "  enterSteps 与等待步骤——双调度将导致步骤体重复执行，请修正模型\n" +
  "nop.err.task.graph-no-active-step: 流程图[{stepPath}]已经没有活跃步骤，但是流程执行还没有结束\n" +
  "nop.err.task.graph-step-contains-loop: 流程图[{graphStepName}]包含循环结构，不满足要求，需要删除以下连接:{loopEdges}\n" +
  "nop.err.task.graph-step-no-enter-steps: 流程图[{stepName}]必须指定起始步骤\n" +
  "nop.err.task.graph-step-no-exit-steps: 流程图[{stepName}]必须指定终止步骤\n" +
  "nop.err.task.instance-already-running: 任务实例[{taskInstanceId}]正在执行中，并发重复执行已被拒绝\n" +
  "nop.err.task.invalid-custom-type: 节点的扩展类型属性必须包含名字空间，例如customType='gpt:simple'\n" +
  "nop.err.task.loop-step-invalid-loop-var: 循环步骤的循环变量设置不正确：begin={begin},end={end},step={step}\n" +
  "nop.err.task.mandatory-input-not-allow-empty: 步骤[{stepPath}]的输入[{inputName}]不允许为空\n" +
  "nop.err.task.nop-persist-state-store: 没有定义持久化任务状态存储\n" +
  "nop.err.task.request-rate-exceed-limit: 访问速率超过限制：TPS={requestPerSecond}\n" +
  "nop.err.task.state-save-conflict: 任务实例[{taskInstanceId}]的状态保存发生并发冲突\n" +
  "nop.err.task.static-method-not-found: 类[{className}]中没有找到静态方法[{methodName}({argCount})]\n" +
  "nop.err.task.step-config-invalid: 步骤[{stepName}]的配置属性[{attrName}]={attrValue}非法：{reason}\n" +
  "nop.err.task.step-mandatory-output-is-empty: 步骤[{stepPath}]的输出[{output}]不允许为空\n" +
  "nop.err.task.step-result-is-async: Step result is async and cannot be accessed synchronously\n" +
  "nop.err.task.step-timeout: 步骤已超时\n" +
  "nop.err.task.step.already-failed: 步骤[{stepPath}]在历史状态中已终态失败，恢复执行时重抛终态异常\n" +
  "nop.err.task.step.async-return-next-step-should-not-be-async: 异步步骤的返回结果不应为ASYNC标记\n" +
  "nop.err.task.step.not-restartable: 步骤[{stepName}]不允许多次执行\n" +
  "nop.err.task.step.null-async-promise: 异步步骤的线程局部变量[asyncPromise]不应该为null\n" +
  "nop.err.task.step.retry-times-exceed-limit: 步骤重试次数超过限制\n" +
  "nop.err.task.throttle-timeout: 任务[{taskName}]的步骤[{stepPath}]的限流等待超时\n" +
  "nop.err.task.unknown-next-step: 步骤[{stepPath}]不支持跳转到子步骤[{nextStep}]\n" +
  "nop.err.task.unknown-step-in-graph: 流程图[{graphStepName}]中没有定义步骤[{stepName}]\n" +
  "nop.err.task.unknown-step-in-lib: 任务库[{libName}]中没有定义步骤:[{stepName}]\n" +
  "nop.err.task.unknown-task-instance: 未知的任务实例:{taskInstanceId}\n" +
  "nop.err.task.unknown-wait-step: 步骤[{stepName}]等待的步骤[{waitStep}]没有定义\n" +
  "nop.err.task.unresolved-method-owner: 方法引用[{methodRef}]使用了未定义的类\n" +
  "nop.err.task.unsupported-step-type: 不支持节点[{stepName}]的类型:{stepType}\n" +
  "nop.err.tree.duplicate-node-id: 多个节点具有同样的id:{nodeId}\n" +
  "nop.err.vue.duplicate-component-name: '组件名称与已定义或者已导入的组件名重复: {componentName}'\n" +
  "nop.err.vue.invalid-node-type: 未定义的节点类型：{type}\n" +
  "nop.err.vue.slot-no-allow-slot-child: slot的子节点不允许再定义slot\n" +
  "nop.err.vue.template-no-slot-name: 模板没有通过v-slot:[name]指定slot名称\n" +
  "nop.err.vue.v-child-not-allow-attr: 以v:为前缀的子节点是属性的扩展表示方式，它本身不能再具有属性\n" +
  "nop.err.vue.v-child-not-allow-slot: 以v:为前缀的子节点是属性的扩展表示方式，它本身不能具有slot\n" +
  "nop.err.web.dynamic-file-missing-mock-block: 没有找到匹配的@enc-mock部分\n" +
  "nop.err.web.invalid-page-file-types: 请求路径[{path}]不是页面文件，文件后缀名必须是{allowedFileTypes}\n" +
  "nop.err.web.js-comment-not-end-properly: JS注释没有正确结束\n" +
  "nop.err.web.missing-resource: 资源文件[{path}]不存在\n" +
  "nop.err.web.page-load-fail: 页面[{pagePath}]加载失败\n" +
  "nop.err.web.page-not-allow-edit: 没有开启编辑模式，不允许编辑页面文件\n" +
  "nop.err.web.page-resource-not-file: 页面资源[{path}]不是文件，不允许修改\n" +
  "nop.err.web.unsupported-action-type: 不支持的页面操作类型[{actionType}]\n" +
  "nop.err.web.unsupported-file-type: 请求路径[{path}]不是允许的文件类型，文件后缀名必须是{allowedFileTypes}\n" +
  "nop.err.xlang.backend-already-registered: 执行后端已注册，重复注册不同实例必须先反注册:{backendId}\n" +
  "nop.err.xlang.backend-capability-conflict: 执行后端能力槽位冲突：能力[{capability}]已被后端[{backendId}]占用\n" +
  "nop.err.xlang.backend-invalid-contract: 执行后端契约非法:{backendId}\n" +
  "nop.err.xlang.break-statement-not-in-loop: break语句必须放到循环语句或者switch语句内部\n" +
  "nop.err.xlang.build-composite-type-fail: 创建复合类型失败:{typeName}\n" +
  "nop.err.xlang.const-decl-no-initializer: 常量声明没有初始化表达式\n" +
  "nop.err.xlang.continue-statement-not-in-loop: break语句必须放到循环语句内部\n" +
  "nop.err.xlang.debugger-already-closed: 调试器已关闭\n" +
  "nop.err.xlang.debugger.no-session: 调试会话未建立\n" +
  "nop.err.xlang.debugger.permission-denied: 无调试会话权限（plan 2478 SEC-05：D6 §3.4 权限矩阵 WS\n" +
  "  行落地）\n" +
  "nop.err.xlang.debugger.protocol-version-unsupported: 调试协议版本不支持\n" +
  "nop.err.xlang.debugger.rate-limited: 请求频率超过限制\n" +
  "nop.err.xlang.debugger.repl-cancelled: REPL执行已取消\n" +
  "nop.err.xlang.debugger.repl-timeout: REPL执行超时\n" +
  "nop.err.xlang.debugger.result-too-large: 调试结果超过出站大小上限\n" +
  "nop.err.xlang.debugger.session-already-open: 调试会话已建立\n" +
  "nop.err.xlang.debugger.session-bound-elsewhere: 调试会话不存在或属主不符\n" +
  "nop.err.xlang.debugger.thread-not-suspended: 调试器无挂起线程\n" +
  "nop.err.xlang.debugger.too-many-bps: 断点数量超过上限\n" +
  "nop.err.xlang.declare-var-conflicts: 变量定义[{varName}]命名冲突，冲突位置为[{varDecl1}]和[{varDecl2}]\n" +
  "nop.err.xlang.delete.not-member-expr: delete操作的目标必须是属性访问表达式，如delete obj.x或delete obj[\"key\"]\n" +
  "nop.err.xlang.delete.not-single-level: delete操作只接受单级属性访问，不支持链式delete，如不支持delete a.b.c\n" +
  "nop.err.xlang.delete.on-class-ref: delete操作不支持类引用，如不支持delete MyClass.FIELD\n" +
  "nop.err.xlang.duplicate-bean-class: 节点的beanClass定义重复:{beanClass}\n" +
  "nop.err.xlang.exec.arg-not-throwable: 表达式的执行结果不是Throwable类型:{expr}\n" +
  "nop.err.xlang.exec.array-binding-not-list: ArrayBinding表达式的返回值[{value}]不是List类型\n" +
  "nop.err.xlang.exec.array-not-allow-function: 数组类型不支持函数:{funcName}\n" +
  "nop.err.xlang.exec.call-func-fail: 调用函数失败\n" +
  "nop.err.xlang.exec.call-null-function: '函数表达式返回null，无法调用函数: {funcExpr}'\n" +
  "nop.err.xlang.exec.class-no-constructor: 类[{className}]上没有定义匹配的构造函数\n" +
  "nop.err.xlang.exec.class-no-static-field: 类[{className}]上没有定义静态属性[{propName}]\n" +
  "nop.err.xlang.exec.class-no-static-method: 类[{className}]上没有定义静态方法[{methodName}]或者参数个数不匹配\n" +
  "nop.err.xlang.exec.class-not-allow-attr-expr: 不允许在静态类上执行属性表达式:{className}\n" +
  "nop.err.xlang.exec.class-not-found: 类[{className}]不存在\n" +
  "nop.err.xlang.exec.collect-result-not-single-node: c:collect标签设置了singleMode模式，但是具体执行得到的结果节点不是单节点\n" +
  "nop.err.xlang.exec.compiler-not-registered: 可执行表达式编译器未注册:META-INF/services 缺失 io.nop.xlang.expr.IExecutableExprCompiler\n" +
  "  注册或注册被清除\n" +
  "nop.err.xlang.exec.convert-func-only-allow-one-arg: 类型转换函数[{funcName}]只允许一个参数\n" +
  "nop.err.xlang.exec.delete-attr-expr-return-null: delete操作的下标表达式不能为空\n" +
  "nop.err.xlang.exec.delete-not-supported: 对象类型[{className}]不支持delete操作\n" +
  "nop.err.xlang.exec.delete-on-array: 数组不支持delete操作\n" +
  "nop.err.xlang.exec.delete-on-null-obj: delete操作的对象不能为空\n" +
  "nop.err.xlang.exec.expr-not-return-func: 表达式的返回结果不是函数类型:{funcExpr}\n" +
  "nop.err.xlang.exec.for-in-items-must-be-map: for-in语句的items表达式必须返回Map类型的对象\n" +
  "nop.err.xlang.exec.get-attr-on-null-obj: 对象表达式[{objExpr}]返回null，无法访问属性[{attrExpr}]\n" +
  "nop.err.xlang.exec.get-prop-on-null-obj: 对象表达式[{objExpr}]返回null，无法访问属性[{propName}]\n" +
  "nop.err.xlang.exec.identifier-not-initialized: 变量[{varName}]没有初始化\n" +
  "nop.err.xlang.exec.inject-param-not-name-or-type: inject函数的参数必须是字符串或者Class类型\n" +
  "nop.err.xlang.exec.invalid-arg-count: 参数个数不正确：expected={expected}\n" +
  "nop.err.xlang.exec.invoke-function-fail: 调用函数失败\n" +
  "nop.err.xlang.exec.invoke-method-fail: 调用对象[{className}]上的方法[{funcName}]失败\n" +
  "nop.err.xlang.exec.log-message-not-allow-empty: log函数的第一个参数为消息模板，它不能为空\n" +
  "nop.err.xlang.exec.log-message-not-static: log函数的第一个参数只能是静态字符串，不能是动态拼接的字符串\n" +
  "nop.err.xlang.exec.loop-step-must-not-be-zero: 循环的步长参数不能为0\n" +
  "nop.err.xlang.exec.make-prop-null: makeProperty的返回值不允许为空\n" +
  "nop.err.xlang.exec.make-prop-obj-null: makeProperty的对象为null\n" +
  "nop.err.xlang.exec.no-obj-method: 类型为[{className}]的对象上没有定义方法[{funcName}({argCount})]\n" +
  "nop.err.xlang.exec.not-literal-value: 表达式不是字面量，无法获取到静态值\n" +
  "nop.err.xlang.exec.not-readable-prop: 类[{className}]上的属性[{propName}]不是可读属性\n" +
  "nop.err.xlang.exec.not-supported-node: 不支持的语法节点\n" +
  "nop.err.xlang.exec.not-supported-operator: 不支持的运算符:{op}\n" +
  "nop.err.xlang.exec.not-writable-prop: 类[{className}]上的属性[{propName}]不是可写属性\n" +
  "nop.err.xlang.exec.obj-attr-is-null: 对象属性[{attrExpr}]的值为null\n" +
  "nop.err.xlang.exec.obj-prop-is-null: 对象属性[{propName}]的值为null\n" +
  "nop.err.xlang.exec.obj-unknown-method: 类[{className}]上没有找到对应的方法定义[{methodName}]或者参数个数不匹配\n" +
  "nop.err.xlang.exec.object-binding-not-map: ObjectBinding表达式的返回值[{value}]不是Map类型\n" +
  "nop.err.xlang.exec.program-should-not-use-external-closure-var: Program不应该使用外部闭包变量:{varName}\n" +
  "nop.err.xlang.exec.read-attr-expr-return-null: 属性表达式[{attrExpr}]的返回值不能为null\n" +
  "nop.err.xlang.exec.read-attr-fail: 访问对象[{className}]的属性[{attrValue}]失败\n" +
  "nop.err.xlang.exec.read-attr-not-string: 对象[{className}]上不支持属性[{attrValue}]失败\n" +
  "nop.err.xlang.exec.read-prop-fail: 访问对象[{className}]的属性[{propName}]失败\n" +
  "nop.err.xlang.exec.scope-var-is-undefined: scope变量[{varName}]没有定义\n" +
  "nop.err.xlang.exec.spread-item-not-map: 扩展表达式的返回值[{value}]不是Map类型\n" +
  "nop.err.xlang.exec.throw-exception: 抛出异常\n" +
  "nop.err.xlang.exec.throw-invalid-error: throw语句抛出的异常对象只能是异常码或者Throwable类型\n" +
  "nop.err.xlang.exec.throw-null-exception: throw语句的参数为null\n" +
  "nop.err.xlang.exec.too-few-args: 参数个数不足：minArgCount={minCount}\n" +
  "nop.err.xlang.exec.too-many-args: 参数个数超过限制：maxArgCount={maxCount}\n" +
  "nop.err.xlang.exec.translate-unsupported-node: java转译不支持的表达式子集外节点:{className} {location}\n" +
  "nop.err.xlang.exec.unknown-prop: 类[{className}]上没有定义属性[{propName}]\n" +
  "nop.err.xlang.exec.unknown-static-field: 类[{className}]上没有定义静态属性[{propName}]\n" +
  "nop.err.xlang.exec.value-not-allow-empty: 值不允许为空\n" +
  "nop.err.xlang.exec.value-not-allow-null: 值不允许为null\n" +
  "nop.err.xlang.exec.write-attr-expr-return-null: 属性表达式[{attrExpr}]的返回值不能为null\n" +
  "nop.err.xlang.exec.write-attr-fail: 设置对象[{className}]的属性[{attrValue}]失败\n" +
  "nop.err.xlang.exec.write-prop-fail: 设置对象[{className}]的属性[{propName}]失败\n" +
  "nop.err.xlang.exec.write-prop-obj-null: 设置属性时对象不能为空\n" +
  "nop.err.xlang.exec.xml-ext-attrs-not-map: attrs表达式的返回值不是Map类型\n" +
  "nop.err.xlang.expr-not-json-value: 表达式不是JSON格式:{expr}\n" +
  "nop.err.xlang.expr-not-qualified-name: 表达式不是合法的名称:{expr}\n" +
  "nop.err.xlang.expr.binary-op-no-left-value: 二元操作符[{op}]没有有效的左侧表达式\n" +
  "nop.err.xlang.expr.binary-op-no-right-value: 二元操作符[{op}]没有有效的右侧表达式\n" +
  "nop.err.xlang.expr.empty-brace: 括号内表达式不能为空\n" +
  "nop.err.xlang.expr.filter-op-invalid-arg-count: 过滤运算符[{op}]的参数个数[{argCount}]不是{expected}\n" +
  "nop.err.xlang.expr.invalid-attr-expr: 解析属性表达式失败\n" +
  "nop.err.xlang.expr.json-literal-not-allow-prop-access: JSON字面量不允许直接直接访问属性\n" +
  "nop.err.xlang.expr.missing-factor: 表达式部分缺失\n" +
  "nop.err.xlang.expr.not-allow-cp-expr: 不支持编译期表达式\n" +
  "nop.err.xlang.expr.not-cp-expr: 只允许编译期表达式\n" +
  "nop.err.xlang.expr.not-end-properly: 解析失败，表达式没有正常结束\n" +
  "nop.err.xlang.expr.not-executable: 不是可执行的表达式\n" +
  "nop.err.xlang.expr.not-expected-op: 不是期望的运算符:{expected}\n" +
  "nop.err.xlang.expr.not-literal: 表达式必须返回固定值\n" +
  "nop.err.xlang.expr.not-single-expr: 只允许出现一个表达式，不允许文本和表达式混排，或者出现多个表达式\n" +
  "nop.err.xlang.expr.null-factor: 操作符[{op}]的子表达式不能为null\n" +
  "nop.err.xlang.expr.token-should-not-be-keyword: 变量名[{token}]不允许为关键字\n" +
  "nop.err.xlang.expr.unary-op-no-expr: 运算符[{op}]后没有合法的表达式\n" +
  "nop.err.xlang.expr.unexpected-char: 非法的字符\n" +
  "nop.err.xlang.expr.unsupported-op: 不支持的运算符:{op}\n" +
  "nop.err.xlang.expr.xpl-duplicate-attr-name: Xpl表达式的属性名重复\n" +
  "nop.err.xlang.filter.unknown-biz-var: 未定义的前缀引导语法变量:{varName}\n" +
  "nop.err.xlang.func-decl-conflict-with-global-func: 自定义函数[{funcName}]的名称与已经注册的全局函数名冲突\n" +
  "nop.err.xlang.func-decl-not-allow-prefix-g: 自定义函数[{funcName}]的名称不应该以g_为前缀，此前缀为全局函数保留\n" +
  "nop.err.xlang.generated-manifest-file-invalid: 生成类清单文件非法（行格式/聚合冲突/同形路径折叠冲突——构建产物损坏或多模块键冲突，处置=重跑构建任务并检查产物）:{resourcePath}\n" +
  "  {className}\n" +
  "nop.err.xlang.generated-manifest-invalid-entry: 生成类清单条目非法（resourcePath/className/treeFingerprint\n" +
  "  必须完整且格式合法）:{resourcePath} {className}\n" +
  "nop.err.xlang.global-var-not-allow-change: 全局变量不允许在脚本中通过赋值语句进行修改\n" +
  "nop.err.xlang.identifier-is-keyword: 标识符名称[{name}]不能是系统保留的关键字\n" +
  "nop.err.xlang.identifier-not-allow-change: 常量变量[{name}]不允许被修改\n" +
  "nop.err.xlang.identifier-not-function: 变量{varName}不是函数\n" +
  "nop.err.xlang.import-multiple-class-conflicts: 导入类[{class1}]和[{class2}]的别名都为{alias}，出现命名冲突\n" +
  "nop.err.xlang.import-multiple-lib-conflicts: 导入标签[{tag1}]和[{tag2}]时出现命名冲突\n" +
  "nop.err.xlang.imported-class-alias-is-built-in-type-name: 导入类的别名不允许是系统内置类型名称：{alias}\n" +
  "nop.err.xlang.imported-class-alias-must-starts-with-uppercase: 导入类的别名首字母必须大写\n" +
  "nop.err.xlang.initializer-only-allow-literal: 函数缺省值只允许字面量，不允许使用动态表达式\n" +
  "nop.err.xlang.invalid-method-ref: 非法的方法引用:{methodRef}\n" +
  "nop.err.xlang.invalid-parse-tree: 非法的解析树结构\n" +
  "nop.err.xlang.invalid-var-name: 不合法的变量名:{varName}\n" +
  "nop.err.xlang.java.not-support-class-type-parameter: 不支持定义泛型类:{className}\n" +
  "nop.err.xlang.java.type-alias-conflicted: 类型名称与导入的类名或者本文件中定义的其他类名冲突:{typeName}\n" +
  "nop.err.xlang.java.unsupported-element-value: 不支持的值类型:{value}\n" +
  "nop.err.xlang.javac.parse-fail: 解析java文件失败\n" +
  "nop.err.xlang.macro.func-arg-must-be-template-literal-or-string-literal: 模板宏函数的参数必须是模板文本类型或者文本类型\n" +
  "nop.err.xlang.macro.invalid-arg-ast: 宏函数的参数[{expr}]的类型不正确，期待类型为[{expectedType}]，实际类型为[{actualType}]\n" +
  "nop.err.xlang.not-supported-type-node: 暂不支持的复合类型语法:{typeName},节点类型:{className}\n" +
  "nop.err.xlang.param-name-conflicted: 参数名冲突:{paramName}\n" +
  "nop.err.xlang.scope-var-definition-conflicts: scope变量定义[{varName}]命名冲突，冲突位置为[{varDecl1}]和[{varDecl2}]\n" +
  "nop.err.xlang.template-expr-id-must-be-macro-function: 模板表达式的id必须是宏函数的函数名\n" +
  "nop.err.xlang.type-infer.assign-type-mismatch: '赋值类型不匹配: 期望类型[{expected}], 实际类型[{actual}]'\n" +
  "nop.err.xlang.type-infer.circular-dependency: '类型推导发现循环依赖: {name}'\n" +
  "nop.err.xlang.type-infer.incompatible-types: '类型不兼容: {type}'\n" +
  "nop.err.xlang.type-infer.no-common-type: '无法找到公共类型: {type}'\n" +
  "nop.err.xlang.type-infer.return-type-mismatch: '返回类型不匹配: 期望类型[{expected}], 实际类型[{actual}]'\n" +
  "nop.err.xlang.type-infer.type-var-conflict: '类型变量[{typeVar}]推导冲突: 期望类型[{expected}],\n" +
  "  实际类型[{got}]'\n" +
  "nop.err.xlang.type-infer.undefined-variable: '未定义的变量: {name}'\n" +
  "nop.err.xlang.unresolved-identifier: 未定义的变量:{varName}\n" +
  "nop.err.xlang.unresolved-implicit-var: 未定义的隐式变量:{varName}\n" +
  "nop.err.xlang.unresolved-type: 未知的类型:{typeName}\n" +
  "nop.err.xlang.unsupported-op: 不支持的运算符:{op}\n" +
  "nop.err.xlang.use-var-before-declaration: 在变量定义前使用变量:{varName},定义位置:{declLoc},使用位置:{useLoc}\n" +
  "nop.err.xlang.var-decl-not-allow-binding: var变量声明不允许解构表达式\n" +
  "nop.err.xlang.xdef.attr-not-allow-override-ref: 属性[{attrName}]类型不匹配：引用定义的类型为{typeA}，当前定义的类型为{typeB}，不允许覆盖\n" +
  "nop.err.xlang.xdef.check-condition-compile-error: '约束规则[{ruleId}]的condition表达式编译失败:\n" +
  "  {expr}'\n" +
  "nop.err.xlang.xdef.check-duplicate-rule-id: 'xdef约束规则id重复: {ruleId}'\n" +
  "nop.err.xlang.xdef.check-not-implemented: 'xdef约束语法尚未实现（规划于后续版本落地）: {attrValue}'\n" +
  "nop.err.xlang.xdef.check-select-compile-error: '约束规则[{ruleId}]的select表达式编译失败: {expr}'\n" +
  "nop.err.xlang.xdef.child-not-allow-override-ref: 子节点[{tagName}]已经存在，不允许覆盖\n" +
  "nop.err.xlang.xdef.child-not-support-extends: '本节点不支持x:extends设置:{node}，参见它的XDefNode定义:\n" +
  "  {xdefPath}'\n" +
  "nop.err.xlang.xdef.def-type-violation: '违反def-type类型约束: 属性[{attrName}]的值[{attrValue}]不满足类型约束'\n" +
  "nop.err.xlang.xdef.duplicate-child: 子节点名称不能重复\n" +
  "nop.err.xlang.xdef.duplicate-local-ref: xdef:name引用名称不能重复\n" +
  "nop.err.xlang.xdef.duplicate-node-id: xdef:id名称不能重复\n" +
  "nop.err.xlang.xdef.enum-value-not-in-options: 属性[{propName}]的值[{value}]不在选项列表[{options}]中\n" +
  "nop.err.xlang.xdef.fn-no-type-decl: '[{stdDomain}]缺少函数类型声明'\n" +
  "nop.err.xlang.xdef.illegal-body-value-for-std-domain: 节点[{tagName}]的内容不满足[{stdDomain}]格式要求\n" +
  "nop.err.xlang.xdef.illegal-class-name-for-enum-domain: '[className]不是合法的java类名'\n" +
  "nop.err.xlang.xdef.illegal-content-value-for-std-domain: 节点[{tagName}]的值[{value}]不满足[{stdDomain}]格式要求\n" +
  "nop.err.xlang.xdef.illegal-prop-value-for-std-domain: 属性[{propName}]的值[{value}]不满足[{stdDomain}]格式要求\n" +
  "nop.err.xlang.xdef.internal-ref-node-not-allow-attrs: xdef:ref为内部引用时，该节点不允许设置其他属性:{node}\n" +
  "nop.err.xlang.xdef.invalid-enum-value: 属性[{propName}]的值[{value}]不是合法的[{dictName}]枚举值\n" +
  "nop.err.xlang.xdef.keyed-list-must-assign-bean-body-type-explicitly: 节点对应KeyedList类型且具有多个子节点时必须明确指定xdef:bean-body-type属性\n" +
  "nop.err.xlang.xdef.list-no-child: 列表类型的节点没有定义元素类型\n" +
  "nop.err.xlang.xdef.list-node-not-allow-value: 集合节点不允许设置xdef:value\n" +
  "nop.err.xlang.xdef.map-no-child: Map类型的节点没有定义元素类型\n" +
  "nop.err.xlang.xdef.map-node-not-allow-value: Map节点不允许设置xdef:value\n" +
  "nop.err.xlang.xdef.no-bean-class-attr: xdef定义没有指定xdef:bean-class属性，不支持创建DslModel\n" +
  "nop.err.xlang.xdef.node-no-bean-class-attr: 对象节点需要x:bean-class属性来指定对象类名\n" +
  "nop.err.xlang.xdef.prop-not-allow-override: 属性[{propName}]已经存在，不允许覆盖\n" +
  "nop.err.xlang.xdef.ref-not-allow-circular-reference: xdef:ref不允许循环引用:{refName}\n" +
  "nop.err.xlang.xdef.ref-only-allow-on-obj-node: 只有对象节点允许设置xdef:ref属性。body-type不为空的节点可能映射到List/Map等结构，而不是对象类\n" +
  "nop.err.xlang.xdef.set-no-child: 集合类型的节点没有定义元素类型\n" +
  "nop.err.xlang.xdef.set-node-child-no-attr: 集合节点的子节点缺少指定的属性[{attrName}]\n" +
  "nop.err.xlang.xdef.set-node-must-has-key-attr: 标记为xdef:body-type=set的集合节点必须具有xdef:key-attr属性\n" +
  "nop.err.xlang.xdef.simple-node-not-allow-attr: 简单节点不允许包含属性\n" +
  "nop.err.xlang.xdef.std-domain-not-allow-node-content: '[{stdDomain}]不支持节点文本，只支持XML子节点配置'\n" +
  "nop.err.xlang.xdef.std-domain-not-support-options: '[{stdDomain}]不支持扩展选项'\n" +
  "nop.err.xlang.xdef.std-domain-not-support-prop: '[{stdDomain}]不支持属性设置，只支持XML节点配置'\n" +
  "nop.err.xlang.xdef.std-domain-not-support-xml-child: '[stdDomain]格式不支持XML子节点'\n" +
  "nop.err.xlang.xdef.tag-name-conflict-with-attr-name: 子节点名称不能与属性名重复:{tagName}\n" +
  "nop.err.xlang.xdef.union-element-type-is-unknown: union类型的元素必须具有确定的类型\n" +
  "nop.err.xlang.xdef.unique-attr-not-allow-on-xdef-any-tag: xdef:unique-attr属性不允许标注在xdef:any-tag标签上\n" +
  "nop.err.xlang.xdef.unique-attr-value-must-be-node-attr: xdef:unique-attr指定的名称[{attrName}]必须是节点的属性名\n" +
  "nop.err.xlang.xdef.unknown-definition-ref: xdef:ref定义未找到:{refName}\n" +
  "nop.err.xlang.xdef.unknown-std-domain: 未定义的stdDomain:{stdDomain}\n" +
  "nop.err.xlang.xdef.value-and-content-not-allow-both: xdef:value和节点内容表示同样的内容，不能同时设置\n" +
  "nop.err.xlang.xdsl.attr-not-allowed: 不允许的属性:{attrName}, 允许的名称为:{allowedNames}\n" +
  "nop.err.xlang.xdsl.attr-not-bean-prop: 属性[{attrName}]不是类[{className}]的属性\n" +
  "nop.err.xlang.xdsl.attr-not-valid-boolean: 属性[{attrName}]的值[{attrValue}]不是合法的布尔值,允许值true/false或者1/0\n" +
  "nop.err.xlang.xdsl.attr-not-valid-class-name: 属性[{attrName}]的值[{attrValue}]不是合法的java类名\n" +
  "nop.err.xlang.xdsl.attr-not-valid-def-type: 属性[{attrName}]的值[{attrValue}]不是合法的xdef类型定义\n" +
  "nop.err.xlang.xdsl.attr-not-valid-enum-value: 属性[{attrName}]的值[{attrValue}]不是合法的枚举值\n" +
  "nop.err.xlang.xdsl.attr-not-valid-generic-type: 属性[{attrName}]的值[{attrValue}]不是合法的类型定义\n" +
  "nop.err.xlang.xdsl.attr-not-valid-local-ref: 属性[{attrName}]的值[{attrValue}]不是合法的引用名称，它必须以@为前缀\n" +
  "nop.err.xlang.xdsl.attr-not-valid-prop-name: 属性[{attrName}]的值[{attrValue}]不是合法的java属性名\n" +
  "nop.err.xlang.xdsl.attr-not-valid-v-path: 属性[{attrName}]的值[{attrValue}]不是合法的虚拟文件路径\n" +
  "nop.err.xlang.xdsl.attr-not-valid-xml-name: 属性[{attrName}]的值[{attrValue}]不是合法的XML属性名或标签名\n" +
  "nop.err.xlang.xdsl.attr-value-is-empty: '[{tagName}]节点的属性[{attrName}]不允许为空'\n" +
  "nop.err.xlang.xdsl.check-mutex-violation: '违反互斥约束规则[{ruleId}]: 非空属性[{attrValue}]不满足互斥/至少一个要求'\n" +
  "nop.err.xlang.xdsl.check-ref-violation: '违反引用完整性约束规则[{ruleId}]: 引用值[{attrValue}]未在目标集合中找到'\n" +
  "nop.err.xlang.xdsl.check-require-violation: '违反条件必填约束规则[{ruleId}]: 属性[{attrName}]不满足必填/禁止要求'\n" +
  "nop.err.xlang.xdsl.check-rule-no-key-prop: '唯一性约束规则[{ruleId}]无法确定唯一键属性: prop未指定，且select命中节点的def未声明unique-attr/key-attr'\n" +
  "nop.err.xlang.xdsl.check-unique-violation: '违反唯一性约束规则[{ruleId}]: 属性[{attrName}]的值[{attrValue}]在范围内重复'\n" +
  "nop.err.xlang.xdsl.config-child-must-be-import: x:config节点的内容必须是c:import标签，不允许其他标签\n" +
  "nop.err.xlang.xdsl.delta-node-not-inherit: 节点没有参与继承合并操作：{node}\n" +
  "nop.err.xlang.xdsl.final-node-not-allow-override: 已经标记为final的节点不允许被覆盖\n" +
  "nop.err.xlang.xdsl.invalid-override-attr: override属性的值不在XDefOverride常量类的定义范围内\n" +
  "nop.err.xlang.xdsl.missing-mandatory-child: 缺少必须的子节点[{tagName}]\n" +
  "nop.err.xlang.xdsl.model-no-name-attr: 模型对象没有name属性\n" +
  "nop.err.xlang.xdsl.multiple-node-has-same-unique-attr-value: 多个节点具有同样的唯一属性值:{attrName}={attrValue}\n" +
  "nop.err.xlang.xdsl.multiple-node-with-same-tag: 多个节点具有同样的标签名\n" +
  "nop.err.xlang.xdsl.no-schema: 必须通过x:schema属性来指定元模型\n" +
  "nop.err.xlang.xdsl.no-sub-schema-definition: 没有找到针对子类型[{subTypeValue}]的子对象定义\n" +
  "nop.err.xlang.xdsl.node-content-not-allow-empty: 节点内容不允许为空\n" +
  "nop.err.xlang.xdsl.node-duplicate-child: 节点的子节点名重复：{tagName}\n" +
  "nop.err.xlang.xdsl.node-duplicate-child-for-map: Map节点的子节点名重复：{tagName}\n" +
  "nop.err.xlang.xdsl.node-not-allow-content: 节点不允许具有文本内容\n" +
  "nop.err.xlang.xdsl.node-unexpected-tag-name: 节点名称为[{tagName}],期望的节点名称为[{allowedNames}]\n" +
  "nop.err.xlang.xdsl.node-unique-key-value-not-allow-empty: 节点[{node}]的唯一键[{attrName}]不允许为空\n" +
  "nop.err.xlang.xdsl.not-allow-merge-between-node: 不允许两个节点之间定义合并操作，它们的合并算子不兼容\n" +
  "nop.err.xlang.xdsl.not-allow-multiple-super: 不允许存在多个x:super子节点\n" +
  "nop.err.xlang.xdsl.not-find-prototype-node: x:prototype属性所对应的节点不存在:{value}\n" +
  "nop.err.xlang.xdsl.not-find-super-node: 没有发现x:super子节点。merge-super和replace-super算子要求必须定义x:super子节点。\n" +
  "nop.err.xlang.xdsl.not-required-schema: x:schema属性所指定的schema[{schemaPath}]不是期待的[{requiredSchema}]\n" +
  "nop.err.xlang.xdsl.not-support-excel-model-loader: 不支持Excel模型加载，需要引入nop-ooxml-xlsx模块\n" +
  "nop.err.xlang.xdsl.not-supported-schema-kind: 属性[{propName}]不支持schema类型[{schemaKind}]\n" +
  "nop.err.xlang.xdsl.prop-list-item-not-map: 属性[{propName}]的值应为对象结构，不允许空值\n" +
  "nop.err.xlang.xdsl.prop-no-sub-schema-definition: 属性[{propName}]的类型为union，但是没有找到针对子类型[{subTypeValue}]的子类型定义\n" +
  "nop.err.xlang.xdsl.prop-value-not-list: 属性[{propName}]的值[{value}]不是列表类型\n" +
  "nop.err.xlang.xdsl.prop-value-not-map: 属性[{propName}]的值[{value}]不是Map类型\n" +
  "nop.err.xlang.xdsl.run-extends-result-not-node: 执行x:extends的输出结果不是XNode类型\n" +
  "nop.err.xlang.xdsl.sub-type-prop-is-empty: 子类型属性[{subTypeProp}]的值不能为空\n" +
  "nop.err.xlang.xdsl.sub-type-prop-value-not-string: 属性[{propName}]的类型为union，它必须具有文本类型的、非空的子类型属性[{subTypeProp}]\n" +
  "nop.err.xlang.xdsl.super-extends-invalid-path: 当前节点路径不是虚拟文件路径，无法使用x:extends=super配置\n" +
  "nop.err.xlang.xdsl.super-extends-no-current-path: 当前节点没有资源路径，无法确定x:extends=super所对应的模型文件\n" +
  "nop.err.xlang.xdsl.super-node-not-allow-body: x:super子节点不允许存在内容\n" +
  "nop.err.xlang.xdsl.tag-name-not-allowed: 不允许的节点名称:{tagName}],允许的名称为:{allowedNames}\n" +
  "nop.err.xlang.xdsl.undefined-child-node: 在xdef模型[{xdefNodeName}]中未定义此节点:{tagName}\n" +
  "nop.err.xlang.xdsl.undefined-meta-cfg-var: 没有定义配置变量：{configVars}\n" +
  "nop.err.xlang.xdsl.unknown-prop: 未知属性:{propName}\n" +
  "nop.err.xlang.xdsl.value-not-valid-def-type: 值[{value}]不是合法的xdef类型定义\n" +
  "nop.err.xlang.xmeta.invalid-prop-meta-prop: propMeta的属性[{propName}]的值[{value}]格式不正确\n" +
  "nop.err.xlang.xmeta.only-allow-one-top-class: 每个元数据定义文件中仅允许一个顶层类\n" +
  "nop.err.xlang.xmeta.package-member-must-be-class: 元数据定义文件中只允许java类定义，不允许引入接口或者enum\n" +
  "nop.err.xlang.xmeta.schema-define-no-name-attr: schema定义没有name属性\n" +
  "nop.err.xlang.xmeta.union-schema-no-sub-type-prop: union schema的子节点必须具有xdef:bean-tag-prop属性，通过标签名来实现类型区分。或者在union节点上增加xdef:bean-sub-type-prop配置\n" +
  "nop.err.xlang.xmeta.unknown-ref: 未知的引用定义:{refName}\n" +
  "nop.err.xlang.xmeta.unknown-type: 未定义的类型:{typeName}\n" +
  "nop.err.xlang.xpath.root-not-allow-parent-selector: 根节点不支持父节点选择符\n" +
  "nop.err.xlang.xpath.unknown-operator: 未定义的XPath选择符:{op}\n" +
  "nop.err.xlang.xpl-expr-bracket-not-match: '#[和]必须一一对应'\n" +
  "nop.err.xlang.xpl-expr-invalid-mode: Lexer状态不正确\n" +
  "nop.err.xlang.xpl-expr-not-allow-nested: 标签表达式的参数只能是普通表达式，而不允许是标签表达式\n" +
  "nop.err.xlang.xpl-expr-paren-not-match: (和)必须一一对应\n" +
  "nop.err.xlang.xpl.assign-body-only-allow-field: 标签c:assign的body参数仅允许使用field设置表达式\n" +
  "nop.err.xlang.xpl.assign-duplicate-field: 标签c:assign的body参数不允许重复的field设置表达式\n" +
  "nop.err.xlang.xpl.assign-no-fields: 标签c:assign没有指定field设置表达式\n" +
  "nop.err.xlang.xpl.attr-must-not-be-sys-identifier: 非系统变量的变量名不能以\u{24}为前缀:{value}\n" +
  "nop.err.xlang.xpl.attr-not-allow-expr: 节点属性[{attrName}]不允许是表达式:{value}\n" +
  "nop.err.xlang.xpl.attr-not-cp-expr: 属性[{attrName}]的值不是编译期表达式\n" +
  "nop.err.xlang.xpl.attr-not-identifier: 节点属性不是合法的变量名\n" +
  "nop.err.xlang.xpl.attr-not-simple-expr: 节点属性[{attrName}]不是简单表达式，不需要使用\u{24}{和}包裹:{value}\n" +
  "nop.err.xlang.xpl.attr-not-valid-class-name: 属性[{attrName}]的值[{attrValue}]不是合法的java类名\n" +
  "nop.err.xlang.xpl.attr-not-xml-name: 节点属性不是合法的XML名称\n" +
  "nop.err.xlang.xpl.attrs-expr-value-not-map: xpl:attrs的值必须是Map类型:{className}\n" +
  "nop.err.xlang.xpl.choose-child-not-conditional-expr: choose标签的子节点必须是条件表达式\n" +
  "nop.err.xlang.xpl.decorator-child-not-allow-multiple-decorated: decorator不允许多个decorated子节点\n" +
  "nop.err.xlang.xpl.decorator-child-not-allow-text-node: decorator不允许文本节点\n" +
  "nop.err.xlang.xpl.enum-no-factory-method: enum没有定义工厂方法\n" +
  "nop.err.xlang.xpl.eval-invalid-lang: eval节点的lang属性不合法：{lang}\n" +
  "nop.err.xlang.xpl.eval-not-allow-child: eval标签不允许包含子节点，只能是文本内容\n" +
  "nop.err.xlang.xpl.fn-body-is-function: '[{stdDomain}]的body体解析结果为匿名函数，body中直接写表达式即可，不需要重复函数参数声明'\n" +
  "nop.err.xlang.xpl.for-tag-not-allow-both-items-and-begin-end: for标签不允许同时定义items属性以及begin/end属性\n" +
  "nop.err.xlang.xpl.identifier-must-not-be-keyword: 变量名不能是XLang语言的关键字\n" +
  "nop.err.xlang.xpl.iif-node-child-count-not-two: c:iif节点的子节点个数必须是2\n" +
  "nop.err.xlang.xpl.import-from-and-class-both-null: import标签的from或者class属性必须不为空\n" +
  "nop.err.xlang.xpl.import-not-allow-both-lib-and-class-attr: import标签不允许同时存在from和class属性\n" +
  "nop.err.xlang.xpl.invalid-attr-expr: 属性表达式不合法：{attrName}\n" +
  "nop.err.xlang.xpl.invalid-lib-file-ext: 标签库文件的后缀名必须是xlib\n" +
  "nop.err.xlang.xpl.invalid-lib-namespace: 标签库文件名不是合法的名字空间\n" +
  "nop.err.xlang.xpl.invalid-lib-path: 非法的标签库路径\n" +
  "nop.err.xlang.xpl.invalid-type-ref: 非法的类型定义\n" +
  "nop.err.xlang.xpl.invalid-vpath-attr: 属性[attrName]的值[{value}]不是合法的虚拟路径\n" +
  "nop.err.xlang.xpl.log-tag-not-allow-child: log标签不允许包含子节点\n" +
  "nop.err.xlang.xpl.macro-tag-attr-not-static-value: 宏标签[{tagName}]的参数[{attrName}]必须是编译期可以确定的静态值\n" +
  "nop.err.xlang.xpl.missing-attr: 缺少必要的属性:{attrName}\n" +
  "nop.err.xlang.xpl.missing-slot: 缺少必要的子节点:{slotName}\n" +
  "nop.err.xlang.xpl.multiple-slot-with-same-name: 多个子节点名称重复:{tagName}\n" +
  "nop.err.xlang.xpl.not-allow-both-return-and-output-node: 不允许同时输出XNode节点和返回XNode节点\n" +
  "nop.err.xlang.xpl.not-allow-output: xpl的当前输出模式为[{outputMode}]，不允许输出文本内容\n" +
  "nop.err.xlang.xpl.not-allow-output-tag: xpl的当前为文本输出模式，不允许输出识别的XML节点\n" +
  "nop.err.xlang.xpl.not-allow-unknown-tag: 不允许使用未定义的标签:{tagName}\n" +
  "nop.err.xlang.xpl.not-custom-tag-func: 不是自定义的函数标签:{tagName}\n" +
  "nop.err.xlang.xpl.not-xml-name: 不是合法的XML名称:{value}\n" +
  "nop.err.xlang.xpl.only-allow-one-decorator-child: 不允许存在多个decorator子节点\n" +
  "nop.err.xlang.xpl.out-tag-not-allow-child: out标签不允许包含子节点\n" +
  "nop.err.xlang.xpl.parse-attr-int-fail: 解析整数类型属性失败:{attrName}={value}\n" +
  "nop.err.xlang.xpl.parse-attr-num-fail: 解析数字型属性失败:{attrName}={value}\n" +
  "nop.err.xlang.xpl.render-tag-only-in-tag-impl: xpl:slot属性仅能在标签定义内部被使用\n" +
  "nop.err.xlang.xpl.scope-args-must-be-map-expr: xpl:scopeBinding的内容必须是Map表达式\n" +
  "nop.err.xlang.xpl.script-not-allow-child: script标签不允许包含子节点，只能是文本内容\n" +
  "nop.err.xlang.xpl.tag-attr-is-mandatory: 标签[{tagName}]属性不允许为空:{attrName}\n" +
  "nop.err.xlang.xpl.tag-body-not-renderer: 标签[{tagName}]的body不是renderer类型\n" +
  "nop.err.xlang.xpl.tag-func-is-compiling: 标签[{tagName}]不支持编译期的嵌套调用，标签正在编译过程中，不允许被调用\n" +
  "nop.err.xlang.xpl.tag-func-too-many-args: 标签函数[{tagName}]的参数个数过多，最多允许[{maxCount}]个参数\n" +
  "nop.err.xlang.xpl.tag-missing-attr: 缺少必要的属性:{attrName}\n" +
  "nop.err.xlang.xpl.tag-missing-attrs: 标签缺少必要属性\n" +
  "nop.err.xlang.xpl.tag-missing-slot: 缺少必要的slot属性:{slotName}\n" +
  "nop.err.xlang.xpl.tag-no-body: 标签[{tagName}]没有声明body参数\n" +
  "nop.err.xlang.xpl.tag-no-implicit-attr: 标签[{tagName}]的隐式属性[{attrName}]为空，上下文中没有设置同名的变量\n" +
  "nop.err.xlang.xpl.tag-slot-not-renderer: 标签[{tagName}]的slot参数[{slotName}]不是renderer类型\n" +
  "nop.err.xlang.xpl.unknown-filter-op: 未定义的判别算子：{op}\n" +
  "nop.err.xlang.xpl.unknown-lib-tag: 标签库[{libPath}]中没有定义标签[{tagName}]\n" +
  "nop.err.xlang.xpl.unknown-output-mode: 非法的XPL输出模式:{outputMode}\n" +
  "nop.err.xlang.xpl.unknown-script-lang: 未知的脚本语言:{lang},目前已注册的脚本语言有:{scriptLangs}\n" +
  "nop.err.xlang.xpl.unknown-slot-arg: slot[{slotName}]不支持变量[{argName}]\n" +
  "nop.err.xlang.xpl.unknown-tag-attr: 标签[{tagName}]不支持属性:{attrName},允许的属性为{allowedNames}\n" +
  "nop.err.xlang.xpl.unknown-tag-name: 未知的标签:{tagName}\n" +
  "nop.err.xlang.xpl.unknown-tag-slot: 未知的子节点:{slotName},允许的节点名为{allowedNames}\n" +
  "nop.err.xlsx.cell-ref-out-of-range: 单元格引用超出Excel范围:cellRef={cellRef}\n" +
  "nop.err.xlsx.chart-color-resolve-fail: 解析图表颜色失败:colorName={colorName}\n" +
  "nop.err.xlsx.chart-parse-fail: 解析图表失败:chartId={chartId},partName={partName}\n" +
  "nop.err.xlsx.chart-style-parse-fail: 解析图表样式失败:parserName={parserName},elementName={elementName}\n" +
  "nop.err.xlsx.chart-theme-load-fail: 加载图表主题失败:partName={partName}\n" +
  "nop.err.xlsx.dup-print-titles: 重复的Print_Titles定义:printTitles={printTitles}\n" +
  "nop.err.xlsx.invalid-print-titles: 无效的Print_Titles定义:printTitles={printTitles}\n" +
  "nop.err.xlsx.null-package: ExcelOfficePackage不能为null\n" +
  "nop.err.xlsx.null-rel-part: 没有关联文件:type={type},relId={relId}\n" +
  "nop.err.xlsx.unknown-sheet-name: 找不到sheet名称为:{sheetName}\n" +
  "nop.err.xpl.invalid-xml-name: 不允许输出非法的XML名称:{name}\n" +
  "nop.err.xpl.this-lib-ns-only-allowed-in-tag-impl: thisLib名字空间仅能在表现的实现代码中使用\n" +
  "nop.err.xpl.xlib.node-slot-not-support-arg: bodyType为node的slot不支持arg配置\n" +
  "nop.err.xpl.xlib.not-allow-named-slot-if-default-is-used: 如果定义了名为default的slot，则不能再定义其他slot\n" +
  "nop.err.xpl.xlib.slot-name-conflict-with-attr-name: slot的变量名[slotName]与标签属性名[attrName]冲突\n" +
  "nop.err.xpl.xlib.tag-no-source-defined: 标签库没有定义内嵌的source实现，也没有外部关联的[{resourceName}]实现文件\n" +
  "nop.err.xpl.xlib.unknown-tag: 在标签库[{libPath}]中没有定义标签[{tagName}]\n" +
  "nop.err.xpt.cell-expr-ds-name: '单元格展开表达式中必须具有ds定义，格式为^dsName!fieldName: {expr}'\n" +
  "nop.err.xpt.cell-expr-result-not-one-cell: 表达式[{expr}]返回单元格个数为[{size}]，不是单个单元格\n" +
  "nop.err.xpt.col-parent-contains-loop: 表格[{sheetName}]的单元格[{cellPos}]的列父格[{colParent}]不能包含循环指向，必须构成树状结构\n" +
  "nop.err.xpt.cond-style-expr-error: 表格[{sheetName}]的单元格[{cellPos}]的条件样式规则表达式执行失败\n" +
  "nop.err.xpt.excel-read-row-count-exceed-limit: Excel表格[{sheetName}]的数据行数超过上限{maxCount}，可调大ExcelIOConfig.maxCountPerSheet或改用csv/jdbc读取\n" +
  "nop.err.xpt.invalid-cell-range-expr: 非法的单元格区间表达式\n" +
  "nop.err.xpt.invalid-col-parent: 表格[{sheetName}]的单元格[{cellPos}]的列父格[{colParent}]必须配置为列展开\n" +
  "nop.err.xpt.invalid-ds-name: 非法的数据源名称\n" +
  "nop.err.xpt.invalid-excel-formula: 非法的Excel公式:{source}\n" +
  "nop.err.xpt.invalid-field-name: 非法的字段名\n" +
  "nop.err.xpt.invalid-image-data: 图片数据不是字节数组或者IResource对象\n" +
  "nop.err.xpt.invalid-row-parent: 表格[{sheetName}]的单元格[{cellPos}]的行父格[{rowParent}]必须配置为行展开\n" +
  "nop.err.xpt.max-expand-rows-exceeded: 展开行数超过上限[{maxRows}]，为防止内存溢出已中止渲染。可调整模板 expandMaxCount\n" +
  "  或配置项 nop.report.max-expand-rows\n" +
  "nop.err.xpt.missing-var-cell: 未定义单元格变量cell\n" +
  "nop.err.xpt.missing-var-ds: 数据集[{dsName}]不存在\n" +
  "nop.err.xpt.not-support-expr-in-formula: Excel公式中不支持表达式:{expr}\n" +
  "nop.err.xpt.row-parent-contains-loop: 表格[{sheetName}]的单元格[{cellPos}]的行父格[{rowParent}]不能包含循环指向，必须构成树状结构\n" +
  "nop.err.xpt.subreport-depth-exceeded: 子报表嵌套深度超过上限[{maxDepth}]，可能存在循环引用\n" +
  "nop.err.xpt.subreport-engine-unavailable: 子报表引用需要报表引擎 bean[nopReportEngine]，当前环境未注册\n" +
  "nop.err.xpt.subreport-params-error: 单元格[{cellPos}]的子报表参数表达式必须返回 Map\n" +
  "nop.err.xpt.template-no-sheet: 报表模板[{path}]中不包含任何sheet\n" +
  "nop.err.xpt.undefined-cell-model-prop: 未定义的单元格模型的属性[{propName}]\n" +
  "nop.err.xpt.undefined-chart-model-prop: 未定义的图表模型的属性[{propName}]\n" +
  "nop.err.xpt.undefined-image-model-prop: 未定义的图片模型的属性[{propName}]\n" +
  "nop.err.xpt.unknown-report-model: 未知的报表模型：{reportName}\n" +
  "nop.err.xpt.unsupported-render-type: 不支持的报表输出类型：{renderType}\n" +
  "nop.err.xpt.unsupported-xpt-file-type: 不支持的报表文件后缀:{fileType}，允许的文件后缀名为:{allowedFileTypes}\n" +
  "nop.err.xt.circular-reference: xt转换规则存在循环引用:{path}\n" +
  "nop.err.xt.import-conflict: import冲突:id={id} 已被定义\n" +
  "nop.err.xt.mandatory-node-not-found: 强制要求的节点未找到:{xpath}\n" +
  "nop.err.xt.mapping-not-found: 未找到映射:{mappingId}\n" +
  "nop.err.xt.rule-compile-error: 规则编译失败:{ruleType}\n" +
  "nop.err.xt.template-not-found: 未找到模板:{templateId}\n" +
  "nop.err.xt.xpath-error: xpath表达式错误:{xpath}\n" +
  "nop.err.xui.form.cell-not-prop: 表单[{formId}]的字段[{cellId}]不是已定义的实体属性\n" +
  "nop.err.xui.form.cell.unknown-depend: 表单[{formId}]的字段[{cellId}]依赖了未定义的对象属性[{propName}]\n" +
  "nop.err.xui.form.unknown-prop: 表单[{formId}]引用了未定义的对象属性[{propName}]\n" +
  "nop.err.xui.grid.col-not-prop: 表格[{gridId}]的列[{colId}]不是已定义的实体属性\n" +
  "nop.err.xui.grid.col-unknown-depend: 表格[{gridId}]的字段[{colId}]依赖了未定义的对象属性[{propName}]\n" +
  "nop.err.xui.invalid-relation: 属性[{propName}]的ext:relation关联设置错误\n" +
  "nop.err.xui.ref-view-must-has-page-or-grid-or-form-attr: view配置必须指定page、form或者grid属性之一\n" +
  "nop.err.xui.ref-view-not-exists: view配置不存在：{viewPath}\n" +
  "nop.err.xui.ref-view-page-grid-form-only-allow-one-non-empty: view配置的page、form、grid属性只允许有一个非空，不能设置多个\n" +
  "nop.err.xui.unknown-form: 未定义的表单:{formId}\n" +
  "nop.err.xui.unknown-json-component-prop: 没有找到对应的json组件属性:{propName}\n" +
  "nop.xui.unknown-grid: 未定义的表格:{gridId}\n" +
  "nop.xui.unknown-page: 未定义的页面:{pageId}\n" +
  ""

///|
///文本常量 i18n_text_101
let i18n_text_101 : String = "dict:\n" +
  "  label:\n" +
  "    auth/gender: Gender\n" +
  "    auth/login-status: Login Status\n" +
  "    auth/login-type: Login Type\n" +
  "    auth/resource-type: Resource Type\n" +
  "    auth/tenant-status: Tenant Status\n" +
  "    auth/user-status: User Status\n" +
  "    auth/user-type: User Type\n" +
  "\n" +
  "dict.option.label:\n" +
  "  auth/gender:\n" +
  "    1: Male\n" +
  "    2: Female\n" +
  "\n" +
  "  auth/login-status:\n" +
  "    1: Online\n" +
  "    2: Offline\n" +
  "\n" +
  "  auth/login-type:\n" +
  "    1: UserName-Password\n" +
  "    2: Email-Password\n" +
  "    3: Phone-Password\n" +
  "    4: SSO\n" +
  "\n" +
  "  auth/logout-type:\n" +
  "    0: None\n" +
  "    1: Logout\n" +
  "    2: Expired\n" +
  "    3: Killed\n" +
  "    4: Relogin\n" +
  "    5: SSO callback\n" +
  "\n" +
  "  auth/resource-type:\n" +
  "    TOPM: Top Menu\n" +
  "    SUBM: Sub Menu\n" +
  "    FNPT: FunctionPoint\n" +
  "\n" +
  "  auth/tenant-status:\n" +
  "    1: Normal\n" +
  "    0: Disabled\n" +
  "    -1: Abandoned\n" +
  "\n" +
  "  auth/user-status:\n" +
  "    0: Suspended\n" +
  "    1: Active\n" +
  "    2: Disabled\n" +
  "\n" +
  "  auth/user-type:\n" +
  "    1: Normal\n" +
  "    100: External"

///|
///文本常量 i18n_text_102
let i18n_text_102 : String = "entity:\n" +
  "  label:\n" +
  "    NopSysBroadcastEvent: Broadcast Event Stream\n" +
  "    NopSysChangeLog: Change Log\n" +
  "    NopSysCheckerRecord: Maker Checker Record\n" +
  "    NopSysClusterLeader: Cluster Leader\n" +
  "    NopSysCodeRule: Code Rule\n" +
  "    NopSysCompactExtField: Compact Ext Field\n" +
  "    NopSysDict: Dictionary\n" +
  "    NopSysDictOption: Dictionay Item\n" +
  "    NopSysEvent: System Event\n" +
  "    NopSysExtField: Extension Field\n" +
  "    NopSysI18n: I18n Message\n" +
  "    NopSysLock: Lock\n" +
  "    NopSysNoticeTemplate: Notice Template\n" +
  "    NopSysObjTag: Obj Tag\n" +
  "    NopSysSequence: Sequence\n" +
  "    NopSysServiceInstance: Instance ID\n" +
  "    NopSysTag: Tag\n" +
  "    NopSysUserVariable: User Variable\n" +
  "    NopSysVariable: System Variable\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopSysBroadcastEvent:\n" +
  "      eventId: Event ID\n" +
  "      eventTopic: Event Topic\n" +
  "      eventName: Event Name\n" +
  "      eventHeaders: Headers\n" +
  "      eventData: Data\n" +
  "      selection: Field Selections\n" +
  "      eventTime: Event Time\n" +
  "      bizObjName: BizObjName\n" +
  "      bizKey: BizKey\n" +
  "      bizDate: Biz Date\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopSysChangeLog:\n" +
  "      sid: SID\n" +
  "      bizObjName: BizObjName\n" +
  "      objId: ObjId\n" +
  "      bizKey: BizKey\n" +
  "      operationName: Operation Name\n" +
  "      propName: Prop Name\n" +
  "      oldValue: Old Value\n" +
  "      newValue: New Value\n" +
  "      changeTime: Change Time\n" +
  "      appId: App ID\n" +
  "      operatorId: Operator ID\n" +
  "      approverId: Approver ID\n" +
  "    NopSysCheckerRecord:\n" +
  "      sid: SID\n" +
  "      bizObjName: Biz Object Name\n" +
  "      bizObjId: Biz Object ID\n" +
  "      makerId: Maker ID\n" +
  "      makerName: Maker Name\n" +
  "      requestAction: Request Action\n" +
  "      requestData: Request Data\n" +
  "      requestTime: Request Time\n" +
  "      checkerId: Checker ID\n" +
  "      checkerName: Checker Name\n" +
  "      checkTime: Check Time\n" +
  "      tryResult: Try Result\n" +
  "      inputPage: Input Page\n" +
  "      status: Status\n" +
  "      cancelAction: Cancel Action\n" +
  "      cbErrCode: Callback Error Code\n" +
  "      ceErrMsg: Callback Error Message\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopSysClusterLeader:\n" +
  "      clusterId: Cluster ID\n" +
  "      leaderId: Leader ID\n" +
  "      leaderAdder: Leader Addr\n" +
  "      leaderEpoch: Leader Epoch\n" +
  "      electTime: Elect Time\n" +
  "      expireAt: Expire At\n" +
  "      refreshTime: Refresh Time\n" +
  "      version: Version\n" +
  "      appName: App Name\n" +
  "    NopSysCodeRule:\n" +
  "      sid: SID\n" +
  "      name: Name\n" +
  "      displayName: Display Name\n" +
  "      codePattern: Code Pattern\n" +
  "      seqName: Seq Name\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopSysCompactExtField:\n" +
  "      sid: SID\n" +
  "      entityName: Entity Name\n" +
  "      propName: Property Name\n" +
  "      position: Position\n" +
  "      displayName: Display Name\n" +
  "      dictName: Dictionary Name\n" +
  "      defaultValue: Default Value\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopSysDict:\n" +
  "      sid: SID\n" +
  "      dictName: Name\n" +
  "      displayName: Display Name\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dictOptions: null\n" +
  "    NopSysDictOption:\n" +
  "      sid: SID\n" +
  "      dictId: Dictionary\n" +
  "      label: Label\n" +
  "      value: Value\n" +
  "      codeValue: Code\n" +
  "      groupName: Group\n" +
  "      isInternal: Is Internal\n" +
  "      isDeprecated: Is Parent\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      dict: Dictionary\n" +
  "      dict.displayName: Dictionary\n" +
  "    NopSysEvent:\n" +
  "      eventId: Event ID\n" +
  "      eventTopic: Event Topic\n" +
  "      eventName: Event Name\n" +
  "      eventHeaders: Headers\n" +
  "      eventData: Data\n" +
  "      selection: Field Selections\n" +
  "      eventTime: Event Time\n" +
  "      eventStatus: Event Status\n" +
  "      eventStatus_label: null\n" +
  "      processTime: Process Time\n" +
  "      scheduleTime: Schedule Time\n" +
  "      bizObjName: BizObjName\n" +
  "      bizKey: BizKey\n" +
  "      bizDate: Biz Date\n" +
  "      partitionIndex: Partition Index\n" +
  "      retryTimes: Retry Times\n" +
  "      leaseOwner: Lease Owner\n" +
  "      leaseExpireTime: Lease Expire Time\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopSysExtField:\n" +
  "      entityName: Entity Name\n" +
  "      entityId: Entity ID\n" +
  "      fieldName: Field Name\n" +
  "      fieldType: Field Type\n" +
  "      decimalScale: Decimal Scale\n" +
  "      decimalValue: Decimal Value\n" +
  "      dateValue: Date Value\n" +
  "      timestampValue: Timestamp Value\n" +
  "      stringValue: String Value\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopSysI18n:\n" +
  "      i18nKey: I18n Key\n" +
  "      i18nLocale: Locale\n" +
  "      i18nLocale_label: null\n" +
  "      value: Value\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopSysLock:\n" +
  "      lockName: Lock Name\n" +
  "      lockGroup: Lock Group\n" +
  "      lockTime: Lock Time\n" +
  "      expireAt: Expire At\n" +
  "      lockReason: Lock Reason\n" +
  "      holderId: Holder ID\n" +
  "      holderAdder: Holder Addr\n" +
  "      appId: App ID\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopSysNoticeTemplate:\n" +
  "      sid: SID\n" +
  "      name: Name\n" +
  "      tplType: Type\n" +
  "      content: Content\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      extFields: null\n" +
  "    NopSysObjTag:\n" +
  "      bizObjId: Biz Obj ID\n" +
  "      bizObjName: Biz Obj Name\n" +
  "      tagId: Tag ID\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      tag: Tag\n" +
  "    NopSysSequence:\n" +
  "      seqName: Name\n" +
  "      seqType: Type\n" +
  "      isUuid: Is UUID\n" +
  "      nextValue: Next Value\n" +
  "      stepSize: Step Size\n" +
  "      cacheSize: Cache Size\n" +
  "      maxValue: Max Value\n" +
  "      resetType: Reset Type\n" +
  "      delFlag: Deleted\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopSysServiceInstance:\n" +
  "      instanceId: Instance ID\n" +
  "      serviceName: Service Name\n" +
  "      clusterName: Cluster Name\n" +
  "      groupName: Group Name\n" +
  "      tagsText: Tags\n" +
  "      serverAddr: Server Addr\n" +
  "      serverPort: Server Port\n" +
  "      weight: Weight\n" +
  "      metaData: Meta Data\n" +
  "      isHealthy: Is Healthy\n" +
  "      isEnabled: Is Enabled\n" +
  "      isEphemeral: Is Ephemeral\n" +
  "      version: Version\n" +
  "      createTime: Create Time\n" +
  "      updateTime: Update Time\n" +
  "    NopSysTag:\n" +
  "      sid: SID\n" +
  "      name: Name\n" +
  "      description: Description\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "    NopSysUserVariable:\n" +
  "      userId: User ID\n" +
  "      varName: Var Name\n" +
  "      varValue: Var Value\n" +
  "      stdDomain: Std Domain\n" +
  "      varType: Var Type\n" +
  "      varType_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopSysVariable:\n" +
  "      varName: Var Name\n" +
  "      varValue: Var Value\n" +
  "      stdDomain: Std Domain\n" +
  "      varType: Var Type\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "dict:\n" +
  "  label:\n" +
  "    core/sys-event-status: Sys Event Status\n" +
  ""

///|
///文本常量 i18n_text_103
let i18n_text_103 : String = "\n" +
  "\"x:extends\": _nop-sys.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_104
let i18n_text_104 : String = "entity:\n" +
  "  label:\n" +
  "    NopSysBroadcastEvent: 广播事件流\n" +
  "    NopSysChangeLog: 变更跟踪日志\n" +
  "    NopSysCheckerRecord: MakerChecker审批记录\n" +
  "    NopSysClusterLeader: 集群选举\n" +
  "    NopSysCodeRule: 编码规则\n" +
  "    NopSysCompactExtField: 紧凑扩展字段配置\n" +
  "    NopSysDict: 字典表\n" +
  "    NopSysDictOption: 字典明细\n" +
  "    NopSysEvent: 普通事件队列\n" +
  "    NopSysExtField: 扩展字段\n" +
  "    NopSysI18n: 多语言消息\n" +
  "    NopSysLock: 资源锁\n" +
  "    NopSysNoticeTemplate: 通知模板\n" +
  "    NopSysObjTag: 对象标签\n" +
  "    NopSysSequence: 序列号\n" +
  "    NopSysServiceInstance: 服务实例\n" +
  "    NopSysTag: 标签\n" +
  "    NopSysUserVariable: 用户变量\n" +
  "    NopSysVariable: 系统变量\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopSysBroadcastEvent:\n" +
  "      bizDate: 业务日期\n" +
  "      bizKey: 业务标识\n" +
  "      bizObjName: 业务对象名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      eventData: 数据\n" +
  "      eventHeaders: 事件元数据\n" +
  "      eventId: 事件ID\n" +
  "      eventName: 事件名称\n" +
  "      eventTime: 事件时间\n" +
  "      eventTopic: 事件主题\n" +
  "      selection: 字段选择\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysChangeLog:\n" +
  "      appId: 应用ID\n" +
  "      approverId: 审核人\n" +
  "      bizKey: 业务键\n" +
  "      bizObjName: 业务对象\n" +
  "      changeTime: 变更时间\n" +
  "      newValue: 新值\n" +
  "      objId: 对象ID\n" +
  "      oldValue: 旧值\n" +
  "      operationName: 业务操作\n" +
  "      operatorId: 操作人\n" +
  "      propName: 属性名\n" +
  "      sid: 主键\n" +
  "    NopSysCheckerRecord:\n" +
  "      bizObjId: 业务对象ID\n" +
  "      bizObjName: 业务对象名\n" +
  "      cancelAction: 取消方法\n" +
  "      cbErrCode: 回调错误码\n" +
  "      ceErrMsg: 回调错误消息\n" +
  "      checkTime: 审批时间\n" +
  "      checkerId: 审批人ID\n" +
  "      checkerName: 审批人\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      inputPage: 输入页面\n" +
  "      makerId: 请求发起人ID\n" +
  "      makerName: 请求发起人\n" +
  "      remark: 备注\n" +
  "      requestAction: 请求操作\n" +
  "      requestData: 请求数据\n" +
  "      requestTime: 请求时间\n" +
  "      sid: 主键\n" +
  "      status: 审批状态\n" +
  "      tryResult: 请求结果\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysClusterLeader:\n" +
  "      appName: 应用名\n" +
  "      clusterId: 集群ID\n" +
  "      electTime: 选举时间\n" +
  "      expireAt: 过期时间\n" +
  "      leaderAdder: 主服务器地址\n" +
  "      leaderEpoch: 选举世代\n" +
  "      leaderId: 主服务器ID\n" +
  "      refreshTime: 刷新时间\n" +
  "      version: 修改版本\n" +
  "    NopSysCodeRule:\n" +
  "      codePattern: 编码模式\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      displayName: 显示名称\n" +
  "      name: 名称\n" +
  "      remark: 备注\n" +
  "      seqName: 序列号名称\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysCompactExtField:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      defaultValue: 默认值\n" +
  "      delFlag: 删除标识\n" +
  "      dictName: 字典名\n" +
  "      displayName: 显示名\n" +
  "      entityName: 实体名\n" +
  "      position: 位置\n" +
  "      propName: 属性名\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysDict:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      dictName: 字典名\n" +
  "      dictOptions: null\n" +
  "      displayName: 显示名\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysDictOption:\n" +
  "      codeValue: 内部编码\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      dict: 字典\n" +
  "      dict.displayName: 字典\n" +
  "      dictId: 字典ID\n" +
  "      groupName: 分组名\n" +
  "      isDeprecated: 是否已废弃\n" +
  "      isInternal: 是否内部\n" +
  "      label: 显示名\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      value: 值\n" +
  "      version: 数据版本\n" +
  "    NopSysEvent:\n" +
  "      bizDate: 业务日期\n" +
  "      bizKey: 业务标识\n" +
  "      bizObjName: 业务对象名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      eventData: 数据\n" +
  "      eventHeaders: 事件元数据\n" +
  "      eventId: 事件ID\n" +
  "      eventName: 事件名称\n" +
  "      eventStatus: 事件状态\n" +
  "      eventStatus_label: 事件状态\n" +
  "      eventTime: 事件时间\n" +
  "      eventTopic: 事件主题\n" +
  "      leaseExpireTime: 租约过期时间\n" +
  "      leaseOwner: 租约持有者\n" +
  "      partitionIndex: 数据分区\n" +
  "      processTime: 处理时间\n" +
  "      retryTimes: 重试次数\n" +
  "      scheduleTime: 调度时间\n" +
  "      selection: 字段选择\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysExtField:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dateValue: 日期值\n" +
  "      decimalScale: 浮点精度\n" +
  "      decimalValue: 浮点值\n" +
  "      entityId: 实体ID\n" +
  "      entityName: 实体名\n" +
  "      fieldName: 字段名\n" +
  "      fieldType: 字段类型\n" +
  "      remark: 备注\n" +
  "      stringValue: 字符串值\n" +
  "      timestampValue: 时间点值\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysI18n:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      i18nKey: 字符串Key\n" +
  "      i18nLocale: 语言\n" +
  "      i18nLocale_label: 语言\n" +
  "      remark: 备注\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      value: 值\n" +
  "      version: 数据版本\n" +
  "    NopSysLock:\n" +
  "      appId: 应用ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      expireAt: 过期时间\n" +
  "      holderAdder: 持有者地址\n" +
  "      holderId: 锁的持有者\n" +
  "      lockGroup: 分组\n" +
  "      lockName: 锁名称\n" +
  "      lockReason: 锁定原因\n" +
  "      lockTime: 锁定时间\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysNoticeTemplate:\n" +
  "      content: 模板内容\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      extFields: null\n" +
  "      name: 名称\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      tplType: 模板类型\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysObjTag:\n" +
  "      bizObjId: 对象ID\n" +
  "      bizObjName: 对象名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      tag: 标签\n" +
  "      tagId: 标签ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysSequence:\n" +
  "      cacheSize: 缓存个数\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      delFlag: 删除标识\n" +
  "      isUuid: 是否UUID\n" +
  "      maxValue: 最大值\n" +
  "      nextValue: 下一个值\n" +
  "      remark: 备注\n" +
  "      resetType: 重置方式\n" +
  "      seqName: 名称\n" +
  "      seqType: 类型\n" +
  "      stepSize: 步长\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysServiceInstance:\n" +
  "      clusterName: 集群名\n" +
  "      createTime: 创建时间\n" +
  "      groupName: 分组名\n" +
  "      instanceId: 服务实例ID\n" +
  "      isEnabled: 是否启用\n" +
  "      isEphemeral: 是否临时\n" +
  "      isHealthy: 是否健康\n" +
  "      metaData: 扩展数据\n" +
  "      serverAddr: 服务地址\n" +
  "      serverPort: 服务端口\n" +
  "      serviceName: 服务名\n" +
  "      tagsText: 标签\n" +
  "      updateTime: 修改时间\n" +
  "      version: 数据版本\n" +
  "      weight: 权重\n" +
  "    NopSysTag:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      description: 描述\n" +
  "      name: 名称\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopSysUserVariable:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      remark: 备注\n" +
  "      stdDomain: 变量域\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      userId: 用户ID\n" +
  "      varName: 变量名\n" +
  "      varType: 变量类型\n" +
  "      varType_label: 变量类型\n" +
  "      varValue: 变量值\n" +
  "      version: 数据版本\n" +
  "    NopSysVariable:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      remark: 备注\n" +
  "      stdDomain: 变量域\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      varName: 变量名\n" +
  "      varType: 变量类型\n" +
  "      varValue: 变量值\n" +
  "      version: 数据版本\n" +
  ""

///|
///文本常量 i18n_text_105
let i18n_text_105 : String = "\n" +
  "\"x:extends\": _nop-sys.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_106
let i18n_text_106 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopSysBroadcastEvent:mutation:\n" +
  "      displayName: Modify Broadcast Event Stream\n" +
  "    FNPT:NopSysBroadcastEvent:query:\n" +
  "      displayName: Query Broadcast Event Stream\n" +
  "    FNPT:NopSysChangeLog:mutation:\n" +
  "      displayName: Modify Change Log\n" +
  "    FNPT:NopSysChangeLog:query:\n" +
  "      displayName: Query Change Log\n" +
  "    FNPT:NopSysCheckerRecord:mutation:\n" +
  "      displayName: Modify Maker Checker Record\n" +
  "    FNPT:NopSysCheckerRecord:query:\n" +
  "      displayName: Query Maker Checker Record\n" +
  "    FNPT:NopSysClusterLeader:mutation:\n" +
  "      displayName: Modify Cluster Leader\n" +
  "    FNPT:NopSysClusterLeader:query:\n" +
  "      displayName: Query Cluster Leader\n" +
  "    FNPT:NopSysCodeRule:mutation:\n" +
  "      displayName: Modify Code Rule\n" +
  "    FNPT:NopSysCodeRule:query:\n" +
  "      displayName: Query Code Rule\n" +
  "    FNPT:NopSysCompactExtField:mutation:\n" +
  "      displayName: Modify Compact Ext Field\n" +
  "    FNPT:NopSysCompactExtField:query:\n" +
  "      displayName: Query Compact Ext Field\n" +
  "    FNPT:NopSysDict:mutation:\n" +
  "      displayName: Modify Dictionary\n" +
  "    FNPT:NopSysDict:query:\n" +
  "      displayName: Query Dictionary\n" +
  "    FNPT:NopSysDictOption:mutation:\n" +
  "      displayName: Modify Dictionay Item\n" +
  "    FNPT:NopSysDictOption:query:\n" +
  "      displayName: Query Dictionay Item\n" +
  "    FNPT:NopSysEvent:mutation:\n" +
  "      displayName: Modify System Event\n" +
  "    FNPT:NopSysEvent:query:\n" +
  "      displayName: Query System Event\n" +
  "    FNPT:NopSysExtField:mutation:\n" +
  "      displayName: Modify Extension Field\n" +
  "    FNPT:NopSysExtField:query:\n" +
  "      displayName: Query Extension Field\n" +
  "    FNPT:NopSysI18n:mutation:\n" +
  "      displayName: Modify I18n Message\n" +
  "    FNPT:NopSysI18n:query:\n" +
  "      displayName: Query I18n Message\n" +
  "    FNPT:NopSysLock:mutation:\n" +
  "      displayName: Modify Lock\n" +
  "    FNPT:NopSysLock:query:\n" +
  "      displayName: Query Lock\n" +
  "    FNPT:NopSysNoticeTemplate:mutation:\n" +
  "      displayName: Modify Notice Template\n" +
  "    FNPT:NopSysNoticeTemplate:query:\n" +
  "      displayName: Query Notice Template\n" +
  "    FNPT:NopSysObjTag:mutation:\n" +
  "      displayName: Modify Obj Tag\n" +
  "    FNPT:NopSysObjTag:query:\n" +
  "      displayName: Query Obj Tag\n" +
  "    FNPT:NopSysSequence:mutation:\n" +
  "      displayName: Modify Sequence\n" +
  "    FNPT:NopSysSequence:query:\n" +
  "      displayName: Query Sequence\n" +
  "    FNPT:NopSysServiceInstance:mutation:\n" +
  "      displayName: Modify Instance ID\n" +
  "    FNPT:NopSysServiceInstance:query:\n" +
  "      displayName: Query Instance ID\n" +
  "    FNPT:NopSysTag:mutation:\n" +
  "      displayName: Modify Tag\n" +
  "    FNPT:NopSysTag:query:\n" +
  "      displayName: Query Tag\n" +
  "    FNPT:NopSysUserVariable:mutation:\n" +
  "      displayName: Modify User Variable\n" +
  "    FNPT:NopSysUserVariable:query:\n" +
  "      displayName: Query User Variable\n" +
  "    FNPT:NopSysVariable:mutation:\n" +
  "      displayName: Modify System Variable\n" +
  "    FNPT:NopSysVariable:query:\n" +
  "      displayName: Query System Variable\n" +
  "    NopSysBroadcastEvent-main:\n" +
  "      displayName: Broadcast Event Stream\n" +
  "    NopSysChangeLog-main:\n" +
  "      displayName: Change Log\n" +
  "    NopSysCheckerRecord-main:\n" +
  "      displayName: Maker Checker Record\n" +
  "    NopSysClusterLeader-main:\n" +
  "      displayName: Cluster Leader\n" +
  "    NopSysCodeRule-main:\n" +
  "      displayName: Code Rule\n" +
  "    NopSysCompactExtField-main:\n" +
  "      displayName: Compact Ext Field\n" +
  "    NopSysDict-main:\n" +
  "      displayName: Dictionary\n" +
  "    NopSysDictOption-main:\n" +
  "      displayName: Dictionay Item\n" +
  "    NopSysEvent-main:\n" +
  "      displayName: System Event\n" +
  "    NopSysExtField-main:\n" +
  "      displayName: Extension Field\n" +
  "    NopSysI18n-main:\n" +
  "      displayName: I18n Message\n" +
  "    NopSysLock-main:\n" +
  "      displayName: Lock\n" +
  "    NopSysNoticeTemplate-main:\n" +
  "      displayName: Notice Template\n" +
  "    NopSysObjTag-main:\n" +
  "      displayName: Obj Tag\n" +
  "    NopSysSequence-main:\n" +
  "      displayName: Sequence\n" +
  "    NopSysServiceInstance-main:\n" +
  "      displayName: Instance ID\n" +
  "    NopSysTag-main:\n" +
  "      displayName: Tag\n" +
  "    NopSysUserVariable-main:\n" +
  "      displayName: User Variable\n" +
  "    NopSysVariable-main:\n" +
  "      displayName: System Variable\n" +
  "    test-orm-nop-sys:\n" +
  "      displayName: Test nop-sys\n" +
  ""

///|
///文本常量 i18n_text_107
let i18n_text_107 : String = "\n" +
  "\"x:extends\": _nop-sys-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_108
let i18n_text_108 : String = "entity:\n" +
  "  label:\n" +
  "    NopTaskDefinition: TaskFlow Definition\n" +
  "    NopTaskDefinitionAuth: TaskFlow Definition Auth\n" +
  "    NopTaskInstance: TaskFlow Instance\n" +
  "    NopTaskStepInstance: TaskFlow Step Instance\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopTaskDefinition:\n" +
  "      taskDefId: Definition ID\n" +
  "      taskName: TaskFlow Name\n" +
  "      taskVersion: TaskFlow Version\n" +
  "      displayName: DisplayName\n" +
  "      description: Description\n" +
  "      modelText: Model Text\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      definitionAuths: Definition Auths\n" +
  "    NopTaskDefinitionAuth:\n" +
  "      sid: SID\n" +
  "      taskDefId: Definition ID\n" +
  "      actorType: Actor Type\n" +
  "      actorId: Actor ID\n" +
  "      actorDeptId: Actor Dept ID\n" +
  "      actorName: Actor Name\n" +
  "      allowEdit: Allow Edit\n" +
  "      allowManage: Allow Manage\n" +
  "      allowStart: Allow Start\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      taskDefinition: TaskFlow Definition\n" +
  "      taskDefinition.displayName: TaskFlow Definition\n" +
  "    NopTaskInstance:\n" +
  "      taskInstanceId: TaskFlow ID\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      taskName: TaskFlow Name\n" +
  "      taskVersion: TaskFlow Version\n" +
  "      taskInputs: Task Inputs\n" +
  "      taskGroup: TaskFlow Group\n" +
  "      startTime: Start Time\n" +
  "      endTime: End Time\n" +
  "      dueTime: Due Time\n" +
  "      bizKey: BizKey\n" +
  "      bizObjName: BizObjName\n" +
  "      bizObjId: BizObjId\n" +
  "      parentTaskName: Parent Flow Name\n" +
  "      parentTaskVersion: Parent Flow Version\n" +
  "      parentTaskId: Parent Flow ID\n" +
  "      parentStepId: Parent Step ID\n" +
  "      starterId: Starter ID\n" +
  "      starterName: Starter Name\n" +
  "      starterDeptId: Starter Dept ID\n" +
  "      managerType: Manager Type\n" +
  "      managerDeptId: Manager Dept ID\n" +
  "      managerName: Manager Name\n" +
  "      managerId: Manager ID\n" +
  "      priority: Priority\n" +
  "      signalText: Signal Set\n" +
  "      tagText: Tags\n" +
  "      jobInstanceId: Job Id\n" +
  "      workerId: Worker Id\n" +
  "      errCode: Error Code\n" +
  "      errMsg: Error Message\n" +
  "      errorBeanData: Error Bean Data\n" +
  "      errorStack: Error Stack\n" +
  "      parentTaskInstance: Parent TaskFlow\n" +
  "      steps: null\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "    NopTaskStepInstance:\n" +
  "      stepInstanceId: Step ID\n" +
  "      stepType: Step Type\n" +
  "      stepName: Step Name\n" +
  "      displayName: Display Name\n" +
  "      stepPath: Step Path\n" +
  "      stepStatus: Status\n" +
  "      stepStatus_label: null\n" +
  "      taskInstanceId: TaskFlow ID\n" +
  "      subTaskId: Sub Flow ID\n" +
  "      subTaskName: Sub Flow Name\n" +
  "      subTaskVersion: Sub Flow Version\n" +
  "      startTime: Start Time\n" +
  "      finishTime: Finish Time\n" +
  "      dueTime: Due Time\n" +
  "      nextRetryTime: Next Retry Time\n" +
  "      retryCount: Retry Count\n" +
  "      internal: Internal\n" +
  "      parentStepId: Parent Step ID\n" +
  "      workerId: Worker ID\n" +
  "      runId: Run Id\n" +
  "      bodyStepIndex: Body Step Index\n" +
  "      stateBeanData: State Bean Data\n" +
  "      errCode: Error Code\n" +
  "      errMsg: Error Message\n" +
  "      priority: Priority\n" +
  "      tagText: Tags\n" +
  "      errorBeanData: Error Bean Data\n" +
  "      errorStack: Error Stack\n" +
  "      taskInstance: TaskFlow Instance\n" +
  "      subTaskInstance: Sub TaskFlow Instance\n" +
  "      parentStepInstance: Parent  Step\n" +
  "      childSteps: Child Steps\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "dict:\n" +
  "  label:\n" +
  "    task/task-step-status: TaskFlow Step Status\n" +
  "    task/task-status: TaskFlow Status\n" +
  "    task/task-def-status: TaskFlow Definition Status\n" +
  ""

///|
///文本常量 i18n_text_109
let i18n_text_109 : String = "\n" +
  "\"x:extends\": _nop-task.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_110
let i18n_text_110 : String = "entity:\n" +
  "  label:\n" +
  "    NopTaskDefinition: 逻辑流模型定义\n" +
  "    NopTaskDefinitionAuth: 逻辑流定义权限\n" +
  "    NopTaskInstance: 逻辑流实例\n" +
  "    NopTaskStepInstance: 逻辑流步骤实例\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopTaskDefinition:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      definitionAuths: 逻辑流定义权限\n" +
  "      description: 描述\n" +
  "      displayName: 显示名称\n" +
  "      modelText: 模型文本\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      taskDefId: 主键\n" +
  "      taskName: 逻辑流名称\n" +
  "      taskVersion: 逻辑流版本\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopTaskDefinitionAuth:\n" +
  "      actorDeptId: 参与者部门ID\n" +
  "      actorId: 参与者ID\n" +
  "      actorName: 参与者名称\n" +
  "      actorType: 参与者类型\n" +
  "      allowEdit: 允许编辑\n" +
  "      allowManage: 允许管理\n" +
  "      allowStart: 允许启动\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      taskDefId: 工作流定义ID\n" +
  "      taskDefinition: 逻辑流定义\n" +
  "      taskDefinition.displayName: 逻辑流定义\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopTaskInstance:\n" +
  "      bizKey: 业务唯一键\n" +
  "      bizObjId: 业务对象ID\n" +
  "      bizObjName: 业务对象名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dueTime: 完成时限\n" +
  "      endTime: 结束时间\n" +
  "      errCode: 错误码\n" +
  "      errMsg: 错误消息\n" +
  "      errorBeanData: 错误Bean数据\n" +
  "      errorStack: 错误堆栈\n" +
  "      jobInstanceId: Job ID\n" +
  "      managerDeptId: 管理者单位ID\n" +
  "      managerId: 管理者ID\n" +
  "      managerName: 管理者\n" +
  "      managerType: 管理者类型\n" +
  "      parentStepId: 父流程步骤ID\n" +
  "      parentTaskId: 父流程ID\n" +
  "      parentTaskInstance: 父流程\n" +
  "      parentTaskName: 父流程名称\n" +
  "      parentTaskVersion: 父流程版本\n" +
  "      priority: 优先级\n" +
  "      remark: 备注\n" +
  "      signalText: 信号集合\n" +
  "      startTime: 启动时间\n" +
  "      starterDeptId: 启动人单位ID\n" +
  "      starterId: 启动人ID\n" +
  "      starterName: 启动人\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      steps: null\n" +
  "      tagText: 标签\n" +
  "      taskGroup: 逻辑流分组\n" +
  "      taskInputs: 逻辑流参数\n" +
  "      taskInstanceId: 主键\n" +
  "      taskName: 逻辑流名称\n" +
  "      taskVersion: 逻辑流版本\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      workerId: Worker ID\n" +
  "    NopTaskStepInstance:\n" +
  "      bodyStepIndex: 步骤下标\n" +
  "      childSteps: 子步骤集合\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 步骤显示名称\n" +
  "      dueTime: 到期时间\n" +
  "      errCode: 错误码\n" +
  "      errMsg: 错误消息\n" +
  "      errorBeanData: 错误Bean数据\n" +
  "      errorStack: 错误堆栈\n" +
  "      finishTime: 结束时间\n" +
  "      internal: 是否内部\n" +
  "      nextRetryTime: 下次重试时间\n" +
  "      parentStepId: 父步骤ID\n" +
  "      parentStepInstance: 父步骤实例\n" +
  "      priority: 优先级\n" +
  "      remark: 备注\n" +
  "      retryCount: 已重试次数\n" +
  "      runId: 运行ID\n" +
  "      startTime: 开始时间\n" +
  "      stateBeanData: 状态数据\n" +
  "      stepInstanceId: 步骤ID\n" +
  "      stepName: 步骤名称\n" +
  "      stepPath: 步骤路径\n" +
  "      stepStatus: 状态\n" +
  "      stepStatus_label: 状态\n" +
  "      stepType: 步骤类型\n" +
  "      subTaskId: 子流程ID\n" +
  "      subTaskInstance: 子流程实例\n" +
  "      subTaskName: 子流程名称\n" +
  "      subTaskVersion: 子流程版本\n" +
  "      tagText: 标签\n" +
  "      taskInstance: 逻辑流实例\n" +
  "      taskInstanceId: 逻辑流实例ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      workerId: 工作者ID\n" +
  ""

///|
///文本常量 i18n_text_111
let i18n_text_111 : String = "\n" +
  "\"x:extends\": _nop-task.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_112
let i18n_text_112 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopTaskDefinition:mutation:\n" +
  "      displayName: Modify TaskFlow Definition\n" +
  "    FNPT:NopTaskDefinition:query:\n" +
  "      displayName: Query TaskFlow Definition\n" +
  "    FNPT:NopTaskDefinitionAuth:mutation:\n" +
  "      displayName: Modify TaskFlow Definition Auth\n" +
  "    FNPT:NopTaskDefinitionAuth:query:\n" +
  "      displayName: Query TaskFlow Definition Auth\n" +
  "    FNPT:NopTaskInstance:mutation:\n" +
  "      displayName: Modify TaskFlow Instance\n" +
  "    FNPT:NopTaskInstance:query:\n" +
  "      displayName: Query TaskFlow Instance\n" +
  "    FNPT:NopTaskStepInstance:mutation:\n" +
  "      displayName: Modify TaskFlow Step Instance\n" +
  "    FNPT:NopTaskStepInstance:query:\n" +
  "      displayName: Query TaskFlow Step Instance\n" +
  "    NopTaskDefinition-main:\n" +
  "      displayName: TaskFlow Definition\n" +
  "    NopTaskDefinitionAuth-main:\n" +
  "      displayName: TaskFlow Definition Auth\n" +
  "    NopTaskInstance-main:\n" +
  "      displayName: TaskFlow Instance\n" +
  "    NopTaskStepInstance-main:\n" +
  "      displayName: TaskFlow Step Instance\n" +
  "    test-orm-nop-task:\n" +
  "      displayName: Test nop-task\n" +
  ""

///|
///文本常量 i18n_text_113
let i18n_text_113 : String = "\n" +
  "\"x:extends\": _nop-task-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_114
let i18n_text_114 : String = "entity:\n" +
  "  label:\n" +
  "    NopTccBranchRecord: TCC Branch Record\n" +
  "    NopTccRecord: TCC Transaction\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopTccBranchRecord:\n" +
  "      branchId: Branch ID\n" +
  "      txnId: Transaction ID\n" +
  "      branchNo: Branch No\n" +
  "      parentBranchId: Parent Branch ID\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      expireTime: Expire Time\n" +
  "      serviceName: Service Name\n" +
  "      serviceMethod: Service Method\n" +
  "      confirmMethod: Confirm Method\n" +
  "      cancelMethod: Cancel Method\n" +
  "      requestData: Request Data\n" +
  "      errorCode: Error Code\n" +
  "      errorMessage: Error Message\n" +
  "      errorStack: Error Stack\n" +
  "      beginTime: Begin Time\n" +
  "      endTime: End Time\n" +
  "      commitErrorCode: Commit Error Code\n" +
  "      commitErrorMessage: Commit Error Message\n" +
  "      commitErrorStack: Commit Error Stack\n" +
  "      cancelErrorCode: Cancel Error Code\n" +
  "      cancelErrorMessage: Cancel Error Message\n" +
  "      cancelErrorStack: Cancel Error Stack\n" +
  "      retryTimes: Retry Times\n" +
  "      maxRetryTimes: Max Retry Times\n" +
  "      nextRetryTime: Next Retry Time\n" +
  "      version: Version\n" +
  "      createTime: Create Time\n" +
  "      updateTime: Update Time\n" +
  "      tccRecord: TCC Record\n" +
  "    NopTccRecord:\n" +
  "      txnId: Transaction ID\n" +
  "      txnGroup: Transaction Group\n" +
  "      txnName: Transaction Name\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      expireTime: Expire Time\n" +
  "      appId: App ID\n" +
  "      appData: App Data\n" +
  "      beginTime: BEGIN Time\n" +
  "      endTime: End Time\n" +
  "      errorCode: Error Code\n" +
  "      errorMessage: Error Message\n" +
  "      errorStack: Error Stack\n" +
  "      version: Version\n" +
  "      createTime: Create Time\n" +
  "      updateTime: Update Time\n" +
  "      retryTimes: Retry Times\n" +
  "      branchRecords: TCC Branch Records\n" +
  ""

///|
///文本常量 i18n_text_115
let i18n_text_115 : String = "\n" +
  "\"x:extends\": _nop-tcc.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_116
let i18n_text_116 : String = "entity:\n" +
  "  label:\n" +
  "    NopTccBranchRecord: TCC事务分支记录\n" +
  "    NopTccRecord: TCC事务记录\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopTccBranchRecord:\n" +
  "      beginTime: 开始时间\n" +
  "      branchId: 事务分支ID\n" +
  "      branchNo: 事务分支序号\n" +
  "      cancelErrorCode: 取消阶段错误码\n" +
  "      cancelErrorMessage: 取消阶段错误消息\n" +
  "      cancelErrorStack: 取消阶段错误堆栈\n" +
  "      cancelMethod: 取消方法\n" +
  "      commitErrorCode: 提交阶段错误码\n" +
  "      commitErrorMessage: 提交阶段错误消息\n" +
  "      commitErrorStack: 提交阶段错误堆栈\n" +
  "      confirmMethod: 确认方法\n" +
  "      createTime: 创建时间\n" +
  "      endTime: 结束时间\n" +
  "      errorCode: 错误码\n" +
  "      errorMessage: 错误消息\n" +
  "      errorStack: 错误堆栈\n" +
  "      expireTime: 过期时间\n" +
  "      maxRetryTimes: 最大重试次数\n" +
  "      nextRetryTime: 下次重试时间\n" +
  "      parentBranchId: 父分支ID\n" +
  "      requestData: 请求数据\n" +
  "      retryTimes: 重试次数\n" +
  "      serviceMethod: 服务方法\n" +
  "      serviceName: 服务名\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      tccRecord: 事务记录\n" +
  "      txnId: 事务ID\n" +
  "      updateTime: 修改时间\n" +
  "      version: 数据版本\n" +
  "    NopTccRecord:\n" +
  "      appData: 应用数据\n" +
  "      appId: 应用ID\n" +
  "      beginTime: 开始时间\n" +
  "      branchRecords: 分支事务记录\n" +
  "      createTime: 创建时间\n" +
  "      endTime: 结束时间\n" +
  "      errorCode: 错误码\n" +
  "      errorMessage: 错误消息\n" +
  "      errorStack: 错误堆栈\n" +
  "      expireTime: 过期时间\n" +
  "      retryTimes: 重试次数\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      txnGroup: 事务分组\n" +
  "      txnId: 事务ID\n" +
  "      txnName: 事务名\n" +
  "      updateTime: 修改时间\n" +
  "      version: 数据版本\n" +
  ""

///|
///文本常量 i18n_text_117
let i18n_text_117 : String = "\n" +
  "\"x:extends\": _nop-tcc.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_118
let i18n_text_118 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopTccBranchRecord:mutation:\n" +
  "      displayName: Modify TCC Branch Record\n" +
  "    FNPT:NopTccBranchRecord:query:\n" +
  "      displayName: Query TCC Branch Record\n" +
  "    FNPT:NopTccRecord:mutation:\n" +
  "      displayName: Modify TCC Transaction\n" +
  "    FNPT:NopTccRecord:query:\n" +
  "      displayName: Query TCC Transaction\n" +
  "    NopTccBranchRecord-main:\n" +
  "      displayName: TCC Branch Record\n" +
  "    NopTccRecord-main:\n" +
  "      displayName: TCC Transaction\n" +
  "    test-orm-nop-tcc:\n" +
  "      displayName: Test nop-tcc\n" +
  ""

///|
///文本常量 i18n_text_119
let i18n_text_119 : String = "\n" +
  "\"x:extends\": _nop-tcc-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_120
let i18n_text_120 : String = "entity:\n" +
  "  label:\n" +
  "    NopWfAction: Workflow Action\n" +
  "    NopWfApprovableForm: Approvable Form (Workflow)\n" +
  "    NopWfApprovableItem: Approvable Item (Direct)\n" +
  "    NopWfDefinition: Workflow Definition\n" +
  "    NopWfDefinitionAuth: Workflow Definition Auth\n" +
  "    NopWfInstance: Workflow Instance\n" +
  "    NopWfLog: Workflow Log\n" +
  "    NopWfOutput: Workflow Outputs\n" +
  "    NopWfStatusHistory: Workflow Status History\n" +
  "    NopWfStepInstance: Workflow Step Instance\n" +
  "    NopWfStepInstanceLink: Workflow Step Instance Link\n" +
  "    NopWfVar: Workflow Variables\n" +
  "    NopWfWork: Work List\n" +
  "    WfActionRequestBean: Workflow Action Request\n" +
  "    WfChangeActorRequestBean: Change Actor Request\n" +
  "    WfCommandRequestBean: Workflow Command Request\n" +
  "    WfSignalRequestBean: Workflow Signal Request\n" +
  "    WfStartRequestBean: Workflow Start Request\n" +
  "    WfStartResponseBean: Workflow Start Response\n" +
  "    WfSubFlowEndRequestBean: Notify SubFlow End Request\n" +
  "    WfTransferActorsRequestBean: Transfer Actors Request\n" +
  "    WfTransferFailedItemBean: Transfer Actors Failed Item\n" +
  "    WfTransferResultBean: Transfer Actors Result\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopWfAction:\n" +
  "      sid: SID\n" +
  "      wfId: Workflow ID\n" +
  "      stepId: Step ID\n" +
  "      actionName: Action Name\n" +
  "      displayName: Display Name\n" +
  "      execTime: Exec Time\n" +
  "      callerId: Caller ID\n" +
  "      callerName: Caller Name\n" +
  "      opinion: Opinion\n" +
  "      errCode: Error Code\n" +
  "      errMsg: Error Message\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      wfInstance: Workflow Instance\n" +
  "      wfInstance.title: Workflow Instance\n" +
  "      wfStepInstance: Workflow Step Instance\n" +
  "    NopWfApprovableForm:\n" +
  "      sid: SID\n" +
  "      formTitle: Form Title\n" +
  "      approveStatus: Approve Status\n" +
  "      approveStatus_label: null\n" +
  "      approvedBy: Approved By\n" +
  "      approvedAt: Approved At\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      nopFlowId: null\n" +
  "    NopWfApprovableItem:\n" +
  "      sid: SID\n" +
  "      itemName: Item Name\n" +
  "      approveStatus: Approve Status\n" +
  "      approveStatus_label: null\n" +
  "      approvedBy: Approved By\n" +
  "      approvedAt: Approved At\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      nopFlowId: null\n" +
  "    NopWfDefinition:\n" +
  "      wfDefId: Definition ID\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      displayName: DisplayName\n" +
  "      description: Description\n" +
  "      modelText: Model Text\n" +
  "      formPath: Form Path\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      publishedBy: Published By\n" +
  "      publishTime: Publish Time\n" +
  "      archivedBy: Archived By\n" +
  "      archiveTime: Archive Time\n" +
  "      isDeprecated: Is Deprecated\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      definitionAuths: Definition Auths\n" +
  "    NopWfDefinitionAuth:\n" +
  "      sid: SID\n" +
  "      wfDefId: Definition ID\n" +
  "      actorType: Actor Type\n" +
  "      actorId: Actor ID\n" +
  "      actorDeptId: Actor Dept ID\n" +
  "      actorName: Actor Name\n" +
  "      allowEdit: Allow Edit\n" +
  "      allowManage: Allow Manage\n" +
  "      allowStart: Allow Start\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      wfDefinition: Workflow Definition\n" +
  "      wfDefinition.displayName: Workflow Definition\n" +
  "    NopWfInstance:\n" +
  "      wfId: Workflow ID\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfParams: Workflow Params\n" +
  "      wfGroup: Workflow Group\n" +
  "      workScope: Work Scope\n" +
  "      title: Title\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      appState: App State\n" +
  "      startTime: Start Time\n" +
  "      endTime: End Time\n" +
  "      dueTime: Due Time\n" +
  "      bizKey: BizKey\n" +
  "      bizObjName: BizObjName\n" +
  "      bizObjId: BizObjId\n" +
  "      parentWfName: Parent Flow Name\n" +
  "      parentWfVersion: Parent Flow Version\n" +
  "      parentWfId: Parent Flow ID\n" +
  "      parentStepId: Parent Step ID\n" +
  "      starterId: Starter ID\n" +
  "      starterName: Starter Name\n" +
  "      starterDeptId: Starter Dept ID\n" +
  "      lastOperatorId: Last Operator ID\n" +
  "      lastOperatorName: Last Operator Name\n" +
  "      lastOperatorDeptId: Last Operator Dept ID\n" +
  "      lastOperateTime: Last Operate Time\n" +
  "      managerType: Manager Type\n" +
  "      managerDeptId: Manager Dept ID\n" +
  "      managerName: Manager Name\n" +
  "      managerId: Manager ID\n" +
  "      priority: Priority\n" +
  "      signalText: Signal Set\n" +
  "      tagText: Tags\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      wfInstance: Parent Workflow\n" +
  "      wfInstance.title: Parent Workflow\n" +
  "      statusHistories: null\n" +
  "      steps: null\n" +
  "      outputs: null\n" +
  "      globalVars: null\n" +
  "      works: null\n" +
  "    NopWfLog:\n" +
  "      sid: SID\n" +
  "      wfId: Workflow ID\n" +
  "      stepId: Step ID\n" +
  "      actionId: Action ID\n" +
  "      logLevel: Log Level\n" +
  "      logLevel_label: null\n" +
  "      logMsg: Log Message\n" +
  "      errCode: Error Code\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      wfInstance: Workflow Instance\n" +
  "      wfInstance.title: Workflow Instance\n" +
  "      wfStepInstance: Workflow Step Instance\n" +
  "      wfAction: Workflow Action\n" +
  "    NopWfOutput:\n" +
  "      wfId: Workflow ID\n" +
  "      fieldName: Field Name\n" +
  "      fieldType: Field Type\n" +
  "      stringValue: String Value\n" +
  "      decimalValue: Decimal Value\n" +
  "      longValue: Long Value\n" +
  "      dateValue: Date Value\n" +
  "      timestampValue: Timestamp Value\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      wfInstance: Workflow Instance\n" +
  "      wfInstance.title: Workflow Instance\n" +
  "    NopWfStatusHistory:\n" +
  "      sid: SID\n" +
  "      wfId: Workflow ID\n" +
  "      fromStatus: From Status\n" +
  "      fromStatus_label: null\n" +
  "      toStatus: To Status\n" +
  "      toStatus_label: null\n" +
  "      toAppState: To App State\n" +
  "      changeTime: Change Time\n" +
  "      operatorId: Operator ID\n" +
  "      operatorName: Operator Name\n" +
  "      operatorDeptId: Operator Dept ID\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      wfInstance: Workflow Instance\n" +
  "      wfInstance.title: Workflow Instance\n" +
  "    NopWfStepInstance:\n" +
  "      stepId: Step ID\n" +
  "      wfId: Workflow ID\n" +
  "      stepType: Step Type\n" +
  "      stepType_label: null\n" +
  "      stepName: Step Name\n" +
  "      displayName: Display Name\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      appState: App State\n" +
  "      subWfId: Sub Flow ID\n" +
  "      subWfName: Sub Flow Name\n" +
  "      subWfVersion: Sub Flow Version\n" +
  "      subWfResultStatus: Sub Flow Result Status\n" +
  "      subWfResultStatus_label: null\n" +
  "      isRead: Is Read\n" +
  "      actorModelId: Actor Model ID\n" +
  "      actorType: Actor Type\n" +
  "      actorId: Actor ID\n" +
  "      actorDeptId: Actor Dept ID\n" +
  "      actorName: Actor Name\n" +
  "      ownerId: Owner ID\n" +
  "      ownerName: Owner Name\n" +
  "      ownerDeptId: Owner Dept ID\n" +
  "      assignerId: Assigner ID\n" +
  "      assignerName: Assigner Name\n" +
  "      callerId: Caller ID\n" +
  "      callerName: Caller Name\n" +
  "      cancellerId: Canceller ID\n" +
  "      cancellerName: Canceller Name\n" +
  "      fromAction: From Action\n" +
  "      lastAction: Last Action\n" +
  "      startTime: Start Time\n" +
  "      finishTime: Finish Time\n" +
  "      dueTime: Due Time\n" +
  "      readTime: Read Time\n" +
  "      remindTime: Remind Time\n" +
  "      remindCount: Remind Count\n" +
  "      nextRetryTime: Next Retry Time\n" +
  "      retryCount: Retry Count\n" +
  "      errCode: Error Code\n" +
  "      errMsg: Error Message\n" +
  "      priority: Priority\n" +
  "      joinGroup: Join Group\n" +
  "      tagText: Tags\n" +
  "      nextStepId: Next Step ID\n" +
  "      execGroup: Execution Group\n" +
  "      execOrder: Execution Order\n" +
  "      execCount: Execution Count\n" +
  "      voteWeight: Vote Weight\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      scanHolderId: Scan Holder ID\n" +
  "      scanLeaseTime: Scan Lease Time\n" +
  "      wfInstance: Workflow Instance\n" +
  "      wfInstance.title: Workflow Instance\n" +
  "      subWfInstance: Sub Workflow Instance\n" +
  "      subWfInstance.title: Sub Workflow Instance\n" +
  "      nextLinks: null\n" +
  "      prevLinks: null\n" +
  "      stepActions: null\n" +
  "    NopWfStepInstanceLink:\n" +
  "      wfId: Workflow ID\n" +
  "      stepId: Step ID\n" +
  "      nextStepId: Next Step ID\n" +
  "      execAction: EXEC_ACTION\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      wfInstance: Workflow Instance\n" +
  "      wfInstance.title: Workflow Instance\n" +
  "      wfStep: Workflow Step\n" +
  "      nextWfStep: Next Workflow Step\n" +
  "    NopWfVar:\n" +
  "      wfId: Workflow ID\n" +
  "      fieldName: Field Name\n" +
  "      fieldType: Field Type\n" +
  "      stringValue: String Value\n" +
  "      decimalValue: Decimal Value\n" +
  "      longValue: Long Value\n" +
  "      dateValue: Date Value\n" +
  "      timestampValue: Timestamp Value\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      wfInstance: Workflow Instance\n" +
  "      wfInstance.title: Workflow Instance\n" +
  "    NopWfWork:\n" +
  "      workId: Work ID\n" +
  "      wfId: Workflow ID\n" +
  "      stepId: Step ID\n" +
  "      workType: Work Type\n" +
  "      title: Title\n" +
  "      linkUrl: LINK_URL\n" +
  "      status: Status\n" +
  "      status_label: null\n" +
  "      ownerId: Owner ID\n" +
  "      ownerName: Owner Name\n" +
  "      callerId: Caller ID\n" +
  "      callerName: Caller Name\n" +
  "      readTime: Read Time\n" +
  "      finishTime: Finish Time\n" +
  "      version: Version\n" +
  "      createdBy: Created By\n" +
  "      createTime: Create Time\n" +
  "      updatedBy: Updated By\n" +
  "      updateTime: Update Time\n" +
  "      remark: Remark\n" +
  "      wfInstance: Workflow Instance\n" +
  "      wfInstance.title: Workflow Instance\n" +
  "      wfStepInstance: Workflow Step Instance\n" +
  "    WfActionRequestBean:\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfId: Workflow ID\n" +
  "      stepId: Step ID\n" +
  "      actionName: Action Name\n" +
  "      args: Action Args\n" +
  "    WfChangeActorRequestBean:\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfId: Workflow ID\n" +
  "      stepId: Step ID\n" +
  "      actorType: Action Type\n" +
  "      actorId: Action ID\n" +
  "      actorDeptId: Action Dept ID\n" +
  "      ownerId: Owner ID\n" +
  "      attrs: Attributes\n" +
  "    WfCommandRequestBean:\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfId: Workflow ID\n" +
  "      args: Action Args\n" +
  "    WfSignalRequestBean:\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfId: Workflow ID\n" +
  "      signals: Signals\n" +
  "      'on': 'On'\n" +
  "    WfStartRequestBean:\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfParams: Workflow Params\n" +
  "      parentWfName: Parent Workflow Name\n" +
  "      parentWfVersion: Parent Workflow Version\n" +
  "      parentWfId: Parent Workflow ID\n" +
  "      parentWfStepId: Parent Workflow Step ID\n" +
  "    WfStartResponseBean:\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfId: Workflow ID\n" +
  "      managerType: Manager Type\n" +
  "      managerName: Manager Name\n" +
  "      managerId: Manager ID\n" +
  "      managerDeptId: Manager Dept ID\n" +
  "    WfSubFlowEndRequestBean:\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfId: Workflow ID\n" +
  "      status: Status\n" +
  "      results: Results\n" +
  "      parentWfName: Parent Workflow Name\n" +
  "      parentWfVersion: Parent Workflow Version\n" +
  "      parentWfId: Parent Workflow ID\n" +
  "      parentWfStepId: Parent Workflow Step ID\n" +
  "    WfTransferActorsRequestBean:\n" +
  "      fromUserId: From User ID\n" +
  "      toUserId: To User ID\n" +
  "      wfIds: Workflow IDs\n" +
  "    WfTransferFailedItemBean:\n" +
  "      wfName: Workflow Name\n" +
  "      wfVersion: Workflow Version\n" +
  "      wfId: Workflow ID\n" +
  "      stepId: Step ID\n" +
  "      reason: Reason\n" +
  "    WfTransferResultBean:\n" +
  "      successCount: Success Count\n" +
  "      failedItems: Failed Items\n" +
  "dict:\n" +
  "  label:\n" +
  "    wf/work-status: Work Status\n" +
  "    wf/wf-step-status: Workflow Step Status\n" +
  "    wf/wf-status: Workflow Status\n" +
  "    wf/wf-def-status: Workflow Definition Status\n" +
  ""

///|
///文本常量 i18n_text_121
let i18n_text_121 : String = "\n" +
  "\"x:extends\": _nop-wf.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_122
let i18n_text_122 : String = "entity:\n" +
  "  label:\n" +
  "    NopWfAction: 工作流动作\n" +
  "    NopWfApprovableForm: 可审批表单(工作流模式)\n" +
  "    NopWfApprovableItem: 可审批项(直接模式)\n" +
  "    NopWfDefinition: 工作流模型定义\n" +
  "    NopWfDefinitionAuth: 工作流定义权限\n" +
  "    NopWfInstance: 工作流实例\n" +
  "    NopWfLog: 工作流日志\n" +
  "    NopWfOutput: 工作流输出变量\n" +
  "    NopWfStatusHistory: 工作流状态变迁历史\n" +
  "    NopWfStepInstance: 工作流步骤实例\n" +
  "    NopWfStepInstanceLink: 工作流步骤关联\n" +
  "    NopWfVar: 工作流状态变量\n" +
  "    NopWfWork: 代办工作\n" +
  "    WfActionRequestBean: 执行动作请求消息\n" +
  "    WfChangeActorRequestBean: 执行动作请求消息\n" +
  "    WfCommandRequestBean: 执行命令请求消息\n" +
  "    WfSignalRequestBean: 流程信号请求消息\n" +
  "    WfStartRequestBean: 启动工作流请求消息\n" +
  "    WfStartResponseBean: 启动工作流响应消息\n" +
  "    WfSubFlowEndRequestBean: 通知子工作流完成请求消息\n" +
  "    WfTransferActorsRequestBean: 批量转办请求消息\n" +
  "    WfTransferFailedItemBean: 批量转办失败项\n" +
  "    WfTransferResultBean: 批量转办结果消息\n" +
  "prop:\n" +
  "  label:\n" +
  "    NopWfAction:\n" +
  "      actionName: 动作名称\n" +
  "      callerId: 调用者ID\n" +
  "      callerName: 调用者姓名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 动作显示名称\n" +
  "      errCode: 错误码\n" +
  "      errMsg: 错误消息\n" +
  "      execTime: 执行时刻\n" +
  "      opinion: 意见\n" +
  "      sid: 主键\n" +
  "      stepId: 工作流步骤ID\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      wfId: 工作流实例ID\n" +
  "      wfInstance: 工作流实例\n" +
  "      wfInstance.title: 工作流实例\n" +
  "      wfStepInstance: 工作流步骤实例\n" +
  "    NopWfApprovableForm:\n" +
  "      approveStatus: 审批状态\n" +
  "      approveStatus_label: 审批状态\n" +
  "      approvedAt: 审批时间\n" +
  "      approvedBy: 审批人\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      formTitle: 标题\n" +
  "      nopFlowId: null\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopWfApprovableItem:\n" +
  "      approveStatus: 审批状态\n" +
  "      approveStatus_label: 审批状态\n" +
  "      approvedAt: 审批时间\n" +
  "      approvedBy: 审批人\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      itemName: 名称\n" +
  "      nopFlowId: null\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "    NopWfDefinition:\n" +
  "      archiveTime: 归档时间\n" +
  "      archivedBy: 归档人\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      definitionAuths: 工作流定义权限\n" +
  "      description: 描述\n" +
  "      displayName: 显示名称\n" +
  "      formPath: 关联表单路径\n" +
  "      isDeprecated: 是否已废弃\n" +
  "      modelText: 模型文本\n" +
  "      publishTime: 发布时间\n" +
  "      publishedBy: 发布人\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      wfDefId: 主键\n" +
  "      wfName: 工作流名称\n" +
  "      wfVersion: 工作流版本\n" +
  "    NopWfDefinitionAuth:\n" +
  "      actorDeptId: 参与者部门ID\n" +
  "      actorId: 参与者ID\n" +
  "      actorName: 参与者名称\n" +
  "      actorType: 参与者类型\n" +
  "      allowEdit: 允许编辑\n" +
  "      allowManage: 允许管理\n" +
  "      allowStart: 允许启动\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      remark: 备注\n" +
  "      sid: 主键\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      wfDefId: 工作流定义ID\n" +
  "      wfDefinition: 工作流定义\n" +
  "      wfDefinition.displayName: 工作流定义\n" +
  "    NopWfInstance:\n" +
  "      appState: 应用状态\n" +
  "      bizKey: 业务唯一键\n" +
  "      bizObjId: 业务对象ID\n" +
  "      bizObjName: 业务对象名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dueTime: 完成时限\n" +
  "      endTime: 结束时间\n" +
  "      globalVars: null\n" +
  "      lastOperateTime: 上次操作时间\n" +
  "      lastOperatorDeptId: 上次操作者单位ID\n" +
  "      lastOperatorId: 上次操作者ID\n" +
  "      lastOperatorName: 上次操作者\n" +
  "      managerDeptId: 管理者单位ID\n" +
  "      managerId: 管理者ID\n" +
  "      managerName: 管理者\n" +
  "      managerType: 管理者类型\n" +
  "      outputs: null\n" +
  "      parentStepId: 父流程步骤ID\n" +
  "      parentWfId: 父流程ID\n" +
  "      parentWfName: 父工作流名称\n" +
  "      parentWfVersion: 父流程版本\n" +
  "      priority: 优先级\n" +
  "      remark: 备注\n" +
  "      signalText: 信号集合\n" +
  "      startTime: 启动时间\n" +
  "      starterDeptId: 启动人单位ID\n" +
  "      starterId: 启动人ID\n" +
  "      starterName: 启动人\n" +
  "      status: 状态\n" +
  "      statusHistories: null\n" +
  "      status_label: 状态\n" +
  "      steps: null\n" +
  "      tagText: 标签\n" +
  "      title: 实例标题\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      wfGroup: 工作流分组\n" +
  "      wfId: 主键\n" +
  "      wfInstance: 父流程\n" +
  "      wfInstance.title: 父流程\n" +
  "      wfName: 工作流名称\n" +
  "      wfParams: 工作流参数\n" +
  "      wfVersion: 工作流版本\n" +
  "      workScope: 工作分类\n" +
  "      works: null\n" +
  "    NopWfLog:\n" +
  "      actionId: 动作ID\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      errCode: 错误码\n" +
  "      logLevel: 日志级别\n" +
  "      logLevel_label: 日志级别\n" +
  "      logMsg: 日志消息\n" +
  "      sid: 日志ID\n" +
  "      stepId: 工作流步骤ID\n" +
  "      wfAction: 工作流动作\n" +
  "      wfId: 工作流实例ID\n" +
  "      wfInstance: 工作流实例\n" +
  "      wfInstance.title: 工作流实例\n" +
  "      wfStepInstance: 工作流步骤实例\n" +
  "    NopWfOutput:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dateValue: 日期值\n" +
  "      decimalValue: 浮点值\n" +
  "      fieldName: 变量名\n" +
  "      fieldType: 变量类型\n" +
  "      longValue: 整数型\n" +
  "      stringValue: 字符串值\n" +
  "      timestampValue: 时间点值\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      wfId: 工作流实例ID\n" +
  "      wfInstance: 工作流实例\n" +
  "      wfInstance.title: 工作流实例\n" +
  "    NopWfStatusHistory:\n" +
  "      changeTime: 状态变动时间\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      fromStatus: 源状态\n" +
  "      fromStatus_label: 源状态\n" +
  "      operatorDeptId: 操作者部门ID\n" +
  "      operatorId: 操作者ID\n" +
  "      operatorName: 操作者\n" +
  "      sid: 主键\n" +
  "      toAppState: 目标应用状态\n" +
  "      toStatus: 目标状态\n" +
  "      toStatus_label: 目标状态\n" +
  "      version: 数据版本\n" +
  "      wfId: 主键\n" +
  "      wfInstance: 工作流实例\n" +
  "      wfInstance.title: 工作流实例\n" +
  "    NopWfStepInstance:\n" +
  "      actorDeptId: 参与者部门ID\n" +
  "      actorId: 参与者ID\n" +
  "      actorModelId: 参与者模型ID\n" +
  "      actorName: 参与者名称\n" +
  "      actorType: 参与者类型\n" +
  "      appState: 应用状态\n" +
  "      assignerId: 分配者ID\n" +
  "      assignerName: 分配者姓名\n" +
  "      callerId: 调用者ID\n" +
  "      callerName: 调用者姓名\n" +
  "      cancellerId: 取消人ID\n" +
  "      cancellerName: 取消人姓名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      displayName: 步骤显示名称\n" +
  "      dueTime: 到期时间\n" +
  "      errCode: 错误码\n" +
  "      errMsg: 错误消息\n" +
  "      execCount: 执行次数\n" +
  "      execGroup: 执行分组\n" +
  "      execOrder: 执行顺序\n" +
  "      finishTime: 结束时间\n" +
  "      fromAction: 来源操作\n" +
  "      isRead: 是否已读\n" +
  "      joinGroup: 汇聚分组\n" +
  "      lastAction: 最后一次操作\n" +
  "      nextLinks: null\n" +
  "      nextRetryTime: 下次重试时间\n" +
  "      nextStepId: 下一步骤ID\n" +
  "      ownerDeptId: 拥有者部门ID\n" +
  "      ownerId: 拥有者ID\n" +
  "      ownerName: 拥有者姓名\n" +
  "      prevLinks: null\n" +
  "      priority: 优先级\n" +
  "      readTime: 读取时间\n" +
  "      remark: 备注\n" +
  "      remindCount: 提醒次数\n" +
  "      remindTime: 提醒时间\n" +
  "      retryCount: 已重试次数\n" +
  "      scanHolderId: 扫描持有者ID\n" +
  "      scanLeaseTime: 扫描租约到期时间\n" +
  "      startTime: 开始时间\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      stepActions: null\n" +
  "      stepId: 步骤ID\n" +
  "      stepName: 步骤名称\n" +
  "      stepType: 步骤类型\n" +
  "      stepType_label: 步骤类型\n" +
  "      subWfId: 子工作流ID\n" +
  "      subWfInstance: 子流程实例\n" +
  "      subWfInstance.title: 子流程实例\n" +
  "      subWfName: 子工作流名\n" +
  "      subWfResultStatus: 子流程结果状态\n" +
  "      subWfResultStatus_label: 子流程结果状态\n" +
  "      subWfVersion: 子流程版本\n" +
  "      tagText: 标签\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      voteWeight: 投票权重\n" +
  "      wfId: 工作流实例ID\n" +
  "      wfInstance: 工作流实例\n" +
  "      wfInstance.title: 工作流实例\n" +
  "    NopWfStepInstanceLink:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      execAction: 执行动作\n" +
  "      nextStepId: 下一步骤 ID\n" +
  "      nextWfStep: 工作流步骤\n" +
  "      stepId: 步骤ID\n" +
  "      wfId: 工作流实例ID\n" +
  "      wfInstance: 工作流实例\n" +
  "      wfInstance.title: 工作流实例\n" +
  "      wfStep: 工作流步骤\n" +
  "    NopWfVar:\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      dateValue: 日期值\n" +
  "      decimalValue: 浮点值\n" +
  "      fieldName: 变量名\n" +
  "      fieldType: 变量类型\n" +
  "      longValue: 整数型\n" +
  "      stringValue: 字符串值\n" +
  "      timestampValue: 时间点值\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      wfId: 工作流实例ID\n" +
  "      wfInstance: 工作流实例\n" +
  "      wfInstance.title: 工作流实例\n" +
  "    NopWfWork:\n" +
  "      callerId: 调用者ID\n" +
  "      callerName: 调用者姓名\n" +
  "      createTime: 创建时间\n" +
  "      createdBy: 创建人\n" +
  "      finishTime: 完成时间\n" +
  "      linkUrl: 工作链接\n" +
  "      ownerId: 拥有者ID\n" +
  "      ownerName: 拥有者姓名\n" +
  "      readTime: 读取时间\n" +
  "      remark: 备注\n" +
  "      status: 状态\n" +
  "      status_label: 状态\n" +
  "      stepId: 工作流步骤ID\n" +
  "      title: 工作标题\n" +
  "      updateTime: 修改时间\n" +
  "      updatedBy: 修改人\n" +
  "      version: 数据版本\n" +
  "      wfId: 工作流实例ID\n" +
  "      wfInstance: 工作流实例\n" +
  "      wfInstance.title: 工作流实例\n" +
  "      wfStepInstance: 工作流步骤实例\n" +
  "      workId: 工作ID\n" +
  "      workType: 工作类型\n" +
  "    WfActionRequestBean:\n" +
  "      actionName: 执行动作\n" +
  "      args: 执行参数\n" +
  "      stepId: 工作流步骤ID\n" +
  "      wfId: 工作流ID\n" +
  "      wfName: 工作流名称\n" +
  "      wfVersion: 工作流版本\n" +
  "    WfChangeActorRequestBean:\n" +
  "      actorDeptId: 参与者部门ID\n" +
  "      actorId: 参与者ID\n" +
  "      actorType: 参与者类型\n" +
  "      attrs: 扩展属性\n" +
  "      ownerId: 拥有者ID\n" +
  "      stepId: 工作流步骤ID\n" +
  "      wfId: 工作流ID\n" +
  "      wfName: 工作流名称\n" +
  "      wfVersion: 工作流版本\n" +
  "    WfCommandRequestBean:\n" +
  "      args: 执行参数\n" +
  "      wfId: 工作流ID\n" +
  "      wfName: 工作流名称\n" +
  "      wfVersion: 工作流版本\n" +
  "    WfSignalRequestBean:\n" +
  "      'on': 是否开启\n" +
  "      signals: 信号集合\n" +
  "      wfId: 工作流ID\n" +
  "      wfName: 工作流名称\n" +
  "      wfVersion: 工作流版本\n" +
  "    WfStartRequestBean:\n" +
  "      parentWfId: 父工作流ID\n" +
  "      parentWfName: 父工作流名称\n" +
  "      parentWfStepId: 父工作流步骤ID\n" +
  "      parentWfVersion: 父工作流版本\n" +
  "      wfName: 工作流名称\n" +
  "      wfParams: 启动参数\n" +
  "      wfVersion: 工作流版本\n" +
  "    WfStartResponseBean:\n" +
  "      managerDeptId: 管理者部门ID\n" +
  "      managerId: 管理者ID\n" +
  "      managerName: 管理者名称\n" +
  "      managerType: 管理者类型\n" +
  "      wfId: 工作流ID\n" +
  "      wfName: 工作流名称\n" +
  "      wfVersion: 工作流版本\n" +
  "    WfSubFlowEndRequestBean:\n" +
  "      parentWfId: 父工作流ID\n" +
  "      parentWfName: 父工作流名称\n" +
  "      parentWfStepId: 父工作流步骤ID\n" +
  "      parentWfVersion: 父工作流版本\n" +
  "      results: 结果数据\n" +
  "      status: 状态\n" +
  "      wfId: 工作流ID\n" +
  "      wfName: 工作流名称\n" +
  "      wfVersion: 工作流版本\n" +
  "    WfTransferActorsRequestBean:\n" +
  "      fromUserId: 原处理人ID\n" +
  "      toUserId: 目标处理人ID\n" +
  "      wfIds: 限定工作流ID集合\n" +
  "    WfTransferFailedItemBean:\n" +
  "      reason: 失败原因\n" +
  "      stepId: 步骤ID\n" +
  "      wfId: 工作流ID\n" +
  "      wfName: 工作流名称\n" +
  "      wfVersion: 工作流版本\n" +
  "    WfTransferResultBean:\n" +
  "      failedItems: 失败明细\n" +
  "      successCount: 成功数量\n" +
  ""

///|
///文本常量 i18n_text_123
let i18n_text_123 : String = "\n" +
  "\"x:extends\": _nop-wf.i18n.yaml\n" +
  "# key: \"value\"\n" +
  ""

///|
///文本常量 i18n_text_124
let i18n_text_124 : String = "site:\n" +
  "  resource:\n" +
  "    FNPT:NopWfAction:mutation:\n" +
  "      displayName: Modify Workflow Action\n" +
  "    FNPT:NopWfAction:query:\n" +
  "      displayName: Query Workflow Action\n" +
  "    FNPT:NopWfApprovableForm:mutation:\n" +
  "      displayName: Modify Approvable Form (Workflow)\n" +
  "    FNPT:NopWfApprovableForm:query:\n" +
  "      displayName: Query Approvable Form (Workflow)\n" +
  "    FNPT:NopWfApprovableItem:mutation:\n" +
  "      displayName: Modify Approvable Item (Direct)\n" +
  "    FNPT:NopWfApprovableItem:query:\n" +
  "      displayName: Query Approvable Item (Direct)\n" +
  "    FNPT:NopWfDefinition:mutation:\n" +
  "      displayName: Modify Workflow Definition\n" +
  "    FNPT:NopWfDefinition:query:\n" +
  "      displayName: Query Workflow Definition\n" +
  "    FNPT:NopWfDefinitionAuth:mutation:\n" +
  "      displayName: Modify Workflow Definition Auth\n" +
  "    FNPT:NopWfDefinitionAuth:query:\n" +
  "      displayName: Query Workflow Definition Auth\n" +
  "    FNPT:NopWfInstance:mutation:\n" +
  "      displayName: Modify Workflow Instance\n" +
  "    FNPT:NopWfInstance:query:\n" +
  "      displayName: Query Workflow Instance\n" +
  "    FNPT:NopWfLog:mutation:\n" +
  "      displayName: Modify Workflow Log\n" +
  "    FNPT:NopWfLog:query:\n" +
  "      displayName: Query Workflow Log\n" +
  "    FNPT:NopWfOutput:mutation:\n" +
  "      displayName: Modify Workflow Outputs\n" +
  "    FNPT:NopWfOutput:query:\n" +
  "      displayName: Query Workflow Outputs\n" +
  "    FNPT:NopWfStatusHistory:mutation:\n" +
  "      displayName: Modify Workflow Status History\n" +
  "    FNPT:NopWfStatusHistory:query:\n" +
  "      displayName: Query Workflow Status History\n" +
  "    FNPT:NopWfStepInstance:mutation:\n" +
  "      displayName: Modify Workflow Step Instance\n" +
  "    FNPT:NopWfStepInstance:query:\n" +
  "      displayName: Query Workflow Step Instance\n" +
  "    FNPT:NopWfVar:mutation:\n" +
  "      displayName: Modify Workflow Variables\n" +
  "    FNPT:NopWfVar:query:\n" +
  "      displayName: Query Workflow Variables\n" +
  "    FNPT:NopWfWork:mutation:\n" +
  "      displayName: Modify Work List\n" +
  "    FNPT:NopWfWork:query:\n" +
  "      displayName: Query Work List\n" +
  "    NopWfAction-main:\n" +
  "      displayName: Workflow Action\n" +
  "    NopWfApprovableForm-main:\n" +
  "      displayName: Approvable Form (Workflow)\n" +
  "    NopWfApprovableItem-main:\n" +
  "      displayName: Approvable Item (Direct)\n" +
  "    NopWfDefinition-main:\n" +
  "      displayName: Workflow Definition\n" +
  "    NopWfDefinitionAuth-main:\n" +
  "      displayName: Workflow Definition Auth\n" +
  "    NopWfInstance-main:\n" +
  "      displayName: Workflow Instance\n" +
  "    NopWfLog-main:\n" +
  "      displayName: Workflow Log\n" +
  "    NopWfOutput-main:\n" +
  "      displayName: Workflow Outputs\n" +
  "    NopWfStatusHistory-main:\n" +
  "      displayName: Workflow Status History\n" +
  "    NopWfStepInstance-main:\n" +
  "      displayName: Workflow Step Instance\n" +
  "    NopWfVar-main:\n" +
  "      displayName: Workflow Variables\n" +
  "    NopWfWork-main:\n" +
  "      displayName: Work List\n" +
  "    test-orm-nop-wf:\n" +
  "      displayName: Test nop-wf\n" +
  ""

///|
///文本常量 i18n_text_125
let i18n_text_125 : String = "\n" +
  "\"x:extends\": _nop-wf-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  ""

///|
/// `i18n` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn i18n_corpus_items() -> Array[I18nCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/i18n/en/_nop-ai.i18n.yaml",
      rel_path: "i18n/en/_nop-ai.i18n.yaml",
      sha256: "96c96f9806964026853b3aa2a0fadd7a393c2b64bb6509137f96013d0143b749",
      text: i18n_text_0,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/i18n/en/nop-ai.i18n.yaml",
      rel_path: "i18n/en/nop-ai.i18n.yaml",
      sha256: "9b61ac53056bad268f800530ee85ee2f1cd9645c5bb6940411af93cac2ceba55",
      text: i18n_text_1,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-ai.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-ai.i18n.yaml",
      sha256: "53a8fda2e0c6ba5ef64797b4993bac5c31ad698500b000f46009eae1660d9c60",
      text: i18n_text_2,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/i18n/zh-CN/nop-ai.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-ai.i18n.yaml",
      sha256: "88215a5b50aa356af4ecec768af79f7bb9e60dc971e25f1af8e96c27dd54e562",
      text: i18n_text_3,
    },
    {
      path: "nop-ai/nop-ai-web/src/main/resources/_vfs/i18n/en/_nop-ai-web.i18n.yaml",
      rel_path: "i18n/en/_nop-ai-web.i18n.yaml",
      sha256: "23e939e5a00d952dd1f7537a2bd93d1b7433f36e9130c2fd59f24a0f13da110a",
      text: i18n_text_4,
    },
    {
      path: "nop-ai/nop-ai-web/src/main/resources/_vfs/i18n/en/nop-ai-web.i18n.yaml",
      rel_path: "i18n/en/nop-ai-web.i18n.yaml",
      sha256: "247f352d233b862d372cc9bc60f6a4e74dac31752c8cf543aebf159251d20057",
      text: i18n_text_5,
    },
    {
      path: "nop-ai/nop-ai-web/src/main/resources/_vfs/i18n/zh-CN/_nop-ai-web.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-ai-web.i18n.yaml",
      sha256: "420392da91ea72f2f2b738b8deaab905956e21bddeb4fd7360dc20d4b73c188b",
      text: i18n_text_6,
    },
    {
      path: "nop-ai/nop-ai-web/src/main/resources/_vfs/i18n/zh-CN/nop-ai-web.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-ai-web.i18n.yaml",
      sha256: "6befd2a91a1746bf9a6547197941ad4e072950fc95deac5f1ae0ac703e95ff47",
      text: i18n_text_7,
    },
    {
      path: "nop-auth/nop-auth-meta/src/main/resources/_vfs/i18n/en/_nop-auth.i18n.yaml",
      rel_path: "i18n/en/_nop-auth.i18n.yaml",
      sha256: "c6ae1ab72695324e7dc725b46b85bdc8d9f02561a28f9cce4c0f6169abf7c122",
      text: i18n_text_8,
    },
    {
      path: "nop-auth/nop-auth-meta/src/main/resources/_vfs/i18n/en/nop-auth.i18n.yaml",
      rel_path: "i18n/en/nop-auth.i18n.yaml",
      sha256: "7a8e3cbbe501c566b5e87b2c9e6024f4b3c2a6b251a2d6d7ccf0dc2dc6914393",
      text: i18n_text_9,
    },
    {
      path: "nop-auth/nop-auth-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-auth.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-auth.i18n.yaml",
      sha256: "d555c53d35c9113bdb3712e3dfc7b3ba5dfc62f3afd9bf552d7c0acc46b7abc4",
      text: i18n_text_10,
    },
    {
      path: "nop-auth/nop-auth-meta/src/main/resources/_vfs/i18n/zh-CN/nop-auth.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-auth.i18n.yaml",
      sha256: "1cb7c288e82ba3a9b908a4db90fc87e70df67bd9569fa786f68eea435bd81943",
      text: i18n_text_11,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/i18n/en/_nop-auth-web.i18n.yaml",
      rel_path: "i18n/en/_nop-auth-web.i18n.yaml",
      sha256: "e5dd9449b4c05ec4b413a60cb2811ef1ce1a5a1ef04183135eb71cbc30e86a2e",
      text: i18n_text_12,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/i18n/en/nop-auth-web.i18n.yaml",
      rel_path: "i18n/en/nop-auth-web.i18n.yaml",
      sha256: "81b39358c7cf0bd0ad62fc7689d5ff929e02733816ea794a41fc404bc012f06c",
      text: i18n_text_13,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-meta/src/main/resources/_vfs/i18n/en/_nop-oauth.i18n.yaml",
      rel_path: "i18n/en/_nop-oauth.i18n.yaml",
      sha256: "395702289ce692b31fe6fcc2d545c7245e0cbc8b5f8439eef25dabd1eb1cca10",
      text: i18n_text_14,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-meta/src/main/resources/_vfs/i18n/en/nop-oauth.i18n.yaml",
      rel_path: "i18n/en/nop-oauth.i18n.yaml",
      sha256: "34b57bdc03e91d956e5dca3c51133fca3c71f7c2c0dab30203a6f3ee8110060a",
      text: i18n_text_15,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-oauth.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-oauth.i18n.yaml",
      sha256: "c4d5e59bfabb87c04d58c3c80824be51131c5238a032f57128adeca00a9affdd",
      text: i18n_text_16,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-meta/src/main/resources/_vfs/i18n/zh-CN/nop-oauth.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-oauth.i18n.yaml",
      sha256: "a9d43fde9d9620d5f4dc37c60017d4f96632ac9589e7a3d98cde5c26fb77d1ec",
      text: i18n_text_17,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-web/src/main/resources/_vfs/i18n/en/_nop-oauth-web.i18n.yaml",
      rel_path: "i18n/en/_nop-oauth-web.i18n.yaml",
      sha256: "0979d97aa9b265ba2337f0fce829324ebcea7a68da1ba60dbf31fe0b68cccead",
      text: i18n_text_18,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-web/src/main/resources/_vfs/i18n/en/nop-oauth-web.i18n.yaml",
      rel_path: "i18n/en/nop-oauth-web.i18n.yaml",
      sha256: "4f3c57b4e6ebeb75bad92e88b957b775363ab01355eee69813f47b8c65313571",
      text: i18n_text_19,
    },
    {
      path: "nop-batch/nop-batch-meta/src/main/resources/_vfs/i18n/en/_nop-batch.i18n.yaml",
      rel_path: "i18n/en/_nop-batch.i18n.yaml",
      sha256: "d4dabda3504bae63b05f4a38f4aa1095048817722e9a8b107ac04b1c2ad6dc9a",
      text: i18n_text_20,
    },
    {
      path: "nop-batch/nop-batch-meta/src/main/resources/_vfs/i18n/en/nop-batch.i18n.yaml",
      rel_path: "i18n/en/nop-batch.i18n.yaml",
      sha256: "37d837a2999d7b589aaf25bbac71a3d0fb05c9a419b69d3f97e79c049fd34e00",
      text: i18n_text_21,
    },
    {
      path: "nop-batch/nop-batch-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-batch.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-batch.i18n.yaml",
      sha256: "8288bcb0d45e1262a0640556f0b9712501498fed6b5bcb1649da6f13e0d60a91",
      text: i18n_text_22,
    },
    {
      path: "nop-batch/nop-batch-meta/src/main/resources/_vfs/i18n/zh-CN/nop-batch.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-batch.i18n.yaml",
      sha256: "3d06ebc10c1861696ac53b1455f5bb65125e96480d3270723c4b921659f12d60",
      text: i18n_text_23,
    },
    {
      path: "nop-batch/nop-batch-web/src/main/resources/_vfs/i18n/en/_nop-batch-web.i18n.yaml",
      rel_path: "i18n/en/_nop-batch-web.i18n.yaml",
      sha256: "e3343c58a2612454b8501c9e42eee62904d4baadc7853a72b481070bd6fe07ec",
      text: i18n_text_24,
    },
    {
      path: "nop-batch/nop-batch-web/src/main/resources/_vfs/i18n/en/nop-batch-web.i18n.yaml",
      rel_path: "i18n/en/nop-batch-web.i18n.yaml",
      sha256: "270041a9a545a09751b8163148fe354b9a3e1e105c068fe02ac8e7a6cbf48ce2",
      text: i18n_text_25,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/i18n/en/_nop-code.i18n.yaml",
      rel_path: "i18n/en/_nop-code.i18n.yaml",
      sha256: "6c573d93142fde6c5b48ad33dece150baef2cb7185fd8688172b85e3e0865875",
      text: i18n_text_26,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/i18n/en/nop-code.i18n.yaml",
      rel_path: "i18n/en/nop-code.i18n.yaml",
      sha256: "e0769302a6fafa4bd584f078d2173cb79d45e181a784dad25c776bb0e91ea864",
      text: i18n_text_27,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-code.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-code.i18n.yaml",
      sha256: "f14f3e81972850316e454daef7bc615203307b5f210fd28dc552049884a462d0",
      text: i18n_text_28,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/i18n/zh-CN/nop-code.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-code.i18n.yaml",
      sha256: "08928910c7dc468f65797e88e2ff6dc8e24517c59149a3ddc2d782957004f3ca",
      text: i18n_text_29,
    },
    {
      path: "nop-code/nop-code-web/src/main/resources/_vfs/i18n/en/_nop-code-web.i18n.yaml",
      rel_path: "i18n/en/_nop-code-web.i18n.yaml",
      sha256: "226b92827b6016c5754dee79cc16a721a878c5c6559213e55e670b4a9f13b5e3",
      text: i18n_text_30,
    },
    {
      path: "nop-code/nop-code-web/src/main/resources/_vfs/i18n/en/nop-code-web.i18n.yaml",
      rel_path: "i18n/en/nop-code-web.i18n.yaml",
      sha256: "78cd957805c04778366c0bb76cd001e0072a8da0946f52b55194150269def245",
      text: i18n_text_31,
    },
    {
      path: "nop-credential/nop-credential-meta/src/main/resources/_vfs/i18n/en/_nop-credential.i18n.yaml",
      rel_path: "i18n/en/_nop-credential.i18n.yaml",
      sha256: "533c5b353a702d3ae6a4fe09067583ed71db147194bb0daa00705958159c8863",
      text: i18n_text_32,
    },
    {
      path: "nop-credential/nop-credential-meta/src/main/resources/_vfs/i18n/en/nop-credential.i18n.yaml",
      rel_path: "i18n/en/nop-credential.i18n.yaml",
      sha256: "11c1ee396aef56845b5c5f94bff1356fbd2999f467d469202ce6cc05e01c2571",
      text: i18n_text_33,
    },
    {
      path: "nop-credential/nop-credential-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-credential.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-credential.i18n.yaml",
      sha256: "2f086a310edb6b494608d1b9f4d241fc2ab32e042c28e5528a63701b773c91c8",
      text: i18n_text_34,
    },
    {
      path: "nop-credential/nop-credential-meta/src/main/resources/_vfs/i18n/zh-CN/nop-credential.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-credential.i18n.yaml",
      sha256: "675568cc7c91c2c3dcc8039e44bf7639681399dee408ab99266d11d06d95305d",
      text: i18n_text_35,
    },
    {
      path: "nop-credential/nop-credential-web/src/main/resources/_vfs/i18n/en/_nop-credential-web.i18n.yaml",
      rel_path: "i18n/en/_nop-credential-web.i18n.yaml",
      sha256: "0db96c8a8e10c678ee4a7447af3b53efa697a72135f95b00ad4c5574493da92a",
      text: i18n_text_36,
    },
    {
      path: "nop-credential/nop-credential-web/src/main/resources/_vfs/i18n/en/nop-credential-web.i18n.yaml",
      rel_path: "i18n/en/nop-credential-web.i18n.yaml",
      sha256: "af8b77479f4d025a667d6b53109329c27469eee9ea7ac4b3ccfa4b71a8be4e63",
      text: i18n_text_37,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/i18n/en/_nop-datav.i18n.yaml",
      rel_path: "i18n/en/_nop-datav.i18n.yaml",
      sha256: "43889cd788d73d3ed7de77d875f6f9b66913339ecacf8fa6af1eb0d26de2a3b3",
      text: i18n_text_38,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/i18n/en/nop-datav-errors.i18n.yaml",
      rel_path: "i18n/en/nop-datav-errors.i18n.yaml",
      sha256: "c7ea28f418860b7283b2128e47f33a68b804403d9986d50a4111594f73c6e6eb",
      text: i18n_text_39,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/i18n/en/nop-datav.i18n.yaml",
      rel_path: "i18n/en/nop-datav.i18n.yaml",
      sha256: "6677d07157143c7b4d4686c1ae609205c45370b3ef3fa0ea1a2abe37eecf53e4",
      text: i18n_text_40,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-datav.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-datav.i18n.yaml",
      sha256: "9b119e7c1dc6a20f67a72bed8510b3e0b8ebc1bb585c72fe1dbb0607c03d985f",
      text: i18n_text_41,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/i18n/zh-CN/nop-datav.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-datav.i18n.yaml",
      sha256: "7854e544b3811eb37e20e68e725e8f2b079263d3eedd58b95d71fce03e5e517f",
      text: i18n_text_42,
    },
    {
      path: "nop-datav/nop-datav-web/src/main/resources/_vfs/i18n/en/_nop-datav-web.i18n.yaml",
      rel_path: "i18n/en/_nop-datav-web.i18n.yaml",
      sha256: "df25f8f03c559c6b665bf0c272eb495b1138be41a0529a9e41340174381fc5c4",
      text: i18n_text_43,
    },
    {
      path: "nop-datav/nop-datav-web/src/main/resources/_vfs/i18n/en/nop-datav-web.i18n.yaml",
      rel_path: "i18n/en/nop-datav-web.i18n.yaml",
      sha256: "35bd1620d3bfb67948ec67dc59eeab7e0dd0e1b25d29dd33e272896a91507558",
      text: i18n_text_44,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/i18n/en/_demo-ddd.i18n.yaml",
      rel_path: "i18n/en/_demo-ddd.i18n.yaml",
      sha256: "97015a9e3c0630ce836cc3eca6b67b5bacd94330a152f680054e699cf12dd98d",
      text: i18n_text_45,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/i18n/en/demo-ddd.i18n.yaml",
      rel_path: "i18n/en/demo-ddd.i18n.yaml",
      sha256: "bd73592896c4c5ab258359ba4170c25a6325df628b9dce92dfef3e4f487a7557",
      text: i18n_text_46,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/i18n/zh-CN/_demo-ddd.i18n.yaml",
      rel_path: "i18n/zh-CN/_demo-ddd.i18n.yaml",
      sha256: "f12c9610f0b6c35ce748442180656950d8306d48f9b36ed2fece893a7bd42ad5",
      text: i18n_text_47,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/i18n/zh-CN/demo-ddd.i18n.yaml",
      rel_path: "i18n/zh-CN/demo-ddd.i18n.yaml",
      sha256: "74abff2dd6d762f1054f671e56445aa369c675ca5effce4788d775234661e222",
      text: i18n_text_48,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-web/src/main/resources/_vfs/i18n/en/_demo-ddd-web.i18n.yaml",
      rel_path: "i18n/en/_demo-ddd-web.i18n.yaml",
      sha256: "660520606dcec7866a0e4086d2e093121a81cb0bb8683d98f1f06cd35597bd1b",
      text: i18n_text_49,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-web/src/main/resources/_vfs/i18n/en/demo-ddd-web.i18n.yaml",
      rel_path: "i18n/en/demo-ddd-web.i18n.yaml",
      sha256: "d4ac9342b8f67792aa9cac5a28d6c0a6d067f975275aa4f5b3da137de617c845",
      text: i18n_text_50,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/i18n/en/nop-demo.i18n.yaml",
      rel_path: "i18n/en/nop-demo.i18n.yaml",
      sha256: "55c502f61f1eb5fd061e00db3695016714f32501fa8bb7eec4410e7011bd009f",
      text: i18n_text_51,
    },
    {
      path: "nop-demo/nop-spring-demo/src/main/resources/_vfs/i18n/en/nop-demo.i18n.yaml",
      rel_path: "i18n/en/nop-demo.i18n.yaml",
      sha256: "55c502f61f1eb5fd061e00db3695016714f32501fa8bb7eec4410e7011bd009f",
      text: i18n_text_52,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/i18n/en/_nop-dyn.i18n.yaml",
      rel_path: "i18n/en/_nop-dyn.i18n.yaml",
      sha256: "4dc2d1a8b0400391c069133515d5177c5f08750f45286994c1f03df1fa1eaea2",
      text: i18n_text_53,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/i18n/en/nop-dyn.i18n.yaml",
      rel_path: "i18n/en/nop-dyn.i18n.yaml",
      sha256: "8fd98b60f4341daf709e9013b38597cdaff40f1d7f58de748eb927baaab62db6",
      text: i18n_text_54,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-dyn.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-dyn.i18n.yaml",
      sha256: "67d19510e9be1df3757d288e6ed028b980da6783cc6d2bb68b63dd5c41368308",
      text: i18n_text_55,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/i18n/zh-CN/nop-dyn.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-dyn.i18n.yaml",
      sha256: "9a3beca716758e73aa0796e5b71e8f60634c9baf628f109243891fda8577791e",
      text: i18n_text_56,
    },
    {
      path: "nop-dyn/nop-dyn-web/src/main/resources/_vfs/i18n/en/_nop-dyn-web.i18n.yaml",
      rel_path: "i18n/en/_nop-dyn-web.i18n.yaml",
      sha256: "fa04165f8675be9691ee2322aaf87aa44d094110bcfc51d5d3e25a8e330bcb73",
      text: i18n_text_57,
    },
    {
      path: "nop-dyn/nop-dyn-web/src/main/resources/_vfs/i18n/en/nop-dyn-web.i18n.yaml",
      rel_path: "i18n/en/nop-dyn-web.i18n.yaml",
      sha256: "236d7c5d104e15dc71fa4d506abf952156ac7479c0868502bd7237ee0f27e05f",
      text: i18n_text_58,
    },
    {
      path: "nop-file/nop-file-meta/src/main/resources/_vfs/i18n/en/_nop-file.i18n.yaml",
      rel_path: "i18n/en/_nop-file.i18n.yaml",
      sha256: "b0c1ed012b8f21d95569ab8f947b03619317aed16cefa62fd3e68f65ae344e01",
      text: i18n_text_59,
    },
    {
      path: "nop-file/nop-file-meta/src/main/resources/_vfs/i18n/en/nop-file.i18n.yaml",
      rel_path: "i18n/en/nop-file.i18n.yaml",
      sha256: "a9c2ccbd2f0a6b2905a5d5856757b6ea722232b055343b0632cfbf015c1730b6",
      text: i18n_text_60,
    },
    {
      path: "nop-file/nop-file-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-file.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-file.i18n.yaml",
      sha256: "6c9ad97633b2c1259205a3cbffd7e3443bd9e3f178250e66b50bfffc8d82b2f2",
      text: i18n_text_61,
    },
    {
      path: "nop-file/nop-file-meta/src/main/resources/_vfs/i18n/zh-CN/nop-file.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-file.i18n.yaml",
      sha256: "da7315ecd7057eb95a4226954b2168fb4eadb9672eae836aca9b95ffbd0eb8d9",
      text: i18n_text_62,
    },
    {
      path: "nop-file/nop-file-web/src/main/resources/_vfs/i18n/en/_nop-file-web.i18n.yaml",
      rel_path: "i18n/en/_nop-file-web.i18n.yaml",
      sha256: "5cf37f9f36f1c8673eec9b32d1b2a107d0e567b26b3cd3b968ad34155452930f",
      text: i18n_text_63,
    },
    {
      path: "nop-file/nop-file-web/src/main/resources/_vfs/i18n/en/nop-file-web.i18n.yaml",
      rel_path: "i18n/en/nop-file-web.i18n.yaml",
      sha256: "c89ed9fa05ca8d1e6734ab54d5604b6010763e8b835641891e11e32e8bca56ff",
      text: i18n_text_64,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/i18n/en/nop-web.i18n.yaml",
      rel_path: "i18n/en/nop-web.i18n.yaml",
      sha256: "30003af75defccaf02b395e75c5c07e47a2ed32f5419e57482a2c112b59e624b",
      text: i18n_text_65,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/i18n/zh-CN/nop-web.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-web.i18n.yaml",
      sha256: "7ed243b74fddac0c1f960e4f7039293cfc6a51233f67eb8e3a912ec4d7bd84fc",
      text: i18n_text_66,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/i18n/en/_nop-job.i18n.yaml",
      rel_path: "i18n/en/_nop-job.i18n.yaml",
      sha256: "8b1ecdbf1300fdd957189265e2c19eef1ae6e33c379d132f221e452233d424d1",
      text: i18n_text_67,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/i18n/en/nop-job.i18n.yaml",
      rel_path: "i18n/en/nop-job.i18n.yaml",
      sha256: "76c3bd75a0c1792aa9bf93406318275f9a939e936be28ab49a4d25904739f877",
      text: i18n_text_68,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-job.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-job.i18n.yaml",
      sha256: "7a29b934a71bb1d4c2d046604e8bb7ea43fbb64aa1eed1d8b1ff70ea69a1b009",
      text: i18n_text_69,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/i18n/zh-CN/nop-job.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-job.i18n.yaml",
      sha256: "b6399e530628eeaed9e79dabb9889e064625cf148da9d86748ae45ec45f16d7f",
      text: i18n_text_70,
    },
    {
      path: "nop-job/nop-job-web/src/main/resources/_vfs/i18n/en/_nop-job-web.i18n.yaml",
      rel_path: "i18n/en/_nop-job-web.i18n.yaml",
      sha256: "a136bbc92060ceeb305af1c015eccfd64ba4cbd5321b2c1ff8013857e94cc0ff",
      text: i18n_text_71,
    },
    {
      path: "nop-job/nop-job-web/src/main/resources/_vfs/i18n/en/nop-job-web.i18n.yaml",
      rel_path: "i18n/en/nop-job-web.i18n.yaml",
      sha256: "457bc65e77b92381f3d1211afa516600cf390987af36d4c062740b258389ca54",
      text: i18n_text_72,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/i18n/en/nop-core.i18n.yaml",
      rel_path: "i18n/en/nop-core.i18n.yaml",
      sha256: "0f09f8cc3feb824b7e27270d33c5e336b13387fc86cf3b6b66a209ff4698c66a",
      text: i18n_text_73,
    },
    {
      path: "nop-kernel/nop-core/src/test/resources/_vfs/i18n/en/test.i18n.yaml",
      rel_path: "i18n/en/test.i18n.yaml",
      sha256: "8da2a956938d128034849ec71c355310c5d49fb25d58029d26c362d0617ce7d2",
      text: i18n_text_74,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/i18n/en/_nop-metadata.i18n.yaml",
      rel_path: "i18n/en/_nop-metadata.i18n.yaml",
      sha256: "943009ed5c12a8f9f444d499a29bd10e79c61d5e4f7d802549355f1bfbced400",
      text: i18n_text_75,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/i18n/en/nop-metadata.i18n.yaml",
      rel_path: "i18n/en/nop-metadata.i18n.yaml",
      sha256: "4aed0da0b1a1d5bb45fa482cfaaa79b262b9b72ecfba5f55236dca1095159f97",
      text: i18n_text_76,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-metadata.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-metadata.i18n.yaml",
      sha256: "c3c7df3578b0777d167bff560d7df4f86accc2d27f1ddf4c06da80b362a881b2",
      text: i18n_text_77,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/i18n/zh-CN/nop-metadata.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-metadata.i18n.yaml",
      sha256: "9d9007f8819a4845404aeb985d62a57b70c7cbdcf4292b03573ec40fc8bc3101",
      text: i18n_text_78,
    },
    {
      path: "nop-metadata/nop-metadata-web/src/main/resources/_vfs/i18n/en/_nop-metadata-web.i18n.yaml",
      rel_path: "i18n/en/_nop-metadata-web.i18n.yaml",
      sha256: "1abecd41a0349a85f4181b8a9a7984c7f876eca3e77cbae5fc73650826edcd96",
      text: i18n_text_79,
    },
    {
      path: "nop-metadata/nop-metadata-web/src/main/resources/_vfs/i18n/en/nop-metadata-web.i18n.yaml",
      rel_path: "i18n/en/nop-metadata-web.i18n.yaml",
      sha256: "6d3319cf0a75d279f15de069e3bf496bb9fb1a7a82c450606e592cb17b0f8f12",
      text: i18n_text_80,
    },
    {
      path: "nop-report/nop-report-meta/src/main/resources/_vfs/i18n/en/_nop-report.i18n.yaml",
      rel_path: "i18n/en/_nop-report.i18n.yaml",
      sha256: "373144ca184894ff837065aafc9b06dbedc555105a1dd8d9f0a7d061dce0a5cc",
      text: i18n_text_81,
    },
    {
      path: "nop-report/nop-report-meta/src/main/resources/_vfs/i18n/en/nop-report.i18n.yaml",
      rel_path: "i18n/en/nop-report.i18n.yaml",
      sha256: "15be903172db9e284a7285ceb71d44de076425c834bbf96666e309921d704f77",
      text: i18n_text_82,
    },
    {
      path: "nop-report/nop-report-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-report.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-report.i18n.yaml",
      sha256: "4abf4e723f48735750625b4d0ae85de35f14f9c994088df81bf356cd17a75032",
      text: i18n_text_83,
    },
    {
      path: "nop-report/nop-report-meta/src/main/resources/_vfs/i18n/zh-CN/nop-report.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-report.i18n.yaml",
      sha256: "6bc6d22d8fc80b4748112e674da964c70f804646a77d77916187b16e02c0e06c",
      text: i18n_text_84,
    },
    {
      path: "nop-report/nop-report-web/src/main/resources/_vfs/i18n/en/_nop-report-web.i18n.yaml",
      rel_path: "i18n/en/_nop-report-web.i18n.yaml",
      sha256: "825ed6d5d3f3a5a20ab301ab504208d7f6c1ccc906cc211d67a5b970c5d0ba7b",
      text: i18n_text_85,
    },
    {
      path: "nop-report/nop-report-web/src/main/resources/_vfs/i18n/en/nop-report-web.i18n.yaml",
      rel_path: "i18n/en/nop-report-web.i18n.yaml",
      sha256: "b520cf1b663fa07b265f11a755a9674aa451f1fb4bae109608aaf997d15baa24",
      text: i18n_text_86,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/i18n/en/_nop-retry.i18n.yaml",
      rel_path: "i18n/en/_nop-retry.i18n.yaml",
      sha256: "bdd0ddeee837fa572029d5ca06a412189e7a7b3455ce1686b36e2ab7b0a2ed56",
      text: i18n_text_87,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/i18n/en/nop-retry.i18n.yaml",
      rel_path: "i18n/en/nop-retry.i18n.yaml",
      sha256: "1d800b8565bea7c9a86b075e7e2642bafe2793c387c809e1b9cc6028e783e1ea",
      text: i18n_text_88,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-retry.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-retry.i18n.yaml",
      sha256: "24b825998ee095893f3505fd98af0cc02ea58eb06f3380cd0aa03807586e8860",
      text: i18n_text_89,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/i18n/zh-CN/nop-retry.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-retry.i18n.yaml",
      sha256: "c65e2132a8f45669096198ba1dc3e7696d15cac7c6cac03dfec2a9d31267be03",
      text: i18n_text_90,
    },
    {
      path: "nop-retry/nop-retry-web/src/main/resources/_vfs/i18n/en/_nop-retry-web.i18n.yaml",
      rel_path: "i18n/en/_nop-retry-web.i18n.yaml",
      sha256: "a1a065827db967b1cdbd6bea969b34624712ded895e777145fdc73c2ec5f1938",
      text: i18n_text_91,
    },
    {
      path: "nop-retry/nop-retry-web/src/main/resources/_vfs/i18n/en/nop-retry-web.i18n.yaml",
      rel_path: "i18n/en/nop-retry-web.i18n.yaml",
      sha256: "5fac7fb058c2e8b8eb7db08c51c466356cbb3e37bb7d963ee5d6c3766341747a",
      text: i18n_text_92,
    },
    {
      path: "nop-rule/nop-rule-meta/src/main/resources/_vfs/i18n/en/_nop-rule.i18n.yaml",
      rel_path: "i18n/en/_nop-rule.i18n.yaml",
      sha256: "e477f22cbc2cb7a05eceab097be8ac7eac85d8979fb75d3641015917d5080398",
      text: i18n_text_93,
    },
    {
      path: "nop-rule/nop-rule-meta/src/main/resources/_vfs/i18n/en/nop-rule.i18n.yaml",
      rel_path: "i18n/en/nop-rule.i18n.yaml",
      sha256: "2288d20d8869c4e0e9742f1ff119c137e19b6341823688fb5b7a25019a5ae525",
      text: i18n_text_94,
    },
    {
      path: "nop-rule/nop-rule-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-rule.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-rule.i18n.yaml",
      sha256: "9bc9ff2e12ef92516adc413fd1addee31e26e199e5529ac6d816ff54848c6d9a",
      text: i18n_text_95,
    },
    {
      path: "nop-rule/nop-rule-meta/src/main/resources/_vfs/i18n/zh-CN/nop-rule.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-rule.i18n.yaml",
      sha256: "77801008aa284b99861b91a7abcd626e82a8da8263bce6335ae1a32ea787caf1",
      text: i18n_text_96,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/i18n/en/_nop-rule-web.i18n.yaml",
      rel_path: "i18n/en/_nop-rule-web.i18n.yaml",
      sha256: "56f4c618b85438555934f9d97e0c1bc98e81d78225b1197cb8f6f2b1490e76df",
      text: i18n_text_97,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/i18n/en/nop-rule-web.i18n.yaml",
      rel_path: "i18n/en/nop-rule-web.i18n.yaml",
      sha256: "205fe2820b9ae1fda7517f68b3bf1861c09857c12e90a78b732807e38e487a99",
      text: i18n_text_98,
    },
    {
      path: "nop-runner/nop-cli-core/src/main/resources/_vfs/i18n/en/nop-cli-errors.i18n.yaml",
      rel_path: "i18n/en/nop-cli-errors.i18n.yaml",
      sha256: "9b5f623544e9b0796262feb6db66fc99571fbdb1316f7b06fd7765dfdb9f84aa",
      text: i18n_text_99,
    },
    {
      path: "nop-runner/nop-cli-core/src/main/resources/_vfs/i18n/zh-CN/nop-cli-errors.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-cli-errors.i18n.yaml",
      sha256: "9b4f37ade1eed1c96c0e73e2a77b54b0522df8f12139b94212b30568d1dbbbd5",
      text: i18n_text_100,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/i18n/en/nop-auth-core.i18n.yaml",
      rel_path: "i18n/en/nop-auth-core.i18n.yaml",
      sha256: "f00465bb3f619a65b1db4c7373aa0c5939b21271bf1cf3f4d3945b6dd4395c2c",
      text: i18n_text_101,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/i18n/en/_nop-sys.i18n.yaml",
      rel_path: "i18n/en/_nop-sys.i18n.yaml",
      sha256: "069e3f3fdd0a8d74dfa68e83bf5a297dde43b4ecbd42ced487a3f275d1ab2db1",
      text: i18n_text_102,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/i18n/en/nop-sys.i18n.yaml",
      rel_path: "i18n/en/nop-sys.i18n.yaml",
      sha256: "2386e10f28dfd0321c8865bd0c40a9c21320956b2aeecf0316640dd5aecd135d",
      text: i18n_text_103,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-sys.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-sys.i18n.yaml",
      sha256: "f6065ec032e440ce88c1c7fbadc9af092a357cf941cd0cf13377ae73647cedbb",
      text: i18n_text_104,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/i18n/zh-CN/nop-sys.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-sys.i18n.yaml",
      sha256: "2ffe6eed9307502059fe6e0d498d8e9ae7631df09ada09ef6172a6a69a200a28",
      text: i18n_text_105,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/i18n/en/_nop-sys-web.i18n.yaml",
      rel_path: "i18n/en/_nop-sys-web.i18n.yaml",
      sha256: "bc6beb5d10ce87ffa956f54488fec95dbb09bc5fb856dd47131479fc2fb10511",
      text: i18n_text_106,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/i18n/en/nop-sys-web.i18n.yaml",
      rel_path: "i18n/en/nop-sys-web.i18n.yaml",
      sha256: "587595f9f2f06c5b6231aee6233807f600d063be8778df766053d90838e40441",
      text: i18n_text_107,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/i18n/en/_nop-task.i18n.yaml",
      rel_path: "i18n/en/_nop-task.i18n.yaml",
      sha256: "1af26856d45ddbeea5f691cc444e9c7893974927eba97fbfd93f4bddd0c7de6e",
      text: i18n_text_108,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/i18n/en/nop-task.i18n.yaml",
      rel_path: "i18n/en/nop-task.i18n.yaml",
      sha256: "dc7e182b5410596e6aa903be925717625383116449921b6a938252b4a301646e",
      text: i18n_text_109,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-task.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-task.i18n.yaml",
      sha256: "06fd191d978c864e1a0e92118d231c38574a08308beb03f55c2ad25e6a25373f",
      text: i18n_text_110,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/i18n/zh-CN/nop-task.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-task.i18n.yaml",
      sha256: "fbb8ce410b3fa625f8d5e7e9a7d475c06c6212b995e7aefbb4080aee0a3fee0c",
      text: i18n_text_111,
    },
    {
      path: "nop-task/nop-task-web/src/main/resources/_vfs/i18n/en/_nop-task-web.i18n.yaml",
      rel_path: "i18n/en/_nop-task-web.i18n.yaml",
      sha256: "7b76ab1b34675cace8f881c39362f525f6da9bba32c6410b35566534877fe584",
      text: i18n_text_112,
    },
    {
      path: "nop-task/nop-task-web/src/main/resources/_vfs/i18n/en/nop-task-web.i18n.yaml",
      rel_path: "i18n/en/nop-task-web.i18n.yaml",
      sha256: "207750f7b2d46001f95f4c7fdd05a1ba26cd031f3d54b9c8146b41bce972f1a3",
      text: i18n_text_113,
    },
    {
      path: "nop-tcc/nop-tcc-meta/src/main/resources/_vfs/i18n/en/_nop-tcc.i18n.yaml",
      rel_path: "i18n/en/_nop-tcc.i18n.yaml",
      sha256: "aa3295f022cedb7c813ac6e2a8be4de437d500557f002773cada62e89ceea8d7",
      text: i18n_text_114,
    },
    {
      path: "nop-tcc/nop-tcc-meta/src/main/resources/_vfs/i18n/en/nop-tcc.i18n.yaml",
      rel_path: "i18n/en/nop-tcc.i18n.yaml",
      sha256: "34c12fdf32cb34c4cabab33db6a837d19db3fadec9df8b6efd1f991b40ffca54",
      text: i18n_text_115,
    },
    {
      path: "nop-tcc/nop-tcc-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-tcc.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-tcc.i18n.yaml",
      sha256: "cc47ccc15ec1fd145428081d4187c202037598ae8c756b1e36ed68257bd32f07",
      text: i18n_text_116,
    },
    {
      path: "nop-tcc/nop-tcc-meta/src/main/resources/_vfs/i18n/zh-CN/nop-tcc.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-tcc.i18n.yaml",
      sha256: "e385671d1e05d4628100a5df88036224a0869ea13143b2f5e80d31a183bb55a3",
      text: i18n_text_117,
    },
    {
      path: "nop-tcc/nop-tcc-web/src/main/resources/_vfs/i18n/en/_nop-tcc-web.i18n.yaml",
      rel_path: "i18n/en/_nop-tcc-web.i18n.yaml",
      sha256: "3cad94ff046dcafb2c7c4ed3e36237dcf1cb344deec14f3e53e13789e0129949",
      text: i18n_text_118,
    },
    {
      path: "nop-tcc/nop-tcc-web/src/main/resources/_vfs/i18n/en/nop-tcc-web.i18n.yaml",
      rel_path: "i18n/en/nop-tcc-web.i18n.yaml",
      sha256: "4fd6c28b7774df40bcaa6c35298d136e223e50765702f8ef31ee8a798591068c",
      text: i18n_text_119,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/i18n/en/_nop-wf.i18n.yaml",
      rel_path: "i18n/en/_nop-wf.i18n.yaml",
      sha256: "a4746294c3491d1c2d93e3d0614f01b203fa8554a44311abb8267a4366149fb1",
      text: i18n_text_120,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/i18n/en/nop-wf.i18n.yaml",
      rel_path: "i18n/en/nop-wf.i18n.yaml",
      sha256: "ab6814b2dfd2c114fd58ffcca6fde34af9fcea0c04af1b41c822953c91059141",
      text: i18n_text_121,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/i18n/zh-CN/_nop-wf.i18n.yaml",
      rel_path: "i18n/zh-CN/_nop-wf.i18n.yaml",
      sha256: "f4e50616f349c68d0d279ce998e15ef95a2c10b8cbd6b64c3b4a4a721461c286",
      text: i18n_text_122,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/i18n/zh-CN/nop-wf.i18n.yaml",
      rel_path: "i18n/zh-CN/nop-wf.i18n.yaml",
      sha256: "bb6ac38e41f7f80dee13e5af2f7978bd30bedd785a437285304bea7d2b39df50",
      text: i18n_text_123,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/i18n/en/_nop-wf-web.i18n.yaml",
      rel_path: "i18n/en/_nop-wf-web.i18n.yaml",
      sha256: "376a417e49ad6069a15a35ed91572f04e3785ec5a0579f8f6b56dcd3730ac25b",
      text: i18n_text_124,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/i18n/en/nop-wf-web.i18n.yaml",
      rel_path: "i18n/en/nop-wf-web.i18n.yaml",
      sha256: "21e80e96efcfdae6681a4bf4cb9a10cc08861c30fe67ff842fed653930d02d43",
      text: i18n_text_125,
    },
  ]
}

///|
/// inventory `i18n` family 全量 item 数（total = src + build）。
pub const EXPECTED_I18N_COUNT : Int32 = 252

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_I18N_SRC_COUNT : Int32 = 126

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_I18N_BUILD_COUNT : Int32 = 126
