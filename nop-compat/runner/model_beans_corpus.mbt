/// inventory `beans` family 全量语料（506 items = src 264 +
/// 构建副本 242（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct BeansCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 beans_text_0
let beans_text_0 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Engine-aware tool executors that require access to IAgentEngine / IAgentMessenger.\n" +
  "         These beans are auto-collected by the existing <ioc:collect-beans by-type=\"...IToolExecutor\"/>\n" +
  "         in nop-ai-toolkit's ai-toolkit-defaults.beans.xml. -->\n" +
  "\n" +
  "    <bean id=\"ai-agent-tools:call-agent\" class=\"io.nop.ai.agent.tool.CallAgentExecutor\"/>\n" +
  "    <bean id=\"ai-agent-tools:send-message\" class=\"io.nop.ai.agent.tool.SendMessageExecutor\"/>\n" +
  "\n" +
  "    <!-- Working-memory tool executors (plan 189). Same auto-collect path\n" +
  "         via <ioc:collect-beans by-type=\"...IToolExecutor\"/>. Each tool\n" +
  "         reads the per-session IAiMemoryStore from AgentToolExecuteContext. -->\n" +
  "    <bean id=\"ai-agent-tools:read-memory\" class=\"io.nop.ai.agent.tool.ReadMemoryExecutor\"/>\n" +
  "    <bean id=\"ai-agent-tools:write-memory\" class=\"io.nop.ai.agent.tool.WriteMemoryExecutor\"/>\n" +
  "    <bean id=\"ai-agent-tools:search-memory\" class=\"io.nop.ai.agent.tool.SearchMemoryExecutor\"/>\n" +
  "\n" +
  "    <!-- Team-aware tool executors (plan 225 / L4-8-team-tools). Each tool\n" +
  "         reads the ITeamManager / ITeamTaskStore from AgentToolExecuteContext.\n" +
  "         NoOp defaults (NoOpTeamManager + NoOpTeamTaskStore) cause honest\n" +
  "         \"not enabled\" reports, not silent success. Same auto-collect path. -->\n" +
  "    <bean id=\"ai-agent-tools:team-send-message\" class=\"io.nop.ai.agent.tool.TeamSendMessageExecutor\"/>\n" +
  "    <bean id=\"ai-agent-tools:team-status\" class=\"io.nop.ai.agent.tool.TeamStatusExecutor\"/>\n" +
  "    <bean id=\"ai-agent-tools:team-task-create\" class=\"io.nop.ai.agent.tool.TeamTaskCreateExecutor\"/>\n" +
  "    <bean id=\"ai-agent-tools:team-task-update\" class=\"io.nop.ai.agent.tool.TeamTaskUpdateExecutor\"/>\n" +
  "\n" +
  "    <!-- Team-execute-flow tool executor (plan 239 / L4-team-execute-flow-llm-tool).\n" +
  "         The top Layer 4 LLM entry point that drives TeamTaskFlowOrchestrator\n" +
  "         to execute the caller's team task DAG via a tool call. Resolves the\n" +
  "         caller's team from the session (no teamId parameter), enforces the\n" +
  "         WRITE ACL, then per-invocation constructs the orchestrator with the\n" +
  "         wire-at-consumer member spawner (NoOp shipped default → zero\n" +
  "         regression; functional spawner → run-time auto-spawn of unbound\n" +
  "         members). Same auto-collect path. -->\n" +
  "    <bean id=\"ai-agent-tools:team-execute-flow\" class=\"io.nop.ai.agent.tool.TeamExecuteFlowExecutor\"/>\n" +
  "\n" +
  "    <!-- Plan 296 (WS2): tag-visibility meta-tool. Reads/mutates the current\n" +
  "         AgentSession's activeTags via AgentToolExecuteContext.getSession().\n" +
  "         Declared meta=true in set-active-tags.tool.xml so it is always visible\n" +
  "         to the LLM regardless of activeTags filtering. -->\n" +
  "    <bean id=\"ai-agent-tools:set-active-tags\" class=\"io.nop.ai.agent.tool.SetActiveTagsExecutor\"/>\n" +
  "\n" +
  "    <!-- Design §3.3 (spill): read-side tool for oversized spilled tool results.\n" +
  "         Reads the same per-session ISpillStore instance as the dispatcher\n" +
  "         write side via AgentToolExecuteContext.getSession(). Same auto-collect\n" +
  "         path. -->\n" +
  "    <bean id=\"ai-agent-tools:read-spill\" class=\"io.nop.ai.agent.tool.ReadSpillExecutor\"/>\n" +
  "\n" +
  "    <!-- Plan 2301 (WI25): background task management tools. Both resolve the\n" +
  "         engine-owned IBackgroundTaskRegistry via the\n" +
  "         AgentToolExecuteContext.getBackgroundTaskRegistry() bridge; unknown\n" +
  "         taskIds / cross-session access fail loud. Declared meta=true in their\n" +
  "         .tool.xml (always visible to the LLM). Same auto-collect path. -->\n" +
  "    <bean id=\"ai-agent-tools:task-output\" class=\"io.nop.ai.agent.tool.TaskOutputExecutor\"/>\n" +
  "    <bean id=\"ai-agent-tools:task-stop\" class=\"io.nop.ai.agent.tool.TaskStopExecutor\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_1
let beans_text_1 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Import the actual agent tools beans (the file under test) -->\n" +
  "    <import resource=\"/nop/ai/beans/ai-agent-tools.beans.xml\"/>\n" +
  "\n" +
  "    <!-- Provider that collects all IToolExecutor beans by type,\n" +
  "         mirroring nop-ai-toolkit's ai-toolkit-defaults.beans.xml collect-beans -->\n" +
  "    <bean id=\"testToolExecutorProvider\" class=\"io.nop.ai.toolkit.executor.DefaultToolExecutorProvider\">\n" +
  "        <property name=\"executors\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.ai.toolkit.api.IToolExecutor\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_2
let beans_text_2 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- nop-ai-code-analyzer: code analysis utility classes.\n" +
  "         These are loaded on-demand via skill mechanism, not as IoC beans.\n" +
  "         No IToolExecutor implementations currently exist in this module. -->\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_3
let beans_text_3 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopPromptTemplateManager\" class=\"io.nop.ai.core.prompt.PromptTemplateManager\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopChatService\" class=\"io.nop.ai.core.service.ChatServiceImpl\" ioc:default=\"true\"\n" +
  "          ioc:type=\"io.nop.ai.api.chat.IChatService\"/>\n" +
  "\n" +
  "    <!-- K1（plan knowledge-rag/01）：IEmbeddingModel 首个平台生产实现。未配置\n" +
  "         nop.ai.embedding.default-llm 时 bean 可创建、首次调用 fail-loud\n" +
  "         （ERR_AI_EMBEDDING_NO_PROVIDER），消费方 wiring 期 fail-fast 语义可观察。\n" +
  "         CRA 3.1-C4-004（plan 2498 Phase 4）：destroy-method 注册生命周期销毁钩子，\n" +
  "         容器关闭时有界终结惰性创建的内部重试调度器，无常驻孤儿线程残留。 -->\n" +
  "    <bean id=\"nopAiEmbeddingModel\" class=\"io.nop.ai.core.service.EmbeddingServiceImpl\" ioc:default=\"true\"\n" +
  "          ioc:type=\"io.nop.ai.core.api.embedding.IEmbeddingModel\" destroy-method=\"stop\"/>\n" +
  "\n" +
  "    <bean id=\"nopAiChatLogger\" class=\"io.nop.ai.core.service.DefaultChatLogger\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopAiChatResponseCache\" class=\"io.nop.ai.core.persist.DefaultAiChatResponseCache\" ioc:default=\"true\">\n" +
  "        <property name=\"cacheDir\" value=\"/nop/ai/cache\"/>\n" +
  "        <property name=\"cacheTtlSeconds\" value=\"@cfg:nop.ai.service.cache-ttl|0\"/>\n" +
  "        <!-- 3.1-C5-002 (plan 2556 裁定 D): disk envelope bounds -->\n" +
  "        <property name=\"maxEntries\" value=\"@cfg:nop.ai.service.cache-max-entries|1000\"/>\n" +
  "        <property name=\"maxEntryBytes\" value=\"@cfg:nop.ai.service.cache-max-entry-bytes|2097152\"/>\n" +
  "        <property name=\"chatExchangePersister\" ref=\"nopChatExchangePersister\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopChatExchangePersister\" class=\"io.nop.ai.core.persist.DefaultChatExchangePersister\"\n" +
  "          ioc:default=\"true\">\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_4
let beans_text_4 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- plan 2415: the deepwiki test classpath has no nopRawHttpClient\n" +
  "         implementation, so the conditional default bean nopHttpClient never\n" +
  "         activates and the ai-defaults graph fails at startup when building\n" +
  "         nopChatService.httpClient. Register a fail-loud stub for the by-type\n" +
  "         injection; the smoke tests never issue HTTP. -->\n" +
  "    <bean id=\"testStubHttpClient\" class=\"io.nop.ai.deepwiki.mock.StubHttpClient\"\n" +
  "          ioc:type=\"io.nop.http.api.client.IHttpClient\" primary=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_5
let beans_text_5 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_6
let beans_text_6 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- M7-P1 round-3 (this plan): feishu protocol beans are a REQUIRED part\n" +
  "         of the gateway's production bean set (nopFeishuConnector @Inject\n" +
  "         FeishuClient/FeishuCredentials). nop-integration-feishu is a compile\n" +
  "         dependency of nop-ai-gateway, so its beans.xml is always present on a\n" +
  "         gateway classpath — import it here so the auto-assembly (via\n" +
  "         /nop/autoconfig/nop-ai-gateway.beans) resolves the connector's\n" +
  "         injections. -->\n" +
  "\n" +
  "    <import resource=\"/nop/integration/feishu/beans/feishu-defaults.beans.xml\"/>\n" +
  "\n" +
  "    <!-- 本文件经 /nop/autoconfig/nop-ai-gateway.beans 对所有 IoC 容器自动装配。\n" +
  "         标注 ioc:condition/on-class 的 bean 依赖可选 classpath（nop-gateway /\n" +
  "         nop-ai-core / nop-ai-dao）：类缺失时跳过注册，保证刻意排除这些\n" +
  "         artifact 的精简测试 classpath（如 nop-auth-service W6-2 E2E）仍能\n" +
  "         构建容器；完整部署中这些类必然在场（compile 依赖），条件恒为真。 -->\n" +
  "    <bean id=\"nopBackendMessageConverter_AI_DIALECT\"\n" +
  "          class=\"io.nop.ai.gateway.AiDialectBackendMessageConverter\"\n" +
  "          ioc:type=\"io.nop.gateway.conversion.IBackendMessageConverter\">\n" +
  "        <property name=\"frontendLlm\" value=\"openai\"/>\n" +
  "        <property name=\"backendLlm\" value=\"openai\"/>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.gateway.conversion.IBackendMessageConverter</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Channel transport layer (W1): unified registry + lifecycle for all\n" +
  "         IChannelConnector beans. Concrete connectors (FeishuConnector etc.)\n" +
  "         arrive in W5 and are auto-collected here by type. With no connectors\n" +
  "         registered yet the collected list is empty and startAll/stopAll are\n" +
  "         legitimate no-ops over an empty set (not a silent skip of work). -->\n" +
  "    <bean id=\"nopChannelConnectorManager\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelConnectorManager\">\n" +
  "        <property name=\"connectors\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.ai.gateway.channel.IChannelConnector\"\n" +
  "                               ioc:ignore-depends=\"true\" only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Channel session store (W1): default DB-backed IChannelSessionStore.\n" +
  "         Injected into connectors via @Inject (NopIoC). Depends on IDaoProvider\n" +
  "         + IOrmTemplate (from nop-dao, already on classpath via nop-ai-dao). -->\n" +
  "    <bean id=\"nopChannelSessionStore\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelSessionStoreImpl\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.channel.IChannelSessionStore\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.dao.entity.NopAiChannelSession</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Feishu channel connector (W5-3): bridges FeishuClient Stream messages\n" +
  "         to IAgentEngine.execute(). Auto-collected by channelConnectorManager\n" +
  "         above (by-type IChannelConnector). FeishuClient, FeishuCredentials\n" +
  "         (nopFeishuCredentials) and FeishuBindProvider beans come from\n" +
  "         nop-integration-feishu's feishu-defaults.beans.xml, imported at the\n" +
  "         top of this file (nop-integration-feishu is a compile dependency of\n" +
  "         nop-ai-gateway); IChannelSessionStore\n" +
  "         is the channelSessionStore bean above. All three are @Inject fields\n" +
  "         (protected — NopIoC constraint: no private injection).\n" +
  "         Credential precedence in FeishuConnector.resolveCredentials\n" +
  "         (P2-CHANNEL, plan 2026-09-14-1937-2):\n" +
  "           1. ChannelConfig options face: feishu.appId + feishu.appSecret pair,\n" +
  "              or the feishu.credentials object (literal semantics; the options\n" +
  "              face intentionally ignores feishu.credentialId);\n" +
  "           2. the injected nopFeishuCredentials bean (nop.integration.feishu.*\n" +
  "              config, incl. nop.integration.feishu.credentialId reference);\n" +
  "           3. empty credentials → FeishuClient.start fail-fast (\"appId not\n" +
  "              configured\").\n" +
  "         nop-integration-feishu is a compile dependency of nop-ai-gateway\n" +
  "         (the class is always present when this beans file loads). -->\n" +
  "    <bean id=\"nopFeishuConnector\"\n" +
  "          class=\"io.nop.ai.gateway.channel.feishu.FeishuConnector\">\n" +
  "        <!-- 与 nopChannelSessionStore 同门控：@Inject IChannelSessionStore 为必需注入，\n" +
  "             store 缺席时本 connector 必须一并跳过注册 -->\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.dao.entity.NopAiChannelSession</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Business message layer (W2): the usage-layer facade that routes\n" +
  "         identity-anchored OutboundChannelMessage (nop-integration-api) to the\n" +
  "         transport-layer IChannelConnector via the resolver + manager. The\n" +
  "         UserChannelResolver impl lives in nop-auth-service and is injected\n" +
  "         optionally (ioc:optional) so a channel-less gateway deployment that\n" +
  "         does not include nop-auth-service still starts — sendToUser then\n" +
  "         returns NO_BINDING. ChannelConnectorManager is always present (same\n" +
  "         beans file above).\n" +
  "\n" +
  "         Inbound backbone (W6-4, design §3.3 问题 B): the optional\n" +
  "         IMessageService activates \"mode 2\" (publish to the\n" +
  "         channel.inbound.{channelType} topic + internal bridge fan-out +\n" +
  "         external multi-consumers). The reference uses the REAL platform\n" +
  "         bean id nopLocalMessageService (from nop-message-core's\n" +
  "         message-core-defaults.beans.xml) — there is intentionally no bean\n" +
  "         with id \"messageService\" in the platform, so referencing a made-up id\n" +
  "         would silently resolve to null and mode 2 would never activate.\n" +
  "         ioc:optional makes this resolve to null (mode 1, direct fan-out) when\n" +
  "         no IMessageService implementation is on the deployment classpath, and\n" +
  "         to the real instance when nop-message-core (or an equivalent impl) is\n" +
  "         present. A Kafka/Pulsar deployment substitutes its own bean id. -->\n" +
  "    <bean id=\"nopChannelMessageService\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelMessageServiceImpl\"\n" +
  "          ioc:type=\"io.nop.integration.api.channel.IChannelMessageService\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <property name=\"userChannelResolver\">\n" +
  "            <ref bean=\"nopUserChannelResolver\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"channelConnectorManager\">\n" +
  "            <ref bean=\"nopChannelConnectorManager\"/>\n" +
  "        </property>\n" +
  "        <property name=\"messageService\">\n" +
  "            <ref bean=\"nopLocalMessageService\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <!-- AR-9: inbound dispatch deadline (I3 R-2-1) wired to the config\n" +
  "             item promised by ChannelMessageServiceImpl javadoc. Default 30000\n" +
  "             must stay in sync with DEFAULT_DISPATCH_TIMEOUT_MS. -->\n" +
  "        <property name=\"dispatchTimeoutMs\"\n" +
  "                  value=\"@cfg:nop.ai.gateway.channel.dispatchTimeoutMs|30000\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Scan-login orchestration (W4): the QR-scan-login callback endpoint\n" +
  "         (@BizModel \"ChannelLoginApi\", exposed as GraphQL ChannelLoginApi__loginByScan\n" +
  "         or REST /r/ChannelLoginApi__loginByScan). Registered with the FQCN id\n" +
  "         + ioc:type=\"@bean:id\" pattern used by LoginApiBizModel. The @Inject\n" +
  "         fields (IAuthTokenProvider required; ISessionBootstrap and\n" +
  "         IChannelBindService optional/@Nullable) are auto-wired by type by the\n" +
  "         container — the two auth-service beans are optional so a channel-less\n" +
  "         gateway deployment that excludes nop-auth-service still starts, and\n" +
  "         loginByScan fails explicitly on first call instead. Concrete\n" +
  "         IChannelBindProvider beans arrive in W5-2 and are auto-collected here\n" +
  "         by type; with no provider deployed yet the collection is empty and\n" +
  "         loginByScan fails explicitly on first call (no silent null). -->\n" +
  "    <bean id=\"io.nop.ai.gateway.login.ChannelLoginApiBizModel\" ioc:type=\"@bean:id\">\n" +
  "        <property name=\"channelBindProviders\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.integration.api.bind.IChannelBindProvider\"\n" +
  "                               ioc:ignore-depends=\"true\" only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Rule-based selection strategy (W5b, plan 2026-08-15-1116-1): an\n" +
  "         ISelectionStrategy implementation that runs a platform rule.xdef\n" +
  "         decision tree (nop-rule) to pick a ModelClassCandidate. Deployment\n" +
  "         opt-in: the bean exists but is NOT the default (DefaultSelectionStrategy\n" +
  "         remains the default in ModelClassRouter); W6/W7 orchestration chooses\n" +
  "         which strategy bean to inject. The ruleManager ref is ioc:optional —\n" +
  "         a gateway deployment without nop-rule-core still starts; calling\n" +
  "         select() without the wired manager fails fast with\n" +
  "         ERR_AI_AGENT_INVALID_ARG (no silent fallback). ruleName/ruleVersion\n" +
  "         are deployment-level config (rule files live under /nop/rule). -->\n" +
  "    <bean id=\"nopAiRuleBasedSelectionStrategy\"\n" +
  "          class=\"io.nop.ai.gateway.routing.RuleBasedSelectionStrategy\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.routing.ISelectionStrategy\">\n" +
  "        <property name=\"ruleManager\">\n" +
  "            <ref bean=\"nopRuleManager\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <!-- Deployment-level rule identity (rule files live under /nop/rule);\n" +
  "             the empty default means \"not configured yet\" → select() fails fast\n" +
  "             on first use until a deployment assigns the config value. -->\n" +
  "        <property name=\"ruleName\" value=\"@cfg:nop.ai.gateway.rule-selection.rule-name|\"/>\n" +
  "        <!-- ruleVersion omitted: null = latest version of the rule -->\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.gateway.routing.RuleBasedSelectionStrategy</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2686 C5：成本感知选择策略（opt-in 非 default——缺省网关仍\n" +
  "         DefaultSelectionStrategy，R6）。部署 wire：将本 bean（或\n" +
  "         nopAiRuleBasedSelectionStrategy）注入 nopChatServiceFailoverAdapter /\n" +
  "         nopAiGatewayFailoverInterceptor 的 strategy property（注释先例 L236）。\n" +
  "         钱包闸/价格视图依赖 wallet + metrics（均 ioc:optional——精简 classpath\n" +
  "         下策略退化为声明序，R6 零回归）。 -->\n" +
  "    <bean id=\"nopAiCostAwareSelectionStrategy\"\n" +
  "          class=\"io.nop.ai.gateway.routing.CostAwareSelectionStrategy\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.routing.ISelectionStrategy\">\n" +
  "        <property name=\"costMetrics\">\n" +
  "            <ref bean=\"nopAiCostMetrics\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.gateway.routing.CostAwareSelectionStrategy</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- W8 failover observability metrics (plan 2026-08-15-1615-1, OBS-01): default\n" +
  "         IFailoverMetrics implementation over micrometer (GlobalMeterRegistry, nop-job\n" +
  "         IJobWorkerMetrics precedent). Contract table lives in\n" +
  "         02-account-failover-requirement.md §3.6. ioc:default=true — a deployment that\n" +
  "         registers its own IFailoverMetrics wins. The refs below are NON-optional\n" +
  "         (Phase 1 adjudication: deployment side fails fast at container start if the\n" +
  "         bean is missing; code-side null setter = observation no-op only in\n" +
  "         tests/manual construction). -->\n" +
  "    <bean id=\"nopAiFailoverMetrics\"\n" +
  "          class=\"io.nop.ai.gateway.failover.FailoverMetricsImpl\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.failover.IFailoverMetrics\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.core.reliability.CircuitState</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- W6 local failover adapter (plan 2026-08-15-1116-2): process-shared\n" +
  "         circuit breaker + concurrency registry singletons (Phase 1 D8/M-5 —\n" +
  "         the adapter MUST inject shared singletons, never let ModelClassRouter\n" +
  "         construct per-call defaults, or breaker state and concurrency counts\n" +
  "         silently degrade to per-call locality) and the IChatService adapter\n" +
  "         itself. The adapter is a NON-default bean (ioc:default stays on\n" +
  "         nopChatService in nop-ai-core) so existing by-type IChatService\n" +
  "         consumers (e.g. nop-wf-ai WfAiHelper) keep their zero-regression\n" +
  "         behavior; deployments switch by wiring their injection target to\n" +
  "         nopChatServiceFailoverAdapter (W8 documents the usage). -->\n" +
  "    <bean id=\"nopFailoverCircuitBreaker\"\n" +
  "          class=\"io.nop.ai.core.reliability.ThresholdBreaker\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.core.reliability.ThresholdBreaker</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopFailoverConcurrencyRegistry\"\n" +
  "          class=\"io.nop.ai.gateway.routing.ConcurrencyRegistry\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.gateway.routing.ConcurrencyRegistry</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 2026-10-13 诊断（plan 2438 引入 cli-core test 依赖后暴露）：适配器设计为按名\n" +
  "         opt-in（W8：\"deployments switch by wiring their injection target\"），不得成为\n" +
  "         IChatService 的按类型候选——其类本身 implements IChatService，仅去掉 ioc:type\n" +
  "         不足以改变候选资格（类型可由 class 层级推导），必须 autowire-candidate=false。\n" +
  "         否则它与 \u{24}DEFAULT\u{24}nopChatService 双候选（ioc:default 的 missing-bean 条件按\n" +
  "         bean id 匹配，拦不住不同名的装饰器），全容器按类型注入处（如 nop-ai-rag\n" +
  "         NopAiRagBizModel 构造器）触发 multiple-bean 冲突。 -->\n" +
  "    <bean id=\"nopChatServiceFailoverAdapter\"\n" +
  "          class=\"io.nop.ai.gateway.failover.ChatServiceFailoverAdapter\"\n" +
  "          autowire-candidate=\"false\">\n" +
  "        <!-- plan 2686 C5：cost-aware health 视图装饰器的钱包依赖（ioc:optional；\n" +
  "             userId=null 语义——价格排序生效、预算过滤退化直通，R3 生产点 2/2 声明）。 -->\n" +
  "        <property name=\"quotaWalletManager\">\n" +
  "            <ref bean=\"nopAiQuotaWalletManager\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"delegate\">\n" +
  "            <ref bean=\"nopChatService\"/>\n" +
  "        </property>\n" +
  "        <property name=\"breaker\">\n" +
  "            <ref bean=\"nopFailoverCircuitBreaker\"/>\n" +
  "        </property>\n" +
  "        <property name=\"registry\">\n" +
  "            <ref bean=\"nopFailoverConcurrencyRegistry\"/>\n" +
  "        </property>\n" +
  "        <property name=\"metrics\">\n" +
  "            <ref bean=\"nopAiFailoverMetrics\"/>\n" +
  "        </property>\n" +
  "        <!-- strategy omitted: null = DefaultSelectionStrategy (deployments that\n" +
  "             want rule-based selection wire nopAiRuleBasedSelectionStrategy here;\n" +
  "             cost-aware budget/price ordering wires nopAiCostAwareSelectionStrategy\n" +
  "             (plan 2686 C5) — a deployment-level choice, not the gateway default) -->\n" +
  "        <property name=\"bufferSize\" value=\"@cfg:nop.ai.gateway.failover.buffer-size|10\"/>\n" +
  "        <property name=\"bufferTimeMs\" value=\"@cfg:nop.ai.gateway.failover.buffer-time-ms|1000\"/>\n" +
  "        <property name=\"retryBudget\" value=\"@cfg:nop.ai.gateway.failover.retry-budget|2\"/>\n" +
  "        <!-- 依赖 nop-ai-core（ThresholdBreaker 注入类型）与 nopChatService bean\n" +
  "             （定义于 nop-ai-core 的 ai-defaults），与其同门控 -->\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.core.reliability.ThresholdBreaker</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- W7 gateway-form failover interceptor (plan 2026-08-15-1116-3 Phase 4, GW-01):\n" +
  "         IGatewayInterceptor implementation for the standalone nop-gateway form. MOUNT\n" +
  "         CONTRACT (M-7): beans.xml registration alone does NOT mount it on routes — the\n" +
  "         deployment must reference the bean from gateway.xml\n" +
  "         <interceptors><interceptor id=... bean=\"nopAiGatewayFailoverInterceptor\"/></interceptors>\n" +
  "         (GatewayInterceptorModel.getOrCreateInterceptor resolves the bean by name). Shares\n" +
  "         the process-shared breaker/registry singletons with the W6 adapter (D8/M-5 — state\n" +
  "         accumulates across both forms). converter = the same AI_DIALECT converter bean that\n" +
  "         route-level backendMessageConverter=\"AI_DIALECT\" resolves (non-streaming path uses\n" +
  "         executeRouteLogic's own converter call; streaming path uses this injected one — same\n" +
  "         bean, B-8 no double conversion). -->\n" +
  "    <bean id=\"nopAiGatewayFailoverInterceptor\"\n" +
  "          class=\"io.nop.ai.gateway.failover.AiGatewayFailoverInterceptor\"\n" +
  "          ioc:type=\"io.nop.gateway.core.interceptor.IGatewayInterceptor\">\n" +
  "        <property name=\"breaker\">\n" +
  "            <ref bean=\"nopFailoverCircuitBreaker\"/>\n" +
  "        </property>\n" +
  "        <property name=\"registry\">\n" +
  "            <ref bean=\"nopFailoverConcurrencyRegistry\"/>\n" +
  "        </property>\n" +
  "        <property name=\"converter\">\n" +
  "            <ref bean=\"nopBackendMessageConverter_AI_DIALECT\"/>\n" +
  "        </property>\n" +
  "        <property name=\"metrics\">\n" +
  "            <ref bean=\"nopAiFailoverMetrics\"/>\n" +
  "        </property>\n" +
  "        <!-- strategy omitted: null = DefaultSelectionStrategy (deployments that\n" +
  "             want rule-based selection wire nopAiRuleBasedSelectionStrategy here) -->\n" +
  "        <property name=\"retryBudget\" value=\"@cfg:nop.ai.gateway.failover.retry-budget|2\"/>\n" +
  "        <!-- primary provider for provider-chain extension; default = nop.ai.service.default-llm -->\n" +
  "        <property name=\"primaryProvider\" value=\"@cfg:nop.ai.gateway.failover.primary-provider|\"/>\n" +
  "        <!-- plan 2673 WI5：user 凭证/授权注入点（null-safe——未装配时整条 user 凭证路径\n" +
  "             零改动）。DB resolver 依赖 nop-ai-dao 实体（条件注册），ioc:optional ref 保证\n" +
  "             精简 classpath 下容器仍可构建；AllowAll entitlement 恒注册（零回归缺省）。 -->\n" +
  "        <property name=\"credentialResolver\">\n" +
  "            <ref bean=\"nopAiDbUserModelCredentialResolver\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"entitlement\">\n" +
  "            <ref bean=\"nopAiAllowAllUserModelEntitlement\"/>\n" +
  "        </property>\n" +
  "        <!-- plan 2675 WI7：per-user 用量记账 + 配额预检（null-safe——未装配时整条用量/配额\n" +
  "             路径零改动）。DB 聚合表依赖 nop-ai-dao 实体（条件注册），ioc:optional ref 保证\n" +
  "             精简 classpath 下容器仍可构建。windowMs 缺省 3600000（固定栅格 1h，D2 钉死）。 -->\n" +
  "        <property name=\"usageQuotaManager\">\n" +
  "            <ref bean=\"nopAiUsageQuotaManager\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <!-- plan 2684/2685 C3/C4：钱包记账/闸 + 成本指标（均 null-safe optional——\n" +
  "             精简 classpath 直通零改动）。钱包闸插入点 = precheck entitlement.filter 后。 -->\n" +
  "        <property name=\"quotaWalletManager\">\n" +
  "            <ref bean=\"nopAiQuotaWalletManager\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"costMetrics\">\n" +
  "            <ref bean=\"nopAiCostMetrics\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.gateway.core.interceptor.IGatewayInterceptor</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2675 WI7（D1/D2/D3）：per-user 用量记账 + 虚拟 key 配额窗口计数（进程内，\n" +
  "         惰性初始化自 nop_ai_usage_aggregate，03-design §3.5/§3.7 近似性声明）。\n" +
  "         MOUNT CONTRACT：本 bean 经 nopAiGatewayFailoverInterceptor 消费（预检 + 记账点），\n" +
  "         无独立挂载面。 -->\n" +
  "    <!-- plan 2684 C3：订阅钱包记账（同步双写裁定，record 响应回调内执行；null-safe\n" +
  "         ioc:optional 注入——精简 classpath 无钱包实体时直通零改动）。MOUNT CONTRACT：\n" +
  "         本 bean 仅被 nopAiUsageQuotaManager 消费，无独立挂载面。 -->\n" +
  "    <!-- plan 2685 C4：成本指标（request.credit/rejected.total；enabled=false 不打——\n" +
  "         r2 Major 零回归）。on-class PricingConfigHelper（nop-ai-core，定价视图前置依赖）。 -->\n" +
  "    <bean id=\"nopAiCostMetrics\"\n" +
  "          class=\"io.nop.ai.gateway.cost.CostMetricsImpl\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.cost.ICostMetrics\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.core.service.PricingConfigHelper</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopAiQuotaWalletManager\"\n" +
  "          class=\"io.nop.ai.gateway.wallet.QuotaWalletManager\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.dao.entity.NopAiQuotaWallet</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopAiUsageQuotaManager\"\n" +
  "          class=\"io.nop.ai.gateway.usage.UsageQuotaManager\">\n" +
  "        <property name=\"windowMs\" value=\"@cfg:nop.gateway.ai-auth.quota.window-ms|3600000\"/>\n" +
  "        <property name=\"quotaWalletManager\">\n" +
  "            <ref bean=\"nopAiQuotaWalletManager\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"costMetrics\">\n" +
  "            <ref bean=\"nopAiCostMetrics\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.dao.entity.NopAiUsageAggregate</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2675 WI7 Phase 2（D5）：AI 路由审计拦截器（落点裁定 = 新拦截器，非扩展\n" +
  "         nop-gateway LoggingInterceptor——nop-gateway 不依赖 nop-ai-*，§四.4 边界）。\n" +
  "         字段含 userId/model/accountKey(masked)/tokenHash(masked)/结果/耗时/用量摘要；\n" +
  "         token/apiKey/Authorization 头绝不落日志（maskKey 纪律 + 防泄漏测试钉子）。\n" +
  "         注册 ≠ 生效：部署须在 gateway.xml <interceptors> 显式挂载（auth 之后）。 -->\n" +
  "    <bean id=\"nopAiAuditGatewayInterceptor\"\n" +
  "          class=\"io.nop.ai.gateway.audit.AiAuditGatewayInterceptor\"\n" +
  "          ioc:type=\"io.nop.gateway.core.interceptor.IGatewayInterceptor\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.gateway.core.interceptor.IGatewayInterceptor</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2671 WI3：OpenAI 兼容入口（/v1/chat/completions、/v1/models）组件集。\n" +
  "         MOUNT CONTRACT：以下拦截器/converter/mapper bean 注册 ≠ 生效——路由必须在\n" +
  "         gateway.xml 中显式声明（route 的 backendMessageConverter=\"OPENAI_ENTRY\"、\n" +
  "         <interceptors><interceptor bean=...>、错误映射 bean 名\n" +
  "         nopGatewayErrorResponseMapper_<routeId>，见 GatewayHandler）。 -->\n" +
  "\n" +
  "    <!-- AI 路由专属 converter：上游非 2xx → OpenAI error wire（不走 OBS-02 success 直通）。\n" +
  "         请求方向/流式 chunk 转换委托 AI_DIALECT converter（同一转换链）。 -->\n" +
  "    <bean id=\"nopBackendMessageConverter_OPENAI_ENTRY\"\n" +
  "          class=\"io.nop.ai.gateway.openai.OpenAiEntryBackendMessageConverter\"\n" +
  "          ioc:type=\"io.nop.gateway.conversion.IBackendMessageConverter\">\n" +
  "        <property name=\"delegate\">\n" +
  "            <ref bean=\"nopBackendMessageConverter_AI_DIALECT\"/>\n" +
  "        </property>\n" +
  "        <property name=\"frontendLlm\" value=\"openai\"/>\n" +
  "        <property name=\"backendLlm\" value=\"openai\"/>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.gateway.conversion.IBackendMessageConverter</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2690 /v1/responses 入口（design 05 D2）：Responses wire 入口 converter，\n" +
  "         frontendLlm=responses + delegate AI_DIALECT；R1 仅承诺 backend=responses 近透传，\n" +
  "         非 responses 组合 converter 显式 fail-loud（design 05 D3，零静默转译）。MOUNT\n" +
  "         CONTRACT 同上：route 显式声明 backendMessageConverter=\"RESPONSES_ENTRY\" 方生效。 -->\n" +
  "    <bean id=\"nopBackendMessageConverter_RESPONSES_ENTRY\"\n" +
  "          class=\"io.nop.ai.gateway.openai.ResponsesEntryBackendMessageConverter\"\n" +
  "          ioc:type=\"io.nop.gateway.conversion.IBackendMessageConverter\">\n" +
  "        <property name=\"delegate\">\n" +
  "            <ref bean=\"nopBackendMessageConverter_AI_DIALECT\"/>\n" +
  "        </property>\n" +
  "        <!-- per-request properties 缺失时的兜底（无 failover 接管的直通形态）：R1 仅承诺\n" +
  "             responses backend，兜底 = responses 与 D3 fail-loud 守卫一致。 -->\n" +
  "        <property name=\"backendLlm\" value=\"responses\"/>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.gateway.conversion.IBackendMessageConverter</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 流式终止性 OpenAI error chunk 出口拦截器：挂载顺序须在 auth/failover 之后\n" +
  "         （proceedOnError 逆序 → 最先看到异常）；语义二分见类 javadoc。 -->\n" +
  "    <bean id=\"nopAiOpenAiErrorWireInterceptor\"\n" +
  "          class=\"io.nop.ai.gateway.failover.OpenAiErrorWireGatewayInterceptor\"\n" +
  "          ioc:type=\"io.nop.gateway.core.interceptor.IGatewayInterceptor\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.gateway.core.interceptor.IGatewayInterceptor</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 最小错误响应映射扩展点的 OpenAI wire 实现：按 GatewayHandler bean 命名约定\n" +
  "         nopGatewayErrorResponseMapper_<routeId> 查找（无状态类；默认装配覆盖 WI3 载体的\n" +
  "         completions 路由 id，其他路由 id 由部署侧按同名约定复制注册）。 -->\n" +
  "    <bean id=\"nopGatewayErrorResponseMapper_openai-chat\"\n" +
  "          class=\"io.nop.ai.gateway.error.OpenAiGatewayErrorResponseMapper\"\n" +
  "          ioc:type=\"io.nop.gateway.core.error.IGatewayErrorResponseMapper\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.gateway.core.error.IGatewayErrorResponseMapper</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- /v1/models 聚合组件：model-class 配置 members 并集（D4 空态 = 200 + 空 list）。 -->\n" +
  "    <bean id=\"nopAiOpenAiModelsAggregator\"\n" +
  "          class=\"io.nop.ai.gateway.models.OpenAiModelsAggregator\">\n" +
  "        <!-- plan 2673 WI5 Phase 2：/v1/models 出口按用户收缩（缺省 AllowAll 行为不变）。 -->\n" +
  "        <property name=\"entitlement\">\n" +
  "            <ref bean=\"nopAiAllowAllUserModelEntitlement\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- /v1/models 聚合服务挂接：invoke 短路返回聚合 wire（route xpl-fn 类型解析缺口，\n" +
  "         见 plan 2671 执行偏差记录）。 -->\n" +
  "    <bean id=\"nopAiOpenAiModelsGatewayInterceptor\"\n" +
  "          class=\"io.nop.ai.gateway.models.OpenAiModelsGatewayInterceptor\"\n" +
  "          ioc:type=\"io.nop.gateway.core.interceptor.IGatewayInterceptor\">\n" +
  "        <property name=\"aggregator\">\n" +
  "            <ref bean=\"nopAiOpenAiModelsAggregator\"/>\n" +
  "        </property>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.gateway.core.interceptor.IGatewayInterceptor</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2672 WI4：token resolver 链（03-multi-user-access-design.md §3.1/§3.3）。\n" +
  "         两个实现经 ioc:type 注册为 IGatewayTokenResolver，由 nop-gateway 的\n" +
  "         nopAiAuthGatewayInterceptor 按 ioc:collect-beans 收集（ioc:sort-order = 注册序，\n" +
  "         sort 越小越先尝试）。链构成裁定（评审 Major-2）：\n" +
  "         - VirtualKeyTokenResolver：启用判据 = 配置项 nop.gateway.ai-auth.token-table.enabled\n" +
  "           （默认缺省 = 不注册，零回归）；multi-user=false/true 均在链上。\n" +
  "         - KeycloakJwtTokenResolver：启用判据 = nop.gateway.ai-auth.multi-user=true\n" +
  "           （multi-user=false 时不注册——静态白名单退出链以外的单用户行为不变）。\n" +
  "         supports 只做形态判定（评审 Minor-5），查表/验签失败走 resolve 401 路径，\n" +
  "         绝不折叠成 not-supported（防降级绕过）。 -->\n" +
  "\n" +
  "    <bean id=\"nopAiVirtualKeyTokenResolver\"\n" +
  "          class=\"io.nop.ai.gateway.auth.VirtualKeyTokenResolver\"\n" +
  "          ioc:type=\"io.nop.gateway.core.auth.IGatewayTokenResolver\"\n" +
  "          ioc:sort-order=\"100\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.dao.entity.NopAiGatewayToken</on-class>\n" +
  "            <if-property name=\"nop.gateway.ai-auth.token-table.enabled\" value=\"true\"\n" +
  "                         enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopAiKeycloakJwtTokenResolver\"\n" +
  "          class=\"io.nop.ai.gateway.auth.KeycloakJwtTokenResolver\"\n" +
  "          ioc:type=\"io.nop.gateway.core.auth.IGatewayTokenResolver\"\n" +
  "          ioc:sort-order=\"200\">\n" +
  "        <property name=\"jwksUri\" value=\"@cfg:nop.gateway.ai-auth.jwt.jwks-uri|\"/>\n" +
  "        <property name=\"issuer\" value=\"@cfg:nop.gateway.ai-auth.jwt.issuer|\"/>\n" +
  "        <property name=\"audience\" value=\"@cfg:nop.gateway.ai-auth.jwt.audience|\"/>\n" +
  "        <property name=\"jwksCacheTtlMs\" value=\"@cfg:nop.gateway.ai-auth.jwt.jwks-cache-ttl-ms|300000\"/>\n" +
  "        <property name=\"resultCacheTtlMs\" value=\"@cfg:nop.gateway.ai-auth.jwt.result-cache-ttl-ms|60000\"/>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>com.nimbusds.jose.jwk.JWK</on-class>\n" +
  "            <if-property name=\"nop.gateway.ai-auth.multi-user\" value=\"true\"\n" +
  "                         enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2673 WI5：user 凭证/授权 SPI（03-multi-user-access-design.md §3.2）。\n" +
  "         装配裁定：autowire-candidate=false + 显式装配（先例 nopChatServiceFailoverAdapter，\n" +
  "         防 IChatService 式多候选冲突；这两个 SPI 仅被 failover 拦截器 / models 聚合器\n" +
  "         显式 ref 消费）。 -->\n" +
  "\n" +
  "    <!-- user 凭证 DB 主实现：查 nop_ai_user_account（model-first 生成实体），miss 按部署\n" +
  "         模式判别（单用户回退平台默认 / 多用户 fail-closed）。条件同 nopChannelSessionStore：\n" +
  "         nop-ai-dao 实体类缺席（精简测试 classpath）时跳过注册，消费方 ioc:optional ref 容忍\n" +
  "         缺席（user 凭证路径整体退化为既有零回归链）。cacheTtlMs/multiUser 经\n" +
  "         AiAuthConfigs 配置读取点动态消费（nop.gateway.ai-auth.credential-cache-ttl-ms /\n" +
  "         nop.gateway.ai-auth.multi-user）。daoProvider/ormTemplate 为 @Inject 字段注入\n" +
  "         （VirtualKeyTokenResolver 同款）。 -->\n" +
  "    <bean id=\"nopAiDbUserModelCredentialResolver\"\n" +
  "          class=\"io.nop.ai.gateway.credential.DbUserModelCredentialResolver\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.credential.IUserModelCredentialResolver\"\n" +
  "          autowire-candidate=\"false\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.ai.dao.entity.NopAiUserAccount</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 缺省 entitlement：AllowAll（零回归语义，恒注册）。 -->\n" +
  "    <bean id=\"nopAiAllowAllUserModelEntitlement\"\n" +
  "          class=\"io.nop.ai.gateway.routing.AllowAllUserModelEntitlement\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.routing.IUserModelEntitlement\"\n" +
  "          autowire-candidate=\"false\"/>\n" +
  "\n" +
  "    <!-- 外部发证接口 HTTP 适配器（IUserModelCredentialResolver 第二实现，fail-closed）。\n" +
  "         注册不等于生效：部署须显式把本 bean 接入消费方 credentialResolver 注入点，\n" +
  "         且配置 nop.gateway.ai-auth.credential-service.url（缺省空 = 调用即 fail-closed 抛错，\n" +
  "         不静默直通）；timeout-ms 默认 3000，cache-ttl-ms 默认 60000（评审 Minor 契约）。 -->\n" +
  "    <bean id=\"nopAiHttpUserModelCredentialResolver\"\n" +
  "          class=\"io.nop.ai.gateway.credential.HttpUserModelCredentialResolver\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.credential.IUserModelCredentialResolver\"\n" +
  "          autowire-candidate=\"false\">\n" +
  "        <property name=\"url\" value=\"@cfg:nop.gateway.ai-auth.credential-service.url|\"/>\n" +
  "        <property name=\"timeoutMs\" value=\"@cfg:nop.gateway.ai-auth.credential-service.timeout-ms|3000\"/>\n" +
  "        <property name=\"cacheTtlMs\" value=\"@cfg:nop.gateway.ai-auth.credential-service.cache-ttl-ms|60000\"/>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.http.api.client.IHttpClient</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_7
let beans_text_7 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- W6-1/W6-3 E2E messaging container. Assembles the REAL transport\n" +
  "         components via the Nop IoC container (AppBeanContainerLoader):\n" +
  "           * FeishuConnector (real) — @Inject feishuClient is resolved below.\n" +
  "           * ChannelConnectorManager (real) — collects FeishuConnector via\n" +
  "             <ioc:collect-beans by-type=\"IChannelConnector\"> (real collect-beans\n" +
  "             wiring, not a programmatic register()).\n" +
  "         The external-dependency boundaries are stubbed HERE (by type):\n" +
  "           * feishuClient -> a RecordingFeishuClient test subclass (network\n" +
  "             boundary: records sendMessage, never opens a real WebSocket).\n" +
  "         The LLM boundary (IAgentEngine) is NOT a bean here — it is carried\n" +
  "         inside the ChannelConnectorContext the test builds and passes to\n" +
  "         manager.startAll(ctx), exactly as production wiring delivers it.\n" +
  "         The IChannelSessionStore is the real ChannelSessionStoreImpl backed\n" +
  "         by H2; the test builds the H2 + OrmSessionFactoryBean stack and\n" +
  "         injects the store into the container's feishuConnector bean after\n" +
  "         load (documented in TestFeishuConversationE2E), so the real call\n" +
  "         chain reads/writes a real database. -->\n" +
  "\n" +
  "    <!-- Network-boundary stub: a FeishuClient subclass that records calls.\n" +
  "         Instantiated by the container (public static inner class, no-arg c'tor\n" +
  "         inherited from FeishuClient); injected into FeishuConnector by type. -->\n" +
  "    <bean id=\"nopFeishuClient\"\n" +
  "          class=\"io.nop.ai.gateway.channel.feishu.TestFeishuConversationE2E\u{24}RecordingFeishuClient\"\n" +
  "          ioc:type=\"io.nop.integration.feishu.client.FeishuClient\"/>\n" +
  "\n" +
  "    <!-- P2-CHANNEL (plan 2026-09-14-1937-2): FeishuConnector now @Inject's the\n" +
  "         platform FeishuCredentials bean. This container does NOT import\n" +
  "         feishu-defaults.beans.xml (it replaces nopFeishuClient with the\n" +
  "         recording stub above, and importing would duplicate the bean id), so\n" +
  "         a local plain FeishuCredentials bean satisfies the by-type injection.\n" +
  "         The E2E tests drive credentials through ChannelConfig options, so this\n" +
  "         bean is unused at runtime here — its only role is wiring resolution. -->\n" +
  "    <bean id=\"nopFeishuCredentials\"\n" +
  "          class=\"io.nop.integration.feishu.client.FeishuCredentials\"/>\n" +
  "\n" +
  "    <!-- REAL ChannelSessionStoreImpl backed by H2. The E2EH2SessionStore\n" +
  "         subclass builds its own in-memory H2 + OrmSessionFactoryBean (creating\n" +
  "         the nop_ai_channel_session table from the live ORM model) in its\n" +
  "         constructor, then sets its own daoProvider/ormTemplate. All store\n" +
  "         methods are inherited from ChannelSessionStoreImpl and read/write the\n" +
  "         real H2 database — the real call chain persists sessions for real. -->\n" +
  "    <bean id=\"nopChannelSessionStore\"\n" +
  "          class=\"io.nop.ai.gateway.channel.feishu.TestFeishuConversationE2E\u{24}E2EH2SessionStore\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.channel.IChannelSessionStore\"/>\n" +
  "\n" +
  "    <!-- REAL FeishuConnector under test. @Inject feishuClient resolves to the\n" +
  "         RecordingFeishuClient above; @Inject sessionStore resolves to the real\n" +
  "         H2-backed ChannelSessionStoreImpl above. Both wired by the container. -->\n" +
  "    <bean id=\"nopFeishuConnector\"\n" +
  "          class=\"io.nop.ai.gateway.channel.feishu.FeishuConnector\"/>\n" +
  "\n" +
  "    <!-- REAL ChannelConnectorManager: auto-collects FeishuConnector by type\n" +
  "         (the same collect-beans wiring as ai-gateway-defaults.beans.xml).\n" +
  "         manager.startAll(ctx) in the test really invokes FeishuConnector.start. -->\n" +
  "    <bean id=\"nopChannelConnectorManager\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelConnectorManager\">\n" +
  "        <property name=\"connectors\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.ai.gateway.channel.IChannelConnector\"\n" +
  "                               ioc:ignore-depends=\"true\" only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_8
let beans_text_8 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- IoC wiring hollow-test (mode 1): mirrors the production\n" +
  "     channelMessageService bean definition from ai-gateway-defaults.beans.xml\n" +
  "     (same class, same ioc:type, same property refs) but does NOT import\n" +
  "     message-core-defaults.beans.xml — so the nopLocalMessageService bean is\n" +
  "     ABSENT and the ioc:optional ref must resolve to null (mode 1, direct\n" +
  "     fan-out). This verifies the deployment semantics: a classpath without an\n" +
  "     IMessageService implementation starts in mode 1. -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopChannelConnectorManager\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelConnectorManager\"/>\n" +
  "\n" +
  "    <bean id=\"nopChannelMessageService\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelMessageServiceImpl\"\n" +
  "          ioc:type=\"io.nop.integration.api.channel.IChannelMessageService\">\n" +
  "        <property name=\"channelConnectorManager\">\n" +
  "            <ref bean=\"nopChannelConnectorManager\"/>\n" +
  "        </property>\n" +
  "        <property name=\"messageService\">\n" +
  "            <ref bean=\"nopLocalMessageService\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <!-- AR-9: mirrors the production @cfg wiring (default 30000) -->\n" +
  "        <property name=\"dispatchTimeoutMs\"\n" +
  "                  value=\"@cfg:nop.ai.gateway.channel.dispatchTimeoutMs|30000\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_9
let beans_text_9 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- IoC wiring hollow-test (mode 2): same channelMessageService bean\n" +
  "     definition as production, PLUS an import of the REAL\n" +
  "     message-core-defaults.beans.xml — so the platform nopLocalMessageService\n" +
  "     bean (LocalMessageService) is present and the ioc:optional ref must\n" +
  "     resolve to that REAL instance (mode 2, backbone active).\n" +
  "\n" +
  "     Anti-Hollow: the injected bean is the genuine platform nopLocalMessageService\n" +
  "     (imported from nop-message-core), NOT a fabricated <bean id=\"messageService\">\n" +
  "     invented in this test file. This is what catches a mismatched production\n" +
  "     bean id: if production referenced a non-existent id, the ref would resolve\n" +
  "     to null even here. -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- brings the real nopLocalMessageService bean onto the container -->\n" +
  "    <import resource=\"/nop/message/beans/message-core-defaults.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopChannelConnectorManager\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelConnectorManager\"/>\n" +
  "\n" +
  "    <bean id=\"nopChannelMessageService\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelMessageServiceImpl\"\n" +
  "          ioc:type=\"io.nop.integration.api.channel.IChannelMessageService\">\n" +
  "        <property name=\"channelConnectorManager\">\n" +
  "            <ref bean=\"nopChannelConnectorManager\"/>\n" +
  "        </property>\n" +
  "        <property name=\"messageService\">\n" +
  "            <ref bean=\"nopLocalMessageService\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <!-- AR-9: mirrors the production @cfg wiring (default 30000) -->\n" +
  "        <property name=\"dispatchTimeoutMs\"\n" +
  "                  value=\"@cfg:nop.ai.gateway.channel.dispatchTimeoutMs|30000\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_10
let beans_text_10 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- plan 2686 C5 IoC wiring test: mirrors the production nopAiCostAwareSelectionStrategy\n" +
  "     bean definition from ai-gateway-defaults.beans.xml (same class, same ioc:type,\n" +
  "     same optional costMetrics ref omitted in the isolated container) — verifies the\n" +
  "     strategy bean resolves as ISelectionStrategy and is really consumed by the\n" +
  "     ModelClassRouter walk (rule #23, Anti-Hollow). -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopAiCostAwareSelectionStrategy\"\n" +
  "          class=\"io.nop.ai.gateway.routing.CostAwareSelectionStrategy\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.routing.ISelectionStrategy\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_11
let beans_text_11 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Import the actual feishu beans (FeishuCredentials + FeishuClient +\n" +
  "         FeishuBindProvider) — the production beans.xml under test -->\n" +
  "    <import resource=\"/nop/integration/feishu/beans/feishu-defaults.beans.xml\"/>\n" +
  "\n" +
  "    <!-- In-memory IChannelSessionStore stub (avoids needing IDaoProvider /\n" +
  "         IOrmTemplate for the wiring test; the production ChannelSessionStoreImpl\n" +
  "         is verified separately in TestChannelSessionStore). -->\n" +
  "    <bean id=\"testSessionStore\"\n" +
  "          class=\"io.nop.ai.gateway.channel.feishu.TestFeishuConnectorIoC\u{24}InMemorySessionStore\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.channel.IChannelSessionStore\"/>\n" +
  "\n" +
  "    <!-- The FeishuConnector bean under test — @Inject fields feishuClient +\n" +
  "         sessionStore must be resolved by the container. -->\n" +
  "    <bean id=\"nopFeishuConnector\"\n" +
  "          class=\"io.nop.ai.gateway.channel.feishu.FeishuConnector\"/>\n" +
  "\n" +
  "    <!-- Manager that auto-collects all IChannelConnector beans by type -->\n" +
  "    <bean id=\"testChannelConnectorManager\"\n" +
  "          class=\"io.nop.ai.gateway.channel.ChannelConnectorManager\">\n" +
  "        <property name=\"connectors\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.ai.gateway.channel.IChannelConnector\"\n" +
  "                               ioc:ignore-depends=\"true\" only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Simple collector for IChannelBindProvider beans — proves the\n" +
  "         collect-beans wiring for FeishuBindProvider without needing the full\n" +
  "         ChannelLoginApiBizModel transitive deps (IAuthTokenProvider etc.). -->\n" +
  "    <bean id=\"testBindProviderCollector\"\n" +
  "          class=\"io.nop.ai.gateway.channel.feishu.TestFeishuConnectorIoC\u{24}BindProviderCollector\">\n" +
  "        <property name=\"providers\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.integration.api.bind.IChannelBindProvider\"\n" +
  "                               ioc:ignore-depends=\"true\" only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_12
let beans_text_12 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- W5b IoC wiring test (mode: no rule engine): does NOT import\n" +
  "     rule-defaults.beans.xml, and mirrors the PRODUCTION bean definition from\n" +
  "     ai-gateway-defaults.beans.xml verbatim (ioc:optional ref) — so\n" +
  "     nopRuleManager is ABSENT and the optional ref must resolve to null while\n" +
  "     the container still starts. This verifies the deployment semantics: a\n" +
  "     classpath without nop-rule-core starts normally; the strategy fails fast\n" +
  "     on first use (ERR_AI_AGENT_INVALID_ARG), no silent fallback. -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopAiRuleBasedSelectionStrategy\"\n" +
  "          class=\"io.nop.ai.gateway.routing.RuleBasedSelectionStrategy\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.routing.ISelectionStrategy\">\n" +
  "        <property name=\"ruleManager\">\n" +
  "            <ref bean=\"nopRuleManager\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"ruleName\" value=\"rule-selection/preferred\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_13
let beans_text_13 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- W5b IoC wiring test (mode: rule engine present): imports the REAL platform\n" +
  "     rule-defaults.beans.xml so the nopRuleManager bean exists, and mirrors the\n" +
  "     production nopAiRuleBasedSelectionStrategy bean definition from\n" +
  "     ai-gateway-defaults.beans.xml (same class, same ioc:type, same optional\n" +
  "     ref) — but with ruleName/ruleVersion wired to the nop-ai-core test rules\n" +
  "     (rule-selection/preferred/v1 under the test classpath). Verifies the\n" +
  "     strategy bean resolves and ruleManager is injected non-null. -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <import resource=\"/nop/rule/beans/rule-defaults.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopAiRuleBasedSelectionStrategy\"\n" +
  "          class=\"io.nop.ai.gateway.routing.RuleBasedSelectionStrategy\"\n" +
  "          ioc:type=\"io.nop.ai.gateway.routing.ISelectionStrategy\">\n" +
  "        <property name=\"ruleManager\">\n" +
  "            <ref bean=\"nopRuleManager\"/>\n" +
  "        </property>\n" +
  "        <property name=\"ruleName\" value=\"rule-selection/gateway\"/>\n" +
  "        <property name=\"ruleVersion\" value=\"1\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_14
let beans_text_14 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- plan 2672 WI4 E-3 live-defect regression fixture：导入真实\n" +
  "         gateway-defaults.beans.xml（含 nopAiAuthGatewayInterceptor 的\n" +
  "         ioc:collect-beans tokenResolvers 装配），用两个「仅声明 ioc:type 接口、\n" +
  "         无 only-concrete-classes 豁免」的 resolver bean 复现部署面语义。\n" +
  "         缺陷背景：only-concrete-classes=\"true\" 会把 ioc:type-only bean\n" +
  "         （beanTypes = 接口 → isConcreteClass()=false）过滤掉，部署面 resolver\n" +
  "         链恒为空、静默降级到 validKeys 白名单。 -->\n" +
  "\n" +
  "    <import resource=\"/nop/gateway/beans/gateway-defaults.beans.xml\"/>\n" +
  "\n" +
  "    <!-- gateway-defaults 的 AiFailoverGatewayInterceptor 按 by-type autowire IHttpClient，\n" +
  "         测试容器无 nopHttpClient（nop-http-client-jdk 不在本测试 classpath 装配面），\n" +
  "         提供测试 stub 满足装配（同 nop-ai-core deepwiki StubHttpClient 先例）。 -->\n" +
  "    <bean id=\"testStubHttpClient\"\n" +
  "          class=\"io.nop.ai.gateway.auth.TestStubHttpClient\"\n" +
  "          ioc:type=\"io.nop.http.api.client.IHttpClient\"/>\n" +
  "\n" +
  "\n" +
  "    <bean id=\"testVkTokenResolver\"\n" +
  "          class=\"io.nop.ai.gateway.auth.TestResolverImpls\u{24}StubVirtualKeyResolver\"\n" +
  "          ioc:type=\"io.nop.gateway.core.auth.IGatewayTokenResolver\"\n" +
  "          ioc:sort-order=\"100\"/>\n" +
  "\n" +
  "    <bean id=\"testJwtTokenResolver\"\n" +
  "          class=\"io.nop.ai.gateway.auth.TestResolverImpls\u{24}StubJwtResolver\"\n" +
  "          ioc:type=\"io.nop.gateway.core.auth.IGatewayTokenResolver\"\n" +
  "          ioc:sort-order=\"200\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_15
let beans_text_15 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- K3（plan knowledge-rag/03）：开发/测试缺省 InMemoryVectorStore。\n" +
  "         生产通过 Delta 替换为 PgVectorStore（pgvector JDBC 驱动由集成方提供）。 -->\n" +
  "    <bean id=\"nopAiRagVectorStore\" class=\"io.nop.ai.rag.vector.InMemoryVectorStore\"\n" +
  "          ioc:default=\"true\" ioc:type=\"io.nop.ai.core.api.vectorstore.IVectorStore\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.rag.biz.NopAiRagBizModel\"\n" +
  "          class=\"io.nop.ai.rag.biz.NopAiRagBizModel\" ioc:default=\"true\"\n" +
  "          ioc:type=\"io.nop.ai.rag.biz.NopAiRagBizModel\"/>\n" +
  "    <!-- N4.2（plan nop-code/23）：ITextEmbedding 桥接（nop-search SPI → IEmbeddingModel）。\n" +
  "         经 @Inject+@Nullable by-type 注入 LuceneSearchEngine（nop-search-lucene）；\n" +
  "         无本 bean 的部署引擎回退 hash 模拟（仅测试语义）。bean 随类自 nop-ai-core\n" +
  "         迁入本模块（plan 2421，WI4）——纯 core+search-lucene 部署将回退 hash 模拟。 -->\n" +
  "    <bean id=\"nopAiTextEmbedding\" class=\"io.nop.ai.core.search.AiModelTextEmbedding\" ioc:default=\"true\"\n" +
  "          ioc:type=\"io.nop.search.api.ITextEmbedding\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopAiEmbeddingModel\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_16
let beans_text_16 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- N4.2（plan nop-code/23）测试装配：stub 模型 + 桥接 bean 同文件定义，\n" +
  "         不加载 ai-defaults（避免与生产 EmbeddingServiceImpl 的 bean 定义冲突），\n" +
  "         与 search-defaults 一起构成最小容器。 -->\n" +
  "    <bean id=\"nopAiEmbeddingModel\" class=\"io.nop.ai.core.search.StubEmbeddingModel\" ioc:default=\"true\"\n" +
  "          ioc:type=\"io.nop.ai.core.api.embedding.IEmbeddingModel\"/>\n" +
  "\n" +
  "    <bean id=\"nopAiTextEmbedding\" class=\"io.nop.ai.core.search.AiModelTextEmbedding\" ioc:default=\"true\"\n" +
  "          ioc:type=\"io.nop.search.api.ITextEmbedding\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopAiEmbeddingModel\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_17
let beans_text_17 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- plan 2421：rag 测试 classpath 无 nopRawHttpClient 实现，条件 bean\n" +
  "         nopHttpClient 不激活，ai-defaults 装配 nopChatService.httpClient 时\n" +
  "         报 not-find-bean-with-type IHttpClient。注册 fail-loud stub 满足\n" +
  "         by-type 注入；rag 测试路径不应真的发起 HTTP。 -->\n" +
  "    <bean id=\"testStubHttpClient\" class=\"io.nop.ai.rag.mock.StubHttpClient\"\n" +
  "          ioc:type=\"io.nop.http.api.client.IHttpClient\" primary=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_18
let beans_text_18 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiProjectBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiProject\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.ai.biz.INopAiProjectBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiProject\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiKnowledgeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiKnowledge\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiKnowledgeBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiKnowledge\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiModelBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiModel\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.ai.biz.INopAiModelBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiModel\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiPromptTemplateBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiPromptTemplate\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiPromptTemplateBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiPromptTemplate\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiChannelSessionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiChannelSession\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiChannelSessionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiChannelSession\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiGatewayTokenBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiGatewayToken\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiGatewayTokenBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiGatewayToken\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiUserAccountBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiUserAccount\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiUserAccountBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiUserAccount\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiUsageAggregateBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiUsageAggregate\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiUsageAggregateBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiUsageAggregate\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiQuotaWalletBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiQuotaWallet\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiQuotaWalletBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiQuotaWallet\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiProjectConfigBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiProjectConfig\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiProjectConfigBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiProjectConfig\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiRequirementBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiRequirement\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiRequirementBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiRequirement\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiSessionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiSession\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.ai.biz.INopAiSessionBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiSession\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiProjectRuleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiProjectRule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiProjectRuleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiProjectRule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiPromptTemplateHistoryBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiPromptTemplateHistory\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiPromptTemplateHistoryBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiPromptTemplateHistory\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiChatRequestBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiChatRequest\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiChatRequestBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiChatRequest\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiRequirementHistoryBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiRequirementHistory\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiRequirementHistoryBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiRequirementHistory\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiSessionMessageBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiSessionMessage\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiSessionMessageBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiSessionMessage\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiSessionInputBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiSessionInput\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiSessionInputBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiSessionInput\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiSessionContextBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiSessionContext\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiSessionContextBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiSessionContext\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiTodoBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiTodo\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.ai.biz.INopAiTodoBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiTodo\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiEventBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiEvent\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.ai.biz.INopAiEventBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiEvent\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiChatResponseBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiChatResponse\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiChatResponseBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiChatResponse\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiGenFileBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiGenFile\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.ai.biz.INopAiGenFileBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiGenFile\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiGenFileHistoryBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiGenFileHistory\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiGenFileHistoryBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiGenFileHistory\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiTestCaseBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiTestCase\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.ai.biz.INopAiTestCaseBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiTestCase\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.ai.service.entity.NopAiTestResultBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAiTestResult\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.ai.biz.INopAiTestResultBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAiTestResult\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_19
let beans_text_19 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <!-- A1-audit D6-01 fix: AiModelCredentialResolverImpl was never registered in any beans.xml\n" +
  "         (NopIoC does no annotation scanning), so ChatServiceImpl.credentialResolver was always null\n" +
  "         and NopAiModel.credentialId never took effect at runtime (silent fallback to config apiKey).\n" +
  "         Registered here so the credentialId consumption chain is wired whenever nop-ai-service is\n" +
  "         deployed. Both dependencies are optional (@Nullable setters): deployments without\n" +
  "         nop-credential / without DB still start, failing closed at call time instead. -->\n" +
  "    <bean id=\"nopAiModelCredentialResolver\" class=\"io.nop.ai.service.infra.AiModelCredentialResolverImpl\"\n" +
  "          ioc:type=\"io.nop.ai.api.credential.IAiModelCredentialResolver\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 审计 AI-2 双写修复：ORM 管道的 model-switched 审计消息写入器（IModelSwitchedMessageWriter\n" +
  "         SPI 位于 nop-ai-core）。Agent 引擎装配时注入本实现替代已弃用的 raw-JDBC\n" +
  "         DbModelSwitchedMessageWriter（embedded 无 ORM 部署除外）。 -->\n" +
  "    <bean id=\"nopOrmModelSwitchedMessageWriter\" class=\"io.nop.ai.service.agent.OrmModelSwitchedMessageWriter\"/>\n" +
  "\n" +
  "    <!-- plan 2688 Phase 4 R4：价格表只读管理面（加载/校验唯一来源 = PricingConfigHelper\n" +
  "         C1 fail-fast，本 BizModel 只做结构化展示，不重复实现校验）。 -->\n" +
  "    <bean id=\"nopAiPricingAdminBizModel\" class=\"io.nop.ai.service.pricing.AiPricingAdminBizModel\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_20
let beans_text_20 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopAiPricingAdminBizModel\" class=\"io.nop.ai.service.pricing.AiPricingAdminBizModel\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_21
let beans_text_21 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- File system tools -->\n" +
  "    <bean id=\"ai-tools:read-file\" class=\"io.nop.ai.toolkit.tools.ReadFileExecutor\"/>\n" +
  "    <bean id=\"ai-tools:read-ref\" class=\"io.nop.ai.toolkit.tools.ReadRefExecutor\"/>\n" +
  "    <bean id=\"ai-tools:write-file\" class=\"io.nop.ai.toolkit.tools.WriteFileExecutor\"/>\n" +
  "    <bean id=\"ai-tools:list-dir\" class=\"io.nop.ai.toolkit.tools.ListDirectoryExecutor\"/>\n" +
  "    <bean id=\"ai-tools:glob\" class=\"io.nop.ai.toolkit.tools.SearchFilesExecutor\"/>\n" +
  "    <bean id=\"ai-tools:grep\" class=\"io.nop.ai.toolkit.tools.SearchContentExecutor\"/>\n" +
  "    <bean id=\"ai-tools:move-file\" class=\"io.nop.ai.toolkit.tools.MoveFileExecutor\"/>\n" +
  "    <bean id=\"ai-tools:copy-file\" class=\"io.nop.ai.toolkit.tools.CopyFileExecutor\"/>\n" +
  "    <bean id=\"ai-tools:delete-file\" class=\"io.nop.ai.toolkit.tools.DeleteFileExecutor\"/>\n" +
  "    <bean id=\"ai-tools:create-dir\" class=\"io.nop.ai.toolkit.tools.CreateDirectoryExecutor\"/>\n" +
  "\n" +
  "    <!-- System tools -->\n" +
  "    <!--\n" +
  "    ai-tools:bash sandbox opt-in (M8-P1 round-4): default assembly is FAIL-CLOSED —\n" +
  "    BashExecutor refuses every call while sandbox == null and never falls back to host\n" +
  "    shell execution. To enable the bash tool, uncomment ONE of the options below and\n" +
  "    remove the plain <bean id=\"ai-tools:bash\" .../> line.\n" +
  "\n" +
  "    Option 1 — host execution (explicit opt-in, NO isolation; do NOT use for untrusted input):\n" +
  "    <bean id=\"nopBashHostSandbox\" class=\"io.nop.ai.toolkit.tools.sandbox.HostBashSandbox\"/>\n" +
  "    <bean id=\"ai-tools:bash\" class=\"io.nop.ai.toolkit.tools.BashExecutor\">\n" +
  "        <property name=\"sandbox\" ref=\"nopBashHostSandbox\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    Option 2 — Docker isolation (resource limits + working-dir jail + network deny by default):\n" +
  "    <bean id=\"nopBashDockerSandbox\" class=\"io.nop.ai.toolkit.tools.sandbox.DockerBashSandbox\">\n" +
  "        <constructor-arg index=\"0\" value=\"alpine:3.19\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"ai-tools:bash\" class=\"io.nop.ai.toolkit.tools.BashExecutor\">\n" +
  "        <property name=\"sandbox\" ref=\"nopBashDockerSandbox\"/>\n" +
  "    </bean>\n" +
  "    -->\n" +
  "    <bean id=\"ai-tools:bash\" class=\"io.nop.ai.toolkit.tools.BashExecutor\"/>\n" +
  "    <bean id=\"ai-tools:http-request\" class=\"io.nop.ai.toolkit.tools.HttpRequestExecutor\"/>\n" +
  "    <bean id=\"ai-tools:graphql-query\" class=\"io.nop.ai.toolkit.tools.GraphqlQueryExecutor\"/>\n" +
  "\n" +
  "    <!-- Delta/Patch tools -->\n" +
  "    <bean id=\"ai-tools:apply-delta\" class=\"io.nop.ai.toolkit.tools.ApplyDeltaExecutor\"/>\n" +
  "    <bean id=\"ai-tools:patch-file\" class=\"io.nop.ai.toolkit.tools.PatchFileExecutor\"/>\n" +
  "\n" +
  "    <!-- Search tools -->\n" +
  "    <bean id=\"ai-tools:search-engine\" class=\"io.nop.ai.toolkit.tools.SearchEngineExecutor\"/>\n" +
  "\n" +
  "    <!-- JSON query tools -->\n" +
  "    <bean id=\"ai-tools:jq\" class=\"io.nop.ai.toolkit.tools.JqToolExecutor\"/>\n" +
  "\n" +
  "    <!-- Agent tools -->\n" +
  "    <bean id=\"ai-tools:ask-oracle\" class=\"io.nop.ai.toolkit.tools.AskOracleExecutor\"/>\n" +
  "    <!-- call-agent executor is registered in nop-ai-agent (functional fork+exec implementation) -->\n" +
  "    <bean id=\"ai-tools:update-todos\" class=\"io.nop.ai.toolkit.tools.UpdateTodosExecutor\"/>\n" +
  "    <bean id=\"ai-tools:skill\" class=\"io.nop.ai.toolkit.tools.SkillExecutor\"/>\n" +
  "\n" +
  "    <!-- Provider and Manager -->\n" +
  "    <bean id=\"nopToolExecutorProvider\" class=\"io.nop.ai.toolkit.executor.DefaultToolExecutorProvider\">\n" +
  "        <property name=\"executors\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.ai.toolkit.api.IToolExecutor\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopToolManager\" class=\"io.nop.ai.toolkit.manager.ToolManagerImpl\">\n" +
  "        <property name=\"executorProvider\" ref=\"nopToolExecutorProvider\"/>\n" +
  "        <property name=\"interceptors\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.ai.toolkit.api.IToolCallInterceptor\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_22
let beans_text_22 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Provide a mock HTTP client that satisfies the IHttpClient interface requirement -->\n" +
  "    <bean id=\"testMockHttpClient\" class=\"io.nop.ai.toolkit.mock.MockHttpClient\" \n" +
  "          ioc:type=\"io.nop.http.api.client.IHttpClient\"/>\n" +
  "\n" +
  "    <!-- Mock Search Engine for testing -->\n" +
  "    <bean id=\"testMockSearchEngine\" class=\"io.nop.ai.toolkit.mock.MockSearchEngine\"\n" +
  "          ioc:type=\"io.nop.search.api.ISearchEngine\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_23
let beans_text_23 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopAiFileTool\" class=\"io.nop.ai.tools.mcp.AiFileTool\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_24
let beans_text_24 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopFileToolBizModel\" class=\"io.nop.ai.tools.file.FileToolBizModel\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopSequentialThinkingBizModel\"\n" +
  "          class=\"io.nop.ai.tools.sequential_thinking.service.SequentialThinkingBizModel\">\n" +
  "        <property name=\"storageDirPath\" value=\"@cfg:nop.ai.sequential-thinking-tool.storage-dir-path|./_tmp/ai/sequential-thinking/store\"/>\n" +
  "        <!-- plan 2557 C6-007 (ruling E): TTL retention days, 0 = off -->\n" +
  "        <property name=\"thoughtRetentionDays\" value=\"@cfg:nop.ai.tools.thought-retention-days|0\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_25
let beans_text_25 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.dao.mapper.NopAuthRoleMapper\" class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.dao.mapper.NopAuthRoleMfaPolicyMapper\" class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.dao.mapper.NopAuthMfaTrustedDeviceMapper\"\n" +
  "          class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\" ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.dao.mapper.NopAuthUserMapper\" class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.dao.mapper.NopAuthMfaSettingMapper\" class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.dao.mapper.NopAuthMfaCredentialMapper\" class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_26
let beans_text_26 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopUserDelegateService\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.auth.dao.delegate.DaoUserDelegateService\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_27
let beans_text_27 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthDeptBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthDept\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.auth.biz.INopAuthDeptBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthDept\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthPositionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthPosition\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthPositionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthPosition\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthRoleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthRole\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.auth.biz.INopAuthRoleBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthRole\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthSiteBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthSite\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.auth.biz.INopAuthSiteBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthSite\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthRoleDataAuthBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthRoleDataAuth\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthRoleDataAuthBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthRoleDataAuth\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthTenantBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthTenant\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthTenantBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthTenant\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthMfaChallengeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthMfaChallenge\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthMfaChallengeBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthMfaChallenge\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthSmsCodeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthSmsCode\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthSmsCodeBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthSmsCode\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthRateLimitCounterBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthRateLimitCounter\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthRateLimitCounterBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthRateLimitCounter\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthLoginAttemptBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthLoginAttempt\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthLoginAttemptBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthLoginAttempt\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthRoleMfaPolicyBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthRoleMfaPolicy\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthRoleMfaPolicyBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthRoleMfaPolicy\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthEmailCodeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthEmailCode\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthEmailCodeBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthEmailCode\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthMfaTrustedDeviceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthMfaTrustedDevice\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthMfaTrustedDeviceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthMfaTrustedDevice\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthUserBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthUser\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.auth.biz.INopAuthUserBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthUser\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthResourceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthResource\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthResourceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthResource\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthExtLoginBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthExtLogin\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthExtLoginBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthExtLogin\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthUserRoleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthUserRole\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthUserRoleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthUserRole\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthUserSubstitutionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthUserSubstitution\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthUserSubstitutionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthUserSubstitution\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthSessionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthSession\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthSessionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthSession\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthGroupBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthGroup\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.auth.biz.INopAuthGroupBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthGroup\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthMfaSettingBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthMfaSetting\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthMfaSettingBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthMfaSetting\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthMfaCredentialBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthMfaCredential\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthMfaCredentialBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthMfaCredential\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthRoleResourceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthRoleResource\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthRoleResourceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthRoleResource\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthOpLogBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthOpLog\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.auth.biz.INopAuthOpLogBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthOpLog\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthGroupDeptBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthGroupDept\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthGroupDeptBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthGroupDept\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthGroupUserBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthGroupUser\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthGroupUserBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthGroupUser\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.entity.NopAuthMfaRecoveryCodeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopAuthMfaRecoveryCode\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.auth.biz.INopAuthMfaRecoveryCodeBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthMfaRecoveryCode\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_28
let beans_text_28 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <ioc-gen:component-scan>-->\n" +
  "    <!--            <basePackages></basePackages>-->\n" +
  "    <!--            <baseClasses></baseClasses>-->\n" +
  "    <!--        </ioc-gen:component-scan>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "    <!--    <x:gen-extends>-->\n" +
  "    <!--        <c:import from=\"/nop/core/xlib/biz-gen.xlib\"/>-->\n" +
  "    <!--        <beans>-->\n" +
  "    <!--            <biz-gen:BizService class=\"io.nop.auth.api.LoginApi\" bizObjName=\"LoginApi\"/>-->\n" +
  "    <!--        </beans>-->\n" +
  "    <!--    </x:gen-extends>-->\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"NopAuthUserBizModel_tenant\" class=\"io.nop.auth.service.entity.NopAuthUserBizModel\" >\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthUser_tenant\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"NopAuthResourceBizModel_main\" class=\"io.nop.auth.service.entity.NopAuthResourceBizModel\" >\n" +
  "        <property name=\"bizObjName\" value=\"NopAuthResource_main\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <import resource=\"auth-service.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_29
let beans_text_29 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\" xmlns:feature=\"feature\">\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.biz.LoginApiBizModel\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.biz.SiteMapApiBizModel\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"nopSiteMapProvider\" class=\"io.nop.auth.service.sitemap.SiteMapProviderImpl\">\n" +
  "        <property name=\"enableActionAuth\" value=\"@cfg:nop.auth.enable-action-auth|false\" />\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActionAuthChecker\" class=\"io.nop.auth.service.auth.DefaultActionAuthChecker\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopDataAuthChecker\" class=\"io.nop.auth.service.auth.DefaultDataAuthChecker\" ioc:default=\"true\" ioc:delay-method=\"lazyInit\"/>\n" +
  "\n" +
  "    <bean id=\"nopLoginService\" class=\"io.nop.auth.service.login.LoginServiceImpl\" ioc:default=\"true\"\n" +
  "          ioc:delay-method=\"lazyInit\"/>\n" +
  "\n" +
  "    <!-- MFA 存储装配（设计 §3.3 / §3.7 nop.auth.mfa.store-type，默认 db）。声明式 collect-beans 装配。\n" +
  "         注意命名：config 与 active(factory) bean 的 id 不得落在 collect 前缀 nopMfaChallengeStore_/\n" +
  "         nopSmsCodeStore_ 之内，否则会被收集器误纳入 typed map 导致装配失败。 -->\n" +
  "    <bean id=\"nopMfaChallengeConfig\" class=\"io.nop.auth.core.mfa.store.MfaChallengeStoreConfig\">\n" +
  "        <property name=\"expireSeconds\" value=\"@cfg:nop.auth.mfa.challenge-expire-seconds|300\"/>\n" +
  "        <!-- 操作级票窗口（设计 §3.3）：三 store 实现共用同一配置 bean -->\n" +
  "        <property name=\"opTicketExpireSeconds\" value=\"@cfg:nop.auth.operation-mfa.op-ticket-expire-seconds|60\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopSmsCodeConfig\" class=\"io.nop.auth.core.mfa.store.SmsCodeStoreConfig\">\n" +
  "        <property name=\"expireSeconds\" value=\"@cfg:nop.auth.sms-code.expire-seconds|300\"/>\n" +
  "        <property name=\"maxAttempts\" value=\"@cfg:nop.auth.sms-code.max-attempts|5\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopMfaChallengeStore_local\" class=\"io.nop.auth.core.mfa.store.LocalMfaChallengeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopMfaChallengeConfig\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopMfaChallengeStore_db\" class=\"io.nop.auth.service.mfa.store.DbMfaChallengeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <property name=\"config\" ref=\"nopMfaChallengeConfig\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopMfaChallengeStore_redis\" class=\"io.nop.auth.service.mfa.store.RedisMfaChallengeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <property name=\"config\" ref=\"nopMfaChallengeConfig\"/>\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.mfa.store-type\" value=\"redis\"/>\n" +
  "            <on-class>io.nop.nosql.core.INosqlService</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopSmsCodeStore_local\" class=\"io.nop.auth.core.mfa.store.LocalSmsCodeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopSmsCodeConfig\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopSmsCodeStore_db\" class=\"io.nop.auth.service.mfa.store.DbSmsCodeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <property name=\"config\" ref=\"nopSmsCodeConfig\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopSmsCodeStore_redis\" class=\"io.nop.auth.service.mfa.store.RedisSmsCodeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.mfa.store-type\" value=\"redis\"/>\n" +
  "            <on-class>io.nop.nosql.core.INosqlService</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "    <!-- EmailCodeStore 三实现（W15-impl，设计 §5.3.3——复制 W8 装配模式；config bean id\n" +
  "         nopEmailCodeConfig 不落 collect 前缀 nopEmailCodeStore_ 之内，同 W8 命名教训）。 -->\n" +
  "    <bean id=\"nopEmailCodeConfig\" class=\"io.nop.auth.core.mfa.store.EmailCodeStoreConfig\">\n" +
  "        <property name=\"expireSeconds\" value=\"@cfg:nop.auth.email-code.expire-seconds|300\"/>\n" +
  "        <property name=\"maxAttempts\" value=\"@cfg:nop.auth.email-code.max-attempts|5\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopEmailCodeStore_local\" class=\"io.nop.auth.core.mfa.store.LocalEmailCodeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopEmailCodeConfig\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopEmailCodeStore_db\" class=\"io.nop.auth.service.mfa.store.DbEmailCodeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <property name=\"config\" ref=\"nopEmailCodeConfig\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopEmailCodeStore_redis\" class=\"io.nop.auth.service.mfa.store.RedisEmailCodeStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.mfa.store-type\" value=\"redis\"/>\n" +
  "            <on-class>io.nop.nosql.core.INosqlService</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopMfaStoreProvider\" class=\"io.nop.auth.service.mfa.MfaStoreProvider\">\n" +
  "        <property name=\"storeType\" value=\"@cfg:nop.auth.mfa.store-type|db\"/>\n" +
  "        <property name=\"challengeStores\">\n" +
  "            <ioc:collect-beans name-prefix=\"nopMfaChallengeStore\" as-map=\"true\" ioc:ignore-depends=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"smsCodeStores\">\n" +
  "            <ioc:collect-beans name-prefix=\"nopSmsCodeStore\" as-map=\"true\" ioc:ignore-depends=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"emailCodeStores\">\n" +
  "            <ioc:collect-beans name-prefix=\"nopEmailCodeStore\" as-map=\"true\" ioc:ignore-depends=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActiveMfaChallengeStore\" ioc:type=\"io.nop.auth.core.mfa.store.MfaChallengeStore\"\n" +
  "          factory-bean=\"nopMfaStoreProvider\" factory-method=\"getMfaChallengeStore\"/>\n" +
  "\n" +
  "    <bean id=\"nopActiveSmsCodeStore\" ioc:type=\"io.nop.auth.core.mfa.store.SmsCodeStore\"\n" +
  "          factory-bean=\"nopMfaStoreProvider\" factory-method=\"getSmsCodeStore\"/>\n" +
  "\n" +
  "    <bean id=\"nopActiveEmailCodeStore\" ioc:type=\"io.nop.auth.core.mfa.store.EmailCodeStore\"\n" +
  "          factory-bean=\"nopMfaStoreProvider\" factory-method=\"getEmailCodeStore\"/>\n" +
  "\n" +
  "    <!-- 发码限流装配（design nop-auth §3.1，plan 2274 Phase 1）：collect-beans 同 MfaStoreProvider 模式，\n" +
  "         nop.auth.rate-limit.store-type（local|db|redis，默认 local）。config/active bean id 不得落在\n" +
  "         collect 前缀 nopAuthRateLimiter_ 之内（W8 命名教训）。 -->\n" +
  "    <bean id=\"nopAuthRateLimiter_local\" class=\"io.nop.auth.service.ratelimit.LocalSendCodeRateLimiter\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\"/>\n" +
  "    <bean id=\"nopAuthRateLimiter_db\" class=\"io.nop.auth.service.ratelimit.DbSendCodeRateLimiter\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\"/>\n" +
  "    <bean id=\"nopAuthRateLimiter_redis\" class=\"io.nop.auth.service.ratelimit.RedisSendCodeRateLimiter\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.rate-limit.store-type\" value=\"redis\"/>\n" +
  "            <on-class>io.nop.nosql.core.INosqlService</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopSendCodeRateLimiterProvider\" class=\"io.nop.auth.service.ratelimit.SendCodeRateLimiterProvider\">\n" +
  "        <property name=\"storeType\" value=\"@cfg:nop.auth.rate-limit.store-type|local\"/>\n" +
  "        <property name=\"rateLimiters\">\n" +
  "            <ioc:collect-beans name-prefix=\"nopAuthRateLimiter\" as-map=\"true\" ioc:ignore-depends=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopActiveSendCodeRateLimiter\" ioc:type=\"io.nop.auth.service.ratelimit.ISendCodeRateLimiter\"\n" +
  "          factory-bean=\"nopSendCodeRateLimiterProvider\" factory-method=\"getRateLimiter\"/>\n" +
  "\n" +
  "    <!-- 登录失败计数装配（design nop-auth §3.2，plan 2274 Phase 2）：Local 注册于 auth-core-defaults，\n" +
  "         Redis 此处条件激活（class 无 nosql 不注册不加载，lessons/15）；\n" +
  "         nop.auth.login-attempt.store-type（local|redis，默认 local）选择，fail-closed。 -->\n" +
  "    <bean id=\"nopLoginAttemptStore_redis\" class=\"io.nop.auth.service.login.RedisLoginAttemptStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.login-attempt.store-type\" value=\"redis\"/>\n" +
  "            <on-class>io.nop.nosql.core.INosqlService</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopLoginAttemptStore_db\" class=\"io.nop.auth.service.login.DbLoginAttemptStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\"/>\n" +
  "    <bean id=\"nopLoginAttemptSelector\" class=\"io.nop.auth.service.login.LoginAttemptStoreProvider\">\n" +
  "        <property name=\"storeType\" value=\"@cfg:nop.auth.login-attempt.store-type|local\"/>\n" +
  "        <property name=\"attemptStores\">\n" +
  "            <ioc:collect-beans name-prefix=\"nopLoginAttemptStore\" as-map=\"true\" ioc:ignore-depends=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopActiveLoginAttemptStore\" ioc:type=\"io.nop.auth.core.login.ILoginAttemptStore\"\n" +
  "          factory-bean=\"nopLoginAttemptSelector\" factory-method=\"getLoginAttemptStore\"/>\n" +
  "\n" +
  "    <!-- TOTP 验证器（W4）。skew 从配置读取，mfaVerify TOTP 分支调用。 -->\n" +
  "    <bean id=\"nopTotpAuthenticator\" class=\"io.nop.auth.core.totp.TOTPAuthenticator\">\n" +
  "        <property name=\"skew\" value=\"@cfg:nop.auth.mfa.totp-window-skew|1\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 共享因子校验组件（W12-impl 设计 §3.1 结论 5）：登录级/绑定级/操作级三处因子校验\n" +
  "         收敛；TOTP 防重放窗口统一推进内聚组件内。注入 LoginServiceImpl/NopAuthUserBizModel/\n" +
  "         LoginApiBizModel。 -->\n" +
  "    <bean id=\"nopMfaFactorVerifier\" class=\"io.nop.auth.service.mfa.MfaFactorVerifier\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- WebAuthn/FIDO2 验证器组件（W14-impl 设计 §5.3.2）：封装 Yubico webauthn-server-core\n" +
  "         （依赖只进 nop-auth-service——nop-biz-auth-core 零第三方依赖不变式保持）。按类型注入\n" +
  "         MfaFactorVerifier（断言验证）/NopAuthUserBizModel（注册与解绑 ceremony、options 构造）/\n" +
  "         LoginApiBizModel（webauthnAuthOptions）。ioc:default 允许应用覆盖。 -->\n" +
  "    <bean id=\"nopWebAuthnAuthenticator\" class=\"io.nop.auth.service.mfa.WebAuthnAuthenticator\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 操作级 MFA 判定（W12-impl 设计 §3.3）：IOperationMfaChecker SPI 实现，经\n" +
  "          GraphQLEngine @Inject @Nullable setOperationMfaChecker 按类型注入（未部署\n" +
  "          nop-auth-service 的环境无此 bean → 引擎零介入）。ioc:default 允许应用覆盖。 -->\n" +
  "    <bean id=\"nopOperationMfaChecker\" class=\"io.nop.auth.service.mfa.OperationMfaCheckerImpl\"\n" +
  "          ioc:type=\"io.nop.auth.api.mfa.IOperationMfaChecker\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 角色级 MFA 策略评估器（W13-impl 设计 §4.3）：checkMfaRequired 第三态 / confirmMfa\n" +
  "          策略校验 / OAuth 接入判定共用。注入 LoginServiceImpl / NopAuthUserBizModel /\n" +
  "          MfaLoginPolicyServiceImpl。ioc:default 允许应用覆盖。 -->\n" +
  "    <bean id=\"nopRoleMfaPolicyEvaluator\" class=\"io.nop.auth.service.mfa.RoleMfaPolicyEvaluator\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 外部身份（OAuth/SSO）MFA/策略判定（W13-impl 设计 §4.1 结论 10）：SPI 落\n" +
  "          nop-biz-auth-core（IMfaLoginPolicyService），本实现复用 checkMfaRequired 等价\n" +
  "          逻辑 + evaluator；OAuthLoginServiceImpl @Inject @Nullable 可选注入——未部署\n" +
  "          nop-auth-service 的环境无此 bean → 零介入（一期行为）。 -->\n" +
  "    <bean id=\"nopMfaLoginPolicyService\" class=\"io.nop.auth.service.mfa.MfaLoginPolicyServiceImpl\"\n" +
  "          ioc:type=\"io.nop.auth.core.mfa.IMfaLoginPolicyService\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 可信设备共享组件（W15-impl，设计 §六）：指纹计算 + 豁免判定 + 登记 + 撤销矩阵统一\n" +
  "          落点。注入 LoginServiceImpl（豁免/登记）/ NopAuthUserBizModel（撤销/管理 API）。\n" +
  "          ioc:default 允许应用覆盖。 -->\n" +
  "    <!-- 5.1-MA-04（plan 2569）：显式 ref 注入——容器内存在多个 IResourceLockManager 候选\n" +
  "         （nopSysDaoResourceLockManager 等），by-type 自动装配歧义 fail-fast，故逐消费者显式指名 -->\n" +
  "    <bean id=\"nopMfaTrustedDeviceManager\" class=\"io.nop.auth.service.mfa.MfaTrustedDeviceManager\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <property name=\"lockManager\">\n" +
  "            <ref bean=\"nopAuthSessionFlushLockManager\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopLoginSessionStore\" class=\"io.nop.auth.service.login.DaoLoginSessionStore\" ioc:default=\"true\">\n" +
  "\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 5.1-MA-01（plan 2502）：认证六族账本表保留期周期清扫（形态 A——登录机器速率写入面）。\n" +
  "         生命周期接线 = 容器创建单例 bean → LifeCycleSupport @PostConstruct start() → doStart\n" +
  "         周期调度（taskName=nop-auth-ledger-cleanup）；nop.auth.ledger.retention-days=0 可显式禁用。\n" +
  "         授权边界=六族：trusted-device 过期行清扫第七面不在本组件（R1 修订摘除→R3-01）。 -->\n" +
  "    <bean id=\"nopAuthLedgerCleaner\" class=\"io.nop.auth.service.cleanup.NopAuthLedgerCleaner\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopGraphQLLogger\" class=\"io.nop.auth.service.audit.GraphQLAuditLogger\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.graphql.enable-audit\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 2.3-C1-010（plan 2568）：saveUserContextAsync per-session 单飞所用的本地资源锁。\n" +
  "         ioc:default=true：部署方可用分布式 IResourceLockManager 实现覆盖。 -->\n" +
  "    <bean id=\"nopAuthSessionFlushLockManager\" class=\"io.nop.commons.concurrent.lock.impl.LocalResourceLockManager\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopUserContextCache\" class=\"io.nop.auth.service.login.DaoUserContextCache\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.login.use-dao-user-context-cache\"/>\n" +
  "        </ioc:condition>\n" +
  "        <property name=\"lockManager\">\n" +
  "            <ref bean=\"nopAuthSessionFlushLockManager\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopAuditService\" class=\"io.nop.auth.service.audit.AuditServiceImpl\"/>\n" +
  "\n" +
  "    <!-- UserChannelResolver (W2): resolves a platform userId to its bound\n" +
  "         external channels by reading NopAuthExtLogin. Used by the business\n" +
  "         message layer (IChannelMessageService in nop-ai-gateway) to route\n" +
  "         outbound messages. ioc:default=true so app deployments can override. -->\n" +
  "    <bean id=\"nopUserChannelResolver\"\n" +
  "          class=\"io.nop.auth.service.channel.UserChannelResolverImpl\"\n" +
  "          ioc:type=\"io.nop.integration.api.channel.UserChannelResolver\"\n" +
  "          ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- ChannelBindService (W3): business facade for scan-to-bind. Writes\n" +
  "         effective bindings (verified=true, delFlag=0) into NopAuthExtLogin,\n" +
  "         adjudicates the three rebind cases (idempotent / same-user after\n" +
  "         unbind / cross-user after unbind), and exposes findBinding for the\n" +
  "         W4 scan-login reverse lookup. Concrete IChannelBindProvider\n" +
  "         implementations (FeishuBindProvider etc.) arrive in W5-2 and are\n" +
  "         auto-collected here by type; with no providers deployed the\n" +
  "         collected list is empty and startBinding throws explicitly\n" +
  "         (no silent null). ioc:default=true so app deployments can override. -->\n" +
  "    <bean id=\"nopChannelBindService\"\n" +
  "          class=\"io.nop.auth.service.channel.ChannelBindServiceImpl\"\n" +
  "          ioc:type=\"io.nop.auth.api.bind.IChannelBindService\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <property name=\"channelBindProviders\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.integration.api.bind.IChannelBindProvider\"\n" +
  "                               ioc:ignore-depends=\"true\" only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopUserIdGenerator\" class=\"io.nop.auth.dao.generator.DefaultUserIdGenerator\"\n" +
  "          ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopAuthHttpServerFilter\" class=\"io.nop.auth.core.filter.AuthHttpServerFilter\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.http-server-filter.enabled\" enableIfMissing=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopAuthFilterConfig\" class=\"io.nop.auth.core.filter.AuthFilterConfig\" ioc:default=\"true\">\n" +
  "        <!-- 未指定的情况下都是公开页面，主要是js/css/image等 -->\n" +
  "        <property name=\"defaultPublic\" value=\"true\"/>\n" +
  "\n" +
  "        <property name=\"publicPaths\">\n" +
  "            <list>\n" +
  "                <value>/r/LoginApi_*</value>\n" +
  "                <value>/q/health*</value>\n" +
  "                <value>/q/metrics*</value>\n" +
  "                <value feature:on=\"nop.auth.quarkus-dev-public\">/q/*</value>\n" +
  "                <value feature:on=\"nop.auth.download-file-public\">/f/download/*</value>\n" +
  "            </list>\n" +
  "        </property>\n" +
  "\n" +
  "        <property name=\"authPaths\">\n" +
  "            <list>\n" +
  "                <value>/graphql*</value>\n" +
  "                <!-- REST请求 -->\n" +
  "                <value>/r/*</value>\n" +
  "                <!-- quarkus内置管理页面 -->\n" +
  "                <value feature:off=\"nop.auth.quarkus-dev-public\">/q/*</value>\n" +
  "                <!-- 返回具有指定contentType的内容 -->\n" +
  "                <value>/p/*</value>\n" +
  "                <!-- 文件上传下载 -->\n" +
  "                <value>/f/*</value>\n" +
  "                <!-- jsonrpc调用 -->\n" +
  "                <value>/jsonrpc</value>\n" +
  "\n" +
  "                <!-- 代理调用分布式服务 -->\n" +
  "                <value>/px/*</value>\n" +
  "            </list>\n" +
  "        </property>\n" +
  "\n" +
  "        <property name=\"servicePaths\">\n" +
  "            <list>\n" +
  "                <value>/graphql*</value>\n" +
  "                <!-- REST请求 -->\n" +
  "                <value>/r/*</value>\n" +
  "                <!-- 返回具有指定contentType的内容 -->\n" +
  "                <value>/p/*</value>\n" +
  "                <!-- 文件上传下载 -->\n" +
  "                <value>/f/*</value>\n" +
  "\n" +
  "                <value>/jsonrpc</value>\n" +
  "                <value>/px/*</value>\n" +
  "            </list>\n" +
  "        </property>\n" +
  "\n" +
  "        <!--\n" +
  "        单页应用总是跳转回首页，由首页中的js负责显示登录页面\n" +
  "        -->\n" +
  "        <property name=\"loginUrl\" value=\"@cfg:nop.auth.login-url|/index.html#/login\"/>\n" +
  "        <property name=\"logoutUrl\" value=\"/r/LoginApi__logout\"/>\n" +
  "\n" +
  "        <property name=\"servicePublic\" value=\"@cfg:nop.auth.service-public|false\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_30
let beans_text_30 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.service.biz.DemoAuthBizModel\" ioc:type=\"@bean:id\"/>\n" +
  "    <bean id=\"io.nop.auth.service.biz.TestService\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"nopShardSelector\" class=\"io.nop.auth.service.mock.MockShardSelector\"/>\n" +
  "\n" +
  "    <!-- 捕获型短信发送器（W13-impl）：登记通道 proof 发码链路 E2E 用（验证码可读取） -->\n" +
  "    <bean id=\"nopSmsSender\" class=\"io.nop.auth.service.mock.CapturingSmsSender\"\n" +
  "          ioc:type=\"io.nop.integration.api.sms.ISmsSender\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 捕获型邮件发送器（W15-impl）：邮件验证码/登记通道 email proof 发码链路 E2E 用 -->\n" +
  "    <bean id=\"nopEmailSender\" class=\"io.nop.auth.service.mock.CapturingEmailSender\"\n" +
  "          ioc:type=\"io.nop.integration.api.email.IEmailSender\" ioc:default=\"true\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_31
let beans_text_31 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "  Minimal IoC test harness for ChannelBindServiceImpl (W3 Phase 3 wiring\n" +
  "  verification, Minimum Rules #23). Declares the same bean that\n" +
  "  auth-service.beans.xml declares for channelBindService, against a stub\n" +
  "  IDaoProvider that lets the bean construct without a real DB. Verifies\n" +
  "  that:\n" +
  "    * the bean declaration parses and constructs\n" +
  "    * <ioc:collect-beans by-type=\"...IChannelBindProvider\"> tolerates an\n" +
  "      empty collection (no provider deployed in this test classpath)\n" +
  "    * the bean is reachable by id and as the IChannelBindService facade type\n" +
  "\n" +
  "  We do NOT import the full auth-service.beans.xml here because that drags\n" +
  "  in beans (nopAuditService etc.) whose own dependencies (IDaoProvider\n" +
  "  backed by a real DataSource) are out of scope for wiring verification\n" +
  "  of this single bean. The full app-context integration is exercised in\n" +
  "  W6-2 end-to-end.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Stub IDaoProvider: constructed via a static factory on the test\n" +
  "         helper; the ChannelBindServiceImpl only touches it at method-call\n" +
  "         time, never at construction. -->\n" +
  "    <bean id=\"daoProvider\" class=\"io.nop.auth.service.channel.IocTestFactories\"\n" +
  "          factory-method=\"stubDaoProvider\"/>\n" +
  "\n" +
  "    <!-- Same declaration as auth-service.beans.xml#nopChannelBindService -->\n" +
  "    <bean id=\"nopChannelBindService\"\n" +
  "          class=\"io.nop.auth.service.channel.ChannelBindServiceImpl\"\n" +
  "          ioc:type=\"io.nop.auth.api.bind.IChannelBindService\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <property name=\"channelBindProviders\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.integration.api.bind.IChannelBindProvider\"\n" +
  "                               ioc:ignore-depends=\"true\" only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_32
let beans_text_32 : String = "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "  xmlns=\"http://www.springframework.org/schema/beans\" x:dump=\"true\"\n" +
  "  xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "  xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "  <bean id=\"nopDataSource_default\" class=\"com.zaxxer.hikari.HikariDataSource\">\n" +
  "    <constructor-arg index=\"0\">\n" +
  "      <bean class=\"com.zaxxer.hikari.HikariConfig\">\n" +
  "        <property name=\"driverClassName\" value=\"com.mysql.cj.jdbc.Driver\"/>\n" +
  "        <property name=\"jdbcUrl\" value=\"/mlc_dev?useUnicode=true&amp;characterEncoding=utf8&amp;zeroDateTimeBehavior=convertToNull&amp;useSSL=true&amp;serverTimezone=GMT%2B8&amp;nullCatalogMeansCurrent=true\"/>\n" +
  "        <property name=\"username\" value=\"\"/>\n" +
  "        <property name=\"password\" value=\"\"/>\n" +
  "        <property name=\"maximumPoolSize\" value=\"8\"/>\n" +
  "      </bean>\n" +
  "    </constructor-arg>\n" +
  "  </bean>\n" +
  "\n" +
  "  <bean id=\"nopDataSource_meta\" class=\"com.zaxxer.hikari.HikariDataSource\">\n" +
  "    <constructor-arg index=\"0\">\n" +
  "      <bean class=\"com.zaxxer.hikari.HikariConfig\">\n" +
  "        <property name=\"driverClassName\" value=\"com.mysql.cj.jdbc.Driver\"/>\n" +
  "        <property name=\"jdbcUrl\" value=\"/mlc_meta?useUnicode=true&amp;characterEncoding=utf8&amp;zeroDateTimeBehavior=convertToNull&amp;useSSL=true&amp;serverTimezone=GMT%2B8&amp;nullCatalogMeansCurrent=true\"/>\n" +
  "        <property name=\"username\" value=\"\"/>\n" +
  "        <property name=\"password\" value=\"\"/>\n" +
  "        <property name=\"maximumPoolSize\" value=\"8\"/>\n" +
  "      </bean>\n" +
  "    </constructor-arg>\n" +
  "  </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_33
let beans_text_33 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.sso.web.SsoLoginWebService\" ioc:type=\"@bean:id\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.sso.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopLoginService\" class=\"io.nop.auth.sso.login.OAuthLoginServiceImpl\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.sso.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"config\" ref=\"nopSsoConfig\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopSsoConfig\" class=\"io.nop.auth.sso.SsoConfig\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.auth.sso.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"authServerUrl\" value=\"@cfg:nop.auth.sso.server-url\"/>\n" +
  "        <property name=\"realm\" value=\"@cfg:nop.auth.sso.realm\"/>\n" +
  "        <property name=\"clientId\" value=\"@cfg:nop.auth.sso.client-id\" />\n" +
  "        <property name=\"clientSecret\" value=\"@cfg:nop.auth.sso.client-secret|\" />\n" +
  "        <property name=\"refreshTokenTimeout\" value=\"@cfg:nop.auth.sso.refresh-token-timeout|10000\"/>\n" +
  "\n" +
  "        <property name=\"tokenUrl\"\n" +
  "                  value=\"/realms/{realm}/protocol/openid-connect/token\"/>\n" +
  "        <property name=\"logoutUrl\"\n" +
  "                  value=\"/realms/{realm}/protocol/openid-connect/logout\"/>\n" +
  "        <property name=\"authUrl\"\n" +
  "                  value=\"/realms/{realm}/protocol/openid-connect/auth\"/>\n" +
  "        <property name=\"jwksUrl\"\n" +
  "                  value=\"/realms/{realm}/protocol/openid-connect/certs\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_34
let beans_text_34 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_35
let beans_text_35 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.oauth.service.entity.NopOauthAuthorizationBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopOauthAuthorization\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.oauth.biz.INopOauthAuthorizationBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopOauthAuthorization\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.oauth.service.entity.NopOauthAuthorizationConsentBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopOauthAuthorizationConsent\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.oauth.biz.INopOauthAuthorizationConsentBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopOauthAuthorizationConsent\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.oauth.service.entity.NopOauthRegisteredClientBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopOauthRegisteredClient\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.oauth.biz.INopOauthRegisteredClientBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopOauthRegisteredClient\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_36
let beans_text_36 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_37
let beans_text_37 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- Spike bean override for the fixture-bundle M0.1 spike / M1.3 acceptance ①\n" +
  "     (nop-app-erp plans 2026-10-01-1853-1 / 2026-10-01-2255-1, mechanism v4).\n" +
  "     Loaded EXPLICITLY via nop.ioc.app-beans.files set in M01SpikeBoot.start()\n" +
  "     (this file's name does not match the app*.beans.xml directory scan, so without\n" +
  "     the explicit wiring it is a silent no-op — orm-defaults would then supply its own\n" +
  "     nopSequenceGenerator). Overrides the orm-defaults UuidSequenceGenerator with a\n" +
  "     monotonic counter so acceptance ① assertion (ii) (sequence-no-conflict, M0.1\n" +
  "     Decision ③) is decidable; allow-override is mandatory because orm-defaults\n" +
  "     registers the same bean id first (via /nop/autoconfig/nop-orm.beans). Test scope only. -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopSequenceGenerator\" class=\"io.nop.autotest.core.spike.M13MonotonicSequenceGenerator\"\n" +
  "          ioc:default=\"true\" ioc:allow-override=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_38
let beans_text_38 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\">\n" +
  "\n" +
  "    <bean id=\"nopDefaultBizEntityExporter\" class=\"io.nop.batch.biz.importexport.DefaultBizEntityExporter\"/>\n" +
  "\n" +
  "    <bean id=\"nopDefaultBizEntityImporter\" class=\"io.nop.batch.biz.importexport.DefaultBizEntityImporter\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_39
let beans_text_39 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_40
let beans_text_40 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopDaoBatchStateStore\" class=\"io.nop.batch.dao.store.DaoBatchStateStore\"/>\n" +
  "\n" +
  "    <bean id=\"nopDaoBatchHistoryStoreBuilder\" class=\"io.nop.batch.dao.history.DaoBatchHistoryStoreBuilder\"/>\n" +
  "\n" +
  "    <!-- 1.7-C7-003（plan 2502）：batch 三账本表保留期周期清理（形态 A）。生命周期接线 =\n" +
  "         容器创建单例 bean → LifeCycleSupport @PostConstruct start() → doStart 调度；\n" +
  "         nop.batch.ledger.retention-days=0 可显式禁用调度 -->\n" +
  "    <bean id=\"nopDaoBatchLedgerCleaner\" class=\"io.nop.batch.dao.cleanup.DaoBatchLedgerCleaner\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_41
let beans_text_41 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- 测试专用：以primary覆盖类型注入的IBatchStateStore（对齐nop-retry-engine测试先例），\n" +
  "         在\"任务不存在\"路径上加会合栅栏；栅栏未设置时行为与生产实现完全一致 -->\n" +
  "    <bean id=\"io.nop.batch.core.IBatchStateStore\" class=\"io.nop.batch.dao.store.RaceWindowDaoBatchStateStore\"\n" +
  "          primary=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_42
let beans_text_42 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopBatchTaskManager\" class=\"io.nop.batch.dsl.manager.BatchTaskManagerImpl\"/>\n" +
  "\n" +
  "    <bean id=\"nopBatchTaskRunner\" class=\"io.nop.batch.dsl.runner.BatchTaskRunner\">\n" +
  "        <!-- 可选注入：无 job 模块的纯 batch 部署中 nopJobPartitionResolver bean 不存在，ioc:optional 使其注入 null -->\n" +
  "        <property name=\"partitionResolver\">\n" +
  "            <ref bean=\"nopJobPartitionResolver\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_43
let beans_text_43 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.batch.service.entity.NopBatchFileBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopBatchFile\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.batch.biz.INopBatchFileBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopBatchFile\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.batch.service.entity.NopBatchTaskBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopBatchTask\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.batch.biz.INopBatchTaskBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopBatchTask\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.batch.service.entity.NopBatchTaskVarBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopBatchTaskVar\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.batch.biz.INopBatchTaskVarBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopBatchTaskVar\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.batch.service.entity.NopBatchRecordResultBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopBatchRecordResult\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.batch.biz.INopBatchRecordResultBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopBatchRecordResult\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_44
let beans_text_44 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_45
let beans_text_45 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopNamingService\" class=\"io.nop.cluster.nacos.NacosNamingService\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.cluster.discovery.nacos.enabled\" enableIfMissing=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"groupName\" value=\"@cfg:nop.cluster.discovery.nacos.group|DEFAULT_GROUP\"/>\n" +
  "        <property name=\"properties\">\n" +
  "            <props>\n" +
  "                <prop key=\"serverAddr\">@cfg:nop.cluster.discovery.nacos.server-addr</prop>\n" +
  "                <prop key=\"username\">@cfg:nop.cluster.discovery.nacos.username|</prop>\n" +
  "                <prop key=\"password\">@cfg:nop.cluster.discovery.nacos.password|</prop>\n" +
  "                <prop key=\"namespace\">@cfg:nop.cluster.discovery.nacos.namespace|</prop>\n" +
  "            </props>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_46
let beans_text_46 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopSentinelConfig\" class=\"io.nop.cluster.sentinel.config.SentinelRuleConfig\"\n" +
  "          ioc:config-prefix=\"nop.cluster.sentinel\" ioc:refresh-config-method=\"refreshConfig\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.cluster.sentinel.enabled\" enableIfMissing=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopFlowControlRunner\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.cluster.sentinel.SentinelFlowControlRunner\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_47
let beans_text_47 : String = "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopHazelcastProvider\" class=\"io.nop.hazelcast.core.HazelcastProvider\"\n" +
  "          ioc:type=\"com.hazelcast.core.HazelcastInstance\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_48
let beans_text_48 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "\n" +
  "    <bean id=\"nopLoadBalance_first\"\n" +
  "          class=\"io.nop.cluster.lb.impl.FirstLoadBalance\"/>\n" +
  "\n" +
  "    <bean id=\"nopLoadBalance_leastActive\"\n" +
  "          class=\"io.nop.cluster.lb.impl.LeastActiveLoadBalance\">\n" +
  "        <constructor-arg index=\"0\">\n" +
  "            <ref bean=\"nopServiceLoadBalanceAdapter\"/>\n" +
  "        </constructor-arg>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopLoadBalance_random\"\n" +
  "          class=\"io.nop.cluster.lb.impl.RandomLoadBalance\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopLoadBalance_roundRobin\"\n" +
  "          class=\"io.nop.cluster.lb.impl.RoundRobinLoadBalance\"/>\n" +
  "\n" +
  "    <bean id=\"nopLoadBalance_weightedRandom\"\n" +
  "          class=\"io.nop.cluster.lb.impl.WeightedRandomLoadBalance\">\n" +
  "        <constructor-arg index=\"0\">\n" +
  "            <ref bean=\"nopServiceLoadBalanceAdapter\"/>\n" +
  "        </constructor-arg>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopServiceLoadBalanceAdapter\" class=\"io.nop.cluster.lb.impl.ServiceLoadBalanceAdapter\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_49
let beans_text_49 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\" xmlns:util=\"util\" xmlns:feature=\"feature\">\n" +
  "\n" +
  "\n" +
  "    <import resource=\"load-balance-defaults.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopAutoRegistration\" class=\"io.nop.cluster.naming.AutoRegistration\"\n" +
  "          feature:on=\"nop.cluster.registration.enabled\">\n" +
  "        <property name=\"addr\" value=\"@cfg:nop.server.addr|\"/>\n" +
  "        <property name=\"port\" value=\"@cfg:nop.server.port,server.port\"/>\n" +
  "        <property name=\"serviceName\" value=\"@cfg:nop.application.name\"/>\n" +
  "        <property name=\"groupName\" value=\"@cfg:nop.application.group|DEFAULT\" />\n" +
  "        <property name=\"clusterName\" value=\"@cfg:nop.cluster.name|DEFAULT\" />\n" +
  "        <property name=\"tags\" value=\"@cfg:nop.cluster.registration.tags|\"/>\n" +
  "        <property name=\"autoUpdate\" value=\"@cfg:nop.cluster.registration.auto-update,nop.cluster.discovery.sys-dao-naming-service.enabled\" />\n" +
  "        <property name=\"autoUpdateInterval\" value=\"@cfg:nop.cluster.registration.auto-update-interval|30s\" />\n" +
  "        <property name=\"metadata\">\n" +
  "            <map>\n" +
  "                <entry key=\"version\" value=\"@cfg:nop.application.version|1.0.0\"/>\n" +
  "                <entry key=\"zone\" value=\"@cfg:nop.application.zone|\"/>\n" +
  "                <entry key=\"kind\" value=\"@cfg:nop.application.kind|http\"/>\n" +
  "            </map>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopLocalIpFinder\" class=\"io.nop.commons.io.net.DefaultServerAddrFinder\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopHttpRpcClientInstanceProvider\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.rpc.cluster.http.HttpRpcClientInstanceProvider\">\n" +
  "        <property name=\"useHttps\" value=\"@cfg:nop.cluster.rpc.use-https|false\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <util:list id=\"nopRequestServiceInstanceFilters\">\n" +
  "        <ref bean=\"nopServiceInstanceFilter_healthy\"/>\n" +
  "        <ref bean=\"nopServiceInstanceFilter_specific\"/>\n" +
  "\n" +
  "        <ref bean=\"nopServiceInstanceFilter_tag\"/>\n" +
  "        <ref bean=\"nopServiceInstanceFilter_zone\"/>\n" +
  "        <ref bean=\"nopServiceInstanceFilter_route\"/>\n" +
  "\n" +
  "    </util:list>\n" +
  "\n" +
  "    <bean id=\"nopServiceInstanceFilter_healthy\" class=\"io.nop.cluster.chooser.filter.HealthyServiceInstanceFilter\"/>\n" +
  "\n" +
  "    <bean id=\"nopServiceInstanceFilter_zone\" class=\"io.nop.cluster.chooser.filter.ZoneServiceInstanceFilter\">\n" +
  "        <property name=\"zone\" value=\"@cfg:nop.rpc.cluster.prefer-zone|\"/>\n" +
  "        <property name=\"force\" value=\"@cfg:nop.rpc.cluster.force-zone|false\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopServiceInstanceFilter_route\" class=\"io.nop.cluster.chooser.filter.RouteServiceInstanceFilter\"/>\n" +
  "\n" +
  "    <bean id=\"nopServiceInstanceFilter_tag\" class=\"io.nop.cluster.chooser.filter.TagServiceInstanceFilter\"/>\n" +
  "\n" +
  "    <bean id=\"nopServiceInstanceFilter_specific\" class=\"io.nop.cluster.chooser.filter.SpecificServiceInstanceFilter\"/>\n" +
  "\n" +
  "\n" +
  "    <bean id=\"nopServerChooser_base\" abstract=\"true\"\n" +
  "          class=\"io.nop.cluster.chooser.LoadBalanceServerChooser\">\n" +
  "        <property name=\"filters\" ref=\"nopRequestServiceInstanceFilters\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopServerChooser_random\" parent=\"nopServerChooser_base\">\n" +
  "        <property name=\"loadBalance\" ref=\"nopLoadBalance_random\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 4.2-C8-001/CL-017（plan 2559 裁定 G 同 diff 勘正）：roundRobin chooser 原误绑\n" +
  "         nopLoadBalance_random（假保护即缺陷），勘正为 nopLoadBalance_roundRobin -->\n" +
  "    <bean id=\"nopServerChooser_roundRobin\" parent=\"nopServerChooser_base\">\n" +
  "        <property name=\"loadBalance\" ref=\"nopLoadBalance_roundRobin\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopServerChooser_leastActive\" parent=\"nopServerChooser_base\">\n" +
  "        <property name=\"loadBalance\" ref=\"nopLoadBalance_leastActive\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <alias alias=\"nopServerChooser_default\" name=\"nopServerChooser_random\"/>\n" +
  "\n" +
  "    <bean id=\"nopEmptyNamingService\" class=\"io.nop.cluster.naming.EmptyNamingService\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.cluster.use-empty-naming-service\" enableIfMissing=\"true\"/>\n" +
  "            <missing-bean>nopNamingService</missing-bean>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"AbstractClusterRpcProxyFactoryBean\" abstract=\"true\" ioc:default=\"true\"\n" +
  "          ioc:bean-method=\"getObject\"\n" +
  "          class=\"io.nop.rpc.cluster.ClusterRpcProxyFactoryBean\">\n" +
  "        <property name=\"serverChooser\" ref=\"nopServerChooser_default\"/>\n" +
  "        <!-- 4.2-C8-001（plan 2559 裁定 G(c) 装配）：活跃计数 adapter 新 bean 引用 -->\n" +
  "        <property name=\"loadBalanceAdapter\" ref=\"nopServiceLoadBalanceAdapter\"/>\n" +
  "        <property name=\"interceptors\" ref=\"nopRpcServiceClientInterceptors\"/>\n" +
  "        <property name=\"serviceClass\" value=\"@bean:type\"/>\n" +
  "        <property name=\"retryCount\" value=\"@cfg:nop.rpc.cluster-client-retry-count|2\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"AbstractRpcProxyFactoryBean\" abstract=\"true\" parent=\"AbstractClusterRpcProxyFactoryBean\"\n" +
  "          feature:off=\"nop.rpc.service-mesh.enabled or nop.rpc.mock-all\"/>\n" +
  "\n" +
  "    <bean id=\"AbstractRpcProxyFactoryBean\" abstract=\"true\" parent=\"AbstractHttpRpcProxyFactoryBean\"\n" +
  "          feature:on=\"nop.rpc.service-mesh.enabled and !nop.rpc.mock-all\">\n" +
  "        <property name=\"baseUrl\" value=\"@cfg:nop.rpc.service-mesh.base-url\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"AbstractHttpRpcProxyFactoryBean\" abstract=\"true\" ioc:default=\"true\"\n" +
  "          ioc:bean-method=\"getObject\"\n" +
  "          class=\"io.nop.rpc.cluster.http.HttpRpcProxyFactoryBean\">\n" +
  "        <property name=\"interceptors\" ref=\"nopRpcServiceClientInterceptors\"/>\n" +
  "        <property name=\"serviceClass\" value=\"@bean:type\"/>\n" +
  "        <property name=\"retryCount\" value=\"@cfg:nop.rpc.cluster-client-retry-count|2\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"AbstractBroadcastRpcProxyFactoryBean\" abstract=\"true\" ioc:default=\"true\"\n" +
  "          ioc:bean-method=\"getObject\"\n" +
  "          class=\"io.nop.rpc.cluster.ClusterRpcProxyFactoryBean\">\n" +
  "        <property name=\"serverChooser\" ref=\"nopServerChooser_default\"/>\n" +
  "        <property name=\"interceptors\" ref=\"nopRpcServiceClientInterceptors\"/>\n" +
  "        <property name=\"serviceClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopRpcServiceInterceptor_stat\"\n" +
  "          class=\"io.nop.rpc.core.interceptors.StatRpcServiceInterceptor\"/>\n" +
  "\n" +
  "    <bean id=\"nopRpcServiceInterceptor_log\"\n" +
  "          class=\"io.nop.rpc.core.interceptors.LogRpcServiceInterceptor\"/>\n" +
  "\n" +
  "    <bean id=\"nopRpcServiceInterceptor_clientContext\"\n" +
  "          class=\"io.nop.rpc.core.interceptors.ClientContextRpcServiceInterceptor\"/>\n" +
  "\n" +
  "    <util:list id=\"nopRpcServiceClientInterceptors\">\n" +
  "        <ref bean=\"nopRpcServiceInterceptor_stat\"/>\n" +
  "        <ref bean=\"nopRpcServiceInterceptor_log\"/>\n" +
  "        <ref bean=\"nopRpcServiceInterceptor_clientContext\"/>\n" +
  "        <ref bean=\"nopRpcServiceInterceptor_tcc\" ioc:optional=\"true\"/>\n" +
  "    </util:list>\n" +
  "\n" +
  "    <bean id=\"nopClusterRpcServiceInvoker\" class=\"io.nop.rpc.cluster.ClusterRpcServiceInvoker\" primary=\"true\">\n" +
  "        <property name=\"serverChooser\" ref=\"nopServerChooser_default\"/>\n" +
  "        <!-- 4.2-C8-001（plan 2559 裁定 G(c) 装配）：活跃计数 adapter -->\n" +
  "        <property name=\"loadBalanceAdapter\" ref=\"nopServiceLoadBalanceAdapter\"/>\n" +
  "        <property name=\"interceptors\" ref=\"nopRpcServiceClientInterceptors\"/>\n" +
  "        <property name=\"retryCount\" value=\"@cfg:nop.rpc.proxy.client-retry-count|1\"/>\n" +
  "        <property name=\"allowedServiceNames\" value=\"@cfg:nop.rpc.proxy.allowed-service-names|\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopHttpRpcServiceInvoker\" class=\"io.nop.rpc.cluster.http.HttpRpcServiceInvoker\">\n" +
  "        <property name=\"interceptors\" ref=\"nopRpcServiceClientInterceptors\"/>\n" +
  "        <property name=\"defaultBaseUrl\" value=\"@cfg:nop.rpc.service-mesh.base-url|\"/>\n" +
  "        <property name=\"allowedServiceNames\" value=\"@cfg:nop.rpc.proxy.allowed-service-names|\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <alias name=\"nopClusterRpcServiceInvoker\" alias=\"nopRpcServiceInvoker\"\n" +
  "           feature:off=\"nop.rpc.service-mesh.enabled or nop.rpc.mock-all\"/>\n" +
  "\n" +
  "    <alias name=\"nopHttpRpcServiceInvoker\" alias=\"nopRpcServiceInvoker\"\n" +
  "           feature:on=\"nop.rpc.service-mesh.enabled and !nop.rpc.mock-all\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_50
let beans_text_50 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       x:extends=\"super\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopNamingService\"\n" +
  "          class=\"io.nop.rpc.cluster.MockDiscoveryClient\"/>\n" +
  "\n" +
  "    <bean id=\"testRpcClient\" parent=\"AbstractClusterRpcProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.rpc.cluster.ServiceA\">\n" +
  "        <property name=\"serviceName\" value=\"ServiceA\" />\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_51
let beans_text_51 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_52
let beans_text_52 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <!-- N5.2: Spring entry-point pattern provider externalized from FlowDetector's private\n" +
  "         inner class; collected by consumers via ioc:collect-beans by-type. -->\n" +
  "    <bean id=\"nopCodeSpringEntryPointPatternProvider\"\n" +
  "          class=\"io.nop.code.flow.SpringEntryPointPatternProvider\"\n" +
  "          ioc:default=\"true\" ioc:sort-order=\"100\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_53
let beans_text_53 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.code.lang.csharp.CSharpLanguageAdapter\"\n" +
  "          class=\"io.nop.code.lang.csharp.CSharpLanguageAdapter\"\n" +
  "          ioc:type=\"io.nop.code.core.analyzer.ILanguageAdapter\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_54
let beans_text_54 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.code.lang.go.GoLanguageAdapter\"\n" +
  "          class=\"io.nop.code.lang.go.GoLanguageAdapter\"\n" +
  "          ioc:type=\"io.nop.code.core.analyzer.ILanguageAdapter\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_55
let beans_text_55 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.code.lang.java.JavaLanguageAdapter\"\n" +
  "          class=\"io.nop.code.lang.java.JavaLanguageAdapter\"\n" +
  "          ioc:type=\"io.nop.code.core.analyzer.ILanguageAdapter\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_56
let beans_text_56 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.code.lang.python.PythonLanguageAdapter\"\n" +
  "          class=\"io.nop.code.lang.python.PythonLanguageAdapter\"\n" +
  "          ioc:type=\"io.nop.code.core.analyzer.ILanguageAdapter\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_57
let beans_text_57 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.code.lang.rust.RustLanguageAdapter\"\n" +
  "          class=\"io.nop.code.lang.rust.RustLanguageAdapter\"\n" +
  "          ioc:type=\"io.nop.code.core.analyzer.ILanguageAdapter\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_58
let beans_text_58 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.code.lang.typescript.TypeScriptLanguageAdapter\"\n" +
  "          class=\"io.nop.code.lang.typescript.TypeScriptLanguageAdapter\"\n" +
  "          ioc:type=\"io.nop.code.core.analyzer.ILanguageAdapter\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_59
let beans_text_59 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeIndexBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeIndex\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.code.biz.INopCodeIndexBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeIndex\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeGraphMetricBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeGraphMetric\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeGraphMetricBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeGraphMetric\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeShardLedgerBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeShardLedger\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeShardLedgerBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeShardLedger\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeSymbolAliasBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeSymbolAlias\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeSymbolAliasBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeSymbolAlias\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeFileBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeFile\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.code.biz.INopCodeFileBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeFile\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeDependencyBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeDependency\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeDependencyBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeDependency\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopResourceDependencyBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopResourceDependency\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopResourceDependencyBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopResourceDependency\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeSymbolBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeSymbol\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeSymbolBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeSymbol\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeUnresolvedRefBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeUnresolvedRef\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeUnresolvedRefBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeUnresolvedRef\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeUsageBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeUsage\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.code.biz.INopCodeUsageBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeUsage\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeCallBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeCall\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.code.biz.INopCodeCallBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeCall\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeInheritanceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeInheritance\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeInheritanceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeInheritance\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeAnnotationUsageBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeAnnotationUsage\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeAnnotationUsageBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeAnnotationUsage\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeDataFlowBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeDataFlow\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeDataFlowBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeDataFlow\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeFlowBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeFlow\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.code.biz.INopCodeFlowBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeFlow\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeSemanticEdgeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeSemanticEdge\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeSemanticEdgeBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeSemanticEdge\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.entity.NopCodeFlowMembershipBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCodeFlowMembership\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.code.biz.INopCodeFlowMembershipBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCodeFlowMembership\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_60
let beans_text_60 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_lang-java.beans.xml\"/>\n" +
  "    <import resource=\"_lang-typescript.beans.xml\"/>\n" +
  "    <import resource=\"_lang-python.beans.xml\"/>\n" +
  "    <import resource=\"_lang-go.beans.xml\"/>\n" +
  "    <import resource=\"_lang-csharp.beans.xml\"/>\n" +
  "    <import resource=\"_lang-rust.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.core.adapter.LanguageAdapterRegistry\"\n" +
  "          class=\"io.nop.code.core.adapter.LanguageAdapterRegistry\" ioc:default=\"true\"/>\n" +
  "    <bean id=\"io.nop.code.core.adapter.ModelAdapterRegistry\"\n" +
  "          class=\"io.nop.code.core.adapter.ModelAdapterRegistry\" ioc:default=\"true\"/>\n" +
  "    <bean id=\"io.nop.code.service.adapter.XMetaModelAdapter\"\n" +
  "          class=\"io.nop.code.service.adapter.XMetaModelAdapter\"/>\n" +
  "    <bean id=\"io.nop.code.service.adapter.XBizModelAdapter\"\n" +
  "          class=\"io.nop.code.service.adapter.XBizModelAdapter\"/>\n" +
  "    <bean id=\"io.nop.code.service.adapter.OrmModelAdapter\"\n" +
  "          class=\"io.nop.code.service.adapter.OrmModelAdapter\"/>\n" +
  "    <bean id=\"io.nop.code.service.adapter.ViewModelAdapter\"\n" +
  "          class=\"io.nop.code.service.adapter.ViewModelAdapter\"/>\n" +
  "    <bean id=\"io.nop.code.service.adapter.PageModelAdapter\"\n" +
  "          class=\"io.nop.code.service.adapter.PageModelAdapter\"/>\n" +
  "    <bean id=\"io.nop.code.service.adapter.FluxViewEdgeExtractor\"\n" +
  "          class=\"io.nop.code.service.adapter.FluxViewEdgeExtractor\"/>\n" +
  "    <bean id=\"io.nop.code.service.adapter.XlibRefEdgeExtractor\"\n" +
  "          class=\"io.nop.code.service.adapter.XlibRefEdgeExtractor\"/>\n" +
  "    <bean id=\"io.nop.code.service.adapter.ExprLiteralEdgeExtractor\"\n" +
  "          class=\"io.nop.code.service.adapter.ExprLiteralEdgeExtractor\"/>\n" +
  "    <bean id=\"io.nop.code.service.impl.ExternalAnalysisStoreImporter\"\n" +
  "          class=\"io.nop.code.service.impl.ExternalAnalysisStoreImporter\">\n" +
  "        <!-- WI5 测试环境修复（Plan 2645 交叉会话）：maxEdges 字段已有 @InjectValue\n" +
  "             注解但 XML bean 装配仍按名自动装配 int 属性导致容器启动失败——显式\n" +
  "             property 与注解缺省值一致，双保险（跨会话协作修复，详见 12-20 日志） -->\n" +
  "        <property name=\"maxEdges\" value=\"1000000\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"io.nop.code.service.impl.CodeIndexService\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.code.service.impl.CodeIndexService\"/>\n" +
  "    <!-- WI3 资源依赖图查询面（纯查询 BizModel 无 xbiz；_service.beans.xml 为 codegen 产物不可手放） -->\n" +
  "    <bean id=\"io.nop.code.service.graph.NopCodeResourceGraphBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "    <bean id=\"io.nop.code.service.impl.ResourceDependencyIndexService\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.code.service.impl.ResourceDependencyIndexService\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.flow.FlowDetector\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.code.flow.FlowDetector\">\n" +
  "        <property name=\"patternProviders\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.code.flow.IEntryPointPatternProvider\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.flow.DeadCodeDetector\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.code.flow.DeadCodeDetector\">\n" +
  "        <property name=\"patternProviders\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.code.flow.IEntryPointPatternProvider\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.flow.ChangeAnalyzer\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.code.flow.ChangeAnalyzer\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.code.service.impl.graph.CodeIndexExporter\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.code.service.impl.graph.CodeIndexExporter\"/>\n" +
  "\n" +
  "    <!-- observability-analysis-fusion WI5（Plan 2644）：死面动态实证查询面\n" +
  "         （@BizModel(\"DevDeadSurface\")，admin；经 by-annotation collect 进入\n" +
  "         biz 对象管理器）。store 惰性解析（runtime → override 目录）。 -->\n" +
  "    <bean id=\"nopDeadSurfaceBizModel\" class=\"io.nop.code.service.reconcile.DeadSurfaceBizModel\"\n" +
  "          ioc:default=\"true\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_61
let beans_text_61 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- N4.3（plan nop-code/24）测试嵌入 bean：确定性 StubTestTextEmbedding。\n" +
  "         经 aaa- 前缀 autoconfig 文件（见同目录 aaa-test-text-embedding.beans）注册，\n" +
  "         前缀仅为可读性约定——bean 定义全量合并后由 buildAll 统一构建，\n" +
  "         by-type 注入解析与 autoconfig 文件收集顺序无关。\n" +
  "         primary=\"true\"（WS4 2026-09-30）：nop-ai-rag 的 autoconfig 无条件装载\n" +
  "         rag-defaults.beans.xml（含同为 ioc:default 的 nopAiTextEmbedding），\n" +
  "         两个 ITextEmbedding 候选并存时 by-type 属性注入（nopSearchEngine.textEmbedding）\n" +
  "         抛 multiple-bean-with-type-when-for-prop，容器启动失败。测试 stub 依 N4.3\n" +
  "         语义必须确定性胜出，故标记 primary（仅测试 classpath 生效，不影响生产装配）。 -->\n" +
  "    <bean id=\"nopTestTextEmbedding\" class=\"io.nop.code.service.StubTestTextEmbedding\" ioc:default=\"true\"\n" +
  "          ioc:type=\"io.nop.search.api.ITextEmbedding\" primary=\"true\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_62
let beans_text_62 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- WI12 (plan 2304): the nop-code-web test classpath has no\n" +
  "         nopRawHttpClient implementation, so the conditional default bean\n" +
  "         nopHttpClient (on-bean nopRawHttpClient) never activates and the\n" +
  "         auto-assembled ai-defaults graph fails at startup when building\n" +
  "         nopChatService.httpClient (not-find-bean-with-type IHttpClient).\n" +
  "         Register a test stub that satisfies the by-type injection; it fails\n" +
  "         loudly if any test path actually issues HTTP (page validation never\n" +
  "         does). -->\n" +
  "    <bean id=\"testStubHttpClient\" class=\"io.nop.code.web.mock.StubHttpClient\"\n" +
  "          ioc:type=\"io.nop.http.api.client.IHttpClient\" primary=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_63
let beans_text_63 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<beans xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/beans.xdef\">\n" +
  "    <!-- 端到端链路 1（rule 22）：经 CoreInitialization → IocCoreInitializer 真实入口的\n" +
  "         concurrent-start 失败传导 fixture（经 nop.ioc.app-beans-files 注入 app 容器）。 -->\n" +
  "    <bean id=\"okBean\" class=\"test.io.entropy.beans.TestStartOkBean\" destroy-method=\"destroyMe\"/>\n" +
  "    <bean id=\"failInitBean\" class=\"test.io.entropy.beans.TestStartFailInitBean\" init-method=\"initMe\"\n" +
  "          depends-on=\"okBean\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_64
let beans_text_64 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "  宿主容器命令 bean fixture（/main/beans 的 app-*.beans.xml 由 AppBeanContainerLoader 装入\n" +
  "  全局容器）：注册 nopPluginCommand_host（宿主回退分支可观测）与 nopPluginCommand_default\n" +
  "  （default bean 兜底分支可观测）。\n" +
  "-->\n" +
  "<beans xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/beans.xdef\">\n" +
  "    <bean id=\"nopPluginCommand_host\" class=\"io.nop.plugin.test.HostCommand\"/>\n" +
  "    <bean id=\"nopPluginCommand_default\" class=\"io.nop.plugin.test.HostDefaultCommand\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_65
let beans_text_65 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "  宿主容器命令 bean fixture（/main/beans 由 AppBeanContainerLoader 装入全局容器）：\n" +
  "  仅注册 nopPluginCommand_host（宿主回退分支可观测）；故意不注册 nopPluginCommand_default——\n" +
  "  本 JVM 保留\"回退链终点 miss → getBean 显式抛异常\"分支的可观测性。\n" +
  "-->\n" +
  "<beans xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/beans.xdef\">\n" +
  "    <bean id=\"nopPluginCommand_host\" class=\"io.nop.plugin.support.TestHostCommand\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_66
let beans_text_66 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/beans.xdef\">\n" +
  "    <bean id=\"nopPluginCommand_hello\" class=\"io.nop.plugin.support.TestHelloCommand\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_67
let beans_text_67 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_68
let beans_text_68 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "    W10-impl 外部 KMS 集成装配（HashiCorp Vault KV v2 参照实现）。\n" +
  "\n" +
  "    装载路径（Phase 1 Decision）：本文件放置于共享模块命名空间 /nop/credential/beans/\n" +
  "    且带 app- 前缀，经 AppBeanContainerLoader 按模块自动装载（isAppBeans 规则），\n" +
  "    不依赖 import 或 autoconfig 注册。VFS 跨 jar 合并 /nop/credential/ 目录，\n" +
  "    模块标记 _module 由 nop-credential-dao 提供。\n" +
  "\n" +
  "    装配语义（同名 bean 覆盖 + 配置门控，设计 §4.3）：\n" +
  "    - 本 bean 复用缺省 bean id nopCredentialKeyProvider（不新增第二个\n" +
  "      ICredentialKeyProvider 独立 bean id），未设 ioc:default —— 是条件硬覆盖。\n" +
  "    - ioc:condition <if-property name=\"nop.credential.key-provider\" value=\"vault\"/>\n" +
  "      精确匹配门控：仅当配置指向 vault 时注册；未配置/local 时不注册。\n" +
  "    - 注册时：credential-defaults.beans.xml 中 \u{24}DEFAULT\u{24}nopCredentialKeyProvider 的\n" +
  "      missing-bean(nopCredentialKeyProvider) 条件不满足 → 缺省 bean 被排除，\n" +
  "      Vault 实现生效；未注册时：缺省 bean 兜底装配 DefaultCredentialKeyProvider\n" +
  "      （其 @PostConstruct 守卫保证 key-provider 非 local 时启动失败，\n" +
  "      堵死\"配置了 KMS 实际跑 local\"的假安全）。\n" +
  "    - 未引入本模块的部署零感知：local 缺省路径与一期完全一致。\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopCredentialKeyProvider\" class=\"io.nop.credential.kms.vault.VaultCredentialKeyProvider\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.credential.key-provider\" value=\"vault\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_69
let beans_text_69 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.credential.service.entity.NopCredentialBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCredential\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.credential.biz.INopCredentialBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCredential\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.credential.service.entity.NopCredentialOauthStateBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCredentialOauthState\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.credential.biz.INopCredentialOauthStateBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCredentialOauthState\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.credential.service.entity.NopCredentialUsageBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCredentialUsage\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.credential.biz.INopCredentialUsageBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCredentialUsage\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.credential.service.entity.NopCredentialAuthBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopCredentialAuth\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.credential.biz.INopCredentialAuthBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopCredentialAuth\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_70
let beans_text_70 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <!-- 凭证库默认装配：DefaultCredentialKeyProvider / CredentialCipher /\n" +
  "         DefaultCredentialTypeRegistry / CredentialProviderImpl（消费者 SPI） -->\n" +
  "    <import resource=\"credential-defaults.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_71
let beans_text_71 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!--\n" +
  "        凭证库默认 bean 装配。@InjectValue/@Inject 注解由 NopIoC 自动处理：\n" +
  "        - NopCredentialKeyProvider 通过 @InjectValue 注入 nop.credential.master-keys，\n" +
  "          @PostConstruct 加载主密钥（fail-closed：配置缺失或非法时启动失败）。\n" +
  "        - NopCredentialCipher 通过 @Inject 注入 ICredentialKeyProvider（字段为 protected）。\n" +
  "    -->\n" +
  "    <bean id=\"nopCredentialKeyProvider\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.credential.crypto.DefaultCredentialKeyProvider\"/>\n" +
  "\n" +
  "    <bean id=\"nopCredentialCipher\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.credential.crypto.CredentialCipher\"/>\n" +
  "\n" +
  "    <!--\n" +
  "        凭证类型注册表。@PostConstruct 时枚举 _vfs/nop/credential/types/ 下的 *.credential-type.xml，\n" +
  "        经 ResourceComponentManager 加载（xdef 校验）并缓存。\n" +
  "    -->\n" +
  "    <bean id=\"nopCredentialTypeRegistry\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.credential.service.registry.DefaultCredentialTypeRegistry\"/>\n" +
  "\n" +
  "    <!--\n" +
  "        凭证消费者 SPI 实现（平台唯一解密点）。注入 IDaoProvider、NopCredentialCipher、ICredentialTypeRegistry。\n" +
  "        字段为 protected 以兼容 NopIoC 字段注入。\n" +
  "    -->\n" +
  "    <bean id=\"nopCredentialProvider\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.credential.service.CredentialProviderImpl\"/>\n" +
  "\n" +
  "    <!--\n" +
  "        W16-impl SPI 增量裁定 2：迁移支持 SPI 实现（按名反查 / 按 consumerRef 反查 / 创建凭证）。\n" +
  "        创建路径委托 NopCredentialBizModel.saveCredential（加密 + scope=system + 分级审计单点），\n" +
  "        消费方（nop-metadata 批量迁移等）经 nop-credential-api 以 api-only 依赖边访问。\n" +
  "    -->\n" +
  "    <bean id=\"nopCredentialMigrationSupport\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.credential.service.CredentialMigrationSupportImpl\"/>\n" +
  "\n" +
  "    <!-- ==================== W9 OAuth 流程引擎 ==================== -->\n" +
  "    <!--\n" +
  "        令牌端点协议客户端。依赖 IHttpClient（nop-http-api 条件 bean nopHttpClient，\n" +
  "        部署时需引入 raw client 实现模块如 nop-http-client-jdk）。\n" +
  "    -->\n" +
  "    <bean id=\"nopCredentialOAuthTokenClient\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.credential.service.oauth.OAuthTokenClient\"/>\n" +
  "\n" +
  "    <!--\n" +
  "        state 绑定 DB 存储（新 ORM 实体 nop_credential_oauth_state，一次性消费 + TTL + 惰性清理）。\n" +
  "    -->\n" +
  "    <bean id=\"nopCredentialOauthStateStore\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.credential.service.oauth.NopCredentialOauthStateStore\"/>\n" +
  "\n" +
  "    <!--\n" +
  "        OAuth 流程引擎（发起/回调/token 回写）。唯一解密点不变式：clientSecret 读取与 token\n" +
  "        回写经 nopCredentialProvider 引擎内部通道。\n" +
  "    -->\n" +
  "    <bean id=\"nopCredentialOAuthFlowService\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.credential.service.oauth.OAuthFlowService\"/>\n" +
  "\n" +
  "    <!--\n" +
  "        OAuth API 面（Api 型 BizModel，先例 auth-service.beans.xml 的 LoginApiBizModel——\n" +
  "        无聚合根 xmeta，经 REST /r/{operationName} 与 GraphQL 可达）。NopIoC 无注解扫描，\n" +
  "        必须显式注册；放在本手写 beans 文件（非 codegen 产物 _service.beans.xml，后者只\n" +
  "        按 ORM 实体生成且再生成时会覆盖手改）。\n" +
  "    -->\n" +
  "    <bean id=\"io.nop.credential.service.oauth.CredentialOAuthApiBizModel\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_72
let beans_text_72 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_73
let beans_text_73 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_74
let beans_text_74 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavDashboardBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavDashboard\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavDashboardBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavDashboard\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavExportTaskBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavExportTask\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavExportTaskBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavExportTask\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavScreenBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavScreen\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavScreenBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavScreen\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavChatSessionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavChatSession\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavChatSessionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavChatSession\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavPanelBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavPanel\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavPanelBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavPanel\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavDashboardTabBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavDashboardTab\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavDashboardTabBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavDashboardTab\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavDatasetRefBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavDatasetRef\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavDatasetRefBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavDatasetRef\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavDashboardSnapshotBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavDashboardSnapshot\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavDashboardSnapshotBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavDashboardSnapshot\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavFilterStateBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavFilterState\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavFilterStateBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavFilterState\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavDashboardShareBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavDashboardShare\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavDashboardShareBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavDashboardShare\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavReportTaskBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavReportTask\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavReportTaskBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavReportTask\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavScreenWidgetBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavScreenWidget\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavScreenWidgetBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavScreenWidget\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavScreenSnapshotBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavScreenSnapshot\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavScreenSnapshotBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavScreenSnapshot\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavChatMessageBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavChatMessage\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavChatMessageBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavChatMessage\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavAlertRuleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavAlertRule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavAlertRuleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavAlertRule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavReportDeliveryBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavReportDelivery\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavReportDeliveryBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavReportDelivery\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.datav.service.entity.NopDatavAlertStateBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDatavAlertState\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.datav.biz.INopDatavAlertStateBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDatavAlertState\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_75
let beans_text_75 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <!-- 分享访问两级限流 guard（plan 2026-08-15-0004-2）：固定窗口计数 + 密码锁定状态机（R6），\n" +
  "         LocalCache 容量上界（R2，max-keys 配置），时钟 seam（setClock，测试 fake 时钟推进窗口）。\n" +
  "         被 NopDatavDashboardShareBizModel 注入（getSharedDashboard 访问路径接线）。 -->\n" +
  "    <bean id=\"nopDatavShareAccessGuard\"\n" +
  "          class=\"io.nop.datav.service.share.NopDatavShareAccessGuard\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 引入 nop-file-dao beans：注册 nopFileStore（DaoResourceFileStore，ioc:default=true），\n" +
  "         供 D3-3 数据导出文件落盘（IFileStore）与下载（IFileRecord）使用。 -->\n" +
  "    <import resource=\"/nop/file/beans/app-file-dao.beans.xml\"/>\n" +
  "\n" +
  "    <!-- D3-3 导出任务重启清理：非 lazy，IoC 启动后触发 @PostConstruct 扫描中断任务转 failed。\n" +
  "         供 NopDatavExportTaskBizModel 注入，且在每次发起导出前幂等调用一次。 -->\n" +
  "    <bean id=\"nopDatavExportTaskRecovery\" class=\"io.nop.datav.service.export.NopDatavExportTaskRecovery\"/>\n" +
  "\n" +
  "    <!-- ==================== D5-1 定时报告 ==================== -->\n" +
  "\n" +
  "    <!-- 定时报告通知发送器（普通 bean）：渲染 NopSysNoticeTemplate → IEmailSender.sendEmail 带附件送达。\n" +
  "         IEmailSender 经 @Nullable 注入（宿主未提供 IEmailSender 实现时为 null，\n" +
  "         邮件渠道显式失败 ERR_DATAV_REPORT_SENDER_NOT_CONFIGURED，非静默跳过）。 -->\n" +
  "    <bean id=\"nopDatavNotificationSender\" class=\"io.nop.datav.service.report.NotificationSender\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 定时报告交付执行器（普通 bean）：异步取数（PanelDataExporter.exportDashboard）+ 文件落盘\n" +
  "         （IFileStore.saveFile）+ 通知送达（NotificationSender）+ 更新交付记录。\n" +
  "         镜像 NopDatavExportTaskBizModel.submitExecution 的 GlobalExecutors + runInNewSession 模式。 -->\n" +
  "    <bean id=\"nopDatavReportDeliveryExecutor\" class=\"io.nop.datav.service.report.ReportDeliveryExecutor\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 定时报告 cron 调度器（普通 IoC bean 非 BizModel，镜像 MetaQualityCheckpointScheduler）。\n" +
  "         启动 scanner 全量注册 ENABLED 报告任务的 cron job + 运行时增量（save/enable/disable/delete 调用）。\n" +
  "         IJobScheduler 经 @Inject @Nullable 注入：宿主未注册调度器时为 null，scanner 跳过（不抛崩），\n" +
  "         手动 triggerReportNow 仍可用。 -->\n" +
  "    <bean id=\"nopDatavReportScheduler\"\n" +
  "          class=\"io.nop.datav.service.report.NopDatavReportScheduler\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 定时报告交付记录重启清理（独立 bean，职责分离，镜像 NopDatavExportTaskRecovery）：\n" +
  "         IoC 启动后触发 @PostConstruct 扫描 stale running 交付记录转 failed。\n" +
  "         NopDatavReportScheduler.init 只负责重注册 cron job，不混入 stale 清理。 -->\n" +
  "    <bean id=\"nopDatavReportDeliveryRecovery\"\n" +
  "          class=\"io.nop.datav.service.report.NopDatavReportDeliveryRecovery\"/>\n" +
  "\n" +
  "    <!-- stuck-task 周期恢复扫描器（普通 IoC bean）：@PostConstruct 注册固定间隔 job（默认 10 min），\n" +
  "         委托两类 recovery 的带阈值 scanStuck(timeoutMinutes)（交付按 startTime、导出按 createTime）。\n" +
  "         关闭仅进程重启才能清理 stuck 非终态记录的 gap（worker 线程因 JVM Error 死亡场景）。\n" +
  "         IJobScheduler 经 @Inject @Nullable 注入：宿主未注册调度器时 INFO 跳过（不抛崩）。\n" +
  "         配置：nop.datav.stuck-scan.enabled / interval-minutes / timeout-minutes（NopDatavConfigs）。\n" +
  "         重启 @PostConstruct 全量恢复路径（两个 recovery bean 的 init）不受影响。 -->\n" +
  "    <bean id=\"nopDatavStuckTaskScanner\"\n" +
  "          class=\"io.nop.datav.service.recovery.NopDatavStuckTaskScanner\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- ==================== D5-2 轻量告警 ==================== -->\n" +
  "\n" +
  "    <!-- 告警评估器（普通 bean）：取数（PanelDataBinder）→ 聚合（AlertAggregator）→ 比较\n" +
  "         （AlertThresholdComparator）→ 状态机转换 + rearm 判定 → 通知（NotificationSender.sendAlert）\n" +
  "         → 更新 NopDatavAlertState。PanelDataBinder 非 bean，本评估器注入 IDaoProvider+IJdbcTemplate\n" +
  "         后 new PanelDataBinder(...) 构造（与 NopDatavPanelBizModel:47 同模式）。 -->\n" +
  "    <!-- datav 域本地默认锁（合并修订 2026-11-13）：容器内多个 IResourceLockManager 候选\n" +
  "         （nopSysDaoResourceLockManager/nopAuthSessionFlushLockManager）时 by-type 歧义\n" +
  "         fail-fast；且 datav-web 等子容器不含 auth beans——本地定义保证引用恒存在。\n" +
  "         ioc:default 允许部署方以分布式实现覆盖。 -->\n" +
  "    <bean id=\"nopDatavResourceLockManager\" class=\"io.nop.commons.concurrent.lock.impl.LocalResourceLockManager\" ioc:default=\"true\"/>\n" +
  "    <bean id=\"nopDatavAlertEvaluator\" class=\"io.nop.datav.service.alert.AlertEvaluator\" ioc:default=\"true\">\n" +
  "        <property name=\"resourceLockManager\">\n" +
  "            <ref bean=\"nopDatavResourceLockManager\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 告警 cron 调度器（普通 IoC bean 非 BizModel，与 NopDatavReportScheduler 同模式）。\n" +
  "         启动 scanner 全量注册 ENABLED 告警规则的 cron job + 运行时增量（save/enable/disable/delete 调用）。\n" +
  "         IJobScheduler 经 @Inject @Nullable 注入：宿主未注册调度器时为 null，scanner 跳过（不抛崩），\n" +
  "         手动 evaluateAlertNow 仍可用。调度器分离裁定见 schedule-report-design.md §20。 -->\n" +
  "    <bean id=\"nopDatavAlertScheduler\"\n" +
  "          class=\"io.nop.datav.service.alert.NopDatavAlertScheduler\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- ==================== D6-1 ChatBI ==================== -->\n" +
  "\n" +
  "    <!-- ChatBI 数据集查询工具 executor（3 个）。被 nopToolExecutorProvider（nop-ai-toolkit 的\n" +
  "         ai-toolkit-defaults.beans.xml 提供）的 <ioc:collect-beans by-type=\"...IToolExecutor\"/> 自动收集。\n" +
  "         工具定义位于 _vfs/nop/ai/tools/*.tool.xml，IToolManager.listTools() 从此目录发现。 -->\n" +
  "    <bean id=\"ai-tools:datav-list-datasets\"\n" +
  "          class=\"io.nop.datav.service.chatbi.DatavListDatasetsExecutor\" ioc:default=\"true\"/>\n" +
  "    <bean id=\"ai-tools:datav-describe-dataset\"\n" +
  "          class=\"io.nop.datav.service.chatbi.DatavDescribeDatasetExecutor\" ioc:default=\"true\"/>\n" +
  "    <bean id=\"ai-tools:datav-query-dataset\"\n" +
  "          class=\"io.nop.datav.service.chatbi.DatavQueryDatasetExecutor\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- D6-1b ChatBI 看板生成工具 executor。被 nopToolExecutorProvider 的\n" +
  "         <ioc:collect-beans by-type=\"...IToolExecutor\"/> 自动收集。\n" +
  "         注入 IOrmTemplate 用于多表事务性创建（裁定 O）。工具定义位于\n" +
  "         _vfs/nop/ai/tools/datav-generate-dashboard.tool.xml。 -->\n" +
  "    <bean id=\"ai-tools:datav-generate-dashboard\"\n" +
  "          class=\"io.nop.datav.service.chatbi.DatavGenerateDashboardExecutor\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- D6-2 ChatBI 大屏生成工具 executors。被 nopToolExecutorProvider 的\n" +
  "         <ioc:collect-beans by-type=\"...IToolExecutor\"/> 自动收集。\n" +
  "         组件发现工具（裁定 O：独立 executor，不经 BizModel，直接读 PanelComponentRegistry）。\n" +
  "         大屏创作工具（注入 IOrmTemplate 用于 Screen+ScreenWidget 事务性创建，裁定 O）。\n" +
  "         工具定义位于 _vfs/nop/ai/tools/datav-list-component-types.tool.xml +\n" +
  "         datav-generate-screen.tool.xml。 -->\n" +
  "    <bean id=\"ai-tools:datav-list-component-types\"\n" +
  "          class=\"io.nop.datav.service.chatbi.DatavListComponentTypesExecutor\" ioc:default=\"true\"/>\n" +
  "    <bean id=\"ai-tools:datav-generate-screen\"\n" +
  "          class=\"io.nop.datav.service.chatbi.DatavGenerateScreenExecutor\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- ChatBI BizModel（@BizModel，经 GraphQL 暴露 chatToQuery action）。\n" +
  "          @Nullable 注入 IChatService/IToolManager（nop-ai 缺席时 action 显式抛 ERR_DATAV_CHATBI_AI_NOT_AVAILABLE）。\n" +
  "          ioc:default=true 保证宿主未自定义时本实现生效。 -->\n" +
  "    <bean id=\"nopDatavChatBiBizModel\"\n" +
  "          class=\"io.nop.datav.service.entity.NopDatavChatBiBizModel\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- ChatBI 多轮会话管理器（D6-1 follow-up，裁定 S1–S4）：会话 CRUD + 历史注入上下文构造 + 归属校验，\n" +
  "          经真实持久层（IDaoProvider）。被 NopDatavChatBiBizModel 注入（会话模式 chatToQuery + 4 个管理 action）。 -->\n" +
  "    <bean id=\"nopDatavChatBiSessionManager\"\n" +
  "          class=\"io.nop.datav.service.chatbi.ChatBiSessionManager\" ioc:default=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_76
let beans_text_76 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\">\n" +
  "\n" +
  "    <!-- Mock IEmailSender for D5-1 report notification tests (records sendEmail calls).\n" +
  "         primary=true overrides any default IEmailSender impl. -->\n" +
  "    <bean id=\"testMockEmailSender\" class=\"io.nop.datav.service.mock.MockEmailSender\"\n" +
  "          ioc:type=\"io.nop.integration.api.email.IEmailSender\" primary=\"true\"/>\n" +
  "\n" +
  "    <!-- Mock IChannelMessageService for IM channel notification tests (records sendToUser calls).\n" +
  "         primary=true overrides any default IChannelMessageService impl.\n" +
  "         可编程返回 SENT/NO_BINDING/抛异常，供报告交付与告警 IM 渠道端到端测试断言。 -->\n" +
  "    <bean id=\"testMockChannelMessageService\" class=\"io.nop.datav.service.mock.MockChannelMessageService\"\n" +
  "          ioc:type=\"io.nop.integration.api.channel.IChannelMessageService\" primary=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_77
let beans_text_77 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- Test beans override for nop-datav auth integration tests.\n" +
  "     Imports the original nop-datav-service beans and overrides nopSequenceGenerator\n" +
  "     back to UuidSequenceGenerator (nop-sys-dao's SysSequenceGenerator queries\n" +
  "     NOP_SYS_SEQUENCE table which doesn't exist during test setup). -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <import resource=\"/nop/datav/beans/app-service.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopSequenceGenerator\" class=\"io.nop.dao.seq.UuidSequenceGenerator\" ioc:default=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_78
let beans_text_78 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_79
let beans_text_79 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"app.demo.service.entity.VoyageBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_Voyage\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"app.demo.biz.IVoyageBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"Voyage\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"app.demo.service.entity.LocationBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_Location\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"app.demo.biz.ILocationBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"Location\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"app.demo.service.entity.CargoBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_Cargo\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"app.demo.biz.ICargoBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"Cargo\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"app.demo.service.entity.CarrierMovementBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_CarrierMovement\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"app.demo.biz.ICarrierMovementBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"CarrierMovement\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"app.demo.service.entity.HandlingEventBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_HandlingEvent\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"app.demo.biz.IHandlingEventBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"HandlingEvent\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"app.demo.service.entity.LegBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_Leg\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"app.demo.biz.ILegBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"Leg\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_80
let beans_text_80 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_81
let beans_text_81 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\"\n" +
  "       x:extends=\"super\">\n" +
  "\n" +
  "<!--    <bean id=\"io.nop.auth.service.biz.LoginApiBizModel\" class=\"io.nop.auth.service.biz.LoginApiBizModelEx\" />-->\n" +
  "\n" +
  "    <bean id=\"io.nop.demo.biz.LoginApiBizModelDelta\" ioc:type=\"@bean:id\" />\n" +
  "</beans>"

///|
///文本常量 beans_text_82
let beans_text_82 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\"\n" +
  "       xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"demo.orm.test.database.system.concepts.exercises.mapper.Chapter3Mapper\"\n" +
  "          class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"demo.orm.test.database.system.concepts.exercises.mapper.Chapter4Mapper\"\n" +
  "          class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"demo.orm.test.database.system.concepts.exercises.mapper.Chapter5Mapper\"\n" +
  "          class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_83
let beans_text_83 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"io.nop.demo.biz.DemoBizModel\" ioc:default=\"true\" ioc:type=\"@bean:id\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"sendEmailInterceptor\" class=\"io.nop.demo.interceptors.SendEmailInterceptor\">\n" +
  "        <ioc:pointcut annotations=\"io.nop.demo.annotations.SendEmail\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopPluginCommand_default\" class=\"io.nop.demo.plugin.DemoPluginCommand\"/>\n" +
  "\n" +
  "    <bean id=\"localGraphQLApi\" parent=\"AbstractHttpRpcProxyFactoryBean\">\n" +
  "        <property name=\"serviceName\" value=\"nop-graphql\"/>\n" +
  "        <property name=\"serviceClass\" value=\"io.nop.api.core.graphql.GraphQLApi\" />\n" +
  "        <property name=\"baseUrl\" value=\"http://localhost:8080\" />\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_84
let beans_text_84 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "\n" +
  "    <bean id=\"testEchoService\" parent=\"AbstractRpcProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.rpc.client.EchoService\">\n" +
  "        <property name=\"serviceName\" value=\"rpc-demo-producer\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"testGraphQLRpc\" parent=\"AbstractRpcProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.rpc.client.TestRpc\">\n" +
  "        <property name=\"serviceName\" value=\"rpc-demo-consumer\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"testRpcBizModel\" class=\"io.nop.rpc.client.TestRpcBizModel\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_85
let beans_text_85 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"HelloBizModel\" class=\"io.nop.spring.demo.HelloBizModel\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_86
let beans_text_86 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       x:extends=\"super\">\n" +
  "\n" +
  "    <bean id=\"sysUserMapper\">\n" +
  "        <property name=\"mapperTypeEx\" value=\"io.nop.demo.spring.SysUserMapperEx\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_87
let beans_text_87 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "\n" +
  "    <bean id=\"sysUserMapper\" parent=\"nopBaseMapper\">\n" +
  "        <property name=\"mapperInterface\" value=\"io.nop.demo.spring.SysUserMapper\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_88
let beans_text_88 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"DemoServiceBizModel\" class=\"io.nop.demo.gateway.service.DemoServiceBizModel\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_89
let beans_text_89 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- plan 2671 WI3 Phase 3 deployment：/v1/models 路由的错误映射扩展点挂接\n" +
  "         （bean 命名约定 nopGatewayErrorResponseMapper_<routeId>），使 auth 401 等路由\n" +
  "         失败也走 OpenAI error wire（与 /v1/chat/completions 路由同形态）。 -->\n" +
  "    <bean id=\"nopGatewayErrorResponseMapper_openai-models\"\n" +
  "          class=\"io.nop.ai.gateway.error.OpenAiGatewayErrorResponseMapper\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_90
let beans_text_90 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- /v1/models 错误映射已由 wi3-g2.beans.xml 注册（2671 先例），此处不重复。 -->\n" +
  "    <bean id=\"wi4E3UserPrincipalLogInterceptor\"\n" +
  "          class=\"io.nop.spring.gateway.e3.UserPrincipalLogInterceptor\"\n" +
  "          ioc:type=\"io.nop.gateway.core.interceptor.IGatewayInterceptor\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_91
let beans_text_91 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!-- plan 2674 WI6 Phase 1 Decision D3（观察项⑦部署面裁定，不修产品缺省值）：\n" +
  "         ai-gateway-defaults.beans.xml 的 nopFailoverCircuitBreaker 用 ThresholdBreaker\n" +
  "         无参构造（缺省 failureThreshold=3 / cooldownMs=60s / probeTimeoutMs=90s），\n" +
  "         单次上游失败序列即 OPEN 整池，直接威胁 E-2.5/E-2.6 多后端实测设计。\n" +
  "         部署面覆盖：constructor-args 注入实测形态阈值——\n" +
  "           failureThreshold=100000（实测矩阵期间不因故障注入 OPEN 整池），\n" +
  "           cooldownMs=5000（若 OPEN 也快速进 HALF_OPEN probe 自愈），\n" +
  "           probeTimeoutMs=90000（缺省不变）。\n" +
  "         产品缺省值不改；重启网关进程仍为兜底纪律（D4）。\n" +
  "         运行时验证：网关启动日志 nop.bean.override:id=nopFailoverCircuitBreaker。 -->\n" +
  "    <bean id=\"nopFailoverCircuitBreaker\"\n" +
  "          class=\"io.nop.ai.core.reliability.ThresholdBreaker\"\n" +
  "          ioc:allow-override=\"true\">\n" +
  "        <constructor-arg index=\"0\">\n" +
  "            <value>100000</value>\n" +
  "        </constructor-arg>\n" +
  "        <constructor-arg index=\"1\">\n" +
  "            <value>5000</value>\n" +
  "        </constructor-arg>\n" +
  "        <constructor-arg index=\"2\">\n" +
  "            <value>90000</value>\n" +
  "        </constructor-arg>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2674 WI6：deployment-only 证据拦截器（wi4-e3 先例形态）——把 failover\n" +
  "         sinkCandidate 下沉的候选事实（accountKey 尾 4 位/baseUrl 覆盖/attempt）落日志。\n" +
  "         挂载于 app.gateway.xml 拦截器链 failover 之后。 -->\n" +
  "    <bean id=\"wi6CandidateLogInterceptor\"\n" +
  "          class=\"io.nop.spring.gateway.wi6.Wi6CandidateLogInterceptor\"\n" +
  "          ioc:type=\"io.nop.gateway.core.interceptor.IGatewayInterceptor\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_92
let beans_text_92 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopActionAuthChecker\" class=\"io.nop.demo.spring.security.SpringActionAuthChecker\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"demoBizModel\" class=\"io.nop.demo.spring.biz.DemoBizModel\" />\n" +
  "</beans>"

///|
///文本常量 beans_text_93
let beans_text_93 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"DemoBizModel\" class=\"io.nop.demo.biz.DemoBizModel\"/>\n" +
  "\n" +
  "    <bean id=\"DemoEntityBizModel\" class=\"io.nop.demo.biz.DemoEntityBizModel\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.demo.biz.DemoMapper\" class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_94
let beans_text_94 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "    <!--\n" +
  "      Actuator beans come in two kinds: the shared runtime bean and one bean per\n" +
  "      endpoint. The runtime bean is gated by the module switch\n" +
  "      (nop.actuator.enabled); every endpoint bean is additionally gated by its own\n" +
  "      endpoint switch and depends on the runtime bean. Missing configuration means\n" +
  "      disabled. Endpoint beans are registered by each endpoint implementation with\n" +
  "      an on-bean condition on this runtime plus its own if-property condition.\n" +
  "    -->\n" +
  "    <bean id=\"nopActuatorRuntime\" class=\"io.nop.actuator.support.ActuatorRuntime\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.actuator.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActuatorCapabilitiesEndpoint\"\n" +
  "          class=\"io.nop.actuator.endpoint.NopActuatorCapabilitiesEndpoint\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopActuatorRuntime</on-bean>\n" +
  "            <if-property name=\"nop.actuator.endpoint.capabilities.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopActuatorRuntime\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActuatorModelsEndpoint\" class=\"io.nop.actuator.endpoint.NopActuatorModelsEndpoint\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopActuatorRuntime</on-bean>\n" +
  "            <if-property name=\"nop.actuator.endpoint.models.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopActuatorRuntime\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActuatorModelEndpoint\" class=\"io.nop.actuator.endpoint.NopActuatorModelEndpoint\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopActuatorRuntime</on-bean>\n" +
  "            <if-property name=\"nop.actuator.endpoint.model.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopActuatorRuntime\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActuatorBeansEndpoint\" class=\"io.nop.actuator.endpoint.NopActuatorBeansEndpoint\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopActuatorRuntime</on-bean>\n" +
  "            <if-property name=\"nop.actuator.endpoint.beans.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopActuatorRuntime\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActuatorConfigEndpoint\" class=\"io.nop.actuator.endpoint.NopActuatorConfigEndpoint\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopActuatorRuntime</on-bean>\n" +
  "            <if-property name=\"nop.actuator.endpoint.config.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopActuatorRuntime\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActuatorGraphQLSchemaEndpoint\"\n" +
  "          class=\"io.nop.actuator.endpoint.NopActuatorGraphQLSchemaEndpoint\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopActuatorRuntime</on-bean>\n" +
  "            <if-property name=\"nop.actuator.endpoint.graphql-schema.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopActuatorRuntime\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActuatorGraphQLOperationsEndpoint\"\n" +
  "          class=\"io.nop.actuator.endpoint.NopActuatorGraphQLOperationsEndpoint\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopActuatorRuntime</on-bean>\n" +
  "            <if-property name=\"nop.actuator.endpoint.graphql-operations.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopActuatorRuntime\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopActuatorVfsEndpoint\" class=\"io.nop.actuator.endpoint.NopActuatorVfsEndpoint\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopActuatorRuntime</on-bean>\n" +
  "            <if-property name=\"nop.actuator.endpoint.vfs.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopActuatorRuntime\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_95
let beans_text_95 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "    <!-- Test-scope fixtures only: a fake authorization checker and redaction fixtures. Real endpoints\n" +
  "         live in the production beans file; this file defines no endpoint bean. -->\n" +
  "    <bean id=\"testActionAuthChecker\" class=\"io.nop.actuator.TestActionAuthChecker\"/>\n" +
  "\n" +
  "    <!-- Redaction fixtures: a secret-named property, a constructor-arg literal and a @cfg: placeholder. -->\n" +
  "    <bean id=\"testSecretUser\" class=\"io.nop.auth.core.login.UserContextImpl\">\n" +
  "        <property name=\"accessToken\" value=\"SENTINEL-BEAN-TOKEN\"/>\n" +
  "        <property name=\"userName\" value=\"@cfg:nop.test.placeholder\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"testBudgetBean\" class=\"io.nop.actuator.support.OutputBudget\">\n" +
  "        <constructor-arg index=\"0\" value=\"987654\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_96
let beans_text_96 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "    <!--\n" +
  "      All workbench beans are gated by the master switch nop.api-workbench.enabled.\n" +
  "      Its default (true for dev/test profile, false otherwise) is computed by\n" +
  "      ApiWorkbenchInitializer before the IoC container evaluates this condition;\n" +
  "      explicit configuration always wins. When disabled the BizModel bean is\n" +
  "      absent and the endpoints return 404.\n" +
  "    -->\n" +
  "    <bean id=\"nopApiWorkbenchProxyGuard\" class=\"io.nop.api.workbench.security.ProxyGuard\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.api-workbench.enabled\" value=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" value=\"@cfg:nop.api-workbench.proxy.allowed-hosts|localhost,127.0.0.1,::1\"/>\n" +
  "        <constructor-arg index=\"1\" value=\"@cfg:nop.api-workbench.proxy.trust-extension|true\"/>\n" +
  "        <constructor-arg index=\"2\" value=\"@cfg:nop.api-workbench.proxy.trusted-host-limit|20\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopApiWorkbenchProxy\" class=\"io.nop.api.workbench.security.ApiWorkbenchProxy\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.api-workbench.enabled\" value=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopApiWorkbenchProxyGuard\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopApiWorkbenchIntrospection\" class=\"io.nop.api.workbench.biz.ApiWorkbenchIntrospection\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.api-workbench.enabled\" value=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopApiWorkbenchCacheFilter\" class=\"io.nop.api.workbench.ApiWorkbenchCacheFilter\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.api-workbench.enabled\" value=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopApiWorkbenchBizModel\" class=\"io.nop.api.workbench.biz.ApiWorkbenchBizModel\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopApiWorkbenchProxy</on-bean>\n" +
  "            <if-property name=\"nop.api-workbench.enabled\" value=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_97
let beans_text_97 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "    <!-- Test fixture: installing any IActionAuthChecker enables the platform\n" +
  "         @Auth role check (nop-auth module is disabled in container tests). -->\n" +
  "    <bean id=\"testActionAuthChecker\" class=\"io.nop.api.workbench.TestActionAuthChecker\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_98
let beans_text_98 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  nop-devtools-gateway 默认 bean 装配（P2 triage F-nop-devtools-gateway-06）：\n" +
  "  DevToolsCorsFilter 此前无任何 IoC 注册，nop.devtools.cors.* 配置不生效。\n" +
  "  经类型发现（Quarkus/Spring 收集 IHttpServerFilter）接入；开关门\n" +
  "  nop.devtools.cors.enabled 默认 false，缺省装配零变化。\n" +
  "-->\n" +
  "<beans xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\" x:validated=\"true\" x:schema=\"/nop/schema/beans.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopDevToolsCorsFilter\" class=\"io.nop.devtools.gateway.cors.DevToolsCorsFilter\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.cors.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_99
let beans_text_99 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  nop-devtools-recorder 默认 bean 装配（plan 2598 Phase 3）。\n" +
  "  开关门 nop.devtools.recorder.enabled 默认 false；装配后由网关 runtime 注入录制 SPI。\n" +
  "\n" +
  "  装配状态（plan 2598 Phase 1 接线完成后更新）：\n" +
  "  - RecordingGraphQLLogger 已注册为 IGraphQLLogger bean：GraphQLWebService 已升级为\n" +
  "    多播 getBeansOfType 扇出（Phase 1），与 nop-auth-service GraphQLAuditLogger 双 Bean 并存安全。\n" +
  "  - RecordingDaoMetricsWrapper 已接线：经 ioc:allow-override 覆盖 Phase 1 引入的\n" +
  "    dao-defaults nopDaoMetricsChain（enabled=false 门控时不覆盖，保持缺省链零变化）。\n" +
  "-->\n" +
  "<beans xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\" x:validated=\"true\" x:schema=\"/nop/schema/beans.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopDevToolsRecordingSessionManager\" class=\"io.nop.devtools.recorder.RecordingSessionManager\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2598 Phase 5：平台 ORM 元模型 → 血缘实体元数据视图适配器 -->\n" +
  "    <bean id=\"nopRecordingLineageMetaProvider\"\n" +
  "          class=\"io.nop.devtools.recorder.lineage.OrmLineageEntityMetaProvider\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopOrmSessionFactory\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopRecordingBundleAssembler\" class=\"io.nop.devtools.recorder.export.RecordingBundleAssembler\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopRecordingBundleExporter\" class=\"io.nop.devtools.recorder.export.RecordingBundleExporter\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopRecordingLineageMetaProvider\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDevToolsRecordingGatewaySpi\" class=\"io.nop.devtools.recorder.RecordingGatewaySpi\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopDevToolsRecordingSessionManager\"/>\n" +
  "        <constructor-arg index=\"1\" ref=\"nopRecordingBundleExporter\"/>\n" +
  "        <constructor-arg index=\"2\" ref=\"nopRecordingBundleAssembler\"/>\n" +
  "        <property name=\"touchLedgerStore\" ref=\"nopTouchLedgerStore\" ioc:lazy-property=\"true\"/>\n" +
  "        <property name=\"touchLedgerBlobWriter\" ref=\"nopTouchLedgerBlobWriter\" ioc:lazy-property=\"true\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 触达账本查询面（observability-analysis-fusion WI4，Plan 2637）：经\n" +
  "         biz-defaults by-annotation=BizModel collect 进入 biz 对象管理器，admin 权限。 -->\n" +
  "    <bean id=\"nopTouchLedgerQueryBizModel\" class=\"io.nop.devtools.recorder.ledger.TouchLedgerQueryBizModel\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 触达账本 blob 写入器（Plan 2636）：store 惰性解析（runtime 注入优先，缺省\n" +
  "         VFS 覆盖目录），构造期不触 VFS -->\n" +
  "    <bean id=\"nopTouchLedgerBlobWriter\" class=\"io.nop.devtools.recorder.ledger.TouchLedgerBlobWriter\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- HTTP 入口过滤器：Spring/Quarkus 按类型收集 IHttpServerFilter；order() = NORMAL_PRIORITY - 50 -->\n" +
  "    <bean id=\"nopRecordingHttpServerFilter\" class=\"io.nop.devtools.recorder.RecordingHttpServerFilter\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopDevToolsRecordingSessionManager\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- GraphQL 语义操作帧采集：经 biz-defaults.beans.xml nopGraphQLOperationInvoker 可选槽位织入 -->\n" +
  "    <bean id=\"nopRecordingOperationInvoker\" class=\"io.nop.devtools.recorder.RecordingOperationInvoker\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopDevToolsRecordingSessionManager\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 事务感知 ORM 收集：orm-defaults.beans.xml 既有 ioc:collect-beans by-type=IOrmInterceptor 自动注册 -->\n" +
  "    <bean id=\"nopRecordingOrmCollector\" class=\"io.nop.devtools.recorder.RecordingOrmCollector\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <!-- ioc:lazy-property 断开 ormTemplate→ormSessionFactory→interceptors→collector→ormTemplate 装配环 -->\n" +
  "        <property name=\"transactionTemplate\" ref=\"nopTransactionTemplate\" ioc:lazy-property=\"true\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- VarCollector 录制桥接：init 注册全局实例并记住先前实例，destroy 恢复 -->\n" +
  "    <bean id=\"nopRecordingVarCollector\" class=\"io.nop.devtools.recorder.RecordingVarCollector\"\n" +
  "          init-method=\"install\" destroy-method=\"restore\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopDevToolsRecordingSessionManager\"/>\n" +
  "    </bean>\n" +
  "    <!-- GraphQL/RPC 完成语采集（plan 2598 Phase 1 多播接线）：经 GraphQLWebService\n" +
  "         getBeansOfType(IGraphQLLogger) 自动扇出，无需显式织入点 -->\n" +
  "    <bean id=\"nopRecordingGraphQLLogger\" class=\"io.nop.devtools.recorder.RecordingGraphQLLogger\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopDevToolsRecordingSessionManager\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- observability-analysis-fusion WI3（Plan 2636）：触达账本内存二态核心。\n" +
  "         collector（TouchLedgerActionDecoratorCollector）经 biz-defaults.beans.xml 两处\n" +
  "         IActionDecoratorCollector by-type collect 自动进入 biz action 装饰链；\n" +
  "         invoke-start 记账，仅录制会话内生效，生产常态零分配短路。 -->\n" +
  "    <bean id=\"nopTouchLedgerStore\" class=\"io.nop.devtools.recorder.ledger.TouchLedgerStore\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" value=\"10000\"/>\n" +
  "        <property name=\"modelLoadListener\" ref=\"nopRecordingModelLoadListener\" ioc:lazy-property=\"true\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopRecordingModelLoadListener\" class=\"io.nop.devtools.recorder.ledger.RecordingModelLoadListener\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopTouchLedgerStore\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"nopTouchLedgerActionDecoratorCollector\"\n" +
  "          class=\"io.nop.devtools.recorder.ledger.TouchLedgerActionDecoratorCollector\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopTouchLedgerStore\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- SQL 轨迹装饰链（plan 2598 Phase 1 接线）：覆盖 dao-defaults 的 nopDaoMetricsChain，\n" +
  "         缺省链（DelegatingDaoMetrics→nopDaoMetrics）行为零变化 -->\n" +
  "    <bean id=\"nopDaoMetricsChain\" class=\"io.nop.devtools.recorder.RecordingDaoMetricsWrapper\"\n" +
  "          ioc:allow-override=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.devtools.recorder.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopDaoMetrics\"/>\n" +
  "        <constructor-arg index=\"1\" ref=\"nopDevToolsRecordingSessionManager\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_100
let beans_text_100 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  plan 2604 FT2.3 Proof：E2E 宿主侧 nopProxyRpcServiceInvoker 装配（平台不预定义，\n" +
  "  应用必须自行配置——本文件即测试应用的装配）。本地分派经真实 IGraphQLEngine。\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\">\n" +
  "\n" +
  "  <bean id=\"nopProxyRpcServiceInvoker\" class=\"io.nop.devtools.recorder.TestLocalRpcInvoker\">\n" +
  "    <property name=\"graphqlEngine\" ref=\"nopGraphQLEngine\"/>\n" +
  "    <property name=\"queryTemplates\">\n" +
  "      <map>\n" +
  "        <entry key=\"RecMaster__get\"\n" +
  "               value=\"query(\u{24}id:Long){ RecMaster__get(id:\u{24}id){ id name } }\"/>\n" +
  "      </map>\n" +
  "    </property>\n" +
  "  </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_101
let beans_text_101 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <!-- plan 2646 Phase 3（T-2）：TouchLedgerActionDecoratorCollector 经 IoC 容器装配。\n" +
  "         与生产 recorder-defaults.beans.xml 装配形态一致：collector bean 对 max-entries\n" +
  "         无任何 property，@InjectValue(\"@cfg:...\") 是唯一注入路径；\n" +
  "         10000 硬编码位于 nopTouchLedgerStore 的 constructor-arg（另一个 bean 的容量），\n" +
  "         与 collector 的配置键默认值数值巧合、语义独立。 -->\n" +
  "    <bean id=\"testTouchLedgerStore\" class=\"io.nop.devtools.recorder.ledger.TouchLedgerStore\">\n" +
  "        <constructor-arg index=\"0\" value=\"10000\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"testTouchLedgerActionDecoratorCollector\"\n" +
  "          class=\"io.nop.devtools.recorder.ledger.TouchLedgerActionDecoratorCollector\">\n" +
  "        <constructor-arg index=\"0\" ref=\"testTouchLedgerStore\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_102
let beans_text_102 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  ">\n" +
  "\n" +
  "    <!--\n" +
  "        In-process DuckDB analysis engine. Config keys (all optional):\n" +
  "        nop.duckdb.memory-limit / nop.duckdb.threads / nop.duckdb.temp-directory\n" +
  "    -->\n" +
  "    <bean id=\"nopDuckDbEngine\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.duckdb.DuckDbEngine\"\n" +
  "          destroy-method=\"close\"/>\n" +
  "\n" +
  "    <!-- SQL execution task step for nop-task simple-step orchestration (shared singleton, stateless execute) -->\n" +
  "    <bean id=\"nopDuckDbSqlTaskStep\" class=\"io.nop.duckdb.DuckDbSqlTaskStep\">\n" +
  "        <property name=\"engine\" ref=\"nopDuckDbEngine\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_103
let beans_text_103 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  ">\n" +
  "\n" +
  "    <!-- named duckdb datasource for the WI5 ORM/EQL parity leg (leg B), routed by entity\n" +
  "         querySpace=\"duck\". Independent from the leg A engine file (single-writer semantics,\n" +
  "         plan 2287). The non-empty cfg fallback keeps the bean constructible in every boot\n" +
  "         of every test class in this module (in-memory duckdb by default). -->\n" +
  "    <bean id=\"nopDataSource_duck\"\n" +
  "          class=\"com.zaxxer.hikari.HikariDataSource\">\n" +
  "        <constructor-arg index=\"0\">\n" +
  "            <bean class=\"com.zaxxer.hikari.HikariConfig\">\n" +
  "                <property name=\"driverClassName\" value=\"org.duckdb.DuckDBDriver\"/>\n" +
  "                <property name=\"jdbcUrl\" value=\"@cfg:parity.duck.jdbc-url|jdbc:duckdb:\"/>\n" +
  "                <property name=\"maximumPoolSize\" value=\"1\"/>\n" +
  "            </bean>\n" +
  "        </constructor-arg>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_104
let beans_text_104 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  ">\n" +
  "\n" +
  "    <!-- test-only flaky wrapper for retry decorator verification -->\n" +
  "    <bean id=\"testFlakyDuckDbStep\" class=\"io.nop.duckdb.TestFlakyDuckDbStep\">\n" +
  "        <property name=\"engine\" ref=\"nopDuckDbEngine\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 5.6-W-03 replay regression: first attempt commits the CTAS, then fails recoverably -->\n" +
  "    <bean id=\"testCtasFlakyDuckDbStep\" class=\"io.nop.duckdb.TestCtasFlakyStep\">\n" +
  "        <property name=\"engine\" ref=\"nopDuckDbEngine\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- test-only wrapper throwing the permanent file-locked error on first attempt -->\n" +
  "    <bean id=\"testFileLockedStep\" class=\"io.nop.duckdb.TestFileLockedStep\">\n" +
  "        <property name=\"engine\" ref=\"nopDuckDbEngine\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- step wired to an engine whose native boundary always fails -->\n" +
  "    <bean id=\"testBrokenNativeStep\" class=\"io.nop.duckdb.DuckDbSqlTaskStep\">\n" +
  "        <property name=\"engine\">\n" +
  "            <bean class=\"io.nop.duckdb.TestBrokenNativeEngine\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- step wired to an engine with a tight budget and an unwritable spill directory -->\n" +
  "    <bean id=\"testSpillStep\" class=\"io.nop.duckdb.DuckDbSqlTaskStep\">\n" +
  "        <property name=\"engine\">\n" +
  "            <bean class=\"io.nop.duckdb.TestSpillEngine\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- WI6 deep-spill scenario: 128MB budget, writable pollable spill directory -->\n" +
  "    <bean id=\"testSpillTaskEngine\" class=\"io.nop.duckdb.TestSpillTaskEngine\"/>\n" +
  "    <bean id=\"testDeepSpillStep\" class=\"io.nop.duckdb.DuckDbSqlTaskStep\">\n" +
  "        <property name=\"engine\" ref=\"testSpillTaskEngine\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_105
let beans_text_105 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_106
let beans_text_106 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynAppBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynApp\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.dyn.biz.INopDynAppBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynApp\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynModuleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynModule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.dyn.biz.INopDynModuleBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynModule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynEntityBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynEntity\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.dyn.biz.INopDynEntityBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynEntity\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynEntityRelationBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynEntityRelation\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.dyn.biz.INopDynEntityRelationBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynEntityRelation\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynPatchFileBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynPatchFile\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.dyn.biz.INopDynPatchFileBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynPatchFile\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynModuleDepBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynModuleDep\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.dyn.biz.INopDynModuleDepBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynModuleDep\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynAppModuleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynAppModule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.dyn.biz.INopDynAppModuleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynAppModule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynSqlBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynSql\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.dyn.biz.INopDynSqlBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynSql\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynFileBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynFile\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.dyn.biz.INopDynFileBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynFile\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynPageBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynPage\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.dyn.biz.INopDynPageBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynPage\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynEntityMetaBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynEntityMeta\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.dyn.biz.INopDynEntityMetaBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynEntityMeta\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynDomainBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynDomain\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.dyn.biz.INopDynDomainBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynDomain\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynEntityRelationMetaBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynEntityRelationMeta\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.dyn.biz.INopDynEntityRelationMetaBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynEntityRelationMeta\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynFunctionMetaBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynFunctionMeta\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.dyn.biz.INopDynFunctionMetaBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynFunctionMeta\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.dyn.service.entity.NopDynPropMetaBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopDynPropMeta\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.dyn.biz.INopDynPropMetaBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopDynPropMeta\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_107
let beans_text_107 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopDynCodeGen\" class=\"io.nop.dyn.service.codegen.DynCodeGen\"/>\n" +
  "\n" +
  "    <bean id=\"nopDynOrmModelHolder\" class=\"io.nop.dyn.service.codegen.DynOrmModelProvider\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_108
let beans_text_108 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_109
let beans_text_109 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\" xmlns:feature=\"feature\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopFileStore\" class=\"io.nop.file.dao.store.DaoResourceFileStore\" ioc:default=\"true\" >\n" +
  "        <property name=\"localDir\" value=\"@cfg:nop.file.store-dir|/nop/file\"\n" +
  "                  feature:on=\"nop.file.store-impl == 'local' || !nop.file.store-impl\"/>\n" +
  "        <property name=\"resourceStore\" ref=\"nopOssResourceStore\"\n" +
  "                  feature:on=\"nop.file.store-impl == 'oss'\"/>\n" +
  "        <!-- P1-3.8-002（plan 2386）：attach/detach 归属校验与单 session 保存需要 ormTemplate -->\n" +
  "        <property name=\"ormTemplate\" ref=\"nopOrmTemplate\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <alias name=\"nopFileStore\" alias=\"nopOrmEntityFileStore\" />\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_110
let beans_text_110 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.file.service.entity.NopFileRecordBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopFileRecord\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.file.biz.INopFileRecordBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopFileRecord\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_111
let beans_text_111 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_112
let beans_text_112 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopConverterRegistrationBean\"\n" +
  "          class=\"io.nop.converter.registration.ConverterRegistrationBean\">\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_113
let beans_text_113 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopRecordTemplateManager\"\n" +
  "          class=\"io.nop.record.template.RecordTemplateManager\">\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_114
let beans_text_114 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"io.nop.web.biz.PageProviderBizModel\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.web.page.PageProvider\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.web.page.IndexHtmlProvider\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.web.biz.SystemJsProviderBizModel\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.web.page.DynamicWebFileProvider\" ioc:type=\"@bean:id\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDynamicCssLoader\" class=\"io.nop.web.page.DynamicCssLoader\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDynamicJsLoader\" class=\"io.nop.web.page.DynamicJsLoader\">\n" +
  "        <property name=\"systemJsTransformer\">\n" +
  "            <ref bean=\"nopJsFunctionService\" ioc:optional=\"true\" ioc:ignore-depends=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopJsFunctionService\" class=\"io.nop.js.engine.JavaScriptService\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.js.engine.JavaScriptService</on-class>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"initScriptPath\" value=\"/nop/js/libs/nop-server-tool.mjs\"/>\n" +
  "        <property name=\"workerCount\" value=\"@r-cfg:nop.js.service.worker-count|5\"/>\n" +
  "        <property name=\"jsLibLoader\" ref=\"nopDynamicJsLoader\" />\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.web.page.PageModelValidator\" ioc:type=\"@bean:id\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.web.validate-page-model\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_115
let beans_text_115 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Feishu protocol layer beans (W5-1c / W5-2). These are feishu-internal\n" +
  "         beans with no dependency on any nop-ai-* module. The FeishuConnector\n" +
  "         (which depends on IAgentEngine) is registered in nop-ai-gateway's\n" +
  "         ai-gateway-defaults.beans.xml and auto-collects these via ref.\n" +
  "\n" +
  "         FeishuCredentials: DataBean with @InjectValue(\"@cfg:nop.integration.feishu.*|\")\n" +
  "         setters — secret values (appSecret, encryptKey) may use the @sec: prefix\n" +
  "         for transparent decryption by DefaultConfigValueEnhancer. -->\n" +
  "\n" +
  "    <bean id=\"nopFeishuCredentials\"\n" +
  "          class=\"io.nop.integration.feishu.client.FeishuCredentials\"/>\n" +
  "\n" +
  "    <!-- FeishuClient: Stream long-connection + Open API client. Credentials\n" +
  "         and IMessageHandler are passed at start() time by the connector, not\n" +
  "         at construction. -->\n" +
  "    <bean id=\"nopFeishuClient\"\n" +
  "          class=\"io.nop.integration.feishu.client.FeishuClient\"/>\n" +
  "\n" +
  "    <!-- FeishuBindProvider: IChannelBindProvider impl. Auto-collected by\n" +
  "         ChannelLoginApiBizModel's collect-beans in nop-ai-gateway.\n" +
  "         No ioc:type attribute: the concrete class FeishuBindProvider\n" +
  "         implements IChannelBindProvider, so collect-beans by-type finds it\n" +
  "         via the actual class. -->\n" +
  "    <bean id=\"nopFeishuBindProvider\"\n" +
  "          class=\"io.nop.integration.feishu.bind.FeishuBindProvider\">\n" +
  "        <property name=\"credentials\" ref=\"nopFeishuCredentials\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_116
let beans_text_116 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopOssFileServiceClientFactory\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.integration.oss.OssFileServiceClientFactory\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.integration.oss.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"ossConfig\" ref=\"nopOssConfig\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopOssResourceStore\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.integration.file.local.FileServiceResourceStore\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.integration.oss.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"fileServiceClientFactory\" ref=\"nopOssFileServiceClientFactory\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopOssConfig\" class=\"io.nop.integration.oss.OssConfig\" ioc:config-prefix=\"nop.integration.oss\">\n" +
  "\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_117
let beans_text_117 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- W16-impl-ext 测试夹具：复刻生产 oss-defaults.beans.xml 的 ioc:config-prefix 绑定形态\n" +
  "     （nop.integration.oss.* → OssConfig），装配 fake provider 与工厂 bean（enabled 门控行为由\n" +
  "     真实 oss-defaults.beans.xml 的容器装载用例覆盖，本夹具专注于配置键绑定 + 构造期消费）。 -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopOssConfig\" class=\"io.nop.integration.oss.OssConfig\" ioc:config-prefix=\"nop.integration.oss\"/>\n" +
  "\n" +
  "    <bean id=\"testCredentialProvider\"\n" +
  "          class=\"io.nop.integration.oss.TestOssConfigCredentialBinding\u{24}FakeProvider\"/>\n" +
  "\n" +
  "    <bean id=\"nopOssFileServiceClientFactory\"\n" +
  "          class=\"io.nop.integration.oss.OssFileServiceClientFactory\">\n" +
  "        <property name=\"ossConfig\" ref=\"nopOssConfig\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_118
let beans_text_118 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopQrcodeService\" class=\"io.nop.integration.qrcode.ZxingQrcodeService\" ioc:default=\"true\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_119
let beans_text_119 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_120
let beans_text_120 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <import resource=\"_engine.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.api.retry.IJobRetryBridge\"\n" +
  "          class=\"io.nop.job.coordinator.retry.NoOpJobRetryBridge\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.api.alarm.IJobAlarmHandler\"\n" +
  "          class=\"io.nop.job.coordinator.alarm.LoggingJobAlarmHandler\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.coordinator.engine.IJobPlannerScanner\"\n" +
  "          class=\"io.nop.job.coordinator.engine.JobPlannerScannerImpl\">\n" +
  "        <property name=\"plannerMetrics\">\n" +
  "            <bean class=\"io.nop.job.coordinator.metrics.JobPlannerMetricsImpl\"/>\n" +
  "        </property>\n" +
  "        <property name=\"partitionResolver\" ref=\"nopJobPartitionResolver\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 339: dispatchMode 是 coordinator 侧唯一路由键。key = 去前缀 bean id（single/partition/broadcast/bestFit），\n" +
  "         由 dispatcher 的 taskBuilders 属性经 collect-beans 收集；executorKind 不再参与 coordinator 路由。 -->\n" +
  "    <bean id=\"nopJobTaskBuilder_single\" class=\"io.nop.job.coordinator.engine.DefaultJobTaskBuilder\"/>\n" +
  "    <bean id=\"nopJobTaskBuilder_broadcast\" class=\"io.nop.job.coordinator.engine.RpcBroadcastTaskBuilder\"/>\n" +
  "    <bean id=\"nopJobTaskBuilder_partition\" class=\"io.nop.job.coordinator.engine.PartitionTaskBuilder\"/>\n" +
  "\n" +
  "    <bean id=\"nopWorkerLoadProvider\" class=\"io.nop.job.coordinator.engine.DefaultWorkerLoadProvider\"/>\n" +
  "    <bean id=\"nopWorkerAssignmentStrategy\" class=\"io.nop.job.coordinator.engine.LeastLoadedStrategy\"/>\n" +
  "    <bean id=\"nopJobTaskBuilder_bestFit\" class=\"io.nop.job.coordinator.engine.AdaptiveJobTaskBuilder\">\n" +
  "        <property name=\"loadProvider\" ref=\"nopWorkerLoadProvider\"/>\n" +
  "        <property name=\"strategy\" ref=\"nopWorkerAssignmentStrategy\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.coordinator.engine.IJobDispatcherScanner\"\n" +
  "          class=\"io.nop.job.coordinator.engine.JobDispatcherScannerImpl\">\n" +
  "        <property name=\"taskBuilders\">\n" +
  "            <ioc:collect-beans as-map=\"true\" name-prefix=\"nopJobTaskBuilder_\"\n" +
  "                               by-type=\"io.nop.job.coordinator.engine.IJobTaskBuilder\"/>\n" +
  "        </property>\n" +
  "        <property name=\"partitionResolver\" ref=\"nopJobPartitionResolver\"/>\n" +
  "        <!-- AR-96: 共用 workerLoadProvider 实例，使 scanOnce 的 beginScan/endScan 控制\n" +
  "             AdaptiveJobTaskBuilder（ref 同一 bean）的 per-scan 缓存生命周期 -->\n" +
  "        <property name=\"workerLoadProvider\" ref=\"nopWorkerLoadProvider\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.coordinator.engine.IJobCancelHandler\"\n" +
  "          class=\"io.nop.job.coordinator.engine.DefaultJobCancelHandler\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.coordinator.engine.IJobCompletionProcessor\"\n" +
  "          class=\"io.nop.job.coordinator.engine.JobCompletionProcessorImpl\">\n" +
  "        <property name=\"partitionResolver\" ref=\"nopJobPartitionResolver\"/>\n" +
  "        <property name=\"retryBridge\" ref=\"io.nop.job.api.retry.IJobRetryBridge\"/>\n" +
  "        <property name=\"alarmHandler\" ref=\"io.nop.job.api.alarm.IJobAlarmHandler\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.coordinator.engine.IJobTimeoutChecker\"\n" +
  "          class=\"io.nop.job.coordinator.engine.JobTimeoutCheckerImpl\">\n" +
  "        <property name=\"partitionResolver\" ref=\"nopJobPartitionResolver\"/>\n" +
  "        <property name=\"alarmHandler\" ref=\"io.nop.job.api.alarm.IJobAlarmHandler\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 340 §2.5 (P2-4): 周期对账 activeFireCount，收敛 @SingleSession 路径的计数漂移。\n" +
  "         刻意 non-@SingleSession（见类 javadoc），复用 planner 的 scan-interval-ms 节拍。 -->\n" +
  "    <bean id=\"io.nop.job.coordinator.engine.JobScheduleCounterReconciler\"\n" +
  "          class=\"io.nop.job.coordinator.engine.JobScheduleCounterReconciler\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.coordinator.engine.JobCoordinator\"\n" +
  "          class=\"io.nop.job.coordinator.engine.JobCoordinator\">\n" +
  "        <!-- plan 2254: coordinator 内嵌 worker 执行链（可选装配——不配置则 coordinator 不启动\n" +
  "             worker 扫描，行为与现状一致） -->\n" +
  "        <property name=\"workerScanner\" ref=\"io.nop.job.worker.engine.IJobWorkerScanner\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2254: 三段式远程执行（executorKind=rpcPoll）——coordinator 复用 worker 执行链：\n" +
  "         JobWorkerScannerImpl 认领 WAITING task 后经 DefaultJobInvokerResolver 按 fire.executorKind\n" +
  "         解析 invoker；executorKind=rpcPoll → nopJobInvoker_rpcPoll（RemoteJobInvoker），经\n" +
  "         IRpcPollTaskClient（异步三方法）完成 start/cancel 两段 RPC，poll 段委托集中式\n" +
  "         nopRpcPollTaskManager（RpcPollTaskManager）——每个在途任务独立注册 fixed-delay\n" +
  "         getJobStatus，对外就是一个普通 invoker。 -->\n" +
  "    <bean id=\"nopRpcPollTaskClient\" class=\"io.nop.job.coordinator.engine.DefaultRpcPollTaskClient\">\n" +
  "        <property name=\"rpcServiceInvoker\" ref=\"nopRpcServiceInvoker\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- rpcPoll 轮询专用调度池：每个在途远程任务在其上注册独立的 fixed-delay getJobStatus。\n" +
  "         池大小沿用 nop.job.remote.poll-threads（默认 2）；destroy 随容器关闭。 -->\n" +
  "    <bean id=\"nopRpcPollScheduledExecutor\" class=\"io.nop.commons.concurrent.executor.DefaultScheduledExecutor\"\n" +
  "          destroy-method=\"destroy\">\n" +
  "        <property name=\"config\">\n" +
  "            <bean class=\"io.nop.commons.concurrent.executor.ThreadPoolConfig\">\n" +
  "                <property name=\"name\" value=\"nop-job-rpcPoll\"/>\n" +
  "                <property name=\"corePoolSize\" value=\"@cfg:nop.job.remote.poll-threads|2\"/>\n" +
  "                <property name=\"maxPoolSize\" value=\"@cfg:nop.job.remote.poll-threads|2\"/>\n" +
  "            </bean>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 集中式轮询管理器：注册表管理全部在途 rpcPoll call，每个条目在 nopRpcPollScheduledExecutor\n" +
  "         上独立注册 fixed-delay getJobStatus，自动过滤已取消/已超时/已终结条目；\n" +
  "         RemoteJobInvoker @Inject 按类型自动注入。 -->\n" +
  "    <bean id=\"nopRpcPollTaskManager\" class=\"io.nop.job.coordinator.engine.RpcPollTaskManager\">\n" +
  "        <property name=\"scheduledExecutor\" ref=\"nopRpcPollScheduledExecutor\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopJobInvoker_rpcPoll\" class=\"io.nop.job.coordinator.engine.RemoteJobInvoker\"/>\n" +
  "\n" +
  "    <!-- coordinator 内嵌 worker 执行链组件（来自 nop-job-worker） -->\n" +
  "    <bean id=\"io.nop.job.worker.engine.IJobInvokerResolver\"\n" +
  "          class=\"io.nop.job.worker.engine.DefaultJobInvokerResolver\"/>\n" +
  "    <bean id=\"io.nop.job.worker.engine.IJobExecutionContextBuilder\"\n" +
  "          class=\"io.nop.job.worker.engine.DefaultJobExecutionContextBuilder\"/>\n" +
  "    <bean id=\"io.nop.job.worker.capacity.IWorkerCapacityProvider\"\n" +
  "          class=\"io.nop.job.worker.capacity.MetadataWorkerCapacityProvider\"/>\n" +
  "    <bean id=\"io.nop.job.worker.engine.IJobWorkerScanner\"\n" +
  "          class=\"io.nop.job.worker.engine.JobWorkerScannerImpl\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_121
let beans_text_121 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "    <!-- check2 [P1-1] 容器接线验证专用：注册一个 INamingService bean，验证 IJobTimeoutChecker 的\n" +
  "         worker 存活链在真实 IoC 装配下经 @Inject @Nullable 按类型自动接线（此前为无 @Inject 的\n" +
  "         普通 setter，默认部署下恒为 null）。仅测试作用域。 -->\n" +
  "    <bean id=\"nopJobTestNamingService\" class=\"io.nop.cluster.naming.EmptyNamingService\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_122
let beans_text_122 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopJobPartitionResolver\" class=\"io.nop.job.core.partition.JobPartitionResolver\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_123
let beans_text_123 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.job.dao.mapper.NopJobTaskMapper\" class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "          ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_124
let beans_text_124 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.dao.store.IJobScheduleStore\"\n" +
  "          class=\"io.nop.job.dao.store.JobScheduleStoreImpl\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.dao.store.IJobFireStore\"\n" +
  "          class=\"io.nop.job.dao.store.JobFireStoreImpl\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.dao.store.IJobTaskStore\"\n" +
  "          class=\"io.nop.job.dao.store.JobTaskStoreImpl\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_125
let beans_text_125 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopJobScheduledExecutor\" class=\"io.nop.commons.concurrent.executor.DefaultScheduledExecutor\"\n" +
  "          destroy-method=\"destroy\">\n" +
  "        <property name=\"enabled\" value=\"@cfg:nop.job.local-scheduler.enabled|true\"/>\n" +
  "        <property name=\"config\">\n" +
  "            <bean class=\"io.nop.commons.concurrent.executor.ThreadPoolConfig\">\n" +
  "                <property name=\"name\" value=\"nop-job-local-scheduler\"/>\n" +
  "                <property name=\"corePoolSize\" value=\"@cfg:nop.job.local-scheduler.pool-size|4\"/>\n" +
  "                <property name=\"maxPoolSize\" value=\"@cfg:nop.job.local-scheduler.pool-size|4\"/>\n" +
  "            </bean>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopJobInvokerResolver\" class=\"io.nop.job.local.config.BeanContainerInvokerResolver\"/>\n" +
  "\n" +
  "    <bean id=\"nopJobLocalScheduler\" class=\"io.nop.job.local.LocalJobScheduler\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopJobScheduledExecutor\"/>\n" +
  "        <constructor-arg index=\"1\" ref=\"nopJobInvokerResolver\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopJobInvoker_beanMethod\" class=\"io.nop.job.local.executor.BeanMethodJobInvoker\"/>\n" +
  "\n" +
  "    <bean id=\"nopJobLocalConfigLoader\" class=\"io.nop.job.local.config.LocalJobConfigLoader\">\n" +
  "        <property name=\"scheduler\" ref=\"nopJobLocalScheduler\"/>\n" +
  "        <property name=\"enabled\" value=\"@cfg:nop.job.local-config-loader.enabled|true\"/>\n" +
  "        <property name=\"configPath\" value=\"@cfg:nop.job.scheduler.config-path|/nop/job/conf/scheduler.yaml\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_126
let beans_text_126 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.job.api.retry.IJobRetryBridge\"\n" +
  "          class=\"io.nop.job.retry.adapter.NopRetryJobRetryBridge\"\n" +
  "          ioc:container=\"default\" xmlns:ioc=\"ioc\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_127
let beans_text_127 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.job.service.entity.NopJobScheduleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopJobSchedule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.job.biz.INopJobScheduleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopJobSchedule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.service.entity.NopJobTaskLogBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopJobTaskLog\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.job.biz.INopJobTaskLogBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopJobTaskLog\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.service.entity.NopJobFireBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopJobFire\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.job.biz.INopJobFireBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopJobFire\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.service.entity.NopJobTaskBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopJobTask\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.job.biz.INopJobTaskBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopJobTask\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_128
let beans_text_128 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopJobInvoker_test\" class=\"io.nop.job.service.executor.NopE2eTestJobInvoker\"/>\n" +
  "    <bean id=\"nopJobInvoker_rpc\" class=\"io.nop.job.service.executor.RpcJobInvoker\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_129
let beans_text_129 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       x:extends=\"super\">\n" +
  "\n" +
  "    <bean id=\"io.nop.job.worker.engine.IJobInvokerResolver\"\n" +
  "          class=\"io.nop.job.worker.engine.DefaultJobInvokerResolver\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.worker.engine.IJobExecutionContextBuilder\"\n" +
  "          class=\"io.nop.job.worker.engine.DefaultJobExecutionContextBuilder\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.worker.engine.IJobWorkerScanner\"\n" +
  "          class=\"io.nop.job.worker.engine.JobWorkerScannerImpl\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.worker.engine.JobWorker\"\n" +
  "          class=\"io.nop.job.worker.engine.JobWorker\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.job.worker.capacity.IWorkerCapacityProvider\"\n" +
  "          class=\"io.nop.job.worker.capacity.MetadataWorkerCapacityProvider\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_130
let beans_text_130 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_131
let beans_text_131 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopRecordMappingManager\" class=\"io.nop.record_mapping.impl.RecordMappingManagerImpl\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_132
let beans_text_132 : String = "<beans x:schema=\"/nop/schema/beans.xdef\" x:extends=\"super\">\n" +
  "    <bean id=\"svc\" >\n" +
  "        <property name=\"timeout\" value=\"5000\" />\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_133
let beans_text_133 : String = "<beans x:schema=\"/nop/schema/beans.xdef\">\n" +
  "    <bean id=\"svc\" class=\"app.MyService\">\n" +
  "        <property name=\"timeout\" value=\"3000\" />\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_134
let beans_text_134 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "    <!-- 4.1-MA-04（plan 2558 裁定 C）: destroy-method releases the lazily-created\n" +
  "         redelivery scheduler / delivery worker (hand-maintained resource, not generated). -->\n" +
  "    <bean id=\"nopLocalMessageService\" class=\"io.nop.message.core.local.LocalMessageService\"\n" +
  "          destroy-method=\"destroy\"/>\n" +
  "\n" +
  "    <bean id=\"nopReflectionMessageSubscriptionRegistrar\"\n" +
  "          class=\"io.nop.message.core.reflection.ReflectionMessageSubscriptionRegistrar\" ioc:delay-method=\"register\">\n" +
  "        <property name=\"messageBeans\">\n" +
  "            <!-- 查找具有MessageSubscription注解的所有bean -->\n" +
  "            <ioc:collect-beans by-annotation=\"io.nop.api.core.annotations.message.MessageSubscription\"\n" +
  "                               only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_135
let beans_text_135 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <bean id=\"myMessageListener\" class=\"io.nop.message.core.MyMessageListener\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_136
let beans_text_136 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "    <bean id=\"nopKafkaClientConfig\" class=\"io.nop.message.kafka.KafkaClientConfig\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopKafkaProducerConfig\" class=\"io.nop.message.kafka.KafkaProducerConfig\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopKafkaConsumerConfig\" class=\"io.nop.message.kafka.KafkaConsumerConfig\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopKafkaMessageService\"\n" +
  "          class=\"io.nop.message.kafka.KafkaMessageService\"\n" +
  "          ioc:default=\"true\"\n" +
  "          init-method=\"init\"\n" +
  "          destroy-method=\"destroy\">\n" +
  "        <property name=\"config\" ref=\"nopKafkaClientConfig\"/>\n" +
  "        <property name=\"defaultProducerConfig\" ref=\"nopKafkaProducerConfig\"/>\n" +
  "        <property name=\"defaultConsumerConfig\" ref=\"nopKafkaConsumerConfig\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_137
let beans_text_137 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <bean id=\"nopKafkaClientConfig\" class=\"io.nop.message.kafka.KafkaClientConfig\">\n" +
  "        <property name=\"bootstrapServers\" value=\"localhost:9092\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_138
let beans_text_138 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "    <bean id=\"nopPulsarClientConfig\" class=\"io.nop.message.pulsar.PulsarClientConfig\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopPulsarProducerConfig\" class=\"io.nop.message.pulsar.PulsarProducerConfig\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopPulsarConsumerConfig\" class=\"io.nop.message.pulsar.PulsarConsumerConfig\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopPulsarMessageService\"\n" +
  "          class=\"io.nop.message.pulsar.PulsarMessageService\"\n" +
  "          ioc:default=\"true\"\n" +
  "          init-method=\"init\"\n" +
  "          destroy-method=\"destroy\">\n" +
  "        <property name=\"config\" ref=\"nopPulsarClientConfig\"/>\n" +
  "        <property name=\"defaultProducerConfig\" ref=\"nopPulsarProducerConfig\"/>\n" +
  "        <property name=\"defaultConsumerConfig\" ref=\"nopPulsarConsumerConfig\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_139
let beans_text_139 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <bean id=\"nopPulsarClientConfig\" class=\"io.nop.message.pulsar.PulsarClientConfig\">\n" +
  "        <property name=\"serviceUrl\" value=\"pulsar://localhost:6650\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_140
let beans_text_140 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_141
let beans_text_141 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaModuleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaModule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaModuleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaModule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaDataSourceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaDataSource\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaDataSourceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaDataSource\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaSemanticTypeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaSemanticType\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaSemanticTypeBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaSemanticType\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaQualityRuleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaQualityRule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaQualityRuleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaQualityRule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaReconciliationEntityBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaReconciliationEntity\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaReconciliationEntityBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaReconciliationEntity\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaModelChangedEventBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaModelChangedEvent\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaModelChangedEventBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaModelChangedEvent\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaGlossaryBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaGlossary\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaGlossaryBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaGlossary\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaClassificationBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaClassification\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaClassificationBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaClassification\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaBusinessDomainBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaBusinessDomain\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaBusinessDomainBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaBusinessDomain\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaOrmModelBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaOrmModel\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaOrmModelBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaOrmModel\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaPipelineBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaPipeline\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaPipelineBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaPipeline\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaQualityCheckpointBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaQualityCheckpoint\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaQualityCheckpointBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaQualityCheckpoint\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaManifestBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaManifest\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaManifestBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaManifest\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaGlossaryTermBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaGlossaryTerm\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaGlossaryTermBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaGlossaryTerm\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaTagBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaTag\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.metadata.biz.INopMetaTagBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaTag\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaDataProductBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaDataProduct\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaDataProductBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaDataProduct\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntity\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntity\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaDomainBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaDomain\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaDomainBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaDomain\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaDictBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaDict\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaDictBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaDict\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaQualityResultBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaQualityResult\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaQualityResultBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaQualityResult\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaTagLabelBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaTagLabel\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaTagLabelBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaTagLabel\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityFieldBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityField\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityFieldBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityField\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityRelationBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityRelation\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityRelationBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityRelation\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityUniqueKeyBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityUniqueKey\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityUniqueKeyBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityUniqueKey\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityIndexBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityIndex\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityIndexBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityIndex\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityDimensionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityDimension\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityDimensionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityDimension\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityMeasureBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityMeasure\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityMeasureBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityMeasure\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityFilterBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityFilter\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityFilterBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityFilter\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityJoinBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityJoin\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityJoinBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityJoin\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaLineageEdgeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaLineageEdge\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaLineageEdgeBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaLineageEdge\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaCatalogBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaCatalog\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaCatalogBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaCatalog\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaProfilingRuleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaProfilingRule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaProfilingRuleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaProfilingRule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaDataContractBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaDataContract\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaDataContractBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaDataContract\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaReconciliationConfigBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaReconciliationConfig\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaReconciliationConfigBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaReconciliationConfig\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaQualityScoreBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaQualityScore\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaQualityScoreBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaQualityScore\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaEntityMethodBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaEntityMethod\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaEntityMethodBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaEntityMethod\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaDictItemBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaDictItem\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaDictItemBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaDictItem\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaProfilingResultBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaProfilingResult\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaProfilingResultBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaProfilingResult\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaReconciliationResultBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaReconciliationResult\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaReconciliationResultBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaReconciliationResult\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.metadata.service.entity.NopMetaMethodArgBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopMetaMethodArg\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.metadata.biz.INopMetaMethodArgBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopMetaMethodArg\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_142
let beans_text_142 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <!-- 外部数据源按需建连服务：callback 式 withConnection / testConnect。\n" +
  "         纯元数据用途，不注册连接池到 ORM querySpace 路由（架构基线 §2.2）。-->\n" +
  "    <bean id=\"io.nop.metadata.service.connection.MetaDataSourceConnectionProcessor\"\n" +
  "          class=\"io.nop.metadata.service.connection.MetaDataSourceConnectionProcessor\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 数据契约检查器（设计 04 §5.2 D2）：聚合质量结果 + SLA 新鲜度，由 NopMetaDataContractBizModel 注入。\n" +
  "         无状态，IDaoProvider 由 nop-dao 全局提供。-->\n" +
  "    <bean id=\"io.nop.metadata.service.contract.MetaContractChecker\"\n" +
  "          class=\"io.nop.metadata.service.contract.MetaContractChecker\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 对账本地匹配服务（设计 08 §1.2 D1 + §四 D2）：对 NopMetaReconciliationEntity 候选集做 exact/fuzzy 匹配，\n" +
  "         由 NopMetaReconciliationConfigBizModel 注入（经 ReconciliationExecutor，按 IReconciliationProcessor 接口解析）。\n" +
  "         IDaoProvider 由 nop-dao 全局提供。外部 HTTP 实现未来可作为新 IReconciliationProcessor impl 插入覆盖。-->\n" +
  "    <bean id=\"io.nop.metadata.service.reconciliation.LocalReconciliationProcessor\"\n" +
  "          class=\"io.nop.metadata.service.reconciliation.LocalReconciliationProcessor\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 元数据变更事件发布 helper（架构基线 §2.8 / 设计 10 / plan 2026-07-17-0228-1，D2 发布机制主路径）：\n" +
  "         由写路径（关键 mutation action + 核心实体 save/delete override）在持久化成功后调用，\n" +
  "         构造一行 NopMetaModelChangedEvent 并 saveEntity 持久化。无状态，IDaoProvider 由 nop-dao 全局提供。-->\n" +
  "    <bean id=\"io.nop.metadata.service.event.MetaModelChangedEventPublisher\"\n" +
  "          class=\"io.nop.metadata.service.event.MetaModelChangedEventPublisher\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 质量告警工作流处理器（质量规则 FAIL+ERROR 时创建 nop-wf 工作流实例，支持 re-judge 验证）。 -->\n" +
  "    <bean id=\"io.nop.metadata.service.quality.QualityAlertWorkflowProcessor\"\n" +
  "          class=\"io.nop.metadata.service.quality.QualityAlertWorkflowProcessor\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 质量检查点 cron 定时调度器（架构基线 §2.7.3.1 / plan 2026-07-17-1308-1，普通 IoC bean 非 BizModel）。\n" +
  "         启动 scanner 全量注册 ACTIVE 检查点的 cron job + 运行时增量（save/delete override 调用）。\n" +
  "         IJobScheduler 经 @Inject @Nullable 注入：宿主未注册调度器时为 null，scanner 跳过（不抛崩）。\n" +
  "         注意：此 bean 必须放在 app-service.beans.xml（非生成的 _service.beans.xml），否则 codegen 会覆盖。-->\n" +
  "    <bean id=\"nopMetaQualityCheckpointScheduler\"\n" +
  "          class=\"io.nop.metadata.service.quality.MetaQualityCheckpointScheduler\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 5.5-W-02（plan 2502）：六张 append-only 时序表保留期周期清理（形态 A——cron/auto-score\n" +
  "         机器速率写入面）。生命周期接线 = 容器创建单例 bean → LifeCycleSupport @PostConstruct\n" +
  "         start() → doStart 周期调度（taskName=nop-metadata-ledger-cleanup）；\n" +
  "         nop.metadata.ledger.retention-days=0 可显式禁用。第七面（C7-101 告警工作流实例，\n" +
  "         nop-wf 侧存储）按设计裁定④=选③归属 R3-05，不在本组件。同样只放 app-service.beans.xml。 -->\n" +
  "    <bean id=\"nopMetaLedgerCleaner\" class=\"io.nop.metadata.service.cleanup.NopMetaLedgerCleaner\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 搜索引擎索引构建器（plan 312 Phase 2）：遍历 6 个核心实体 DAO 查询 + ISearchEngine 全量索引写入。 -->\n" +
  "    <bean id=\"io.nop.metadata.service.search.NopMetaIndexBuilder\"\n" +
  "          class=\"io.nop.metadata.service.search.NopMetaIndexBuilder\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 搜索引擎增量索引处理器（plan 312 Phase 3）：BizModel save/delete hook 调用的增量索引更新（addDoc/removeDocs）。\n" +
  "         封装 ISearchEngine 调用 + 容错日志。\n" +
  "         默认 fail-close（搜索异常传播给调用方，由 BizModel 边界转为 GraphQL 错误）。\n" +
  "         设置 nop.metadata.search.fail-open=true 切换为 fail-open（ERROR 日志 + 吞异常）。 -->\n" +
  "    <bean id=\"io.nop.metadata.service.search.NopMetaSearchProcessor\"\n" +
  "          class=\"io.nop.metadata.service.search.NopMetaSearchProcessor\" ioc:default=\"true\">\n" +
  "        <property name=\"searchIndexFailOpen\" value=\"\u{24}{nop.metadata.search.fail-open:false}\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 元数据搜索 GraphQL BizModel（plan 312 Phase 4）：searchMetadata query + rebuildSearchIndex mutation。 -->\n" +
  "    <bean id=\"io.nop.metadata.service.search.NopMetaSearchBizModel\"\n" +
  "          class=\"io.nop.metadata.service.search.NopMetaSearchBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 血缘驱动 TagLabel 传播处理器（plan Phase 4） -->\n" +
  "    <bean id=\"io.nop.metadata.service.entity.LineageTagPropagationProcessor\"\n" +
  "          class=\"io.nop.metadata.service.entity.LineageTagPropagationProcessor\" ioc:default=\"true\">\n" +
  "        <property name=\"daoProvider\" ref=\"nopDaoProvider\"/>\n" +
  "        <property name=\"bizObjectManager\" ref=\"nopBizObjectManager\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- AutoClassification 规则引擎（plan Phase 4） -->\n" +
  "    <bean id=\"io.nop.metadata.service.entity.AutoClassificationProcessor\"\n" +
  "          class=\"io.nop.metadata.service.entity.AutoClassificationProcessor\" ioc:default=\"true\">\n" +
  "        <property name=\"daoProvider\" ref=\"nopDaoProvider\"/>\n" +
  "        <property name=\"bizObjectManager\" ref=\"nopBizObjectManager\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_143
let beans_text_143 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\">\n" +
  "\n" +
  "    <!-- Mock IHttpClient for webhook action tests (records fetch calls) -->\n" +
  "    <bean id=\"testMockHttpClient\" class=\"io.nop.metadata.service.mock.MockHttpClient\"\n" +
  "          ioc:type=\"io.nop.http.api.client.IHttpClient\" primary=\"true\"/>\n" +
  "\n" +
  "    <!-- Mock IMessageService for notify action tests (records send calls).\n" +
  "         primary=true overrides the default nopLocalMessageService. -->\n" +
  "    <bean id=\"testMockMessageService\" class=\"io.nop.metadata.service.mock.MockMessageService\"\n" +
  "          ioc:type=\"io.nop.api.core.message.IMessageService\" primary=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_144
let beans_text_144 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\">\n" +
  "\n" +
  "    <!-- check2 P2-06 test mock: NopMetaSearchProcessor whose removeFromIndex always throws\n" +
  "         (fail-closed default semantics). primary=true overrides the app default bean. -->\n" +
  "    <bean id=\"testThrowingSearchProcessor\" class=\"io.nop.metadata.service.mock.ThrowingSearchProcessor\"\n" +
  "          primary=\"true\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_145
let beans_text_145 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopClientIpFetcher\" class=\"io.nop.http.api.server.DefaultClientIpFetcher\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopHttpClient\" ioc:default=\"true\" ioc:type=\"io.nop.http.api.client.IHttpClient\"\n" +
  "          class=\"io.nop.http.api.support.DefaultHttpClientFactory\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopRawHttpClient</on-bean>\n" +
  "        </ioc:condition>\n" +
  "        <property name=\"httpClient\" ref=\"nopRawHttpClient\"/>\n" +
  "\n" +
  "        <property name=\"httpClientEnhancers\">\n" +
  "            <ioc:collect-beans name-prefix=\"nopHttpClientEnhancer_\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2598 Phase 1：出站 trace/录制头透传增强器，经上方 collect-beans 自动装配 -->\n" +
  "    <bean id=\"nopHttpClientEnhancer_traceContext\"\n" +
  "          class=\"io.nop.http.api.support.TraceContextHttpClientEnhancer\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <ioc:config id=\"nopHttpClientConfig\"\n" +
  "                class=\"io.nop.http.api.client.HttpClientConfig\" ioc:config-prefix=\"nop.http.client\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_146
let beans_text_146 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "\n" +
  "    <bean id=\"nopRawHttpClient\" ioc:default=\"true\" autowire-candidate=\"false\"\n" +
  "          class=\"io.nop.http.client.jdk.JdkHttpClient\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopHttpClientConfig\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_147
let beans_text_147 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "\n" +
  "    <bean id=\"nopHttpClientEnhancer_oauth\" ioc:sort-order=\"10\"\n" +
  "          class=\"io.nop.http.client.oauth.enhancer.AddAccessTokenHttpClientEnhancer\">\n" +
  "        <property name=\"authConfigs\" ref=\"nopHttpClientAuthConfigs\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <ioc:config id=\"nopHttpClientAuthConfigs\" class=\"io.nop.http.client.oauth.HttpClientAuthConfigs\"\n" +
  "                ioc:config-prefix=\"nop.http.client.auth-configs\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_148
let beans_text_148 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <!-- observability WI2（Plan 2620）：容器启动时把 OTel 门面实现注册到 TraceFacadeProvider -->\n" +
  "    <bean id=\"nopObservabilityTraceFacadeRegistrar\"\n" +
  "          class=\"io.nop.observability.trace.OtelTraceFacadeRegistrar\"\n" +
  "          init-method=\"init\" destroy-method=\"destroy\"/>\n" +
  "\n" +
  "    <!-- observability WI4（Plan 2622）：RPC-over-GraphQL 边界 span 拦截器。\n" +
  "         id 前缀 nopRpcServiceOnGraphQLInterceptor_ 与 biz-defaults 的\n" +
  "         ioc:collect-beans name-prefix 匹配即自动入拦截器链（该链本计划为首 bean） -->\n" +
  "    <bean id=\"nopRpcServiceOnGraphQLInterceptor_nopTrace\"\n" +
  "          class=\"io.nop.observability.trace.TraceRpcServiceOnGraphQLInterceptor\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_149
let beans_text_149 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\" xmlns:feature=\"feature\">\n" +
  "\n" +
  "    <x:config>\n" +
  "        <c:import class=\"io.nop.api.core.ApiConstants\"/>\n" +
  "    </x:config>\n" +
  "\n" +
  "    <bean id=\"nopTransactionManager\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.dao.txn.impl.DefaultTransactionManager\">\n" +
  "        <property name=\"defaultFactory\" ref=\"nopTransactionFactory\"/>\n" +
  "\n" +
  "        <property name=\"dataSourceMap\">\n" +
  "            <ioc:collect-beans only-concrete-classes=\"true\" as-map=\"true\" name-prefix=\"nopDataSource_\"/>\n" +
  "        </property>\n" +
  "\n" +
  "        <property name=\"txnGroupMapConfig\" value=\"@cfg:nop.dao.config.txn-group-map|\"/>\n" +
  "        <property name=\"transactionMetrics\" ref=\"nopDaoMetricsChain\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!--\n" +
  "    读写分离（plan 2319）：读取nop.dao.readwrite JSON配置，将nopReadWriteDs_前缀的物理数据源bean\n" +
  "    装配为ReadWriteRoutingDataSource并注册到事务管理器。前缀刻意区别于nopDataSource_，\n" +
  "    避免被上面的collect-beans误收集为幻影querySpace。未配置时零行为变更\n" +
  "    -->\n" +
  "    <bean id=\"nopReadWriteDataSourceInitializer\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.dao.jdbc.datasource.ReadWriteDataSourceInitializer\"\n" +
  "          init-method=\"init\">\n" +
  "        <property name=\"transactionManager\" ref=\"nopTransactionManager\"/>\n" +
  "        <property name=\"dataSources\">\n" +
  "            <ioc:collect-beans only-concrete-classes=\"true\" as-map=\"true\" name-prefix=\"nopReadWriteDs_\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopTransactionFactory\" ioc:default=\"true\" feature:off=\"nop.dao.use-parent-transaction-factory\"\n" +
  "          class=\"io.nop.dao.jdbc.txn.JdbcTransactionFactory\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopDataSource\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!--    <bean id=\"nopDataSource\" ioc:default=\"true\"-->\n" +
  "    <!--          class=\"io.nop.dao.jdbc.datasource.DynamicDataSource\">-->\n" +
  "    <!--        <property name=\"defaultDataSource\" ref=\"nopDefaultDataSource\"/>-->\n" +
  "    <!--    </bean>-->\n" +
  "\n" +
  "    <bean id=\"nopDataSource\" ioc:default=\"true\" feature:off=\"nop.dao.use-parent-data-source\"\n" +
  "          class=\"com.zaxxer.hikari.HikariDataSource\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopHikariConfig\"/>\n" +
  "        <ioc:condition>\n" +
  "            <on-class>com.zaxxer.hikari.HikariDataSource</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDataSourceFactory\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.dao.jdbc.datasource.HikariDataSourceFactory\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>com.zaxxer.hikari.HikariDataSource</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!--\n" +
  "    数据源通用的配置使用nop.datasource.max-size等，而hikari独特的配置可以使用nop.datasource.hikari.xx\n" +
  "    -->\n" +
  "    <bean id=\"nopHikariConfig\" ioc:default=\"true\" ioc:config-prefix=\"nop.datasource.hikari\"\n" +
  "          class=\"com.zaxxer.hikari.HikariConfig\" feature:off=\"nop.dao.use-parent-data-source\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>com.zaxxer.hikari.HikariDataSource</on-class>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"driverClassName\" value=\"@cfg:nop.datasource.driver-class-name\"/>\n" +
  "        <property name=\"jdbcUrl\" value=\"@cfg:nop.datasource.jdbc-url\"/>\n" +
  "        <property name=\"username\" value=\"@cfg:nop.datasource.username\"/>\n" +
  "        <property name=\"password\" value=\"@cfg:nop.datasource.password|\"/>\n" +
  "        <property name=\"maximumPoolSize\" value=\"@cfg:nop.datasource.max-size|8\"/>\n" +
  "        <property name=\"minimumIdle\" value=\"@cfg:nop.datasource.min-size|4\"/>\n" +
  "        <property name=\"connectionTimeout\" value=\"@cfg:nop.datasource.connection-timeout|60000\"/>\n" +
  "        <property name=\"idleTimeout\" value=\"@cfg:nop.datasource.idle-timeout|600000\"/>\n" +
  "        <property name=\"maxLifetime\" value=\"@cfg:nop.datasource.max-lifetime|3600000\"/>\n" +
  "\n" +
  "        <property name=\"metricRegistry\" feature:on=\"nop.datasource.metrics-enabled != 'false'\">\n" +
  "            <bean class=\"io.nop.commons.metrics.GlobalMeterRegistry\" factory-method=\"instance\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <alias name=\"dataSource\" alias=\"nopDataSource\" feature:on=\"nop.dao.use-parent-data-source\"/>\n" +
  "\n" +
  "    <bean id=\"nopTransactionTemplate\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.dao.txn.impl.TransactionTemplateImpl\"/>\n" +
  "\n" +
  "    <bean id=\"nopJdbcTemplate\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.dao.jdbc.impl.JdbcTemplateImpl\">\n" +
  "        <property name=\"dialectProvider\" ref=\"nopDialectProvider\"/>\n" +
  "        <property name=\"daoMetrics\" ref=\"nopDaoMetricsChain\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDaoMetrics\" class=\"io.nop.dao.metrics.DaoMetricsImpl\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- plan 2598 Phase 1：IDaoMetrics 委托链入口（缺省直接委托 nopDaoMetrics，行为零变化）。\n" +
  "         nopTransactionManager / nopJdbcTemplate 改为引用本 bean，解除对具体 metrics 实现的\n" +
  "         直接耦合；录制模块经 ioc:allow-override 覆盖本 bean 挂接 RecordingDaoMetricsWrapper。\n" +
  "         保留 nopDaoMetrics 原名不动，维持存量业务同名覆盖契约。 -->\n" +
  "    <bean id=\"nopDaoMetricsChain\" class=\"io.nop.dao.metrics.DelegatingDaoMetrics\"\n" +
  "          ioc:default=\"true\" ioc:allow-override=\"true\">\n" +
  "        <property name=\"target\" ref=\"nopDaoMetrics\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!--    <bean id=\"nopDialectProvider\" class=\"io.nop.dao.jdbc.impl.JdbcDialectProvider\" ioc:default=\"true\">-->\n" +
  "    <!--        <constructor-arg index=\"0\" ref=\"nopTransactionTemplate\"/>-->\n" +
  "    <!--        <property name=\"querySpaceToDialectConfig\" value=\"@cfg:nop.dao.config.query-space-to-dialect|\"/>-->\n" +
  "    <!--    </bean>-->\n" +
  "\n" +
  "    <alias name=\"nopTransactionTemplate\" alias=\"nopDialectProvider\"/>\n" +
  "\n" +
  "    <bean id=\"nopTransactionalMethodInterceptor\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.dao.txn.interceptor.TransactionalMethodInterceptor\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopTransactionTemplate\"/>\n" +
  "        <ioc:pointcut annotations=\"io.nop.api.core.annotations.txn.Transactional\"\n" +
  "                      order=\"#{ApiConstants.INTERCEPTOR_PRIORITY_TRANSACTIONAL}\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_150
let beans_text_150 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Migration Engine: the programming API exports the facade interface, never the\n" +
  "         concrete implementation (the bean stays resolvable by its id as well).\n" +
  "         Lazy: with the startup entry disabled no engine instance is created; the CLI\n" +
  "         or the startup bean creates it on first request (D1) -->\n" +
  "    <bean id=\"nopMigrationEngine\" class=\"io.nop.db.migration.core.MigrationEngine\"\n" +
  "          ioc:type=\"io.nop.db.migration.api.IMigrationEngine\"\n" +
  "          lazy-init=\"true\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Migration File Scanner -->\n" +
  "    <bean id=\"nopMigrationFileScanner\" class=\"io.nop.db.migration.core.MigrationFileScanner\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Shared entry configuration: one binding of the WI9 configuration contract for\n" +
  "         the startup bean, the CLI and the programmatic API -->\n" +
  "    <bean id=\"nopMigrationEntryConfig\" class=\"io.nop.db.migration.core.MigrationEntryConfig\" lazy-init=\"true\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- The single context factory of every entry (no entry builds a MigrationContext\n" +
  "         itself) -->\n" +
  "    <bean id=\"nopMigrationContextFactory\" class=\"io.nop.db.migration.core.MigrationContextFactory\" lazy-init=\"true\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- The startup status carrier (D11): both fail and warn record the outcome -->\n" +
  "    <bean id=\"nopMigrationStartupStatus\" class=\"io.nop.db.migration.core.MigrationStartupStatus\"\n" +
  "          lazy-init=\"true\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Startup entry (D1/D2/D14): an ordinary IoC bean with @PostConstruct, not an\n" +
  "         ICoreInitializer. Its own switch is independent of the CLI's\n" +
  "         nop.db.migration.enabled. It runs after the ORM session factory, both schema\n" +
  "         initializers and the nop-orm schema owner arbiter (ioc:after of a bean that is\n" +
  "         disabled by its condition is safe: a missing target is not a resolved\n" +
  "         dependency). The force-init is required because lazy-init alone would not run\n" +
  "         the entry in START_LAZY startup mode -->\n" +
  "    <bean id=\"nopDbMigrationStartupInitializer\"\n" +
  "          class=\"io.nop.db.migration.initialize.DbMigrationStartupInitializer\" ioc:force-init=\"true\"\n" +
  "          ioc:after=\"nopOrmSessionFactory,io.nop.orm.initialize.DataBaseSchemaInitializer,io.nop.dbtool.core.initialize.DataBaseUpgradeInitializer,nopSchemaOwnerArbiter\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.db.migration.startup.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_151
let beans_text_151 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- 通过 ioc:after 确保在 DataBaseSchemaInitializer 完成数据库初始化后再执行 -->\n" +
  "    <bean id=\"io.nop.dbtool.core.initialize.DataBaseUpgradeInitializer\" ioc:type=\"@bean:id\"\n" +
  "          ioc:after=\"nopOrmSessionFactory,io.nop.orm.initialize.DataBaseSchemaInitializer\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.orm.db-differ.auto-upgrade-database\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_152
let beans_text_152 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\"\n" +
  ">\n" +
  "\n" +
  "    <bean id=\"io.nop.orm.geo.dialect.h2gis.H2GisInitializer\" ioc:type=\"@bean:id\" init-method=\"init\"\n" +
  "          ioc:before=\"nopOrmSessionFactory\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>org.h2gis.functions.factory.H2GISFunctions</on-class>\n" +
  "        </ioc:condition>\n" +
  "        <property name=\"querySpaceToDialectConfig\" value=\"@cfg:nop.dao.config.query-space-to-dialect|\" />\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_153
let beans_text_153 : String = "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  ">\n" +
  "\n" +
  "    <bean id=\"nopDataSource_test\"\n" +
  "          class=\"com.zaxxer.hikari.HikariDataSource\">\n" +
  "        <constructor-arg index=\"0\">\n" +
  "            <bean class=\"com.zaxxer.hikari.HikariConfig\">\n" +
  "                <property name=\"driverClassName\" value=\"org.h2.Driver\"/>\n" +
  "                <property name=\"jdbcUrl\" value=\"jdbc:h2:mem:test\"/>\n" +
  "                <property name=\"username\" value=\"sa\"/>\n" +
  "                <property name=\"password\" value=\"\"/>\n" +
  "                <property name=\"maximumPoolSize\" value=\"8\"/>\n" +
  "            </bean>\n" +
  "        </constructor-arg>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_154
let beans_text_154 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\" xmlns:c=\"http://www.springframework.org/schema/beans\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <x:config>\n" +
  "        <c:import class=\"io.nop.api.core.ApiConstants\"/>\n" +
  "    </x:config>\n" +
  "\n" +
  "    <bean id=\"nopSqlLibManager\" ioc:default=\"true\" class=\"io.nop.orm.sql_lib.SqlLibManager\"\n" +
  "          ioc:delay-method=\"delayInit\" lazy-init=\"true\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDefaultTransactionListener\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.orm.txn.OrmTransactionListener\">\n" +
  "        <property name=\"ormTemplate\" ref=\"nopOrmTemplate\" ioc:lazy-property=\"true\" />\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopOrmGlobalCacheConfig\" class=\"io.nop.commons.cache.CacheConfig\"\n" +
  "          ioc:config-prefix=\"nop.orm.global-cache\" ioc:default=\"true\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopOrmGlobalCacheProvider\" ioc:default=\"true\" class=\"io.nop.commons.cache.LocalCacheProvider\">\n" +
  "        <constructor-arg index=\"0\" value=\"orm-global-cache\"/>\n" +
  "        <constructor-arg index=\"1\" ref=\"nopOrmGlobalCacheConfig\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- plan 2320：分片策略注册表。读取nop.orm.shard JSON配置构建内置算法注册表；\n" +
  "         未配置时行为与EmptyShardSelector一致（零行为变更）。自定义SPI经同名bean覆盖\n" +
  "         （nop-auth app-test.beans.xml的MockShardSelector先例），SessionFactoryConfig的\n" +
  "         shardSelector属性经IoC by-type自动装配到该bean -->\n" +
  "    <bean id=\"nopShardSelector\" class=\"io.nop.dao.shard.ConfigShardSelector\" init-method=\"init\"\n" +
  "          ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopSequenceGenerator\" class=\"io.nop.dao.seq.UuidSequenceGenerator\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopOrmColumnBinderEnhancer\" class=\"io.nop.orm.factory.DefaultOrmColumnBinderEnhancer\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- WI8（plan 27）：IS [NOT] DISTINCT FROM 的 Oracle 族三节点展开 transformer——\n" +
  "         WI4 管线的第一个真实生产消费者。经 SessionFactoryConfig.eqlAstTransformer 默认注入\n" +
  "         （init 一次性注入 SessionFactoryImpl.defaultAstTransformer），自动获得缓存参与语义\n" +
  "         （非默认实例才绕过缓存）。无状态单例、确定性改写（缓存契约假设 3 满足）。 -->\n" +
  "    <bean id=\"nopOracleEqlAstTransformer\" class=\"io.nop.orm.eql.compile.OracleEqlAstTransformer\"\n" +
  "          ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopOrmSessionFactory\" class=\"io.nop.orm.factory.OrmSessionFactoryBean\"\n" +
  "          ioc:bean-method=\"getObject\" ioc:default=\"true\">\n" +
  "        <property name=\"name\" value=\"app-orm\"/>\n" +
  "        <property name=\"registerGlobalCache\" value=\"true\"/>\n" +
  "        <property name=\"sequenceGenerator\" ref=\"nopSequenceGenerator\" ioc:ignore-depends=\"true\"/>\n" +
  "        <property name=\"eqlAstTransformer\" ref=\"nopOracleEqlAstTransformer\"/>\n" +
  "\n" +
  "        <property name=\"daoListeners\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.orm.IOrmDaoListener\" ioc:ignore-depends=\"true\"/>\n" +
  "        </property>\n" +
  "\n" +
  "        <property name=\"interceptors\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.orm.IOrmInterceptor\" ioc:ignore-depends=\"true\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopOrmTemplate\" class=\"io.nop.orm.impl.OrmTemplateImpl\" ioc:default=\"true\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDaoProvider\" class=\"io.nop.orm.dao.OrmDaoProvider\" ioc:default=\"true\" init-method=\"register\">\n" +
  "        <property name=\"ormTemplate\" ref=\"nopOrmTemplate\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDataAuthEntityFilterProvider\" class=\"io.nop.orm.filter.DataAuthEntityFilterProvider\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopDataAuthChecker</on-bean>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopSingleSessionMethodInterceptor\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.orm.interceptor.SingleSessionMethodInterceptor\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopOrmTemplate\"/>\n" +
  "        <ioc:pointcut annotations=\"io.nop.api.core.annotations.orm.SingleSession\"\n" +
  "                      order=\"#{ApiConstants.INTERCEPTOR_PRIORITY_SINGLE_SESSION}\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "     <bean id=\"nopSingleSessionFunctionInvoker\" ioc:default=\"true\" class=\"io.nop.orm.utils.SingleSessionFunctionInvoker\"/>\n" +
  "\n" +
  "    <bean id=\"nopTransactionalFunctionInvoker\" class=\"io.nop.dao.utils.TransactionalFunctionInvoker\"/>\n" +
  "\n" +
  "    <!-- schema 演进路径唯一 owner 的仲裁器：读取三条路径开关与 nop.orm.schema-owner，\n" +
  "         在两条 initializer 之前完成一致性校验，并把只读解析结果暴露给启动入口等消费方。\n" +
  "         owner 冲突属配置错误，启动即失败（不静默选择其中一条路径） -->\n" +
  "    <bean id=\"nopSchemaOwnerArbiter\" class=\"io.nop.orm.schema.SchemaOwnerArbiter\"\n" +
  "          ioc:type=\"io.nop.orm.schema.ISchemaOwnerResolver\" ioc:force-init=\"true\"\n" +
  "          ioc:before=\"io.nop.orm.initialize.DataBaseSchemaInitializer,io.nop.dbtool.core.initialize.DataBaseUpgradeInitializer\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.orm.initialize.DataBaseSchemaInitializer\" ioc:type=\"@bean:id\" ioc:after=\"nopOrmSessionFactory\"\n" +
  "          ioc:force-init=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.orm.init-database-schema\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.orm.initialize.AddTenantColInitializer\" ioc:type=\"@bean:id\"\n" +
  "          ioc:after=\"nopOrmSessionFactory,io.nop.orm.initialize.DataBaseSchemaInitializer\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.orm.auto-add-tenant-col\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.orm.initialize.DataInitInitializer\" ioc:type=\"@bean:id\"\n" +
  "          ioc:after=\"nopOrmSessionFactory,io.nop.orm.initialize.DataBaseSchemaInitializer\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.orm.init-database-data\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.orm.sql_lib.dict.SqlLibDictLoader\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"nopDaoResourceNamespaceHandler\" class=\"io.nop.orm.resource.DaoResourceNamespaceHandler\"\n" +
  "          init-method=\"register\" destroy-method=\"unregister\"\n" +
  "          ioc:force-init=\"true\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_155
let beans_text_155 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "<!--    <bean id=\"io.nop.file.quarkus.web.QuarkusFileService\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>-->\n" +
  "</beans>"

///|
///文本常量 beans_text_156
let beans_text_156 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns:feature=\"feature\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  ">\n" +
  "\n" +
  "    <bean id=\"nopDataSourceFactory\" class=\"io.nop.quarkus.core.dao.AgroalDataSourceFactory\">\n" +
  "        <ioc:condition>\n" +
  "            <missing-class>com.zaxxer.hikari.HikariDataSource</missing-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.quarkus.core.dao.AgroalDataSourceFactoryBean\" ioc:type=\"@bean:id\" name=\"nopDataSource\"\n" +
  "          feature:off=\"nop.datasource.disabled || nop.dao.use-parent-data-source\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.datasource.enabled\" enableIfMissing=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"config\">\n" +
  "            <bean class=\"io.nop.dao.jdbc.datasource.DataSourceConfig\" ioc:config-prefix=\"nop.datasource\">\n" +
  "                <property name=\"metricsEnabled\" value=\"@cfg:nop.datasource.metrics-enabled|true\"/>\n" +
  "                <property name=\"maxSize\" value=\"@cfg:nop.datasource.max-size|8\"/>\n" +
  "                <property name=\"minSize\" value=\"@cfg:nop.datasource.min-size|4\"/>\n" +
  "                <property name=\"driverClassName\" value=\"\u{24}{nop.datasource.driver-class-name}\"/>\n" +
  "                <property name=\"jdbcUrl\" value=\"\u{24}{nop.datasource.jdbc-url}\"/>\n" +
  "                <property name=\"username\" value=\"\u{24}{nop.datasource.username}\"/>\n" +
  "                <property name=\"password\" value=\"\u{24}{nop.datasource.password:}\"/>\n" +
  "                <property name=\"connectionTimeout\" value=\"@cfg:nop.datasource.connection-timeout|10000\"/>\n" +
  "                <property name=\"idleTimeout\" value=\"@cfg:nop.datasource.idle-timeout|600000\"/>\n" +
  "                <property name=\"maxLifetime\" value=\"@cfg:nop.datasource.max-lifetime|3600000\"/>\n" +
  "            </bean>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_157
let beans_text_157 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopChartImageProvider\" class=\"io.nop.chart.report.ExcelChartImageProvider\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_158
let beans_text_158 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopReportEngine\"\n" +
  "          class=\"io.nop.report.core.engine.ReportEngine\">\n" +
  "        <property name=\"renderers\">\n" +
  "            <ioc:collect-beans as-map=\"true\" name-prefix=\"nopReportRenderer_\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopReportRenderer_xlsx\" class=\"io.nop.report.core.engine.renderer.XlsxReportRendererFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportRenderer_html\" class=\"io.nop.excel.renderer.HtmlReportRendererFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportRenderer_shtml\" class=\"io.nop.excel.renderer.SimpleHtmlReportRendererFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportRenderer_csv\" class=\"io.nop.report.core.engine.renderer.CsvReportRendererFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportRenderer_fods\" class=\"io.nop.report.core.engine.renderer.FodsReportRendererFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportRenderer_rtf\" class=\"io.nop.report.core.engine.renderer.RtfReportRendererFactory\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_159
let beans_text_159 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_160
let beans_text_160 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "    <bean id=\"io.nop.report.demo.biz.ReportDemoBizModel\" ioc:type=\"@bean:id\" />\n" +
  "</beans>"

///|
///文本常量 beans_text_161
let beans_text_161 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\"\n" +
  ">\n" +
  "\n" +
  "    <bean id=\"nopReportExtInitializer\" ioc:force-init=\"true\"\n" +
  "          class=\"io.nop.report.ext.ReportExtInitializer\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_162
let beans_text_162 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopReportRenderer_pdf\" class=\"io.nop.report.pdf.renderer.PdfReportRendererFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportRenderer_png\" class=\"io.nop.report.pdf.renderer.PngReportRendererFactory\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_163
let beans_text_163 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.report.service.entity.NopReportDefinitionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopReportDefinition\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.report.biz.INopReportDefinitionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopReportDefinition\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.report.service.entity.NopReportDatasetBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopReportDataset\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.report.biz.INopReportDatasetBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopReportDataset\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.report.service.entity.NopReportDatasourceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopReportDatasource\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.report.biz.INopReportDatasourceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopReportDatasource\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.report.service.entity.NopReportDefinitionAuthBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopReportDefinitionAuth\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.report.biz.INopReportDefinitionAuthBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopReportDefinitionAuth\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.report.service.entity.NopReportDatasetRefBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopReportDatasetRef\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.report.biz.INopReportDatasetRefBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopReportDatasetRef\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.report.service.entity.NopReportResultFileBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopReportResultFile\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.report.biz.INopReportResultFileBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopReportResultFile\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.report.service.entity.NopReportSubDatasetBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopReportSubDataset\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.report.biz.INopReportSubDatasetBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopReportSubDataset\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.report.service.entity.NopReportDatasourceAuthBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopReportDatasourceAuth\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.report.biz.INopReportDatasourceAuthBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopReportDatasourceAuth\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_164
let beans_text_164 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "<import resource=\"report-auth.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_165
let beans_text_165 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopReportAuthChecker\"\n" +
  "          class=\"io.nop.report.service.auth.NopReportAuthChecker\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportFormBizModel\"\n" +
  "          class=\"io.nop.report.service.form.NopReportFormBizModel\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportDataSecurityProvider\"\n" +
  "          class=\"io.nop.report.service.security.NopReportDataSecurityProvider\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportResultCache\"\n" +
  "          class=\"io.nop.report.service.cache.NopReportResultCache\"/>\n" +
  "\n" +
  "    <bean id=\"nopReportCacheBizModel\"\n" +
  "          class=\"io.nop.report.service.cache.NopReportCacheBizModel\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_166
let beans_text_166 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_167
let beans_text_167 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_168
let beans_text_168 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_engine.beans.xml\"/>\n" +
  "\n" +
  "    <!-- Retry Record Store -->\n" +
  "    <bean id=\"io.nop.retry.engine.store.IRetryRecordStore\"\n" +
  "          class=\"io.nop.retry.engine.store.RetryRecordStoreImpl\"/>\n" +
  "\n" +
  "    <!-- Retry Scanner -->\n" +
  "    <bean id=\"io.nop.retry.engine.scanner.IRetryScanner\"\n" +
  "          class=\"io.nop.retry.engine.scanner.RetryScannerImpl\"/>\n" +
  "\n" +
  "    <!-- Retry Engine -->\n" +
  "    <bean id=\"io.nop.retry.engine.impl.RetryEngineImpl\"\n" +
  "          class=\"io.nop.retry.engine.impl.RetryEngineImpl\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_169
let beans_text_169 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Mock RpcServiceInvoker for testing, override default with primary -->\n" +
  "    <bean id=\"io.nop.api.core.rpc.IRpcServiceInvoker\" primary=\"true\"\n" +
  "          class=\"io.nop.retry.engine.impl.MockRpcServiceInvoker\"/>\n" +
  "\n" +
  "\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_170
let beans_text_170 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.retry.service.entity.NopRetryPolicyBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopRetryPolicy\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.retry.biz.INopRetryPolicyBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopRetryPolicy\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.retry.service.entity.NopRetryRecordBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopRetryRecord\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.retry.biz.INopRetryRecordBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopRetryRecord\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.retry.service.entity.NopRetryAttemptBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopRetryAttempt\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.retry.biz.INopRetryAttemptBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopRetryAttempt\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.retry.service.entity.NopRetryDeadLetterBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopRetryDeadLetter\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.retry.biz.INopRetryDeadLetterBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopRetryDeadLetter\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_171
let beans_text_171 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_172
let beans_text_172 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Mock RpcServiceInvoker for testing, override default with primary.\n" +
  "         修正（plan 2386）：原指向 io.nop.retry.engine.impl.MockRpcServiceInvoker，\n" +
  "         该类在 nop-retry-engine 的 test 源集，本模块类路径不可达。 -->\n" +
  "    <bean id=\"io.nop.api.core.rpc.IRpcServiceInvoker\" primary=\"true\"\n" +
  "          class=\"io.nop.retry.service.test.MockRpcServiceInvoker\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_173
let beans_text_173 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.rule.core.service.RuleServiceSpi\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.rule.core.service.impl.RuleServiceImpl\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_174
let beans_text_174 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <import resource=\"_api-impl.beans.xml\" />\n" +
  "\n" +
  "    <bean id=\"nopRuleManager\" class=\"io.nop.rule.core.execute.RuleManager\" />\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_175
let beans_text_175 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_176
let beans_text_176 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopDaoRuleModelLoader\" class=\"io.nop.rule.dao.model.DaoRuleModelLoader\">\n" +
  "\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_177
let beans_text_177 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.rule.service.entity.NopRuleDefinitionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopRuleDefinition\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.rule.biz.INopRuleDefinitionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopRuleDefinition\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.rule.service.entity.NopRuleNodeBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopRuleNode\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.rule.biz.INopRuleNodeBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopRuleNode\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.rule.service.entity.NopRuleRoleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopRuleRole\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.rule.biz.INopRuleRoleBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopRuleRole\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.rule.service.entity.NopRuleLogBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopRuleLog\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.rule.biz.INopRuleLogBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopRuleLog\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_178
let beans_text_178 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_179
let beans_text_179 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "  Container-level matrix of the WI9 entry wiring (Phase 6).\n" +
  "\n" +
  "  It imports the production module beans (startup entry, engine facade, shared context\n" +
  "  factory, entry configuration, startup status) and declares:\n" +
  "\n" +
  "  - the production schema owner arbiter with its real class and its real ioc:before\n" +
  "    ordering (the class lives in nop-orm, the owning module);\n" +
  "  - order probes that reuse the production bean ids of the two schema initializers and\n" +
  "    mirror their conditions and ordering, so the container proves the declared edges\n" +
  "    without executing the heavy ORM/dbtool initializers (their own behaviour is owned by\n" +
  "    nop-orm / nop-dbtool tests);\n" +
  "  - one H2 JDBC seam for the tests (the entry only ever puts an IJdbcTemplate into the\n" +
  "    MigrationContext).\n" +
  "\n" +
  "  The file is a test resource: it is never part of the application beans.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <import resource=\"/nop/db-migration/beans/default.beans.xml\"/>\n" +
  "\n" +
  "    <!-- The nop-orm arbiter: real class, real ordering (before both schema initializers) -->\n" +
  "    <bean id=\"nopSchemaOwnerArbiter\" class=\"io.nop.orm.schema.SchemaOwnerArbiter\"\n" +
  "          ioc:type=\"io.nop.orm.schema.ISchemaOwnerResolver\" ioc:force-init=\"true\"\n" +
  "          ioc:before=\"io.nop.orm.initialize.DataBaseSchemaInitializer,io.nop.dbtool.core.initialize.DataBaseUpgradeInitializer\"/>\n" +
  "\n" +
  "    <!-- Order probe with the production ORM init bean id and condition -->\n" +
  "    <bean id=\"io.nop.orm.initialize.DataBaseSchemaInitializer\"\n" +
  "          class=\"io.nop.cli.dbmigration.EntryOrderProbe\" ioc:force-init=\"true\">\n" +
  "        <property name=\"name\" value=\"orm-init\"/>\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.orm.init-database-schema\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Order probe with the production dbtool upgrade bean id, condition and ioc:after -->\n" +
  "    <bean id=\"io.nop.dbtool.core.initialize.DataBaseUpgradeInitializer\"\n" +
  "          class=\"io.nop.cli.dbmigration.EntryOrderProbe\" ioc:force-init=\"true\"\n" +
  "          ioc:after=\"io.nop.orm.initialize.DataBaseSchemaInitializer\">\n" +
  "        <property name=\"name\" value=\"dbtool-upgrade\"/>\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.orm.db-differ.auto-upgrade-database\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- The JDBC seam used by the entry tests: a fresh H2 in-memory database per container -->\n" +
  "    <bean id=\"testJdbcSupport\" class=\"io.nop.cli.dbmigration.TestJdbcSupport\" destroy-method=\"close\"/>\n" +
  "    <bean id=\"nopJdbcTemplate\" factory-bean=\"testJdbcSupport\" factory-method=\"getJdbcTemplate\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_180
let beans_text_180 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/beans.xdef\">\n" +
  "    <import resource=\"/nop/db-migration/beans/default.beans.xml\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_181
let beans_text_181 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopSearchEngineBizModel\" class=\"io.nop.search.core.biz.SearchEngineBizModel\" />\n" +
  "</beans>"

///|
///文本常量 beans_text_182
let beans_text_182 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopSearchEngine\" class=\"io.nop.search.lucene.LuceneSearchEngine\" ioc:default=\"true\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <ioc:config id=\"nopLuceneConfig\" class=\"io.nop.search.lucene.LuceneConfig\"\n" +
  "                ioc:config-prefix=\"nop.search\" ioc:default=\"true\">\n" +
  "    </ioc:config>\n" +
  "</beans>"

///|
///文本常量 beans_text_183
let beans_text_183 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopAuthTokenProvider\" class=\"io.nop.auth.core.jwt.JwtAuthTokenProvider\"\n" +
  "           ioc:default=\"true\">\n" +
  "        <property name=\"encKey\" value=\"@cfg:nop.auth.jwt.enc-key|\"/>\n" +
  "        <property name=\"issuer\" value=\"@cfg:nop.auth.jwt.issuer|nop\"/>\n" +
  "        <property name=\"audience\" value=\"@cfg:nop.auth.jwt.audience|nop\"/>\n" +
  "        <property name=\"legacyTokenGraceSeconds\" value=\"@cfg:nop.auth.jwt.legacy-token-grace-seconds|0\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopPasswordPolicy\" class=\"io.nop.auth.core.password.DefaultPasswordPolicy\" ioc:default=\"true\">\n" +
  "        <!--\n" +
  "            缺省只保留最小基线（minLength=8 + 至少 1 个特殊字符）。\n" +
  "            需要更强策略（大写/小写/数字/更长长度）时通过同名配置项启用，例如生产环境可设：\n" +
  "            nop.auth.password.min-length=12, nop.auth.password.need-upper-case=1 等。\n" +
  "            默认用户种子（nop/123）走 encodePassword 直接落库，不经过策略校验，因此不会被锁定。\n" +
  "        -->\n" +
  "        <property name=\"upperCaseCount\" value=\"@cfg:nop.auth.password.need-upper-case|0\"/>\n" +
  "        <property name=\"lowerCaseCount\" value=\"@cfg:nop.auth.password.need-lower-case|0\"/>\n" +
  "        <property name=\"digitCount\" value=\"@cfg:nop.auth.password.need-digits|0\"/>\n" +
  "        <property name=\"specialCharCount\" value=\"@cfg:nop.auth.password.need-special-char|1\"/>\n" +
  "        <property name=\"minLength\" value=\"@cfg:nop.auth.password.min-length|8\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "\n" +
  "    <bean id=\"nopBCryptPasswordEncoder\" class=\"io.nop.auth.core.password.BCryptPasswordEncoder\"\n" +
  "          autowire-candidate=\"false\"/>\n" +
  "\n" +
  "    <bean id=\"nopSHA256PasswordEncoder\" class=\"io.nop.auth.core.password.SHA256PasswordEncoder\"\n" +
  "          autowire-candidate=\"false\"/>\n" +
  "\n" +
  "    <bean id=\"nopPasswordEncoder\" class=\"io.nop.auth.core.password.CompositePasswordEncoder\" ioc:default=\"true\">\n" +
  "        <property name=\"firstEncoder\" ref=\"nopSHA256PasswordEncoder\"/>\n" +
  "        <property name=\"secondEncoder\" ref=\"nopBCryptPasswordEncoder\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopSessionIdGenerator\"\n" +
  "          class=\"io.nop.auth.core.login.RandomSessionIdGenerator\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopUserContextCache\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.auth.core.login.LocalUserContextCache\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- 登录失败计数 store（plan 2274 Phase 2）：Local 注册于 core（auth-core-only 部署可装配）；\n" +
  "         Redis 实现注册于 nop-auth-service（collect-beans 跨文件收集），经\n" +
  "         nop.auth.login-attempt.store-type 选择（auth-service.beans.xml 的 provider）。 -->\n" +
  "    <bean id=\"nopLoginAttemptStore_local\" class=\"io.nop.auth.core.login.LocalLoginAttemptStore\"\n" +
  "          autowire-candidate=\"false\" lazy-init=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.auth.core.login.UserContextConfig\" ioc:type=\"@bean:id\"\n" +
  "          ioc:config-prefix=\"nop.auth.user-context-config\"/>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_184
let beans_text_184 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.file.core.NopFileStoreBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopFileStore</on-bean>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"fileStore\" ref=\"nopFileStore\" />\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_185
let beans_text_185 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopGraphQLEngine\" class=\"io.nop.graphql.core.engine.GraphQLEngine\">\n" +
  "        <property name=\"executionInvoker\">\n" +
  "            <ref bean=\"nopSingleSessionFunctionInvoker\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"operationInvoker\">\n" +
  "            <ref bean=\"nopGraphQLOperationInvoker\" ioc:optional=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"enableActionAuth\" value=\"@cfg:nop.auth.enable-action-auth|false\"/>\n" +
  "\n" +
  "        <!-- 与ApiConfigs中的常量定义保持一致 -->\n" +
  "        <property name=\"enableDataAuth\" value=\"@cfg:nop.auth.enable-data-auth|false\"/>\n" +
  "\n" +
  "        <property name=\"graphQLHook\" ref=\"nopMetricsGraphQLHook\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopJsonRpcService\" class=\"io.nop.graphql.core.jsonrpc.JsonRpcService\"/>\n" +
  "\n" +
  "    <bean id=\"nopMetricsGraphQLHook\" class=\"io.nop.graphql.core.engine.MetricsGraphQLHook\"/>\n" +
  "\n" +
  "    <bean id=\"nopGraphQLOperationInvoker\" class=\"io.nop.commons.functional.ChainedAsyncFunctionInvoker\">\n" +
  "        <constructor-arg index=\"0\">\n" +
  "            <list ioc:exclude-null=\"true\">\n" +
  "                <ref bean=\"nopGraphQLAuditOperationInvoker\"/>\n" +
  "                <ref bean=\"nopGraphQLTransactionOperationInvoker\" ioc:optional=\"true\"/>\n" +
  "                <!-- plan 2598 Phase 3：录制采集器可选槽位（nop.devtools.recorder.enabled 门控，\n" +
  "                     未启用时 bean 不存在，optional ref 解析为 null 被 exclude-null 剔除） -->\n" +
  "                <ref bean=\"nopRecordingOperationInvoker\" ioc:optional=\"true\"/>\n" +
  "            </list>\n" +
  "        </constructor-arg>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopGraphQLAuditOperationInvoker\" class=\"io.nop.graphql.core.audit.GraphQLAuditOperationInvoker\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopGraphQLAuditer\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopGraphQLAuditer\" class=\"io.nop.graphql.core.audit.DefaultGraphQLAuditer\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- R1.10 / P1-2.6-001：action 级事务装饰器（mutation 默认事务，对齐 owner doc 契约）。\n" +
  "         on-bean 守卫：无 nop-dao 的 IoC 环境豁免（transactionTemplate 不存在）。 -->\n" +
  "    <bean id=\"nopTransactionActionDecoratorCollector\"\n" +
  "          class=\"io.nop.biz.decorator.TransactionActionDecoratorCollector\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopTransactionTemplate</on-bean>\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopTransactionTemplate\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- observability-analysis-fusion WI2（Plan 2634）：biz action 触达 span 装饰器。\n" +
  "         TraceFacade/TraceAttributes 静态可用，无 on-bean 守卫需求。 -->\n" +
  "    <bean id=\"nopTraceBizActionDecoratorCollector\"\n" +
  "          class=\"io.nop.biz.decorator.TraceBizActionDecoratorCollector\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopGraphQLTransactionOperationInvoker\"\n" +
  "          class=\"io.nop.graphql.core.engine.GraphQLTransactionOperationInvoker\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopTransactionalFunctionInvoker</on-bean>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <!--                <property name=\"singleSessionInvoker\" ref=\"nopSingleSessionFunctionInvoker\" />-->\n" +
  "        <property name=\"transactionalInvoker\" ref=\"nopTransactionalFunctionInvoker\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopBizObjectManager\" class=\"io.nop.biz.impl.BizObjectManager\" ioc:default=\"true\" ioc:delay-method=\"delayInit\">\n" +
  "        <property name=\"bizModelBeans\">\n" +
  "            <!-- BizModel和BizObjectManager会循环依赖，这里打破循环 -->\n" +
  "            <ioc:collect-beans by-annotation=\"io.nop.api.core.annotations.biz.BizModel\" ioc:ignore-depends=\"true\"\n" +
  "                               only-concrete-classes=\"true\"/>\n" +
  "        </property>\n" +
  "        <property name=\"bizInitializers\">\n" +
  "            <ioc:collect-beans only-concrete-classes=\"true\" ioc:ignore-depends=\"true\"\n" +
  "                               by-type=\"io.nop.graphql.core.biz.IGraphQLBizInitializer\"/>\n" +
  "        </property>\n" +
  "\n" +
  "        <property name=\"schemaInitializers\">\n" +
  "            <ioc:collect-beans only-concrete-classes=\"true\"\n" +
  "                               by-type=\"io.nop.graphql.core.biz.IGraphQLSchemaInitializer\"/>\n" +
  "        </property>\n" +
  "\n" +
  "        <property name=\"actionDecoratorCollectors\">\n" +
  "            <ioc:collect-beans only-concrete-classes=\"true\" ioc:ignore-depends=\"true\"\n" +
  "                               by-type=\"io.nop.biz.decorator.IActionDecoratorCollector\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopCrudBizInitializer\" class=\"io.nop.biz.crud.CrudBizInitializer\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopDaoProvider</on-bean>\n" +
  "        </ioc:condition>\n" +
  "        <!-- 与nopBizObjectManager的收集方式保持一致，否则base=crud的动态biz对象装配不到装饰器链 -->\n" +
  "        <property name=\"decoratorCollectors\">\n" +
  "            <ioc:collect-beans only-concrete-classes=\"true\" ioc:ignore-depends=\"true\"\n" +
  "                               by-type=\"io.nop.biz.decorator.IActionDecoratorCollector\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopCrudToolProvider\" class=\"io.nop.biz.crud.CrudToolProvider\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopDaoProvider</on-bean>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopBizAuthChecker\" class=\"io.nop.biz.impl.DefaultBizAuthChecker\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopOrmBizInitializer\" class=\"io.nop.graphql.orm.OrmBizInitializer\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopOrmTemplate</on-bean>\n" +
  "            <on-class>io.nop.graphql.orm.OrmBizInitializer</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.biz.dict.DictProviderBizModel\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.graphql.core.web.SysBizModel\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    BizModel模型初始化时需要校验obj字典是否有效，因此需要注册对应的DictLoader。为了避免并行初始化报错，这里还需要强制指定依赖于ormTemplate\n" +
  "    -->\n" +
  "    <bean id=\"nopObjDictLoader\" class=\"io.nop.biz.dict.ObjDictLoader\" ioc:before=\"nopBizObjectManager\"\n" +
  "          depends-on=\"nopOrmTemplate\">\n" +
  "        <ioc:condition>\n" +
  "            <on-bean>nopOrmTemplate</on-bean>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopContextHttpServerFilter\" class=\"io.nop.http.api.server.ContextHttpServerFilter\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.http.api.server.ContextHttpServerFilter</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopCoreInitializationGuardFilter\" class=\"io.nop.http.server.filters.CoreInitializationGuardFilter\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.http.server.filters.CoreInitializationGuardFilter</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDevDocBizModel\" class=\"io.nop.biz.dev.DevDocBizModel\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.debug\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.biz.dev.DevToolBizModel\" ioc:type=\"@bean:id\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.debug\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDevStatBizModel\" class=\"io.nop.biz.dev.DevStatBizModel\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.biz.stat.enabled\" enableIfMissing=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopQueryBeanArgsNormalizer\" ioc:default=\"true\" class=\"io.nop.biz.crud.QueryBeanArgsNormalizer\"/>\n" +
  "\n" +
  "    <bean id=\"nopFilterArgsNormalizer\" class=\"io.nop.biz.crud.FilterArgsNormalizer\"/>\n" +
  "\n" +
  "    <bean id=\"nopGlobalQueryTransformer\" ioc:default=\"true\" class=\"io.nop.biz.impl.EmptyQueryTransformer\"/>\n" +
  "\n" +
  "    <bean id=\"nopDummyGraphQLArgsNormalizer\" class=\"io.nop.graphql.core.reflection.DummyGraphQLArgsNormalizer\"/>\n" +
  "\n" +
  "    <!-- 2.3-C4-001（plan 2551 裁定 A）：xbiz 异步 action 缺省工作执行器——此前该名全仓无定义\n" +
  "         （BizConstants.DEFAULT_WORK_EXECUTOR_NAME 为唯一出现点），未声明 executor 的异步 action\n" +
  "         按名解析即确定性失败。薄包装委托平台 globalWorker（不新建线程池）；bizSequential 动作须\n" +
  "         显式声明分区执行器（启动期类型校验 fail-fast，见 BizActionService.validateExecutors）。 -->\n" +
  "    <!-- 2.3-C4-005（plan 2551 裁定 E）：下载临时文件兜底对账——周期扫描 temp:/download 整树，\n" +
  "         删除超 nop.download.temp-max-age 遗留文件（interval ≤0 显式关档）。 -->\n" +
  "    <bean id=\"nopDownloadTempReconciler\"\n" +
  "          class=\"io.nop.biz.download.DownloadTempReconciler\"\n" +
  "          ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopDefaultWorkExecutor\"\n" +
  "          class=\"io.nop.biz.service.DefaultWorkExecutor\"\n" +
  "          ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- 2.3-C4-001（plan 2551 closure audit Major-2 接线闭环）：执行器启动期校验挂接——\n" +
  "         depends-on nopBizObjectManager 保证 biz 模型装载后校验。\n" +
  "         ioc:init-order=200 将本 bean 排到默认层（100）之后：容器内存在既有环\n" +
  "         nopBizObjectManager <-> nopDynCodeGen（tenantBizModelProvider 按类型注入\n" +
  "         bizObjectManager 按引用注入，allow-cycle 容忍），同层 breakLoop 破环后\n" +
  "         depends-on 声明顺序可能被校验（bean-order-constraint-violated）判违例；\n" +
  "         跨层排序保证 nopBizObjectManager 恒先于本 bean，约束恒可满足。 -->\n" +
  "    <bean id=\"nopBizExecutorStartupValidator\"\n" +
  "          class=\"io.nop.biz.service.BizExecutorStartupValidator\"\n" +
  "          ioc:default=\"true\" ioc:init-order=\"200\" depends-on=\"nopBizObjectManager\"/>\n" +
  "\n" +
  "    <bean id=\"nopRpcServiceOnGraphQL\" class=\"io.nop.graphql.core.rpc.RpcServiceOnGraphQL\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopGraphQLEngine\"/>\n" +
  "        <constructor-arg index=\"1\" value=\"ROOT\"/>\n" +
  "        <constructor-arg index=\"2\">\n" +
  "            <ioc:collect-beans only-concrete-classes=\"true\"\n" +
  "                               name-prefix=\"nopRpcServiceOnGraphQLInterceptor_\"/>\n" +
  "        </constructor-arg>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_186
let beans_text_186 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!-- 所有_service.beans.xml都从这个文件继承 -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "</beans>"

///|
///文本常量 beans_text_187
let beans_text_187 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"MyBeanBizModel\"\n" +
  "          class=\"io.nop.biz.crud.DynamicCrudBizModel\">\n" +
  "        <property name=\"bizObjName\" value=\"MyBean\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"MyObjectBizModel\" class=\"io.nop.biz.impl.MyObjectBizModel\" />\n" +
  "</beans>"

///|
///文本常量 beans_text_188
let beans_text_188 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <!-- plan 2646 Phase 3（T-2）：TraceBizActionDecoratorCollector 经 IoC 容器装配，\n" +
  "         nop.trace.biz-span.enabled 配置键必须经 @InjectValue 注入（生产 biz-defaults\n" +
  "         装配亦无该键的 property，@InjectValue 是唯一注入路径）。 -->\n" +
  "    <bean id=\"testTraceBizActionDecoratorCollector\"\n" +
  "          class=\"io.nop.biz.decorator.TraceBizActionDecoratorCollector\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_189
let beans_text_189 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopGatewayHttpFilter\" class=\"io.nop.gateway.http.GatewayHttpFilter\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.gateway.http-filter.enabled\" />\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"executionInvoker\" ref=\"nopSingleSessionFunctionInvoker\" />\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopGatewayLogger\" class=\"io.nop.gateway.core.interceptor.Slf4jGatewayLogger\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.gateway.logging.enabled\" />\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopLoggingGatewayInterceptor\" class=\"io.nop.gateway.core.interceptor.LoggingInterceptor\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.gateway.logging.enabled\" />\n" +
  "        </ioc:condition>\n" +
  "        <constructor-arg index=\"0\" ref=\"nopGatewayLogger\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- AI Backend Message Converters — 命名约定 nopBackendMessageConverter_{AiBackendType}，\n" +
  "         由 AiBackendMessageConverter.getConverter() 按 bean 名查找。\n" +
  "         DeepSeek/Gemini 在本模块提供；OpenAI/Claude/Ollama 等方言式转换由 nop-ai-gateway 模块的\n" +
  "         AiDialectBackendMessageConverter 注册。 -->\n" +
  "    <bean id=\"nopBackendMessageConverter_DEEPSEEK\"\n" +
  "          class=\"io.nop.gateway.conversion.ai.DeepSeekMessageConverter\"\n" +
  "          ioc:type=\"io.nop.gateway.conversion.IBackendMessageConverter\"\n" +
  "          ioc:default=\"true\" />\n" +
  "\n" +
  "    <bean id=\"nopBackendMessageConverter_GEMINI\"\n" +
  "          class=\"io.nop.gateway.conversion.ai.GeminiMessageConverter\"\n" +
  "          ioc:type=\"io.nop.gateway.conversion.IBackendMessageConverter\"\n" +
  "          ioc:default=\"true\" />\n" +
  "\n" +
  "    <!-- AI Gateway 拦截器 -->\n" +
  "    <!-- API Key 认证：validKeys 从应用配置 nop.gateway.ai-auth.valid-keys 读取（逗号分隔），\n" +
  "         未配置时为空集合 = 拒绝所有请求（fail-closed）。禁止在此硬编码任何默认 key（CWE-798）。\n" +
  "         tokenResolvers 按 ioc:collect-beans 收集全容器 IGatewayTokenResolver 实现\n" +
  "         （plan 2672 WI4：实现在 nop-ai-gateway，按 ioc:sort-order 决定链注册序）；\n" +
  "         无任何实现注册时为空列表 = 纯 validKeys 白名单行为（单用户零回归）。\n" +
  "         E-3 实测缺陷修复（2026-12-24）：不得加 only-concrete-classes=\"true\"——resolver\n" +
  "         实现经 ioc:type 声明为接口类型，BeanDefinition.isConcreteClass() 只看 beanTypes\n" +
  "         （ioc:type 覆盖后 = 接口，不含实现类），接口类型 → isConcreteClass()=false →\n" +
  "         被该开关过滤，部署面 resolver 链恒为空（G-2 式 live 缺陷，E-3 C1 用例捕获；\n" +
  "         回归钉子 = nop-ai-gateway TestTokenResolverBeansWiring）。 -->\n" +
  "    <bean id=\"nopAiAuthGatewayInterceptor\"\n" +
  "          class=\"io.nop.gateway.core.interceptor.AiAuthGatewayInterceptor\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <property name=\"validKeys\" value=\"@cfg:nop.gateway.ai-auth.valid-keys|\" />\n" +
  "        <property name=\"tokenResolvers\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.gateway.core.auth.IGatewayTokenResolver\"\n" +
  "                               ioc:ignore-depends=\"true\" />\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopAiRateLimitGatewayInterceptor\"\n" +
  "          class=\"io.nop.gateway.core.interceptor.AiRateLimitGatewayInterceptor\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <property name=\"capacity\" value=\"10\" />\n" +
  "        <property name=\"refillRate\" value=\"1\" />\n" +
  "        <property name=\"refillIntervalMs\" value=\"1000\" />\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopAiFailoverGatewayInterceptor\"\n" +
  "          class=\"io.nop.gateway.core.interceptor.AiFailoverGatewayInterceptor\"\n" +
  "          ioc:default=\"true\">\n" +
  "        <property name=\"fallbackUrls\">\n" +
  "            <list />\n" +
  "        </property>\n" +
  "        <property name=\"maxRetries\" value=\"3\" />\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_190
let beans_text_190 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <!-- 测试辅助：为 AiFailoverGatewayInterceptor 的按类型自动装配提供 IHttpClient 占位 bean -->\n" +
  "    <bean id=\"nopTestHttpClient\"\n" +
  "          class=\"io.nop.gateway.support.NoopHttpClientFactory\"\n" +
  "          factory-method=\"noopClient\" />\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_191
let beans_text_191 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopGraphqlSubscriptionManager\" class=\"io.nop.graphql.core.subscription.GraphQLSubscriptionManager\"\n" +
  "          ioc:type=\"@bean:id\" ioc:default=\"true\">\n" +
  "        <property name=\"messageService\" ref=\"nopMessageService\"/>\n" +
  "        <property name=\"maxActiveSubscriptions\" value=\"@cfg:nop.graphql.subscription.max-active|1000\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_192
let beans_text_192 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\" xmlns:feature=\"feature\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopGrpcAutoRegistration\" class=\"io.nop.cluster.naming.AutoRegistration\"\n" +
  "          feature:on=\"nop.cluster.registration.enabled\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.cluster.naming.AutoRegistration</on-class>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"addr\" value=\"@cfg:nop.server.addr|\"/>\n" +
  "        <property name=\"port\" value=\"@cfg:nop.server.grpc-port|9000\"/>\n" +
  "        <property name=\"serviceName\" value=\"\u{24}{nop.application.name}-grpc\"/>\n" +
  "        <property name=\"tags\" value=\"@cfg:nop.cluster.registration.tags|\"/>\n" +
  "        <property name=\"metadata\">\n" +
  "            <map>\n" +
  "                <entry key=\"version\" value=\"@cfg:nop.application.version|1.0.0\"/>\n" +
  "                <entry key=\"group\" value=\"@cfg:nop.application.group|default\"/>\n" +
  "                <entry key=\"zone\" value=\"@cfg:nop.application.zone|\"/>\n" +
  "                <entry key=\"kind\" value=\"grpc\"/>\n" +
  "            </map>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopGrpcServer\" class=\"io.nop.graphql.grpc.server.GrpcServer\">\n" +
  "        <property name=\"config\" ref=\"nopGrpcServerConfig\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopGrpcSchemaManager\" class=\"io.nop.graphql.grpc.server.ServiceSchemaManager\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopGrpcStatusMapping\" class=\"io.nop.graphql.grpc.status.GrpcStatusMapping\"/>\n" +
  "\n" +
  "    <ioc:config id=\"nopGrpcServerConfig\" class=\"io.nop.graphql.grpc.server.GrpcServerConfig\"\n" +
  "                ioc:config-prefix=\"nop.grpc.server\">\n" +
  "        <property name=\"port\" value=\"@cfg:nop.server.grpc-port|9000\"/>\n" +
  "    </ioc:config>\n" +
  "\n" +
  "    <bean id=\"nopDevDocGrpcBizModel\" class=\"io.nop.graphql.grpc.service.DevDocGrpcBizModel\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.debug\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopDevModelGrpcBizModel\" class=\"io.nop.graphql.grpc.service.DevModelGrpcBizModel\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.dev-model.enabled\" enableIfMissing=\"false\" enableIfDebug=\"true\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_193
let beans_text_193 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <bean id=\"GreeterBizModel\" class=\"io.nop.graphql.grpc.biz.GreeterBizModel\">\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_194
let beans_text_194 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopBaseMapper\" class=\"io.nop.spring.delta.mybatis.NopMapperFactoryBean\"\n" +
  "          abstract=\"true\" lazy-init=\"true\">\n" +
  "        <property name=\"sqlSessionTemplate\" ref=\"sqlSessionTemplate\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_195
let beans_text_195 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.file.spring.web.SpringFileService\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_196
let beans_text_196 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "    Connector SPI factory beans for the nop-batch bridge connector family (item 19 / P-REQ-28).\n" +
  "    Loaded only by explicit container assembly (StreamConnectorCatalog / BeanContainerBuilder);\n" +
  "    the file name does not match the `app-*.beans.xml` pattern, so these beans never leak\n" +
  "    into the global app container.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorBatchLoaderSourceFactory\"\n" +
  "          class=\"io.nop.stream.connector.batch.BatchLoaderSourceConnectorFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorBatchConsumerSinkFactory\"\n" +
  "          class=\"io.nop.stream.connector.batch.BatchConsumerSinkConnectorFactory\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_197
let beans_text_197 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "    Connector SPI factory beans for the `debezium-cdc` connector family (item 19 / P-REQ-28).\n" +
  "    Loaded only by explicit container assembly (StreamConnectorCatalog / BeanContainerBuilder);\n" +
  "    the file name does not match the `app-*.beans.xml` pattern, so these beans never leak\n" +
  "    into the global app container.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorDebeziumCdcSourceFactory\"\n" +
  "          class=\"io.nop.stream.connector.debezium.DebeziumCdcSourceConnectorFactory\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_198
let beans_text_198 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "    Connector SPI factory beans for the `jdbc-2pc` connector family (item 19 / P-REQ-28).\n" +
  "    Loaded only by explicit container assembly (StreamConnectorCatalog / BeanContainerBuilder);\n" +
  "    the file name does not match the `app-*.beans.xml` pattern, so these beans never leak\n" +
  "    into the global app container.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorJdbcTwoPhaseCommitSinkFactory\"\n" +
  "          class=\"io.nop.stream.connector.jdbc.JdbcTwoPhaseCommitSinkConnectorFactory\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_199
let beans_text_199 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "    Connector SPI factory beans for the native `kafka` connector family (WI3 / plan 2335).\n" +
  "    Loaded only by explicit container assembly (StreamConnectorCatalog / BeanContainerBuilder);\n" +
  "    the file name does not match the `app-*.beans.xml` pattern, so these beans never leak\n" +
  "    into the global app container.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorKafkaSourceFactory\"\n" +
  "          class=\"io.nop.stream.connector.kafka.KafkaSourceConnectorFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorKafkaTwoPhaseCommitSinkFactory\"\n" +
  "          class=\"io.nop.stream.connector.kafka.KafkaTwoPhaseCommitSinkConnectorFactory\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_200
let beans_text_200 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "    Connector SPI factory beans for the `file` connector family (item 19 / P-REQ-28).\n" +
  "    Loaded only by explicit container assembly (StreamConnectorCatalog / BeanContainerBuilder);\n" +
  "    the file name does not match the `app-*.beans.xml` pattern, so these beans never leak\n" +
  "    into the global app container.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorFileSourceFactory\"\n" +
  "          class=\"io.nop.stream.connector.file.FileSourceConnectorFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorFileSinkFactory\"\n" +
  "          class=\"io.nop.stream.connector.file.FileTwoPhaseCommitSinkConnectorFactory\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_201
let beans_text_201 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "    Connector SPI factory beans for the `message` connector family (item 19 / P-REQ-28).\n" +
  "    Loaded only by explicit container assembly (StreamConnectorCatalog / BeanContainerBuilder);\n" +
  "    the file name does not match the `app-*.beans.xml` pattern, so these beans never leak\n" +
  "    into the global app container.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorMessageSourceFactory\"\n" +
  "          class=\"io.nop.stream.connector.MessageSourceConnectorFactory\"/>\n" +
  "\n" +
  "    <bean id=\"nopStreamConnectorMessageSinkFactory\"\n" +
  "          class=\"io.nop.stream.connector.MessageSinkConnectorFactory\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_202
let beans_text_202 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- WI17: deliberately empty container for the no-provider fail-fast pin. -->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_203
let beans_text_203 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  Test beans for the WI13 equi-join pipeline end-to-end test.\n" +
  "  Provides:\n" +
  "    * joinLeftSource — emits [k1:a, k2:b]\n" +
  "    * joinRightSource — emits [k2:x, k1:y]\n" +
  "    * joinCollectingSink — collects JoinMatch outputs\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"joinLeftSource\"\n" +
  "          class=\"io.nop.stream.flow.testing.LeftJoinSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"joinRightSource\"\n" +
  "          class=\"io.nop.stream.flow.testing.RightJoinSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"joinCollectingSink\"\n" +
  "          class=\"io.nop.stream.flow.testing.CollectingSinkFunction\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_204
let beans_text_204 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  Test beans for the WI8c parameterized-aggregate wiring proof. The counting fake\n" +
  "  resolver records invocations on a static counter the test asserts on.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"testAggregatorResolver\"\n" +
  "          class=\"io.nop.stream.flow.builder.TestParameterizedAggregateModel\u{24}CountingFakeResolver\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_205
let beans_text_205 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  Test beans for the advanced (reduce) pipeline end-to-end test.\n" +
  "  Provides:\n" +
  "    * intSourceFunction — emits the fixed sequence [1, 2, 3]\n" +
  "    * sumReduceFunction — sums two Integer values (ReduceFunction)\n" +
  "    * advancedCollectingSink — collects every consumed element into a List<Integer>\n" +
  "  These beans are looked up by the builder via the NopIoC BeanContainer.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"intSourceFunction\"\n" +
  "          class=\"io.nop.stream.flow.testing.IntegerSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"sumReduceFunction\"\n" +
  "          class=\"io.nop.stream.flow.testing.SumReduceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"advancedCollectingSink\"\n" +
  "          class=\"io.nop.stream.flow.testing.CollectingSinkFunction\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_206
let beans_text_206 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  Test beans for the StreamModelDslBuilder end-to-end pipeline.\n" +
  "  Provides:\n" +
  "    * testSourceFunction — emits the fixed sequence [\"a\", \"b\", \"c\"]\n" +
  "    * collectingSinkFunction — collects every consumed element into a shared List<String>\n" +
  "  These beans are looked up by the builder via the NopIoC BeanContainer.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"testSourceFunction\"\n" +
  "          class=\"io.nop.stream.flow.testing.TestSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"collectingSinkFunction\"\n" +
  "          class=\"io.nop.stream.flow.testing.CollectingSinkFunction\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_207
let beans_text_207 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  WI17 B5 layer-1 test beans: the fake ISqlStreamCompiler plus the stub beans its\n" +
  "  fixed product references.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"fakeSqlCompiler\" class=\"io.nop.stream.flow.builder.FakeSqlStreamCompiler\"/>\n" +
  "\n" +
  "    <bean id=\"fakeSrcFn\" class=\"io.nop.stream.flow.testing.TestSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"fakeSinkFn\" class=\"io.nop.stream.flow.testing.CollectingSinkFunction\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_208
let beans_text_208 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  Test beans for the union pipeline end-to-end tests (WI6).\n" +
  "  Provides:\n" +
  "    * intSourceFunction — emits the fixed sequence [1, 1, 2, 2, 2]\n" +
  "    * evenSourceFunction — emits the fixed sequence [2, 4]\n" +
  "    * unionCollectingSink — collects every consumed element into a List<Integer>\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"intSourceFunction\"\n" +
  "          class=\"io.nop.stream.flow.testing.IntegerSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"evenSourceFunction\"\n" +
  "          class=\"io.nop.stream.flow.testing.EvenSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"unionCollectingSink\"\n" +
  "          class=\"io.nop.stream.flow.testing.CollectingSinkFunction\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_209
let beans_text_209 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "  Stage 39 Phase 2: nop-stream's first beans.xml. Wires the control-plane RPC\n" +
  "  infrastructure (Stage 42 multi-JVM deployment scaffold).\n" +
  "\n" +
  "  Wiring topology (Phase 2 Decision 1):\n" +
  "    * Task side:   each TaskManager node exposes IStreamTaskRpcService\n" +
  "                   on topic  nop-stream.rpc.task.{nodeId}\n" +
  "    * Coordinator: the coordinator exposes IStreamCoordinatorRpcService\n" +
  "                   on topic  nop-stream.rpc.coordinator.{jobId}\n" +
  "\n" +
  "  The transport is IMessageService (MessageRpcServer / MessageRpcClient), consistent\n" +
  "  with the Stage 40 data-plane backend. Server selection rationale (Decision 3):\n" +
  "  MessageRpcServer over SimpleRpcServer — topic-addressed (no per-node port allocation),\n" +
  "  unified with the data-plane transport, no Flink Netty stack (vision constraint 7).\n" +
  "\n" +
  "  The service implementations (TaskManager / JobCoordinator) and the per-node topic are\n" +
  "  runtime/deployment-specific, so they are NOT statically wired here. This file provides:\n" +
  "    1. a configurable IMessageService bean (the shared transport), and\n" +
  "    2. a feature-gated template documenting how a deployment node instantiates the\n" +
  "       StreamControlRpcServer / StreamControlRpcProxyFactory beans.\n" +
  "  TestStreamControlRpcBootstrap loads this file via NopIoC and verifies the beans\n" +
  "  materialize and that the RPC server/proxy classes (wired with the container's\n" +
  "  IMessageService bean) genuinely carry control calls — proving the scaffold is\n" +
  "  non-hollow (plan guide #11/#24).\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\" xmlns:feature=\"feature\">\n" +
  "\n" +
  "    <!-- The shared control-plane transport. Default LocalMessageService (single-JVM);\n" +
  "         production overrides to SysDaoMessageService / PulsarMessageService (ioc:default\n" +
  "         yields to an explicitly-wired IMessageService of the same name). -->\n" +
  "    <bean id=\"nopStreamMessageService\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.message.core.local.LocalMessageService\"/>\n" +
  "\n" +
  "    <!--\n" +
  "      Deployment scaffold (Stage 42 will materialize these per node). The wiring pattern:\n" +
  "\n" +
  "      <bean id=\"nopStreamTaskRpcServer_node0\"\n" +
  "            class=\"io.nop.stream.runtime.rpc.StreamControlRpcServer\">\n" +
  "          <constructor-arg index=\"0\" value=\"streamTaskRpc@node-0\"/>\n" +
  "          <constructor-arg index=\"1\" value=\"io.nop.stream.runtime.rpc.IStreamTaskRpcService\"/>\n" +
  "          <constructor-arg index=\"2\" ref=\"nopTaskManager_node0\"/>\n" +
  "          <constructor-arg index=\"3\" ref=\"nopStreamMessageService\"/>\n" +
  "          <constructor-arg index=\"4\" value=\"nop-stream.rpc.task.node-0\"/>\n" +
  "      </bean>\n" +
  "<bean id=\"nopStreamTaskRpcProxy_node0\"\n" +
  "            class=\"io.nop.stream.runtime.rpc.StreamControlRpcProxyFactory\">\n" +
  "          <constructor-arg index=\"0\" value=\"streamTaskRpc@node-0\"/>\n" +
  "          <constructor-arg index=\"1\" value=\"io.nop.stream.runtime.rpc.IStreamTaskRpcService\"/>\n" +
  "          <constructor-arg index=\"2\" ref=\"nopStreamMessageService\"/>\n" +
  "          <constructor-arg index=\"3\" value=\"nop-stream.rpc.task.node-0\"/>\n" +
  "      </bean>\n" +
  "\n" +
  "    -->\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_210
let beans_text_210 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "  Stage 40: data-plane cross-JVM backend wiring scaffold. Documents how a deployment\n" +
  "  injects SysDaoMessageService (DB) or PulsarMessageService as the data-plane transport,\n" +
  "  and how the matching IDataPlaneWireCodec is selected so StreamMessageEnvelope traffic\n" +
  "  genuinely traverses the real backend (not LocalMessageService in-memory direct).\n" +
  "\n" +
  "  Wiring architecture (Phase 1 Decision):\n" +
  "\n" +
  "    * Backend selection is a DEPLOYMENT choice. nop-stream-runtime deliberately has NO\n" +
  "      hard dependency on nop-sys-dao / nop-message-pulsar (vision §三 constraint 8:\n" +
  "      platform integration priority, no self-built infra). The application layer wires\n" +
  "      the concrete IMessageService backend + selects the matching codec.\n" +
  "\n" +
  "    * The data plane and the Stage 39 control-plane RPC SHARE one IMessageService\n" +
  "      instance (topic-addressed, disjoint topics: nop-stream.rpc.* for control,\n" +
  "      nop-stream.{jobId}.{edge}.{s}.{t} for data). Only the data-plane view is wrapped\n" +
  "      by DataPlaneMessageServiceAdapter (applied inside the dispatchers); the control\n" +
  "      plane keeps the raw service, so the two planes never mangle each other.\n" +
  "\n" +
  "    * Codec selection (why a codec is needed):\n" +
  "        - LocalMessageService carries the envelope object by reference -> IdentityWireCodec.\n" +
  "        - SysDaoMessageService persists only an ApiRequest's data field; a bare envelope\n" +
  "          loses its body -> SysDaoWireCodec wraps envelope as ApiRequest{data: envelopeMap}.\n" +
  "        - PulsarMessageService (Schema.STRING) needs a String value -> PulsarStringWireCodec\n" +
  "          serializes the envelope to a JSON String.\n" +
  "      The codecs live in nop-stream-runtime (main) and reference only ApiRequest/ApiMessage/\n" +
  "      JsonTool — they do NOT import the backend classes, so no backend dependency is introduced.\n" +
  "\n" +
  "  This file is the Stage 42 multi-JVM deployment scaffold. TestDataPlaneSysDaoBackendE2E /\n" +
  "  TestDataPlanePulsarBackendE2E exercise the documented wiring programmatically (real\n" +
  "  H2-backed SysDaoMessageService / real PulsarMessageService), proving the scaffold is\n" +
  "  non-hollow (plan guide #11/#24).\n" +
  "\n" +
  "  Deployment template (illustrative — concrete bean ids depend on the app assembly):\n" +
  "\n" +
  "    <bean id=\"nopStreamMessageService\"\n" +
  "          class=\"io.nop.sys.dao.message.SysDaoMessageService\">\n" +
  "        <property name=\"daoProvider\" ref=\"nopDaoProvider\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopStreamDistributedExecutor\"\n" +
  "          class=\"io.nop.stream.runtime.execution.RpcDistributedExecutor\">\n" +
  "        <constructor-arg index=\"0\" ref=\"nopStreamMessageService\"/>\n" +
  "        <property name=\"dataPlaneWireCodec\">\n" +
  "            <bean class=\"io.nop.stream.runtime.transport.SysDaoWireCodec\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "  Pulsar variant: wire io.nop.message.pulsar.PulsarMessageService as nopStreamMessageService\n" +
  "  (with its PulsarClientConfig + init/destroy lifecycle) and set dataPlaneWireCodec to\n" +
  "  io.nop.stream.runtime.transport.PulsarStringWireCodec.\n" +
  "\n" +
  "  Kafka variant (Stage 48): wire io.nop.message.kafka.KafkaMessageService as nopStreamMessageService\n" +
  "  (with its KafkaClientConfig + init/destroy lifecycle) and set dataPlaneWireCodec to\n" +
  "  io.nop.stream.runtime.transport.KafkaStringWireCodec.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\" xmlns:feature=\"feature\">\n" +
  "\n" +
  "    <!--\n" +
  "      Default in-process transport. ioc:default yields to an explicitly-wired\n" +
  "      IMessageService of the same id (the app wires SysDaoMessageService /\n" +
  "      PulsarMessageService for cross-JVM). Mirrors stream-control-rpc.beans.xml so the\n" +
  "      control and data planes share one transport bean when deployed together.\n" +
  "    -->\n" +
  "    <bean id=\"nopStreamMessageService\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.message.core.local.LocalMessageService\"/>\n" +
  "\n" +
  "    <!--\n" +
  "      Default data-plane codec: identity (matches the default LocalMessageService above).\n" +
  "      A deployment overrides this with SysDaoWireCodec / PulsarStringWireCodec to match\n" +
  "      its chosen backend.\n" +
  "    -->\n" +
  "    <bean id=\"nopStreamDataPlaneWireCodec\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.stream.runtime.transport.IdentityWireCodec\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_211
let beans_text_211 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  WI14 test beans: the dim lookup function + its ITableLookup adapter (in-memory stub)\n" +
  "  + a bounded source emitting keyed records + a collecting sink.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"dimKeySourceFunction\"\n" +
  "          class=\"io.nop.stream.runtime.checkpoint.DimKeySourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"dimCollectingSink\"\n" +
  "          class=\"io.nop.stream.runtime.checkpoint.DimCollectingSink\"/>\n" +
  "\n" +
  "    <bean id=\"dimTableLookup\"\n" +
  "          class=\"io.nop.stream.runtime.checkpoint.InMemoryTableLookup\"/>\n" +
  "\n" +
  "    <bean id=\"dimLookupFunction\"\n" +
  "          class=\"io.nop.stream.runtime.checkpoint.DimLookupEnrichFunction\">\n" +
  "        <property name=\"tableLookup\" ref=\"dimTableLookup\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_212
let beans_text_212 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"rlSrc\" class=\"io.nop.stream.runtime.acceptance.RateLimitE2EBeans\u{24}TenRecordSource\"/>\n" +
  "    <bean id=\"rlSrc3\" class=\"io.nop.stream.runtime.acceptance.RateLimitE2EBeans\u{24}ThreeRecordSource\"/>\n" +
  "    <bean id=\"rlSink\" class=\"io.nop.stream.runtime.acceptance.RateLimitE2EBeans\u{24}CollectingSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_213
let beans_text_213 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  Test beans for the WI8 Phase 2 side-output pipeline end-to-end test.\n" +
  "  Provides:\n" +
  "    * sideOutputIntSource — emits the fixed sequence [1, 2, 3]\n" +
  "    * soMainSink — collects the tap's MAIN output (must be every record, unchanged)\n" +
  "    * soTagSink — collects the tag channel's records (must be only event > 1)\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"sideOutputIntSource\"\n" +
  "          class=\"io.nop.stream.runtime.integration.SideOutputIntSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"soMainSink\"\n" +
  "          class=\"io.nop.stream.runtime.integration.SideOutputMainSink\"/>\n" +
  "\n" +
  "    <bean id=\"soTagSink\"\n" +
  "          class=\"io.nop.stream.runtime.integration.SideOutputTagSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_214
let beans_text_214 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"ordersSrc\" class=\"io.nop.stream.runtime.acceptance.TableIdE2EBeans\u{24}OrdersSource\"/>\n" +
  "    <bean id=\"usersSrc\" class=\"io.nop.stream.runtime.acceptance.TableIdE2EBeans\u{24}UsersSource\"/>\n" +
  "    <bean id=\"tableIdObserver\" class=\"io.nop.stream.runtime.acceptance.TableIdE2EBeans\u{24}TableIdObserver\"/>\n" +
  "    <bean id=\"tableIdSink\" class=\"io.nop.stream.runtime.acceptance.TableIdE2EBeans\u{24}CollectingSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_215
let beans_text_215 : String = "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <bean id=\"wi21Left\" class=\"io.nop.stream.runtime.wi21.Wi21SourceFunction\">\n" +
  "        <constructor-arg index=\"0\" value=\"L\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"wi21Right\" class=\"io.nop.stream.runtime.wi21.Wi21SourceFunction\">\n" +
  "        <constructor-arg index=\"0\" value=\"R\"/>\n" +
  "    </bean>\n" +
  "    <bean id=\"wi21Sink\" class=\"io.nop.stream.runtime.wi21.Wi21CollectingSink\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_216
let beans_text_216 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e1EventSource\" class=\"io.nop.stream.runtime.acceptance.E1StateMachineDfa\u{24}EventSource\"/>\n" +
  "    <bean id=\"e1DfaFunction\" class=\"io.nop.stream.runtime.acceptance.E1StateMachineDfa\u{24}DfaFunction\"/>\n" +
  "    <bean id=\"e1MainSink\" class=\"io.nop.stream.runtime.acceptance.E1StateMachineDfa\u{24}MainSink\"/>\n" +
  "    <bean id=\"e1AlertSink\" class=\"io.nop.stream.runtime.acceptance.E1StateMachineDfa\u{24}AlertSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_217
let beans_text_217 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e10StockSource\" class=\"io.nop.stream.runtime.acceptance.E10HazelcastBeans\u{24}StockSource\"/>\n" +
  "    <bean id=\"e10MaxPriceFn\" class=\"io.nop.stream.runtime.acceptance.E10HazelcastBeans\u{24}MaxPriceFn\"/>\n" +
  "    <bean id=\"e10SessionSink\" class=\"io.nop.stream.runtime.acceptance.E10HazelcastBeans\u{24}SessionSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_218
let beans_text_218 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_219
let beans_text_219 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e12VolumeSource\" class=\"io.nop.stream.runtime.acceptance.E12EarlyTailBeans\u{24}VolumeSource\"/>\n" +
  "    <bean id=\"e12SumReduce\" class=\"io.nop.stream.runtime.acceptance.E12EarlyTailBeans\u{24}SumReduce\"/>\n" +
  "    <bean id=\"e12PartialSink\" class=\"io.nop.stream.runtime.acceptance.E12EarlyTailBeans\u{24}PartialSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_220
let beans_text_220 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e2RideSource\" class=\"io.nop.stream.runtime.acceptance.E2TopSpeedBeans\u{24}RideSource\"/>\n" +
  "    <bean id=\"e2DeltaFunction\" class=\"io.nop.stream.runtime.acceptance.E2TopSpeedBeans\u{24}SpeedDelta\"/>\n" +
  "    <bean id=\"e2DeltaTrigger\" class=\"io.nop.stream.runtime.acceptance.E2TopSpeedBeans\u{24}DeltaTriggerFactory\" factory-method=\"create\"/>\n" +
  "    <bean id=\"e2MaxByFn\" class=\"io.nop.stream.runtime.acceptance.E2TopSpeedBeans\u{24}MaxBySpeedFn\"/>\n" +
  "    <bean id=\"e2TopSpeedSink\" class=\"io.nop.stream.runtime.acceptance.E2TopSpeedBeans\u{24}TopSpeedSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_221
let beans_text_221 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- U5: prototype scope — the WordSource carries a one-shot running flag that\n" +
  "         env cancel() flips; a singleton would be exhausted by the first test\n" +
  "         method's execute() and silently emit nothing for subsequent methods. -->\n" +
  "    <bean id=\"e3WordSource\" class=\"io.nop.stream.runtime.acceptance.E3WordBeans\u{24}WordSource\"\n" +
  "          scope=\"prototype\"/>\n" +
  "    <bean id=\"e3ShortSink\" class=\"io.nop.stream.runtime.acceptance.E3WordBeans\u{24}ShortSink\"/>\n" +
  "    <bean id=\"e3LongSink\" class=\"io.nop.stream.runtime.acceptance.E3WordBeans\u{24}LongSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_222
let beans_text_222 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e4LeftSource\" class=\"io.nop.stream.runtime.acceptance.E4JoinBeans\u{24}LeftSource\"/>\n" +
  "    <bean id=\"e4RightSource\" class=\"io.nop.stream.runtime.acceptance.E4JoinBeans\u{24}RightSource\"/>\n" +
  "    <bean id=\"e4JoinSink\" class=\"io.nop.stream.runtime.acceptance.E4JoinBeans\u{24}JoinSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_223
let beans_text_223 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e5ClickSource\" class=\"io.nop.stream.runtime.acceptance.E5NewsTimerBeans\u{24}ClickSource\"/>\n" +
  "    <bean id=\"e5NewsTimerFn\" class=\"io.nop.stream.runtime.acceptance.E5NewsTimerBeans\u{24}NewsTimerFn\"/>\n" +
  "    <bean id=\"e5FlushedSink\" class=\"io.nop.stream.runtime.acceptance.E5NewsTimerBeans\u{24}FlushedSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_224
let beans_text_224 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e6ItemSource\" class=\"io.nop.stream.runtime.acceptance.E6AsyncBeans\u{24}ItemSource\"/>\n" +
  "    <bean id=\"e6SyncCallFn\" class=\"io.nop.stream.runtime.acceptance.E6AsyncBeans\u{24}SyncCallFn\"/>\n" +
  "    <bean id=\"e6ResultSink\" class=\"io.nop.stream.runtime.acceptance.E6AsyncBeans\u{24}ResultSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_225
let beans_text_225 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e7OrderSource\" class=\"io.nop.stream.runtime.acceptance.E7TableSqlBeans\u{24}OrderSource\"/>\n" +
  "    <bean id=\"e7SumFn\" class=\"io.nop.stream.runtime.acceptance.E7TableSqlBeans\u{24}SumAmountFn\"/>\n" +
  "    <bean id=\"e7SumSink\" class=\"io.nop.stream.runtime.acceptance.E7TableSqlBeans\u{24}SumSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_226
let beans_text_226 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e8MixedSource\" class=\"io.nop.stream.runtime.acceptance.E8MultiSinkBeans\u{24}MixedSource\"/>\n" +
  "    <bean id=\"e8SinkA\" class=\"io.nop.stream.runtime.acceptance.E8MultiSinkBeans\u{24}SinkByKind\"/>\n" +
  "    <bean id=\"e8SinkB\" class=\"io.nop.stream.runtime.acceptance.E8MultiSinkBeans\u{24}SinkByKind\"/>\n" +
  "    <bean id=\"e8SinkC\" class=\"io.nop.stream.runtime.acceptance.E8MultiSinkBeans\u{24}SinkByKind\"/>\n" +
  "    <bean id=\"e8SinkD\" class=\"io.nop.stream.runtime.acceptance.E8MultiSinkBeans\u{24}SinkByKind\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_227
let beans_text_227 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"e9CurrentSource\" class=\"io.nop.stream.runtime.acceptance.E9TdengineBeans\u{24}CurrentSource\"/>\n" +
  "    <bean id=\"e9AvgFn\" class=\"io.nop.stream.runtime.acceptance.E9TdengineBeans\u{24}AvgFn\"/>\n" +
  "    <bean id=\"e9AvgSink\" class=\"io.nop.stream.runtime.acceptance.E9TdengineBeans\u{24}AvgSink\"/>\n" +
  "\n" +
  "    <!-- U1: dedicated instances so the maxDelay-declaration chain has its own source/sink -->\n" +
  "    <bean id=\"e9MaxDelaySource\" class=\"io.nop.stream.runtime.acceptance.E9TdengineBeans\u{24}CurrentSource\"/>\n" +
  "    <bean id=\"e9MaxDelaySink\" class=\"io.nop.stream.runtime.acceptance.E9TdengineBeans\u{24}MaxDelaySink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_228
let beans_text_228 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  WI8c: registers the aggregate-resolution SPI provider so <aggregate aggregatorRef>\n" +
  "  works in any application with nop-stream-sql on the classpath. Loaded by the Nop\n" +
  "  IoC module-app-beans mechanism (module marker at _vfs/nop/stream/sql/_module,\n" +
  "  app-*.beans.xml naming convention).\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopStreamAggregatorFunctionResolver\"\n" +
  "          class=\"io.nop.stream.sql.eval.StreamAggregatorFunctionResolver\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_229
let beans_text_229 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  WI17: registers the <sql> model-generator SPI provider so <sql sinkBean=\"...\">\n" +
  "  models compile in any application with nop-stream-sql on the classpath. Loaded by\n" +
  "  the Nop IoC module-app-beans mechanism (module marker at _vfs/nop/stream/sql/_module,\n" +
  "  app-*.beans.xml naming convention).\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopStreamSqlCompilerProvider\"\n" +
  "          class=\"io.nop.stream.sql.compile.StreamSqlCompilerProvider\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_230
let beans_text_230 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  WI17 Phase 2 test beans: stub SourceFunction beans registered per FROM table name\n" +
  "  (r2 B2: FROM 表名即 bean 名) plus the collecting sink. The sql module's own\n" +
  "  app-aggregator.beans.xml is added in the test setup so the composite sql-row-agg\n" +
  "  resolver is discoverable in the same container.\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"orders\" class=\"io.nop.stream.sql.compile.testing.OrdersSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"items\" class=\"io.nop.stream.sql.compile.testing.ItemsSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"lateOrders\" class=\"io.nop.stream.sql.compile.testing.LateOrdersSourceFunction\"/>\n" +
  "\n" +
  "    <bean id=\"testSink\" class=\"io.nop.stream.sql.compile.testing.SqlTestSink\"/>\n" +
  "\n" +
  "    <!-- WI9: separate collecting sink bean for the <sqlTransform> fan-out E2E -->\n" +
  "    <bean id=\"testSinkMirror\" class=\"io.nop.stream.sql.compile.testing.SqlTestSink\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_231
let beans_text_231 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_232
let beans_text_232 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\" xmlns:feature=\"feature\"\n" +
  "       x:dump=\"true\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.dao.dict.SysDictLoader\" ioc:type=\"@bean:id\" ioc:before=\"nopBizObjectManager\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.dao.i18n.SysI18nMessageLoader\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "    <bean id=\"nopSequenceGenerator\" class=\"io.nop.sys.dao.seq.SysSequenceGenerator\" ioc:delay-method=\"lazyInit\"/>\n" +
  "\n" +
  "    <bean id=\"nopCodeRuleGenerator\" class=\"io.nop.sys.dao.coderule.SysCodeRuleGenerator\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopSysCalendar\" class=\"io.nop.api.core.time.DefaultSysCalendar\" factory-method=\"instance\"/>\n" +
  "\n" +
  "    <bean id=\"nopCodeRule\" class=\"io.nop.sys.dao.coderule.DefaultCodeRule\">\n" +
  "        <property name=\"variables\">\n" +
  "            <ioc:collect-beans as-map=\"true\" name-prefix=\"nopCodeRuleVariable_\"\n" +
  "                               by-type=\"io.nop.dao.coderule.ICodeRuleVariable\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopSysDaoResourceLockManager\" class=\"io.nop.sys.dao.lock.SysDaoResourceLockManager\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopSysDaoLeaderElector\" class=\"io.nop.sys.dao.elector.SysDaoLeaderElector\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.cluster.leader-elector.sys-dao-elector.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopSysDaoMessageService\" class=\"io.nop.sys.dao.message.SysDaoMessageService\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.cluster.message-service.sys-dao-message-service.enabled\"/>\n" +
  "        </ioc:condition>\n" +
  "        <property name=\"nonBroadcastAutoScanEnabled\" value=\"@cfg:nop.sys.message.non-broadcast-auto-scan-enabled|true\" />\n" +
  "        <property name=\"topicRetryPolicies\">\n" +
  "            <ioc:collect-beans as-map=\"true\" name-prefix=\"nopTopicRetryPolicy_\"\n" +
  "                               by-type=\"io.nop.commons.util.retry.IRetryPolicy\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopOrmEntityChangeLogInterceptor\" class=\"io.nop.sys.dao.log.OrmEntityChangeLogInterceptor\"\n" +
  "          feature:on=\"nop.orm.audit.enabled == '' or nop.orm.audit.enabled\"/>\n" +
  "\n" +
  "    <!-- 5.2-MA-04（plan 2502）：sys_lock/sys_change_log 双面账本保留期周期清理（LifeCycleSupport\n" +
  "         @PostConstruct start → doStart 周期调度，taskName=nop-sys-ledger-cleanup；必须放\n" +
  "         app-dao.beans.xml 手维护文件防 codegen 覆盖） -->\n" +
  "    <bean id=\"nopSysDaoLedgerCleaner\" class=\"io.nop.sys.dao.cleanup.SysDaoLedgerCleaner\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"nopNamingService\" class=\"io.nop.sys.dao.naming.SysDaoNamingService\" ioc:default=\"true\">\n" +
  "        <ioc:condition>\n" +
  "            <if-property name=\"nop.cluster.discovery.sys-dao-naming-service.enabled\" enableIfMissing=\"false\"/>\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <property name=\"autoUpdateInterval\" value=\"@cfg:nop.cluster.registration.auto-update-interval|30s\" />\n" +
  "        <property name=\"cleanupInterval\" value=\"@cfg:nop.cluster.registration.cleanup-interval|60s\" />\n" +
  "        <property name=\"autoCleanup\" value=\"@cfg:nop.cluster.discovery.sys-dao-naming-service.auto-cleanup|\" />\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_233
let beans_text_233 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysSequenceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysSequence\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysSequenceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysSequence\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysDictBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysDict\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.sys.biz.INopSysDictBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysDict\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysI18nBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysI18n\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.sys.biz.INopSysI18nBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysI18n\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysCheckerRecordBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysCheckerRecord\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysCheckerRecordBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysCheckerRecord\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysCodeRuleBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysCodeRule\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysCodeRuleBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysCodeRule\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysNoticeTemplateBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysNoticeTemplate\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysNoticeTemplateBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysNoticeTemplate\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysUserVariableBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysUserVariable\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysUserVariableBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysUserVariable\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysVariableBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysVariable\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysVariableBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysVariable\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysExtFieldBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysExtField\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysExtFieldBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysExtField\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysLockBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysLock\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.sys.biz.INopSysLockBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysLock\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysClusterLeaderBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysClusterLeader\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysClusterLeaderBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysClusterLeader\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysEventBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysEvent\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.sys.biz.INopSysEventBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysEvent\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysBroadcastEventBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysBroadcastEvent\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysBroadcastEventBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysBroadcastEvent\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysServiceInstanceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysServiceInstance\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysServiceInstanceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysServiceInstance\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysChangeLogBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysChangeLog\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysChangeLogBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysChangeLog\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysTagBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysTag\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.sys.biz.INopSysTagBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysTag\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysCompactExtFieldBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysCompactExtField\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysCompactExtFieldBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysCompactExtField\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysDictOptionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysDictOption\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.sys.biz.INopSysDictOptionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysDictOption\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.sys.service.entity.NopSysObjTagBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopSysObjTag\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.sys.biz.INopSysObjTagBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopSysObjTag\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_234
let beans_text_234 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopSysCompactExtFieldHelper\" class=\"io.nop.sys.service.impl.SysCompactExtFieldHelper\"\n" +
  "          ioc:type=\"io.nop.orm.support.IOrmCompactExtFieldHelper\" primary=\"true\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_235
let beans_text_235 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopTaskFlowManager\" class=\"io.nop.task.impl.TaskFlowManagerImpl\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopTaskExecutionQueue\" class=\"io.nop.core.execution.DefaultTaskExecutionQueue\">\n" +
  "        <property name=\"threadPoolConfig\">\n" +
  "            <bean class=\"io.nop.commons.concurrent.executor.ThreadPoolConfig\"\n" +
  "                  ioc:config-prefix=\"nop.task.execution-queue.executor\">\n" +
  "                <property name=\"name\" value=\"nop-task-execution-queue\"/>\n" +
  "            </bean>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_236
let beans_text_236 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_237
let beans_text_237 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopTaskStepDecorator_transaction\" class=\"io.nop.task.ext.dao.TransactionTaskStepDecorator\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.dao.txn.ITransactionTemplate</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopTaskStepDecorator_ormSession\" class=\"io.nop.task.ext.orm.OrmSessionTaskStepDecorator\">\n" +
  "        <ioc:condition>\n" +
  "            <on-class>io.nop.orm.IOrmTemplate</on-class>\n" +
  "        </ioc:condition>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopTaskStepDecorator_retry\" class=\"io.nop.task.ext.retry.RetryTaskStepDecorator\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopTaskStepDecorator_timeout\" class=\"io.nop.task.ext.timeout.TimeoutTaskStepDecorator\">\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopTaskStepDecorator_rateLimit\" class=\"io.nop.task.ext.ratelimit.RateLimitTaskStepDecorator\">\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_238
let beans_text_238 : String = "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\">\n" +
  "    <bean id=\"testExecutionCounter\" class=\"io.nop.task.ext.reliability.ExecutionCounterBean\"/>\n" +
  "    <bean id=\"testFailureSimulator\" class=\"io.nop.task.ext.reliability.FailureSimulatorBean\">\n" +
  "        <property name=\"counter\" ref=\"testExecutionCounter\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Plan 253: async + fail-then-succeed helper for succeed-driver E2E -->\n" +
  "    <bean id=\"testStepStateHelper\" class=\"io.nop.task.ext.reliability.StepStateTestHelper\">\n" +
  "        <property name=\"counter\" ref=\"testExecutionCounter\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!-- Plan 252: state-capturing store for E2E step-state assertions -->\n" +
  "    <bean id=\"testStateCapturingStore\" class=\"io.nop.task.ext.reliability.StateCapturingTaskStateStore\"/>\n" +
  "\n" +
  "    <!-- Override nopTaskFlowManager to use state-capturing non-persist store (behavior identical to DefaultTaskStateStore) -->\n" +
  "    <bean id=\"nopTaskFlowManager\" class=\"io.nop.task.impl.TaskFlowManagerImpl\" ioc:allow-override=\"true\">\n" +
  "        <property name=\"nonPersistStateStore\" ref=\"testStateCapturingStore\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_239
let beans_text_239 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.task.service.entity.NopTaskDefinitionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopTaskDefinition\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.task.biz.INopTaskDefinitionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopTaskDefinition\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.task.service.entity.NopTaskInstanceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopTaskInstance\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.task.biz.INopTaskInstanceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopTaskInstance\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.task.service.entity.NopTaskDefinitionAuthBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopTaskDefinitionAuth\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.task.biz.INopTaskDefinitionAuthBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopTaskDefinitionAuth\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.task.service.entity.NopTaskStepInstanceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopTaskStepInstance\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.task.biz.INopTaskStepInstanceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopTaskStepInstance\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_240
let beans_text_240 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_241
let beans_text_241 : String = "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"myDemoHandler\" class=\"io.nop.task.test.MyDemoHandler\" />\n" +
  "</beans>"

///|
///文本常量 beans_text_242
let beans_text_242 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"nopTccServiceMetaLoader\" class=\"io.nop.tcc.core.meta.DefaultTccServiceMetaLoader\">\n" +
  "        <property name=\"rpcProxyFactories\">\n" +
  "            <ioc:collect-beans only-concrete-classes=\"true\" by-type=\"io.nop.rpc.api.IRpcProxyFactory\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"nopTccEngine\" class=\"io.nop.tcc.core.impl.TccEngine\" init-method=\"start\" destroy-method=\"stop\" />\n" +
  "\n" +
  "    <bean id=\"nopRpcServiceInterceptor_tcc\" class=\"io.nop.tcc.core.interceptor.TccRpcServiceInterceptor\" />\n" +
  "</beans>"

///|
///文本常量 beans_text_243
let beans_text_243 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_244
let beans_text_244 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopTccRecordRepository\" class=\"io.nop.tcc.dao.store.TccRecordStore\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_245
let beans_text_245 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "         http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <bean id=\"io.nop.api.core.rpc.IRpcServiceInvoker\" primary=\"true\"\n" +
  "          class=\"io.nop.tcc.dao.test.MockRpcServiceInvoker\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_246
let beans_text_246 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopTccGatewayInterceptor\"\n" +
  "          class=\"io.nop.tcc.integration.gateway.TccGatewayInterceptor\">\n" +
  "        <property name=\"defaultTxnGroup\" value=\"@cfg:nop.tcc.gateway.default-txn-group|default\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_247
let beans_text_247 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.tcc.service.entity.NopTccRecordBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopTccRecord\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.tcc.biz.INopTccRecordBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopTccRecord\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.tcc.service.entity.NopTccBranchRecordBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopTccBranchRecord\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.tcc.biz.INopTccBranchRecordBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopTccBranchRecord\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_248
let beans_text_248 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_249
let beans_text_249 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\" xmlns:ioc=\"ioc\">\n" +
  "\n" +
  "    <!-- Mock RpcServiceInvoker for testing, override default with primary -->\n" +
  "    <bean id=\"io.nop.api.core.rpc.IRpcServiceInvoker\" primary=\"true\"\n" +
  "          class=\"io.nop.tcc.service.test.MockRpcServiceInvoker\"/>\n" +
  "\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_250
let beans_text_250 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "  nop-git IoC 集成面（roadmap item 29，plan 2581）：\n" +
  "  平台服务通过本 beans 文件获得策略守卫的 IGitRepositoryService 工厂。\n" +
  "  nop-git-core 自身零仓库内部依赖（JDK 21 基线裁定，plan 2576），\n" +
  "  本集成模块运行在平台 Java 基线上。\n" +
  "-->\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopGitIocFactory\" class=\"io.nop.git.ioc.GitIocFactory\">\n" +
  "        <property name=\"defaultBranch\" value=\"\u{24}{nop.git.default-branch:master}\"/>\n" +
  "        <property name=\"policyPath\" value=\"\u{24}{nop.git.policy-path:.nop-git/policy.yaml}\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_251
let beans_text_251 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.lint.graphql.NopLintBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_252
let beans_text_252 : String = "<beans x:schema=\"/nop/schema/registry.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"myService\" class=\"io.nop.demo.MyService\"/>\n" +
  "    <bean id=\"worker\" class=\"io.nop.demo.Worker\"/>\n" +
  "    <ioc:collect-beans name-prefix=\"taskStore\" as-map=\"true\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_253
let beans_text_253 : String = "<beans x:schema=\"/nop/schema/registry.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <bean id=\"nopAuthDemo\" class=\"io.nop.auth.Demo\"/>\n" +
  "    <bean id=\"biz_taskService\" class=\"io.nop.task.Service\"/>\n" +
  "    <bean id=\"io.nop.auth.RealClass\" class=\"io.nop.auth.RealClass\"/>\n" +
  "    <bean id=\"testHelper\" class=\"io.nop.test.Helper\"/>\n" +
  "    <bean id=\"ai-tools:demo-tool\" class=\"io.nop.tools.Demo\"/>\n" +
  "    <bean id=\"NopAuthUserBizModel_tenant\" class=\"io.nop.auth.NopAuthUserBizModel\"/>\n" +
  "    <bean id=\"nopTemplate\" abstract=\"true\" class=\"io.nop.tpl.Template\"/>\n" +
  "\n" +
  "    <ioc:collect-beans name-prefix=\"nopMfaStore\" as-map=\"true\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_254
let beans_text_254 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.refactor.graphql.NopRefactorBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <!-- the rename face's language adapter (plan 12 adjudication 3): the\n" +
  "         SPI interface field on the biz model wires to this bean by type -->\n" +
  "    <bean id=\"io.nop.refactor.java.JavaSymbolResolverAdapter\"\n" +
  "          class=\"io.nop.refactor.java.JavaSymbolResolverAdapter\" ioc:default=\"true\"/>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_255
let beans_text_255 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopTreeSitterLanguageProvider\" class=\"io.nop.treesitter.provider.DefaultTreeSitterLanguageProvider\"/>\n" +
  "\n" +
  "    <bean id=\"io.nop.treesitter.biz.TreeSitterBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\">\n" +
  "        <property name=\"languageProvider\" ref=\"nopTreeSitterLanguageProvider\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.treesitter.biz.ShellAnalysisBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\">\n" +
  "        <property name=\"languageProvider\" ref=\"nopTreeSitterLanguageProvider\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_256
let beans_text_256 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopShellRunner\" class=\"io.nop.shell.ShellRunner\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_257
let beans_text_257 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.core.service.WorkflowServiceSpi\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.wf.core.service.impl.WorkflowServiceImpl\"/>\n" +
  "</beans>"

///|
///文本常量 beans_text_258
let beans_text_258 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"nopWorkflowExecutor\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.wf.core.engine.DefaultWorkflowExecutor\"/>\n" +
  "\n" +
  "    <bean id=\"nopWorkflowManager\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.wf.core.impl.WorkflowManagerImpl\" />\n" +
  "\n" +
  "    <bean id=\"nopWorkflowEngine\"\n" +
  "          class=\"io.nop.wf.core.engine.WorkflowEngineImpl\" />\n" +
  "\n" +
  "</beans>"

///|
///文本常量 beans_text_259
let beans_text_259 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\"/>"

///|
///文本常量 beans_text_260
let beans_text_260 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "    <import resource=\"wf-core.beans.xml\"/>\n" +
  "    <import resource=\"/nop/auth/beans/auth-dao.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopWorkflowStore\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.wf.dao.store.DaoWorkflowStore\"/>\n" +
  "\n" +
  "    <bean id=\"nopDaoWorkflowModelLoader\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.wf.dao.store.DaoWorkflowModelLoader\"/>\n" +
  "\n" +
  "    <bean id=\"nopWfResourceNamespaceHandler\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.wf.dao.store.WfResourceNamespaceHandler\"/>\n" +
  "\n" +
  "    <bean id=\"nopWorkflowDefinitionDOProvider\" class=\"io.nop.wf.dao.dataobject.DefaultWorkflowDOProvider\" />\n" +
  "</beans>"

///|
///文本常量 beans_text_261
let beans_text_261 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"/nop/job/beans/app-local-scheduler.beans.xml\"/>\n" +
  "\n" +
  "    <bean id=\"nopWfTaskScanner\" class=\"io.nop.wf.scheduler.WfTaskScanner\">\n" +
  "        <property name=\"reminderListeners\">\n" +
  "            <ioc:collect-beans by-type=\"io.nop.wf.scheduler.IWfTaskReminderListener\"/>\n" +
  "        </property>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 beans_text_262
let beans_text_262 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfDefinitionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfDefinition\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.wf.biz.INopWfDefinitionBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfDefinition\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfInstanceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfInstance\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.wf.biz.INopWfInstanceBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfInstance\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfApprovableItemBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfApprovableItem\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.wf.biz.INopWfApprovableItemBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfApprovableItem\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfApprovableFormBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfApprovableForm\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.wf.biz.INopWfApprovableFormBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfApprovableForm\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfDefinitionAuthBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfDefinitionAuth\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.wf.biz.INopWfDefinitionAuthBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfDefinitionAuth\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfStatusHistoryBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfStatusHistory\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.wf.biz.INopWfStatusHistoryBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfStatusHistory\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfStepInstanceBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfStepInstance\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.wf.biz.INopWfStepInstanceBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfStepInstance\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfOutputBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfOutput\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.wf.biz.INopWfOutputBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfOutput\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfVarBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfVar\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.wf.biz.INopWfVarBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfVar\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfStepInstanceLinkBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfStepInstanceLink\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\"\n" +
  "          ioc:type=\"io.nop.wf.biz.INopWfStepInstanceLinkBiz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\"\n" +
  "          primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfStepInstanceLink\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfActionBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfAction\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.wf.biz.INopWfActionBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfAction\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfWorkBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfWork\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.wf.biz.INopWfWorkBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfWork\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.entity.NopWfLogBizModel\" ioc:type=\"@bean:id\" ioc:default=\"true\"/>\n" +
  "\n" +
  "    <bean id=\"biz_NopWfLog\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" ioc:type=\"io.nop.wf.biz.INopWfLogBiz\"\n" +
  "          ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "        <property name=\"bizObjName\" value=\"NopWfLog\"/>\n" +
  "    </bean>\n" +
  "</beans>"

///|
///文本常量 beans_text_263
let beans_text_263 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_service.beans.xml\"/>\n" +
  "\n" +
  "    <import resource=\"_api-impl.beans.xml\" />\n" +
  "\n" +
  "    <import resource=\"wf-dao.beans.xml\" />\n" +
  "\n" +
  "    <bean id=\"nopWfActorResolver\" ioc:default=\"true\"\n" +
  "          class=\"io.nop.wf.service.actor.DaoWfActorResolver\" />\n" +
  "\n" +
  "    <bean id=\"io.nop.wf.service.designer.WorkflowDesignerService\" ioc:type=\"@bean:id\"/>\n" +
  "\n" +
  "</beans>"

///|
/// `beans` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn beans_corpus_items() -> Array[BeansCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/beans/ai-agent-tools.beans.xml",
      rel_path: "nop/ai/beans/ai-agent-tools.beans.xml",
      sha256: "7d76f6b93e05f11e966023438762a0a368278855ee631b854b0505b467895175",
      text: beans_text_0,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test/beans/test-agent-tools-collect.beans.xml",
      rel_path: "test/beans/test-agent-tools-collect.beans.xml",
      sha256: "14a42989df7df2accb6ff38e7695a6ce83c74048a997ab8ccb2be86120d14031",
      text: beans_text_1,
    },
    {
      path: "nop-ai/nop-ai-code-analyzer/src/main/resources/_vfs/nop/ai/beans/ai-code-analyzer-defaults.beans.xml",
      rel_path: "nop/ai/beans/ai-code-analyzer-defaults.beans.xml",
      sha256: "396fbdc2bd420a82831a80c3e3fcb15ae372f253c3ba9c262c2f9dd9c7af79c7",
      text: beans_text_2,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/beans/ai-defaults.beans.xml",
      rel_path: "nop/ai/beans/ai-defaults.beans.xml",
      sha256: "a98bb2d2fb919cdf4177ec2e91f6080cb647276f32b74ad44d2d1f7022f6ee89",
      text: beans_text_3,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/beans/deepwiki-test-mock.beans.xml",
      rel_path: "nop/ai/beans/deepwiki-test-mock.beans.xml",
      sha256: "b26ac10b93c3b42f80830ad1ad7a7ba9eef43cb3e5740f3d1b68cddb312fe047",
      text: beans_text_4,
    },
    {
      path: "nop-ai/nop-ai-dao/src/main/resources/_vfs/nop/ai/beans/_dao.beans.xml",
      rel_path: "nop/ai/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_5,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/main/resources/_vfs/nop/ai/gateway/beans/ai-gateway-defaults.beans.xml",
      rel_path: "nop/ai/gateway/beans/ai-gateway-defaults.beans.xml",
      sha256: "06f5df4bfb490a3a5238d0e83e4dc9e81faec97edefabfa4057a21b891698b35",
      text: beans_text_6,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/test/beans/test-channel-e2e-messaging.beans.xml",
      rel_path: "test/beans/test-channel-e2e-messaging.beans.xml",
      sha256: "32637d50ea6aed2d7291c1cd5b4a1316ee6bed7075b3471567df01e51179598d",
      text: beans_text_7,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/test/beans/test-channel-message-service-ioc-mode1.beans.xml",
      rel_path: "test/beans/test-channel-message-service-ioc-mode1.beans.xml",
      sha256: "f0b23450aaae54389ce4c5afdc7877d233c00379d6b41f63f3e31d0e0ab3500b",
      text: beans_text_8,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/test/beans/test-channel-message-service-ioc-mode2.beans.xml",
      rel_path: "test/beans/test-channel-message-service-ioc-mode2.beans.xml",
      sha256: "0df9c189027049817cbd9d289dfd9c8986b934c6ab4092ce4367c4a438299581",
      text: beans_text_9,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/test/beans/test-cost-aware-selection-strategy-ioc.beans.xml",
      rel_path: "test/beans/test-cost-aware-selection-strategy-ioc.beans.xml",
      sha256: "491a917a6cc8b5477f5304dda59416a09f9b6c6bc46ac8b4f8824b6c7f3174c6",
      text: beans_text_10,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/test/beans/test-feishu-connector-ioc.beans.xml",
      rel_path: "test/beans/test-feishu-connector-ioc.beans.xml",
      sha256: "52c6491e70e5defbc216be52ae53c2b8527c9b1e5f7ecd9664a1fefec2144ff1",
      text: beans_text_11,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/test/beans/test-rule-based-selection-strategy-ioc-norule.beans.xml",
      rel_path: "test/beans/test-rule-based-selection-strategy-ioc-norule.beans.xml",
      sha256: "6d803fd135a08258530af8c4f4e50b0a4eb1585eb59bcc2a8d841a6cca5cf5da",
      text: beans_text_12,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/test/beans/test-rule-based-selection-strategy-ioc.beans.xml",
      rel_path: "test/beans/test-rule-based-selection-strategy-ioc.beans.xml",
      sha256: "1dca09c795596c782bca15b34806149b8986764599e975d6808b5dde358114bc",
      text: beans_text_13,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/test/beans/test-token-resolver-wiring.beans.xml",
      rel_path: "test/beans/test-token-resolver-wiring.beans.xml",
      sha256: "837036452957508921f185db884bc065adae0971868a03df74015b675eaaec58",
      text: beans_text_14,
    },
    {
      path: "nop-ai/nop-ai-rag/src/main/resources/_vfs/nop/ai/rag/beans/rag-defaults.beans.xml",
      rel_path: "nop/ai/rag/beans/rag-defaults.beans.xml",
      sha256: "a7a5c5816159baf1a4a3d0379e48ae40974ddae9ef99bf94c20ef1f07dcb329b",
      text: beans_text_15,
    },
    {
      path: "nop-ai/nop-ai-rag/src/test/resources/_vfs/nop/ai/beans/n42-test-embedding.beans.xml",
      rel_path: "nop/ai/beans/n42-test-embedding.beans.xml",
      sha256: "0d6749a1401c2a7324355b77425426339399be169e5a44e7caa7820d95787d2c",
      text: beans_text_16,
    },
    {
      path: "nop-ai/nop-ai-rag/src/test/resources/_vfs/nop/ai/rag/beans/rag-test-mock.beans.xml",
      rel_path: "nop/ai/rag/beans/rag-test-mock.beans.xml",
      sha256: "d4220ea86728e4fecfb2ef28de48772c6b37200ff57d65e7e6ff3f086c15cd45",
      text: beans_text_17,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/beans/_service.beans.xml",
      rel_path: "nop/ai/beans/_service.beans.xml",
      sha256: "5ae9e088201e4cc16444cf6aa618957f82c18abe4233583a5c3f60796b0c02f1",
      text: beans_text_18,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/beans/app-service.beans.xml",
      rel_path: "nop/ai/beans/app-service.beans.xml",
      sha256: "ab35fc3224a8a6bb74762b72641f395127847207ab0c78a3be7e098061fac771",
      text: beans_text_19,
    },
    {
      path: "nop-ai/nop-ai-service/src/test/resources/_vfs/test/beans/test-ai-pricing-admin.beans.xml",
      rel_path: "test/beans/test-ai-pricing-admin.beans.xml",
      sha256: "0ca0ada04c6f68246724ad8192e8301f9d1b26f7dba4e2108752e96f01f34a2f",
      text: beans_text_20,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/beans/ai-toolkit-defaults.beans.xml",
      rel_path: "nop/ai/beans/ai-toolkit-defaults.beans.xml",
      sha256: "45a34b534d809c80591ebaa6d46dc8883ca39c784c8c955ac99e46bda77c0ab2",
      text: beans_text_21,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/test/resources/_vfs/nop/ai/beans/test-mock.beans.xml",
      rel_path: "nop/ai/beans/test-mock.beans.xml",
      sha256: "cd988ec677b0072dd711aa85e6b69928811002fd76575befa475b2ef336ed55c",
      text: beans_text_22,
    },
    {
      path: "nop-ai/nop-ai-tools/src/main/resources/_vfs/nop/ai/beans/ai-mcp-server-defaults.beans.xml",
      rel_path: "nop/ai/beans/ai-mcp-server-defaults.beans.xml",
      sha256: "510084c6129e199f7e65b66704a68d8a678a52b6f4b79f58099841a239af15db",
      text: beans_text_23,
    },
    {
      path: "nop-ai/nop-ai-tools/src/main/resources/_vfs/nop/ai/beans/ai-tools-defaults.beans.xml",
      rel_path: "nop/ai/beans/ai-tools-defaults.beans.xml",
      sha256: "bbd9e3bc8d13d8d1b30859e2df6309d0d6ad684f9ed9682f064a8736977233a5",
      text: beans_text_24,
    },
    {
      path: "nop-auth/nop-auth-dao/src/main/resources/_vfs/nop/auth/beans/_dao.beans.xml",
      rel_path: "nop/auth/beans/_dao.beans.xml",
      sha256: "8a0fe5015354919e7463041a5dca7b4f0ba33305e1f5ebe94e7c664332c004e5",
      text: beans_text_25,
    },
    {
      path: "nop-auth/nop-auth-dao/src/main/resources/_vfs/nop/auth/beans/auth-dao.beans.xml",
      rel_path: "nop/auth/beans/auth-dao.beans.xml",
      sha256: "51695ea12717a753a5ee87d5ed9d4491a2156b8d15240f723e7254ad496d4ce1",
      text: beans_text_26,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/beans/_service.beans.xml",
      rel_path: "nop/auth/beans/_service.beans.xml",
      sha256: "ac56ec0f64949089394a00298269a228646717f6ecc8527154c21b1fad1cb13b",
      text: beans_text_27,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/beans/app-service.beans.xml",
      rel_path: "nop/auth/beans/app-service.beans.xml",
      sha256: "777c3b90cd45e015cc87484515c6a04d3e60c9aed0d3c02eb3849b1636b239f8",
      text: beans_text_28,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/beans/auth-service.beans.xml",
      rel_path: "nop/auth/beans/auth-service.beans.xml",
      sha256: "42cda85ee0685c6b484f6e56770aa396f117d080a043c0d31ed2c382308a18b4",
      text: beans_text_29,
    },
    {
      path: "nop-auth/nop-auth-service/src/test/resources/_vfs/nop/auth/beans/app-test.beans.xml",
      rel_path: "nop/auth/beans/app-test.beans.xml",
      sha256: "52d2f8cab6fd4e5f06463c10e211576b2c7dea35ea045e91573dcffd08dae6b9",
      text: beans_text_30,
    },
    {
      path: "nop-auth/nop-auth-service/src/test/resources/_vfs/test/test-channel-bind-service.beans.xml",
      rel_path: "test/test-channel-bind-service.beans.xml",
      sha256: "20df940fb9a815a22a96c722054a7b7966e9073d4552b09ad9ff0d6ca4cad5a9",
      text: beans_text_31,
    },
    {
      path: "nop-auth/nop-auth-service/src/test/resources/_vfs/test/test-dataSources.beans.xml",
      rel_path: "test/test-dataSources.beans.xml",
      sha256: "291986a7e620eb043e171c95a715aa903d513d21649319cbec4a5a5072d8a38b",
      text: beans_text_32,
    },
    {
      path: "nop-auth/nop-auth-sso/src/main/resources/_vfs/nop/auth/beans/sso-defaults.beans.xml",
      rel_path: "nop/auth/beans/sso-defaults.beans.xml",
      sha256: "66981388f8d3ceb4cdc8428da619dd17b12bf725dfc4a8c039b2acd78e8fd169",
      text: beans_text_33,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-dao/src/main/resources/_vfs/nop/oauth/beans/_dao.beans.xml",
      rel_path: "nop/oauth/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_34,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/beans/_service.beans.xml",
      rel_path: "nop/oauth/beans/_service.beans.xml",
      sha256: "051e59a549d0e1a47e35821a415355635faece9772a1bc3c1945b39bc4435692",
      text: beans_text_35,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/beans/app-service.beans.xml",
      rel_path: "nop/oauth/beans/app-service.beans.xml",
      sha256: "646a7d7bb975811328c1f139f36b8d6c12667108357b51b81749388d970e3194",
      text: beans_text_36,
    },
    {
      path: "nop-autotest/nop-autotest-core/src/test/resources/_vfs/nop/spike/beans/m01-fixture-spike.beans.xml",
      rel_path: "nop/spike/beans/m01-fixture-spike.beans.xml",
      sha256: "e531072bd2af17969c22e7e06c9bd2fea008e878be19872614b764be45500fc2",
      text: beans_text_37,
    },
    {
      path: "nop-batch/nop-batch-biz/src/main/resources/_vfs/nop/biz/beans/biz-report-defaults.beans.xml",
      rel_path: "nop/biz/beans/biz-report-defaults.beans.xml",
      sha256: "3198cddfe05c41de64f5c4e82f09c1fdda516986e7f4f49cb31da6141c956a04",
      text: beans_text_38,
    },
    {
      path: "nop-batch/nop-batch-dao/src/main/resources/_vfs/nop/batch/beans/_dao.beans.xml",
      rel_path: "nop/batch/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_39,
    },
    {
      path: "nop-batch/nop-batch-dao/src/main/resources/_vfs/nop/batch/beans/app-batch-dao.beans.xml",
      rel_path: "nop/batch/beans/app-batch-dao.beans.xml",
      sha256: "ad2ab5ee2aa24a97e340cee94f378dfa3370d78ab379fa87dfe38bc64800e031",
      text: beans_text_40,
    },
    {
      path: "nop-batch/nop-batch-dao/src/test/resources/_vfs/nop/batch/beans/app-test.beans.xml",
      rel_path: "nop/batch/beans/app-test.beans.xml",
      sha256: "d32025f279ba939f94dd4ef04e7a28670a4286913fba3b1c96eab52c117b0e7f",
      text: beans_text_41,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/main/resources/_vfs/nop/batch/beans/batch-dsl.beans.xml",
      rel_path: "nop/batch/beans/batch-dsl.beans.xml",
      sha256: "d93bd14ad4b120d7e34b8dea3decac5a05b1fc38c4b793f2cc8ce2333e1b32a2",
      text: beans_text_42,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/beans/_service.beans.xml",
      rel_path: "nop/batch/beans/_service.beans.xml",
      sha256: "c14780a37bdc08ffd8ef599f3a08a6d87e4a54b954b1d2383c25cb7caa21d27c",
      text: beans_text_43,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/beans/app-service.beans.xml",
      rel_path: "nop/batch/beans/app-service.beans.xml",
      sha256: "232662c3de5ffa36ef25d6162cfddd004b3ecd9f01cabc0bfba5870b52fa1d0e",
      text: beans_text_44,
    },
    {
      path: "nop-cluster/nop-cluster-nacos/src/main/resources/_vfs/nop/cluster/beans/nacos-defaults.beans.xml",
      rel_path: "nop/cluster/beans/nacos-defaults.beans.xml",
      sha256: "1724f7249efbb49f43746d1916be5aca678903bea8b13d93baa129d5d797d44b",
      text: beans_text_45,
    },
    {
      path: "nop-cluster/nop-cluster-sentinel/src/main/resources/_vfs/nop/cluster/beans/sentinel-defaults.beans.xml",
      rel_path: "nop/cluster/beans/sentinel-defaults.beans.xml",
      sha256: "a74a88fecbba4648ec824938c9c9822129b17fd3b7ff09681a64f23820e8879c",
      text: beans_text_46,
    },
    {
      path: "nop-cluster/nop-hazelcast/nop-hazelcast-core/src/main/resources/_vfs/nop/hazelcast/beans/hazelcast-core.beans.xml",
      rel_path: "nop/hazelcast/beans/hazelcast-core.beans.xml",
      sha256: "1bb22129c8d166031ccfee8938183b3caab32ece17581fdf5cd8dde7264f5841",
      text: beans_text_47,
    },
    {
      path: "nop-cluster/nop-rpc-cluster/src/main/resources/_vfs/nop/rpc/beans/load-balance-defaults.beans.xml",
      rel_path: "nop/rpc/beans/load-balance-defaults.beans.xml",
      sha256: "498183518001cee7716e3f7a0e2f5a8f8a778aba5aade3b76f0f2ddec7988d75",
      text: beans_text_48,
    },
    {
      path: "nop-cluster/nop-rpc-cluster/src/main/resources/_vfs/nop/rpc/beans/rpc-cluster-defaults.beans.xml",
      rel_path: "nop/rpc/beans/rpc-cluster-defaults.beans.xml",
      sha256: "36573efd90dbd2aeb76db81515c2c32bc11acb4f7c2c75d41f66d03223bc0666",
      text: beans_text_49,
    },
    {
      path: "nop-cluster/nop-rpc-cluster/src/test/resources/_vfs/_delta/default/nop/rpc/beans/rpc-cluster-defaults.beans.xml",
      rel_path: "_delta/default/nop/rpc/beans/rpc-cluster-defaults.beans.xml",
      sha256: "be96abb455b1fd2573f66dff6bd581c6482c0f4990a08f449bc25363032fed62",
      text: beans_text_50,
    },
    {
      path: "nop-code/nop-code-dao/src/main/resources/_vfs/nop/code/beans/_dao.beans.xml",
      rel_path: "nop/code/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_51,
    },
    {
      path: "nop-code/nop-code-flow/src/main/resources/_vfs/nop/code/beans/app-flow.beans.xml",
      rel_path: "nop/code/beans/app-flow.beans.xml",
      sha256: "256148ba69f11c045298a5dc7156cba461ee21db22614213de5d38a2495b0473",
      text: beans_text_52,
    },
    {
      path: "nop-code/nop-code-lang-csharp/src/main/resources/_vfs/nop/code/beans/_lang-csharp.beans.xml",
      rel_path: "nop/code/beans/_lang-csharp.beans.xml",
      sha256: "b49251465191bbd74bd61f18c1ac8070cd123105490203377a812fc3a7d0b064",
      text: beans_text_53,
    },
    {
      path: "nop-code/nop-code-lang-go/src/main/resources/_vfs/nop/code/beans/_lang-go.beans.xml",
      rel_path: "nop/code/beans/_lang-go.beans.xml",
      sha256: "5811c1752992b66ddb4dbb2c4535d552f157d27bf5467530644e806816d72df9",
      text: beans_text_54,
    },
    {
      path: "nop-code/nop-code-lang-java/src/main/resources/_vfs/nop/code/beans/_lang-java.beans.xml",
      rel_path: "nop/code/beans/_lang-java.beans.xml",
      sha256: "176a2f4f8401e0c8a58b922d4f41e79f653bc4d458ee92a5edacd57482b13c0d",
      text: beans_text_55,
    },
    {
      path: "nop-code/nop-code-lang-python/src/main/resources/_vfs/nop/code/beans/_lang-python.beans.xml",
      rel_path: "nop/code/beans/_lang-python.beans.xml",
      sha256: "399a55c453059033aa33f27f7444ac7397f52cb57c70bd4a91ed93fa75e3415d",
      text: beans_text_56,
    },
    {
      path: "nop-code/nop-code-lang-rust/src/main/resources/_vfs/nop/code/beans/_lang-rust.beans.xml",
      rel_path: "nop/code/beans/_lang-rust.beans.xml",
      sha256: "72c35ac7858ab4bc9d5b8fa29b244b0ccb00bee05fa5f59b0bd9bf8fd8b2d952",
      text: beans_text_57,
    },
    {
      path: "nop-code/nop-code-lang-typescript/src/main/resources/_vfs/nop/code/beans/_lang-typescript.beans.xml",
      rel_path: "nop/code/beans/_lang-typescript.beans.xml",
      sha256: "2135a6fcc5e7442ad336c9a63ba999171d6e74dbfeaeab03af7e7589cf244e01",
      text: beans_text_58,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/beans/_service.beans.xml",
      rel_path: "nop/code/beans/_service.beans.xml",
      sha256: "85ebd281a4239afef60619a679966e5889b07add1d945f70422cba070810d3d2",
      text: beans_text_59,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/beans/app-service.beans.xml",
      rel_path: "nop/code/beans/app-service.beans.xml",
      sha256: "d169ccb2d0ad5f15f6ddca1fe475b3c4cb1257b396b68a39b8b64ee95ee5f195",
      text: beans_text_60,
    },
    {
      path: "nop-code/nop-code-service/src/test/resources/_vfs/nop/test/beans/test-text-embedding.beans.xml",
      rel_path: "nop/test/beans/test-text-embedding.beans.xml",
      sha256: "295dcef22fb6bd74d2ba5494f40f28b0f374042c78e67195852fd578eab0401c",
      text: beans_text_61,
    },
    {
      path: "nop-code/nop-code-web/src/test/resources/_vfs/nop/code/beans/test-mock.beans.xml",
      rel_path: "nop/code/beans/test-mock.beans.xml",
      sha256: "3d3e35f81d7cd161b9729a2e851092cf3e4de9efcca238910c5de835b1e7534a",
      text: beans_text_62,
    },
    {
      path: "nop-core-framework/nop-ioc/src/test/resources/_vfs/nop/ioc/test-start-failure-e2e.beans.xml",
      rel_path: "nop/ioc/test-start-failure-e2e.beans.xml",
      sha256: "0fc14c9a416aa6dedc470e4e57cfe17c499e17e72ab6d10f9e28032d43e339fb",
      text: beans_text_63,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/main/beans/app-host-commands.beans.xml",
      rel_path: "main/beans/app-host-commands.beans.xml",
      sha256: "f8da009f1ae29ea0026a67108d87caf568619ae314462ada09a50ba7f1f791cf",
      text: beans_text_64,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-support/src/test/resources/_vfs/main/beans/app-host-commands.beans.xml",
      rel_path: "main/beans/app-host-commands.beans.xml",
      sha256: "02423e6e51df775fbfa07097b21e7db1f42b502d50fd2257aa103c9f59843502",
      text: beans_text_65,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-support/src/test/resources/_vfs/nop/plugin.beans.xml",
      rel_path: "nop/plugin.beans.xml",
      sha256: "eca93385abc14361c68f0fb33f92d93c1ad1317dfd3ef1b25d4bb14c719cc2bc",
      text: beans_text_66,
    },
    {
      path: "nop-credential/nop-credential-dao/src/main/resources/_vfs/nop/credential/beans/_dao.beans.xml",
      rel_path: "nop/credential/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_67,
    },
    {
      path: "nop-credential/nop-credential-kms-vault/src/main/resources/_vfs/nop/credential/beans/app-kms-vault.beans.xml",
      rel_path: "nop/credential/beans/app-kms-vault.beans.xml",
      sha256: "edeae2faec776ccc7ec2279e3061a2f0ba21e5865853d83ef0ee82d2931893ec",
      text: beans_text_68,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/beans/_service.beans.xml",
      rel_path: "nop/credential/beans/_service.beans.xml",
      sha256: "963abf51cd79b6311de46878e8df4b1222ec5303fe636016bc715370006ece46",
      text: beans_text_69,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/beans/app-service.beans.xml",
      rel_path: "nop/credential/beans/app-service.beans.xml",
      sha256: "74b9768945f4c1e04bcac4e7e326b28f39e6bff423d45a6d0f780d11fca76e9c",
      text: beans_text_70,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/beans/credential-defaults.beans.xml",
      rel_path: "nop/credential/beans/credential-defaults.beans.xml",
      sha256: "3d804edb5c40579ce096f5c45fc7837d1e60881f82bc0c6cd04e29f94bc244a6",
      text: beans_text_71,
    },
    {
      path: "nop-datav/nop-datav-dao/src/main/resources/_vfs/nop/datav/beans/_dao.beans.xml",
      rel_path: "nop/datav/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_72,
    },
    {
      path: "nop-datav/nop-datav-dao/src/main/resources/_vfs/nop/datav/beans/app-dao.beans.xml",
      rel_path: "nop/datav/beans/app-dao.beans.xml",
      sha256: "b4b2e0cb1781e83560919f6791b3ae007197773e94b0c2cbc76a09e0ee28d526",
      text: beans_text_73,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/beans/_service.beans.xml",
      rel_path: "nop/datav/beans/_service.beans.xml",
      sha256: "23b6b08eb26768b985418f03656df53bc5cb63b1b399b651937594a0f6dc2512",
      text: beans_text_74,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/beans/app-service.beans.xml",
      rel_path: "nop/datav/beans/app-service.beans.xml",
      sha256: "1266290605c39e51dfb12ece9cdda853d91580e76b102961008b798d0cd5449a",
      text: beans_text_75,
    },
    {
      path: "nop-datav/nop-datav-service/src/test/resources/_vfs/nop/datav/beans/test-report-mock.beans.xml",
      rel_path: "nop/datav/beans/test-report-mock.beans.xml",
      sha256: "8cabdd4b1157e0d47fe41e8166d319dfdd90b5146e3fe9a8001d4ff731760d53",
      text: beans_text_76,
    },
    {
      path: "nop-datav/nop-datav-service/src/test/resources/_vfs/test/datav/auth-test.beans.xml",
      rel_path: "test/datav/auth-test.beans.xml",
      sha256: "8bee5760ac86760a9ec2fa8a18872e7c6a2fba4a9137ec36d1afb5aaea8d064c",
      text: beans_text_77,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-dao/src/main/resources/_vfs/demo/ddd/beans/_dao.beans.xml",
      rel_path: "demo/ddd/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_78,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/beans/_service.beans.xml",
      rel_path: "demo/ddd/beans/_service.beans.xml",
      sha256: "f59791d8444d4236ca6943386bb3211e2666239aec1b7ac93235f82baee2ba43",
      text: beans_text_79,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/beans/app-service.beans.xml",
      rel_path: "demo/ddd/beans/app-service.beans.xml",
      sha256: "646a7d7bb975811328c1f139f36b8d6c12667108357b51b81749388d970e3194",
      text: beans_text_80,
    },
    {
      path: "nop-demo/nop-delta-demo/src/main/resources/_vfs/_delta/default/nop/auth/beans/auth-service.beans.xml",
      rel_path: "_delta/default/nop/auth/beans/auth-service.beans.xml",
      sha256: "f70812484d34a47f177d5e2937abad2283dc2bb0a5fc7c53f70540fe997288f6",
      text: beans_text_81,
    },
    {
      path: "nop-demo/nop-orm-demo/src/test/resources/_vfs/orm/demo/beans/app-demo.beans.xml",
      rel_path: "orm/demo/beans/app-demo.beans.xml",
      sha256: "1a1481f70e9cf631a079bad6eb97d990465cfb4d26648192fb01c27f901462e2",
      text: beans_text_82,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/demo/beans/app-demo.beans.xml",
      rel_path: "nop/demo/beans/app-demo.beans.xml",
      sha256: "beb9dd3c023812b98d9d2f76be99f42ab8b7a248cfddbe8e2fcf423853dbb003",
      text: beans_text_83,
    },
    {
      path: "nop-demo/nop-rpc-client-demo/src/main/resources/_vfs/nop/demo/beans/app-demo.beans.xml",
      rel_path: "nop/demo/beans/app-demo.beans.xml",
      sha256: "75716340d2320de99d3983611bbabf72302260b6d83687ecf0ab56f51d8306df",
      text: beans_text_84,
    },
    {
      path: "nop-demo/nop-spring-demo-no-orm/src/main/resources/_vfs/nop/demo/beans/app-demo.beans.xml",
      rel_path: "nop/demo/beans/app-demo.beans.xml",
      sha256: "112898f6d32449662f0840203d893a02d8ef76656183959fe69c9b500f62b0dd",
      text: beans_text_85,
    },
    {
      path: "nop-demo/nop-spring-demo/src/test/resources/_vfs/_delta/default/nop/spring/beans/spring-demo.beans.xml",
      rel_path: "_delta/default/nop/spring/beans/spring-demo.beans.xml",
      sha256: "a35d10921d8a12896553dc80440787eff27bd913cd93f8e6fb8c8cf69ee4621c",
      text: beans_text_86,
    },
    {
      path: "nop-demo/nop-spring-demo/src/test/resources/_vfs/nop/spring/beans/spring-demo.beans.xml",
      rel_path: "nop/spring/beans/spring-demo.beans.xml",
      sha256: "10387caefcb73b507c8fa3e60f11e56a4d6babff8ff8aca084bcc1a25c0ea745",
      text: beans_text_87,
    },
    {
      path: "nop-demo/nop-spring-gateway-demo-service/src/main/resources/_vfs/nop/demo/beans/app-demo-service.beans.xml",
      rel_path: "nop/demo/beans/app-demo-service.beans.xml",
      sha256: "a78c8d7a5cc82f0011caed012a4bdcb27a10c787811e7cce09f84b8c06db88ac",
      text: beans_text_88,
    },
    {
      path: "nop-demo/nop-spring-gateway/src/main/resources/_vfs/nop/main/beans/wi3-g2.beans.xml",
      rel_path: "nop/main/beans/wi3-g2.beans.xml",
      sha256: "ba6b7baa4320194fee7dd06764600db85e6b94d71346e0b17927665ee65b1012",
      text: beans_text_89,
    },
    {
      path: "nop-demo/nop-spring-gateway/src/main/resources/_vfs/nop/main/beans/wi4-e3.beans.xml",
      rel_path: "nop/main/beans/wi4-e3.beans.xml",
      sha256: "6d41de69eeb1b9c3e75fe6ed544d61c3535a35461c7a4cc4106df162eb20b20b",
      text: beans_text_90,
    },
    {
      path: "nop-demo/nop-spring-gateway/src/main/resources/_vfs/nop/main/beans/wi6-e2.beans.xml",
      rel_path: "nop/main/beans/wi6-e2.beans.xml",
      sha256: "e5122a9d3a2be36f2893869fb7be12a3ce3a13418678f42b570225e8933a0bca",
      text: beans_text_91,
    },
    {
      path: "nop-demo/nop-spring-security-demo/src/main/resources/_vfs/nop/demo/beans/app-demo.beans.xml",
      rel_path: "nop/demo/beans/app-demo.beans.xml",
      sha256: "22840fb13b7fc1b47841c877d9dc46d2656e8cef4acf5ce1f85d8e35d02c1384",
      text: beans_text_92,
    },
    {
      path: "nop-demo/nop-spring-simple-demo/src/main/resources/_vfs/nop/demo/beans/app-simple-demo.beans.xml",
      rel_path: "nop/demo/beans/app-simple-demo.beans.xml",
      sha256: "c9b50c05af5a454de8839461f65d7693274a0d376c882c53b1945f9c2f40edee",
      text: beans_text_93,
    },
    {
      path: "nop-dev-tools/nop-actuator/src/main/resources/_vfs/nop/actuator/beans/app-actuator.beans.xml",
      rel_path: "nop/actuator/beans/app-actuator.beans.xml",
      sha256: "a03dda250b765d640f21e6fc8df0b91b1bbcb556b0611dab8936cf9b81f55783",
      text: beans_text_94,
    },
    {
      path: "nop-dev-tools/nop-actuator/src/test/resources/_vfs/nop/actuator/beans/test-actuator.beans.xml",
      rel_path: "nop/actuator/beans/test-actuator.beans.xml",
      sha256: "7b47c0b883ac2eef0ecd63ac285f06c47ef5407edbd532272269e3d3cbf78824",
      text: beans_text_95,
    },
    {
      path: "nop-dev-tools/nop-api-workbench/src/main/resources/_vfs/nop/api-workbench/beans/app-api-workbench.beans.xml",
      rel_path: "nop/api-workbench/beans/app-api-workbench.beans.xml",
      sha256: "bf22aa01346a03af883b3e657bd49758121d4462d62c561972c19fca240d36d5",
      text: beans_text_96,
    },
    {
      path: "nop-dev-tools/nop-api-workbench/src/test/resources/_vfs/nop/api-workbench/beans/test-api-workbench.beans.xml",
      rel_path: "nop/api-workbench/beans/test-api-workbench.beans.xml",
      sha256: "44c0724562a82660108314d2708678b884d29d85ae25dac678909959703f9135",
      text: beans_text_97,
    },
    {
      path: "nop-dev-tools/nop-devtools-gateway/src/main/resources/_vfs/nop/devtools/gateway/beans/gateway-defaults.beans.xml",
      rel_path: "nop/devtools/gateway/beans/gateway-defaults.beans.xml",
      sha256: "884da723e07692f71277148b158de5efe9afc5538c24d37f67117a449599dcc7",
      text: beans_text_98,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/src/main/resources/_vfs/nop/devtools/recorder/beans/recorder-defaults.beans.xml",
      rel_path: "nop/devtools/recorder/beans/recorder-defaults.beans.xml",
      sha256: "7a5093b40e9669fb15b4fdd1f1bffd577bf9a1f64d9a4467939bbb25d8f3c30a",
      text: beans_text_99,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/src/test/resources/_vfs/nop/e2e/beans/test-rpc-invoker.beans.xml",
      rel_path: "nop/e2e/beans/test-rpc-invoker.beans.xml",
      sha256: "75a470b0c1244106a23eed14ceedff7cf15febc452d3ecce5464046f8ad42495",
      text: beans_text_100,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/src/test/resources/_vfs/nop/test/beans/touch-ledger-collector-injectvalue.beans.xml",
      rel_path: "nop/test/beans/touch-ledger-collector-injectvalue.beans.xml",
      sha256: "01ccbb87495fb096f0d7b91575e16d9d8456ee212cef9c35674bc76554b0b8ef",
      text: beans_text_101,
    },
    {
      path: "nop-duckdb/src/main/resources/_vfs/nop/duckdb/beans/app-duckdb.beans.xml",
      rel_path: "nop/duckdb/beans/app-duckdb.beans.xml",
      sha256: "8db77a57415c5832bc4552aba4973340ea2e8ca8291a47efb809ba39469018a1",
      text: beans_text_102,
    },
    {
      path: "nop-duckdb/src/test/resources/_vfs/nop/duckdb/beans/app-parity.beans.xml",
      rel_path: "nop/duckdb/beans/app-parity.beans.xml",
      sha256: "d55c6c020450b8a742eaa659f18e535749ae9cd98d5fc7b4ffcee1ed5de152ee",
      text: beans_text_103,
    },
    {
      path: "nop-duckdb/src/test/resources/_vfs/nop/duckdb/beans/app-test.beans.xml",
      rel_path: "nop/duckdb/beans/app-test.beans.xml",
      sha256: "7bce6c5bdd709d88f20df16742c65da92691c69cf1e4a5278b1265ad274d1ff6",
      text: beans_text_104,
    },
    {
      path: "nop-dyn/nop-dyn-dao/src/main/resources/_vfs/nop/dyn/beans/_dao.beans.xml",
      rel_path: "nop/dyn/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_105,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/beans/_service.beans.xml",
      rel_path: "nop/dyn/beans/_service.beans.xml",
      sha256: "91309a0c1f5d7a39380f78f27764663d3129a71578708b7f80ebe798badd8ab7",
      text: beans_text_106,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/beans/app-service.beans.xml",
      rel_path: "nop/dyn/beans/app-service.beans.xml",
      sha256: "af943539f8b66e2fdc80d5393f7c97c134717f684124874dd0ff9fce877daa17",
      text: beans_text_107,
    },
    {
      path: "nop-file/nop-file-dao/src/main/resources/_vfs/nop/file/beans/_dao.beans.xml",
      rel_path: "nop/file/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_108,
    },
    {
      path: "nop-file/nop-file-dao/src/main/resources/_vfs/nop/file/beans/app-file-dao.beans.xml",
      rel_path: "nop/file/beans/app-file-dao.beans.xml",
      sha256: "650b7aa1ab46fee3a9eb5bed9fca5a89593dd5174539a58bf50d574fcb272dd6",
      text: beans_text_109,
    },
    {
      path: "nop-file/nop-file-service/src/main/resources/_vfs/nop/file/beans/_service.beans.xml",
      rel_path: "nop/file/beans/_service.beans.xml",
      sha256: "52373a9caeae1cbd2b0644c294180d1bb2cb8dfe7847c7cc6dcd43fecb2eb789",
      text: beans_text_110,
    },
    {
      path: "nop-file/nop-file-service/src/main/resources/_vfs/nop/file/beans/app-service.beans.xml",
      rel_path: "nop/file/beans/app-service.beans.xml",
      sha256: "646a7d7bb975811328c1f139f36b8d6c12667108357b51b81749388d970e3194",
      text: beans_text_111,
    },
    {
      path: "nop-format/nop-converter/src/main/resources/_vfs/nop/converter/beans/converter-defaults.beans.xml",
      rel_path: "nop/converter/beans/converter-defaults.beans.xml",
      sha256: "26080afac10bf5ba488e7424578a3a310c6973fa87a9fb53fc6c562605472e12",
      text: beans_text_112,
    },
    {
      path: "nop-format/nop-record/src/main/resources/_vfs/nop/record/beans/record-defaults.beans.xml",
      rel_path: "nop/record/beans/record-defaults.beans.xml",
      sha256: "1d02e20a29ea58f1d7ea37b634e08c7b3a399c6f39b7edd2501360f02814aaf6",
      text: beans_text_113,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/beans/web-defaults.beans.xml",
      rel_path: "nop/web/beans/web-defaults.beans.xml",
      sha256: "22f6f2da75b2977a847989a9c4582330da638dc19977b0d6c9b52fff54f59b93",
      text: beans_text_114,
    },
    {
      path: "nop-integration/nop-integration-feishu/src/main/resources/_vfs/nop/integration/feishu/beans/feishu-defaults.beans.xml",
      rel_path: "nop/integration/feishu/beans/feishu-defaults.beans.xml",
      sha256: "167bf6e69f76de7b0402263416fc1b17768c806874c15c20db558ee21347c248",
      text: beans_text_115,
    },
    {
      path: "nop-integration/nop-integration-oss/src/main/resources/_vfs/nop/integration/beans/oss-defaults.beans.xml",
      rel_path: "nop/integration/beans/oss-defaults.beans.xml",
      sha256: "fca3ee37120ec6c2a86a83afd527f3d3386fabc4a33456f59564e7a30dba2c50",
      text: beans_text_116,
    },
    {
      path: "nop-integration/nop-integration-oss/src/test/resources/_vfs/test/oss/test-oss-credential-binding.beans.xml",
      rel_path: "test/oss/test-oss-credential-binding.beans.xml",
      sha256: "6710d35c4f41671d83875998d84271a3c2bc4f48ef6f9d28cd64d0f538e3e991",
      text: beans_text_117,
    },
    {
      path: "nop-integration/nop-integration-zxing/src/main/resources/_vfs/nop/integration/beans/zxing-defaults.beans.xml",
      rel_path: "nop/integration/beans/zxing-defaults.beans.xml",
      sha256: "6edfd4eafec1501f68eac6c3e345f1964b1cdfcb0163952f55706f5be247fa32",
      text: beans_text_118,
    },
    {
      path: "nop-job/nop-job-coordinator/src/main/resources/_vfs/nop/job/beans/_engine.beans.xml",
      rel_path: "nop/job/beans/_engine.beans.xml",
      sha256: "53a54eadddb3a9e70e72a06b40258ca2cd217ce53c182bd0802eac511ef428d4",
      text: beans_text_119,
    },
    {
      path: "nop-job/nop-job-coordinator/src/main/resources/_vfs/nop/job/beans/app-engine.beans.xml",
      rel_path: "nop/job/beans/app-engine.beans.xml",
      sha256: "d58ed37079c0f71f7527272b6130e1185af21672ed33ba4e8e2a00511ada0b36",
      text: beans_text_120,
    },
    {
      path: "nop-job/nop-job-coordinator/src/test/resources/_vfs/nop/job/beans/test-naming-service.beans.xml",
      rel_path: "nop/job/beans/test-naming-service.beans.xml",
      sha256: "e0d0e400a68a4f4d8cf2a6147140c9bca2b9690f192b5b9cb71d5500e53a13d6",
      text: beans_text_121,
    },
    {
      path: "nop-job/nop-job-core/src/main/resources/_vfs/nop/job/beans/app-job-core.beans.xml",
      rel_path: "nop/job/beans/app-job-core.beans.xml",
      sha256: "31c0a5bed102b4e557469ee8302c1e466fd6690418ac20445614a7224c90b686",
      text: beans_text_122,
    },
    {
      path: "nop-job/nop-job-dao/src/main/resources/_vfs/nop/job/beans/_dao.beans.xml",
      rel_path: "nop/job/beans/_dao.beans.xml",
      sha256: "030f48e81a127397bc0296735889cfbcb6c1722f127afac8d7192d03c27c431b",
      text: beans_text_123,
    },
    {
      path: "nop-job/nop-job-dao/src/main/resources/_vfs/nop/job/beans/app-dao.beans.xml",
      rel_path: "nop/job/beans/app-dao.beans.xml",
      sha256: "0dd7269b79e0dfde8ea41006f40e691668cb107b14e31f02d0514efaa09786ea",
      text: beans_text_124,
    },
    {
      path: "nop-job/nop-job-local/src/main/resources/_vfs/nop/job/beans/app-local-scheduler.beans.xml",
      rel_path: "nop/job/beans/app-local-scheduler.beans.xml",
      sha256: "2541a6a3feeaccb83987560178b60de7707ab2f54f82731c73d5078843a83b8d",
      text: beans_text_125,
    },
    {
      path: "nop-job/nop-job-retry-adapter/src/main/resources/_vfs/nop/job/beans/app-retry-adapter.beans.xml",
      rel_path: "nop/job/beans/app-retry-adapter.beans.xml",
      sha256: "7fd7c6f05821baf11e2021cb5edfe6e68fddbc0a936bcaddd0c1f45c581600fa",
      text: beans_text_126,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/beans/_service.beans.xml",
      rel_path: "nop/job/beans/_service.beans.xml",
      sha256: "872b745a2101d9b1039f7f358220c75d7f4b8dc4892171b4d952778e3e7050a6",
      text: beans_text_127,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/beans/app-service.beans.xml",
      rel_path: "nop/job/beans/app-service.beans.xml",
      sha256: "e248c516773ea76d9f801e19a93126a3a9086c8e27e963e39a6084bccc0fa5d8",
      text: beans_text_128,
    },
    {
      path: "nop-job/nop-job-worker/src/main/resources/_vfs/_delta/default/nop/job/beans/app-engine.beans.xml",
      rel_path: "_delta/default/nop/job/beans/app-engine.beans.xml",
      sha256: "38de3096e0b373c67c652a2439103cbb7b6b0afa556d110c77d71b0a8a4b23fa",
      text: beans_text_129,
    },
    {
      path: "nop-job/nop-job-worker/src/test/resources/_vfs/nop/job/beans/app-engine.beans.xml",
      rel_path: "nop/job/beans/app-engine.beans.xml",
      sha256: "40c0536551f1534403f77a33229ec91aa8a4e9eafaa10e02f63c2fdc00115e7c",
      text: beans_text_130,
    },
    {
      path: "nop-kernel/nop-record-mapping/src/main/resources/_vfs/nop/record/beans/record-mapping-defaults.beans.xml",
      rel_path: "nop/record/beans/record-mapping-defaults.beans.xml",
      sha256: "04e1a650bcf8bf67ed8726e48c51f7ade290ed1e72e435ef3b8eb7a24a343fe5",
      text: beans_text_131,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/_delta/default/base/config.beans.xml",
      rel_path: "_delta/default/base/config.beans.xml",
      sha256: "5c96268a9ca3a13b2336b1b79b1415d63be3747ec24de92760eb344f67df540c",
      text: beans_text_132,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/base/config.beans.xml",
      rel_path: "base/config.beans.xml",
      sha256: "5c3c9ea5d41c9e300b17e5066233ca9af5275dbf5e57edead8f32ca16bf0d4b3",
      text: beans_text_133,
    },
    {
      path: "nop-message/nop-message-core/src/main/resources/_vfs/nop/message/beans/message-core-defaults.beans.xml",
      rel_path: "nop/message/beans/message-core-defaults.beans.xml",
      sha256: "3fb2a73ca2dcf0d6b0ea47d6e772716b4784232d870813bf6291dc63a3080a65",
      text: beans_text_134,
    },
    {
      path: "nop-message/nop-message-core/src/test/resources/_vfs/nop/message/beans/test.beans.xml",
      rel_path: "nop/message/beans/test.beans.xml",
      sha256: "a581ea738d0efc43e9c21a7ed99dde37902d5cebb0faa163586923c6d82030d3",
      text: beans_text_135,
    },
    {
      path: "nop-message/nop-message-kafka/src/main/resources/_vfs/nop/message/kafka/beans/kafka-defaults.beans.xml",
      rel_path: "nop/message/kafka/beans/kafka-defaults.beans.xml",
      sha256: "66c13052238d49d094b06566008dd454b203930428325d1e50b176a2ba4804e2",
      text: beans_text_136,
    },
    {
      path: "nop-message/nop-message-kafka/src/test/resources/_vfs/nop/message/kafka/beans/test.beans.xml",
      rel_path: "nop/message/kafka/beans/test.beans.xml",
      sha256: "e693fe0f3e91c70e61e0b23e7d63ecd5da448c245f082ffff79fa1d290f09fbe",
      text: beans_text_137,
    },
    {
      path: "nop-message/nop-message-pulsar/src/main/resources/_vfs/nop/message/pulsar/beans/pulsar-defaults.beans.xml",
      rel_path: "nop/message/pulsar/beans/pulsar-defaults.beans.xml",
      sha256: "2945e8800cd1b5786fcf77498f73239201bd138d9427ba423251a10b62e3f319",
      text: beans_text_138,
    },
    {
      path: "nop-message/nop-message-pulsar/src/test/resources/_vfs/nop/message/pulsar/beans/test.beans.xml",
      rel_path: "nop/message/pulsar/beans/test.beans.xml",
      sha256: "7076a28065a8eaa859dda91dfbbfafedd271a91622b390b407bf4bf78c0774f0",
      text: beans_text_139,
    },
    {
      path: "nop-metadata/nop-metadata-dao/src/main/resources/_vfs/nop/metadata/beans/_dao.beans.xml",
      rel_path: "nop/metadata/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_140,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/beans/_service.beans.xml",
      rel_path: "nop/metadata/beans/_service.beans.xml",
      sha256: "58fbd3fc4be2a2f8c1425b656178bc84d4bf10fea15a09e548c51c560592712e",
      text: beans_text_141,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/beans/app-service.beans.xml",
      rel_path: "nop/metadata/beans/app-service.beans.xml",
      sha256: "816bd7a20fcfdb92bb4d2144dcea1dc25d6b1aa89d774db0302501a69eabd582",
      text: beans_text_142,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/test/resources/_vfs/nop/metadata/beans/test-mock.beans.xml",
      rel_path: "nop/metadata/beans/test-mock.beans.xml",
      sha256: "0c24457dd0eca5e9d8de145f105cd552b4b9e503839bf0870f84a4b00f1f758a",
      text: beans_text_143,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/test/resources/_vfs/nop/metadata/beans/test-search-fail.beans.xml",
      rel_path: "nop/metadata/beans/test-search-fail.beans.xml",
      sha256: "3d7b7164a163addcfa7070a7d56698fae4a73b098923d744665b165efe363915",
      text: beans_text_144,
    },
    {
      path: "nop-network/nop-http/nop-http-api/src/main/resources/_vfs/nop/http/beans/http-api.beans.xml",
      rel_path: "nop/http/beans/http-api.beans.xml",
      sha256: "752f9fb6b0dd39237fde7580b348936c726c29ed9531e6990643fd76b321ed83",
      text: beans_text_145,
    },
    {
      path: "nop-network/nop-http/nop-http-client-jdk/src/main/resources/_vfs/nop/http/beans/http-client-jdk.beans.xml",
      rel_path: "nop/http/beans/http-client-jdk.beans.xml",
      sha256: "99add1f5bad92ab042c8bb52e20a7c0da0806c25f7df4589068f4238cb261cc2",
      text: beans_text_146,
    },
    {
      path: "nop-network/nop-http/nop-http-client-oauth/src/main/resources/_vfs/nop/http/beans/http-client-oauth.beans.xml",
      rel_path: "nop/http/beans/http-client-oauth.beans.xml",
      sha256: "47f74a039f740614963058c0c4f6c7456ec428e20a2b40603dac66a0c655fb9d",
      text: beans_text_147,
    },
    {
      path: "nop-observability/src/main/resources/_vfs/nop/observability/beans/app-observability.beans.xml",
      rel_path: "nop/observability/beans/app-observability.beans.xml",
      sha256: "4a7629e9b3551c64e2e9515971b56646fb30315a1f6cc00f3891177729c73f20",
      text: beans_text_148,
    },
    {
      path: "nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/beans/dao-defaults.beans.xml",
      rel_path: "nop/dao/beans/dao-defaults.beans.xml",
      sha256: "5832d9cd9f4832f4f433fd51e97a74f040fc35666928f72a5b56a8ef64cb4555",
      text: beans_text_149,
    },
    {
      path: "nop-persistence/nop-db-migration/src/main/resources/_vfs/nop/db-migration/beans/default.beans.xml",
      rel_path: "nop/db-migration/beans/default.beans.xml",
      sha256: "dad64f6f3bd559b4834ab996a6bd0c0920f9c09bb2039cb326f7ab2c771a94bc",
      text: beans_text_150,
    },
    {
      path: "nop-persistence/nop-dbtool/nop-dbtool-core/src/main/resources/_vfs/nop/dbtool/beans/dbtool-defaults.beans.xml",
      rel_path: "nop/dbtool/beans/dbtool-defaults.beans.xml",
      sha256: "a345ccf9f46de340ebc4935c9842d795c1bf1f0abd2f93f99ab6271c67ca0154",
      text: beans_text_151,
    },
    {
      path: "nop-persistence/nop-orm-geo/src/main/resources/_vfs/nop/orm/beans/nop-orm-geo.beans.xml",
      rel_path: "nop/orm/beans/nop-orm-geo.beans.xml",
      sha256: "c1e9d48b699b8c3e8cfc18001a011545026f2a8059380b67d62e9f4d997a07a5",
      text: beans_text_152,
    },
    {
      path: "nop-persistence/nop-orm-geo/src/test/resources/_vfs/nop/test/beans/app-test.beans.xml",
      rel_path: "nop/test/beans/app-test.beans.xml",
      sha256: "0505c380d8ffb481251acd436a89f9384bfbc03770d294dccdcb16f0f293667b",
      text: beans_text_153,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/beans/orm-defaults.beans.xml",
      rel_path: "nop/orm/beans/orm-defaults.beans.xml",
      sha256: "556a5d114df8650fe57249a29a6cb7f77fb76abcd567fdeff2f26b30f0a7f5cb",
      text: beans_text_154,
    },
    {
      path: "nop-quarkus/nop-quarkus-file/src/main/resources/_vfs/nop/file/beans/app-file-quarkus.beans.xml",
      rel_path: "nop/file/beans/app-file-quarkus.beans.xml",
      sha256: "a6dcde3baa02838bd1bd9fe95a706ec7b46178fe61e10938c18c9296b484639d",
      text: beans_text_155,
    },
    {
      path: "nop-quarkus/nop-quarkus-web-starter/src/main/resources/_vfs/nop/quarkus/beans/quarkus-defaults.beans.xml",
      rel_path: "nop/quarkus/beans/quarkus-defaults.beans.xml",
      sha256: "9eddbd5acea9b59cfc39b75b2003a75b0adcaad06260a66049c8e9cd079ab594",
      text: beans_text_156,
    },
    {
      path: "nop-report/nop-chart-report/src/main/resources/_vfs/nop/report/beans/report-chart-defaults.beans.xml",
      rel_path: "nop/report/beans/report-chart-defaults.beans.xml",
      sha256: "e9f9c9a6501f9b94e39023ef1bc69b418c0eb3036ad0a181a07e15c35902e13f",
      text: beans_text_157,
    },
    {
      path: "nop-report/nop-report-core/src/main/resources/_vfs/nop/report/beans/report-defaults.beans.xml",
      rel_path: "nop/report/beans/report-defaults.beans.xml",
      sha256: "7ee927434356e330999375aabf404e1b2fc308954d5152e5c7092a1756ea59f0",
      text: beans_text_158,
    },
    {
      path: "nop-report/nop-report-dao/src/main/resources/_vfs/nop/report/beans/_dao.beans.xml",
      rel_path: "nop/report/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_159,
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/beans/app-report-demo.beans.xml",
      rel_path: "nop/report/beans/app-report-demo.beans.xml",
      sha256: "b5c80a6213e3bdb6146b81eeff7e76d1346761b2a91099673f2eee6a16d1ccf6",
      text: beans_text_160,
    },
    {
      path: "nop-report/nop-report-ext/src/main/resources/_vfs/nop/report/beans/report-ext.beans.xml",
      rel_path: "nop/report/beans/report-ext.beans.xml",
      sha256: "30cef408091a35b69dbb94c44e064c435e2b17ac1a96011c9abbc58e17768d9c",
      text: beans_text_161,
    },
    {
      path: "nop-report/nop-report-pdf/src/main/resources/_vfs/nop/report/beans/report-pdf-defaults.beans.xml",
      rel_path: "nop/report/beans/report-pdf-defaults.beans.xml",
      sha256: "6731f713d4269989a596987762c6f28141f9bd207d08a5f670f3494a55b13f7d",
      text: beans_text_162,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/beans/_service.beans.xml",
      rel_path: "nop/report/beans/_service.beans.xml",
      sha256: "ef1571094a7a37f6cc5f523f3211a096d1f57311f22a792843b1db81a1520b7c",
      text: beans_text_163,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/beans/app-service.beans.xml",
      rel_path: "nop/report/beans/app-service.beans.xml",
      sha256: "bbd80e01d48e844ebc96b7f8149a9ebd602ee7c7ae9ab59e47b4cce9044948d9",
      text: beans_text_164,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/beans/report-auth.beans.xml",
      rel_path: "nop/report/beans/report-auth.beans.xml",
      sha256: "41059f7b01e84b905dd1409736ecde3bc7f0a9cb970180f9d8fbda74bab2d98b",
      text: beans_text_165,
    },
    {
      path: "nop-retry/nop-retry-dao/src/main/resources/_vfs/nop/retry/beans/_dao.beans.xml",
      rel_path: "nop/retry/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_166,
    },
    {
      path: "nop-retry/nop-retry-engine/src/main/resources/_vfs/nop/retry/beans/_engine.beans.xml",
      rel_path: "nop/retry/beans/_engine.beans.xml",
      sha256: "53a54eadddb3a9e70e72a06b40258ca2cd217ce53c182bd0802eac511ef428d4",
      text: beans_text_167,
    },
    {
      path: "nop-retry/nop-retry-engine/src/main/resources/_vfs/nop/retry/beans/app-engine.beans.xml",
      rel_path: "nop/retry/beans/app-engine.beans.xml",
      sha256: "474d2b83e46af7be9c7074b8aebbb9a5392dbb451bfbe518712a11ed708a069d",
      text: beans_text_168,
    },
    {
      path: "nop-retry/nop-retry-engine/src/test/resources/_vfs/nop/retry/beans/app-test.beans.xml",
      rel_path: "nop/retry/beans/app-test.beans.xml",
      sha256: "4deb99527c9a9790ee538ea69387fd00b8369c4cfaa4b4bfb1fb32ca32d5241f",
      text: beans_text_169,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/beans/_service.beans.xml",
      rel_path: "nop/retry/beans/_service.beans.xml",
      sha256: "42de88d23b3669546c0e1bcaaea9a3fd7982c9371610db379a01206b64dad154",
      text: beans_text_170,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/beans/app-service.beans.xml",
      rel_path: "nop/retry/beans/app-service.beans.xml",
      sha256: "1795e1886ec9c8467240d2b2933eaa2e3637767c15e222bccf8b4f0ec2370ebd",
      text: beans_text_171,
    },
    {
      path: "nop-retry/nop-retry-service/src/test/resources/_vfs/nop/retry/beans/app-test.beans.xml",
      rel_path: "nop/retry/beans/app-test.beans.xml",
      sha256: "a452d76bfe6ee3ae91cb11360d1386ce3fe22fe970cf468953954252ef592206",
      text: beans_text_172,
    },
    {
      path: "nop-rule/nop-rule-core/src/main/resources/_vfs/nop/rule/beans/_api-impl.beans.xml",
      rel_path: "nop/rule/beans/_api-impl.beans.xml",
      sha256: "1673873580ad5bc780a602d96d9b654a06a98e78e8011ee2e1f456d0e03180de",
      text: beans_text_173,
    },
    {
      path: "nop-rule/nop-rule-core/src/main/resources/_vfs/nop/rule/beans/rule-defaults.beans.xml",
      rel_path: "nop/rule/beans/rule-defaults.beans.xml",
      sha256: "3c1b9981c263507a7d32ffb8a51b5c3a4e47dc67dc530dde3f8a1fc4fdee6810",
      text: beans_text_174,
    },
    {
      path: "nop-rule/nop-rule-dao/src/main/resources/_vfs/nop/rule/beans/_dao.beans.xml",
      rel_path: "nop/rule/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_175,
    },
    {
      path: "nop-rule/nop-rule-dao/src/main/resources/_vfs/nop/rule/beans/app-rule-dao.beans.xml",
      rel_path: "nop/rule/beans/app-rule-dao.beans.xml",
      sha256: "c5e4806736be51453f0883ef12e199398e8d39c942cdc71adaef6a91d31209b7",
      text: beans_text_176,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/beans/_service.beans.xml",
      rel_path: "nop/rule/beans/_service.beans.xml",
      sha256: "82c134cc12cca4806287c36d924540473ee1917c5587a54fec803dc705ec713b",
      text: beans_text_177,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/beans/app-service.beans.xml",
      rel_path: "nop/rule/beans/app-service.beans.xml",
      sha256: "646a7d7bb975811328c1f139f36b8d6c12667108357b51b81749388d970e3194",
      text: beans_text_178,
    },
    {
      path: "nop-runner/nop-cli-core/src/test/resources/_vfs/nop/cli/db-migration/beans/entry-matrix.beans.xml",
      rel_path: "nop/cli/db-migration/beans/entry-matrix.beans.xml",
      sha256: "f53440d29b4769c89a8bb268b40e8728255994e39e019e6e5a4a6753633a7993",
      text: beans_text_179,
    },
    {
      path: "nop-runner/nop-cli-core/src/test/resources/_vfs/nop/cli/test/beans/cli-migration-test.beans.xml",
      rel_path: "nop/cli/test/beans/cli-migration-test.beans.xml",
      sha256: "7e9fb77c90ad3a8ab2201302b502dfb3c9585b908c275af910f77f4fd57bc79a",
      text: beans_text_180,
    },
    {
      path: "nop-search/nop-search-core/src/main/resources/_vfs/nop/search/beans/search-core.beans.xml",
      rel_path: "nop/search/beans/search-core.beans.xml",
      sha256: "7652281ba8b6601d9f1abbc476e959ac8c4a49bc0d2f7ba77748e2dac554a431",
      text: beans_text_181,
    },
    {
      path: "nop-search/nop-search-lucene/src/main/resources/_vfs/nop/search/beans/search-defaults.beans.xml",
      rel_path: "nop/search/beans/search-defaults.beans.xml",
      sha256: "7fdd9c5808ac0754e81365f0289cb8fc8f5b931105fc7139508e9f53b833a69d",
      text: beans_text_182,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/nop/auth/beans/auth-core-defaults.beans.xml",
      rel_path: "nop/auth/beans/auth-core-defaults.beans.xml",
      sha256: "d60073f4714fa7167171bfa58a816f26a6c92e9aead486080c3f91bc0b58e8d4",
      text: beans_text_183,
    },
    {
      path: "nop-service-framework/nop-biz-file-core/src/main/resources/_vfs/nop/file/beans/app-file-core.beans.xml",
      rel_path: "nop/file/beans/app-file-core.beans.xml",
      sha256: "88c3263558861393e5cba4eef1367c232444ee3b56b6c151635b2bcae8bb219f",
      text: beans_text_184,
    },
    {
      path: "nop-service-framework/nop-biz/src/main/resources/_vfs/nop/biz/beans/biz-defaults.beans.xml",
      rel_path: "nop/biz/beans/biz-defaults.beans.xml",
      sha256: "8986a1e0c1be4ec455780c7f9e2623a4564ba653c8783983651d02363d598c45",
      text: beans_text_185,
    },
    {
      path: "nop-service-framework/nop-biz/src/main/resources/_vfs/nop/biz/defaults/service-base.beans.xml",
      rel_path: "nop/biz/defaults/service-base.beans.xml",
      sha256: "513c770699db2daddc0f3e4a041ee9e40e7205635e2bb684eac05db736df4710",
      text: beans_text_186,
    },
    {
      path: "nop-service-framework/nop-biz/src/test/resources/_vfs/nop/test/beans/app-test.beans.xml",
      rel_path: "nop/test/beans/app-test.beans.xml",
      sha256: "bec8bb6d445a5223a4ec613b4afa49e1122176c7c3cf1be6db428fee70f5adee",
      text: beans_text_187,
    },
    {
      path: "nop-service-framework/nop-biz/src/test/resources/_vfs/nop/test/beans/trace-collector-injectvalue.beans.xml",
      rel_path: "nop/test/beans/trace-collector-injectvalue.beans.xml",
      sha256: "41da078961eaf061065d5befa623d2389e1af8f7f3786d1661d7b68dbbc384dd",
      text: beans_text_188,
    },
    {
      path: "nop-service-framework/nop-gateway/src/main/resources/_vfs/nop/gateway/beans/gateway-defaults.beans.xml",
      rel_path: "nop/gateway/beans/gateway-defaults.beans.xml",
      sha256: "b0b363e4eb252f6615601c0e45cc1f30ca9c2430ab3e3b05c2fc9f0616e7dc07",
      text: beans_text_189,
    },
    {
      path: "nop-service-framework/nop-gateway/src/test/resources/_vfs/nop/test/beans/test-gateway-http-client.beans.xml",
      rel_path: "nop/test/beans/test-gateway-http-client.beans.xml",
      sha256: "982ff2ca747ad5b8a2c0eab9f7ecda824b00117ce55a4b58f5c6027e801a7922",
      text: beans_text_190,
    },
    {
      path: "nop-service-framework/nop-graphql/nop-graphql-core/src/main/resources/_vfs/nop/graphql/beans/subscription-defaults.beans.xml",
      rel_path: "nop/graphql/beans/subscription-defaults.beans.xml",
      sha256: "09ec93e6cca45e5555fa581b94fc5d9fdddccdd4d413c5ae6353e47e5948f928",
      text: beans_text_191,
    },
    {
      path: "nop-service-framework/nop-graphql/nop-graphql-grpc/src/main/resources/_vfs/nop/rpc/beans/grpc-defaults.beans.xml",
      rel_path: "nop/rpc/beans/grpc-defaults.beans.xml",
      sha256: "9aadd3f3b8b27385152727551bb1ebfddaa208f80aa5b63e765371ba73429c67",
      text: beans_text_192,
    },
    {
      path: "nop-service-framework/nop-graphql/nop-graphql-grpc/src/test/resources/_vfs/nop/rpc/beans/app-rpc.beans.xml",
      rel_path: "nop/rpc/beans/app-rpc.beans.xml",
      sha256: "c3d2d8d2a618ee67fb6e0e8afccdcebe9d00b4752baa6d604fa21c81f3d6ddca",
      text: beans_text_193,
    },
    {
      path: "nop-spring/nop-spring-delta/src/main/resources/_vfs/nop/spring/beans/spring-base.beans.xml",
      rel_path: "nop/spring/beans/spring-base.beans.xml",
      sha256: "b097f7c590838d4c767d761450d5e653ed58b7344ded6b7e741f8739c9a8ac37",
      text: beans_text_194,
    },
    {
      path: "nop-spring/nop-spring-file/src/main/resources/_vfs/nop/file/beans/app-file-spring.beans.xml",
      rel_path: "nop/file/beans/app-file-spring.beans.xml",
      sha256: "9bc2ef2b96a55b126abbd15965f72a7ff2b200c31a90e9d42b553eb1a7818adf",
      text: beans_text_195,
    },
    {
      path: "nop-stream/nop-stream-connector-batch/src/main/resources/_vfs/nop/stream/beans/connector-batch.beans.xml",
      rel_path: "nop/stream/beans/connector-batch.beans.xml",
      sha256: "b19120cd49dfa79ec84135a282a8b85512e6d60ae90815ba5e001dccc55f714b",
      text: beans_text_196,
    },
    {
      path: "nop-stream/nop-stream-connector-debezium/src/main/resources/_vfs/nop/stream/beans/connector-debezium.beans.xml",
      rel_path: "nop/stream/beans/connector-debezium.beans.xml",
      sha256: "8933394e5185ea331d49f2f689deae2247b7accb5a2961743c734311377052b2",
      text: beans_text_197,
    },
    {
      path: "nop-stream/nop-stream-connector-jdbc/src/main/resources/_vfs/nop/stream/beans/connector-jdbc.beans.xml",
      rel_path: "nop/stream/beans/connector-jdbc.beans.xml",
      sha256: "ddd5b8e207b5323c6c8cc1d5ac662936241ec5410b9a48f2746d70142413575a",
      text: beans_text_198,
    },
    {
      path: "nop-stream/nop-stream-connector-kafka/src/main/resources/_vfs/nop/stream/beans/connector-kafka.beans.xml",
      rel_path: "nop/stream/beans/connector-kafka.beans.xml",
      sha256: "180a4c2822b8aebf93a69d3ff3f42c2092f53b4b60f0e8c432243a34149303bc",
      text: beans_text_199,
    },
    {
      path: "nop-stream/nop-stream-connector/src/main/resources/_vfs/nop/stream/beans/connector-file.beans.xml",
      rel_path: "nop/stream/beans/connector-file.beans.xml",
      sha256: "2a9db74d9f5288c6ddcde9e8c75a93fa5fc3be4c6cd12a051d2889a599d1e65e",
      text: beans_text_200,
    },
    {
      path: "nop-stream/nop-stream-connector/src/main/resources/_vfs/nop/stream/beans/connector-message.beans.xml",
      rel_path: "nop/stream/beans/connector-message.beans.xml",
      sha256: "d7f35344403b6fed62dc2de776bca7eede609d9e5fa6caea43d136c9ea592a9b",
      text: beans_text_201,
    },
    {
      path: "nop-stream/nop-stream-flow/src/test/resources/_vfs/nop/stream/test/test-empty.beans.xml",
      rel_path: "nop/stream/test/test-empty.beans.xml",
      sha256: "30f1a0d92a07fc4f8659da2f0b0205c57842368990c8176ced5d817b32e07b6e",
      text: beans_text_202,
    },
    {
      path: "nop-stream/nop-stream-flow/src/test/resources/_vfs/nop/stream/test/test-join-pipeline.beans.xml",
      rel_path: "nop/stream/test/test-join-pipeline.beans.xml",
      sha256: "389dc02e5ee4243f0e69b7984861abf7e5e5db6be40de219326cd8fb9d0e111e",
      text: beans_text_203,
    },
    {
      path: "nop-stream/nop-stream-flow/src/test/resources/_vfs/nop/stream/test/test-param-agg.beans.xml",
      rel_path: "nop/stream/test/test-param-agg.beans.xml",
      sha256: "e1ba91153cc9b0782fad62c0bca98773f20d87468707a5f47d91e83dc55022e0",
      text: beans_text_204,
    },
    {
      path: "nop-stream/nop-stream-flow/src/test/resources/_vfs/nop/stream/test/test-reduce-pipeline.beans.xml",
      rel_path: "nop/stream/test/test-reduce-pipeline.beans.xml",
      sha256: "40c7e2ea823dac5546895ba99ee58b8fa6f1efe8ef53ee25102b687da0267f3a",
      text: beans_text_205,
    },
    {
      path: "nop-stream/nop-stream-flow/src/test/resources/_vfs/nop/stream/test/test-smoke.beans.xml",
      rel_path: "nop/stream/test/test-smoke.beans.xml",
      sha256: "5cf1d2a194be01b9ed1dced000b5659c06ed69ea60621ed8c7098e72426a1e5e",
      text: beans_text_206,
    },
    {
      path: "nop-stream/nop-stream-flow/src/test/resources/_vfs/nop/stream/test/test-sql-expansion.beans.xml",
      rel_path: "nop/stream/test/test-sql-expansion.beans.xml",
      sha256: "a97ef03ec79410d733ead2df872124ff7b6f59551545b251e6fb1baf7b862d61",
      text: beans_text_207,
    },
    {
      path: "nop-stream/nop-stream-flow/src/test/resources/_vfs/nop/stream/test/test-union-pipeline.beans.xml",
      rel_path: "nop/stream/test/test-union-pipeline.beans.xml",
      sha256: "69515b688450324ae69333a5a463aff54a03dbf507b4015c272a5e254a50e0d3",
      text: beans_text_208,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/main/resources/_vfs/nop/stream/beans/stream-control-rpc.beans.xml",
      rel_path: "nop/stream/beans/stream-control-rpc.beans.xml",
      sha256: "5a00ac02909236317b0220839ae98cb444290f968b4715f3577350eeef681b85",
      text: beans_text_209,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/main/resources/_vfs/nop/stream/beans/stream-data-plane.beans.xml",
      rel_path: "nop/stream/beans/stream-data-plane.beans.xml",
      sha256: "1659e9998219c8ff8e965f0243f447b73846a53eeb2c87ee074b27dc10924e27",
      text: beans_text_210,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/test-dim-lookup-pipeline.beans.xml",
      rel_path: "nop/stream/test/test-dim-lookup-pipeline.beans.xml",
      sha256: "74d9d7a411fa0ba40676fc0ce3460a7bccc8e35f712a05c44683eb774cabbfed",
      text: beans_text_211,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/test-rate-limit-e2e.beans.xml",
      rel_path: "nop/stream/test/test-rate-limit-e2e.beans.xml",
      sha256: "a49f88443104c1a7b535835864745f0facfb1fb22f3c57803928299fddb8928e",
      text: beans_text_212,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/test-side-output-pipeline.beans.xml",
      rel_path: "nop/stream/test/test-side-output-pipeline.beans.xml",
      sha256: "49a15cf0c27ef0a16fa31b4cef8127159ecb07998f8334f8b63c122db168797d",
      text: beans_text_213,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/test-table-id-e2e.beans.xml",
      rel_path: "nop/stream/test/test-table-id-e2e.beans.xml",
      sha256: "02819d1940d3434df00595a826ae518f0cf436f069a14fc9bdbe361c46719fc4",
      text: beans_text_214,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/wi21-stability.beans.xml",
      rel_path: "nop/stream/test/wi21-stability.beans.xml",
      sha256: "ba3a5a79b617aa69672a884ad8d8f1a526ac40666ece43fd2bf37b398faf97ff",
      text: beans_text_215,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e1-statemachine.beans.xml",
      rel_path: "nop/stream/test/xdsl-e1-statemachine.beans.xml",
      sha256: "ddd4e90398e1c2dbd69913c019628f70a13dc79ebe21cf98b105dc46ab69f8c7",
      text: beans_text_216,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e10-hazelcast-window.beans.xml",
      rel_path: "nop/stream/test/xdsl-e10-hazelcast-window.beans.xml",
      sha256: "f9d18a513bb6cc04c6bb98c93547aba1733a31cfae8b5d85540ee5070fbf5c6c",
      text: beans_text_217,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e11-enrichment.beans.xml",
      rel_path: "nop/stream/test/xdsl-e11-enrichment.beans.xml",
      sha256: "675245d275633df9bc57210f0125b014e57fa6e0b6415dee79672da3986be1ee",
      text: beans_text_218,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e12-early-tail.beans.xml",
      rel_path: "nop/stream/test/xdsl-e12-early-tail.beans.xml",
      sha256: "ac7527f3b38723445ba2eedc00fa5edf2dfa4500fdfbb72234400434cedf1f60",
      text: beans_text_219,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e2-topspeed.beans.xml",
      rel_path: "nop/stream/test/xdsl-e2-topspeed.beans.xml",
      sha256: "5dc09edc63f359e4f276168d74da65d380110f3f4bfc5fa0b14aa9c956e1bbea",
      text: beans_text_220,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e3-sideoutput.beans.xml",
      rel_path: "nop/stream/test/xdsl-e3-sideoutput.beans.xml",
      sha256: "8e9cdfdcb4bafb09c383af7fae0dc044ea28db16e8e1ee8f3f7b660ea99ff792",
      text: beans_text_221,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e4-windowjoin.beans.xml",
      rel_path: "nop/stream/test/xdsl-e4-windowjoin.beans.xml",
      sha256: "a1692fd86f6fb7f8f03ace1c136726739c6ccc0d2a887d0eaf48d4a11aed1847",
      text: beans_text_222,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e5-newstimer.beans.xml",
      rel_path: "nop/stream/test/xdsl-e5-newstimer.beans.xml",
      sha256: "2f282d8cd392451f335b79fec7dd68117b0bd64528f57d652ef7d40d4425fed1",
      text: beans_text_223,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e6-async.beans.xml",
      rel_path: "nop/stream/test/xdsl-e6-async.beans.xml",
      sha256: "00635ce1b64ecb72c38d9c1dcdd2d12f728f81e9c3f947de036f0d846ea34648",
      text: beans_text_224,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e7-tablesql.beans.xml",
      rel_path: "nop/stream/test/xdsl-e7-tablesql.beans.xml",
      sha256: "af110b7385fe8093e3a9d576e70a2f30e857eedb305a78a266766fbec6b4eb80",
      text: beans_text_225,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e8-seatunnel-multi.beans.xml",
      rel_path: "nop/stream/test/xdsl-e8-seatunnel-multi.beans.xml",
      sha256: "d88f9c9392e95391b4936aafb265885067bda47c6ab8a37c7b4999e803dfb388",
      text: beans_text_226,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/test/resources/_vfs/nop/stream/test/xdsl-e9-tdengine-window.beans.xml",
      rel_path: "nop/stream/test/xdsl-e9-tdengine-window.beans.xml",
      sha256: "d7d1dd5adb9e70ebc5d1778604ba32a9d107f5ae7526add9af92e76652c1263f",
      text: beans_text_227,
    },
    {
      path: "nop-stream/nop-stream-sql/src/main/resources/_vfs/nop/stream/sql/beans/app-aggregator.beans.xml",
      rel_path: "nop/stream/sql/beans/app-aggregator.beans.xml",
      sha256: "a35008bc82c2f65f346fbc02a2de321d4ff16ea52cf7923c49866503b8bee54f",
      text: beans_text_228,
    },
    {
      path: "nop-stream/nop-stream-sql/src/main/resources/_vfs/nop/stream/sql/beans/app-sql-compiler.beans.xml",
      rel_path: "nop/stream/sql/beans/app-sql-compiler.beans.xml",
      sha256: "0db5214f6bb21d9755bc9f9b29f36343767b4c233bb089aac7bc9416cb423f2f",
      text: beans_text_229,
    },
    {
      path: "nop-stream/nop-stream-sql/src/test/resources/_vfs/nop/stream/sql/test/sql-compile.beans.xml",
      rel_path: "nop/stream/sql/test/sql-compile.beans.xml",
      sha256: "5f0803364e06b974a71968f7bdd5a270a4809187f102b2c2ffc3cb6c90540f54",
      text: beans_text_230,
    },
    {
      path: "nop-sys/nop-sys-dao/src/main/resources/_vfs/nop/sys/beans/_dao.beans.xml",
      rel_path: "nop/sys/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_231,
    },
    {
      path: "nop-sys/nop-sys-dao/src/main/resources/_vfs/nop/sys/beans/app-dao.beans.xml",
      rel_path: "nop/sys/beans/app-dao.beans.xml",
      sha256: "09ced94b2ba51436eac37c50d4b3395209a619e7f4fc5897c934ecb4cbce65b3",
      text: beans_text_232,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/beans/_service.beans.xml",
      rel_path: "nop/sys/beans/_service.beans.xml",
      sha256: "60502d44c777092037b06809aafe61cd28bfeea96cdb61559c2930671b215b39",
      text: beans_text_233,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/beans/app-service.beans.xml",
      rel_path: "nop/sys/beans/app-service.beans.xml",
      sha256: "c070f92be6b2beee9b5e861ea928551355f8db6a6c6854ea1fc20951746d49eb",
      text: beans_text_234,
    },
    {
      path: "nop-task/nop-task-core/src/main/resources/_vfs/nop/task/beans/task-defaults.beans.xml",
      rel_path: "nop/task/beans/task-defaults.beans.xml",
      sha256: "d1128a351980d845b9309281d17631c3e3a3d92bb1e5c34a5341d675fe6d523f",
      text: beans_text_235,
    },
    {
      path: "nop-task/nop-task-dao/src/main/resources/_vfs/nop/task/beans/_dao.beans.xml",
      rel_path: "nop/task/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_236,
    },
    {
      path: "nop-task/nop-task-ext/src/main/resources/_vfs/nop/task/beans/task-ext.beans.xml",
      rel_path: "nop/task/beans/task-ext.beans.xml",
      sha256: "3cebe393b3490718907a5a17e647e786829c7faa70b1def23448772d81169c5e",
      text: beans_text_237,
    },
    {
      path: "nop-task/nop-task-ext/src/test/resources/_vfs/nop/task/test/beans/test-reliability.beans.xml",
      rel_path: "nop/task/test/beans/test-reliability.beans.xml",
      sha256: "359e8339a379c7603ef0bcaa8b8f566b529d79d190b5becaaaf4147080d9d111",
      text: beans_text_238,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/beans/_service.beans.xml",
      rel_path: "nop/task/beans/_service.beans.xml",
      sha256: "228f49737f8cf08dbf9811ccad58aafcbb912e95406ca5a4dff90a3f6f5c9e9f",
      text: beans_text_239,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/beans/app-service.beans.xml",
      rel_path: "nop/task/beans/app-service.beans.xml",
      sha256: "646a7d7bb975811328c1f139f36b8d6c12667108357b51b81749388d970e3194",
      text: beans_text_240,
    },
    {
      path: "nop-task/nop-task-service/src/test/resources/_vfs/nop/task/beans/custom.beans.xml",
      rel_path: "nop/task/beans/custom.beans.xml",
      sha256: "39e55d61e4563f00d3ea4ce9a645d3cf5dca4c8a22bfbd6b77dd32597574ec99",
      text: beans_text_241,
    },
    {
      path: "nop-tcc/nop-tcc-core/src/main/resources/_vfs/nop/tcc/beans/tcc-core-defaults.beans.xml",
      rel_path: "nop/tcc/beans/tcc-core-defaults.beans.xml",
      sha256: "bb6dacd7fdbe2a81107bbd40173cb9785d657f45e43ef3d069bc295ef4f69a29",
      text: beans_text_242,
    },
    {
      path: "nop-tcc/nop-tcc-dao/src/main/resources/_vfs/nop/tcc/beans/_dao.beans.xml",
      rel_path: "nop/tcc/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_243,
    },
    {
      path: "nop-tcc/nop-tcc-dao/src/main/resources/_vfs/nop/tcc/beans/app-dao.beans.xml",
      rel_path: "nop/tcc/beans/app-dao.beans.xml",
      sha256: "cb97e444f2eeee1aa8201dd3a579820f95b3d82d1164bdcf8713b8967ca422e4",
      text: beans_text_244,
    },
    {
      path: "nop-tcc/nop-tcc-dao/src/test/resources/_vfs/nop/tcc/beans/app-test.beans.xml",
      rel_path: "nop/tcc/beans/app-test.beans.xml",
      sha256: "53e6cc4bc229278d30491107f39d09080cf5b18f61c38bb8b1e27059d5637073",
      text: beans_text_245,
    },
    {
      path: "nop-tcc/nop-tcc-integration/src/main/resources/_vfs/nop/tcc/integration/beans/tcc-gateway.beans.xml",
      rel_path: "nop/tcc/integration/beans/tcc-gateway.beans.xml",
      sha256: "35e17416100a09cfdd242de3c81e7a4be567793d02f8375de8e3d54635cf79ac",
      text: beans_text_246,
    },
    {
      path: "nop-tcc/nop-tcc-service/src/main/resources/_vfs/nop/tcc/beans/_service.beans.xml",
      rel_path: "nop/tcc/beans/_service.beans.xml",
      sha256: "7c174dd77ceb1167a4fab893f80693472f0fcfca4215a18d2e63a948bc9003fe",
      text: beans_text_247,
    },
    {
      path: "nop-tcc/nop-tcc-service/src/main/resources/_vfs/nop/tcc/beans/app-service.beans.xml",
      rel_path: "nop/tcc/beans/app-service.beans.xml",
      sha256: "646a7d7bb975811328c1f139f36b8d6c12667108357b51b81749388d970e3194",
      text: beans_text_248,
    },
    {
      path: "nop-tcc/nop-tcc-service/src/test/resources/_vfs/nop/tcc/beans/app-test.beans.xml",
      rel_path: "nop/tcc/beans/app-test.beans.xml",
      sha256: "36d427ef0ead37a4207d8b3afcfc36c72ba9abfd8a2929eef85fc2bfe1496234",
      text: beans_text_249,
    },
    {
      path: "nop-tools/nop-git/nop-git-ioc/src/main/resources/_vfs/nop/git/beans/git-ioc.beans.xml",
      rel_path: "nop/git/beans/git-ioc.beans.xml",
      sha256: "0790cffb7ebb33e016c4af0c07f0ee815c825311465ed4ca3de2d8b6c52be021",
      text: beans_text_250,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-graphql/src/main/resources/_vfs/nop/lint/beans/app-lint.beans.xml",
      rel_path: "nop/lint/beans/app-lint.beans.xml",
      sha256: "83a6af6402c5cfae02851e1b4577b9e41390f013866dee6eadd1e58c2c7d8425",
      text: beans_text_251,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-bean-naming/invalid/basic.beans.xml",
      rel_path: "test/lint/suites/nop/nop-bean-naming/invalid/basic.beans.xml",
      sha256: "df38419772d172309853c00738c867748e8bc15c928dbe1f0b2f6e34608202c9",
      text: beans_text_252,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-bean-naming/valid/clean.beans.xml",
      rel_path: "test/lint/suites/nop/nop-bean-naming/valid/clean.beans.xml",
      sha256: "4395e0c45d31ea2a04927757390c9e39544577452c259ea00e2cc8eb4185423a",
      text: beans_text_253,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-graphql/src/main/resources/_vfs/nop/refactor/beans/app-refactor.beans.xml",
      rel_path: "nop/refactor/beans/app-refactor.beans.xml",
      sha256: "d956bc5f44d95e577b61a7fc9672bd2d9198583b3eb533c862c714175e9751a0",
      text: beans_text_254,
    },
    {
      path: "nop-tools/nop-treesitter/src/main/resources/_vfs/nop/treesitter/beans/app-treesitter.beans.xml",
      rel_path: "nop/treesitter/beans/app-treesitter.beans.xml",
      sha256: "1989481a573afdc7ad81c0bc32c5e3692345879aa2c0d9223ebb2e0677a962d6",
      text: beans_text_255,
    },
    {
      path: "nop-utils/nop-shell/src/main/resources/_vfs/nop/shell/beans/shell-defaults.beans.xml",
      rel_path: "nop/shell/beans/shell-defaults.beans.xml",
      sha256: "9cf8d6c9a8902d873580bd3fffe957cfae38a2d252c953c42f86af04098fd069",
      text: beans_text_256,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/beans/_api-impl.beans.xml",
      rel_path: "nop/wf/beans/_api-impl.beans.xml",
      sha256: "955d87fc87faa603fc7b30d7dd201fe0ed7e0c7ae0167ad94c3ae82dffc9ef8a",
      text: beans_text_257,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/beans/wf-core.beans.xml",
      rel_path: "nop/wf/beans/wf-core.beans.xml",
      sha256: "0332ff31cddca0c7f0ab76b2d29516e662b4d3644d691b1c574cc8d2571d34a6",
      text: beans_text_258,
    },
    {
      path: "nop-wf/nop-wf-dao/src/main/resources/_vfs/nop/wf/beans/_dao.beans.xml",
      rel_path: "nop/wf/beans/_dao.beans.xml",
      sha256: "3494bc520ca2d1f9b885440c8d619130d1415a852a133763a05361e68f6b8610",
      text: beans_text_259,
    },
    {
      path: "nop-wf/nop-wf-dao/src/main/resources/_vfs/nop/wf/beans/wf-dao.beans.xml",
      rel_path: "nop/wf/beans/wf-dao.beans.xml",
      sha256: "e2b8887b62067cc2d0520ca773f541f3964ca085ab91464729b1632111b81e9c",
      text: beans_text_260,
    },
    {
      path: "nop-wf/nop-wf-scheduler/src/main/resources/_vfs/nop/wf/beans/app-scheduler.beans.xml",
      rel_path: "nop/wf/beans/app-scheduler.beans.xml",
      sha256: "79e481334dc7187252874e343e96e6586c55f4e8eaa6515380040e9dc47e7c1e",
      text: beans_text_261,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/beans/_service.beans.xml",
      rel_path: "nop/wf/beans/_service.beans.xml",
      sha256: "7c3692711e8716c319391f5b2fc4fa60b2ff617b407d5c342e1ced637d4987bd",
      text: beans_text_262,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/beans/app-service.beans.xml",
      rel_path: "nop/wf/beans/app-service.beans.xml",
      sha256: "9ac2f4cee0e71c53f8af329f069ed7a832268bd6bb40360028e3188664bb45dc",
      text: beans_text_263,
    },
  ]
}

///|
/// inventory `beans` family 全量 item 数（total = src + build）。
pub const EXPECTED_BEANS_COUNT : Int32 = 506

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_BEANS_SRC_COUNT : Int32 = 264

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_BEANS_BUILD_COUNT : Int32 = 242
