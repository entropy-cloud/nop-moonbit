/// inventory `xml-model` family 全量语料（582 items = src 291 +
/// 构建副本 291（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct ModelXmlModelCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 xmlmodel_text_0
let xmlmodel_text_0 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"read-spill\">\n" +
  "    <meta>true</meta>\n" +
  "    <schema>\n" +
  "        <read-spill>\n" +
  "            <id>!string</id>\n" +
  "        </read-spill>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Reads back the full text of an oversized tool result that was spilled to the session spill store (design §3.3). Use when a tool result contains a [SPILL_REF id=...] marker: the inline preview is truncated but the full content is retrievable.\n" +
  "\n" +
  "**Parameters**:\n" +
  "- `id`: the spill id from the [SPILL_REF id=...] marker in the inline preview (e.g. \"sess-1-spill-1-xxxx\").\n" +
  "\n" +
  "**Semantics**:\n" +
  "- Returns the full spilled tool-result text as a normal tool result (may itself be spilled/truncated again if oversized; SPILL_REF nesting is allowed).\n" +
  "- An unknown or expired id returns an explicit error — the id is session-scoped and in-memory; it becomes invalid after a crash/restart (re-run the tool that produced it).\n" +
  "- Not subject to activeTags filtering (meta tool).]]></description>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_1
let xmlmodel_text_1 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"set-active-tags\">\n" +
  "    <meta>true</meta>\n" +
  "    <schema>\n" +
  "        <set-active-tags>\n" +
  "            <tags xdef:body-type=\"list\">\n" +
  "                <tag>!string</tag>\n" +
  "            </tags>\n" +
  "        </set-active-tags>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Runtime tool-visibility switch. Replaces the current session's active tool tags. Only affects the current session; the next ReAct iteration re-evaluates which tools are exposed to the LLM.\n" +
  "\n" +
  "**Parameters**:\n" +
  "- `tags`: array of tag names to activate (e.g. [\"readonly\", \"channel:webui\"]). An empty array clears all active tags (= full visibility, no tag filtering).\n" +
  "\n" +
  "**Semantics**:\n" +
  "- Tools whose tags intersect the active set remain visible.\n" +
  "- Tools without tags are hidden when activeTags is non-empty (they don't match any active tag).\n" +
  "- Meta tools (like this one) are always visible regardless of activeTags.\n" +
  "- This overwrites the previous active tags — it does not merge.]]></description>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_2
let xmlmodel_text_2 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"task-output\">\n" +
  "    <meta>true</meta>\n" +
  "    <schema>\n" +
  "        <task-output taskId=\"!string\">\n" +
  "        </task-output>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Reads the status and captured output (tail) of a background task started with runInBackground=true.\n" +
  "\n" +
  "**Parameters**:\n" +
  "- `taskId`: the id from the `[BACKGROUND_TASK started taskId=...]` confirmation.\n" +
  "\n" +
  "**Semantics**:\n" +
  "- Returns the task status (RUNNING / COMPLETED / FAILED / TIMEOUT), total byte count, and the captured output tail (last 8KB).\n" +
  "- Idempotent and repeatable — reading never consumes the result; the completion notification is separate and arrives exactly once.\n" +
  "- An unknown taskId returns an explicit error (in-memory registry; ids do not survive a process restart).\n" +
  "- Tasks submitted by another session are refused (same-session default).\n" +
  "- Not subject to activeTags filtering (meta tool).]]></description>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_3
let xmlmodel_text_3 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"task-stop\">\n" +
  "    <meta>true</meta>\n" +
  "    <schema>\n" +
  "        <task-stop taskId=\"!string\">\n" +
  "        </task-stop>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Stops (cancels) a running background task started with runInBackground=true.\n" +
  "\n" +
  "**Parameters**:\n" +
  "- `taskId`: the id from the `[BACKGROUND_TASK started taskId=...]` confirmation.\n" +
  "\n" +
  "**Semantics**:\n" +
  "- Cancels the task: the sandboxed process is killed via the progress-tracker channel when available, otherwise the fork future is cancelled.\n" +
  "- Idempotent: stopping an already-finished task reports its terminal status without state change.\n" +
  "- An unknown taskId returns an explicit error. Tasks from another session are refused.\n" +
  "- Not subject to activeTags filtering (meta tool).]]></description>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_4
let xmlmodel_text_4 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"team-execute-flow\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <team-execute-flow id=\"!int\" explanation=\"!string\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Executes the caller's team's task DAG end to end (plan 239 / L4-team-execute-flow-llm-tool). The team's tasks (created via team-task-create with optional blockedBy dependencies) are scheduled and executed in dependency order; unbound members are auto-spawned when a functional member spawner is wired.\n" +
  "\n" +
  "**Parameters**: none. The caller's team is resolved from the session (no teamId parameter — an LLM can only orchestrate its own team).\n" +
  "\n" +
  "**Semantics**:\n" +
  "- ACL: `execute` action requires WRITE (LEAD/MEMBER allowed, non-members denied).\n" +
  "- Async: the tool call completes when the DAG completes (not when the synchronous call returns).\n" +
  "- Honest results: success returns `{success:true, completedTaskIds, startOrder, completionOrder}`; a DAG node failure returns `{success:false, failedTaskId, skippedTaskIds, completedTaskIds}` so the LLM can retry or give up. Structural failures (empty task set / unknown team / cyclic blockedBy) return an explicit error.\n" +
  "- Honest fail-loud: if team functionality or the task store is not enabled (NoOp defaults) the tool reports the flow was NOT executed — never a silent success.]]></description>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_5
let xmlmodel_text_5 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"team-send-message\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <team-send-message id=\"!int\" explanation=\"!string\" to=\"!string\">\n" +
  "            <body>string</body>\n" +
  "            <input>string</input>\n" +
  "        </team-send-message>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Sends an asynchronous (fire-and-forget) message to a team member's inbox topic. Resolves the caller's team from the session, then delivers the body to the inbox of the member named by `to`.\n" +
  "\n" +
  "**Parameters**:\n" +
  "- `to`: target member name (required). The member must exist in the caller's team and have a bound session.\n" +
  "- `body`: message body (required unless `input` is used).\n" +
  "- `input`: message body alias for `body` (used when the arguments arrive as free text).\n" +
  "\n" +
  "**Semantics**:\n" +
  "- The caller's team is resolved via session reverse-lookup (no teamId parameter — an LLM can only message its own team).\n" +
  "- ACL: `send` action requires WRITE (LEAD/MEMBER allowed, non-members denied).\n" +
  "- Returns a delivery confirmation noting the target topic and correlationId.\n" +
  "- Honest fail-loud: if team functionality is not enabled (NoOp team manager) the tool reports the operation was NOT performed — it never pretends success. A missing member / unbound session returns an explicit error.]]></description>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_6
let xmlmodel_text_6 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"team-status\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <team-status id=\"!int\" explanation=\"!string\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Queries the caller's team status and returns a structured JSON summary: teamId, teamName, status, member list (memberName / role / sessionId / actorId / bound) and the team's task count.\n" +
  "\n" +
  "**Parameters**: none. The caller's team is resolved from the session (no teamId parameter).\n" +
  "\n" +
  "**Semantics**:\n" +
  "- ACL: `view` action requires READ (LEAD/MEMBER allowed, non-members denied).\n" +
  "- Honest fail-loud: if team functionality is not enabled (NoOp team manager) the tool reports the status was NOT returned — it never fabricates a team snapshot. A caller not bound to any team returns an explicit error.]]></description>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_7
let xmlmodel_text_7 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"team-task-create\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <team-task-create id=\"!int\" explanation=\"!string\" subject=\"!string\">\n" +
  "            <description>string</description>\n" +
  "            <blockedBy>string</blockedBy>\n" +
  "        </team-task-create>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Creates a new task in the caller's team's shared task store and returns the generated taskId + initial status.\n" +
  "\n" +
  "**Parameters**:\n" +
  "- `subject`: short task title (required).\n" +
  "- `description`: longer task description (optional).\n" +
  "- `blockedBy`: comma-separated list of dependency task IDs (optional, stored verbatim; the task DAG resolves them at flow-execution time).\n" +
  "\n" +
  "**Semantics**:\n" +
  "- The caller's team is resolved via session reverse-lookup (no teamId parameter).\n" +
  "- ACL: `create` action requires WRITE (LEAD/MEMBER allowed, non-members denied).\n" +
  "- Honest fail-loud: if team functionality or the team task store is not enabled (NoOp defaults) the tool reports the task was NOT created — it never returns a fake taskId.]]></description>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_8
let xmlmodel_text_8 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"team-task-update\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <team-task-update id=\"!int\" explanation=\"!string\" taskId=\"!string\" action=\"!string\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Drives the team task state machine (claim / complete / abandon) on the caller's team's shared task store.\n" +
  "\n" +
  "**Parameters**:\n" +
  "- `taskId`: the task identity returned by team-task-create (required).\n" +
  "- `action`: one of `claim` / `complete` / `abandon` (required, case-insensitive). `complete` applies only to a CLAIMED task; `abandon` on an unclaimed (CREATED) task is an ADMIN-only operation (MEMBER is denied).\n" +
  "\n" +
  "**Semantics**:\n" +
  "- The task must belong to the caller's team (cross-team taskId is rejected).\n" +
  "- ACL: `claim`/`complete`/`abandon-claimed` require EXECUTE; `abandon-unclaimed` requires ADMIN (LEAD only).\n" +
  "- Honest fail-loud: if team functionality or the task store is not enabled (NoOp defaults) the tool reports the operation was NOT performed. An illegal state transition returns an explicit \"not applied + current status\" result — never a silent success.]]></description>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_9
let xmlmodel_text_9 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-team-delta-base\"\n" +
  "       x:extends=\"super\">\n" +
  "\n" +
  "    <team teamName=\"delta-overridden-team\" description=\"delta-overridden description\"\n" +
  "          leadAgentName=\"test-team-delta-base\" maxParallelMembers=\"2\"\n" +
  "          x:override=\"replace\">\n" +
  "        <members>\n" +
  "            <member name=\"test-team-delta-base\" agentModel=\"test-team-delta-base\" role=\"LEAD\"/>\n" +
  "            <member name=\"gamma\" agentModel=\"gamma-agent\" role=\"MEMBER\"/>\n" +
  "        </members>\n" +
  "    </team>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_10
let xmlmodel_text_10 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider 配置（无 <accounts>）。\n" +
  "    用于 DefaultAgentEngine 端到端测试：QUOTA/AUTH FALLBACK → 空账号链 → fail-loud。\n" +
  "    真实账号链切换测试用 LlmCallCoordinator 直接构造 + 假 resolver（单元测试隔离）。\n" +
  "    -->\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_11
let xmlmodel_text_11 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-agent\">\n" +
  "\n" +
  "    <description>A minimal test agent</description>\n" +
  "\n" +
  "    <prompt>You are a helpful assistant.</prompt>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_12
let xmlmodel_text_12 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-background-agent\">\n" +
  "\n" +
  "    <description>E2E test agent for plan 2301 (WI25) background task mode</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.7\"/>\n" +
  "\n" +
  "    <tools>bash,task-output,task-stop</tools>\n" +
  "\n" +
  "    <prompt>You are a task agent. Use the bash tool (runInBackground) and the task tools.</prompt>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_13
let xmlmodel_text_13 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-filter-chain-agent\">\n" +
  "\n" +
  "    <description>Fixture for W3-2 declarative filter-chain parsing</description>\n" +
  "\n" +
  "    <prompt>You are a filtered agent.</prompt>\n" +
  "\n" +
  "    <filter-chain>\n" +
  "        <filter-definitions>\n" +
  "            <filter-def id=\"auth\" impl=\"io.nop.ai.agent.engine.TestAgentFilterChainWiring\u{24}InputGuardFilter\"/>\n" +
  "            <filter-def id=\"content\" impl=\"io.nop.ai.agent.engine.TestAgentFilterChainWiring\u{24}OutputGuardFilter\"/>\n" +
  "        </filter-definitions>\n" +
  "        <input-filters>\n" +
  "            <filter ref=\"auth\"/>\n" +
  "        </input-filters>\n" +
  "        <output-filters>\n" +
  "            <filter ref=\"content\"/>\n" +
  "        </output-filters>\n" +
  "    </filter-chain>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_14
let xmlmodel_text_14 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-leaf-agent-path\">\n" +
  "\n" +
  "    <description>Leaf agent at the bottom of a nested path-permission delegation chain</description>\n" +
  "\n" +
  "    <prompt>You are leaf path agent C.</prompt>\n" +
  "\n" +
  "    <tools>read-file</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_15
let xmlmodel_text_15 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-leaf-agent\">\n" +
  "\n" +
  "    <description>Leaf agent at the bottom of a nested delegation chain</description>\n" +
  "\n" +
  "    <prompt>You are leaf agent C.</prompt>\n" +
  "\n" +
  "    <tools>read-file,write-file</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_16
let xmlmodel_text_16 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-middle-agent-path\"\n" +
  "       workDir=\"/workspace/project-a/sub\">\n" +
  "\n" +
  "    <description>Middle agent in a nested path-permission delegation chain (workDir within parent scope)</description>\n" +
  "\n" +
  "    <prompt>You are middle path agent B.</prompt>\n" +
  "\n" +
  "    <tools>read-file,call-agent</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_17
let xmlmodel_text_17 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-middle-agent\">\n" +
  "\n" +
  "    <description>Middle agent that deliberately declares MORE tools than its parent allows (write-file)</description>\n" +
  "\n" +
  "    <prompt>You are middle agent B.</prompt>\n" +
  "\n" +
  "    <tools>read-file,call-agent,write-file</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_18
let xmlmodel_text_18 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-nested-leaf-rules\">\n" +
  "\n" +
  "    <description>Leaf agent C for nested delegation accumulation tests</description>\n" +
  "\n" +
  "    <prompt>You are nested leaf agent C.</prompt>\n" +
  "\n" +
  "    <tools>read-file</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_19
let xmlmodel_text_19 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-nested-middle-rules\">\n" +
  "\n" +
  "    <description>Middle agent B (no own path-rules) for nested delegation accumulation tests</description>\n" +
  "\n" +
  "    <prompt>You are nested middle agent B.</prompt>\n" +
  "\n" +
  "    <tools>read-file,call-agent</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_20
let xmlmodel_text_20 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-nested-parent-rules\">\n" +
  "\n" +
  "    <description>Parent agent A with path-rules for nested delegation accumulation tests</description>\n" +
  "\n" +
  "    <prompt>You are nested parent agent A.</prompt>\n" +
  "\n" +
  "    <tools>read-file,call-agent</tools>\n" +
  "\n" +
  "    <path-rules>\n" +
  "        <rule pattern=\"/shared/secret/**\" access=\"deny\"/>\n" +
  "    </path-rules>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_21
let xmlmodel_text_21 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-parent-agent-no-workdir\">\n" +
  "\n" +
  "    <description>Parent agent with NO declared workDir for null-workDir backward-compatibility tests</description>\n" +
  "\n" +
  "    <prompt>You are parent no-workdir agent N.</prompt>\n" +
  "\n" +
  "    <tools>read-file,call-agent</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_22
let xmlmodel_text_22 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-parent-agent-path-rules\">\n" +
  "\n" +
  "    <description>Parent agent with declared path-rules for per-agent rule inheritance tests</description>\n" +
  "\n" +
  "    <prompt>You are parent rules agent A.</prompt>\n" +
  "\n" +
  "    <tools>read-file,call-agent</tools>\n" +
  "\n" +
  "    <path-rules>\n" +
  "        <rule pattern=\"/workspace/secret/**\" access=\"deny\"/>\n" +
  "        <rule pattern=\"/workspace/**\" access=\"allow\"/>\n" +
  "    </path-rules>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_23
let xmlmodel_text_23 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-parent-agent-path\"\n" +
  "       workDir=\"/workspace/project-a\">\n" +
  "\n" +
  "    <description>Parent agent with a declared workDir for path-permission inheritance tests</description>\n" +
  "\n" +
  "    <prompt>You are parent path agent P.</prompt>\n" +
  "\n" +
  "    <tools>read-file,call-agent</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_24
let xmlmodel_text_24 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-parent-agent\">\n" +
  "\n" +
  "    <description>Parent agent with read-file and call-agent tools</description>\n" +
  "\n" +
  "    <prompt>You are parent agent P.</prompt>\n" +
  "\n" +
  "    <tools>read-file,call-agent</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_25
let xmlmodel_text_25 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-plan-agent\" mode=\"plan\">\n" +
  "\n" +
  "    <description>Test agent for plan mode</description>\n" +
  "\n" +
  "    <prompt>You are a planning assistant.</prompt>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_26
let xmlmodel_text_26 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-quota-lead\">\n" +
  "\n" +
  "    <description>Plan 234 E2E fixture: lead agent declaring a team with maxParallelMembers=2\n" +
  "        (3 members total) so the 3rd bindMemberSession is denied by the functional\n" +
  "        ResourceGuard.</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.0\"/>\n" +
  "\n" +
  "    <tools>test-echo</tools>\n" +
  "\n" +
  "    <prompt>You are the lead agent of a quota test team.</prompt>\n" +
  "\n" +
  "    <team teamName=\"test-quota-team\" description=\"Plan 234 quota test team\"\n" +
  "          leadAgentName=\"test-quota-lead\" maxParallelMembers=\"2\">\n" +
  "        <members>\n" +
  "            <member name=\"test-quota-lead\" agentModel=\"test-quota-lead\" role=\"LEAD\"/>\n" +
  "            <member name=\"quota-member-a\" agentModel=\"test-quota-member-a\" role=\"MEMBER\"/>\n" +
  "            <member name=\"quota-member-b\" agentModel=\"test-quota-member-b\" role=\"MEMBER\"/>\n" +
  "        </members>\n" +
  "    </team>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_27
let xmlmodel_text_27 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-quota-member-a\">\n" +
  "\n" +
  "    <description>Plan 234 E2E fixture: member agent A declaring team membership.</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.0\"/>\n" +
  "\n" +
  "    <tools>test-echo</tools>\n" +
  "\n" +
  "    <prompt>You are member A of a quota test team.</prompt>\n" +
  "\n" +
  "    <team-member teamName=\"test-quota-team\" memberName=\"quota-member-a\"/>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_28
let xmlmodel_text_28 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-quota-member-b\">\n" +
  "\n" +
  "    <description>Plan 234 E2E fixture: member agent B declaring team membership.\n" +
  "        Binding this member is the 3rd concurrent binding and must be denied by the\n" +
  "        functional ResourceGuard (maxParallelMembers=2).</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.0\"/>\n" +
  "\n" +
  "    <tools>test-echo</tools>\n" +
  "\n" +
  "    <prompt>You are member B of a quota test team.</prompt>\n" +
  "\n" +
  "    <team-member teamName=\"test-quota-team\" memberName=\"quota-member-b\"/>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_29
let xmlmodel_text_29 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-react-agent\">\n" +
  "\n" +
  "    <description>E2E test agent with tools</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.7\"/>\n" +
  "\n" +
  "    <tools>test-calculator,test-echo</tools>\n" +
  "\n" +
  "    <prompt>You are a helpful calculator agent. Use the available tools to answer questions.</prompt>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_30
let xmlmodel_text_30 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-recipe-agent-no-ref\">\n" +
  "\n" +
  "    <prompt>x</prompt>\n" +
  "\n" +
  "    <recipes>\n" +
  "        <recipe>\n" +
  "            <params>\n" +
  "                <param name=\"p\" value=\"v\"/>\n" +
  "            </params>\n" +
  "        </recipe>\n" +
  "    </recipes>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_31
let xmlmodel_text_31 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-recipe-agent\">\n" +
  "\n" +
  "    <description>Agent that references recipes R1 and R2</description>\n" +
  "\n" +
  "    <prompt>You are the lead agent.</prompt>\n" +
  "\n" +
  "    <tools>tool-d</tools>\n" +
  "\n" +
  "    <chatOptions provider=\"openai\" temperature=\"0.7\"/>\n" +
  "\n" +
  "    <recipes>\n" +
  "        <recipe ref=\"test-recipe-r1\">\n" +
  "            <params>\n" +
  "                <param name=\"focus\" value=\"debugging\"/>\n" +
  "            </params>\n" +
  "        </recipe>\n" +
  "        <recipe ref=\"test-recipe-r2\">\n" +
  "            <params>\n" +
  "                <param name=\"lang\" value=\"English\"/>\n" +
  "            </params>\n" +
  "        </recipe>\n" +
  "    </recipes>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_32
let xmlmodel_text_32 : String = "<recipe x:schema=\"/nop/schema/ai/recipe.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        version=\"1\">\n" +
  "\n" +
  "    <prompt-template>missing name attribute</prompt-template>\n" +
  "\n" +
  "</recipe>\n" +
  ""

///|
///文本常量 xmlmodel_text_33
let xmlmodel_text_33 : String = "<recipe x:schema=\"/nop/schema/ai/recipe.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        name=\"test-recipe-r1\" version=\"1\" description=\"Test recipe R1 for model loading\">\n" +
  "\n" +
  "    <prompt-template>You are a {{focus}} expert.</prompt-template>\n" +
  "\n" +
  "    <tools>tool-a,tool-b</tools>\n" +
  "\n" +
  "    <model-config provider=\"deepseek\" model=\"r1-model\" temperature=\"0.2\"/>\n" +
  "\n" +
  "    <hooks>\n" +
  "        <on id=\"r1-hook\" event=\"pre_call\"></on>\n" +
  "    </hooks>\n" +
  "\n" +
  "</recipe>\n" +
  ""

///|
///文本常量 xmlmodel_text_34
let xmlmodel_text_34 : String = "<recipe x:schema=\"/nop/schema/ai/recipe.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        name=\"test-recipe-r2\" version=\"1\" description=\"Test recipe R2\">\n" +
  "\n" +
  "    <prompt-template>Always respond in {{lang}}.</prompt-template>\n" +
  "\n" +
  "    <tools>tool-c</tools>\n" +
  "\n" +
  "    <model-config model=\"r2-model\" topP=\"0.9\"/>\n" +
  "\n" +
  "</recipe>\n" +
  ""

///|
///文本常量 xmlmodel_text_35
let xmlmodel_text_35 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-recursive-a\">\n" +
  "\n" +
  "    <description>Test agent A for delegation recursion depth guard (AR-05).</description>\n" +
  "\n" +
  "    <tools>call-agent</tools>\n" +
  "\n" +
  "    <prompt>You are recursive test agent A. Delegate to agent B.</prompt>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_36
let xmlmodel_text_36 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-recursive-b\">\n" +
  "\n" +
  "    <description>Test agent B for delegation recursion depth guard (AR-05).</description>\n" +
  "\n" +
  "    <tools>call-agent</tools>\n" +
  "\n" +
  "    <prompt>You are recursive test agent B. Delegate to agent A.</prompt>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_37
let xmlmodel_text_37 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-single-turn-agent\" mode=\"single-turn\">\n" +
  "\n" +
  "    <description>Test agent for single-turn mode</description>\n" +
  "\n" +
  "    <prompt>You are a helpful assistant.</prompt>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_38
let xmlmodel_text_38 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-sub-agent-path-rules\">\n" +
  "\n" +
  "    <description>Sub-agent with own path-rules for per-agent rule inheritance tests</description>\n" +
  "\n" +
  "    <prompt>You are sub rules agent B.</prompt>\n" +
  "\n" +
  "    <tools>read-file</tools>\n" +
  "\n" +
  "    <path-rules>\n" +
  "        <rule pattern=\"/workspace/temp/**\" access=\"deny\"/>\n" +
  "    </path-rules>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_39
let xmlmodel_text_39 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-sub-agent-path\">\n" +
  "\n" +
  "    <description>Sub-agent for path-permission inheritance tests (no workDir — inherits parent scope)</description>\n" +
  "\n" +
  "    <prompt>You are sub path agent S.</prompt>\n" +
  "\n" +
  "    <tools>read-file</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_40
let xmlmodel_text_40 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-sub-agent-wide\">\n" +
  "\n" +
  "    <description>Sub-agent that declares more tools than the parent allows</description>\n" +
  "\n" +
  "    <prompt>You are sub agent S.</prompt>\n" +
  "\n" +
  "    <tools>read-file,write-file,bash</tools>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_41
let xmlmodel_text_41 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-team-delta-base\">\n" +
  "\n" +
  "    <description>Plan 231 Delta test base: a team whose teamName is overridden by the delta layer.</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.0\"/>\n" +
  "\n" +
  "    <tools>test-echo</tools>\n" +
  "\n" +
  "    <prompt>Base lead.</prompt>\n" +
  "\n" +
  "    <team teamName=\"base-team-name\" description=\"base description\"\n" +
  "          leadAgentName=\"test-team-delta-base\" maxParallelMembers=\"3\">\n" +
  "        <members>\n" +
  "            <member name=\"test-team-delta-base\" agentModel=\"test-team-delta-base\" role=\"LEAD\"/>\n" +
  "            <member name=\"alpha\" agentModel=\"alpha-agent\" role=\"MEMBER\"/>\n" +
  "            <member name=\"beta\" agentModel=\"beta-agent\" role=\"MEMBER\"/>\n" +
  "        </members>\n" +
  "    </team>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_42
let xmlmodel_text_42 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-team-lead\">\n" +
  "\n" +
  "    <description>Plan 231 E2E fixture: lead agent that declares a 2-member team.</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.0\"/>\n" +
  "\n" +
  "    <tools>test-echo</tools>\n" +
  "\n" +
  "    <prompt>You are the lead agent of a test team.</prompt>\n" +
  "\n" +
  "    <team teamName=\"test-team\" description=\"Plan 231 test team\"\n" +
  "          leadAgentName=\"test-team-lead\" maxParallelMembers=\"4\">\n" +
  "        <members>\n" +
  "            <member name=\"test-team-lead\" agentModel=\"test-team-lead\" role=\"LEAD\"/>\n" +
  "            <member name=\"member-a\" agentModel=\"test-team-member-a\" role=\"MEMBER\"/>\n" +
  "            <member name=\"member-b\" agentModel=\"test-team-member-b\" role=\"MEMBER\"/>\n" +
  "        </members>\n" +
  "    </team>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_43
let xmlmodel_text_43 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-team-member-a\">\n" +
  "\n" +
  "    <description>Plan 231 E2E fixture: member agent A declaring team membership.</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.0\"/>\n" +
  "\n" +
  "    <tools>test-echo</tools>\n" +
  "\n" +
  "    <prompt>You are member A of a test team.</prompt>\n" +
  "\n" +
  "    <team-member teamName=\"test-team\" memberName=\"member-a\"/>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_44
let xmlmodel_text_44 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-team-member-b\">\n" +
  "\n" +
  "    <description>Plan 231 E2E fixture: member agent B declaring team membership.</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.0\"/>\n" +
  "\n" +
  "    <tools>test-echo</tools>\n" +
  "\n" +
  "    <prompt>You are member B of a test team.</prompt>\n" +
  "\n" +
  "    <team-member teamName=\"test-team\" memberName=\"member-b\"/>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_45
let xmlmodel_text_45 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-team-member-ghost\">\n" +
  "\n" +
  "    <description>Plan 231 fixture: member declaring a name NOT in the lead's roster (fail-fast).</description>\n" +
  "\n" +
  "    <chatOptions provider=\"test-provider\" model=\"test-model\" temperature=\"0.0\"/>\n" +
  "\n" +
  "    <tools>test-echo</tools>\n" +
  "\n" +
  "    <prompt>You are a ghost member.</prompt>\n" +
  "\n" +
  "    <team-member teamName=\"test-team\" memberName=\"ghost\"/>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_46
let xmlmodel_text_46 : String = "<agent x:schema=\"/nop/schema/ai/agent.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test-unknown-mode-agent\" mode=\"unknown\">\n" +
  "\n" +
  "    <description>Test agent for unknown mode</description>\n" +
  "\n" +
  "    <prompt>You are a test assistant.</prompt>\n" +
  "\n" +
  "</agent>\n" +
  ""

///|
///文本常量 xmlmodel_text_47
let xmlmodel_text_47 : String = "<plan x:schema=\"/nop/schema/ai/agent-plan.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      title=\"Test Agent Plan XML\" status=\"pending\">\n" +
  "\n" +
  "    <purpose>XML-format plan for production-context loading test</purpose>\n" +
  "\n" +
  "    <goal>Verify production .agent-plan.xml loading</goal>\n" +
  "\n" +
  "    <phases>\n" +
  "        <phase name=\"Phase 1\" status=\"pending\">\n" +
  "            <tasks>\n" +
  "                <task taskNo=\"T001\" title=\"First task\" status=\"pending\">\n" +
  "                    <instructions>Do the first thing</instructions>\n" +
  "                </task>\n" +
  "            </tasks>\n" +
  "        </phase>\n" +
  "    </phases>\n" +
  "\n" +
  "</plan>\n" +
  ""

///|
///文本常量 xmlmodel_text_48
let xmlmodel_text_48 : String = "<plan x:schema=\"/nop/schema/ai/agent-plan.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      title=\"Cross-Phase DAG Plan\" status=\"pending\">\n" +
  "\n" +
  "    <purpose>Plan with cross-phase dependencies for DAG validation</purpose>\n" +
  "\n" +
  "    <goal>Should load successfully: cross-phase dependsOn is valid in the global DAG</goal>\n" +
  "\n" +
  "    <phases>\n" +
  "        <phase name=\"P1\" status=\"completed\">\n" +
  "            <tasks>\n" +
  "                <task taskNo=\"T001\" title=\"Phase 1 task\" status=\"completed\">\n" +
  "                    <instructions>First task in phase 1</instructions>\n" +
  "                </task>\n" +
  "            </tasks>\n" +
  "        </phase>\n" +
  "        <phase name=\"P2\" status=\"running\">\n" +
  "            <tasks>\n" +
  "                <task taskNo=\"T002\" title=\"Phase 2 task\" dependsOn=\"T001\" triggerRule=\"all_success\" status=\"running\">\n" +
  "                    <instructions>Depends on T001 across phase boundary</instructions>\n" +
  "                </task>\n" +
  "                <task taskNo=\"T003\" title=\"Phase 2 parallel\" status=\"pending\">\n" +
  "                    <instructions>No dependencies</instructions>\n" +
  "                </task>\n" +
  "            </tasks>\n" +
  "        </phase>\n" +
  "    </phases>\n" +
  "\n" +
  "</plan>\n" +
  ""

///|
///文本常量 xmlmodel_text_49
let xmlmodel_text_49 : String = "<plan x:schema=\"/nop/schema/ai/agent-plan.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      title=\"Cyclic Plan\" status=\"pending\">\n" +
  "\n" +
  "    <purpose>Plan with a cyclic dependency for load-time validation test</purpose>\n" +
  "\n" +
  "    <goal>Should be rejected at load time by AgentPlanValidator</goal>\n" +
  "\n" +
  "    <phases>\n" +
  "        <phase name=\"P1\" status=\"pending\">\n" +
  "            <tasks>\n" +
  "                <task taskNo=\"A\" title=\"Task A\" dependsOn=\"B\" status=\"pending\">\n" +
  "                    <instructions>A depends on B</instructions>\n" +
  "                </task>\n" +
  "                <task taskNo=\"B\" title=\"Task B\" dependsOn=\"A\" status=\"pending\">\n" +
  "                    <instructions>B depends on A</instructions>\n" +
  "                </task>\n" +
  "            </tasks>\n" +
  "        </phase>\n" +
  "    </phases>\n" +
  "\n" +
  "</plan>\n" +
  ""

///|
///文本常量 xmlmodel_text_50
let xmlmodel_text_50 : String = "<plan x:schema=\"/nop/schema/ai/agent-plan.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      title=\"Dangling Deps Plan\" status=\"pending\">\n" +
  "\n" +
  "    <purpose>Plan with a dangling dependsOn reference for validation test</purpose>\n" +
  "\n" +
  "    <goal>Should be rejected at load time by AgentPlanValidator</goal>\n" +
  "\n" +
  "    <phases>\n" +
  "        <phase name=\"P1\" status=\"pending\">\n" +
  "            <tasks>\n" +
  "                <task taskNo=\"A\" title=\"Task A\" dependsOn=\"NONEXISTENT\" status=\"pending\">\n" +
  "                    <instructions>A depends on a task that does not exist</instructions>\n" +
  "                </task>\n" +
  "            </tasks>\n" +
  "        </phase>\n" +
  "    </phases>\n" +
  "\n" +
  "</plan>\n" +
  ""

///|
///文本常量 xmlmodel_text_51
let xmlmodel_text_51 : String = "<plan x:schema=\"/nop/schema/ai/agent-plan.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      title=\"Gate Test Plan\" status=\"pending\">\n" +
  "\n" +
  "    <purpose>Test plan with phase gate for W1-1</purpose>\n" +
  "\n" +
  "    <goal>Verify gate model loads from XML and PlanRunner can evaluate it</goal>\n" +
  "\n" +
  "    <phases>\n" +
  "        <phase name=\"build\" status=\"running\">\n" +
  "            <gate on-fail=\"retry\" max-retries=\"2\" require-explicit-verdict=\"true\" verdict=\"true\">\n" +
  "                <criteria>\n" +
  "                    <criterion id=\"tests-pass\" completed=\"true\" required=\"true\" blocking=\"false\">All tests pass</criterion>\n" +
  "                    <criterion id=\"no-regression\" completed=\"true\" required=\"true\" blocking=\"true\">No regressions introduced</criterion>\n" +
  "                </criteria>\n" +
  "            </gate>\n" +
  "            <tasks>\n" +
  "                <task taskNo=\"T001\" title=\"Implement feature\" status=\"completed\">\n" +
  "                    <instructions>Build the feature</instructions>\n" +
  "                </task>\n" +
  "            </tasks>\n" +
  "        </phase>\n" +
  "    </phases>\n" +
  "\n" +
  "</plan>\n" +
  ""

///|
///文本常量 xmlmodel_text_52
let xmlmodel_text_52 : String = "<task x:schema=\"/nop/schema/task/task.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      x:extends=\"/nop/task/lib/common.task.xml\"\n" +
  "      xmlns:ai-coder=\"/nop/ai/xlib/ai-coder.xlib\"\n" +
  "      xmlns:file-utils=\"/nop/task/xlib/file-utils.xlib\" xmlns:task=\"/nop/task/xlib/task.xlib\">\n" +
  "\n" +
  "    <task:namespace ai-coder:enabled=\"true\" file-utils:enabled=\"true\"/>\n" +
  "\n" +
  "    <steps>\n" +
  "        <sequential name=\"saveOrmModel\">\n" +
  "            <input name=\"ormModel\" mandatory=\"true\"/>\n" +
  "            <input name=\"appName\" mandatory=\"true\"/>\n" +
  "            <input name=\"outputDir\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <steps>\n" +
  "\n" +
  "                <step name=\"saveOrmExcel\" customType=\"ai-coder:SaveDslModelAsExcel\">\n" +
  "                    <input name=\"outputDir\"/>\n" +
  "                    <input name=\"fileName\" value=\"model/\u{24}{appName}.orm.xml\"/>\n" +
  "                    <input name=\"dslModel\" value=\"\u{24}{ormModel.ormModelBean}\"/>\n" +
  "                    <input name=\"impModelPath\" value=\"/nop/orm/imp/orm.imp.xml\"/>\n" +
  "                </step>\n" +
  "\n" +
  "                <step name=\"saveOrmXml\" customType=\"file-utils:WriteText\">\n" +
  "                    <input name=\"outputDir\"/>\n" +
  "                    <input name=\"fileName\" value=\"model/ai-gen.orm.xml\"/>\n" +
  "                    <input name=\"text\" value=\"\u{24}{ormModel.ormModelXmlForAi}\"/>\n" +
  "                </step>\n" +
  "\n" +
  "                <step name=\"saveOrmXml2\" customType=\"file-utils:WriteText\">\n" +
  "                    <input name=\"outputDir\"/>\n" +
  "                    <input name=\"fileName\"\n" +
  "                           value=\"\u{24}{appName}-dao/src/main/resources/_vfs/\u{24}{appName.replace('-','/')}/orm/ai-gen.orm.xml\"/>\n" +
  "                    <input name=\"text\" value=\"\u{24}{ormModel.ormModelXml}\"/>\n" +
  "                </step>\n" +
  "            </steps>\n" +
  "        </sequential>\n" +
  "    </steps>\n" +
  "</task>\n" +
  ""

///|
///文本常量 xmlmodel_text_53
let xmlmodel_text_53 : String = "<convert x:schema=\"/nop/schema/convert.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "\n" +
  "    <converters>\n" +
  "        <converter id=\"ai-orm-to-orm\" from=\"ai-orm.xml\" to=\"orm.xml\"\n" +
  "                   class=\"io.nop.ai.coder.convert.AiOrmDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"orm-to-ai-orm\" from=\"orm.xml\" to=\"ai-orm.xml\"\n" +
  "                   class=\"io.nop.ai.coder.convert.AiOrmDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"orm-xml-to-java\" from=\"orm.xml\" to=\"orm.java\"\n" +
  "                   class=\"io.nop.ai.coder.convert.AiOrmDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"xdef-to-ai-xdef\" from=\"xdef\" to=\"ai-xdef.xml\"\n" +
  "                   class=\"io.nop.ai.coder.convert.AiXdefDocumentConverter\" />\n" +
  "\n" +
  "    </converters>\n" +
  "</convert>"

///|
///文本常量 xmlmodel_text_54
let xmlmodel_text_54 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" apiKeyHeader=\"api-key\" rateLimit=\"0.1\">\n" +
  "\n" +
  "    <baseUrl>https://{azure.host.name}/openai/deployments/{model}</baseUrl>\n" +
  "    <chatUrl>/chat/completions?api-version=2025-04-01-preview</chatUrl>\n" +
  "    <generateUrl>/api/generate</generateUrl>\n" +
  "    <embedUrl>/api/embed</embedUrl>\n" +
  "\n" +
  "    <models>\n" +
  "        <model name=\"gpt-4o\" maxTokensLimit=\"16384\"/>\n" +
  "        <model name=\"gpt-4\" maxTokensLimit=\"4096\" />\n" +
  "    </models>\n" +
  "\n" +
  "    <!--\n" +
  "    [错误规范化：Azure OpenAI 嵌套错误]\n" +
  "    Azure 特有：error.inner_error.code 嵌套字段（inner_error 与 innererror 两种拼写\n" +
  "    跨 API 版本）。双拼写需两条映射或 XPL 逃生舱（classifyError）。\n" +
  "    注意：errorResponse/errorMappings 用 x:override=\"replace\" 替换父配置 default.llm.xml\n" +
  "    的 OpenAI 基准（父用 error.type/error.code，Azure 用嵌套 error.inner_error.code）。\n" +
  "    参考：ai-dev/analysis/2026-08/2026-08-01-llm-error-mapping-feasibility-analysis.md §3.5\n" +
  "    -->\n" +
  "    <errorResponse errorTypePath=\"error.code\" errorCodePath=\"error.inner_error.code\"\n" +
  "                   errorMessagePath=\"error.message\"/>\n" +
  "\n" +
  "    <errorMappings>\n" +
  "        <!-- Azure 嵌套配额错误（inner_error 拼写） -->\n" +
  "        <errorMapping id=\"azure-quota-exceeded\" classification=\"QUOTA_EXCEEDED\" httpStatus=\"429\"\n" +
  "                      errorCodes=\"insufficient_quota,quota_exceeded\"/>\n" +
  "        <!-- Azure 嵌套限流 -->\n" +
  "        <errorMapping id=\"azure-rate-limited\" classification=\"RATE_LIMITED\" httpStatus=\"429\"\n" +
  "                      errorCodes=\"rate_limit_exceeded,too_many_requests\"/>\n" +
  "    </errorMappings>\n" +
  "\n" +
  "</llm>"

///|
///文本常量 xmlmodel_text_55
let xmlmodel_text_55 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" >\n" +
  "\n" +
  "    <baseUrl>https://dashscope.aliyuncs.com/compatible-mode/v1</baseUrl>\n" +
  "    <chatUrl>/chat/completions</chatUrl>\n" +
  "\n" +
  "\n" +
  "\n" +
  "\n" +
  "\n" +
  "</llm>"

///|
///文本常量 xmlmodel_text_56
let xmlmodel_text_56 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"anthropic\" apiKeyHeader=\"x-api-key\" supportToolCalls=\"true\"\n" +
  "     defaultModel=\"claude-3-5-sonnet-20240620\">\n" +
  "\n" +
  "    <baseUrl>https://api.anthropic.com</baseUrl>\n" +
  "    <chatUrl>/v1/messages</chatUrl>\n" +
  "\n" +
  "    <models>\n" +
  "        <model name=\"claude-3-opus-20240229\" maxTokensLimit=\"4096\" defaultMaxTokens=\"4096\"/>\n" +
  "        <model name=\"claude-3-sonnet-20240229\" maxTokensLimit=\"4096\" defaultMaxTokens=\"4096\"/>\n" +
  "        <model name=\"claude-3-haiku-20240307\" maxTokensLimit=\"4096\" defaultMaxTokens=\"4096\"/>\n" +
  "        <model name=\"claude-3-5-sonnet-20240620\" maxTokensLimit=\"8192\" defaultMaxTokens=\"4096\"/>\n" +
  "        <model name=\"claude-3-5-sonnet-latest\" maxTokensLimit=\"8192\" defaultMaxTokens=\"4096\"/>\n" +
  "    </models>\n" +
  "\n" +
  "    <!-- \n" +
  "      Anthropic API特性：\n" +
  "      1. system消息需要放在system字段，而不是messages数组中\n" +
  "      2. 角色为\"model\"而非\"assistant\"\n" +
  "      3. 工具定义使用input_schema而非parameters\n" +
  "    -->\n" +
  "    <request maxTokensPath=\"max_tokens\"\n" +
  "             temperaturePath=\"temperature\"\n" +
  "             topPPath=\"top_p\"\n" +
  "             stopPath=\"stop_sequences\"/>\n" +
  "\n" +
  "    <response contentPath=\"content.0.text\"\n" +
  "              rolePath=\"role\"\n" +
  "              promptTokensPath=\"usage.input_tokens\"\n" +
  "              completionTokensPath=\"usage.output_tokens\"\n" +
  "              totalTokensPath=\"usage.input_tokens\"\n" +
  "              statusPath=\"stop_reason\"\n" +
  "              toolCallsPath=\"content.0.tool_use\"\n" +
  "              errorPath=\"error.message\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    [错误规范化：Anthropic 标准格式]\n" +
  "    Anthropic 错误映射最干净，几乎 1:1（platform.claude.com/docs/en/api/errors）：\n" +
  "    有专门的 402 billing_error 计费状态，无需 body 解析即可区分配额。\n" +
  "    参考：ai-dev/analysis/2026-08/2026-08-01-llm-error-mapping-feasibility-analysis.md §3.2/§4.3\n" +
  "    -->\n" +
  "    <errorResponse errorTypePath=\"error.type\" errorMessagePath=\"error.message\"/>\n" +
  "\n" +
  "    <errorMappings>\n" +
  "        <!-- Anthropic 专用 402 计费状态（QUOTA_EXCEEDED 最干净来源） -->\n" +
  "        <errorMapping id=\"anthropic-billing\" classification=\"QUOTA_EXCEEDED\" httpStatus=\"402\"\n" +
  "                      errorTypes=\"billing_error\"/>\n" +
  "        <!-- 限流：可重试，按 Retry-After 等待 -->\n" +
  "        <errorMapping id=\"anthropic-rate-limited\" classification=\"RATE_LIMITED\" httpStatus=\"429\"\n" +
  "                      errorTypes=\"rate_limit_error\"/>\n" +
  "        <!-- 认证：切账号 -->\n" +
  "        <errorMapping id=\"anthropic-auth-invalid\" classification=\"AUTH_INVALID\" httpStatus=\"401,403\"\n" +
  "                      errorTypes=\"authentication_error,permission_error\"/>\n" +
  "        <!-- 请求错误：不重试 -->\n" +
  "        <errorMapping id=\"anthropic-non-transient\" classification=\"NON_TRANSIENT\" httpStatus=\"400,404,413\"\n" +
  "                      errorTypes=\"invalid_request_error,not_found_error,request_too_large\"/>\n" +
  "        <!-- 服务端错误/超时：瞬时，重试 -->\n" +
  "        <errorMapping id=\"anthropic-transient\" classification=\"TRANSIENT\" httpStatus=\"500,504\"\n" +
  "                      errorTypes=\"api_error,timeout_error\"/>\n" +
  "        <!-- 过载（plan 2304/WI22）：529 overloaded_error 独立分类——独立长退避曲线\n" +
  "             （StandardRetryPolicy.computeOverloadedDelay 10s→60s），gateway failover 可切换 -->\n" +
  "        <errorMapping id=\"anthropic-overloaded\" classification=\"OVERLOADED\" httpStatus=\"529\"\n" +
  "                      errorTypes=\"overloaded_error\"/>\n" +
  "        <!-- 状态冲突：瞬时（重试可解决） -->\n" +
  "        <errorMapping id=\"anthropic-conflict\" classification=\"TRANSIENT\" httpStatus=\"409\"\n" +
  "                      errorTypes=\"conflict_error\"/>\n" +
  "    </errorMappings>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_57
let xmlmodel_text_57 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\">\n" +
  "    <!-- Plan 2303 (WI21): DeepSeek 缓存字段为顶层 usage.prompt_cache_hit_tokens\n" +
  "         （非 OpenAI prompt_tokens_details 形态），显式配置胜出 dialect 默认。\n" +
  "         DeepSeek 无 cache-write 计费概念，creation 不配置。 -->\n" +
  "    <response promptCacheHitTokensPath=\"usage.prompt_cache_hit_tokens\"/>\n" +
  "\n" +
  "\n" +
  "    <baseUrl>https://api.deepseek.com</baseUrl>\n" +
  "    <chatUrl>/chat/completions</chatUrl>\n" +
  "    <generateUrl>/api/generate</generateUrl>\n" +
  "    <embedUrl>/api/embed</embedUrl>\n" +
  "\n" +
  "    <models>\n" +
  "        <model name=\"deepseek-chat\" maxTokensLimit=\"8192\"/>\n" +
  "    </models>\n" +
  "\n" +
  "\n" +
  "</llm>"

///|
///文本常量 xmlmodel_text_58
let xmlmodel_text_58 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\">\n" +
  "\n" +
  "    <!--    <baseUrl>http://localhost:11434/</baseUrl>-->\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <request seedPath=\"options.seed\"\n" +
  "             topPPath=\"top_p\"\n" +
  "             temperaturePath=\"temperature\"\n" +
  "             stopPath=\"stop\"\n" +
  "             maxTokensPath=\"max_tokens\"\n" +
  "    />\n" +
  "\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              reasoningContentPath=\"choices.0.message.reasoning_content\"\n" +
  "              promptTokensPath=\"usage.prompt_tokens\"\n" +
  "              completionTokensPath=\"usage.completion_tokens\"\n" +
  "              totalTokensPath=\"usage.total_tokens\"\n" +
  "              statusPath=\"done\"\n" +
  "              errorPath=\"error\"\n" +
  "              toolCallsPath=\"choices.0.message.tool_calls\"\n" +
  "    />\n" +
  "\n" +
  "    <!--\n" +
  "    [错误规范化：OpenAI 标准格式]\n" +
  "    429 不是一种东西：error.code=rate_limit_exceeded（可重试限流）vs\n" +
  "    insufficient_quota（计费问题，重试永远无效）。注意对 OpenAI 应主要匹配\n" +
  "    errorCodes 而非 errorTypes（限流场景 error.type 是维度 requests/tokens）。\n" +
  "    参考：ai-dev/analysis/2026-08/2026-08-01-llm-error-mapping-feasibility-analysis.md §3.1/§4.2\n" +
  "    -->\n" +
  "    <errorResponse errorTypePath=\"error.type\" errorCodePath=\"error.code\"\n" +
  "                   errorMessagePath=\"error.message\"/>\n" +
  "\n" +
  "    <errorMappings>\n" +
  "        <!-- 配额耗尽：不可重试，切账号。注意放最前，优先于通用 429 -->\n" +
  "        <errorMapping id=\"openai-quota-exceeded\" classification=\"QUOTA_EXCEEDED\" httpStatus=\"429\"\n" +
  "                      errorCodes=\"insufficient_quota,quota_exceeded,billing_hard_limit_reached,\n" +
  "                                  insufficient_balance,credit_balance_too_low,billing_not_active,\n" +
  "                                  payment_required\"/>\n" +
  "        <!-- 限流：可重试，按 Retry-After 等待 -->\n" +
  "        <errorMapping id=\"openai-rate-limited\" classification=\"RATE_LIMITED\" httpStatus=\"429\"\n" +
  "                      errorCodes=\"rate_limit_exceeded,requests_limit_exceeded,too_many_requests\"/>\n" +
  "        <!-- 认证：切账号 -->\n" +
  "        <errorMapping id=\"openai-auth-invalid\" classification=\"AUTH_INVALID\" httpStatus=\"401,403\"\n" +
  "                      errorCodes=\"invalid_api_key,authentication_error,permission_error\"/>\n" +
  "        <!-- 请求错误：不重试（prompt 过长等） -->\n" +
  "        <errorMapping id=\"openai-non-transient\" classification=\"NON_TRANSIENT\" httpStatus=\"400\"\n" +
  "                      errorCodes=\"context_length_exceeded,content_filter,invalid_request_error\"/>\n" +
  "        <!-- 服务端错误：瞬时，重试 -->\n" +
  "        <errorMapping id=\"openai-server-error\" classification=\"TRANSIENT\" httpStatus=\"500,502,503,504\"\n" +
  "                      errorTypes=\"server_error\"/>\n" +
  "    </errorMappings>\n" +
  "\n" +
  "</llm>"

///|
///文本常量 xmlmodel_text_59
let xmlmodel_text_59 : String = "<llm x:extends=\"deepseek.llm.xml\" xmlns:x=\"/nop/schema/xdsl.xdef\" >\n" +
  "    <baseUrl>https://api.token-ai.cn/v1</baseUrl>\n" +
  "</llm>"

///|
///文本常量 xmlmodel_text_60
let xmlmodel_text_60 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"gemini\" supportToolCalls=\"true\" defaultModel=\"gemini-1.5-pro\">\n" +
  "\n" +
  "    <baseUrl>https://generativelanguage.googleapis.com/v1beta</baseUrl>\n" +
  "    <chatUrl>/models/{model}:generateContent</chatUrl>\n" +
  "\n" +
  "    <models>\n" +
  "        <model name=\"gemini-1.5-pro\" maxTokensLimit=\"8192\" defaultMaxTokens=\"4096\"/>\n" +
  "        <model name=\"gemini-1.5-flash\" maxTokensLimit=\"8192\" defaultMaxTokens=\"4096\"/>\n" +
  "        <model name=\"gemini-1.0-pro\" maxTokensLimit=\"2048\" defaultMaxTokens=\"2048\"/>\n" +
  "    </models>\n" +
  "\n" +
  "    <aliasMap>\n" +
  "        gemini-pro=gemini-1.5-pro\n" +
  "    </aliasMap>\n" +
  "\n" +
  "    <!--\n" +
  "      Gemini API特性：\n" +
  "      1. 使用URL查询参数传递API key（非Header）\n" +
  "      2. 请求体结构为 {contents: [...], generationConfig: {...}}\n" +
  "      3. system消息使用 systemInstruction 字段\n" +
  "      4. 角色为 \"model\" 而非 \"assistant\"\n" +
  "      5. 响应用 usageMetadata 而非 usage\n" +
  "    -->\n" +
  "\n" +
  "    <request temperaturePath=\"generationConfig.temperature\"\n" +
  "             maxTokensPath=\"generationConfig.maxOutputTokens\"\n" +
  "             topPPath=\"generationConfig.topP\"\n" +
  "             topKPath=\"generationConfig.topK\"\n" +
  "             stopPath=\"generationConfig.stopSequences\"/>\n" +
  "\n" +
  "    <response contentPath=\"candidates.0.content.parts.0.text\"\n" +
  "              rolePath=\"candidates.0.content.role\"\n" +
  "              promptTokensPath=\"usageMetadata.promptTokenCount\"\n" +
  "              completionTokensPath=\"usageMetadata.candidatesTokenCount\"\n" +
  "              totalTokensPath=\"usageMetadata.totalTokenCount\"\n" +
  "              statusPath=\"candidates.0.finishReason\"\n" +
  "              errorPath=\"error.message\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    [错误规范化：Gemini canonical 格式]\n" +
  "    error.code=数值 HTTP 状态，error.status=canonical gRPC 状态串。\n" +
  "    Gemini 429 RESOURCE_EXHAUSTED 限流与配额同型，只有消息文本能区分\n" +
  "    （\"quota\" vs \"rate\"），故 messagePattern 是必需逃生舱。\n" +
  "    参考：ai-dev/analysis/2026-08/2026-08-01-llm-error-mapping-feasibility-analysis.md §3.3/§4.4\n" +
  "    -->\n" +
  "    <errorResponse errorTypePath=\"error.status\" errorCodePath=\"error.code\"\n" +
  "                   errorMessagePath=\"error.message\"/>\n" +
  "\n" +
  "    <errorMappings>\n" +
  "        <!-- 配额耗尽：消息含 quota/plan/billing（不可重试，切账号） -->\n" +
  "        <errorMapping id=\"gemini-quota-exceeded\" classification=\"QUOTA_EXCEEDED\" httpStatus=\"429\"\n" +
  "                      errorTypes=\"RESOURCE_EXHAUSTED\"\n" +
  "                      messagePattern=\".*quota.*plan.*billing.*\"/>\n" +
  "        <!-- 限流：同上状态但消息是 rate（可重试） -->\n" +
  "        <errorMapping id=\"gemini-rate-limited\" classification=\"RATE_LIMITED\" httpStatus=\"429\"\n" +
  "                      errorTypes=\"RESOURCE_EXHAUSTED\"/>\n" +
  "        <!-- 认证：切账号 -->\n" +
  "        <errorMapping id=\"gemini-auth-invalid\" classification=\"AUTH_INVALID\" httpStatus=\"400,403\"\n" +
  "                      errorTypes=\"UNAUTHENTICATED,PERMISSION_DENIED\"/>\n" +
  "        <!-- 暂时不可用：瞬时，重试 -->\n" +
  "        <errorMapping id=\"gemini-unavailable\" classification=\"TRANSIENT\" httpStatus=\"503\"\n" +
  "                      errorTypes=\"UNAVAILABLE\"/>\n" +
  "        <!-- 请求错误：不重试 -->\n" +
  "        <errorMapping id=\"gemini-invalid-argument\" classification=\"NON_TRANSIENT\" httpStatus=\"400\"\n" +
  "                      errorTypes=\"INVALID_ARGUMENT\"/>\n" +
  "    </errorMappings>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_61
let xmlmodel_text_61 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\">\n" +
  "\n" +
  "    <baseUrl>http://localhost:1234</baseUrl>\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "</llm>"

///|
///文本常量 xmlmodel_text_62
let xmlmodel_text_62 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"ollama\" supportToolCalls=\"true\">\n" +
  "\n" +
  "    <baseUrl>http://localhost:11434/</baseUrl>\n" +
  "    <chatUrl>/api/chat</chatUrl>\n" +
  "    <generateUrl>/api/generate</generateUrl>\n" +
  "    <embedUrl>/api/embed</embedUrl>\n" +
  "\n" +
  "    <models>\n" +
  "        <model name=\"qwen3\" disableThinkingPrompt=\"/no_think\"/>\n" +
  "    </models>\n" +
  "\n" +
  "    <request seedPath=\"options.seed\"\n" +
  "             topKPath=\"options.top_k\"\n" +
  "             topPPath=\"options.top_p\"\n" +
  "             temperaturePath=\"options.temperature\"\n" +
  "             stopPath=\"options.stop\"\n" +
  "             maxTokensPath=\"options.num_predict\"\n" +
  "             contextLengthPath=\"options.num_ctx\"\n" +
  "    />\n" +
  "\n" +
  "    <response contentPath=\"message.content\"\n" +
  "              rolePath=\"message.role\"\n" +
  "              promptTokensPath=\"prompt_eval_count\"\n" +
  "              completionTokensPath=\"eval_count\"\n" +
  "              statusPath=\"done\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "    <!--\n" +
  "    [错误规范化：Ollama 本地格式]\n" +
  "    Ollama 错误体简单（顶层 error 字符串，无 error.type/code 结构），\n" +
  "    主要依赖 HTTP 状态码 + 消息正则。本地服务通常无需切账号，\n" +
  "    AUTH/QUOTA 场景极少，保留默认启发式即可。\n" +
  "    -->\n" +
  "    <errorResponse errorMessagePath=\"error\"/>\n" +
  "\n" +
  "    <errorMappings>\n" +
  "        <!-- 模型不存在/加载失败：不重试 -->\n" +
  "        <errorMapping id=\"ollama-model-not-found\" classification=\"NON_TRANSIENT\" httpStatus=\"404\"\n" +
  "                      messagePattern=\".*model.*not.*found.*\"/>\n" +
  "        <!-- 上下文超长：不重试 -->\n" +
  "        <errorMapping id=\"ollama-context-length\" classification=\"NON_TRANSIENT\" httpStatus=\"400\"\n" +
  "                      messagePattern=\".*context.*length.*\"/>\n" +
  "        <!-- 服务端错误：瞬时，重试 -->\n" +
  "        <errorMapping id=\"ollama-server-error\" classification=\"TRANSIENT\" httpStatus=\"500,502,503\"/>\n" +
  "    </errorMappings>\n" +
  "\n" +
  "</llm>"

///|
///文本常量 xmlmodel_text_63
let xmlmodel_text_63 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" defaultModel=\"deepseek-chat\">\n" +
  "\n" +
  "    <baseUrl>https://ark.cn-beijing.volces.com</baseUrl>\n" +
  "    <chatUrl>/api/v3/chat/completions</chatUrl>\n" +
  "    <generateUrl>/api/generate</generateUrl>\n" +
  "    <embedUrl>/api/embed</embedUrl>\n" +
  "\n" +
  "    <models>\n" +
  "        <model name=\"qwen3\" disableThinkingPrompt=\"/no_think\"/>\n" +
  "    </models>\n" +
  "\n" +
  "    <aliasMap>\n" +
  "        deepseek-chat=deepseek-v3-250324,\n" +
  "        doubao-1.5=doubao-1-5-pro-32k-250115\n" +
  "    </aliasMap>\n" +
  "\n" +
  "\n" +
  "</llm>"

///|
///文本常量 xmlmodel_text_64
let xmlmodel_text_64 : String = "<llmFailover x:schema=\"/nop/schema/ai/llm-failover.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用跨 provider 有序故障转移表（plan 2026-08-15-0849-2 Phase 4 测试夹具）：\n" +
  "    primary = test-accounts → 链 [test-sat, test-failover]；\n" +
  "    primary = test-sat → 链 [test-failover]。\n" +
  "    用于被动路径 provider 链扩展测试（resolveFailoverChain + resolveProviderChainCandidates）。\n" +
  "    -->\n" +
  "\n" +
  "    <providers>\n" +
  "        <provider provider=\"test-accounts\"/>\n" +
  "        <provider provider=\"test-sat\"/>\n" +
  "        <provider provider=\"test-failover\"/>\n" +
  "    </providers>\n" +
  "\n" +
  "</llmFailover>\n" +
  ""

///|
///文本常量 xmlmodel_text_65
let xmlmodel_text_65 : String = "<modelClass x:schema=\"/nop/schema/ai/model-class.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用模型类路由组声明（plan 2026-08-15-0849-2，设计 §3.3）。\n" +
  "    归属机制 = 显式成员声明（members 清单，model 名全局匹配，首个声明命中胜出）。\n" +
  "    候选展开语义（LlmConfigHelper.resolveModelClassCandidates）：\n" +
  "      - tier-v4 候选 1（test-accounts/deepseek-v4，无 accountRef）= 主账号 + test-accounts 账号链（backup-1/2/3，主账号在前）；\n" +
  "      - tier-v4 候选 2（test-accounts/deepseek-v4-max，accountRef=backup-2）= 只展开为 backup-2；\n" +
  "      - tier-v4 候选 3（test-modelclass，model 缺省）= 主账号 + 空账号链，model 取 defaultModel（test-model-1）；\n" +
  "      - tier-misc 候选（test-accounts/misc-a）= 主账号 + 账号链；\n" +
  "      - tier-sat 候选（test-sat/sat-model）= 主账号（limit 2）+ backup-s1/s2（各 limit 1）——饱和与被动路径扩展测试用。\n" +
  "    -->\n" +
  "\n" +
  "    <modelClasses>\n" +
  "        <modelClass id=\"tier-v4\" members=\"deepseek-v4,deepseek-v4-max\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-accounts\" model=\"deepseek-v4\"/>\n" +
  "                <candidate provider=\"test-accounts\" model=\"deepseek-v4-max\" accountRef=\"backup-2\"/>\n" +
  "                <candidate provider=\"test-modelclass\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"tier-misc\" members=\"misc-model-a\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-accounts\" model=\"misc-a\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"tier-sat\" members=\"sat-model\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-sat\" model=\"sat-model\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "    </modelClasses>\n" +
  "\n" +
  "</modelClass>\n" +
  ""

///|
///文本常量 xmlmodel_text_66
let xmlmodel_text_66 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"responses\" supportToolCalls=\"true\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：ResponsesDialect 端到端集成测试（plan 330 Phase 3）。\n" +
  "    apiStyle=responses 路由到 ResponsesDialect，chatUrl 指向 /v1/responses 端点。\n" +
  "    ResponsesDialect 硬编码 Responses wire 路径，故 response/request 路径配置非必需。\n" +
  "    -->\n" +
  "    <chatUrl>/v1/responses</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"output.0.content.0.text\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_67
let xmlmodel_text_67 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\" concurrencyLimit=\"10\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：声明 3 个有序备用账号（含 baseUrl 覆盖 + 额度元数据 + 并发上限混合配置）。\n" +
  "    主账号 = config 变量 nop.ai.llm.test-accounts.api-key（未在 <accounts> 内）。\n" +
  "    并发上限语义（plan 2026-08-15-0604-3，设计 §3.4）：\n" +
  "      - 根元素 concurrencyLimit=\"10\" = provider 级缺省（主账号 + 未配置账号回退此值）；\n" +
  "      - backup-1 未配置 → 回退 10；\n" +
  "      - backup-2 显式 3 → 账号级覆盖；\n" +
  "      - backup-3 显式 0 = 显式不限制（不回退 provider 缺省）。\n" +
  "    -->\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"backup-1\" apiKey=\"key-backup-1\"\n" +
  "                 baseUrl=\"https://backup1.example.com\"/>\n" +
  "        <account id=\"backup-2\" apiKey=\"key-backup-2\"\n" +
  "                 concurrencyLimit=\"3\"/>\n" +
  "        <account id=\"backup-3\" apiKey=\"key-backup-3\"\n" +
  "                 baseUrl=\"https://backup3.example.com\"\n" +
  "                 quotaLimit=\"1000000\" renewAt=\"2026-09-01\"\n" +
  "                 concurrencyLimit=\"0\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_68
let xmlmodel_text_68 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：并发上限配置面\"缺省\"与\"负数\"语义（plan 2026-08-15-0604-3，设计 §3.4）：\n" +
  "      - 根元素未配置 concurrencyLimit → provider 级缺省 = null = 不限制；\n" +
  "      - misc-1 未配置 → 账号解析回退 provider 缺省 = null（均未配置 = 不限制）；\n" +
  "      - misc-2 显式 -1 = 显式不限制（负数，不回退 provider 缺省）。\n" +
  "    -->\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"misc-1\" apiKey=\"key-misc-1\"/>\n" +
  "        <account id=\"misc-2\" apiKey=\"key-misc-2\" concurrencyLimit=\"-1\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_69
let xmlmodel_text_69 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"ollama\" supportToolCalls=\"false\" defaultModel=\"text-embed-ollama\">\n" +
  "\n" +
  "    <!--\n" +
  "    K1（plan knowledge-rag/01）apiStyle 校验测试 provider：\n" +
  "    embedding 客户端 v1 仅支持 openai 兼容方言，非 openai apiStyle 必须 fail-loud\n" +
  "    （ERR_AI_EMBEDDING_UNSUPPORTED_API_STYLE），不得按错误形状发请求。\n" +
  "    -->\n" +
  "\n" +
  "    <embedUrl>/api/embed</embedUrl>\n" +
  "\n" +
  "    <response contentPath=\"embeddings.0\" errorPath=\"error\"/>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_70
let xmlmodel_text_70 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"false\" defaultModel=\"text-embed-test\">\n" +
  "\n" +
  "    <!--\n" +
  "    K1（plan knowledge-rag/01）embedding 客户端测试 provider：\n" +
  "    - embedUrl + defaultModel 声明 OpenAI 兼容 /embeddings 端点；\n" +
  "    - <errorMappings> 401→AUTH_INVALID 使账号链 failover 分类可达（响应级双通道）；\n" +
  "    - <accounts> 声明 1 个备用账号（apiKey + baseUrl 覆盖）。\n" +
  "    主账号 = config 变量 nop.ai.llm.test-embed.api-key / nop.ai.llm.test-embed.base-url。\n" +
  "    -->\n" +
  "\n" +
  "    <baseUrl>https://primary-embed.example.com/v1</baseUrl>\n" +
  "\n" +
  "    <embedUrl>/embeddings</embedUrl>\n" +
  "\n" +
  "    <response contentPath=\"data.0.embedding\" errorPath=\"error\"/>\n" +
  "\n" +
  "    <errorResponse errorTypePath=\"error.type\" errorCodePath=\"error.code\" errorMessagePath=\"error.message\"/>\n" +
  "\n" +
  "    <errorMappings>\n" +
  "        <!--key 无效：不可重试，切账号。embedding 测试主映射-->\n" +
  "        <errorMapping id=\"embed-auth-invalid\" classification=\"AUTH_INVALID\" httpStatus=\"401,403\"/>\n" +
  "    </errorMappings>\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"embed-backup-1\" apiKey=\"sk-embed-backup-1\"\n" +
  "                 baseUrl=\"https://backup-embed.example.com/v1\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_71
let xmlmodel_text_71 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\" defaultModel=\"failover-model\" concurrencyLimit=\"2\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：provider 链（llm-failover）扩展目标——无 <accounts>（仅主账号）+ 有 defaultModel。\n" +
  "    用于被动路径 provider 链扩展测试：扩展候选 = 主账号 + 空账号链，model 取 defaultModel。\n" +
  "    -->\n" +
  "\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_72
let xmlmodel_text_72 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\" defaultModel=\"test-model-1\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：无 <accounts> 配置 + 有 defaultModel。\n" +
  "    用于模型类候选展开测试的\"纯 provider 候选（model 缺省取 defaultModel）\"与\"主账号 + 空账号链\"路径。\n" +
  "    -->\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_73
let xmlmodel_text_73 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\" defaultModel=\"sat-model\" concurrencyLimit=\"2\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：饱和场景专用——provider 级缺省并发上限 2（主账号回退此值）+\n" +
  "    两个备用账号各显式 limit 1。全候选饱和 = 主账号 ×2 + backup-s1 ×1 + backup-s2 ×1。\n" +
  "    -->\n" +
  "\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"backup-s1\" apiKey=\"key-s1\" concurrencyLimit=\"1\"/>\n" +
  "        <account id=\"backup-s2\" apiKey=\"key-s2\" concurrencyLimit=\"1\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_74
let xmlmodel_text_74 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "合法 pricing.xml 测试 fixture（plan 2682 Phase 1）：\n" +
  "provider 级缺省价 + slot 倍率；model 级覆盖价 + 带 days 的 slot。\n" +
  "-->\n" +
  "<aiPricing x:schema=\"/nop/schema/ai/ai-pricing.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <providers>\n" +
  "        <provider name=\"test-provider\" inputPrice=\"1.0\" outputPrice=\"2.0\" priceUnit=\"usd/1k-token\">\n" +
  "            <slots>\n" +
  "                <slot begin=\"00:00\" end=\"08:00\" multiplier=\"0.5\"/>\n" +
  "            </slots>\n" +
  "        </provider>\n" +
  "    </providers>\n" +
  "\n" +
  "    <models>\n" +
  "        <model provider=\"test-provider\" model=\"test-model\" inputPrice=\"3.0\" outputPrice=\"4.0\">\n" +
  "            <slots>\n" +
  "                <slot begin=\"22:00\" end=\"23:00\" days=\"Mon,Tue\" multiplier=\"0.8\"/>\n" +
  "            </slots>\n" +
  "        </model>\n" +
  "    </models>\n" +
  "\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xmlmodel_text_75
let xmlmodel_text_75 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "非法结构测试 fixture（plan 2682 Phase 1）：provider 缺必填属性 inputPrice，\n" +
  "经 ai-pricing.xdef 校验必须失败且错误信息可读（指明缺失属性）。\n" +
  "-->\n" +
  "<aiPricing x:schema=\"/nop/schema/ai/ai-pricing.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <providers>\n" +
  "        <provider name=\"bad-provider\" outputPrice=\"2.0\"/>\n" +
  "    </providers>\n" +
  "\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xmlmodel_text_76
let xmlmodel_text_76 : String = "<llmFailover x:schema=\"/nop/schema/ai/llm-failover.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    W6 测试用跨 provider 有序故障转移表（plan 2026-08-15-1116-2 Phase 4 测试夹具）。\n" +
  "    primary → 链（其后有序子表）：\n" +
  "      gw-test → [gw-test2, gw-rl, gw-sat]；gw-rl → [gw-sat]；gw-sat → []。\n" +
  "    -->\n" +
  "\n" +
  "    <providers>\n" +
  "        <provider provider=\"gw-test\"/>\n" +
  "        <provider provider=\"gw-test2\"/>\n" +
  "        <provider provider=\"gw-rl\"/>\n" +
  "        <provider provider=\"gw-sat\"/>\n" +
  "    </providers>\n" +
  "\n" +
  "</llmFailover>\n" +
  ""

///|
///文本常量 xmlmodel_text_77
let xmlmodel_text_77 : String = "<modelClass x:schema=\"/nop/schema/ai/model-class.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    W6 本地适配器测试用模型类路由组声明（plan 2026-08-15-1116-2 Phase 4 测试夹具，\n" +
  "    nop-ai-gateway 本地 fixtures——nop-ai-core 的 test 资源不在本模块 test classpath）。\n" +
  "    候选展开语义（LlmConfigHelper.resolveModelClassCandidates）：\n" +
  "      - tier-gw 候选 1（gw-test/gw-model-1）= 主账号 + gw-test 账号链（gw-backup-a/b，主账号在前）；\n" +
  "      - tier-gw 候选 2（gw-test2/gw-model-2）= 主账号 + 空账号链；\n" +
  "      - tier-gw-sat 候选（gw-sat/gw-sat-model）= 主账号 + gw-sat 账号链（s1/s2）——饱和/探活测试；\n" +
  "      - tier-gw-rl 候选（gw-rl/gw-rl-model）= 主账号 + 空账号链——本地限流（rateLimit）同步抛测试。\n" +
  "      - tier-gw-switch（W7，plan 2026-08-15-1116-3 Phase 5 测试夹具）= gw-test2 主账号（openai）\n" +
  "        + gw-anthropic 主账号（anthropic）——跨 dialect 重订阅（B-10）断言；\n" +
  "        gw-test2 无账号链 → 首次失败后被动重选直接落在 gw-anthropic。\n" +
  "    -->\n" +
  "\n" +
  "    <modelClasses>\n" +
  "        <modelClass id=\"tier-gw\" members=\"gw-model-1,gw-model-2\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"gw-test\" model=\"gw-model-1\"/>\n" +
  "                <candidate provider=\"gw-test2\" model=\"gw-model-2\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"tier-gw-sat\" members=\"gw-sat-model\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"gw-sat\" model=\"gw-sat-model\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"tier-gw-rl\" members=\"gw-rl-model\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"gw-rl\" model=\"gw-rl-model\"/>\n" +
  "                <candidate provider=\"gw-rl\" model=\"gw-rl-model\" accountRef=\"gw-rl-b1\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"tier-gw-switch\" members=\"gw-switch-model\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"gw-test2\" model=\"gw-model-2\"/>\n" +
  "                <candidate provider=\"gw-anthropic\" model=\"gw-claude-model\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"tier-gw-cache\" members=\"gw-cache-model\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"gw-cache\" model=\"gw-cache-model\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <!-- plan 2671 WI3（TestOpenAiEntryGateway 流式接管面）：misc-model-a 归属声明。\n" +
  "             该 model 名此前只存在于 nop-ai-core test 资源与本模块 routing-test/ 子路径\n" +
  "             fixture（TestModelClassRouter 专用配置路径），缺省配置路径下无归属 →\n" +
  "             resolveModelClass 返回 null → 无路由组直通 → failover 接管失效\n" +
  "             （诊断 PROP_ACTIVE=null provider=null 的根因）。 -->\n" +
  "        <modelClass id=\"tier-wi3-misc\" members=\"misc-model-a\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-accounts\" model=\"misc-a\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "    </modelClasses>\n" +
  "\n" +
  "</modelClass>\n" +
  ""

///|
///文本常量 xmlmodel_text_78
let xmlmodel_text_78 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- plan 2687 C6 专用 fixture（review M2/M3：独立全天 ×0.5 定价 + ×1.0 对照，\n" +
  "     不动共享 _default.pricing.xml；不用时区技巧）。\n" +
  "     声明序：index0 = test-accounts/m1（×1.0 对照），index1 = test-accounts/m2（全天 ×0.5 闲时）。\n" +
  "     provider 复用 test-accounts（provider 必须在 llm 配置可解析——router 构造期校验）；\n" +
  "     价差区分改走 model 级定价覆盖（R1 层级语义：model 覆盖 provider 缺省）。\n" +
  "     accountRef=backup-1 钉死单账号展开（review：accountRef null 会展开主账号+账号链，\n" +
  "     池内 index1 不再是 m2——规则下标访问失效）。 -->\n" +
  "<modelClass x:schema=\"/nop/schema/ai/model-class.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <modelClasses>\n" +
  "        <modelClass id=\"tier-cost-rule\" members=\"m1,m2\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-accounts\" model=\"m1\" accountRef=\"backup-1\"/>\n" +
  "                <candidate provider=\"test-accounts\" model=\"m2\" accountRef=\"backup-1\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "    </modelClasses>\n" +
  "</modelClass>\n" +
  ""

///|
///文本常量 xmlmodel_text_79
let xmlmodel_text_79 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" apiStyle=\"anthropic\" defaultModel=\"gw-claude\"\n" +
  "     supportToolCalls=\"true\">\n" +
  "\n" +
  "    <!--\n" +
  "    W7 Phase 3 测试用 provider（plan 2026-08-15-1116-3）：apiStyle = anthropic——\n" +
  "    converter \"真实 config 加载断言\"的观测面（provider property → config.getApiStyle() →\n" +
  "    LlmDialectFactory 分发 → anthropic 格式请求体）。errorMappings 经 x:extends 继承\n" +
  "    default.llm.xml（classification 链在 Phase 5 全链测试断言）。\n" +
  "    -->\n" +
  "\n" +
  "    <baseUrl>https://gw-anthropic.example.com</baseUrl>\n" +
  "    <chatUrl>/v1/messages</chatUrl>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_80
let xmlmodel_text_80 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" apiStyle=\"openai\" supportToolCalls=\"true\"\n" +
  "     defaultModel=\"gw-cache-model\">\n" +
  "\n" +
  "    <!--\n" +
  "    W8 OBS-02 测试用 provider（plan 2026-08-15-1615-2 Phase 1）：CACHE_STATE_LOST 防御分支\n" +
  "    的可达性配置——本地 classifier（LlmErrorClassifier）正常不产该分类，仅响应级\n" +
  "    parseErrorResponse 经 errorMappings 可达。本 provider 增加一条 errorCodes=cache_state_lost\n" +
  "    的映射（ErrorClassification javadoc：CACHE_STATE_LOST = 409 本地推理缓存丢失；default.llm.xml\n" +
  "    的映射均不命中该 code，first-match-wins 顺序安全），使 CACHE_STATE_LOST 分类在响应级\n" +
  "    （本地非流式）与流式 classifyStreamError 路径真实可达。\n" +
  "    -->\n" +
  "\n" +
  "    <baseUrl>https://gw-cache.example.com</baseUrl>\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <errorMappings>\n" +
  "        <errorMapping id=\"cache-state-lost\" classification=\"CACHE_STATE_LOST\" httpStatus=\"409\"\n" +
  "                      errorCodes=\"cache_state_lost\"/>\n" +
  "    </errorMappings>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_81
let xmlmodel_text_81 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" apiStyle=\"openai\" supportToolCalls=\"true\"\n" +
  "     defaultModel=\"gw-rl-model\" rateLimit=\"0.001\" concurrencyLimit=\"2\">\n" +
  "\n" +
  "    <!--\n" +
  "    W6 测试用 provider：本地限流（ChatServiceImpl.checkRateLimit，per-provider 键）——\n" +
  "    rateLimit 0.001 QPS + 测试内配置 nop.ai.service.rate-limit-acquire-timeout=0。\n" +
  "    Guava RateLimiter 实证语义：fresh limiter 首次 tryAcquire 恒成功（canAcquire 只看\n" +
  "    nextFreeTicket），第二次（nextFreeTicket 前移 stableInterval）立即失败 →\n" +
  "    同 provider 内第二个候选（gw-rl-b1，同一限流器）同步抛 ERR_AI_RATE_LIMITED\n" +
  "    （Minor-2 落档边界：本地限流下\"限流换账号\"不保证生效）。\n" +
  "    -->\n" +
  "\n" +
  "    <baseUrl>https://gw-rl.example.com</baseUrl>\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"gw-rl-b1\" apiKey=\"key-rl-b1\" concurrencyLimit=\"1\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_82
let xmlmodel_text_82 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" apiStyle=\"openai\" supportToolCalls=\"true\"\n" +
  "     defaultModel=\"gw-sat-model\" concurrencyLimit=\"2\">\n" +
  "\n" +
  "    <!--\n" +
  "    W6 测试用 provider：饱和/探活场景——provider 级缺省并发上限 2（主账号回退此值）+\n" +
  "    两个备用账号各显式 limit 1。全候选饱和 = 主账号 ×2 + s1 ×1 + s2 ×1。\n" +
  "    -->\n" +
  "\n" +
  "    <baseUrl>https://gw-sat.example.com</baseUrl>\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"gw-sat-s1\" apiKey=\"key-sat-s1\" concurrencyLimit=\"1\"/>\n" +
  "        <account id=\"gw-sat-s2\" apiKey=\"key-sat-s2\" concurrencyLimit=\"1\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_83
let xmlmodel_text_83 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" apiStyle=\"openai\" supportToolCalls=\"true\"\n" +
  "     defaultModel=\"gw-model-1\" concurrencyLimit=\"2\">\n" +
  "\n" +
  "    <!--\n" +
  "    W6 测试用 provider：主账号（config 变量 nop.ai.llm.gw-test.api-key，测试内 assign）+ 2 个\n" +
  "    有序备用账号（key-gw-a limit 1；key-gw-b 带 baseUrl 覆盖 limit 1）。\n" +
  "    -->\n" +
  "\n" +
  "    <baseUrl>https://gw-test.example.com</baseUrl>\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"gw-backup-a\" apiKey=\"key-gw-a\" concurrencyLimit=\"1\"/>\n" +
  "        <account id=\"gw-backup-b\" apiKey=\"key-gw-b\"\n" +
  "                 baseUrl=\"https://gw-b.example.com\" concurrencyLimit=\"1\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_84
let xmlmodel_text_84 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\" apiStyle=\"openai\" supportToolCalls=\"true\"\n" +
  "     defaultModel=\"gw-model-2\" concurrencyLimit=\"2\">\n" +
  "\n" +
  "    <!-- W6 测试用 provider：无 <accounts>（仅主账号）。 -->\n" +
  "\n" +
  "    <baseUrl>https://gw-test2.example.com</baseUrl>\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_85
let xmlmodel_text_85 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"responses\" supportToolCalls=\"true\">\n" +
  "\n" +
  "    <!-- plan 2690：/v1/responses 入口 e2e fixture——backend apiStyle=responses（R1 近透传）。\n" +
  "         照 nop-ai-core responses-test.llm.xml 同型（gateway 测试 VFS 独立副本）。 -->\n" +
  "    <chatUrl>/v1/responses</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"output.0.content.0.text\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_86
let xmlmodel_text_86 : String = "<llmFailover x:schema=\"/nop/schema/ai/llm-failover.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用跨 provider 有序故障转移表（plan 2026-08-15-0849-2 Phase 4 测试夹具）：\n" +
  "    primary = test-accounts → 链 [test-sat, test-failover]；\n" +
  "    primary = test-sat → 链 [test-failover]。\n" +
  "    用于被动路径 provider 链扩展测试（resolveFailoverChain + resolveProviderChainCandidates）。\n" +
  "    -->\n" +
  "\n" +
  "    <providers>\n" +
  "        <provider provider=\"test-accounts\"/>\n" +
  "        <provider provider=\"test-sat\"/>\n" +
  "        <provider provider=\"test-failover\"/>\n" +
  "    </providers>\n" +
  "\n" +
  "</llmFailover>\n" +
  ""

///|
///文本常量 xmlmodel_text_87
let xmlmodel_text_87 : String = "<modelClass x:schema=\"/nop/schema/ai/model-class.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用模型类路由组声明（plan 2026-08-15-0849-2，设计 §3.3）。\n" +
  "    归属机制 = 显式成员声明（members 清单，model 名全局匹配，首个声明命中胜出）。\n" +
  "    候选展开语义（LlmConfigHelper.resolveModelClassCandidates）：\n" +
  "      - tier-v4 候选 1（test-accounts/deepseek-v4，无 accountRef）= 主账号 + test-accounts 账号链（backup-1/2/3，主账号在前）；\n" +
  "      - tier-v4 候选 2（test-accounts/deepseek-v4-max，accountRef=backup-2）= 只展开为 backup-2；\n" +
  "      - tier-v4 候选 3（test-modelclass，model 缺省）= 主账号 + 空账号链，model 取 defaultModel（test-model-1）；\n" +
  "      - tier-misc 候选（test-accounts/misc-a）= 主账号 + 账号链；\n" +
  "      - tier-sat 候选（test-sat/sat-model）= 主账号（limit 2）+ backup-s1/s2（各 limit 1）——饱和与被动路径扩展测试用。\n" +
  "    -->\n" +
  "\n" +
  "    <modelClasses>\n" +
  "        <modelClass id=\"tier-v4\" members=\"deepseek-v4,deepseek-v4-max\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-accounts\" model=\"deepseek-v4\"/>\n" +
  "                <candidate provider=\"test-accounts\" model=\"deepseek-v4-max\" accountRef=\"backup-2\"/>\n" +
  "                <candidate provider=\"test-modelclass\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"tier-misc\" members=\"misc-model-a\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-accounts\" model=\"misc-a\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"tier-sat\" members=\"sat-model\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-sat\" model=\"sat-model\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "    </modelClasses>\n" +
  "\n" +
  "</modelClass>\n" +
  ""

///|
///文本常量 xmlmodel_text_88
let xmlmodel_text_88 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\" concurrencyLimit=\"10\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：声明 3 个有序备用账号（含 baseUrl 覆盖 + 额度元数据 + 并发上限混合配置）。\n" +
  "    主账号 = config 变量 nop.ai.llm.test-accounts.api-key（未在 <accounts> 内）。\n" +
  "    并发上限语义（plan 2026-08-15-0604-3，设计 §3.4）：\n" +
  "      - 根元素 concurrencyLimit=\"10\" = provider 级缺省（主账号 + 未配置账号回退此值）；\n" +
  "      - backup-1 未配置 → 回退 10；\n" +
  "      - backup-2 显式 3 → 账号级覆盖；\n" +
  "      - backup-3 显式 0 = 显式不限制（不回退 provider 缺省）。\n" +
  "    -->\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"backup-1\" apiKey=\"key-backup-1\"\n" +
  "                 baseUrl=\"https://backup1.example.com\"/>\n" +
  "        <account id=\"backup-2\" apiKey=\"key-backup-2\"\n" +
  "                 concurrencyLimit=\"3\"/>\n" +
  "        <account id=\"backup-3\" apiKey=\"key-backup-3\"\n" +
  "                 baseUrl=\"https://backup3.example.com\"\n" +
  "                 quotaLimit=\"1000000\" renewAt=\"2026-09-01\"\n" +
  "                 concurrencyLimit=\"0\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_89
let xmlmodel_text_89 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\" defaultModel=\"failover-model\" concurrencyLimit=\"2\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：provider 链（llm-failover）扩展目标——无 <accounts>（仅主账号）+ 有 defaultModel。\n" +
  "    用于被动路径 provider 链扩展测试：扩展候选 = 主账号 + 空账号链，model 取 defaultModel。\n" +
  "    -->\n" +
  "\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_90
let xmlmodel_text_90 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\" defaultModel=\"test-model-1\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：无 <accounts> 配置 + 有 defaultModel。\n" +
  "    用于模型类候选展开测试的\"纯 provider 候选（model 缺省取 defaultModel）\"与\"主账号 + 空账号链\"路径。\n" +
  "    -->\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_91
let xmlmodel_text_91 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     apiStyle=\"openai\" supportToolCalls=\"true\" defaultModel=\"sat-model\" concurrencyLimit=\"2\">\n" +
  "\n" +
  "    <!--\n" +
  "    测试用 provider：饱和场景专用——provider 级缺省并发上限 2（主账号回退此值）+\n" +
  "    两个备用账号各显式 limit 1。全候选饱和 = 主账号 ×2 + backup-s1 ×1 + backup-s2 ×1。\n" +
  "    -->\n" +
  "\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <response contentPath=\"choices.0.message.content\"\n" +
  "              rolePath=\"choices.0.message.role\"\n" +
  "              errorPath=\"error\"\n" +
  "    />\n" +
  "\n" +
  "    <accounts>\n" +
  "        <account id=\"backup-s1\" apiKey=\"key-s1\" concurrencyLimit=\"1\"/>\n" +
  "        <account id=\"backup-s2\" apiKey=\"key-s2\" concurrencyLimit=\"1\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_92
let xmlmodel_text_92 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "gateway 测试用定价 fixture（plan 2683 Phase 2）：\n" +
  "provider cost-test：inputPrice 2.0 / outputPrice 4.0（usd/1k-token），闲时段 00:00-08:00 ×0.5；\n" +
  "model cost-test/cost-model-probe：覆盖价 inputPrice 10.0 / outputPrice 20.0，无 slot（恒 1.0）。\n" +
  "provider 名刻意区别于其他测试用的 provider，避免污染既有用例（其余 provider 缺表直通）。\n" +
  "-->\n" +
  "<aiPricing x:schema=\"/nop/schema/ai/ai-pricing.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <providers>\n" +
  "        <provider name=\"cost-test\" inputPrice=\"2.0\" outputPrice=\"4.0\" priceUnit=\"usd/1k-token\">\n" +
  "            <slots>\n" +
  "                <slot begin=\"00:00\" end=\"08:00\" multiplier=\"0.5\"/>\n" +
  "            </slots>\n" +
  "        </provider>\n" +
  "    </providers>\n" +
  "\n" +
  "    <models>\n" +
  "        <model provider=\"cost-test\" model=\"cost-model-probe\" inputPrice=\"10.0\" outputPrice=\"20.0\"/>\n" +
  "    </models>\n" +
  "\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xmlmodel_text_93
let xmlmodel_text_93 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "plan 2689 C8 流式矩阵 fixture（provider test-accounts / model wi3-model-a 定价；\n" +
  "model 级无 slot = 恒 1.0 倍率，避免真实时刻命中 provider 级闲时 slot 造成期望值漂移）。\n" +
  "-->\n" +
  "<aiPricing x:schema=\"/nop/schema/ai/ai-pricing.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <providers>\n" +
  "        <provider name=\"test-accounts\" inputPrice=\"1.0\" outputPrice=\"2.0\"/>\n" +
  "        <provider name=\"responses-entry-test\" inputPrice=\"10.0\" outputPrice=\"20.0\"/>\n" +
  "    </providers>\n" +
  "    <models>\n" +
  "        <model provider=\"test-accounts\" model=\"wi3-model-a\" inputPrice=\"10.0\" outputPrice=\"20.0\"/>\n" +
  "    </models>\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xmlmodel_text_94
let xmlmodel_text_94 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- plan 2687 C6 专用定价 fixture：provider test-accounts 缺省 ×1.0；\n" +
  "     model 级覆盖 m2 = 全天 ×0.5（确定性，无时钟/时区依赖）——\n" +
  "     价差区分走 model 覆盖（provider 须在 llm 配置可解析，router 构造期校验）。 -->\n" +
  "<aiPricing x:schema=\"/nop/schema/ai/ai-pricing.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <providers>\n" +
  "        <provider name=\"test-accounts\" inputPrice=\"2.0\" outputPrice=\"2.0\"/>\n" +
  "    </providers>\n" +
  "    <models>\n" +
  "        <model provider=\"test-accounts\" model=\"m2\" inputPrice=\"2.0\" outputPrice=\"2.0\">\n" +
  "            <slots>\n" +
  "                <slot begin=\"00:00\" end=\"23:59\" multiplier=\"0.5\"/>\n" +
  "            </slots>\n" +
  "        </model>\n" +
  "    </models>\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xmlmodel_text_95
let xmlmodel_text_95 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<gateway xmlns:x=\"/nop/schema/xdsl.xdef\" x:validated=\"true\" x:schema=\"/nop/schema/gateway.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "        plan 2690 /v1/responses 入口测试 fixture（design 05 D1/D2）：照 wi3-openai.gateway.xml\n" +
  "        形态——/v1/** 拦截器链零改动继承（auth → failover → error wire）；\n" +
  "        responses-entry route 声明 backendMessageConverter=\"RESPONSES_ENTRY\" +\n" +
  "        条件 streaming（body.stream，与 openai-chat route 同一求值面）。\n" +
  "        responses-entry-openai-backend route 为组合 fail-loud 钉（backend=openai → 400 wire）。\n" +
  "    -->\n" +
  "    <interceptors>\n" +
  "        <interceptor id=\"wi3-ai-auth\" bean=\"nopAiAuthGatewayInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "        <interceptor id=\"wi3-ai-failover\" bean=\"nopAiGatewayFailoverInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "        <interceptor id=\"wi3-openai-error-wire\" bean=\"nopAiOpenAiErrorWireInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "    </interceptors>\n" +
  "\n" +
  "    <routes>\n" +
  "        <route id=\"responses-entry\" backendMessageConverter=\"RESPONSES_ENTRY\" wrapResponse=\"true\" unwrapResponse=\"true\">\n" +
  "            <match path=\"/v1/responses\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"\u{24}{'http://wi3-backend-stub' + '/v1/responses'}\"/>\n" +
  "            <streaming enabled=\"\u{24}{svcCtx.request.data != null and svcCtx.request.data.stream == true}\"\n" +
  "                       contentType=\"text/event-stream\" bufferEnabled=\"true\" bufferSize=\"10\" bufferTimeMs=\"1000\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <!-- 组合 fail-loud 钉：backend provider apiStyle=openai（test-accounts）→ 400 wire -->\n" +
  "        <route id=\"responses-entry-openai-backend\" backendMessageConverter=\"RESPONSES_ENTRY\"\n" +
  "               unwrapResponse=\"true\">\n" +
  "            <match path=\"/v1/responses-openai-backend\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"\u{24}{'http://wi3-backend-stub' + '/v1/responses'}\"/>\n" +
  "        </route>\n" +
  "    </routes>\n" +
  "</gateway>\n" +
  ""

///|
///文本常量 xmlmodel_text_96
let xmlmodel_text_96 : String = "<modelClass x:schema=\"/nop/schema/ai/model-class.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!-- plan 2690 /v1/responses 入口 e2e：backend=responses 候选（R1 近透传，provider\n" +
  "         responses-entry-test apiStyle=responses）；openai-backend 组合 fail-loud 钉复用\n" +
  "         test-accounts（apiStyle=openai）的 no-routing-model。 -->\n" +
  "\n" +
  "    <modelClasses>\n" +
  "        <modelClass id=\"responses-entry-tier\" members=\"responses-model-a\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"responses-entry-test\" model=\"responses-model-a\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"responses-openai-tier\" members=\"responses-openai-model\">\n" +
  "            <candidates>\n" +
  "                <!-- backend apiStyle=openai（组合 fail-loud 钉） -->\n" +
  "                <candidate provider=\"test-accounts\" model=\"no-routing-model\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "    </modelClasses>\n" +
  "\n" +
  "</modelClass>\n" +
  ""

///|
///文本常量 xmlmodel_text_97
let xmlmodel_text_97 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<gateway x:schema=\"/nop/schema/gateway.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    W7 Phase 5 网关形态测试路由（plan 2026-08-15-1116-3）：拦截器经\n" +
  "    <interceptors><interceptor bean=...> 挂载（M-7 挂载契约）；流式 failover 路由遵守\n" +
  "    F1 契约（不配置 requestMapping/onRequest xpl——请求实例一致性）与 B-18 前提\n" +
  "    （无 route 级 onError 吞错者）。\n" +
  "      - /chat/stream           流式 failover（缓冲开）\n" +
  "      - /chat/stream-nobuffer  流式 failover（缓冲关——生命周期计数仍触发）\n" +
  "      - /chat/stream-disabled  streaming.enabled=false → 按非流式路径执行（F2 判定同构）\n" +
  "      - /chat/nonstream        非流式 failover（converter 经 backendMessageConverter 声明）\n" +
  "      - /chat/nonstream-raw    非流式 failover（无 converter——上游 4xx 响应体原样返回，\n" +
  "        W8 OBS-02：classifyResponseStatus 响应级分类（401→AUTH_INVALID / 400→NON_TRANSIENT）\n" +
  "        仅在无 converter 路由可达——converter 路由经 toFrontendResponse 把非 2xx 归一化为\n" +
  "        ApiResponse.success（status=0 = isOk()=true，上游 401/400 视为成功直通）。\n" +
  "    -->\n" +
  "\n" +
  "    <interceptors>\n" +
  "        <interceptor id=\"w7-ai-failover\" bean=\"nopAiGatewayFailoverInterceptor\">\n" +
  "            <match path=\"/{*path}\"/>\n" +
  "        </interceptor>\n" +
  "    </interceptors>\n" +
  "\n" +
  "    <routes>\n" +
  "        <route id=\"w7-stream\" unwrapResponse=\"false\">\n" +
  "            <match path=\"/chat/stream\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"\u{24}{'https://gw-test2.example.com' + '/v1/chat/completions'}\"/>\n" +
  "            <streaming enabled=\"true\" contentType=\"text/event-stream\"\n" +
  "                       bufferEnabled=\"true\" bufferSize=\"10\" bufferTimeMs=\"1000\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"w7-stream-window1\" unwrapResponse=\"false\">\n" +
  "            <match path=\"/chat/stream-window1\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"\u{24}{'https://gw-test2.example.com' + '/v1/chat/completions'}\"/>\n" +
  "            <streaming enabled=\"true\" contentType=\"text/event-stream\"\n" +
  "                       bufferEnabled=\"true\" bufferSize=\"1\" bufferTimeMs=\"1000\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"w7-stream-nobuffer\" unwrapResponse=\"false\">\n" +
  "            <match path=\"/chat/stream-nobuffer\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"\u{24}{'https://gw-test2.example.com' + '/v1/chat/completions'}\"/>\n" +
  "            <streaming enabled=\"true\" contentType=\"text/event-stream\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"w7-stream-disabled\" unwrapResponse=\"false\" backendMessageConverter=\"AI_DIALECT\">\n" +
  "            <match path=\"/chat/stream-disabled\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"'https://gw-test2.example.com' + '/v1/chat/completions'\"/>\n" +
  "            <streaming enabled=\"false\" contentType=\"text/event-stream\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"w7-nonstream\" unwrapResponse=\"false\" backendMessageConverter=\"AI_DIALECT\">\n" +
  "            <match path=\"/chat/nonstream\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"\u{24}{(svcCtx.request.getStringProperty('nop.gateway.streaming.baseUrl') ?? 'https://gw-test.example.com') + '/v1/chat/completions'}\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"w7-nonstream-raw\" unwrapResponse=\"false\">\n" +
  "            <match path=\"/chat/nonstream-raw\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"\u{24}{(svcCtx.request.getStringProperty('nop.gateway.streaming.baseUrl') ?? 'https://gw-test.example.com') + '/v1/chat/completions'}\"/>\n" +
  "        </route>\n" +
  "    </routes>\n" +
  "\n" +
  "</gateway>\n" +
  ""

///|
///文本常量 xmlmodel_text_98
let xmlmodel_text_98 : String = "<modelClass x:schema=\"/nop/schema/ai/model-class.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    plan 2671 WI3 /v1/models 聚合测试 fixture：members 并集 + 跨类重复成员去重 +\n" +
  "    声明顺序保留。聚合只读 members，不需要候选展开（不引用 provider llm 配置）。\n" +
  "    -->\n" +
  "\n" +
  "    <modelClasses>\n" +
  "        <modelClass id=\"wi3-tier-a\" members=\"wi3-model-a,wi3-model-b,wi3-model-a\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-accounts\" model=\"wi3-model-a\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "\n" +
  "        <modelClass id=\"wi3-tier-b\" members=\"wi3-model-c\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"test-accounts\" model=\"wi3-model-c\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "    </modelClasses>\n" +
  "\n" +
  "</modelClass>\n" +
  ""

///|
///文本常量 xmlmodel_text_99
let xmlmodel_text_99 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<gateway x:schema=\"/nop/schema/gateway.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    plan 2671 WI3 OpenAI 兼容入口路由载体（D1 裁定：nop-gateway 独立网关形态，复用\n" +
  "    nop-spring-gateway 先例形态 /nop/main/app.gateway.xml；测试经内嵌 GatewayConfigs 装载\n" +
  "    等价 VFS 路径）。挂载链 = 03-multi-user-access-design.md §3.4：auth → failover →\n" +
  "    OpenAI error wire（顺序即 xml 声明序；proceedOnError 逆序 → error wire 拦截器最先\n" +
  "    看到异常）。MOUNT CONTRACT：拦截器/converter/mapper 均为显式声明，非仅 bean 注册。\n" +
  "      - /v1/chat/completions  按 body.stream 分列两条 route：stream=true → 流式（缓冲开）；\n" +
  "        其余 → 非流式（OPENAI_ENTRY converter：上游非 2xx → OpenAI error wire，不走\n" +
  "        OBS-02 success 直通）\n" +
  "      - /v1/models            GET，inject 聚合组件（D4：空配置 = 200 + {\"object\":\"list\",\"data\":[]}）\n" +
  "    错误映射扩展点按 GatewayHandler bean 命名约定 nopGatewayErrorResponseMapper_<routeId>\n" +
  "    挂接（auth 拒绝/路由失败 → OpenAI wire；未声明的路由保持平台错误 wire 零回归）。\n" +
  "    -->\n" +
  "\n" +
  "    <interceptors>\n" +
  "        <interceptor id=\"wi3-ai-auth\" bean=\"nopAiAuthGatewayInterceptor\">\n" +
  "            <!-- /v1/models 不 skip：auth 覆盖 /v1/**，聚合对所有通过 auth 者一致（D2/D4） -->\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <interceptor id=\"wi3-ai-failover\" bean=\"nopAiGatewayFailoverInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <!-- 必须最后挂载：proceedOnError 逆序执行，本拦截器最先看到异常并做流式语义二分 -->\n" +
  "        <interceptor id=\"wi3-openai-error-wire\" bean=\"nopAiOpenAiErrorWireInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <!-- /v1/models 聚合服务短路挂接（route <invoke><source> xpl-fn 类型解析平台缺口，\n" +
  "             见 plan 2671 执行偏差记录）：invoke 阶段返回聚合 wire、不触达后端 -->\n" +
  "        <interceptor id=\"wi3-openai-models\" bean=\"nopAiOpenAiModelsGatewayInterceptor\">\n" +
  "            <match path=\"/v1/models\"/>\n" +
  "        </interceptor>\n" +
  "    </interceptors>\n" +
  "\n" +
  "    <routes>\n" +
  "        <!-- /v1/chat/completions：流式/非流式按 body.stream 条件分派（streaming.enabled t-expr，\n" +
  "             F2 判定同构——RouteExecutor 与 failover isStreamingEnabled 同一求值面）。\n" +
  "             执行偏差记录：计划字面要求「流式与非流式两条 route（match <when> 分列）」——\n" +
  "             gateway.xdef 的 <when> xpl-fn 签名带类型标注（request:ApiRequest），xlang 类型\n" +
  "             解析对未注册 import 的 ApiRequest fail（nop.err.xlang.unresolved-type），测试与\n" +
  "             生产 compile scope 均不可达；按平台既有条件分派机制收敛为单 route + 条件\n" +
  "             <streaming>，流式/非流式两条 wire 路径由测试分列钉住。非流式 OPENAI_ENTRY\n" +
  "             converter（error wire 出口，D3）；unwrapResponse=true → 客户端收到裸 wire。 -->\n" +
  "        <route id=\"openai-chat\" unwrapResponse=\"true\" backendMessageConverter=\"OPENAI_ENTRY\">\n" +
  "            <match path=\"/v1/chat/completions\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"\u{24}{'http://wi3-backend-stub' + '/v1/chat/completions'}\"/>\n" +
  "            <streaming enabled=\"\u{24}{svcCtx.request.data != null and svcCtx.request.data.stream == true}\"\n" +
  "                       contentType=\"text/event-stream\"\n" +
  "                       bufferEnabled=\"true\" bufferSize=\"10\" bufferTimeMs=\"1000\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <!-- /v1/models 聚合（GET）：聚合由 wi3-openai-models 拦截器 invoke 短路承载\n" +
  "             （聚合组件 bean 注入该拦截器），路由 unwrapResponse=true → 裸 models wire -->\n" +
  "        <route id=\"openai-models\" unwrapResponse=\"true\">\n" +
  "            <match path=\"/v1/models\" httpMethod=\"GET\"/>\n" +
  "        </route>\n" +
  "    </routes>\n" +
  "\n" +
  "</gateway>\n" +
  ""

///|
///文本常量 xmlmodel_text_100
let xmlmodel_text_100 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<aiPricing x:schema=\"/nop/schema/ai/ai-pricing.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <providers>\n" +
  "        <provider name=\"p-bad\" inputPrice=\"1.0\" outputPrice=\"2.0\">\n" +
  "            <slots>\n" +
  "                <slot begin=\"00:00\" end=\"08:00\" multiplier=\"-0.5\"/>\n" +
  "            </slots>\n" +
  "        </provider>\n" +
  "    </providers>\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xmlmodel_text_101
let xmlmodel_text_101 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<aiPricing x:schema=\"/nop/schema/ai/ai-pricing.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <providers>\n" +
  "        <provider name=\"p-bad\" inputPrice=\"1.0\" outputPrice=\"2.0\">\n" +
  "            <slots>\n" +
  "                <slot begin=\"00:00\" end=\"10:00\" multiplier=\"0.5\"/>\n" +
  "                <slot begin=\"09:00\" end=\"12:00\" multiplier=\"1.5\"/>\n" +
  "            </slots>\n" +
  "        </provider>\n" +
  "    </providers>\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xmlmodel_text_102
let xmlmodel_text_102 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<aiPricing x:schema=\"/nop/schema/ai/ai-pricing.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <providers>\n" +
  "        <provider name=\"p-a\" inputPrice=\"1.0\" outputPrice=\"2.0\" priceUnit=\"usd/1k-token\">\n" +
  "            <slots>\n" +
  "                <slot begin=\"00:00\" end=\"08:00\" multiplier=\"0.5\"/>\n" +
  "            </slots>\n" +
  "        </provider>\n" +
  "    </providers>\n" +
  "    <models>\n" +
  "        <model provider=\"p-a\" model=\"m-1\" inputPrice=\"3.0\" outputPrice=\"4.0\">\n" +
  "            <slots>\n" +
  "                <slot begin=\"22:00\" end=\"23:00\" days=\"Mon,Tue\" multiplier=\"0.8\"/>\n" +
  "            </slots>\n" +
  "        </model>\n" +
  "    </models>\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xmlmodel_text_103
let xmlmodel_text_103 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"apply-delta\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <apply-delta id=\"!int\" explanation=\"!string\"\n" +
  "                     path=\"!string\" deltaPath=\"string\" format=\"string\" dryRun=\"boolean\">\n" +
  "            <deltaContent>xml</deltaContent>\n" +
  "        </apply-delta>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[对指定DSL文件应用Nop平台Delta合并算法并更新该文件。支持XML、JSON和YAML三种格式：显式format=\"xml|json|yaml\"优先；未指定时按path后缀自动识别（.xml→xml，.json/.json5→json，.yaml/.yml→yaml）；无显式值且后缀无法识别时保持历史默认xml。非法format值直接报错，不静默回退。\n" +
  "合并机制基于Nop的x:override规则（如replace/merge/remove等），无需在delta中显式声明x:extends。支持两种delta输入方式（二选一）：\n" +
  "- deltaPath：delta文件的路径，按该文件自身后缀识别格式（显式format同时覆盖它）。\n" +
  "- deltaContent：直接提供的delta内容，始终是XML形态，必须包含有且仅有一个XML根节点（作为<deltaContent>的直接子元素）；与文件格式无关。\n" +
  "若同时提供，优先使用deltaContent。\n" +
  "JSON/YAML按文档是否显式配置x:schema分岔：带x:schema时JSON/YAML只是XNode的序列化形式——由xdef解析为XNode、按x:命名空间规则执行DeltaMerger，再用基于XDef的保真序列化写回，x:override/x:schema及扩展命名空间属性完整保留；普通JSON/YAML走无schema的JsonMerger原生Map差量合并，布尔/数字类型保真。保真模式不序列化注释；j:list以及列表节点上的x:override=\"replace\"等复杂结构建议使用XML。YAML中x:override必须写成无空格形式x:override: merge（键名含冒号、冒号后一个空格）；若写成x: override: merge会变成嵌套的x映射而不是x:override键。\n" +
  "dryRun=true时仅返回目标格式的合并结果预览，不实际写入文件；dryRun=false时将合并结果写回path指定的文件（覆盖原内容），成功后仅返回确认信息。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：通过delta内容预览合并（dryRun） -->\n" +
  "            <call-tools>\n" +
  "                <apply-delta id=\"1\" explanation=\"Preview adding mobile field\"\n" +
  "                             path=\"/nop/auth/app.orm.xml\" dryRun=\"true\">\n" +
  "                    <deltaContent>\n" +
  "                        <orm>\n" +
  "                            <entities>\n" +
  "                                <entity name=\"io.nop.auth.dao.entity.NopAuthUser\">\n" +
  "                                    <columns>\n" +
  "                                        <column name=\"mobile\" stdDomain=\"string\" displayName=\"手机号\" length=\"20\"/>\n" +
  "                                    </columns>\n" +
  "                                </entity>\n" +
  "                            </entities>\n" +
  "                        </orm>\n" +
  "                    </deltaContent>\n" +
  "                </apply-delta>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\"/>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：通过已有delta文件实际更新文件（dryRun=false，不返回合并内容） -->\n" +
  "            <call-tools>\n" +
  "                <apply-delta id=\"2\" explanation=\"Apply beans delta and save\"\n" +
  "                             path=\"/nop/auth/auth-service.beans.xml\"\n" +
  "                             deltaPath=\"/_delta/default/nop/auth/auth-service.beans.xml\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[Delta applied successfully. File updated: /nop/auth/auth-service.beans.xml]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"3\">\n" +
  "            <!-- 示例3：未给format时按后缀识别JSON，deltaContent仍为XML形态 -->\n" +
  "            <call-tools>\n" +
  "                <apply-delta id=\"3\" explanation=\"Preview JSON config update by suffix detection\"\n" +
  "                             path=\"/nop/auth/cfg.json\" dryRun=\"true\">\n" +
  "                    <deltaContent>\n" +
  "                        <cfg enabled=\"true\"/>\n" +
  "                    </deltaContent>\n" +
  "                </apply-delta>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"3\" status=\"success\"/>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_104
let xmlmodel_text_104 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"ask-oracle\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <ask-oracle id=\"!int\" explanation=\"!string\" timeoutMs=\"int\">\n" +
  "            <question>string</question>\n" +
  "            <options xdef:body-type=\"list\" xdef:key-attr=\"key\">\n" +
  "                <option key=\"!string\">string</option>\n" +
  "            </options>\n" +
  "        </ask-oracle>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[当执行过程中遇到不确定事项时，调用Oracle高级智能体进行决策。需要提供问题描述和选项列表。\n" +
  "        选项需用A、B、C等字母作为key，且将AI自身倾向的选项放在第一个（即A选项）。Oracle会分析并返回所选选项的字母（如\"A\"）。\n" +
  "        适用于需要外部智能辅助决策的场景。\n" +
  "        当前行为（P2-MA1-011 裁定，2026-07-31）：未配置 ORACLE_ENDPOINT 环境变量时返回错误（快速失败，不返回伪造答案）；\n" +
  "        已配置 endpoint 时同样返回错误（oracle 客户端调用尚未实现，快速失败）。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例：选择数据库类型 -->\n" +
  "            <call-tools>\n" +
  "                <ask-oracle id=\"1\" explanation=\"Decide which database to use\" timeoutMs=\"10000\">\n" +
  "                    <question><![CDATA[Which database should we use for the new microservice?]]></question>\n" +
  "                    <options>\n" +
  "                        <option key=\"A\"><![CDATA[PostgreSQL (ACID compliance, strong community)]]></option>\n" +
  "                        <option key=\"B\"><![CDATA[MongoDB (schema-less, horizontal scaling)]]></option>\n" +
  "                        <option key=\"C\"><![CDATA[Redis (in-memory, fast but limited)]]></option>\n" +
  "                    </options>\n" +
  "                </ask-oracle>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[A]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_105
let xmlmodel_text_105 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"bash\">\n" +
  "\n" +
  "    <background-capable>true</background-capable>\n" +
  "\n" +
  "    <schema>\n" +
  "        <bash id=\"!int\" explanation=\"!string\" timeoutMs=\"int\" workingDir=\"full-path\"\n" +
  "              runInBackground=\"boolean\" backgroundTaskTimeoutMs=\"int\">\n" +
  "            <command>!string</command>\n" +
  "            <envs xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <env name=\"!string\" value=\"string\" />\n" +
  "            </envs>\n" +
  "        </bash>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[执行 Bash 命令。支持：\n" +
  "- workingDir：工作目录（可选，默认当前目录）\n" +
  "- env：环境变量列表（可选），每个包含 name 和 value\n" +
  "- command：要执行的命令内容（支持多行）\n" +
  "- runInBackground：置 true 时后台执行（可选，默认 false）。调用立即返回启动确认（taskId），命令真实结束后会有完成通知作为新消息到达；期间用 task-output 工具凭 taskId 读取输出（tail）或用 task-stop 停止。适用于构建/测试类长任务（数十分钟级）\n" +
  "- backgroundTaskTimeoutMs：后台任务的墙钟超时（毫秒，可选，仅 runInBackground=true 时生效，默认 3600000=1 小时，上限 1 小时；前台任务忽略此参数、用 timeoutMs）\n" +
  "成功时返回 stdout 作为 output，exitCode 为 0；失败时（exitCode ≠ 0）将命令输出（stdout/stderr 合并）放入 error，status 设为 failure，并提供具体退出码。后台模式下启动确认即为成功结果，命令自身的退出码在完成通知与 task-output 读取中呈现。沙箱/基础设施故障（后端不可达、容器启动失败等）时 error 为 \"Sandbox refused execution [原因]\"。工具默认 fail-closed：未显式装配 sandbox 后端时拒绝执行（安全默认），装配指引见 docs-for-ai/03-modules/nop-ai.md。\n" +
  "适用于系统操作、脚本执行等场景。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：执行简单命令，成功返回 -->\n" +
  "            <call-tools>\n" +
  "                <bash id=\"1\" explanation=\"List files\" timeoutMs=\"5000\" workingDir=\"/tmp\">\n" +
  "                    <command><![CDATA[ls -la]]></command>\n" +
  "                    <envs>\n" +
  "                        <env name=\"LANG\" value=\"en_US.UTF-8\"/>\n" +
  "                    </envs>\n" +
  "                </bash>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\" exitCode=\"0\">\n" +
  "                    <output><![CDATA[\n" +
  "    total 8\n" +
  "    drwxr-xr-x  2 user user 4096 Mar 12 10:00 .\n" +
  "    drwxr-xr-x 24 user user 4096 Mar 12 09:00 ..\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：执行失败命令，返回错误信息及退出码 -->\n" +
  "            <call-tools>\n" +
  "                <bash id=\"2\" explanation=\"Run invalid command\" timeoutMs=\"3000\">\n" +
  "                    <command><![CDATA[cat /nonexistent/file]]></command>\n" +
  "                </bash>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"failure\" exitCode=\"1\">\n" +
  "                    <error><![CDATA[cat: /nonexistent/file: No such file or directory]]></error>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_106
let xmlmodel_text_106 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"call-agent\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <call-agent id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                    agentId=\"!string\" sessionId=\"string\" skills=\"csv-set\" inheritContext=\"boolean\">\n" +
  "            <input>string</input>\n" +
  "            <input-files xdef:body-type=\"list\" xdef:key-attr=\"path\">\n" +
  "                <input-file path=\"!full-path\" description=\"string\"/>\n" +
  "            </input-files>\n" +
  "        </call-agent>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[调用另一个智能体（Agent）。支持：\n" +
  "- agentId：目标agent名称，取特殊值\"self\"时创建当前agent的副本\n" +
  "- sessionId：非空表示延续会话，空则新建（对\"self\"同样适用）\n" +
  "- skills：逗号分隔的技能列表，指定本次启用的技能\n" +
  "- inheritContext：仅当agentId=\"self\"时有效，true表示新agent继承当前会话上下文，false表示全新上下文（默认false）\n" +
  "- input：文本输入（可选）\n" +
  "- input-files：附加文件列表（可选）\n" +
  "返回agent-result，包含sessionId（新建会话时返回新ID）、output文本及可能生成的output-files。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：创建当前agent副本，执行任务（不继承上下文） -->\n" +
  "            <call-tools>\n" +
  "                <call-agent id=\"1\" explanation=\"Spawn sub-agent to analyze logs\" timeoutMs=\"30000\"\n" +
  "                            agentId=\"self\" skills=\"log-analysis\" inheritContext=\"false\">\n" +
  "                    <input><![CDATA[请分析附件的日志文件，汇总错误行。]]></input>\n" +
  "                    <input-files>\n" +
  "                        <input-file path=\"/var/log/app.log\" description=\"Application log\"/>\n" +
  "                    </input-files>\n" +
  "                </call-agent>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <agent-result id=\"1\" status=\"success\" sessionId=\"sess_abc123\">\n" +
  "                    <output><![CDATA[共发现3处错误：\n" +
  "    1. 2025-03-13 10:15:23 ERROR 数据库连接失败\n" +
  "    2. 2025-03-13 10:17:45 ERROR 连接超时\n" +
  "    3. 2025-03-13 10:22:10 ERROR 权限不足]]></output>\n" +
  "                    <output-files>\n" +
  "                        <output-file path=\"/tmp/analysis.txt\" totalLines=\"3\" description=\"错误摘要\"/>\n" +
  "                    </output-files>\n" +
  "                </agent-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：仅创建当前agent副本（无输入），返回新会话ID，后续可用 -->\n" +
  "            <call-tools>\n" +
  "                <call-agent id=\"2\" explanation=\"Create sub-agent instance for later use\" timeoutMs=\"5000\"\n" +
  "                            agentId=\"self\" skills=\"calculator\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <agent-result id=\"2\" status=\"success\" sessionId=\"sess_xyz789\">\n" +
  "                    <output><![CDATA[Sub-agent created. Use sessionId to interact via call-agent.]]></output>\n" +
  "                </agent-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"3\">\n" +
  "            <!-- 示例3：调用外部翻译agent，延续已有会话，指定技能 -->\n" +
  "            <call-tools>\n" +
  "                <call-agent id=\"3\" explanation=\"Translate English to Chinese\" timeoutMs=\"10000\"\n" +
  "                            agentId=\"translator\" sessionId=\"sess_xyz789\" skills=\"technical,formal\">\n" +
  "                    <input><![CDATA[Hello, world!]]></input>\n" +
  "                </call-agent>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <agent-result id=\"3\" status=\"success\" sessionId=\"sess_xyz789\">\n" +
  "                    <output><![CDATA[你好，世界！]]></output>\n" +
  "                </agent-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_107
let xmlmodel_text_107 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"copy-file\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <copy-file id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                   source=\"!full-path\" target=\"!full-path\" recursive=\"boolean\" overwrite=\"boolean\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[复制文件或目录。支持：\n" +
  "- source：源路径\n" +
  "- target：目标路径\n" +
  "- recursive：复制目录时是否递归（默认 false）\n" +
  "- overwrite：是否覆盖已存在的目标（默认 false）\n" +
  "操作成功时返回确认信息。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例：复制文件 -->\n" +
  "            <call-tools>\n" +
  "                <copy-file id=\"1\" explanation=\"Copy config file\" timeoutMs=\"4000\"\n" +
  "                           source=\"/etc/app/config.ini\" target=\"/backup/config.ini\" overwrite=\"false\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[File copied successfully from /etc/app/config.ini to /backup/config.ini]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例：递归复制目录 -->\n" +
  "            <call-tools>\n" +
  "                <copy-file id=\"2\" explanation=\"Backup project folder\" timeoutMs=\"10000\"\n" +
  "                           source=\"/projects/myapp\" target=\"/backups/myapp\" recursive=\"true\" overwrite=\"true\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[Directory copied successfully from /projects/myapp to /backups/myapp]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_108
let xmlmodel_text_108 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"create-dir\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <create-dir id=\"!int\" explanation=\"!string\"\n" +
  "                    path=\"!full-path\" createParents=\"boolean\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[创建目录。支持：\n" +
  "- path：要创建的目录路径\n" +
  "- createParents：是否同时创建不存在的父目录（类似 mkdir -p，默认 false）\n" +
  "操作成功时返回确认信息。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <create-dir id=\"1\" explanation=\"Create data directory\"\n" +
  "                            path=\"/var/data/app/logs\" createParents=\"true\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[Directory created successfully: /var/data/app/logs]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_109
let xmlmodel_text_109 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"delete-file\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <delete-file id=\"!int\" explanation=\"!string\"\n" +
  "                     path=\"!full-path\" recursive=\"boolean\" force=\"boolean\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[删除文件或目录。支持：\n" +
  "- path：要删除的路径\n" +
  "- recursive：是否递归删除非空目录（默认 false）\n" +
  "- force：是否强制删除只读文件等（默认 false）\n" +
  "操作成功时返回确认信息。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例：删除文件 -->\n" +
  "            <call-tools>\n" +
  "                <delete-file id=\"1\" explanation=\"Remove temporary file\"\n" +
  "                             path=\"/tmp/temp.log\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[File deleted successfully: /tmp/temp.log]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例：递归删除目录 -->\n" +
  "            <call-tools>\n" +
  "                <delete-file id=\"2\" explanation=\"Clean up old logs\"\n" +
  "                             path=\"/var/log/old\" recursive=\"true\" force=\"true\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[Directory deleted successfully: /var/log/old]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_110
let xmlmodel_text_110 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"glob\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <glob id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "              pattern=\"!string\" directory=\"full-path\" recursive=\"boolean\" maxResults=\"int\" maxDepth=\"int\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[根据通配符模式匹配文件路径。支持：\n" +
  "- pattern：通配符模式（如 *.txt, **/*.log）\n" +
  "- directory：搜索根目录（可选，若指定则必须为绝对路径；若未指定，默认使用当前工作目录）\n" +
  "- recursive：是否递归子目录（默认 false）\n" +
  "- maxResults：最大返回行数（可选，默认无限制）\n" +
  "- maxDepth：最大递归深度（仅当 recursive=true 时有效，可选；例如 depth=1 表示只搜索指定目录本身，depth=2 包括直接子目录，以此类推；若未指定则深度无限制）\n" +
  "返回匹配的文件路径列表（每行一个），路径格式：\n" +
  "- 若指定了 directory（绝对路径），返回包含 directory 的绝对路径\n" +
  "- 若未指定 directory，返回相对于当前工作目录的相对路径\n" +
  "适用于批量文件查找、日志收集等场景。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：指定绝对路径目录，递归查找所有 .log 文件，限制返回前 3 个 -->\n" +
  "            <call-tools>\n" +
  "                <glob id=\"1\" explanation=\"查找前3个日志文件\" timeoutMs=\"5000\"\n" +
  "                      pattern=\"**/*.log\" directory=\"/var/log\" recursive=\"true\" maxResults=\"3\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[\n" +
  "    /var/log/system.log\n" +
  "    /var/log/app/access.log\n" +
  "    /var/log/app/error.log\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：递归查找所有 .conf 文件，限制深度为2 -->\n" +
  "            <call-tools>\n" +
  "                <glob id=\"2\" explanation=\"查找深度2内的配置文件\" timeoutMs=\"5000\"\n" +
  "                      pattern=\"**/*.conf\" directory=\"/etc\" recursive=\"true\" maxDepth=\"2\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[\n" +
  "    /etc/app.conf\n" +
  "    /etc/network.conf\n" +
  "    /etc/ssh/sshd.conf\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_111
let xmlmodel_text_111 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"graphql-query\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <graphql-query id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                       endpoint=\"url\">\n" +
  "            <input>!string</input>\n" +
  "        </graphql-query>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[执行 GraphQL 查询。所有值应直接内联在查询字符串中（而非使用变量）。<input> 内容为 GraphQL 查询字符串。\n" +
  "endpoint 可选，指定 GraphQL 服务地址（默认系统知识库）。\n" +
  "返回结果为 JSON 格式（用 CDATA 包裹），包含 data 和 errors 字段。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <graphql-query id=\"1\" explanation=\"Query user projects\" timeoutMs=\"5000\">\n" +
  "                    <input><![CDATA[{\n" +
  "      user(id: \"123\") {\n" +
  "        name\n" +
  "        email\n" +
  "        projects {\n" +
  "          title\n" +
  "          status\n" +
  "        }\n" +
  "      }\n" +
  "    }]]></input>\n" +
  "                </graphql-query>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "      \"data\": {\n" +
  "        \"user\": {\n" +
  "          \"name\": \"Alice\",\n" +
  "          \"email\": \"alice@example.com\",\n" +
  "          \"projects\": [\n" +
  "            {\"title\": \"Agent System\", \"status\": \"active\"}\n" +
  "          ]\n" +
  "        }\n" +
  "      }\n" +
  "    }]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_112
let xmlmodel_text_112 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"grep\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <grep id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "              pattern=\"!string\" path=\"!string\" recursive=\"boolean\" ignoreCase=\"boolean\"\n" +
  "              maxMatchesPerFile=\"int\" maxFiles=\"int\" maxDepth=\"int\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[在文件或目录中搜索匹配指定模式的行。支持：\n" +
  "- pattern：搜索模式（正则表达式或普通字符串）\n" +
  "- path：目标文件或目录路径\n" +
  "- recursive：当 path 为目录时，是否递归搜索子目录（默认 false）\n" +
  "- ignoreCase：是否忽略大小写（默认 false）\n" +
  "- maxMatchesPerFile：每个文件最多返回的匹配行数（可选，达到限制时会在该文件结果末尾添加英文截断提示）\n" +
  "- maxFiles：最多返回匹配的文件数量（可选，达到限制时会在结果末尾添加英文截断提示）\n" +
  "- maxDepth：最大递归深度（仅当 recursive=true 时有效，可选；例如 depth=1 表示只搜索指定目录本身，depth=2 包括直接子目录，以此类推；若未指定则深度无限制）\n" +
  "返回匹配的行，每行格式为“文件名:行号:内容”。适用于日志分析、代码搜索等场景。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：递归搜索目录中的 ERROR 日志，限制每文件最多5行，最多3个文件 -->\n" +
  "            <call-tools>\n" +
  "                <grep id=\"1\" explanation=\"Search ERROR logs\" timeoutMs=\"8000\"\n" +
  "                      pattern=\"ERROR\" path=\"/var/log\" recursive=\"true\" ignoreCase=\"false\"\n" +
  "                      maxMatchesPerFile=\"5\" maxFiles=\"3\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[\n" +
  "    /var/log/app.log:15: 2025-03-12 ERROR Database connection failed\n" +
  "    /var/log/app.log:23: 2025-03-12 ERROR Connection timeout\n" +
  "    /var/log/app.log:47: 2025-03-12 ERROR Permission denied\n" +
  "    ... (truncated, only first 5 lines shown for this file)\n" +
  "    /var/log/system.log:8: 2025-03-12 ERROR Disk space low\n" +
  "    /var/log/system.log:12: 2025-03-12 ERROR Service crashed\n" +
  "    ... (truncated, only first 5 lines shown for this file)\n" +
  "    /var/log/access.log:3: 2025-03-12 ERROR 404 Not Found\n" +
  "    ... (truncated, only first 5 lines shown for this file)\n" +
  "    ... (more files not shown, found 10 files, only first 3 displayed)\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：递归搜索目录，限制深度为2 -->\n" +
  "            <call-tools>\n" +
  "                <grep id=\"2\" explanation=\"Search errors within depth 2\" timeoutMs=\"8000\"\n" +
  "                      pattern=\"error\" path=\"/var/log\" recursive=\"true\" ignoreCase=\"true\"\n" +
  "                      maxDepth=\"2\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[\n" +
  "    /var/log/app.log:15: 2025-03-12 ERROR Database connection failed\n" +
  "    /var/log/system.log:8: 2025-03-12 ERROR Disk space low\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_113
let xmlmodel_text_113 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"http-request\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <http-request id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                      url=\"!string\" method=\"enum:GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS\"\n" +
  "                      followRedirects=\"boolean\" maxRedirects=\"int\">\n" +
  "            <!-- 请求头 -->\n" +
  "            <headers>\n" +
  "                <header name=\"!string\" value=\"string\"/>*\n" +
  "            </headers>\n" +
  "\n" +
  "            <!-- 请求体（对GET/HEAD忽略） -->\n" +
  "            <body>string</body>\n" +
  "\n" +
  "            <!-- 查询参数（自动URL编码） -->\n" +
  "            <params>\n" +
  "                <param name=\"!string\" value=\"string\"/>*\n" +
  "            </params>\n" +
  "\n" +
  "            <!-- 认证配置（可选） -->\n" +
  "            <auth type=\"enum:none|basic|bearer|digest\">\n" +
  "                <username>string</username>\n" +
  "                <password>string</password>\n" +
  "                <token>string</token>\n" +
  "            </auth>\n" +
  "        </http-request>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[执行HTTP请求，返回结构化响应。支持多种HTTP方法、自定义头、请求体、查询参数和认证方式。\n" +
  "返回结果为JSON格式，包含：\n" +
  "- status: HTTP状态码\n" +
  "- headers: 响应头对象\n" +
  "- body: 响应体（JSON自动解析为对象，否则为字符串）\n" +
  "- redirected: 是否发生重定向\n" +
  "- url: 最终URL（跟随重定向后）\n" +
  "\n" +
  "适用于API调用、数据获取、服务集成等场景。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：GET请求获取数据 -->\n" +
  "            <call-tools>\n" +
  "                <http-request id=\"1\" explanation=\"Fetch weather data\" timeoutMs=\"5000\"\n" +
  "                              url=\"https://api.open-meteo.com/v1/forecast\" method=\"GET\">\n" +
  "                    <params>\n" +
  "                        <param name=\"latitude\" value=\"52.52\"/>\n" +
  "                        <param name=\"longitude\" value=\"13.41\"/>\n" +
  "                        <param name=\"current_weather\" value=\"true\"/>\n" +
  "                    </params>\n" +
  "                    <headers>\n" +
  "                        <header name=\"Accept\" value=\"application/json\"/>\n" +
  "                    </headers>\n" +
  "                </http-request>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "      \"status\": 200,\n" +
  "      \"headers\": {\n" +
  "        \"content-type\": \"application/json\",\n" +
  "        \"date\": \"Wed, 13 Mar 2026 10:00:00 GMT\"\n" +
  "      },\n" +
  "      \"body\": {\n" +
  "        \"latitude\": 52.52,\n" +
  "        \"longitude\": 13.41,\n" +
  "        \"current_weather\": {\n" +
  "          \"temperature\": 12.3,\n" +
  "          \"windspeed\": 15.5,\n" +
  "          \"weathercode\": 1\n" +
  "        }\n" +
  "      },\n" +
  "      \"redirected\": false,\n" +
  "      \"url\": \"https://api.open-meteo.com/v1/forecast?latitude=52.52&longitude=13.41&current_weather=true\"\n" +
  "    }]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：POST请求创建资源 -->\n" +
  "            <call-tools>\n" +
  "                <http-request id=\"2\" explanation=\"Create new todo item\" timeoutMs=\"3000\"\n" +
  "                              url=\"https://jsonplaceholder.typicode.com/todos\" method=\"POST\">\n" +
  "                    <headers>\n" +
  "                        <header name=\"Content-Type\" value=\"application/json\"/>\n" +
  "                        <header name=\"Accept\" value=\"application/json\"/>\n" +
  "                    </headers>\n" +
  "                    <body><![CDATA[{\n" +
  "      \"title\": \"Learn MCP\",\n" +
  "      \"completed\": false,\n" +
  "      \"userId\": 1\n" +
  "    }]]></body>\n" +
  "                    <auth type=\"bearer\">\n" +
  "                        <token>YOUR_BEARER_TOKEN_HERE</token>\n" +
  "                    </auth>\n" +
  "                </http-request>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "      \"status\": 201,\n" +
  "      \"statusText\": \"Created\",\n" +
  "      \"headers\": {\n" +
  "        \"content-type\": \"application/json\",\n" +
  "        \"location\": \"/todos/201\"\n" +
  "      },\n" +
  "      \"body\": {\n" +
  "        \"id\": 201,\n" +
  "        \"title\": \"Learn MCP\",\n" +
  "        \"completed\": false,\n" +
  "        \"userId\": 1\n" +
  "      },\n" +
  "      \"redirected\": false,\n" +
  "      \"url\": \"https://jsonplaceholder.typicode.com/todos\"\n" +
  "    }]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_114
let xmlmodel_text_114 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\" name=\"jq\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <jq id=\"!int\" explanation=\"!string\" path=\"string\" inputFormat=\"string\" outputFormat=\"string\"\n" +
  "            write=\"boolean\" dryRun=\"boolean\" backup=\"boolean\">\n" +
  "            <expression>!string</expression>\n" +
  "            <data>string</data>\n" +
  "        </jq>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[\n" +
  "        Execute a jq expression against JSON data. Use this tool to query, filter, and transform JSON data using jq syntax.\n" +
  "\n" +
  "        jq expression syntax:\n" +
  "        - .foo : Access property foo\n" +
  "        - .foo.bar : Nested property access\n" +
  "        - .[] : Iterate over array/object elements\n" +
  "        - .[0] : Array index access\n" +
  "        - select(expr) : Filter elements\n" +
  "        - map(expr) : Transform elements\n" +
  "        - {key: expr} : Object construction\n" +
  "        - [expr1, expr2] : Array construction\n" +
  "        - expr | expr : Pipe (chain operations)\n" +
  "        - if expr then expr else expr end : Conditional\n" +
  "        - reduce .[] as \u{24}x (init; body) : Accumulate\n" +
  "\n" +
  "        Input sources (one of):\n" +
  "        - data : inline JSON string (read-only query, legacy behavior)\n" +
  "        - path : virtual file path; reads JSON or YAML (auto-detected from .json/.json5/.yaml/.yml suffix).\n" +
  "                 Used alone it is a read-only query; with write=\"true\" the result is written back to the file.\n" +
  "\n" +
  "        File update contract:\n" +
  "        - write=true : write the single result back to path (JSON/YAML chosen by outputFormat or path suffix)\n" +
  "        - dryRun=true : return the new document as preview without modifying the file\n" +
  "        - backup=true : copy the original file to &lt;name&gt;.bak before writing\n" +
  "        - inputFormat/outputFormat : json|yaml|auto; explicit value overrides suffix detection\n" +
  "        - The update expression must produce exactly one output; 0 or multiple outputs are rejected\n" +
  "          so an empty or concatenated document is never written. Files are replaced atomically.\n" +
  "        - v1 does not preserve comments, whitespace or key order; use patch-file when byte-level fidelity matters.\n" +
  "    ]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <jq id=\"1\" explanation=\"Get all book titles\">\n" +
  "                    <expression>.store.book[].title</expression>\n" +
  "                    <data>{\"store\":{\"book\":[{\"title\":\"Book1\"},{\"title\":\"Book2\"}]}}</data>\n" +
  "                </jq>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[Book1\n" +
  "Book2]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"2\">\n" +
  "            <call-tools>\n" +
  "                <jq id=\"2\" explanation=\"Filter books by price\">\n" +
  "                    <expression>.store.book[] | select(.price > 10) | {title: .title, price: .price}</expression>\n" +
  "                    <data>{\"store\":{\"book\":[{\"title\":\"Cheap\",\"price\":5},{\"title\":\"Expensive\",\"price\":15}]}}</data>\n" +
  "                </jq>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[{\"title\":\"Expensive\",\"price\":15}]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"3\">\n" +
  "            <!-- 示例3：从 YAML 文件读取，预览结构化更新（dryRun，不写文件） -->\n" +
  "            <call-tools>\n" +
  "                <jq id=\"3\" explanation=\"Preview adding a config entry in YAML\" path=\"/nop/config/app.yaml\" dryRun=\"true\">\n" +
  "                    <expression>.features += [\"new-feature\"]</expression>\n" +
  "                </jq>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"3\" status=\"success\">\n" +
  "                    <output><![CDATA[features:\n" +
  "- old-feature\n" +
  "- new-feature]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_115
let xmlmodel_text_115 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"list-dir\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <list-dir id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                  path=\"!full-path\" recursive=\"boolean\" maxDepth=\"int\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[列出指定目录的内容。支持：\n" +
  "- path：目录路径\n" +
  "- recursive：是否递归列出子目录内容（默认 false）\n" +
  "- maxDepth：最大递归深度（仅当 recursive=true 时有效，可选；例如 depth=1 表示只列出直接子项，depth=2 表示列出子项及其子项）\n" +
  "返回文件和目录列表，每行格式：[类型] 名称 大小（字节） 修改时间。类型为 DIR 或 FILE。适用于目录浏览、文件管理等场景。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：非递归 -->\n" +
  "            <call-tools>\n" +
  "                <list-dir id=\"1\" explanation=\"列出当前目录\" timeoutMs=\"2000\"\n" +
  "                          path=\"/etc/app\" recursive=\"false\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[\n" +
  "    [DIR]  config  4096  2025-03-12 10:00\n" +
  "    [FILE] app.conf  1024  2025-03-11 15:30\n" +
  "    [FILE] README.md  512  2025-03-10 09:15\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：递归深度为1（仅直接子项） -->\n" +
  "            <call-tools>\n" +
  "                <list-dir id=\"2\" explanation=\"递归深度1\" timeoutMs=\"5000\"\n" +
  "                          path=\"/etc/app\" recursive=\"true\" maxDepth=\"1\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[\n" +
  "    [DIR]  config  4096  2025-03-12 10:00\n" +
  "    [FILE] app.conf  1024  2025-03-11 15:30\n" +
  "    [FILE] README.md  512  2025-03-10 09:15\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"3\">\n" +
  "            <!-- 示例3：递归深度2 -->\n" +
  "            <call-tools>\n" +
  "                <list-dir id=\"3\" explanation=\"递归深度2\" timeoutMs=\"5000\"\n" +
  "                          path=\"/etc/app\" recursive=\"true\" maxDepth=\"2\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"3\" status=\"success\">\n" +
  "                    <output><![CDATA[\n" +
  "    [DIR]  /etc/app\n" +
  "    [FILE] /etc/app/app.conf  1024  2025-03-11\n" +
  "    [FILE] /etc/app/README.md  512  2025-03-10\n" +
  "    [DIR]  /etc/app/config\n" +
  "    [FILE] /etc/app/config/db.conf  2048  2025-03-12\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_116
let xmlmodel_text_116 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"move-file\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <move-file id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                   source=\"!full-path\" target=\"!full-path\" overwrite=\"boolean\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[移动或重命名文件/目录。支持：\n" +
  "- source：源路径（文件或目录）\n" +
  "- target：目标路径\n" +
  "- overwrite：是否覆盖已存在的目标（默认 false）\n" +
  "操作成功时返回确认信息。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <move-file id=\"1\" explanation=\"Rename config file\" timeoutMs=\"3000\"\n" +
  "                           source=\"/etc/app/config.ini\" target=\"/etc/app/config.backup.ini\" overwrite=\"true\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output>\n" +
  "                        <![CDATA[File moved successfully from /etc/app/config.ini to /etc/app/config.backup.ini]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_117
let xmlmodel_text_117 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"patch-file\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <patch-file id=\"!int\" explanation=\"!string\"\n" +
  "                    path=\"!full-path\" dryRun=\"boolean\">\n" +
  "            <input>!string</input>\n" +
  "        </patch-file>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[对单个文件应用简化版 unified diff 补丁。补丁内容（<input>）应以 @@ 块开始，每块格式：\n" +
  "@@ -起始行,行数 +起始行,行数 @@\n" +
  "上下文行...\n" +
  "-要删除的行\n" +
  "+要添加的行\n" +
  "...\n" +
  "支持多个 @@ 块以实现多处修改。为增强匹配鲁棒性，上下文行应尽量选择文件中唯一的内容（避免与文件其他部分重复），以便在不严格依赖行号时仍能准确定位。\n" +
  "dryRun=true 时仅预览修改效果，不实际更改文件。\n" +
  "新增文件请使用 write-file，删除文件请使用其他工具。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：一处添加（末尾附近） -->\n" +
  "            <call-tools>\n" +
  "                <patch-file id=\"1\" explanation=\"Add debug log level to config\"\n" +
  "                            path=\"/etc/app/config.ini\" dryRun=\"false\">\n" +
  "                    <input><![CDATA[@@ -1,3 +1,4 @@\n" +
  "     # 应用配置\n" +
  "     server.port=8080\n" +
  "     database.url=jdbc:mysql://localhost/db\n" +
  "    +log.level=DEBUG]]></input>\n" +
  "                </patch-file>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[Patch applied successfully, 1 line added.]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：两处修改（添加 + 修改），预览模式，使用唯一上下文行 -->\n" +
  "            <call-tools>\n" +
  "                <patch-file id=\"2\" explanation=\"Add debug level and change DB URL\"\n" +
  "                            path=\"/etc/app/config.ini\" dryRun=\"true\">\n" +
  "                    <input><![CDATA[@@ -1,3 +1,4 @@\n" +
  "     # 应用配置\n" +
  "     server.port=8080\n" +
  "     database.url=jdbc:mysql://localhost/db\n" +
  "    +log.level=DEBUG\n" +
  "    @@ -2,4 +2,4 @@\n" +
  "     server.port=8080\n" +
  "    -database.url=jdbc:mysql://localhost/db\n" +
  "    +database.url=jdbc:postgresql://localhost:5432/app\n" +
  "     log.level=INFO]]></input>\n" +
  "                </patch-file>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[ Dry run: two changes would be applied (add line after line 3, modify line 3 to use PostgreSQL).\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_118
let xmlmodel_text_118 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"read-file\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <read-file id=\"!int\" explanation=\"!string\"\n" +
  "                   path=\"!full-path\" fromLine=\"int\" toLine=\"int\" lastLines=\"int\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[读取指定文件的内容（UTF-8 编码）。支持：\n" +
  "- 按行范围读取（fromLine/toLine，包含两端）\n" +
  "- 读取最后 n 行（lastLines，优先级最高）\n" +
  "返回内容中每行前自动添加行号和冒号（如“1: 第一行内容”），便于定位与调试。\n" +
  "适用于日志分析、配置文件查看等场景。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：读取最后10行日志 -->\n" +
  "            <call-tools>\n" +
  "                <read-file id=\"1\" explanation=\"查看最近10行日志\"\n" +
  "                           path=\"/var/log/app.log\" lastLines=\"10\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output path=\"/var/log/app.log\" totalLines=\"1024\" fromLine=\"1015\" toLine=\"1024\"><![CDATA[\n" +
  "    1015: 2025-03-12 10:15:23 INFO  Service started\n" +
  "    1016: 2025-03-12 10:15:25 DEBUG Loading config...\n" +
  "    ...\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：读取配置文件前5行 -->\n" +
  "            <call-tools>\n" +
  "                <read-file id=\"2\" explanation=\"读取配置文件前5行\"\n" +
  "                           path=\"/etc/app/config.ini\" fromLine=\"1\" toLine=\"5\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output path=\"/etc/app/config.ini\" totalLines=\"42\" fromLine=\"1\" toLine=\"5\"><![CDATA[\n" +
  "    1: # 应用配置\n" +
  "    2: server.port=8080\n" +
  "    3: database.url=jdbc:mysql://localhost/db\n" +
  "    4: log.level=INFO\n" +
  "    5:\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_119
let xmlmodel_text_119 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"read-memory\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <read-memory id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                     action=\"string\" type=\"string\" key=\"string\" n=\"int\" maxTokens=\"int\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Read the current agent session's working memory.\n" +
  "\n" +
  "- action: one of `list` (default), `last`, `budgeted`, `key`\n" +
  "    - list: return all items (optionally filter by `type`)\n" +
  "    - last: return the most recent `n` items (requires `n`)\n" +
  "    - budgeted: return items selected by the Budgeted Injection algorithm — pinned items always included, non-pinned items sorted by priority descending and accumulated until `maxTokens` is reached (requires `maxTokens`)\n" +
  "    - key: return the single item matching `key`\n" +
  "- type: optional filter for action=list\n" +
  "- key: required for action=key\n" +
  "- n: required for action=last\n" +
  "- maxTokens: required for action=budgeted\n" +
  "\n" +
  "Returns a formatted listing of the matching memory items, or an honest error result when no memory store is configured (no provider wired). Empty results from a configured store are a legitimate state and return success with \"(no memory items)\".]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <read-memory id=\"1\" explanation=\"List all memory items\" action=\"list\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[Memory (list): 2 item(s).\n" +
  "- key=user-pref type=note priority=5 [pinned]\n" +
  "  content: User prefers concise answers.\n" +
  "- key=task-ctx type=task\n" +
  "  content: Current task is to refactor the ORM layer.]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"2\">\n" +
  "            <call-tools>\n" +
  "                <read-memory id=\"2\" explanation=\"Get last 3 items\" action=\"last\" n=\"3\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[Memory (last n=3): 3 item(s).\n" +
  "...]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"3\">\n" +
  "            <call-tools>\n" +
  "                <read-memory id=\"3\" explanation=\"Budgeted read\" action=\"budgeted\" maxTokens=\"500\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"3\" status=\"success\">\n" +
  "                    <output><![CDATA[Memory (budgeted maxTokens=500): 2 item(s).\n" +
  "...]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"4\">\n" +
  "            <call-tools>\n" +
  "                <read-memory id=\"4\" explanation=\"Read single key\" action=\"key\" key=\"user-pref\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"4\" status=\"success\">\n" +
  "                    <output><![CDATA[Memory (key=user-pref): 1 item(s).\n" +
  "- key=user-pref type=note priority=5 [pinned]\n" +
  "  content: User prefers concise answers.]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_120
let xmlmodel_text_120 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"read-ref\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <read-ref id=\"!int\" explanation=\"!string\"\n" +
  "                  hash=\"!string\" type=\"string\" path=\"string\" range=\"string\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Read back original content that was replaced by a `[SHORT_REF ...]` pointer\n" +
  "during context compaction. The LLM encounters a SHORT_REF marker in the\n" +
  "(compacted) message history of the form:\n" +
  "\n" +
  "    [SHORT_REF type=file path=/path/to/file range=1-100 hash=sha256:<hex>]\n" +
  "\n" +
  "and calls this tool to retrieve the original content. Read-back is\n" +
  "content-addressed: the tool verifies that the archived content's SHA-256\n" +
  "matches the `hash` argument before returning it.\n" +
  "\n" +
  "Arguments:\n" +
  "- hash (required): the `sha256:<hex>` read-back key from the SHORT_REF marker\n" +
  "- type (optional): content source category hint (file | search | grep | glob)\n" +
  "- path (optional): locating hint (file path / search dir)\n" +
  "- range (optional): range hint (e.g. line range `1-100`)\n" +
  "\n" +
  "Result:\n" +
  "- On hash match: the original archived content is returned verbatim.\n" +
  "- On hash mismatch, missing reference, or no archive available: an explicit\n" +
  "  error is returned (\"content changed / reference invalid, please re-read\").\n" +
  "  read-ref never returns empty or stale content when the reference is invalid.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：读回被引用式压缩归档的文件原文 -->\n" +
  "            <call-tools>\n" +
  "                <read-ref id=\"1\" explanation=\"读回归档的文件原文\"\n" +
  "                          hash=\"sha256:abcdef0123456789\" type=\"file\"\n" +
  "                          path=\"/etc/app/config.yaml\" range=\"1-100\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[\n" +
  "    1: server:\n" +
  "    2:   port: 8080\n" +
  "    3: database:\n" +
  "    4:   url: jdbc:mysql://localhost/db\n" +
  "    ]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：引用失效（内容已变更/会话重启）返回显式错误 -->\n" +
  "            <call-tools>\n" +
  "                <read-ref id=\"2\" explanation=\"读回一个已失效的引用\"\n" +
  "                          hash=\"sha256:0000000000000000\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"failure\">\n" +
  "                    <error><![CDATA[\n" +
  "    read-ref: reference invalid — no archived content for hash sha256:0000000000000000.\n" +
  "    The content may have been evicted, the session restarted, or the hash is incorrect.\n" +
  "    Please re-read the original source.\n" +
  "    ]]></error>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_121
let xmlmodel_text_121 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"search-engine\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <search-engine id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                       mode=\"enum:auto|keyword|hybrid|vector\" maxResults=\"int\" minScore=\"float\">\n" +
  "            <input>string</input>\n" +
  "            <filter>string</filter>\n" +
  "            <scope>\n" +
  "                <collection name=\"!string\" xdef:unique-attr=\"name\"/>*\n" +
  "            </scope>\n" +
  "        </search-engine>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[统一的搜索引擎，支持多种检索模式。所有查询都通过<input>提供自然语言文本，系统自动处理向量化等操作。\n" +
  "mode参数：\n" +
  "- auto：自动选择最佳模式（默认）\n" +
  "- keyword：纯关键词检索（BM25/全文检索）\n" +
  "- hybrid：混合检索（向量+关键词加权融合）\n" +
  "- vector：纯向量检索（语义相似度）\n" +
  "\n" +
  "filter为Lucene查询语法字符串，用于精确过滤，支持字段限定、布尔运算符、短语、范围、通配符、模糊搜索等。可通过点号访问嵌套字段，例如 `metadata.tags:pool`。\n" +
  "scope限定搜索范围，可指定一个或多个要包含的集合（collection）；若需排除特定集合，可在filter中使用如 `-collection_name:draft` 的语法。\n" +
  "返回结果为JSON格式，包含results数组，每个result包含score、source、title、snippet、metadata等字段，其中metadata可包含任意自定义属性（如tags、rating等）。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <search-engine id=\"1\" explanation=\"Search hotels with pool and spa in Paris\" timeoutMs=\"5000\"\n" +
  "                               mode=\"hybrid\" maxResults=\"5\" minScore=\"0.3\">\n" +
  "                    <input><![CDATA[luxury hotels in Paris with pool and spa]]></input>\n" +
  "                    <filter><![CDATA[category:hotel AND city:paris AND metadata.tags:pool AND metadata.tags:spa]]></filter>\n" +
  "                    <scope>\n" +
  "                        <collection name=\"hotels\"/>\n" +
  "                    </scope>\n" +
  "                </search-engine>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "      \"total\": 2,\n" +
  "      \"processTime\": 45,\n" +
  "      \"results\": [\n" +
  "        {\n" +
  "          \"score\": 0.95,\n" +
  "          \"source\": \"/hotels/paris-ritz\",\n" +
  "          \"title\": \"Ritz Paris - Luxury Hotel\",\n" +
  "          \"snippet\": \"5-star palace hotel featuring indoor pool, spa, and Michelin-starred dining...\",\n" +
  "          \"metadata\": {\n" +
  "            \"tags\": [\"pool\", \"spa\", \"luxury\", \"restaurant\"],\n" +
  "            \"rating\": 4.9\n" +
  "          }\n" +
  "        },\n" +
  "        {\n" +
  "          \"score\": 0.88,\n" +
  "          \"source\": \"/hotels/shangri-la-paris\",\n" +
  "          \"title\": \"Shangri-La Hotel Paris\",\n" +
  "          \"snippet\": \"Luxury hotel with indoor heated pool, Eiffel Tower views...\",\n" +
  "          \"metadata\": {\n" +
  "            \"tags\": [\"pool\", \"spa\", \"valet parking\", \"view\"],\n" +
  "            \"rating\": 4.8\n" +
  "          }\n" +
  "        }\n" +
  "      ]\n" +
  "    }]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_122
let xmlmodel_text_122 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"search-memory\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <search-memory id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                       query=\"!string\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Search the current agent session's working memory by keyword.\n" +
  "\n" +
  "- query: the search term (required). The in-memory store performs case-insensitive substring matching on each item's content, type, and key. Semantic / vector search is a L4-3 successor scope (IMemoryAdapter).\n" +
  "\n" +
  "Returns the matching items as a formatted listing. When the store is configured but no items match, returns a success result noting \"No matching memory items\" (this is a legitimate state, not an error). When no memory store is configured (no provider wired), returns an honest error result.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <search-memory id=\"1\" explanation=\"Find items about the user\" query=\"user\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[Memory search (query='user'): 1 match(es).\n" +
  "- key=user-pref type=note\n" +
  "  content: User prefers concise answers.]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"2\">\n" +
  "            <call-tools>\n" +
  "                <search-memory id=\"2\" explanation=\"Search with no matches\" query=\"nonexistent-term\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[Memory search (query='nonexistent-term'): 0 match(es).\n" +
  "No matching memory items.]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_123
let xmlmodel_text_123 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"send-message\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <send-message id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                      targetSessionId=\"!string\" correlationId=\"string\">\n" +
  "            <input>string</input>\n" +
  "        </send-message>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Send an asynchronous (fire-and-forget) message to a target agent session's inbox via the inter-agent messenger.\n" +
  "\n" +
  "- targetSessionId: the recipient session or agent identifier (required). The tool derives the inbox topic as `agent.{targetSessionId}.inbox`.\n" +
  "- input: the message body (text payload)\n" +
  "- correlationId: optional correlation identifier for tracing; auto-generated if not provided\n" +
  "\n" +
  "Returns a delivery confirmation noting the target topic and correlationId. If no messenger is configured (NoOp messenger), the result honestly reports that the message was not delivered.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <send-message id=\"1\" explanation=\"Notify translation agent\" timeoutMs=\"5000\"\n" +
  "                              targetSessionId=\"translator-sess-1\">\n" +
  "                    <input><![CDATA[Please translate the latest document.]]></input>\n" +
  "                </send-message>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[Message sent to topic agent.translator-sess-1.inbox (correlationId: uuid-abc-123)]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_124
let xmlmodel_text_124 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"skill\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <skill id=\"!int\" explanation=\"!string\"\n" +
  "               action=\"!string\" skillName=\"string\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[管理智能体技能。支持以下action：\n" +
  "- list：列出所有可用技能及其详情（无需skillName）\n" +
  "- load：动态加载指定技能到当前agent上下文（需skillName）\n" +
  "适用于技能发现、动态扩展能力等场景。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：列出所有可用技能 -->\n" +
  "            <call-tools>\n" +
  "                <skill id=\"1\" explanation=\"List all available skills\"\n" +
  "                       action=\"list\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[<skills>\n" +
  "      <skill name=\"web-search\">Skill: web-search</skill>\n" +
  "      <skill name=\"data-analysis\">Skill: data-analysis</skill>\n" +
  "    </skills>]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：动态加载技能到当前上下文 -->\n" +
  "            <call-tools>\n" +
  "                <skill id=\"2\" explanation=\"Load python skill to calculate data statistics\"\n" +
  "                       action=\"load\" skillName=\"python\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[Skill 'python' loaded successfully.]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_125
let xmlmodel_text_125 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"update-todos\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <update-todos id=\"!int\" explanation=\"!string\">\n" +
  "            <todos xdef:body-type=\"list\">\n" +
  "                <todo content=\"!string\" status=\"!enum:pending|in_progress|completed\"/>\n" +
  "            </todos>\n" +
  "        </update-todos>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[管理任务待办列表，用于跟踪多步骤任务的执行进度。每次调用传入完整列表，服务端替换式更新。可与其他工具在同次调用中并行执行。\n" +
  "\n" +
  "**何时使用**：\n" +
  "- 复杂的多步骤任务（3步以上）\n" +
  "- 用户明确要求使用 todo list 或提供多个任务\n" +
  "- 接收到新指令时，创建任务列表\n" +
  "- 开始一项任务时，标记为 in_progress\n" +
  "- 完成一项任务时，标记为 completed，并添加执行中发现的后续任务\n" +
  "\n" +
  "**何时不使用**：\n" +
  "- 单一简单的任务（3步以内）\n" +
  "- 纯对话或信息性任务\n" +
  "\n" +
  "**状态说明**：\n" +
  "- pending: 待处理\n" +
  "- in_progress: 正在执行（整个列表中恰好一个）\n" +
  "- completed: 已完成\n" +
  "- 不再需要的任务直接从列表中移除，无需标记\n" +
  "\n" +
  "**核心原则**：\n" +
  "1. 同时只能有一个任务处于 in_progress\n" +
  "2. completed 仅在实际完成并验证后标记，不能基于意图提前标记\n" +
  "3. 被阻塞时保持 in_progress，并新增一条 todo 描述阻塞原因\n" +
  "4. 列表顺序即优先级：靠前的项先执行\n" +
  "5. 用户提供的原始命令保持原样\n" +
  "\n" +
  "**与 Plan 的关系**：\n" +
  "- Plan 定义\"做什么\"（战略层，步骤、依赖、完成条件）\n" +
  "- Todo 跟踪\"当前在做什么\"（战术层，实时进度）\n" +
  "- Todo 是 Plan 的轻量级补充，两者独立维护]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <update-todos id=\"1\" explanation=\"开始用户注册功能开发，共4步\" >\n" +
  "                    <todos>\n" +
  "                        <todo content=\"实现表单校验\" status=\"in_progress\"/>\n" +
  "                        <todo content=\"创建注册API端点\" status=\"pending\"/>\n" +
  "                        <todo content=\"添加邮件验证流程\" status=\"pending\"/>\n" +
  "                        <todo content=\"编写集成测试\" status=\"pending\"/>\n" +
  "                    </todos>\n" +
  "                </update-todos>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[Updated todo list: 1 in_progress, 3 pending]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <call-tools>\n" +
  "                <update-todos id=\"2\" explanation=\"表单校验已完成，开始API端点开发\" >\n" +
  "                    <todos>\n" +
  "                        <todo content=\"实现表单校验\" status=\"completed\"/>\n" +
  "                        <todo content=\"创建注册API端点\" status=\"in_progress\"/>\n" +
  "                        <todo content=\"添加邮件验证流程\" status=\"pending\"/>\n" +
  "                        <todo content=\"编写集成测试\" status=\"pending\"/>\n" +
  "                    </todos>\n" +
  "                </update-todos>\n" +
  "                <bash id=\"3\" explanation=\"创建API路由文件\" timeoutMs=\"5000\">\n" +
  "                    <command><![CDATA[cat src/routes/api.ts]]></command>\n" +
  "                </bash>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[Updated todo list: 1 completed, 1 in_progress, 2 pending]]></output>\n" +
  "                </tool-result>\n" +
  "                <tool-result id=\"3\" status=\"success\" exitCode=\"0\">\n" +
  "                    <output><![CDATA[export async function POST(req: Request) { ... }]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"3\">\n" +
  "            <call-tools>\n" +
  "                <update-todos id=\"4\" explanation=\"所有任务已完成\" >\n" +
  "                    <todos>\n" +
  "                        <todo content=\"实现表单校验\" status=\"completed\"/>\n" +
  "                        <todo content=\"创建注册API端点\" status=\"completed\"/>\n" +
  "                        <todo content=\"编写集成测试\" status=\"completed\"/>\n" +
  "                    </todos>\n" +
  "                </update-todos>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"4\" status=\"success\">\n" +
  "                    <output><![CDATA[All 3 items completed]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"4\">\n" +
  "            <call-tools>\n" +
  "                <update-todos id=\"5\" explanation=\"API端点开发中遇到数据库连接问题，记录阻塞\" >\n" +
  "                    <todos>\n" +
  "                        <todo content=\"实现表单校验\" status=\"completed\"/>\n" +
  "                        <todo content=\"创建注册API端点\" status=\"in_progress\"/>\n" +
  "                        <todo content=\"修复数据库连接配置（阻塞API端点测试）\" status=\"pending\"/>\n" +
  "                        <todo content=\"添加邮件验证流程\" status=\"pending\"/>\n" +
  "                        <todo content=\"编写集成测试\" status=\"pending\"/>\n" +
  "                    </todos>\n" +
  "                </update-todos>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"5\" status=\"success\">\n" +
  "                    <output><![CDATA[Updated todo list: 1 completed, 1 in_progress, 3 pending]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_126
let xmlmodel_text_126 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"write-file\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <write-file id=\"!int\" explanation=\"!string\"\n" +
  "                    path=\"!full-path\" append=\"boolean\">\n" +
  "            <input>!string</input>\n" +
  "        </write-file>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[写入内容到指定文件（UTF-8 编码）。支持：\n" +
  "- 覆盖写入（append=false，默认）\n" +
  "- 追加写入（append=true）\n" +
  "如果文件所在目录不存在，会自动创建。\n" +
  "文件内容通过 <input> 子元素传递，支持包含换行符等特殊字符。适用于生成配置文件、保存日志等场景。]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <!-- 示例1：覆盖写入新文件 -->\n" +
  "            <call-tools>\n" +
  "                <write-file id=\"1\" explanation=\"写入配置文件\"\n" +
  "                            path=\"/etc/app/config.ini\" append=\"false\">\n" +
  "                    <input><![CDATA[# 应用配置\n" +
  "    server.port=8080\n" +
  "    ]]></input>\n" +
  "                </write-file>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[文件已写入，大小 42 字节]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "\n" +
  "        <example index=\"2\">\n" +
  "            <!-- 示例2：追加写入日志 -->\n" +
  "            <call-tools>\n" +
  "                <write-file id=\"2\" explanation=\"追加日志\"\n" +
  "                            path=\"/var/log/app.log\" append=\"true\">\n" +
  "                    <input><![CDATA[2025-03-12 INFO 操作完成]]></input>\n" +
  "                </write-file>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[内容已追加，当前文件总行数 128]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xmlmodel_text_127
let xmlmodel_text_127 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"write-memory\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <write-memory id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                      action=\"string\" key=\"string\" type=\"string\"\n" +
  "                      priority=\"int\" pinned=\"boolean\">\n" +
  "            <content>string</content>\n" +
  "        </write-memory>\n" +
  "    </schema>\n" +
  "\n" +
  "    <description><![CDATA[Write / update / remove items in the current agent session's working memory.\n" +
  "\n" +
  "- action: one of `add` (default), `update`, `remove`, `clear`\n" +
  "    - add: insert a new item (requires `content`; optional `key` / `type` / `priority` / `pinned`)\n" +
  "    - update: overwrite the item at `key` (requires `key`; optional `content` / `type` / `priority` / `pinned`)\n" +
  "    - remove: delete the item at `key` (requires `key`)\n" +
  "    - clear: remove all items (no args)\n" +
  "- key: identifier for the item; auto-generated when omitted on `add`\n" +
  "- type: optional category label (e.g. note, fact, task)\n" +
  "- priority: integer importance score (higher = more important; used by budgeted read), default 0\n" +
  "- pinned: boolean — when true the item is always included by budgeted read regardless of token budget, default false\n" +
  "- content: the memory payload text (the item's stored content)\n" +
  "\n" +
  "Returns a confirmation summary noting the operation performed and the remaining item count, or an honest error result when no memory store is configured (no provider wired).]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <write-memory id=\"1\" explanation=\"Persist user preference\" action=\"add\"\n" +
  "                              key=\"user-pref\" type=\"note\" priority=\"5\" pinned=\"true\">\n" +
  "                    <content><![CDATA[User prefers concise answers.]]></content>\n" +
  "                </write-memory>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[Added memory item (key=user-pref). Total items in store: 1]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"2\">\n" +
  "            <call-tools>\n" +
  "                <write-memory id=\"2\" explanation=\"Update an existing item\" action=\"update\"\n" +
  "                              key=\"user-pref\" priority=\"10\">\n" +
  "                    <content><![CDATA[User prefers concise answers and concrete examples.]]></content>\n" +
  "                </write-memory>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"2\" status=\"success\">\n" +
  "                    <output><![CDATA[Updated memory item (key=user-pref). Total items in store: 1]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"3\">\n" +
  "            <call-tools>\n" +
  "                <write-memory id=\"3\" explanation=\"Delete an item\" action=\"remove\" key=\"user-pref\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"3\" status=\"success\">\n" +
  "                    <output><![CDATA[Removed memory item (key=user-pref). Remaining items in store: 0]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "        <example index=\"4\">\n" +
  "            <call-tools>\n" +
  "                <write-memory id=\"4\" explanation=\"Clear all memory\" action=\"clear\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"4\" status=\"success\">\n" +
  "                    <output><![CDATA[Cleared all memory items. Remaining items in store: 0]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_128
let xmlmodel_text_128 : String = "<schema x:schema=\"/nop/schema/schema/schema.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <props>\n" +
  "        <prop name=\"name\">\n" +
  "            <schema type=\"String\"/>\n" +
  "        </prop>\n" +
  "\n" +
  "        <prop name=\"rows\" graphql:type=\"[NopAuthUser]\" />\n" +
  "\n" +
  "        <prop name=\"rows2\">\n" +
  "            <schema>\n" +
  "                <item bizObjName=\"NopAuthUser\" />\n" +
  "            </schema>\n" +
  "        </prop>\n" +
  "    </props>\n" +
  "</schema>"

///|
///文本常量 xmlmodel_text_129
let xmlmodel_text_129 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<batch x:schema=\"/nop/schema/task/batch.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\"\n" +
  "       taskName=\"cra412.dispatch.metrics\" batchSize=\"10\" concurrency=\"1\" retryOneByOne=\"true\">\n" +
  "\n" +
  "    <loader>\n" +
  "        <provider><![CDATA[\n" +
  "            import io.nop.batch.dsl.TestCraR412DispatchMetricsE2E;\n" +
  "            // 仅首 chunk 返回数据，其后空页终止（固定列表会无限循环）\n" +
  "            if (TestCraR412DispatchMetricsE2E.served.compareAndSet(false, true)) {\n" +
  "                return [1, 2, 3];\n" +
  "            }\n" +
  "            return [];\n" +
  "        ]]></provider>\n" +
  "        <dispatcher fetchThreadCount=\"1\" loadBatchSize=\"10\"/>\n" +
  "    </loader>\n" +
  "\n" +
  "    <processor name=\"p\">\n" +
  "        <source><![CDATA[\n" +
  "            import io.nop.batch.dsl.TestCraR412DispatchMetricsE2E;\n" +
  "            // 首次处理首个 item 必败 → 制造一次重试（C8-007 要求重试计数 > 0）\n" +
  "            TestCraR412DispatchMetricsE2E.maybeFail();\n" +
  "            consume(item);\n" +
  "        ]]></source>\n" +
  "    </processor>\n" +
  "\n" +
  "    <consumer name=\"all\">\n" +
  "        <source><![CDATA[\n" +
  "            import io.nop.batch.dsl.TestCraR412DispatchMetricsE2E;\n" +
  "            items.forEach(item => TestCraR412DispatchMetricsE2E.consumed.add(item));\n" +
  "        ]]></source>\n" +
  "    </consumer>\n" +
  "\n" +
  "    <retryPolicy maxRetryCount=\"2\" retryDelay=\"1\"/>\n" +
  "</batch>\n" +
  ""

///|
///文本常量 xmlmodel_text_130
let xmlmodel_text_130 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<batch x:schema=\"/nop/schema/task/batch.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\"\n" +
  "       taskName=\"processor-order-test\" concurrency=\"1\" batchSize=\"10\">\n" +
  "\n" +
  "    <loader>\n" +
  "        <source><![CDATA[\n" +
  "            import io.nop.batch.dsl.TestProcessorOrderCollector;\n" +
  "            // 仅首 chunk 返回数据，其后空页终止 chunk 循环（固定列表会导致无限循环）\n" +
  "            if (TestProcessorOrderCollector.items().isEmpty()) {\n" +
  "                return ['x'];\n" +
  "            }\n" +
  "            return [];\n" +
  "        ]]></source>\n" +
  "    </loader>\n" +
  "\n" +
  "    <!-- 声明序故意与 order 序相反：order=2 声明在前 -->\n" +
  "    <processor name=\"secondByOrder\" order=\"2\">\n" +
  "        <source><![CDATA[\n" +
  "            import io.nop.batch.dsl.TestProcessorOrderCollector;\n" +
  "            TestProcessorOrderCollector.add(\"p2:\" + item);\n" +
  "            consume(item);\n" +
  "        ]]></source>\n" +
  "    </processor>\n" +
  "\n" +
  "    <processor name=\"firstByOrder\" order=\"1\">\n" +
  "        <source><![CDATA[\n" +
  "            import io.nop.batch.dsl.TestProcessorOrderCollector;\n" +
  "            TestProcessorOrderCollector.add(\"p1:\" + item);\n" +
  "            consume(item);\n" +
  "        ]]></source>\n" +
  "    </processor>\n" +
  "\n" +
  "    <consumer name=\"write\">\n" +
  "        <source><![CDATA[\n" +
  "            import io.nop.batch.dsl.TestProcessorOrderCollector;\n" +
  "            items.forEach(item => TestProcessorOrderCollector.add(\"consumed:\" + item));\n" +
  "        ]]></source>\n" +
  "    </consumer>\n" +
  "</batch>\n" +
  ""

///|
///文本常量 xmlmodel_text_131
let xmlmodel_text_131 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body>\n" +
  "        <fields>\n" +
  "            <field name=\"name\" type=\"String\" length=\"10\" codec=\"FLS\"/>\n" +
  "            <field name=\"product\" type=\"String\" length=\"5\" codec=\"FLS\"/>\n" +
  "            <field name=\"price\" type=\"double\" codec=\"f8be\"/>\n" +
  "            <field name=\"quantity\" type=\"int\" codec=\"s4be\"/>\n" +
  "        </fields>\n" +
  "    </body>\n" +
  "</file>"

///|
///文本常量 xmlmodel_text_132
let xmlmodel_text_132 : String = "<batch taskName=\"test.loadData\" batchSize=\"100\"\n" +
  "       x:schema=\"/nop/schema/task/batch.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:batch=\"batch\" xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "\n" +
  "    <loader>\n" +
  "        <provider>\n" +
  "            <batch:ImportFromExcelLoader impModelPath=\"test.imp.xml\" filePath=\"test.xlsx\" resultVar=\"data\"\n" +
  "                                         xpl:lib=\"/nop/batch/xlib/batch.xlib\"/>\n" +
  "        </provider>\n" +
  "    </loader>\n" +
  "\n" +
  "    <consumer name=\"all\">\n" +
  "        <source>\n" +
  "            logInfo(\"items={}\",items);\n" +
  "        </source>\n" +
  "    </consumer>\n" +
  "\n" +
  "</batch>"

///|
///文本常量 xmlmodel_text_133
let xmlmodel_text_133 : String = "<batch taskName=\"test.simple\" batchSize=\"10\"\n" +
  "       x:schema=\"/nop/schema/task/batch.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <loader>\n" +
  "        <provider>\n" +
  "            return [1,2,3,4,5];\n" +
  "        </provider>\n" +
  "    </loader>\n" +
  "\n" +
  "    <consumer name=\"all\">\n" +
  "        <source>\n" +
  "            logInfo(\"items={}\",items);\n" +
  "        </source>\n" +
  "    </consumer>\n" +
  "\n" +
  "</batch>\n" +
  ""

///|
///文本常量 xmlmodel_text_134
let xmlmodel_text_134 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "\n" +
  "    <normalizeFieldsExpr>\n" +
  "        const list = [];\n" +
  "        rootRecord['data'].forEach((k,v) => {\n" +
  "        list.push({name:k,list:v})\n" +
  "        })\n" +
  "\n" +
  "        record.data = list;\n" +
  "    </normalizeFieldsExpr>\n" +
  "\n" +
  "\n" +
  "    <sheets>\n" +
  "\n" +
  "        <sheet name=\"数据\" field=\"data\" list=\"true\" namePattern=\".*\" multipleAsMap=\"true\" multiple=\"true\"\n" +
  "               noSeqCol=\"true\" headerRowCount=\"2\">\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"品牌\">\n" +
  "\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"单价\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"double\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"产地\" mandatory=\"true\">\n" +
  "\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"dynamicProp\" virtual=\"true\">\n" +
  "                    <valueExpr>\n" +
  "                        let map = record.makeMap('属性')\n" +
  "                        map[fieldLabel] = value;\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "            <!-- 动态列全部映射到dynamicProp字段去处理。\n" +
  "             dynamicProp字段是一个虚拟字段，它执行valueExpr来实现数据结构变换\n" +
  "             -->\n" +
  "            <fieldDecider>\n" +
  "                'dynamicProp'\n" +
  "            </fieldDecider>\n" +
  "        </sheet>\n" +
  "\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_135
let xmlmodel_text_135 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"/nop/excel/imp/dict-support.imp.xml\"\n" +
  "     resultType=\"io.nop.batch.gen.model.BatchGenModel\"\n" +
  "     templatePath=\"template.record-file.xlsx\" xdef=\"/nop/schema/record/record-file.xdef\" defaultStripText=\"true\">\n" +
  "\n" +
  "    <normalizeFieldsExpr><![CDATA[\n" +
  "        const subCaseMap = {}\n" +
  "\n" +
  "        function normalizeCase(subCase){\n" +
  "           subCase.subCases?.map(caseItem=>{\n" +
  "              caseItem.subCases = caseItem.subCases?.map(caseName=>{\n" +
  "                 return \u{24}.notNull(subCaseMap[caseName],\"invalid caseName:\"+caseName);\n" +
  "              });\n" +
  "           });\n" +
  "        }\n" +
  "\n" +
  "        rootRecord.subCaseMap?.forEach(subCase=>{\n" +
  "          subCaseMap[subCase.name] = subCase;\n" +
  "        });\n" +
  "\n" +
  "        rootRecord.subCaseMap?.forEach(normalizeCase);\n" +
  "\n" +
  "        rootRecord.removeProp('subCaseMap');\n" +
  "\n" +
  "        normalizeCase(rootRecord);\n" +
  "\n" +
  "    ]]></normalizeFieldsExpr>\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"目录\" ignore=\"true\"/>\n" +
  "\n" +
  "        <sheet name=\"生成模型\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"sequential\" displayName=\"是否串行\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beanType\" displayName=\"消息类型\">\n" +
  "                    <schema stdDomain=\"generic-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"template\" displayName=\"数据模板\">\n" +
  "                    <schema stdDomain=\"json\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"outputVars\" displayName=\"输出变量\">\n" +
  "                    <schema stdDomain=\"json\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"subCases\" displayName=\"子用例列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"名称\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"sequential\" displayName=\"是否串行\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"beanType\" displayName=\"消息类型\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"template\" displayName=\"数据模板\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"outputVars\" displayName=\"输出变量\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"weight\" displayName=\"权重\">\n" +
  "                            <schema stdDomain=\"double\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"inheritParent\" displayName=\"继承父模板\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"subCases\" displayName=\"子用例\">\n" +
  "                            <schema stdDomain=\"csv-list\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"子用例模型\" namePattern=\".*\" field=\"subCaseMap\" multiple=\"true\" keyProp=\"name\"\n" +
  "               x:prototype=\"生成模型\">\n" +
  "\n" +
  "            <fields>\n" +
  "\n" +
  "                <field name=\"weight\" displayName=\"权重\">\n" +
  "                    <schema stdDomain=\"double\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"inheritParent\" displayName=\"继承父模板\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>\n" +
  ""

///|
///文本常量 xmlmodel_text_136
let xmlmodel_text_136 : String = "<!-- C7-011（plan 2516 裁定⑧）：补 saveState + taskKeyExpr 接线，使 (taskName,taskKey) 唯一键与启动闸门\n" +
  "     （含裁定① stale 接管）结构性覆盖 sys-event 触发链；固定常量 taskKey = 全部署单活跃键。\n" +
  "     allowStartIfComplete=true：cron 周期重复触发的已完成任务允许重入（否则首轮 COMPLETED 后永久拒启），\n" +
  "     并发重叠仍由启动闸门行级条件 UPDATE 裁决。 -->\n" +
  "<batch taskName=\"sys-event.non-broadcast-consumer\"\n" +
  "       batchSize=\"100\"\n" +
  "       saveState=\"true\"\n" +
  "       allowStartIfComplete=\"true\"\n" +
  "       transactionScope=\"process\"\n" +
  "       x:schema=\"/nop/schema/task/batch.xdef\"\n" +
  "       xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:c=\"c\">\n" +
  "\n" +
  "    <taskKeyExpr><![CDATA['non-broadcast']]></taskKeyExpr>\n" +
  "\n" +
  "    <loader>\n" +
  "        <orm-reader entityName=\"io.nop.sys.dao.entity.NopSysEvent\" partitionIndexField=\"partitionIndex\">\n" +
  "            <query>\n" +
  "                <filter>\n" +
  "                    <c:script>\n" +
  "                        import io.nop.sys.dao.NopSysDaoConstants;\n" +
  "                        const messageService = inject('nopSysDaoMessageService');\n" +
  "                        const endTime = messageService.getEstimatedNow();\n" +
  "                    </c:script>\n" +
  "                    <and>\n" +
  "                        <in name=\"eventTopic\" value=\"\u{24}{messageService.getNonBroadcastTopics()}\"/>\n" +
  "                        <or>\n" +
  "                            <and>\n" +
  "                                <eq name=\"eventStatus\" value=\"\u{24}{NopSysDaoConstants.SYS_EVENT_STATUS_WAITING}\"/>\n" +
  "                                <le name=\"scheduleTime\" value=\"\u{24}{endTime}\"/>\n" +
  "                            </and>\n" +
  "                            <and>\n" +
  "                                <eq name=\"eventStatus\" value=\"\u{24}{NopSysDaoConstants.SYS_EVENT_STATUS_CLAIMED}\"/>\n" +
  "                                <le name=\"leaseExpireTime\" value=\"\u{24}{endTime}\"/>\n" +
  "                            </and>\n" +
  "                        </or>\n" +
  "                    </and>\n" +
  "                </filter>\n" +
  "            </query>\n" +
  "        </orm-reader>\n" +
  "\n" +
  "        <afterLoad><![CDATA[\n" +
  "            if (!items || items.isEmpty()) return;\n" +
  "            const svc = inject('nopSysDaoMessageService');\n" +
  "            const claimed = svc.claimNonBroadcastEvents(items);\n" +
  "            items.clear();\n" +
  "            items.addAll(claimed);\n" +
  "        ]]></afterLoad>\n" +
  "    </loader>\n" +
  "\n" +
  "    <processor name=\"process\">\n" +
  "        <source><![CDATA[\n" +
  "            const svc = inject('nopSysDaoMessageService');\n" +
  "            svc.processClaimedNonBroadcastEvent(item);\n" +
  "        ]]></source>\n" +
  "    </processor>\n" +
  "</batch>\n" +
  ""

///|
///文本常量 xmlmodel_text_137
let xmlmodel_text_137 : String = "<hazelcast xsi:schemaLocation=\"http://www.hazelcast.com/schema/config\n" +
  "   http://www.hazelcast.com/schema/config/hazelcast-config-4.0.xsd\"\n" +
  "           xmlns=\"http://www.hazelcast.com/schema/config\"\n" +
  "           xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\">\n" +
  "    <network>\n" +
  "        <join>\n" +
  "            <multicast enabled=\"true\"/>\n" +
  "<!--            <tcp-ip enabled=\"true\">-->\n" +
  "<!--                <member>192.168.1.1</member>-->\n" +
  "<!--                <member>192.168.1.2</member>-->\n" +
  "<!--                <member>192.168.1.3</member>-->\n" +
  "<!--            </tcp-ip>-->\n" +
  "        </join>\n" +
  "    </network>\n" +
  "    <partition-group enabled=\"true\" group-type=\"ZONE_AWARE\"/>\n" +
  "    <map name=\"default\">\n" +
  "        <backup-count>2</backup-count>\n" +
  "        <async-backup-count>1</async-backup-count>\n" +
  "    </map>\n" +
  "\n" +
  "    <map name=\"exampleMap\">\n" +
  "        <time-to-live-seconds>10</time-to-live-seconds>\n" +
  "        <near-cache>\n" +
  "            <time-to-live-seconds>1</time-to-live-seconds>\n" +
  "        </near-cache>\n" +
  "    </map>\n" +
  "\n" +
  "    <properties>\n" +
  "        <property name=\"hazelcast.health.monitoring.level\">SILENT</property>\n" +
  "        <property name=\"hazelcast.health.monitoring.delay.seconds\">30</property>\n" +
  "    </properties>\n" +
  "\n" +
  "    <member-attributes>\n" +
  "        <attribute name=\"hazelcast.partition.group.zone\">zone1</attribute>\n" +
  "    </member-attributes>\n" +
  "</hazelcast>"

///|
///文本常量 xmlmodel_text_138
let xmlmodel_text_138 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                x:extends=\"super\"\n" +
  "                name=\"test-fixture\">\n" +
  "    <!-- Delta 覆盖：_delta/default 同路径资源经 x:extends=super 与基线合并，\n" +
  "         覆盖 propertyMappings 规则族（name 语言改 kotlin、accessor 收敛为 1 条）。 -->\n" +
  "    <propertyMappings>\n" +
  "        <propertyMapping id=\"fixture-bean\" language=\"kotlin\">\n" +
  "            <accessors>\n" +
  "                <accessor pattern=\"get{name}\" propStyle=\"kotlin-language\" kind=\"read\"/>\n" +
  "            </accessors>\n" +
  "            <excludes/>\n" +
  "        </propertyMapping>\n" +
  "    </propertyMappings>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_139
let xmlmodel_text_139 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                x:extends=\"super\"\n" +
  "                name=\"usage-fixture\">\n" +
  "    <!-- Delta 覆盖：usagePolicies 规则族按 key（fileGlob / glob / pattern / role / call）合并，\n" +
  "         同 key 覆盖、新 key 追加。 -->\n" +
  "    <usagePolicies>\n" +
  "        <usagePolicy id=\"fixture-usage\">\n" +
  "            <channels>\n" +
  "                <!-- 同 fileGlob 覆盖：view.xml 从 FRONTEND 改为 BACKEND -->\n" +
  "                <channel fileGlob=\"**/*.view.xml\" name=\"BACKEND\"/>\n" +
  "                <!-- 新 fileGlob 追加 -->\n" +
  "                <channel fileGlob=\"**/*.xpl\" name=\"BACKEND\"/>\n" +
  "            </channels>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_140
let xmlmodel_text_140 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!-- 结构非法：propertyMapping 缺 id —— 必须加载失败（fail-closed） -->\n" +
  "    <propertyMappings>\n" +
  "        <propertyMapping language=\"java\">\n" +
  "            <accessors>\n" +
  "                <accessor pattern=\"get{name}\" kind=\"read\"/>\n" +
  "            </accessors>\n" +
  "        </propertyMapping>\n" +
  "    </propertyMappings>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_141
let xmlmodel_text_141 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!-- 结构非法：channel.name 越值域（仅 FRONTEND|BACKEND） —— 必须加载失败（fail-closed） -->\n" +
  "    <usagePolicies>\n" +
  "        <usagePolicy id=\"broken-usage\">\n" +
  "            <channels>\n" +
  "                <channel fileGlob='**/*.x' name='LEFT'/>\n" +
  "            </channels>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_142
let xmlmodel_text_142 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!-- 结构非法：readDegree.degree 越值域（仅 REFERENCE|VALUE|DECISION） —— 必须加载失败（fail-closed） -->\n" +
  "    <usagePolicies>\n" +
  "        <usagePolicy id=\"broken-usage\">\n" +
  "            <readDegrees>\n" +
  "                <readDegree call='a.B#c' degree='QUANTUM'/>\n" +
  "            </readDegrees>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_143
let xmlmodel_text_143 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!-- 结构非法：observationExclude.role 越值域（仅 TEST|OBSERVABILITY） —— 必须加载失败（fail-closed） -->\n" +
  "    <usagePolicies>\n" +
  "        <usagePolicy id=\"broken-usage\">\n" +
  "            <observationExcludes>\n" +
  "                <observationExclude id='bad' role='LOG' call='x.y#z'/>\n" +
  "            </observationExcludes>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_144
let xmlmodel_text_144 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!-- 结构非法：observationExclude 既无 fileGlob 也无 call —— 必须加载失败（fail-closed） -->\n" +
  "    <usagePolicies>\n" +
  "        <usagePolicy id=\"broken-usage\">\n" +
  "            <observationExcludes>\n" +
  "                <observationExclude id='bad' role='TEST'/>\n" +
  "            </observationExcludes>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_145
let xmlmodel_text_145 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                name=\"test-fixture\">\n" +
  "    <propertyMappings>\n" +
  "        <propertyMapping id=\"fixture-bean\" language=\"java\">\n" +
  "            <accessors>\n" +
  "                <accessor pattern=\"get{name}\" propStyle=\"camelLower\" kind=\"read\"/>\n" +
  "                <accessor pattern=\"set{name}\" propStyle=\"camelLower\" kind=\"write\"/>\n" +
  "                <accessor pattern=\"is{name}\" propStyle=\"camelLower\" kind=\"read\" appliesTo=\"boolean\"/>\n" +
  "            </accessors>\n" +
  "            <excludes>\n" +
  "                <exclude pattern=\"getId\" owner=\"io.nop.dao.api.IOrmEntity\"/>\n" +
  "            </excludes>\n" +
  "        </propertyMapping>\n" +
  "    </propertyMappings>\n" +
  "\n" +
  "    <stringPropPaths>\n" +
  "        <stringPropPath id=\"fixture-prop-usage\">\n" +
  "            <contexts>\n" +
  "                <context fileGlob=\"**/*.xmeta\" role=\"schema-prop-ref\"/>\n" +
  "                <context call=\"io.nop.core.reflect.BeanTool#getComplexProperty\" argIndex=\"0\" role=\"prop-path\"/>\n" +
  "            </contexts>\n" +
  "        </stringPropPath>\n" +
  "    </stringPropPaths>\n" +
  "\n" +
  "    <classFolds>\n" +
  "        <classFold id=\"fixture-gen-split\" subclassPattern=\"{base}\" baseNamePattern=\"_{base}\">\n" +
  "            <guard baseInGenDir=\"true\" sourceModelExists=\"true\"/>\n" +
  "            <fold generatedMembers=\"redirect-to-base\"/>\n" +
  "            <ownerModel glob=\"**/model/*.orm.xml\" linkBy=\"entityName\"/>\n" +
  "            <visibility generatedClass=\"implementation-detail\"/>\n" +
  "        </classFold>\n" +
  "    </classFolds>\n" +
  "\n" +
  "    <refactorPolicies>\n" +
  "        <refactorPolicy id=\"fixture-refactor\">\n" +
  "            <renames>\n" +
  "                <rename target=\"property\" propagate=\"accessors,ownerModelColumn,stringPropPaths\"/>\n" +
  "            </renames>\n" +
  "            <forbiddenEdits>\n" +
  "                <forbiddenEdit pathGlob=\"**/_gen/**,_*.java\" action=\"redirect-to-model\" hint=\"regenerate\"/>\n" +
  "            </forbiddenEdits>\n" +
  "        </refactorPolicy>\n" +
  "    </refactorPolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_146
let xmlmodel_text_146 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                name=\"test-fixture\">\n" +
  "    <propertyMappings>\n" +
  "        <propertyMapping id=\"fixture-bean\" language=\"java\">\n" +
  "            <accessors>\n" +
  "                <accessor pattern=\"get{name}\" propStyle=\"camelLower\" kind=\"read\"/>\n" +
  "                <accessor pattern=\"set{name}\" propStyle=\"camelLower\" kind=\"write\"/>\n" +
  "                <accessor pattern=\"is{name}\" propStyle=\"camelLower\" kind=\"read\" appliesTo=\"boolean\"/>\n" +
  "            </accessors>\n" +
  "            <excludes>\n" +
  "                <exclude pattern=\"getId\" owner=\"io.nop.dao.api.IOrmEntity\"/>\n" +
  "            </excludes>\n" +
  "        </propertyMapping>\n" +
  "    </propertyMappings>\n" +
  "\n" +
  "    <stringPropPaths>\n" +
  "        <stringPropPath id=\"fixture-prop-usage\">\n" +
  "            <contexts>\n" +
  "                <context fileGlob=\"**/*.xmeta\" role=\"schema-prop-ref\"/>\n" +
  "                <context call=\"io.nop.core.reflect.BeanTool#getComplexProperty\" argIndex=\"0\" role=\"prop-path\"/>\n" +
  "            </contexts>\n" +
  "        </stringPropPath>\n" +
  "    </stringPropPaths>\n" +
  "\n" +
  "    <classFolds>\n" +
  "        <classFold id=\"fixture-gen-split\" subclassPattern=\"{base}\" baseNamePattern=\"_{base}\">\n" +
  "            <guard baseInGenDir=\"true\" sourceModelExists=\"true\"/>\n" +
  "            <fold generatedMembers=\"redirect-to-base\"/>\n" +
  "            <ownerModel glob=\"**/model/*.orm.xml\" linkBy=\"entityName\"/>\n" +
  "            <visibility generatedClass=\"implementation-detail\"/>\n" +
  "        </classFold>\n" +
  "    </classFolds>\n" +
  "\n" +
  "    <refactorPolicies>\n" +
  "        <refactorPolicy id=\"fixture-refactor\">\n" +
  "            <renames>\n" +
  "                <rename target=\"property\" propagate=\"accessors,ownerModelColumn,stringPropPaths\"/>\n" +
  "            </renames>\n" +
  "            <forbiddenEdits>\n" +
  "                <forbiddenEdit pathGlob=\"**/_gen/**,_*.java\" action=\"redirect-to-model\" hint=\"regenerate\"/>\n" +
  "            </forbiddenEdits>\n" +
  "        </refactorPolicy>\n" +
  "    </refactorPolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_147
let xmlmodel_text_147 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                name=\"usage-base-fixture\">\n" +
  "    <!-- Plan 45 Phase 1 fixture: usagePolicies 规则族装载证明 -->\n" +
  "    <usagePolicies>\n" +
  "        <usagePolicy id=\"fixture-usage\">\n" +
  "            <channels>\n" +
  "                <channel fileGlob=\"**/*.view.xml\" name=\"FRONTEND\"/>\n" +
  "                <channel fileGlob=\"**/*.java\" name=\"BACKEND\"/>\n" +
  "            </channels>\n" +
  "            <generatedGlobs>\n" +
  "                <generatedGlob glob=\"**/_gen/**\"/>\n" +
  "                <generatedGlob glob=\"**/_*\"/>\n" +
  "            </generatedGlobs>\n" +
  "            <standardActions>\n" +
  "                <standardAction pattern=\"__findPage\" matchBases=\"true\"/>\n" +
  "                <standardAction pattern=\"customAction\" matchBases=\"false\"/>\n" +
  "            </standardActions>\n" +
  "            <observationExcludes>\n" +
  "                <observationExclude id=\"log-calls\" role=\"OBSERVABILITY\" call=\"org.slf4j.Logger*\"/>\n" +
  "                <observationExclude id=\"test-sources\" role=\"TEST\" fileGlob=\"**/src/test/**/*.java\"/>\n" +
  "            </observationExcludes>\n" +
  "            <readDegrees>\n" +
  "                <readDegree call=\"io.nop.api.core.config.AppConfig#var\" degree=\"VALUE\"/>\n" +
  "                <readDegree call=\"java.util.Objects#isNull\" degree=\"DECISION\"/>\n" +
  "            </readDegrees>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_148
let xmlmodel_text_148 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                name=\"usage-fixture\">\n" +
  "    <!-- Plan 45 Phase 1 fixture: usagePolicies 规则族装载证明 -->\n" +
  "    <usagePolicies>\n" +
  "        <usagePolicy id=\"fixture-usage\">\n" +
  "            <channels>\n" +
  "                <channel fileGlob=\"**/*.view.xml\" name=\"FRONTEND\"/>\n" +
  "                <channel fileGlob=\"**/*.java\" name=\"BACKEND\"/>\n" +
  "            </channels>\n" +
  "            <generatedGlobs>\n" +
  "                <generatedGlob glob=\"**/_gen/**\"/>\n" +
  "                <generatedGlob glob=\"**/_*\"/>\n" +
  "            </generatedGlobs>\n" +
  "            <standardActions>\n" +
  "                <standardAction pattern=\"__findPage\" matchBases=\"true\"/>\n" +
  "                <standardAction pattern=\"customAction\" matchBases=\"false\"/>\n" +
  "            </standardActions>\n" +
  "            <observationExcludes>\n" +
  "                <observationExclude id=\"log-calls\" role=\"OBSERVABILITY\" call=\"org.slf4j.Logger*\"/>\n" +
  "                <observationExclude id=\"test-sources\" role=\"TEST\" fileGlob=\"**/src/test/**/*.java\"/>\n" +
  "            </observationExcludes>\n" +
  "            <readDegrees>\n" +
  "                <readDegree call=\"io.nop.api.core.config.AppConfig#var\" degree=\"VALUE\"/>\n" +
  "                <readDegree call=\"java.util.Objects#isNull\" degree=\"DECISION\"/>\n" +
  "            </readDegrees>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_149
let xmlmodel_text_149 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  N5.3: Spring 框架模式 DSL——内容与 SpringEntryPointPatternProvider /\n" +
  "  SpringFrameworkRouteConvention 硬编码实现逐项一致（等价测试钉住）。\n" +
  "  namePatterns 为声明性元数据，不参与入口点判定。\n" +
  "-->\n" +
  "<framework-patterns>\n" +
  "  <framework name=\"spring\">\n" +
  "    <entry-point>\n" +
  "      <annotation-fqn>org.springframework.web.bind.annotation.RequestMapping</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.web.bind.annotation.GetMapping</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.web.bind.annotation.PostMapping</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.web.bind.annotation.PutMapping</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.web.bind.annotation.DeleteMapping</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.web.bind.annotation.PatchMapping</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.scheduling.annotation.Scheduled</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.jms.annotation.JmsListener</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.kafka.annotation.KafkaListener</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.amqp.rabbit.annotation.RabbitListener</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.messaging.handler.annotation.MessageMapping</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.context.event.EventListener</annotation-fqn>\n" +
  "      <annotation-fqn>org.springframework.boot.context.event.ApplicationReadyEvent</annotation-fqn>\n" +
  "      <class-suffix>Controller</class-suffix>\n" +
  "      <class-suffix>RestController</class-suffix>\n" +
  "      <class-suffix>Endpoint</class-suffix>\n" +
  "      <class-suffix>Listener</class-suffix>\n" +
  "      <class-suffix>Handler</class-suffix>\n" +
  "      <class-suffix>Scheduler</class-suffix>\n" +
  "      <class-suffix>Consumer</class-suffix>\n" +
  "      <class-suffix>Subscriber</class-suffix>\n" +
  "      <name-pattern>main</name-pattern>\n" +
  "      <name-pattern>handle*</name-pattern>\n" +
  "      <name-pattern>process*</name-pattern>\n" +
  "      <name-pattern>onEvent*</name-pattern>\n" +
  "    </entry-point>\n" +
  "    <route-convention>\n" +
  "      <mapping annotation=\"RequestMapping\" method=\"\"/>\n" +
  "      <mapping annotation=\"GetMapping\" method=\"GET\"/>\n" +
  "      <mapping annotation=\"PostMapping\" method=\"POST\"/>\n" +
  "      <mapping annotation=\"PutMapping\" method=\"PUT\"/>\n" +
  "      <mapping annotation=\"DeleteMapping\" method=\"DELETE\"/>\n" +
  "      <mapping annotation=\"PatchMapping\" method=\"PATCH\"/>\n" +
  "      <class-prefix-annotation>RequestMapping</class-prefix-annotation>\n" +
  "    </route-convention>\n" +
  "  </framework>\n" +
  "</framework-patterns>\n" +
  ""

///|
///文本常量 xmlmodel_text_150
let xmlmodel_text_150 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                name=\"nop-baseline\">\n" +
  "    <!--\n" +
  "      N10.2 (plan 38): Nop 平台基线语义模型（设计 ai-dev/design/nop-code/platform-semantics-design.md\n" +
  "      §3.1；结构按 code-semantics.xdef 包装集合形态，非设计示例字面形态）。\n" +
  "      命名空间：nop-baseline（设计 §4.2；应用项目经 _delta 只覆盖自有命名空间）。\n" +
  "    -->\n" +
  "\n" +
  "    <propertyMappings>\n" +
  "        <propertyMapping id=\"java-bean\" language=\"java\">\n" +
  "            <accessors>\n" +
  "                <accessor pattern=\"get{name}\" propStyle=\"camelLower\" kind=\"read\"/>\n" +
  "                <accessor pattern=\"set{name}\" propStyle=\"camelLower\" kind=\"write\"/>\n" +
  "                <accessor pattern=\"is{name}\" propStyle=\"camelLower\" kind=\"read\" appliesTo=\"boolean\"/>\n" +
  "            </accessors>\n" +
  "            <excludes>\n" +
  "                <!-- 设计 §结论1 例外：OrmEntity 实体族的 getId 特殊识别，不走 JavaBean 映射\n" +
  "                     （引擎按类型层级解析 owner：声明类沿 superClassName 链与\n" +
  "                     CodeInheritance 边可达 io.nop.orm.IOrmEntity 即豁免） -->\n" +
  "                <exclude pattern=\"getId\" owner=\"io.nop.orm.IOrmEntity\"/>\n" +
  "            </excludes>\n" +
  "        </propertyMapping>\n" +
  "    </propertyMappings>\n" +
  "\n" +
  "    <stringPropPaths>\n" +
  "        <stringPropPath id=\"nop-prop-usage\">\n" +
  "            <contexts>\n" +
  "                <context fileGlob=\"**/*.xmeta\" role=\"schema-prop-ref\"/>\n" +
  "                <context fileGlob=\"**/*.orm.xml\" role=\"column-to-prop\"/>\n" +
  "                <context call=\"io.nop.core.reflect.BeanTool#getComplexProperty,setComplexProperty\"\n" +
  "                         argIndex=\"0\" role=\"prop-path\"/>\n" +
  "                <context call=\"io.nop.core.lang.eval.FilterBeans#eq,ge,le,lt,gt,like,in,notEq,isNull,isNotNull\"\n" +
  "                         argIndex=\"0\" role=\"prop-ref\"/>\n" +
  "                <context fileGlob=\"**/*.graphql\" pattern=\"@selection\" role=\"selection-prop\"/>\n" +
  "            </contexts>\n" +
  "        </stringPropPath>\n" +
  "    </stringPropPaths>\n" +
  "\n" +
  "    <classFolds>\n" +
  "        <classFold id=\"nop-gen-split\" subclassPattern=\"{base}\" baseNamePattern=\"_{base}\">\n" +
  "            <guard baseInGenDir=\"true\" sourceModelExists=\"true\"/>\n" +
  "            <fold generatedMembers=\"redirect-to-base\"/>\n" +
  "            <ownerModel glob=\"**/model/*.orm.xml\" linkBy=\"entityName\"/>\n" +
  "            <visibility generatedClass=\"implementation-detail\"/>\n" +
  "        </classFold>\n" +
  "    </classFolds>\n" +
  "\n" +
  "    <refactorPolicies>\n" +
  "        <refactorPolicy id=\"nop-gen-refactor\">\n" +
  "            <renames>\n" +
  "                <rename target=\"property\"\n" +
  "                        propagate=\"accessors,PROP_NAME_const,ownerModelColumn,xmetaProp,selectionRefs,stringPropPaths\"/>\n" +
  "            </renames>\n" +
  "            <forbiddenEdits>\n" +
  "                <forbiddenEdit pathGlob=\"**/_gen/**,_*.java,_*.xml,_*.xmeta\"\n" +
  "                               action=\"redirect-to-model\" hint=\"regenerate\"/>\n" +
  "            </forbiddenEdits>\n" +
  "        </refactorPolicy>\n" +
  "    </refactorPolicies>\n" +
  "\n" +
  "    <usagePolicies>\n" +
  "        <!-- Plan 45（设计 usage-analysis-design.md §3.4）：Nop 平台基线使用分类。\n" +
  "             生成物定性 = x:extends 的 _ 前缀文件与 _gen 目录（与 nop-gen-refactor.forbiddenEdits 同源口径）。 -->\n" +
  "        <usagePolicy id=\"nop-usage-baseline\">\n" +
  "            <channels>\n" +
  "                <channel fileGlob=\"**/*.view.xml\" name=\"FRONTEND\"/>\n" +
  "                <channel fileGlob=\"**/*.page.yaml\" name=\"FRONTEND\"/>\n" +
  "                <channel fileGlob=\"**/*.xjs\" name=\"FRONTEND\"/>\n" +
  "                <channel fileGlob=\"**/*.java\" name=\"BACKEND\"/>\n" +
  "                <channel fileGlob=\"**/*.xpl\" name=\"BACKEND\"/>\n" +
  "                <channel fileGlob=\"**/*.xlib\" name=\"BACKEND\"/>\n" +
  "            </channels>\n" +
  "            <generatedGlobs>\n" +
  "                <generatedGlob glob=\"**/_gen/**\"/>\n" +
  "                <generatedGlob glob=\"**/_*\"/>\n" +
  "            </generatedGlobs>\n" +
  "            <standardActions>\n" +
  "                <!-- 生成 CRUD 面的标准动作（AbstractBizModel 继承链 + 生成 view 标准按钮） -->\n" +
  "                <standardAction pattern=\"__findPage\" matchBases=\"true\"/>\n" +
  "                <standardAction pattern=\"__get\" matchBases=\"true\"/>\n" +
  "                <standardAction pattern=\"__find\" matchBases=\"true\"/>\n" +
  "                <standardAction pattern=\"__save\" matchBases=\"true\"/>\n" +
  "                <standardAction pattern=\"__update\" matchBases=\"true\"/>\n" +
  "                <standardAction pattern=\"__delete\" matchBases=\"true\"/>\n" +
  "                <standardAction pattern=\"__batchDelete\" matchBases=\"true\"/>\n" +
  "            </standardActions>\n" +
  "            <observationExcludes>\n" +
  "                <!-- 日志/诊断调用参数中的读取 = OBSERVABILITY 限定（值来源仍记录） -->\n" +
  "                <observationExclude id=\"log-calls\" role=\"OBSERVABILITY\" call=\"org.slf4j.Logger*\"/>\n" +
  "                <observationExclude id=\"log-helper-calls\" role=\"OBSERVABILITY\" call=\"io.nop.commons.lang.LogHelper*\"/>\n" +
  "            </observationExcludes>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_151
let xmlmodel_text_151 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<code-semantics x:schema=\"/nop/code/schema/code-semantics.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                name=\"wiring-fixture\">\n" +
  "    <!-- 生产接线测试 fixture：仅 refactorPolicy（不产出符号/边，避免扰动既有\n" +
  "         分析类测试的符号计数断言），用于验证引擎在服务装配路径上被真实挂接。 -->\n" +
  "    <refactorPolicies>\n" +
  "        <refactorPolicy id=\"wiring-refactor\">\n" +
  "            <renames>\n" +
  "                <rename target=\"property\" propagate=\"accessors,stringPropPaths\"/>\n" +
  "            </renames>\n" +
  "            <forbiddenEdits>\n" +
  "                <forbiddenEdit pathGlob=\"**/_gen/**\" action=\"redirect-to-model\" hint=\"regenerate\"/>\n" +
  "            </forbiddenEdits>\n" +
  "        </refactorPolicy>\n" +
  "    </refactorPolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xmlmodel_text_152
let xmlmodel_text_152 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"activate-fail\"\n" +
  "        activator=\"failActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"failActivator\" class=\"io.nop.plugin.test.FailActivator\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_153
let xmlmodel_text_153 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"agent-instance\"\n" +
  "        requires=\"model-provider\"\n" +
  "        if-property=\"agent.tools.enabled|true\"\n" +
  "        activator=\"agentInstanceActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"agentInstanceActivator\" class=\"io.nop.plugin.test.AgentInstanceActivator\"/>\n" +
  "        <bean id=\"tool.bash\" class=\"io.nop.plugin.test.BashTool\" primary=\"true\"/>\n" +
  "        <bean id=\"tool.search\" class=\"io.nop.plugin.test.SearchTool\"/>\n" +
  "        <bean id=\"recording.bean\" class=\"io.nop.plugin.test.RecordingBean\" destroy-method=\"onDestroy\"/>\n" +
  "        <bean id=\"config.reader\" class=\"io.nop.plugin.test.ConfigReaderBean\">\n" +
  "            <property name=\"timeout\" value=\"\u{24}{agent.timeout}\"/>\n" +
  "            <property name=\"mode\" value=\"\u{24}{agent.mode:quiet}\"/>\n" +
  "            <property name=\"globalValue\" value=\"\u{24}{test.plugin.global.var}\"/>\n" +
  "            <property name=\"onlyInstance\" value=\"\u{24}{agent.only-instance:none}\"/>\n" +
  "        </bean>\n" +
  "        <bean id=\"nopPluginCommand_hello\" class=\"io.nop.plugin.test.HelloCommand\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_154
let xmlmodel_text_154 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"agent-tools\"\n" +
  "        requires=\"model-provider\"\n" +
  "        if-property=\"agent.tools.enabled|true\"\n" +
  "        activator=\"agentToolsActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"tool.bash\" class=\"io.nop.plugin.test.BashTool\" primary=\"true\"/>\n" +
  "        <bean id=\"tool.search\" class=\"io.nop.plugin.test.SearchTool\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_155
let xmlmodel_text_155 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"blocking-gate\"\n" +
  "        if-property=\"test.blocking.enabled|true\"\n" +
  "        activator=\"blockingActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"blockingActivator\" class=\"io.nop.plugin.test.BlockingActivator\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_156
let xmlmodel_text_156 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"child-gated\" if-property=\"reload.child.enabled|true\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"config.reader\" class=\"io.nop.plugin.test.ConfigReaderBean\">\n" +
  "            <property name=\"timeout\" value=\"\u{24}{agent.timeout}\"/>\n" +
  "            <property name=\"mode\" value=\"\u{24}{agent.mode:quiet}\"/>\n" +
  "            <property name=\"globalValue\" value=\"\u{24}{test.plugin.global.var}\"/>\n" +
  "            <property name=\"onlyInstance\" value=\"\u{24}{agent.only-instance:none}\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_157
let xmlmodel_text_157 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"child-tools\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"config.reader\" class=\"io.nop.plugin.test.ConfigReaderBean\">\n" +
  "            <property name=\"timeout\" value=\"\u{24}{agent.timeout}\"/>\n" +
  "            <property name=\"mode\" value=\"\u{24}{agent.mode:quiet}\"/>\n" +
  "            <property name=\"globalValue\" value=\"\u{24}{test.plugin.global.var}\"/>\n" +
  "            <property name=\"onlyInstance\" value=\"\u{24}{agent.only-instance:none}\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_158
let xmlmodel_text_158 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"cycle-a\" requires=\"cycle-b\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans/>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_159
let xmlmodel_text_159 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"cycle-b\" requires=\"cycle-a\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans/>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_160
let xmlmodel_text_160 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"dispose-gate\"\n" +
  "        if-property=\"test.dispose.enabled|true\"\n" +
  "        activator=\"blockingDisposeActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"blockingDisposeActivator\" class=\"io.nop.plugin.test.BlockingDisposeActivator\"/>\n" +
  "        <bean id=\"tool.bash\" class=\"io.nop.plugin.test.BashTool\" primary=\"true\"/>\n" +
  "        <bean id=\"nopPluginCommand_hello\" class=\"io.nop.plugin.test.HelloCommand\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_161
let xmlmodel_text_161 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"fail-stop\"\n" +
  "        if-property=\"test.failstop.enabled|true\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"failingDestroy.bean\" class=\"io.nop.plugin.test.FailingDestroyBean\" destroy-method=\"onDestroy\"/>\n" +
  "        <bean id=\"nopPluginCommand_hello\" class=\"io.nop.plugin.test.HelloCommand\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_162
let xmlmodel_text_162 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"gate-closed\" requires=\"missing-dep\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans/>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_163
let xmlmodel_text_163 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"invalid\" unknown-attr=\"x\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"/>\n" +
  ""

///|
///文本常量 xmlmodel_text_164
let xmlmodel_text_164 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"loose-bool\" if-property=\"loose.bool\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans/>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_165
let xmlmodel_text_165 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"loose-number\" if-property=\"loose.num|10\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans/>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_166
let xmlmodel_text_166 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"loose-string\" if-property=\"loose.env|dev\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans/>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_167
let xmlmodel_text_167 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"model-provider\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans/>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_168
let xmlmodel_text_168 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"multi-candidate\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"tool.a\" class=\"io.nop.plugin.test.BashTool\"/>\n" +
  "        <bean id=\"tool.b\" class=\"io.nop.plugin.test.SearchTool\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_169
let xmlmodel_text_169 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"order-consumer\" requires=\"order-provider\" if-property=\"order.gate|true\"\n" +
  "        activator=\"orderActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"orderActivator\" class=\"io.nop.plugin.test.OrderRecorderActivator\">\n" +
  "            <property name=\"name\" value=\"consumer\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_170
let xmlmodel_text_170 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"order-flip\" if-property=\"order.flip|true\" activator=\"flipActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"flipActivator\" class=\"io.nop.plugin.test.FlipConfigActivator\">\n" +
  "            <property name=\"eventName\" value=\"flip\"/>\n" +
  "            <property name=\"configKey\" value=\"order.flip\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_171
let xmlmodel_text_171 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"order-independent\" if-property=\"order.independent|true\" activator=\"orderActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"orderActivator\" class=\"io.nop.plugin.test.OrderRecorderActivator\">\n" +
  "            <property name=\"name\" value=\"independent\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_172
let xmlmodel_text_172 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"order-provider\" if-property=\"order.gate|true\" activator=\"orderActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"orderActivator\" class=\"io.nop.plugin.test.OrderRecorderActivator\">\n" +
  "            <property name=\"name\" value=\"provider\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_173
let xmlmodel_text_173 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"order-recover\" if-property=\"order.recover|true\" activator=\"recoverActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"recoverActivator\" class=\"io.nop.plugin.test.RecoverConfigActivator\">\n" +
  "            <property name=\"eventName\" value=\"recover\"/>\n" +
  "            <property name=\"configKey\" value=\"order.recover\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_174
let xmlmodel_text_174 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"parent-gated\" if-property=\"agent.parent.enabled|true\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"tool.bash\" class=\"io.nop.plugin.test.BashTool\" primary=\"true\"/>\n" +
  "        <bean id=\"tool.search\" class=\"io.nop.plugin.test.SearchTool\"/>\n" +
  "        <bean id=\"config.reader\" class=\"io.nop.plugin.test.ConfigReaderBean\">\n" +
  "            <property name=\"timeout\" value=\"\u{24}{agent.timeout}\"/>\n" +
  "            <property name=\"mode\" value=\"\u{24}{agent.mode:quiet}\"/>\n" +
  "            <property name=\"globalValue\" value=\"\u{24}{test.plugin.global.var}\"/>\n" +
  "            <property name=\"onlyInstance\" value=\"\u{24}{agent.only-instance:none}\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_175
let xmlmodel_text_175 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"parent-tools\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"tool.bash\" class=\"io.nop.plugin.test.BashTool\" primary=\"true\"/>\n" +
  "        <bean id=\"tool.search\" class=\"io.nop.plugin.test.SearchTool\"/>\n" +
  "        <bean id=\"config.reader\" class=\"io.nop.plugin.test.ConfigReaderBean\">\n" +
  "            <property name=\"timeout\" value=\"\u{24}{agent.timeout}\"/>\n" +
  "            <property name=\"mode\" value=\"\u{24}{agent.mode:quiet}\"/>\n" +
  "            <property name=\"globalValue\" value=\"\u{24}{test.plugin.global.var}\"/>\n" +
  "            <property name=\"onlyInstance\" value=\"\u{24}{agent.only-instance:none}\"/>\n" +
  "        </bean>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_176
let xmlmodel_text_176 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"rollback-fail\"\n" +
  "        if-property=\"test.rollbackfail.enabled|true\"\n" +
  "        activator=\"failActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"failActivator\" class=\"io.nop.plugin.test.FailActivator\"/>\n" +
  "        <bean id=\"failingDestroy.bean\" class=\"io.nop.plugin.test.FailingDestroyBean\" destroy-method=\"onDestroy\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_177
let xmlmodel_text_177 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"service-proxy\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"tool.failing\" class=\"io.nop.plugin.test.FailingTool\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_178
let xmlmodel_text_178 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"state-probe\"\n" +
  "        if-property=\"state.probe.enabled|true\"\n" +
  "        activator=\"stateProbeActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"stateProbeActivator\" class=\"io.nop.plugin.test.StateProbeActivator\"/>\n" +
  "        <bean id=\"recording.bean\" class=\"io.nop.plugin.test.RecordingBean\" destroy-method=\"onDestroy\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_179
let xmlmodel_text_179 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<plugin name=\"test-plugin\"\n" +
  "        requires=\"model-provider\"\n" +
  "        if-property=\"test.plugin.enabled|true\"\n" +
  "        activator=\"testPluginActivator\"\n" +
  "        x:schema=\"/nop/schema/plugin/plugin.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <beans>\n" +
  "        <bean id=\"tool.bash\" class=\"io.nop.plugin.test.BashTool\" primary=\"true\"/>\n" +
  "    </beans>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xmlmodel_text_180
let xmlmodel_text_180 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 飞书应用四元组凭证（W16-impl-ext 设计 §4.3 类型清单）：appId/appSecret 必填（appSecret 敏感），\n" +
  "     verificationToken/encryptKey 可空且敏感（预留字段——仓库内无消费方，随凭证整组治理）。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"feishu-app\" version=\"1\" displayName=\"Feishu App\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"appId\" label=\"AppId\" type=\"string\" sensitive=\"false\" required=\"true\"/>\n" +
  "        <field name=\"appSecret\" label=\"AppSecret\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "        <field name=\"verificationToken\" label=\"VerificationToken\" type=\"password\" sensitive=\"true\" required=\"false\"/>\n" +
  "        <field name=\"encryptKey\" label=\"EncryptKey\" type=\"password\" sensitive=\"true\" required=\"false\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_181
let xmlmodel_text_181 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 通用 OAuth 2.0 凭证类型示例（出站客户端）。clientId/clientSecret 为人工字段（先经 saveCredential 录入），\n" +
  "     token 集（accessToken/refreshToken/expiresAt/tokenType/scope）为引擎保留字段，由授权码闭环/惰性刷新写入，\n" +
  "     本文件不得（也无法）声明它们。端点为示例值，实际使用时通过 delta 定制或新建类型覆盖。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"generic-oauth2\" version=\"1\" displayName=\"Generic OAuth2\"\n" +
  "                 authType=\"oauth2\">\n" +
  "    <fields>\n" +
  "        <field name=\"clientId\" label=\"Client ID\" type=\"string\" sensitive=\"false\" required=\"true\"/>\n" +
  "        <field name=\"clientSecret\" label=\"Client Secret\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "    </fields>\n" +
  "    <oauth2 authorizationEndpoint=\"https://auth.example.com/authorize\"\n" +
  "            tokenEndpoint=\"https://auth.example.com/token\"\n" +
  "            scopes=\"read write\"\n" +
  "            refreshWindowSeconds=\"300\"/>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_182
let xmlmodel_text_182 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 通用密钥凭证类型示例。字段 secret 为敏感字段（密码型），无认证类型。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"generic-secret\" version=\"1\" displayName=\"Generic Secret\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"secret\" label=\"Secret\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_183
let xmlmodel_text_183 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- JDBC 数据源身份对凭证（W16-impl 设计 §4.3 类型清单）：username 必填、password 可空且敏感\n" +
  "     （必填性=消费方现状语义不收紧——requireNonBlank(username)/requireField(password) 的 H2 空\n" +
  "     密码现状）；jdbcUrl/driverClassName 留 connectionConfig JSON（拓扑 + AR-02 校验锚点）。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"jdbc-datasource\" version=\"1\" displayName=\"JDBC DataSource\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"username\" label=\"Username\" type=\"string\" sensitive=\"false\" required=\"true\"/>\n" +
  "        <field name=\"password\" label=\"Password\" type=\"password\" sensitive=\"true\" required=\"false\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_184
let xmlmodel_text_184 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- OpenAI API Key 凭证类型示例。字段 apiKey 为敏感字段（密码型），orgId 为可选普通字段。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"openai-api-key\" version=\"1\" displayName=\"OpenAI API Key\"\n" +
  "                 authType=\"apiKey\">\n" +
  "    <fields>\n" +
  "        <field name=\"apiKey\" label=\"API Key\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "        <field name=\"orgId\" label=\"Organization ID\" type=\"string\" sensitive=\"false\" required=\"false\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_185
let xmlmodel_text_185 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- S3 兼容对象存储身份对凭证（W16-impl-ext 设计 §4.3 类型清单）：accessKey/secretKey 必填\n" +
  "     （secretKey 敏感）；endpoint/region/bucket/pathStyle 留 OssConfig（连接拓扑）。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"oss-s3\" version=\"1\" displayName=\"OSS (S3-compatible)\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"accessKey\" label=\"AccessKey\" type=\"string\" sensitive=\"false\" required=\"true\"/>\n" +
  "        <field name=\"secretKey\" label=\"SecretKey\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_186
let xmlmodel_text_186 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- SFTP 身份凭证（W16-impl-ext 设计 §4.3 类型清单）：username/password/passphrase 三字段均可空\n" +
  "     （password/passphrase 敏感）——公钥无口令场景两者均空合法；host/port/keyPath 留 SftpConfig\n" +
  "     （keyPath 为文件路径拓扑）。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"sftp-ssh\" version=\"1\" displayName=\"SFTP (SSH)\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"username\" label=\"Username\" type=\"string\" sensitive=\"false\" required=\"false\"/>\n" +
  "        <field name=\"password\" label=\"Password\" type=\"password\" sensitive=\"true\" required=\"false\"/>\n" +
  "        <field name=\"passphrase\" label=\"Passphrase\" type=\"password\" sensitive=\"true\" required=\"false\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_187
let xmlmodel_text_187 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- SMTP 邮件身份对凭证（W16-impl-ext 设计 §4.3 类型清单）：username/password 均可空（对齐\n" +
  "     JavaEmailSender 空=无认证语义），password 敏感；host/port/protocol/properties 留 MailConfig。\n" +
  "     \"整凭证至少一字段非空\"为跨字段约束（类型 schema 仅字段级无法表达）——实现通道为解析侧\n" +
  "     fail-closed 兜底：credentialId 路径下整组全空显式拒绝（W16-impl-ext plan Phase 1 裁定）。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"smtp-email\" version=\"1\" displayName=\"SMTP Email\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"username\" label=\"Username\" type=\"string\" sensitive=\"false\" required=\"false\"/>\n" +
  "        <field name=\"password\" label=\"Password\" type=\"password\" sensitive=\"true\" required=\"false\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_188
let xmlmodel_text_188 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 腾讯邮件 SES 应用级参数凭证（W16-impl-ext 设计 §4.3 类型清单）：secretId/secretKey 必填\n" +
  "     （secretKey 敏感），region 随凭证必填（SesClient 构造必需、非机密）；endpoint 为代码常量不入凭证。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"tencent-email\" version=\"1\" displayName=\"Tencent Email (SES)\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"secretId\" label=\"SecretId\" type=\"string\" sensitive=\"false\" required=\"true\"/>\n" +
  "        <field name=\"secretKey\" label=\"SecretKey\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "        <field name=\"region\" label=\"Region\" type=\"string\" sensitive=\"false\" required=\"true\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_189
let xmlmodel_text_189 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 腾讯短信应用级参数凭证（W16-impl 设计 §4.3 类型清单）：appId/appKey 必填（appKey 敏感），\n" +
  "     sign 为应用级签名非机密、可空（发送侧现状直传允许 null）。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"tencent-sms\" version=\"1\" displayName=\"Tencent SMS\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"appId\" label=\"AppId\" type=\"string\" sensitive=\"false\" required=\"true\"/>\n" +
  "        <field name=\"appKey\" label=\"AppKey\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "        <field name=\"sign\" label=\"Sign\" type=\"string\" sensitive=\"false\" required=\"false\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_190
let xmlmodel_text_190 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 云片短信单密钥凭证（W16-impl 设计 §4.3 类型清单）：apiKey 必填且敏感。 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"yunpian-sms\" version=\"1\" displayName=\"Yunpian SMS\"\n" +
  "                 authType=\"none\">\n" +
  "    <fields>\n" +
  "        <field name=\"apiKey\" label=\"ApiKey\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_191
let xmlmodel_text_191 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 非法类型文件（测试夹具）：authType 取值域外（合法值 none|apiKey|basic|oauth2），加载必须拒绝 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"bad-auth-type\" version=\"1\" displayName=\"Bad Auth Type\"\n" +
  "                 authType=\"mutual-tls\">\n" +
  "    <fields>\n" +
  "        <field name=\"cert\" label=\"Certificate\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_192
let xmlmodel_text_192 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 非法类型文件（测试夹具）：非 oauth2 类型声明了 <oauth2> 元数据（配置错位），registry 加载必须拒绝 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"bad-non-oauth2-metadata\" version=\"1\" displayName=\"Bad Non OAuth2 Metadata\"\n" +
  "                 authType=\"apiKey\">\n" +
  "    <fields>\n" +
  "        <field name=\"apiKey\" label=\"API Key\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "    </fields>\n" +
  "    <oauth2 authorizationEndpoint=\"https://auth.example.com/authorize\"\n" +
  "            tokenEndpoint=\"https://auth.example.com/token\"/>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_193
let xmlmodel_text_193 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 非法类型文件（测试夹具）：authType=oauth2 但缺少端点元数据声明，registry 加载必须拒绝 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"bad-oauth2-no-endpoints\" version=\"1\" displayName=\"Bad OAuth2 No Endpoints\"\n" +
  "                 authType=\"oauth2\">\n" +
  "    <fields>\n" +
  "        <field name=\"clientId\" label=\"Client ID\" type=\"string\" sensitive=\"false\" required=\"true\"/>\n" +
  "        <field name=\"clientSecret\" label=\"Client Secret\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_194
let xmlmodel_text_194 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!-- 非法类型文件（测试夹具）：fields 占用引擎保留字段名 accessToken，registry 加载必须拒绝 -->\n" +
  "<credential-type x:schema=\"/nop/schema/credential/credential-type.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 name=\"bad-reserved-field\" version=\"1\" displayName=\"Bad Reserved Field\"\n" +
  "                 authType=\"apiKey\">\n" +
  "    <fields>\n" +
  "        <field name=\"apiKey\" label=\"API Key\" type=\"password\" sensitive=\"true\" required=\"true\"/>\n" +
  "        <field name=\"accessToken\" label=\"Access Token\" type=\"string\" sensitive=\"true\" required=\"false\"/>\n" +
  "    </fields>\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xmlmodel_text_195
let xmlmodel_text_195 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"datav-describe-dataset\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <datav-describe-dataset id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                                datasetSid=\"!string\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <schemaJson>{\n" +
  "  \"type\": \"object\",\n" +
  "  \"properties\": {\n" +
  "    \"datasetSid\": {\n" +
  "      \"type\": \"string\",\n" +
  "      \"description\": \"The dataset ID (sid) to describe. Obtain from datav-list-datasets.\"\n" +
  "    }\n" +
  "  },\n" +
  "  \"required\": [\"datasetSid\"]\n" +
  "}</schemaJson>\n" +
  "\n" +
  "    <description><![CDATA[Describe a dataset's fields and input parameters.\n" +
  "\n" +
  "Returns JSON with:\n" +
  "- sid / dsName / description / dsType\n" +
  "- fields: array of field metadata parsed from dsMeta (name, type, label when available)\n" +
  "- params: array of input parameter definitions parsed from dsConfig (name, type, required, defaultValue when available)\n" +
  "\n" +
  "Use this after datav-list-datasets to learn which fields the dataset returns and which params the SQL expects (as \u{24}{paramName} placeholders) before calling datav-query-dataset. If the dataset does not exist, returns a JSON error object.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <datav-describe-dataset id=\"1\" explanation=\"Describe sales dataset\" datasetSid=\"ds-sales\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "  \"sid\": \"ds-sales\",\n" +
  "  \"dsName\": \"Sales Dataset\",\n" +
  "  \"dsType\": \"sql\",\n" +
  "  \"fields\": [\n" +
  "    {\"name\": \"region\", \"type\": \"string\"},\n" +
  "    {\"name\": \"amount\", \"type\": \"number\"}\n" +
  "  ],\n" +
  "  \"params\": [\n" +
  "    {\"name\": \"region\", \"type\": \"string\", \"required\": false}\n" +
  "  ]\n" +
  "}]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_196
let xmlmodel_text_196 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"datav-generate-dashboard\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <datav-generate-dashboard id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                                  dashboardName=\"!string\" description=\"string\">\n" +
  "            <panels>\n" +
  "                <panel title=\"!string\" componentType=\"!string\" datasetSid=\"string\" sortOrder=\"int\">\n" +
  "                    <fieldMapping>\n" +
  "                        <field name=\"!string\" value=\"string\"/>*\n" +
  "                    </fieldMapping>\n" +
  "                </panel>*\n" +
  "            </panels>\n" +
  "        </datav-generate-dashboard>\n" +
  "    </schema>\n" +
  "\n" +
  "    <schemaJson>{\n" +
  "  \"type\": \"object\",\n" +
  "  \"properties\": {\n" +
  "    \"dashboardName\": {\n" +
  "      \"type\": \"string\",\n" +
  "      \"description\": \"Name of the dashboard to create.\"\n" +
  "    },\n" +
  "    \"description\": {\n" +
  "      \"type\": \"string\",\n" +
  "      \"description\": \"Optional description of the dashboard.\"\n" +
  "    },\n" +
  "    \"panels\": {\n" +
  "      \"type\": \"array\",\n" +
  "      \"description\": \"Panels to create within the dashboard. Only the 8 dashboard component types are allowed: chart, table, stat-tile, text, container, pivot-table, map, iframe. Decorative/media types (decorative-border, scroll-text, time-clock, video, stream, carousel-tab) are reserved for screens and will be rejected.\",\n" +
  "      \"items\": {\n" +
  "        \"type\": \"object\",\n" +
  "        \"properties\": {\n" +
  "          \"title\": {\n" +
  "            \"type\": \"string\",\n" +
  "            \"description\": \"Panel title (mapped to panelName).\"\n" +
  "          },\n" +
  "          \"componentType\": {\n" +
  "            \"type\": \"string\",\n" +
  "            \"description\": \"One of the 8 dashboard component types: chart, table, stat-tile, text, container, pivot-table, map, iframe. Components that need data (chart/table/stat-tile/map/pivot-table) require datasetSid; text/iframe/container do not.\"\n" +
  "          },\n" +
  "          \"datasetSid\": {\n" +
  "            \"type\": \"string\",\n" +
  "            \"description\": \"The dataset ID (sid) to bind this panel to. Required for chart/table/stat-tile/map/pivot-table (needsDataset=true). Omit for text/iframe/container. The dataset MUST be active (status=1) AND visible to the current user (created by the current user, or you are acting as admin); a non-existent/inactive dataset returns ERR_DATAV_CHATBI_GENERATE_DATASET_NOT_FOUND, an existing active dataset that is NOT visible to the current user returns ERR_DATAV_CHATBI_DATASET_NO_ACCESS. Multiple panels referencing the same datasetSid share one DatasetRef (deduplicated within the dashboard).\"\n" +
  "          },\n" +
  "          \"fieldMapping\": {\n" +
  "            \"type\": \"object\",\n" +
  "            \"description\": \"Optional field mapping config stored in panelConfig.fieldMapping for front-end rendering. Each referenced field name must exist in the dataset's dsMeta field set. Example: {\\\"x\\\":\\\"region\\\",\\\"y\\\":\\\"amount\\\"}.\",\n" +
  "            \"additionalProperties\": true\n" +
  "          },\n" +
  "          \"sortOrder\": {\n" +
  "            \"type\": \"integer\",\n" +
  "            \"description\": \"Optional sort order. If omitted, panels are ordered by declaration order (0,1,2,...).\"\n" +
  "          }\n" +
  "        },\n" +
  "        \"required\": [\"title\", \"componentType\"]\n" +
  "      }\n" +
  "    }\n" +
  "  },\n" +
  "  \"required\": [\"dashboardName\", \"panels\"]\n" +
  "}</schemaJson>\n" +
  "\n" +
  "    <description><![CDATA[Generate (create) a draft dashboard with panels and dataset references from a structured specification.\n" +
  "\n" +
  "Workflow: First use datav-list-datasets, datav-describe-dataset and datav-query-dataset to understand the available data, then call this tool ONCE to author the dashboard.\n" +
  "\n" +
  "Creates:\n" +
  "- A Dashboard row with publishStatus=DRAFT (version=0, not published).\n" +
  "- One DatasetRef per unique datasetSid referenced by needsDataset=true panels (deduplicated within the dashboard; paramMapping initialized to {}).\n" +
  "- One Panel per panels[] entry (panelName=title, panelType mapped from componentType, panelConfig.fieldMapping stores the provided fieldMapping).\n" +
  "\n" +
  "Validation (failures return explicit errors, the loop will feed them back so you can correct and retry):\n" +
  "- componentType MUST be one of the 8 dashboard types. Decorative/media types return ERR_DATAV_CHATBI_GENERATE_UNSUPPORTED_COMPONENT; truly unknown types return ERR_DATAV_CHATBI_GENERATE_UNKNOWN_COMPONENT.\n" +
  "- For needsDataset=true components, datasetSid MUST reference an existing active (status=1) dataset that is also visible to the current user (created by the current user, or the caller is admin). A non-existent/inactive dataset returns ERR_DATAV_CHATBI_GENERATE_DATASET_NOT_FOUND; an existing active dataset that is NOT visible to the current user returns ERR_DATAV_CHATBI_DATASET_NO_ACCESS.\n" +
  "- If fieldMapping is provided, every referenced field name MUST exist in the dataset's dsMeta field set; otherwise ERR_DATAV_CHATBI_GENERATE_INVALID_SPEC.\n" +
  "\n" +
  "The generated dashboard is a DRAFT — the user must explicitly publish it via the platform publishDashboard action. You MUST NOT claim the dashboard is published.\n" +
  "\n" +
  "Returns JSON with:\n" +
  "- dashboardId: the created dashboard ID\n" +
  "- panels: summary of created panels (panelName, componentType, datasetRefId)\n" +
  "- datasetRefs: summary of created dataset references (datasetRefId, refDatasetId)\n" +
  "\n" +
  "Safety constraints (MUST FOLLOW):\n" +
  "- You can ONLY reference pre-registered datasets and map existing fields. You MUST NOT generate, write, or execute raw SQL.\n" +
  "- The result is a DRAFT. Do NOT auto-publish.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <datav-generate-dashboard id=\"1\" explanation=\"Generate a regional sales dashboard\"\n" +
  "                                          dashboardName=\"Regional Sales Dashboard\"\n" +
  "                                          description=\"Sales analysis by region\">\n" +
  "                    <panels>\n" +
  "                        <panel title=\"Sales by Region\" componentType=\"chart\" datasetSid=\"ds-sales\" sortOrder=\"0\">\n" +
  "                            <fieldMapping>\n" +
  "                                <field name=\"x\" value=\"region\"/>\n" +
  "                                <field name=\"y\" value=\"amount\"/>\n" +
  "                            </fieldMapping>\n" +
  "                        </panel>\n" +
  "                        <panel title=\"Sales Table\" componentType=\"table\" datasetSid=\"ds-sales\" sortOrder=\"1\"/>\n" +
  "                        <panel title=\"Notes\" componentType=\"text\" sortOrder=\"2\"/>\n" +
  "                    </panels>\n" +
  "                </datav-generate-dashboard>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "  \"dashboardId\": \"dash-gen-abc123\",\n" +
  "  \"panels\": [\n" +
  "    {\"panelName\": \"Sales by Region\", \"componentType\": \"chart\", \"datasetRefId\": \"ref-xyz\"},\n" +
  "    {\"panelName\": \"Sales Table\", \"componentType\": \"table\", \"datasetRefId\": \"ref-xyz\"},\n" +
  "    {\"panelName\": \"Notes\", \"componentType\": \"text\", \"datasetRefId\": null}\n" +
  "  ],\n" +
  "  \"datasetRefs\": [\n" +
  "    {\"datasetRefId\": \"ref-xyz\", \"refDatasetId\": \"ds-sales\"}\n" +
  "  ]\n" +
  "}]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_197
let xmlmodel_text_197 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"datav-generate-screen\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <datav-generate-screen id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                               screenName=\"!string\" displayName=\"string\"\n" +
  "                               screenWidth=\"!int\" screenHeight=\"!int\"\n" +
  "                               adaptorMode=\"int\">\n" +
  "            <backgroundConfig>\n" +
  "                <palette>\n" +
  "                    <color name=\"!string\" value=\"string\"/>*\n" +
  "                </palette>\n" +
  "                <background type=\"string\" value=\"string\"/>\n" +
  "            </backgroundConfig>\n" +
  "            <widgets>\n" +
  "                <widget componentType=\"!string\" datasetSid=\"string\" x=\"!int\" y=\"!int\" w=\"!int\" h=\"!int\" z=\"int\">\n" +
  "                    <fieldMapping>\n" +
  "                        <field name=\"!string\" value=\"string\"/>*\n" +
  "                    </fieldMapping>\n" +
  "                </widget>*\n" +
  "            </widgets>\n" +
  "        </datav-generate-screen>\n" +
  "    </schema>\n" +
  "\n" +
  "        <schemaJson>{\n" +
  "  \"type\": \"object\",\n" +
  "  \"properties\": {\n" +
  "    \"screenName\": {\n" +
  "      \"type\": \"string\",\n" +
  "      \"description\": \"Name of the screen to create. Must be unique (UK constraint).\"\n" +
  "    },\n" +
  "    \"displayName\": {\n" +
  "      \"type\": \"string\",\n" +
  "      \"description\": \"Optional display name. If omitted, falls back to screenName.\"\n" +
  "    },\n" +
  "    \"screenWidth\": {\n" +
  "      \"type\": \"integer\",\n" +
  "      \"description\": \"Canvas width in pixels (e.g. 1920).\"\n" +
  "    },\n" +
  "    \"screenHeight\": {\n" +
  "      \"type\": \"integer\",\n" +
  "      \"description\": \"Canvas height in pixels (e.g. 1080).\"\n" +
  "    },\n" +
  "    \"adaptorMode\": {\n" +
  "      \"type\": \"integer\",\n" +
  "      \"description\": \"Optional adaptation mode: 0=HEIGHT_FIRST, 10=FULL (default), 20=KEEP.\"\n" +
  "    },\n" +
  "    \"backgroundConfig\": {\n" +
  "      \"type\": \"object\",\n" +
  "      \"description\": \"Optional screen background/theme config. May contain 'palette' (name to hex color map) and 'background' ({type,value}).\",\n" +
  "      \"additionalProperties\": true\n" +
  "    },\n" +
  "    \"widgets\": {\n" +
  "      \"type\": \"array\",\n" +
  "      \"description\": \"Widgets to place on the free-canvas screen. All 14 component types are allowed (including decorative/media). Each widget needs an absolute position (x,y) and size (w,h). Widgets MUST NOT exceed canvas bounds (x+w must be no more than screenWidth, y+h must be no more than screenHeight). Overlap is allowed (for decorative layering).\",\n" +
  "      \"items\": {\n" +
  "        \"type\": \"object\",\n" +
  "        \"properties\": {\n" +
  "          \"componentType\": {\n" +
  "            \"type\": \"string\",\n" +
  "            \"description\": \"One of the 14 registered component types. Call datav-list-component-types to see them all.\"\n" +
  "          },\n" +
  "          \"datasetSid\": {\n" +
  "            \"type\": \"string\",\n" +
  "            \"description\": \"The nop-report dataset ID (sid) to bind this widget to. Required for chart/table/stat-tile/pivot-table/map (needsDataset=true). Omit/ignored for text/iframe/container and all decorative/media types (needsDataset=false). The dataset MUST be active (status=1) AND visible to the current user (created by the current user, or you are acting as admin); a non-existent/inactive dataset returns ERR_DATAV_CHATBI_GENERATE_DATASET_NOT_FOUND, an existing active dataset that is NOT visible to the current user returns ERR_DATAV_CHATBI_DATASET_NO_ACCESS. Stored directly as the logical datasetRefId (no DatasetRef row created).\"\n" +
  "          },\n" +
  "          \"fieldMapping\": {\n" +
  "            \"type\": \"object\",\n" +
  "            \"description\": \"Optional field mapping config stored in widgetConfig.fieldMapping. Each referenced field name MUST exist in the dataset's dsMeta field set (when datasetSid is provided). Example: {\\\"x\\\":\\\"region\\\",\\\"y\\\":\\\"amount\\\"}.\",\n" +
  "            \"additionalProperties\": true\n" +
  "          },\n" +
  "          \"x\": {\n" +
  "            \"type\": \"integer\",\n" +
  "            \"description\": \"X coordinate (left edge). Must be non-negative. x+w must be no more than screenWidth.\"\n" +
  "          },\n" +
  "          \"y\": {\n" +
  "            \"type\": \"integer\",\n" +
  "            \"description\": \"Y coordinate (top edge). Must be non-negative. y+h must be no more than screenHeight.\"\n" +
  "          },\n" +
  "          \"w\": {\n" +
  "            \"type\": \"integer\",\n" +
  "            \"description\": \"Width in pixels. Must be positive.\"\n" +
  "          },\n" +
  "          \"h\": {\n" +
  "            \"type\": \"integer\",\n" +
  "            \"description\": \"Height in pixels. Must be positive.\"\n" +
  "          },\n" +
  "          \"z\": {\n" +
  "            \"type\": \"integer\",\n" +
  "            \"description\": \"Optional z-index (stacking order). Defaults to 0.\"\n" +
  "          }\n" +
  "        },\n" +
  "        \"required\": [\"componentType\", \"x\", \"y\", \"w\", \"h\"]\n" +
  "      }\n" +
  "    }\n" +
  "  },\n" +
  "  \"required\": [\"screenName\", \"screenWidth\", \"screenHeight\", \"widgets\"]\n" +
  "}</schemaJson>\n" +
  "\n" +
  "    <description><![CDATA[Generate (create) a draft big screen with free-canvas widgets from a structured specification.\n" +
  "\n" +
  "Workflow: First call datav-list-component-types to discover available component types, then use datav-list-datasets / datav-describe-dataset / datav-query-dataset to understand the available data, then call this tool ONCE to author the screen.\n" +
  "\n" +
  "Creates:\n" +
  "- A Screen row with publishStatus=DRAFT (version=0, not published).\n" +
  "- One ScreenWidget per widgets[] entry (componentType stored as string directly; datasetRefId stores the nop-report dataset sid directly as a logical reference — no DatasetRef row is created; widgetConfig.fieldMapping stores the provided fieldMapping; x/y/w/h/z store the free-canvas position).\n" +
  "\n" +
  "Validation (failures return explicit errors, the loop will feed them back so you can correct and retry):\n" +
  "- componentType MUST be a registered type (all 14 types allowed for screens, including decorative/media). Unknown types return ERR_DATAV_CHATBI_GENERATE_UNKNOWN_COMPONENT.\n" +
  "- For needsDataset=true components (chart/table/stat-tile/pivot-table/map), datasetSid is REQUIRED and must reference an existing active (status=1) dataset that is also visible to the current user (created by the current user, or the caller is admin). A non-existent/inactive dataset returns ERR_DATAV_CHATBI_GENERATE_DATASET_NOT_FOUND; an existing active dataset that is NOT visible to the current user returns ERR_DATAV_CHATBI_DATASET_NO_ACCESS.\n" +
  "- For needsDataset=false components, datasetSid is IGNORED (not stored).\n" +
  "- Widget position validation:\n" +
  "  - x/y must be >= 0 and w/h must be > 0, otherwise ERR_DATAV_CHATBI_GENERATE_INVALID_WIDGET_POSITION.\n" +
  "  - x+w must be <= screenWidth and y+h must be <= screenHeight (MUST NOT exceed canvas bounds), otherwise ERR_DATAV_CHATBI_GENERATE_WIDGET_OUT_OF_BOUNDS.\n" +
  "  - Widget overlap is ALLOWED (decorative layering) — not validated.\n" +
  "- If fieldMapping is provided (with a datasetSid), every referenced field name MUST exist in the dataset's dsMeta field set; otherwise ERR_DATAV_CHATBI_GENERATE_INVALID_SPEC.\n" +
  "- If backgroundConfig is provided, it must be parseable as a screen theme (palette/background structure); otherwise ERR_DATAV_CHATBI_GENERATE_INVALID_BACKGROUND_CONFIG.\n" +
  "- screenName must be unique; duplicate returns ERR_DATAV_CHATBI_GENERATE_DUPLICATE_SCREEN_NAME.\n" +
  "\n" +
  "The generated screen is a DRAFT — the user must explicitly publish it via the platform publishScreen action. You MUST NOT claim the screen is published.\n" +
  "\n" +
  "Returns JSON with:\n" +
  "- screenId: the created screen ID\n" +
  "- widgets: summary of created widgets (widgetName, componentType, datasetRefId, x, y, w, h, z)\n" +
  "\n" +
  "Safety constraints (MUST FOLLOW):\n" +
  "- You can ONLY reference pre-registered datasets and map existing fields. You MUST NOT generate, write, or execute raw SQL.\n" +
  "- The result is a DRAFT. Do NOT auto-publish.\n" +
  "- Widgets MUST NOT exceed canvas bounds.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <datav-generate-screen id=\"1\" explanation=\"Generate a KPI dashboard screen\"\n" +
  "                                       screenName=\"Business KPI Screen\"\n" +
  "                                       screenWidth=\"1920\" screenHeight=\"1080\">\n" +
  "                    <widgets>\n" +
  "                        <widget componentType=\"decorative-border\" x=\"0\" y=\"0\" w=\"1920\" h=\"80\" z=\"0\"/>\n" +
  "                        <widget componentType=\"chart\" datasetSid=\"ds-sales\" x=\"0\" y=\"100\" w=\"900\" h=\"400\" z=\"1\">\n" +
  "                            <fieldMapping>\n" +
  "                                <field name=\"x\" value=\"region\"/>\n" +
  "                                <field name=\"y\" value=\"amount\"/>\n" +
  "                            </fieldMapping>\n" +
  "                        </widget>\n" +
  "                        <widget componentType=\"stat-tile\" datasetSid=\"ds-sales\" x=\"1000\" y=\"100\" w=\"400\" h=\"200\" z=\"1\"/>\n" +
  "                    </widgets>\n" +
  "                </datav-generate-screen>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "  \"screenId\": \"screen-gen-abc123\",\n" +
  "  \"widgets\": [\n" +
  "    {\"widgetName\": \"widget-0\", \"componentType\": \"decorative-border\", \"datasetRefId\": null, \"x\": 0, \"y\": 0, \"w\": 1920, \"h\": 80, \"z\": 0},\n" +
  "    {\"widgetName\": \"widget-1\", \"componentType\": \"chart\", \"datasetRefId\": \"ds-sales\", \"x\": 0, \"y\": 100, \"w\": 900, \"h\": 400, \"z\": 1},\n" +
  "    {\"widgetName\": \"widget-2\", \"componentType\": \"stat-tile\", \"datasetRefId\": \"ds-sales\", \"x\": 1000, \"y\": 100, \"w\": 400, \"h\": 200, \"z\": 1}\n" +
  "  ]\n" +
  "}]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_198
let xmlmodel_text_198 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"datav-list-component-types\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <datav-list-component-types id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <schemaJson>{\n" +
  "  \"type\": \"object\",\n" +
  "  \"properties\": {}\n" +
  "}</schemaJson>\n" +
  "\n" +
  "    <description><![CDATA[List all registered panel/screen component types available for authoring a big screen.\n" +
  "\n" +
  "Returns a JSON object with a \"components\" array. Each component descriptor contains:\n" +
  "- type: component type identifier (use as componentType in datav-generate-screen)\n" +
  "- displayName: human-readable component name\n" +
  "- needsDataset: whether this component requires a dataset binding (true for chart/table/stat-tile/pivot-table/map; false for text/iframe/container and all decorative/media types)\n" +
  "- configAreas: list of named configuration areas the component accepts (name, description, required)\n" +
  "\n" +
  "Big screens can use ALL 14 component types (including decorative/media types like decorative-border, scroll-text, time-clock, video, stream, carousel-tab), unlike dashboards which only support 8 types.\n" +
  "\n" +
  "Use this tool first to understand what component types are available before designing the screen layout.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <datav-list-component-types id=\"1\" explanation=\"List all component types\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "  \"components\": [\n" +
  "    {\"type\": \"chart\", \"displayName\": \"Chart\", \"needsDataset\": true, \"configAreas\": []},\n" +
  "    {\"type\": \"table\", \"displayName\": \"Table\", \"needsDataset\": true, \"configAreas\": []},\n" +
  "    {\"type\": \"stat-tile\", \"displayName\": \"Stat Tile\", \"needsDataset\": true, \"configAreas\": []},\n" +
  "    {\"type\": \"pivot-table\", \"displayName\": \"Pivot Table\", \"needsDataset\": true, \"configAreas\": []},\n" +
  "    {\"type\": \"map\", \"displayName\": \"Map\", \"needsDataset\": true, \"configAreas\": []},\n" +
  "    {\"type\": \"text\", \"displayName\": \"Text\", \"needsDataset\": false, \"configAreas\": []},\n" +
  "    {\"type\": \"iframe\", \"displayName\": \"IFrame\", \"needsDataset\": false, \"configAreas\": []},\n" +
  "    {\"type\": \"container\", \"displayName\": \"Container\", \"needsDataset\": false, \"configAreas\": []},\n" +
  "    {\"type\": \"decorative-border\", \"displayName\": \"Decorative Border\", \"needsDataset\": false, \"configAreas\": [{\"name\":\"variant\",\"description\":\"Border style variant\",\"required\":true},{\"name\":\"color\",\"description\":\"Border color\",\"required\":false}]},\n" +
  "    {\"type\": \"scroll-text\", \"displayName\": \"Scroll Text\", \"needsDataset\": false, \"configAreas\": [{\"name\":\"text\",\"description\":\"Scrolling text content\",\"required\":true}]},\n" +
  "    {\"type\": \"time-clock\", \"displayName\": \"Time Clock\", \"needsDataset\": false, \"configAreas\": []},\n" +
  "    {\"type\": \"video\", \"displayName\": \"Video\", \"needsDataset\": false, \"configAreas\": [{\"name\":\"src\",\"description\":\"Video source URL\",\"required\":true}]},\n" +
  "    {\"type\": \"stream\", \"displayName\": \"Stream\", \"needsDataset\": false, \"configAreas\": [{\"name\":\"src\",\"description\":\"Stream source URL\",\"required\":true}]},\n" +
  "    {\"type\": \"carousel-tab\", \"displayName\": \"Carousel Tab\", \"needsDataset\": false, \"configAreas\": [{\"name\":\"tabs\",\"description\":\"Tab definitions list\",\"required\":true}]}\n" +
  "  ]\n" +
  "}]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_199
let xmlmodel_text_199 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"datav-list-datasets\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <datav-list-datasets id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                             keyword=\"string\"/>\n" +
  "    </schema>\n" +
  "\n" +
  "    <schemaJson>{\n" +
  "  \"type\": \"object\",\n" +
  "  \"properties\": {\n" +
  "    \"keyword\": {\n" +
  "      \"type\": \"string\",\n" +
  "      \"description\": \"Optional keyword to filter datasets by name or description. Empty returns all active datasets.\"\n" +
  "    }\n" +
  "  }\n" +
  "}</schemaJson>\n" +
  "\n" +
  "    <description><![CDATA[List all active datasets available for ChatBI query.\n" +
  "\n" +
  "Returns a JSON array of dataset descriptors. Each descriptor contains:\n" +
  "- sid: dataset ID (use as datasetSid in other datav-* tools)\n" +
  "- dsName: dataset name\n" +
  "- description: dataset description (may be empty)\n" +
  "- dsType: dataset type (only \"sql\" type supports query)\n" +
  "\n" +
  "Only datasets with status=active (status=1) are returned. Use this tool first to discover what data is available, then call datav-describe-dataset to understand fields/params, then datav-query-dataset to execute a query.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <datav-list-datasets id=\"1\" explanation=\"List all datasets\"/>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "  \"datasets\": [\n" +
  "    {\"sid\": \"ds-sales\", \"dsName\": \"Sales Dataset\", \"description\": \"Regional sales\", \"dsType\": \"sql\"},\n" +
  "    {\"sid\": \"ds-orders\", \"dsName\": \"Orders Dataset\", \"description\": \"Order records\", \"dsType\": \"sql\"}\n" +
  "  ]\n" +
  "}]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_200
let xmlmodel_text_200 : String = "<tool x:schema=\"/nop/schema/ai/tool/tool.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      name=\"datav-query-dataset\">\n" +
  "\n" +
  "    <schema>\n" +
  "        <datav-query-dataset id=\"!int\" explanation=\"!string\" timeoutMs=\"int\"\n" +
  "                             datasetSid=\"!string\" maxRows=\"int\">\n" +
  "            <params>\n" +
  "                <param name=\"!string\" value=\"string\"/>*\n" +
  "            </params>\n" +
  "        </datav-query-dataset>\n" +
  "    </schema>\n" +
  "\n" +
  "    <schemaJson>{\n" +
  "  \"type\": \"object\",\n" +
  "  \"properties\": {\n" +
  "    \"datasetSid\": {\n" +
  "      \"type\": \"string\",\n" +
  "      \"description\": \"The dataset ID (sid) to query. Obtain from datav-list-datasets.\"\n" +
  "    },\n" +
  "    \"params\": {\n" +
  "      \"type\": \"object\",\n" +
  "      \"description\": \"Query parameters as a JSON object. Each key must match a \u{24}{paramName} placeholder in the dataset SQL. Values are bound as parameterized SQL variables (NOT string concatenation), preventing SQL injection.\",\n" +
  "      \"additionalProperties\": true\n" +
  "    },\n" +
  "    \"maxRows\": {\n" +
  "      \"type\": \"integer\",\n" +
  "      \"minimum\": 1,\n" +
  "      \"maximum\": 1000,\n" +
  "      \"description\": \"Maximum number of rows to return. Server-side hard clamp applies: null or non-positive values fall back to the platform config (nop.datav.chatbi.max-rows, default 1000); values above the config are clamped down to it. The maximum here is a default snapshot hint for the LLM only — the runtime config is authoritative.\"\n" +
  "    }\n" +
  "  },\n" +
  "  \"required\": [\"datasetSid\"]\n" +
  "}</schemaJson>\n" +
  "\n" +
  "    <description><![CDATA[Execute a dataset query and return tabular results.\n" +
  "\n" +
  "The dataset must be a pre-registered SQL dataset (dsType=sql). The params object supplies values for \u{24}{paramName} placeholders in the dataset's SQL text; values are bound as parameterized SQL variables (NOT concatenated), so SQL injection is prevented by construction.\n" +
  "\n" +
  "Returns JSON with:\n" +
  "- columns: array of column names (in result order)\n" +
  "- rows: array of row objects (each row is column-name -> value)\n" +
  "\n" +
  "Safety constraints:\n" +
  "- Only pre-registered datasets can be queried; LLM cannot generate arbitrary SQL.\n" +
  "- maxRows caps the result size (OOM protection, enforced via dataset-level row ranging). The schemaJson maximum is a default-snapshot hint only; the server clamps maxRows to [1, nop.datav.chatbi.max-rows] at runtime regardless of what the caller sends.\n" +
  "\n" +
  "If the dataset does not exist or is not a SQL dataset, returns a JSON error object.]]></description>\n" +
  "\n" +
  "    <examples>\n" +
  "        <example index=\"1\">\n" +
  "            <call-tools>\n" +
  "                <datav-query-dataset id=\"1\" explanation=\"Query north region sales\" datasetSid=\"ds-sales\" maxRows=\"100\">\n" +
  "                    <params>\n" +
  "                        <param name=\"region\" value=\"north\"/>\n" +
  "                    </params>\n" +
  "                </datav-query-dataset>\n" +
  "            </call-tools>\n" +
  "            <call-tools-response>\n" +
  "                <tool-result id=\"1\" status=\"success\">\n" +
  "                    <output><![CDATA[{\n" +
  "  \"columns\": [\"region\", \"amount\"],\n" +
  "  \"rows\": [\n" +
  "    {\"region\": \"north\", \"amount\": 200},\n" +
  "    {\"region\": \"north\", \"amount\": 100}\n" +
  "  ]\n" +
  "}]]></output>\n" +
  "                </tool-result>\n" +
  "            </call-tools-response>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "</tool>\n" +
  ""

///|
///文本常量 xmlmodel_text_201
let xmlmodel_text_201 : String = "<!--\n" +
  "validator的结构由/nop/schema/validator.xdef元模型定义。过滤条件格式由/nop/schema/query/filter.xdef定义\n" +
  "-->\n" +
  "<validator fatalSeverity=\"100\" x:schema=\"/nop/schema/validator.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!--\n" +
  "    扫码限制:\n" +
  "    1.只有流程卡上流程卡模式字段为流转码”的流程卡才能扫入。不然提示扫入的码不是流转码!\n" +
  "    2.流程卡当前数量>0的流程卡才能扫入，不然提示流转码数量不足!”\n" +
  "    3.判断流程卡上的生产订单是否已关闭，如果已关闭，则不允许扫入，提示\"当前订单已关闭!\n" +
  "    4.判断扫入的流转码生产订单与第一个是不是一致，不是的话提示扫入的流转码生产订单不一致!\n" +
  "    5.判断扫入的流程卡物料与第一个是不是一致，不是的话提示扫入的流转码物料不一致”\n" +
  "    -->\n" +
  "    <check id=\"checkTransferCode\" errorCode=\"test.not-transfer-code\" errorDescription=\"扫入的码不是流转码\">\n" +
  "        <eq name=\"entity.flowMode\" value=\"1\"/>\n" +
  "    </check>\n" +
  "\n" +
  "    <check id=\"checkQuantity\" errorCode=\"test.insufficient-quantity\" errorDescription=\"流转码数量不足\">\n" +
  "        <gt name=\"entity.quantity\" value=\"0\"/>\n" +
  "    </check>\n" +
  "\n" +
  "    <check id=\"checkProductionOrderOpen\" errorCode=\"test.production-order-closed\" errorDescription=\"当前订单已关闭\">\n" +
  "        <isFalse name=\"entity.productionOrder.closed\"/>\n" +
  "    </check>\n" +
  "\n" +
  "    <check id=\"checkProductionOrderConsistent\" errorCode=\"test.inconsistent-production-order\"\n" +
  "           errorDescription=\"扫入的流转码与生产订单不一致\">\n" +
  "        <eq name=\"entity.productionOrder\" valueName=\"firstProductionOrder\"/>\n" +
  "    </check>\n" +
  "\n" +
  "    <check id=\"checkMaterial\" errorCode=\"test.inconsistent-material\"\n" +
  "           errorDescription=\"扫入的流转码物料不一致:物料ID={materialId}\" errorParams=\"materialId=entity.materialId\" severity=\"100\">\n" +
  "        <eq name=\"entity.materialId\" valueName=\"firstMaterial.materialId\"/>\n" +
  "    </check>\n" +
  "\n" +
  "</validator>"

///|
///文本常量 xmlmodel_text_202
let xmlmodel_text_202 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<gateway x:schema=\"/nop/schema/gateway.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         xmlns:file=\"file\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <x:config>\n" +
  "        <c:import from=\"/nop/core/xlib/file.xlib\"/>\n" +
  "    </x:config>\n" +
  "\n" +
  "    <routes>\n" +
  "\n" +
  "    </routes>\n" +
  "</gateway>"

///|
///文本常量 xmlmodel_text_203
let xmlmodel_text_203 : String = "<modelClass x:schema=\"/nop/schema/ai/model-class.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!-- plan 2671 WI3 G-2 实测：本机模型归属声明（/v1/models 聚合数据源，D4）。\n" +
  "         candidate model = llama-server 启动别名 startlux-decision。 -->\n" +
  "    <modelClasses>\n" +
  "        <modelClass id=\"tier-local\" members=\"startlux-decision\">\n" +
  "            <candidates>\n" +
  "                <candidate provider=\"llama-local\" model=\"startlux-decision\"/>\n" +
  "            </candidates>\n" +
  "        </modelClass>\n" +
  "    </modelClasses>\n" +
  "\n" +
  "</modelClass>\n" +
  ""

///|
///文本常量 xmlmodel_text_204
let xmlmodel_text_204 : String = "<llm x:schema=\"/nop/schema/ai/llm.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"default.llm.xml\">\n" +
  "\n" +
  "    <!-- plan 2674 WI6 E-2.7：provider 级 concurrencyLimit=1（E-2.7 钉死断言专用部署形态，\n" +
  "         E-2.7 收尾还原——见测试记录 §5.6）。主账号与 <accounts> 账号均回退本值。 -->\n" +
  "\n" +
  "    <!-- plan 2671 WI3 G-2 实测：本机 llama-server（OpenAI 兼容）provider。\n" +
  "         主账号 apiKey 经配置变量 nop.ai.llm.llama-local.api-key 注入（llama-server\n" +
  "         不校验 key，占位值即可）。 -->\n" +
  "    <!-- plan 2674 WI6 E-2 矩阵：主后端 = 真实 llama-server（127.0.0.1:8096，\n" +
  "         alias startlux-decision）。 -->\n" +
  "    <baseUrl>http://127.0.0.1:8096</baseUrl>\n" +
  "    <chatUrl>/v1/chat/completions</chatUrl>\n" +
  "\n" +
  "    <!-- plan 2674 WI6 E-2.5/E-2.6/E-2.7：备用账号链（部署配置面，非产品代码）。\n" +
  "         主账号在前 + <accounts> 有序账号链（candidate 无 accountRef 时展开为主账号 +\n" +
  "         账号链）：备用账号 = OpenAI-compatible stub server（127.0.0.1:8097，per-account\n" +
  "         baseUrl 覆盖）。候选 selection 按声明序：主账号 → standby。 -->\n" +
  "    <accounts>\n" +
  "        <account id=\"standby\" apiKey=\"sk-wi6-standby\" baseUrl=\"http://127.0.0.1:8097\"/>\n" +
  "    </accounts>\n" +
  "\n" +
  "</llm>\n" +
  ""

///|
///文本常量 xmlmodel_text_205
let xmlmodel_text_205 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<gateway x:schema=\"/nop/schema/gateway.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    plan 2671 WI3 Phase 3（G-2 实测）deployment 路由载体（D1：独立网关形态，\n" +
  "    复用 nop-spring-gateway 先例）。挂载链 = 03-multi-user-access-design.md §3.4：\n" +
  "    auth → failover → OpenAI error wire → models 短路。route id 与\n" +
  "    nopGatewayErrorResponseMapper_openai-chat bean 命名约定对齐。\n" +
  "    后端 = 本机 llama-server（127.0.0.1:8092，openai 兼容），经 model-class\n" +
  "    路由组（/nop/ai/llm/_default.model-class.xml）由 failover 拦截器重解析。\n" +
  "    -->\n" +
  "\n" +
  "    <interceptors>\n" +
  "        <!-- G-2 实测证据：记录每请求 method/path/body（含 stream 标志），日志落 _tmp/wi3-g2/gateway.log -->\n" +
  "        <interceptor id=\"wi3-logging\" bean=\"nopLoggingGatewayInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <interceptor id=\"wi3-ai-auth\" bean=\"nopAiAuthGatewayInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <!-- plan 2672 WI4 E-3：userPrincipal 证据日志（deployment-only），挂载在 auth 之后 -->\n" +
  "        <interceptor id=\"wi4-e3-userprincipal-log\" bean=\"wi4E3UserPrincipalLogInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <!-- plan 2675 WI7 Phase 2（D5）：AI 路由审计拦截器（auth 之后、failover 之前；\n" +
  "         脱敏纪律见 AiAuditGatewayInterceptor javadoc，日志 logger = nop.ai.gateway.audit） -->\n" +
  "        <interceptor id=\"wi7-ai-audit\" bean=\"nopAiAuditGatewayInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <interceptor id=\"wi3-ai-failover\" bean=\"nopAiGatewayFailoverInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <!-- plan 2674 WI6 E-2：候选事实证据日志（deployment-only），挂载在 failover 之后 -->\n" +
  "        <interceptor id=\"wi6-candidate-log\" bean=\"wi6CandidateLogInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <interceptor id=\"wi3-openai-error-wire\" bean=\"nopAiOpenAiErrorWireInterceptor\">\n" +
  "            <match path=\"/v1/**\"/>\n" +
  "        </interceptor>\n" +
  "\n" +
  "        <interceptor id=\"wi3-openai-models\" bean=\"nopAiOpenAiModelsGatewayInterceptor\">\n" +
  "            <match path=\"/v1/models\"/>\n" +
  "        </interceptor>\n" +
  "    </interceptors>\n" +
  "\n" +
  "    <routes>\n" +
  "        <route id=\"openai-chat\" unwrapResponse=\"true\" backendMessageConverter=\"OPENAI_ENTRY\">\n" +
  "            <match path=\"/v1/chat/completions\" httpMethod=\"POST\"/>\n" +
  "            <!-- wrapResponse=true：上游 wire 进 ApiResponse.data（OPENAI_ENTRY converter 依赖），\n" +
  "             避免InvokeProcessor 把上游 JSON 按 ApiResponse bean 属性展开（choices unknown-bean-prop） -->\n" +
  "            <invoke url=\"\u{24}{'http://127.0.0.1:8096' + '/v1/chat/completions'}\" wrapResponse=\"true\"/>\n" +
  "            <streaming enabled=\"\u{24}{svcCtx.request.data != null and svcCtx.request.data.stream == true}\"\n" +
  "                       contentType=\"text/event-stream\"\n" +
  "                       bufferEnabled=\"true\" bufferSize=\"10\" bufferTimeMs=\"1000\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"openai-models\" unwrapResponse=\"true\">\n" +
  "            <match path=\"/v1/models\" httpMethod=\"GET\"/>\n" +
  "        </route>\n" +
  "    </routes>\n" +
  "\n" +
  "</gateway>\n" +
  ""

///|
///文本常量 xmlmodel_text_206
let xmlmodel_text_206 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<gateway x:schema=\"/nop/schema/gateway.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <routes>\n" +
  "        <route id=\"lm-studio-chat\" unwrapResponse=\"true\">\n" +
  "            <match path=\"/v1/chat/completions\" httpMethod=\"POST\"/>\n" +
  "            <invoke url=\"http://localhost:1234/v1/chat/completions\"/>\n" +
  "            <streaming enabled=\"\u{24}{request.data.stream}\" contentType=\"text/event-stream\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"lm-studio-models\" unwrapResponse=\"true\">\n" +
  "            <match path=\"/v1/models\" httpMethod=\"GET\"/>\n" +
  "            <invoke url=\"http://localhost:1234/v1/models\" />\n" +
  "        </route>\n" +
  "    </routes>\n" +
  "\n" +
  "</gateway>\n" +
  ""

///|
///文本常量 xmlmodel_text_207
let xmlmodel_text_207 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"template3.test.xlsx\"\n" +
  "     xmlns:xpt=\"xpt\">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"指标\">\n" +
  "            <fields>\n" +
  "\n" +
  "                <field name=\"projectName\" displayName=\"项目名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectNo\" displayName=\"项目号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"batchNo\" displayName=\"批次号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"time\" displayName=\"日期\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"columns\" displayName=\"项目指标\" list=\"true\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"指标\" mandatory=\"true\"/>\n" +
  "                        <field name=\"ext:level\" displayName=\"层级\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"name_L0\" displayName=\"L0指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['ext:level'] = 0\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['ext:level'] == 0 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value  == 'A2' ? 'red' : null\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L1\" displayName=\"L1指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['ext:level'] = 1\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['ext:level'] == 1 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L2\" displayName=\"L2指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['ext:level'] = 2\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['ext:level'] == 2 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L3\" displayName=\"L3指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['ext:level'] = 3\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['ext:level'] == 3 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"unit\" displayName=\"单位\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <!--\n" +
  "                        virtual=true表示是虚拟字段，只是执行它的valueExpr，并不会自动设置属性到record对象上\n" +
  "                        -->\n" +
  "                        <field name=\"indexValue\" displayName=\"X年指标\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                            <valueExpr>\n" +
  "                                // 如果是第一次访问indexValues属性，则自动创建一个List\n" +
  "                                let list = record.makeList('indexValues')\n" +
  "                                let year = fieldLabel.\u{24}removeTail('指标').\u{24}toInt()\n" +
  "                                list.add({ year, value})\n" +
  "                            </valueExpr>\n" +
  "\n" +
  "                            <xpt:labelExpandExpr>\n" +
  "                                <!-- 外部传入的年份列表数据 -->\n" +
  "                                indexYears\n" +
  "                            </xpt:labelExpandExpr>\n" +
  "\n" +
  "                            <!-- 根据展开表达式值动态构建字段标题 -->\n" +
  "                            <xpt:labelValueExpr>\n" +
  "                                cell.ev + '指标'\n" +
  "                            </xpt:labelValueExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                _.findWhere(cell.rp.ev.indexValues,'year',cell.cp.ev.\u{24}toInt()).value\n" +
  "                            </xpt:valueExpr>\n" +
  "\n" +
  "                            <xpt:labelStyleIdExpr>\n" +
  "                                cell.ev == 2002 ? 'red' : null\n" +
  "                            </xpt:labelStyleIdExpr>\n" +
  "\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value > 300 ? 'red' : null\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "\n" +
  "                    <!--\n" +
  "                    动态计算字段名，用于获取解析配置\n" +
  "                    -->\n" +
  "                    <fieldDecider>\n" +
  "                        fieldLabel.endsWith(\"指标\") ? \"indexValue\" : null\n" +
  "                    </fieldDecider>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "\n" +
  "            <normalizeFieldsExpr>\n" +
  "                import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "\n" +
  "                ImportDataHelper.normalizeTree(record.columns, \"children\",\"ext:level\",null);\n" +
  "            </normalizeFieldsExpr>\n" +
  "\n" +
  "            <xpt:beforeExpand>\n" +
  "                import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "                entity.columns = ImportDataHelper.flattenTree(entity.columns, \"children\",false);\n" +
  "            </xpt:beforeExpand>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_208
let xmlmodel_text_208 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<beans>\n" +
  "    <bean id=\"sentinelBean\" class=\"example.SentinelBean\">\n" +
  "        <property name=\"password\" value=\"SENTINEL-PASSWORD-VALUE\"/>\n" +
  "        <property name=\"url\" value=\"jdbc:mysql://sentinel-user:SENTINEL-URL-PASSWORD@localhost/db\"/>\n" +
  "        <constructor-arg index=\"0\" value=\"SENTINEL-CTOR-LITERAL\"/>\n" +
  "        <constructor-arg index=\"1\" ref=\"otherBean\"/>\n" +
  "    </bean>\n" +
  "</beans>\n" +
  ""

///|
///文本常量 xmlmodel_text_209
let xmlmodel_text_209 : String = "<convert x:schema=\"/nop/schema/convert.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <builders>\n" +
  "        <builder fileType=\"xlsx\" class=\"io.nop.converter.impl.XlsxDocumentObjectBuilder\" optional=\"true\"/>\n" +
  "        <builder fileType=\"docx\" class=\"io.nop.converter.impl.DocxDocumentObjectBuilder\" optional=\"true\"/>\n" +
  "        <builder fileType=\"pptx\" class=\"io.nop.converter.impl.PptxDocumentObjectBuilder\" optional=\"true\"/>\n" +
  "        <builder fileType=\"workbook.xml\"\n" +
  "                 class=\"io.nop.converter.impl.WorkbookXmlDocumentObjectBuilder\" optional=\"true\"/>\n" +
  "        <builder fileType=\"json\" class=\"io.nop.converter.impl.JsonDocumentObjectBuilder\"/>\n" +
  "        <builder fileType=\"json5\" class=\"io.nop.converter.impl.JsonDocumentObjectBuilder\"/>\n" +
  "        <builder fileType=\"yaml\" class=\"io.nop.converter.impl.JsonDocumentObjectBuilder\"/>\n" +
  "        <builder fileType=\"xml\" class=\"io.nop.converter.impl.XmlDocumentObjectBuilder\"/>\n" +
  "    </builders>\n" +
  "\n" +
  "    <converters>\n" +
  "        <converter id=\"xlsx-to-wk-xml\" from=\"xlsx\" to=\"workbook.xml\"\n" +
  "                   class=\"io.nop.converter.impl.ExcelDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"wk-xml-to-xlsx\" from=\"workbook.xml\" to=\"xlsx\"\n" +
  "                   class=\"io.nop.converter.impl.ExcelDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"wk-xml-to-html\" from=\"workbook.xml\" to=\"html\"\n" +
  "                   class=\"io.nop.converter.impl.ExcelDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"wk-xml-to-shtml\" from=\"workbook.xml\" to=\"shtml\"\n" +
  "                   class=\"io.nop.converter.impl.ExcelDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"xlsx-to-shtml\" from=\"xlsx\" to=\"shtml\"\n" +
  "                   class=\"io.nop.converter.impl.ExcelDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"xlsx-to-html\" from=\"xlsx\" to=\"html\"\n" +
  "                   class=\"io.nop.converter.impl.ExcelDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"xlsx-to-md\" from=\"xlsx\" to=\"md\"\n" +
  "                   class=\"io.nop.converter.impl.ExcelDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"docx-to-md\" from=\"docx\" to=\"md\"\n" +
  "                   class=\"io.nop.converter.impl.WordDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"pptx-to-md\" from=\"pptx\" to=\"md\"\n" +
  "                   class=\"io.nop.converter.impl.PptDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"json-to-json5\" from=\"json\" to=\"json5\"\n" +
  "                   class=\"io.nop.converter.impl.JsonDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"json5-to-json\" from=\"json5\" to=\"json\"\n" +
  "                   class=\"io.nop.converter.impl.JsonDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"json-to-yaml\" from=\"json\" to=\"yaml\"\n" +
  "                   class=\"io.nop.converter.impl.JsonDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"yaml-to-json\" from=\"yaml\" to=\"json\"\n" +
  "                   class=\"io.nop.converter.impl.JsonDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"xml-to-json\" from=\"xml\" to=\"json\"\n" +
  "                   class=\"io.nop.converter.impl.JsonDocumentConverter\"/>\n" +
  "\n" +
  "        <converter id=\"json-to-xml\" from=\"json\" to=\"xml\"\n" +
  "                   class=\"io.nop.converter.impl.JsonDocumentConverter\"/>\n" +
  "    </converters>\n" +
  "</convert>"

///|
///文本常量 xmlmodel_text_210
let xmlmodel_text_210 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "\n" +
  "        <sheet name=\"字典定义\" field=\"dicts\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"label\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"valueType\" displayName=\"值类型\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:label\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"options\" displayName=\"字典项\" mandatory=\"true\" keyProp=\"value\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"value\" displayName=\"值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"label\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"code\" displayName=\"代码\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:label\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "    </sheets>\n" +
  "</imp>\n" +
  ""

///|
///文本常量 xmlmodel_text_211
let xmlmodel_text_211 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"域定义\" field=\"domains\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDomain\" displayName=\"标准域\">\n" +
  "                    <schema stdDomain=\"std-domain\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdSqlType\" displayName=\"数据类型\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"std-sql-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDataType\" displayName=\"Java类型\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"precision\" displayName=\"长度\">\n" +
  "                    <schema stdDomain=\"int-size\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"scale\" displayName=\"小数位数\">\n" +
  "                    <schema stdDomain=\"scale\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_212
let xmlmodel_text_212 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"template.api.xlsx\" xmlns:c=\"c\" xmlns:xpt=\"xpt\"\n" +
  "     xdef=\"/nop/schema/api.xdef\">\n" +
  "\n" +
  "    <xpt:beforeExpand><![CDATA[\n" +
  "        import io.nop.ooxml.xlsx.output.XlsxGenHelper;\n" +
  "\n" +
  "        let index = 1;\n" +
  "        const mapping = {}\n" +
  "        for(let msg of entity.messages){\n" +
  "            let name = XlsxGenHelper.normalizeSheetName(msg.name, index++, workbook);\n" +
  "            mapping[msg.name] = name\n" +
  "        }\n" +
  "        assign(\"sheetNameMapping\",mapping);\n" +
  "    ]]></xpt:beforeExpand>\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"目录\" ignore=\"true\"/>\n" +
  "        <sheet name=\"配置\">\n" +
  "            <fields>\n" +
  "                <field name=\"ext:appName\" displayName=\"appName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:serviceModuleName\" displayName=\"serviceModuleName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:servicePackageName\" displayName=\"servicePackageName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"package-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"apiPackageName\" displayName=\"apiPackageName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"package-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:apiModuleName\" displayName=\"apiModuleName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:proxyModuleName\" displayName=\"proxyModuleName\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenGroupId\" displayName=\"maven.groupId\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenArtifactId\" displayName=\"maven.artifactId\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenVersion\" displayName=\"maven.version\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:platformVersion\" displayName=\"platformVersion\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:moduleId\" displayName=\"moduleId\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"域定义\" field=\"domains\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDomain\" displayName=\"标准域\">\n" +
  "                    <schema stdDomain=\"std-domain\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdSqlType\" displayName=\"数据类型\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"std-sql-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDataType\" displayName=\"Java类型\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"precision\" displayName=\"长度\">\n" +
  "                    <schema stdDomain=\"int-size\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"scale\" displayName=\"小数位数\">\n" +
  "                    <schema stdDomain=\"scale\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"字典定义\" field=\"dicts\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"label\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"valueType\" displayName=\"值类型\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:label\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"options\" displayName=\"字典项\" mandatory=\"true\" keyProp=\"value\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"value\" displayName=\"值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"label\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"code\" displayName=\"代码\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:label\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"服务定义\" field=\"services\" list=\"true\">\n" +
  "            <normalizeFieldsExpr>\n" +
  "                <c:script><![CDATA[\n" +
  "                    record.className = record.name.\u{24}normalizeClassName(\n" +
  "                                           rootRecord['apiPackageName'],false)\n" +
  "                    record.bizObjName = record.bizObjName || record.name\n" +
  "                ]]></c:script>\n" +
  "            </normalizeFieldsExpr>\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"服务名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <!--\n" +
  "                服务对象名对应于后台NopGraphQL的BizModel名称，而服务名则用于生成biz文件，java服务类名等\n" +
  "                -->\n" +
  "                <field name=\"bizObjName\" displayName=\"服务对象名\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"methods\" displayName=\"方法列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        <c:script><![CDATA[\n" +
  "                    const beanPackage = rootRecord['apiPackageName']+'.beans';\n" +
  "                    record.requestMessage = record.requestMessage.\u{24}normalizeClassName(\n" +
  "                                           beanPackage,false)\n" +
  "                    record.responseMessage.resolveClassName(typeName=> typeName.\u{24}normalizeClassName(beanPackage,true));\n" +
  "                    record.simpleRequestMessage = record.requestMessage.toString().\u{24}simplifyJavaType(beanPackage);\n" +
  "                    record.simpleResponseMessage = record.responseMessage.toString().\u{24}simplifyJavaType(beanPackage);\n" +
  "                    record.voidRequest = record.simpleRequestMessage == 'Void'\n" +
  "                ]]></c:script>\n" +
  "                    </normalizeFieldsExpr>\n" +
  "\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"方法名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"mutation\" displayName=\"变更\" xpt:formatExpr=\"cell.value ? 'Y': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'Y'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"restPath\" displayName=\"服务链接\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"requestMessage\" displayName=\"请求消息\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"class-name\"/>\n" +
  "                            <xpt:linkExpr>\"ref:\"+cell.value.\u{24}simpleClassName() + '!A1'</xpt:linkExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"responseMessage\" displayName=\"响应消息\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                            <xpt:linkExpr>!cell.value || cell.value?.toString()?.contains('>') ? null:\n" +
  "                                \"ref:\"+cell.value.toString().\u{24}simpleClassName()+'!A1'\n" +
  "                            </xpt:linkExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" displayName=\"扩展配置\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ext:source\" displayName=\"实现代码\">\n" +
  "                            <schema stdDomain=\"xml\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"消息定义\" namePattern=\".*\" field=\"messages\" multiple=\"true\" keyProp=\"name\" sheetNameProp=\"name\">\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"对象名\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        record.className = value.\u{24}fullClassName(rootRecord['apiPackageName'] + '.beans');\n" +
  "                        return value\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"example\" displayName=\"样例\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"fields\" displayName=\"字段列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        <c:script><![CDATA[\n" +
  "                    const beanPackage = rootRecord['apiPackageName']+'.beans';\n" +
  "                    record.schema.type.resolveClassName(typeName=> typeName.\u{24}normalizeClassName(beanPackage,true));\n" +
  "                ]]></c:script>\n" +
  "                    </normalizeFieldsExpr>\n" +
  "\n" +
  "                    <fields>\n" +
  "                        <field name=\"propId\" displayName=\"编号\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'M' || value == 'Y'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"字段名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:show\" displayName=\"显示\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"schema.domain\" displayName=\"数据域\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"schema.type\" displayName=\"类型\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"schema.precision\" displayName=\"长度\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"schema.scale\" displayName=\"小数位数\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"schema.dict\" displayName=\"字典\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"description\" displayName=\"备注\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" displayName=\"扩展配置\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"defaultValue\" displayName=\"缺省值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:control\" displayName=\"控件\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "            <normalizeFieldsExpr x:override=\"append\">\n" +
  "                <c:script><![CDATA[\n" +
  "\n" +
  "                    record.packageName = \"abc\";\n" +
  "\n" +
  "                ]]></c:script>\n" +
  "            </normalizeFieldsExpr>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_213
let xmlmodel_text_213 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:xpt=\"xpt\"\n" +
  "     xdef=\"/nop/schema/orm/orm.xdef\"\n" +
  "     resultType=\"io.nop.orm.model.OrmModel\" defaultStripText=\"true\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"目录\" ignore=\"true\"/>\n" +
  "        <sheet name=\"配置\">\n" +
  "            <fields>\n" +
  "                <field name=\"ext:extends\" displayName=\"extends\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:registerShortName\" displayName=\"registerShortName\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:appName\" displayName=\"appName\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:entityPackageName\" displayName=\"entityPackageName\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:basePackageName\" displayName=\"basePackageName\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenGroupId\" displayName=\"maven.groupId\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenArtifactId\" displayName=\"maven.artifactId\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenVersion\" displayName=\"maven.version\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:platformVersion\" displayName=\"platformVersion\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:dialect\" displayName=\"dialect\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:moduleName\" displayName=\"moduleName\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:deltaDir\" displayName=\"deltaDir\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:useCoreModule\" displayName=\"useCoreModule\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:allowIdAsColName\" displayName=\"allowIdAsColName\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"域定义\" field=\"domains\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDomain\" displayName=\"标准域\">\n" +
  "                    <schema stdDomain=\"std-domain\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdSqlType\" displayName=\"类型\" mandatory=\"true\">\n" +
  "                    <schema dict=\"io.nop.commons.type.StdSqlType\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDataType\" displayName=\"标准类型\" mandatory=\"true\">\n" +
  "                    <schema dict=\"io.nop.commons.type.StdDataType\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"precision\" displayName=\"长度\">\n" +
  "                    <schema stdDomain=\"int-size\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"scale\" displayName=\"小数位数\">\n" +
  "                    <schema stdDomain=\"scale\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"字典定义\" field=\"dicts\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"label\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"valueType\" displayName=\"值类型\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:label\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"options\" displayName=\"字典项\" mandatory=\"true\" keyProp=\"value\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"value\" displayName=\"值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"label\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"code\" displayName=\"代码\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:label\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"entity\" namePattern=\".*\" field=\"entities\" multiple=\"true\" keyProp=\"name\" sheetNameProp=\"tableName\">\n" +
  "            <normalizeFieldsExpr>\n" +
  "                <c:script><![CDATA[\n" +
  "                    if(rootRecord['ext:registerShortName'])\n" +
  "                        record.registerShortName = true;\n" +
  "\n" +
  "                    if(!record.name){\n" +
  "                        record.name = record.tableName.\u{24}camelCase(true).\u{24}fullClassName(rootRecord['ext:entityPackageName']);\n" +
  "                    }\n" +
  "\n" +
  "                    if(record.tagSet?.contains('cache'))\n" +
  "                        record.useGlobalCache = true;\n" +
  "\n" +
  "                    if(record.tagSet?.contains('kv-table'))\n" +
  "                        record.kvTable = true;\n" +
  "\n" +
  "                    if(record.tagSet?.contains('not-gen') || record.tagSet?.contains('del'))\n" +
  "                        record.notGenCode = true;\n" +
  "\n" +
  "                    record.columns.forEach(col=>{\n" +
  "                        if(col.tagSet?.contains('not-gen') || col.tagSet?.contains('del'))\n" +
  "                           col.notGenCode = true;\n" +
  "\n" +
  "                        if(col.name == 'id_' and col.primary and rootRecord['ext:allowIdAsColName'])\n" +
  "                          col.name = 'id'\n" +
  "\n" +
  "                        const domain = col.domain;\n" +
  "                        if(!domain) return;\n" +
  "                        if(domain == 'version'){\n" +
  "                            record.versionProp = col.name;\n" +
  "                        }else if(domain == 'createTime'){\n" +
  "                            record.createTimeProp = col.name;\n" +
  "                        }else if(domain == 'createdBy'){\n" +
  "                            record.createrProp = col.name;\n" +
  "                        }else if(domain == 'updateTime'){\n" +
  "                            record.updateTimeProp = col.name;\n" +
  "                        }else if(domain == 'updatedBy'){\n" +
  "                            record.updaterProp = col.name;\n" +
  "                        }else if(domain == 'delFlag'){\n" +
  "                            record.deleteFlagProp = col.name;\n" +
  "                            record.useLogicalDelete = true;\n" +
  "                        }else if(domain == 'delVersion'){\n" +
  "                            record.deleteVersionProp = col.name;\n" +
  "                        }else if(domain == 'tenant'){\n" +
  "                            record.tenantProp = col.name;\n" +
  "                            record.useTenant = true;\n" +
  "                        }else if(domain == 'shard'){\n" +
  "                            record.shardProp = col.name;\n" +
  "                            record.useShard = true;\n" +
  "                        }\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "            </normalizeFieldsExpr>\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"tableName\" displayName=\"表名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"prop-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"name\" displayName=\"对象名\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        value?.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"className\" displayName=\"类名\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        value?.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:baseClass\" displayName=\"基类\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        value?.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"biz:moduleId\" displayName=\"所属模块\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"comment\" displayName=\"备注\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"querySpace\" displayName=\"查询空间\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:minPropId\" displayName=\"propId的起始值\">\n" +
  "                    <schema stdDomain=\"int\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"columns\" displayName=\"字段列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        if(!record.name){\n" +
  "                        // id被保留为系统自动生成的主键名，因此不会作为字段名\n" +
  "                        record.name = record.code.\u{24}colCodeToPropName()\n" +
  "                        }\n" +
  "                    </normalizeFieldsExpr>\n" +
  "                    <fields>\n" +
  "                        <field name=\"propId\" displayName=\"编号\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"primary\" displayName=\"主键\" xpt:formatExpr=\"cell.value ? 'PK' : ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'PK' || value == 'Y' || value == true\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'M' || value == 'Y' || value == true\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"code\" displayName=\"字段名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"属性名\"\n" +
  "                               xpt:formatExpr=\"cell.value == cell.rp?.ev?.code?.\u{24}colCodeToPropName()?'':cell.value\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:show\" displayName=\"显示\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"domain\" displayName=\"数据域\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"stdDomain\" displayName=\"标准域\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"stdSqlType\" displayName=\"类型\" mandatory=\"true\">\n" +
  "                            <schema dict=\"enum:io.nop.commons.type.StdSqlType\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"stdDataType\" displayName=\"标准类型\" mandatory=\"true\">\n" +
  "                            <schema dict=\"enum:io.nop.commons.type.StdDataType\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"precision\" displayName=\"长度\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"scale\" displayName=\"小数位数\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"ext:dict\" displayName=\"字典\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"comment\" displayName=\"备注\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" displayName=\"扩展配置\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"defaultValue\" displayName=\"缺省值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:control\" displayName=\"控件\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:rootLevel\" displayName=\"根节点级别\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"relations\" displayName=\"关联列表\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"属性名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refEntityName\" displayName=\"关联对象\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"class-name\"/>\n" +
  "                            <valueExpr>\n" +
  "                                value.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refPropName\" displayName=\"关联属性名\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refDisplayName\" displayName=\"关联中文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ref-i18n-en:displayName\" displayName=\"关联英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"comment\" displayName=\"备注\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"orm:manyToManyPropName1\" displayName=\"多对多属性名1\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"orm:manyToManyPropName2\" displayName=\"多对多属性名2\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"orm:manyToManyDisplayName1\" displayName=\"多对多属性显示名1\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"orm:manyToManyDisplayName2\" displayName=\"多对多属性显示名2\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <!--\n" +
  "                         一般情况下to-one应该是子表指向父表。而在一对一关联时，reverseDepends=true表示是从父表指向子表。\n" +
  "                         -->\n" +
  "                        <field name=\"reverseDepends\" displayName=\"反向依赖\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"关联类型\">\n" +
  "                            <schema dict=\"core/entity-relation-type\"/>\n" +
  "                            <valueExpr>\n" +
  "                                value || 'to-one'\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ignoreDepends\" displayName=\"忽略依赖\">\n" +
  "                            <schema stdDomain=\"boolFlag\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:control\" displayName=\"控件\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refSet.sort\" displayName=\"排序条件\">\n" +
  "                            <valueExpr><![CDATA[\n" +
  "                                import io.nop.core.model.query.OrderBySqlParser;\n" +
  "\n" +
  "                                return OrderBySqlParser.INSTANCE.parseFromText(cell.location,value);\n" +
  "                         ]]></valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refSet.keyProp\" displayName=\"唯一标识\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"join\" displayName=\"关联条件\" list=\"true\" mandatory=\"true\">\n" +
  "                            <fields>\n" +
  "                                <field name=\"leftProp\" displayName=\"左属性\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"rightProp\" displayName=\"右属性\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"leftValue\" displayName=\"左值\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"rightValue\" displayName=\"右值\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "                            </fields>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"uniqueKeys\" displayName=\"唯一键列表\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"唯一键名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"columns\" displayName=\"字段列表\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"word-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"constraint\" displayName=\"数据库约束名\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"comment\" displayName=\"注释\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"tag-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"aliases\" displayName=\"别名列表\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"propPath\" displayName=\"属性路径\">\n" +
  "                            <schema stdDomain=\"prop-path\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"数据类型\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"tag-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"notGenCode\" displayName=\"不生成代码\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"computes\" displayName=\"计算属性列表\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"数据类型\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"tag-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"notGenCode\" displayName=\"不生成代码\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"getter\" displayName=\"读函数\">\n" +
  "                            <schema stdDomain=\"xpl\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"setter\" displayName=\"写函数\">\n" +
  "                            <schema stdDomain=\"xpl\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"args\" displayName=\"参数\" list=\"true\">\n" +
  "                            <fields>\n" +
  "                                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"type\" displayName=\"数据类型\">\n" +
  "                                    <schema stdDomain=\"generic-type\"/>\n" +
  "                                </field>\n" +
  "                            </fields>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>\n" +
  ""

///|
///文本常量 xmlmodel_text_214
let xmlmodel_text_214 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" defaultStripText=\"true\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"目录\" ignore=\"true\"/>\n" +
  "\n" +
  "        <sheet name=\"messages\" namePattern=\"msg.*\" field=\"messages\" list=\"true\" multiple=\"true\" multipleAsMap=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"value\"/>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "    </sheets>\n" +
  "</imp>\n" +
  ""

///|
///文本常量 xmlmodel_text_215
let xmlmodel_text_215 : String = "<state-machine x:schema=\"/nop/schema/biz/state-machine.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "               initial=\"init\" messageTypeProp=\"type\">\n" +
  "    <state id=\"init\">\n" +
  "        <on-entry>\n" +
  "            // send logon message to server\n" +
  "        </on-entry>\n" +
  "\n" +
  "        <transition event=\"recv_logonOk\" target=\"logon\" />\n" +
  "        <transition event=\"*\" target=\"error\" />\n" +
  "    </state>\n" +
  "\n" +
  "    <state id=\"logon\">\n" +
  "        <transition event=\"send_default\">\n" +
  "            <invoke>\n" +
  "                // send default message to server\n" +
  "            </invoke>\n" +
  "        </transition>\n" +
  "        <transition event=\"*\" target=\"error\" />\n" +
  "    </state>\n" +
  "\n" +
  "</state-machine>"

///|
///文本常量 xmlmodel_text_216
let xmlmodel_text_216 : String = "<codec x:schema=\"/nop/schema/record/packet-codec.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       lengthFieldLength=\"2\">\n" +
  "    <types>\n" +
  "        <type name=\"BaseMessage\" abstract=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"type\" type=\"int\" length=\"1\">\n" +
  "                    <schema dict=\"MessageType\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"MessageWithHeaders\" abstract=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"headers\" typeRef=\"Header\" repeatKind=\"fixed\">\n" +
  "\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Header\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" type=\"String\" codec=\"VLA\" mandatory=\"true\">\n" +
  "                    <schema maxLength=\"50\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"value\" type=\"String\" codec=\"VLA\" mandatory=\"true\">\n" +
  "                    <schema maxLength=\"200\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Request\" baseType=\"MessageWithHeaders\">\n" +
  "            <fields>\n" +
  "                <field name=\"id\" type=\"long\" length=\"8\" codec=\"u8be\" mandatory=\"true\"/>\n" +
  "                <field name=\"name\" type=\"String\" length=\"20\" codec=\"FLA\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Response\" baseType=\"MessageWithHeaders\">\n" +
  "            <fields>\n" +
  "                <field name=\"resultCode\" type=\"long\" length=\"8\" codec=\"u8be\"/>\n" +
  "                <field name=\"resultData\" type=\"String\" length=\"20\" codec=\"VLA\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Logon\" baseType=\"BaseMessage\">\n" +
  "            <fields>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"LogonOk\" baseType=\"BaseMessage\">\n" +
  "\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Error\">\n" +
  "\n" +
  "        </type>\n" +
  "    </types>\n" +
  "\n" +
  "    <dicts>\n" +
  "        <dict name=\"MessageType\" label=\"MessageType\" valueType=\"int\">\n" +
  "            <option code=\"Request\" value=\"1\" label=\"Request\"/>\n" +
  "            <option code=\"Response\" value=\"2\" label=\"Response\"/>\n" +
  "            <option code=\"Logon\" value=\"3\" label=\"Logon\"/>\n" +
  "            <option code=\"LogonOk\" value=\"4\" label=\"LogonOk\"/>\n" +
  "        </dict>\n" +
  "    </dicts>\n" +
  "</codec>"

///|
///文本常量 xmlmodel_text_217
let xmlmodel_text_217 : String = "<state-machine x:schema=\"/nop/schema/biz/state-machine.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "               messageTypeProp=\"type\" initial=\"init\">\n" +
  "    <state id=\"init\">\n" +
  "\n" +
  "    </state>\n" +
  "\n" +
  "    <state id=\"logon\">\n" +
  "\n" +
  "    </state>\n" +
  "\n" +
  "</state-machine>"

///|
///文本常量 xmlmodel_text_218
let xmlmodel_text_218 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:xpt=\"xpt\"\n" +
  "     x:extends=\"/nop/excel/imp/dict-support.imp.xml\"\n" +
  "     resultType=\"io.nop.record.model.RecordFileMeta\"\n" +
  "     templatePath=\"template.record-file.xlsx\" xdef=\"/nop/schema/record/record-file.xdef\" defaultStripText=\"true\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"目录\" ignore=\"true\"/>\n" +
  "\n" +
  "        <sheet name=\"配置\">\n" +
  "            <fields>\n" +
  "                <field name=\"ext:extends\" displayName=\"extends\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:appName\" displayName=\"appName\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:basePackageName\" displayName=\"basePackageName\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenGroupId\" displayName=\"maven.groupId\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenArtifactId\" displayName=\"maven.artifactId\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenVersion\" displayName=\"maven.version\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:platformVersion\" displayName=\"platformVersion\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:moduleName\" displayName=\"moduleName\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"文件结构\">\n" +
  "            <fields>\n" +
  "                <field name=\"header.typeRef\" displayName=\"文件头\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"body.typeRef\" displayName=\"文件体\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"body.repeatUntil\" displayName=\"判断文件体结束\">\n" +
  "                    <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(in,record,ctx)=>any\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"trailer.typeRef\" displayName=\"文件尾\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"doc\" displayName=\"说明\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"defaultCharset\" displayName=\"缺省字符集\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"defaultEndian\" displayName=\"缺省大小端\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"binary\" displayName=\"是否二进制文件\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"params\" displayName=\"参数列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"参数名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "                        <field name=\"type\" displayName=\"类型\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'M' || value == 'Y' || value == true || value == 'true'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.stdDomain\" displayName=\"标准域\">\n" +
  "                            <schema stdDomain=\"std-domain\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.domain\" displayName=\"数据域\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.dict\" displayName=\"字典\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"precision\" displayName=\"长度\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"scale\" displayName=\"小数位数\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"defaultValue\" displayName=\"缺省值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"comment\" displayName=\"备注\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" displayName=\"扩展配置\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"aggregates\" list=\"true\" displayName=\"汇总计算\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"变量名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"aggFunc\" displayName=\"汇总函数\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"prop\" displayName=\"来源属性\">\n" +
  "                            <schema stdDomain=\"prop-path\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"valueExpr\" displayName=\"计算表达式\">\n" +
  "                            <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(record,ctx)=>any\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"messageType\" namePattern=\".*\" field=\"types\" multiple=\"true\" keyProp=\"name\" sheetNameProp=\"name\">\n" +
  "            <normalizeFieldsExpr>\n" +
  "                <c:script><![CDATA[\n" +
  "\n" +
  "                ]]></c:script>\n" +
  "            </normalizeFieldsExpr>\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"对象名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"doc\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"template\" displayName=\"模板\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagsCodec\" displayName=\"字段位图编码器\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beforeRead\" displayName=\"读取前\">\n" +
  "                    <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(in,record,ctx)=>any\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"afterRead\" displayName=\"读取后\">\n" +
  "                    <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(in,record,ctx)=>any\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beforeWrite\" displayName=\"写入前\">\n" +
  "                    <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(out,record,ctx)=>any\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"afterWrite\" displayName=\"写入后\">\n" +
  "                    <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(out,record,ctx)=>any\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"fields\" displayName=\"字段列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'M' || value == 'Y' || value == true || value == 'true'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagIndex\" displayName=\"字段位图索引\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"字段名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"prop\" displayName=\"来源属性\">\n" +
  "                            <schema stdDomain=\"prop-path\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"doc\" displayName=\"备注\"/>\n" +
  "\n" +
  "                        <field name=\"length\" displayName=\"长度\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"类型\" xpt:formatExpr=\"\u{24}String.simplifyJavaType(cell.value)\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"typeRef\" displayName=\"记录类型\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"virtual\" displayName=\"虚拟\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"codec\" displayName=\"编码器\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"trim\" displayName=\"移除填充\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"charset\" displayName=\"字符集\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"padding\" displayName=\"填充字符\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"leftPad\" displayName=\"是否左填充\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"format\" displayName=\"格式\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"defaultValue\" displayName=\"缺省值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"exportExpr\" displayName=\"导出表达式\">\n" +
  "                            <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(record,ctx)=>any\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"parseExpr\" displayName=\"解析表达式\">\n" +
  "                            <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(in,record,ctx)=>any\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.stdDomain\" displayName=\"标准域\">\n" +
  "                            <schema stdDomain=\"std-domain\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.domain\" displayName=\"数据域\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.dict\" displayName=\"字典\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.pattern\" displayName=\"正则模式\">\n" +
  "                            <schema stdDomain=\"regex\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.min\" displayName=\"最小值\">\n" +
  "                            <schema stdDomain=\"double\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.max\" displayName=\"最大值\">\n" +
  "                            <schema stdDomain=\"double\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.precision\" displayName=\"精度\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.scale\" displayName=\"小数位数\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"lengthExpr\" displayName=\"长度表达式\">\n" +
  "                            <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(in,record,ctx)=>int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"content\" displayName=\"固定内容\">\n" +
  "                            <schema stdDomain=\"encoded-bytes\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"repeatKind\" displayName=\"重复模式\">\n" +
  "                            <schema dict=\"io.nop.record.model.FieldRepeatKind\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"repeatCountFieldName\" displayName=\"重复次数字段\">\n" +
  "                            <schema stdDomain=\"prop-path\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"switchOnRule\" displayName=\"子类型匹配规则\">\n" +
  "                            <schema stdDomain=\"peek-match-rule\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"switchOnExpr\" displayName=\"子类型选择表达式\">\n" +
  "                            <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(in,record,ctx)=>string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"switchOnField\" displayName=\"子类型选择\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"switchTypeMap\" displayName=\"子类型映射\"\n" +
  "                               xpt:formatExpr=\"\u{24}String.encodeStringMap(cell.v,'=',',')\">\n" +
  "                            <schema stdDomain=\"string-map\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_219
let xmlmodel_text_219 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <body>\n" +
  "        <fields>\n" +
  "            <field name=\"a\" type=\"int\" padding=\" \" length=\"5\"/>\n" +
  "            <field name=\"b\" type=\"String\" length=\"10\"/>\n" +
  "            <field name=\"end\" type=\"String\" content=\"0x0A\" />\n" +
  "        </fields>\n" +
  "    </body>\n" +
  "\n" +
  "    <pagination>\n" +
  "        <groupByExpr>\u{24}Math.floor(record.a/10)</groupByExpr>\n" +
  "        <aggregates>\n" +
  "            <aggregate name=\"sumA\" prop=\"a\" aggFunc=\"sum\"/>\n" +
  "        </aggregates>\n" +
  "\n" +
  "        <pageHeader>\n" +
  "            <template>Page Begin: {{index}}{{end}}</template>\n" +
  "            <fields>\n" +
  "                <field name=\"index\">\n" +
  "                    <exportExpr>aggState.pageIndex</exportExpr>\n" +
  "                </field>\n" +
  "                <field name=\"end\" content=\"0x0A\" />\n" +
  "            </fields>\n" +
  "        </pageHeader>\n" +
  "\n" +
  "        <pageFooter>\n" +
  "            <template>PageE End: sum={{sumA}}{{end}}</template>\n" +
  "            <fields>\n" +
  "                <field name=\"sumA\">\n" +
  "                    <exportExpr>sumA</exportExpr>\n" +
  "                </field>\n" +
  "                <field name=\"end\" content=\"0x0A\" />\n" +
  "            </fields>\n" +
  "        </pageFooter>\n" +
  "    </pagination>\n" +
  "</file>"

///|
///文本常量 xmlmodel_text_220
let xmlmodel_text_220 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Base\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\" supportStreaming=\"true\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "        <type name=\"Body\" baseType=\"Base\" length=\"20\">\n" +
  "            <fields>\n" +
  "                <field name=\"b\" type=\"String\" length=\"5\"/>\n" +
  "                <field name=\"c\" type=\"String\" length=\"5\" supportStreaming=\"true\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_221
let xmlmodel_text_221 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"10\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_222
let xmlmodel_text_222 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "    <types>\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\" terminator=\",\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_223
let xmlmodel_text_223 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Item\">\n" +
  "            <fields>\n" +
  "                <field name=\"i1\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"items\" typeRef=\"Item\" repeatKind=\"fixed\" length=\"15\"/>\n" +
  "                <field name=\"c\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_224
let xmlmodel_text_224 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Item\">\n" +
  "            <fields>\n" +
  "                <field name=\"i1\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"items\" typeRef=\"Item\" repeatKind=\"fixed\" length=\"15\" supportStreaming=\"true\"/>\n" +
  "                <field name=\"c\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_225
let xmlmodel_text_225 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <header typeRef=\"Header\"/>\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Header\">\n" +
  "            <readWhen>false</readWhen>\n" +
  "            <fields>\n" +
  "                <field name=\"mode\" type=\"String\" length=\"1\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_226
let xmlmodel_text_226 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"len\" type=\"String\" length=\"10\"/>\n" +
  "                <field name=\"data\" type=\"String\">\n" +
  "                    <lengthExpr>record.len</lengthExpr>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_227
let xmlmodel_text_227 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\">\n" +
  "            <lengthExpr>134217728</lengthExpr>\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_228
let xmlmodel_text_228 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\">\n" +
  "            <lengthExpr>5</lengthExpr>\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_229
let xmlmodel_text_229 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Inner\" length=\"5\">\n" +
  "            <fields>\n" +
  "                <field name=\"x\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Body\" length=\"10\">\n" +
  "            <fields>\n" +
  "                <field name=\"in\" typeRef=\"Inner\"/>\n" +
  "                <field name=\"y\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_230
let xmlmodel_text_230 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <header typeRef=\"Header\"/>\n" +
  "    <trailer typeRef=\"Trailer\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Header\">\n" +
  "            <fields>\n" +
  "                <field name=\"h1\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Trailer\">\n" +
  "            <fields>\n" +
  "                <field name=\"t1\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_231
let xmlmodel_text_231 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <pagination pageSize=\"2\">\n" +
  "        <pageFooter>\n" +
  "            <fields>\n" +
  "                <field name=\"cnt\" type=\"int\" length=\"2\" padding=\" \"/>\n" +
  "            </fields>\n" +
  "        </pageFooter>\n" +
  "        <aggregates>\n" +
  "            <aggregate name=\"cnt\" aggFunc=\"count\"/>\n" +
  "        </aggregates>\n" +
  "    </pagination>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"3\" padding=\" \"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_232
let xmlmodel_text_232 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\" length=\"5000\" rawVarName=\"raw\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5000\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_233
let xmlmodel_text_233 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\" length=\"5\" rawVarName=\"raw\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_234
let xmlmodel_text_234 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\" length=\"5000\" rawVarName=\"raw\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5000\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_235
let xmlmodel_text_235 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" binary=\"true\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\" length=\"20\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\"/>\n" +
  "                <field name=\"b\" type=\"String\" length=\"5\"/>\n" +
  "                <field name=\"c\" type=\"String\" length=\"5\" supportStreaming=\"true\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_236
let xmlmodel_text_236 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <header typeRef=\"Header\"/>\n" +
  "    <trailer typeRef=\"Trailer\"/>\n" +
  "\n" +
  "    <body typeRef=\"Body\" repeatKind=\"expr\">\n" +
  "        <repeatCountField type=\"int\" length=\"4\" padding=\" \"/>\n" +
  "    </body>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Header\">\n" +
  "            <fields>\n" +
  "                <field name=\"h1\" type=\"int\" padding=\" \" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Trailer\">\n" +
  "            <fields>\n" +
  "                <field name=\"t1\" type=\"int\" padding=\" \" length=\"5\"/>\n" +
  "                <field name=\"t2\" type=\"String\" length=\"10\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"header\" typeRef=\"Header\"/>\n" +
  "                <field name=\"rows\" typeRef=\"Item\" repeatKind=\"expr\" supportStreaming=\"true\">\n" +
  "                    <repeatCountField type=\"int\" length=\"4\"/>\n" +
  "                </field>\n" +
  "                <field name=\"footer\" typeRef=\"Trailer\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Item\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"int\" length=\"5\"/>\n" +
  "                <field name=\"b\" type=\"int\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "\n" +
  "</file>"

///|
///文本常量 xmlmodel_text_237
let xmlmodel_text_237 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Body\">\n" +
  "            <readWhen>true</readWhen>\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_238
let xmlmodel_text_238 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <header typeRef=\"Header\"/>\n" +
  "    <body typeRef=\"Body\"/>\n" +
  "\n" +
  "    <types>\n" +
  "        <type name=\"Header\">\n" +
  "            <fields>\n" +
  "                <field name=\"mode\" type=\"String\" length=\"1\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Item\">\n" +
  "            <readWhen>mode == '1'</readWhen>\n" +
  "            <fields>\n" +
  "                <field name=\"i1\" type=\"String\" length=\"5\"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "\n" +
  "        <type name=\"Body\">\n" +
  "            <fields>\n" +
  "                <field name=\"a\" type=\"String\" length=\"5\">\n" +
  "                    <readWhen>mode == '1'</readWhen>\n" +
  "                </field>\n" +
  "                <field name=\"b\" type=\"String\" length=\"5\"/>\n" +
  "                <field name=\"c\" type=\"String\" length=\"5\">\n" +
  "                    <transformIn>value + 'X'</transformIn>\n" +
  "                    <transformOut>value + 'O'</transformOut>\n" +
  "                </field>\n" +
  "                <field name=\"d\" type=\"String\" length=\"5\">\n" +
  "                    <parseExpr>input.readFully(5)</parseExpr>\n" +
  "                </field>\n" +
  "                <field name=\"e\" type=\"String\" length=\"5\">\n" +
  "                    <readWhen>record.d.trim() != 'off'</readWhen>\n" +
  "                </field>\n" +
  "                <field name=\"f\" type=\"String\" length=\"5\" supportStreaming=\"true\">\n" +
  "                    <readWhen>mode == '1'</readWhen>\n" +
  "                </field>\n" +
  "                <field name=\"g\" typeRef=\"Item\"/>\n" +
  "                <field name=\"h\" type=\"String\" length=\"5\"/>\n" +
  "                <field name=\"items\" typeRef=\"Item\" repeatKind=\"expr\">\n" +
  "                    <repeatCountField type=\"int\" length=\"1\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "</file>\n" +
  ""

///|
///文本常量 xmlmodel_text_239
let xmlmodel_text_239 : String = "<codec x:schema=\"/nop/schema/record/packet-codec.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       lengthFieldLength=\"2\">\n" +
  "    <types>\n" +
  "        <type name=\"default\">\n" +
  "            <fields>\n" +
  "                <field name=\"id\" type=\"long\" length=\"8\" codec=\"u8be\"/>\n" +
  "                <field name=\"name\" type=\"String\" length=\"20\" padding=\" \"/>\n" +
  "            </fields>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "\n" +
  "    <decodeTypeDecider>\n" +
  "        return 'default';\n" +
  "    </decodeTypeDecider>\n" +
  "</codec>"

///|
///文本常量 xmlmodel_text_240
let xmlmodel_text_240 : String = "<file x:schema=\"/nop/schema/record/record-file.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <body>\n" +
  "        <fields>\n" +
  "            <field name=\"a\" type=\"int\" padding=\" \" length=\"5\"/>\n" +
  "            <field name=\"b\" type=\"String\" length=\"10\"/>\n" +
  "        </fields>\n" +
  "    </body>\n" +
  "</file>"

///|
///文本常量 xmlmodel_text_241
let xmlmodel_text_241 : String = "<record x:schema=\"/nop/schema/record/record-template.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <template>{\"a\":\u{24}{a}}</template>\n" +
  "    <fields>\n" +
  "        <field name=\"a\" type=\"int\" mandatory=\"true\" defaultValue=\"1\"/>\n" +
  "        <!-- optional 字段：变量未提供时跳过注入，模板未引用则不参与渲染 -->\n" +
  "        <field name=\"b\" type=\"String\" optional=\"true\"/>\n" +
  "    </fields>\n" +
  "</record>\n" +
  ""

///|
///文本常量 xmlmodel_text_242
let xmlmodel_text_242 : String = "<record x:schema=\"/nop/schema/record/record-template.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <template>{\"a\":\u{24}{a},\"dbl\":\u{24}{dbl}}</template>\n" +
  "    <fields>\n" +
  "        <field name=\"a\" type=\"int\" mandatory=\"true\"/>\n" +
  "        <field name=\"dbl\" type=\"int\">\n" +
  "            <!-- xpl 域的文本内容按完整表达式编译，字段 generator 先于模板求值 -->\n" +
  "            <generator>c * 2</generator>\n" +
  "        </field>\n" +
  "    </fields>\n" +
  "</record>\n" +
  ""

///|
///文本常量 xmlmodel_text_243
let xmlmodel_text_243 : String = "<record x:schema=\"/nop/schema/record/record-template.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <template>{\"x\":\u{24}{x}}</template>\n" +
  "    <fields>\n" +
  "        <field name=\"x\" type=\"int\" mandatory=\"true\"/>\n" +
  "    </fields>\n" +
  "</record>\n" +
  ""

///|
///文本常量 xmlmodel_text_244
let xmlmodel_text_244 : String = "<record x:schema=\"/nop/schema/record/record-template.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <template>{\"a\":\u{24}{a}}</template>\n" +
  "    <fields>\n" +
  "        <field name=\"a\" type=\"int\" mandatory=\"true\"/>\n" +
  "    </fields>\n" +
  "    <!-- 记录级 generator：表达式形式返回补充字段（plan 2306 项 38 死代码探针） -->\n" +
  "    <generator>({\"extra\": a + 1})</generator>\n" +
  "</record>\n" +
  ""

///|
///文本常量 xmlmodel_text_245
let xmlmodel_text_245 : String = "<page>\n" +
  "    <x:gen-extends>\n" +
  "        <c:include src=\"/nop/test/pages/gen-page.xpl\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <body>\n" +
  "        <form name=\"frm\">\n" +
  "            <body>\n" +
  "                <button id=\"other\"/>\n" +
  "            </body>\n" +
  "        </form>\n" +
  "\n" +
  "        <div>\n" +
  "            <body>\n" +
  "                <text>zzz</text>\n" +
  "                <button/>\n" +
  "\n" +
  "            </body>\n" +
  "        </div>\n" +
  "    </body>\n" +
  "</page>"

///|
///文本常量 xmlmodel_text_246
let xmlmodel_text_246 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:xpt=\"xpt\"\n" +
  "     x:extends=\"/nop/excel/imp/dict-support.imp.xml\"\n" +
  "     resultType=\"io.nop.record_mapping.model.RecordMappingDefinitions\"\n" +
  "     templatePath=\"template.record-mappings.xlsx\" xdef=\"/nop/schema/record/record-mapping.xdef\" defaultStripText=\"true\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"目录\" ignore=\"true\"/>\n" +
  "\n" +
  "        <sheet name=\"配置\" ignore=\"true\"/>\n" +
  "\n" +
  "        <sheet name=\"RecordMapping\" namePattern=\".*\" field=\"mappings\" multiple=\"true\" keyProp=\"name\">\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"fromClass\" displayName=\"来源类型\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beforeMapping\" displayName=\"映射前\">\n" +
  "                    <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(source,target,ctx)=>void\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"afterMapping\" displayName=\"映射后\">\n" +
  "                    <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(source,target,ctx)=>void\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"fields\" displayName=\"字段映射列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'M' || value == 'Y' || value == true || value == 'true'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"from\" displayName=\"来源字段\">\n" +
  "                            <schema stdDomain=\"prop-path\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"目标字段\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"prop-path\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"备注\"/>\n" +
  "\n" +
  "                        <field name=\"defaultValue\" displayName=\"缺省值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"computeExpr\" displayName=\"计算表达式\">\n" +
  "                            <schema stdDomain=\"xpl-fn\" stdDomainOptions=\"(source,target,ctx)=>any\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"mapping\" displayName=\"映射规则\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"itemMapping\" displayName=\"子项目映射规则\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"valueMapper\" displayName=\"值映射\">\n" +
  "                            <schema stdDomain=\"value-mapper\" type=\"String\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"类型\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.stdDomain\" displayName=\"标准域\">\n" +
  "                            <schema stdDomain=\"std-domain\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.domain\" displayName=\"数据域\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.dict\" displayName=\"字典\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.pattern\" displayName=\"正则模式\">\n" +
  "                            <schema stdDomain=\"regex\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.min\" displayName=\"最小值\">\n" +
  "                            <schema stdDomain=\"double\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.max\" displayName=\"最大值\">\n" +
  "                            <schema stdDomain=\"double\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.precision\" displayName=\"精度\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.scale\" displayName=\"小数位数\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>\n" +
  ""

///|
///文本常量 xmlmodel_text_247
let xmlmodel_text_247 : String = "<model x:schema=\"/test/macro/test-macro-gen.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:batch=\"batch\">\n" +
  "    <x:pre-parse>\n" +
  "        <c:script>\n" +
  "            const task = _dsl_root.childByTag('batch:task');\n" +
  "            _dsl_root.removeChild(task);\n" +
  "\n" +
  "            const count = task.childByTag('steps').getChildCount();\n" +
  "\n" +
  "            assign('metaChildCount', count);\n" +
  "        </c:script>\n" +
  "    </x:pre-parse>\n" +
  "\n" +
  "    <batch:task>\n" +
  "        <steps>\n" +
  "            <xpl id=\"step1\">\n" +
  "                <source>\n" +
  "                    <c:log info=\"ss\"/>\n" +
  "                </source>\n" +
  "            </xpl>\n" +
  "        </steps>\n" +
  "    </batch:task>\n" +
  "\n" +
  "    <filter>\n" +
  "        <eq name=\"count\" value=\"#{metaChildCount}\" />\n" +
  "    </filter>\n" +
  "</model>"

///|
///文本常量 xmlmodel_text_248
let xmlmodel_text_248 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-chain x:schema=\"/test/test-constraints-child.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <items>\n" +
  "        <item name=\"a\"/>\n" +
  "        <item name=\"b\"/>\n" +
  "    </items>\n" +
  "</constraint-chain>\n" +
  ""

///|
///文本常量 xmlmodel_text_249
let xmlmodel_text_249 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-chain x:schema=\"/test/test-constraints-child.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <items>\n" +
  "        <item name=\"dup\"/>\n" +
  "        <item name=\"dup\"/>\n" +
  "    </items>\n" +
  "</constraint-chain>\n" +
  ""

///|
///文本常量 xmlmodel_text_250
let xmlmodel_text_250 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/test/test-constraints.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"i1\" code=\"c1\" kind=\"normal\" a=\"1\"/>\n" +
  "                <item name=\"i2\" code=\"c2\" kind=\"special\" b=\"1\" ref=\"r1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "        <group name=\"g2\">\n" +
  "            <items>\n" +
  "                <item name=\"i3\" code=\"c1\" kind=\"normal\" b=\"1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_251
let xmlmodel_text_251 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/test/test-constraints.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"i1\" code=\"c1\" kind=\"normal\" a=\"1\"/>\n" +
  "                <item name=\"i2\" code=\"c2\" kind=\"special\" b=\"1\" ref=\"r1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "        <group name=\"g2\">\n" +
  "            <items>\n" +
  "                <item name=\"i1\" code=\"c3x\" kind=\"normal\" b=\"1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_252
let xmlmodel_text_252 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/test/test-constraints.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"i1\" code=\"c1\" kind=\"normal\" a=\"1\" b=\"2\"/>\n" +
  "                <item name=\"i2\" code=\"c2\" kind=\"special\" b=\"1\" ref=\"r1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "        <group name=\"g2\">\n" +
  "            <items>\n" +
  "                <item name=\"i3\" code=\"c3\" kind=\"normal\" b=\"1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_253
let xmlmodel_text_253 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/test/test-constraints.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"i1\" code=\"c1\" kind=\"normal\"/>\n" +
  "                <item name=\"i2\" code=\"c2\" kind=\"special\" b=\"1\" ref=\"r1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "        <group name=\"g2\">\n" +
  "            <items>\n" +
  "                <item name=\"i3\" code=\"c3\" kind=\"normal\" b=\"1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_254
let xmlmodel_text_254 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/test/test-constraints.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"i1\" code=\"c1\" kind=\"normal\" a=\"1\"/>\n" +
  "                <item name=\"i2\" code=\"c2\" kind=\"special\" b=\"1\" ref=\"r1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "        <group name=\"g2\">\n" +
  "            <items>\n" +
  "                <item name=\"i3\" code=\"c3\" kind=\"normal\" b=\"1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_255
let xmlmodel_text_255 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<ref-test x:schema=\"/test/test-constraints-ref.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <steps>\n" +
  "        <step name=\"s1\" depends=\"s2\"/>\n" +
  "        <step name=\"s2\"/>\n" +
  "    </steps>\n" +
  "</ref-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_256
let xmlmodel_text_256 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/test/test-constraints.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"i1\" code=\"c1\" kind=\"normal\" a=\"1\"/>\n" +
  "                <item name=\"i2\" code=\"c2\" kind=\"special\" b=\"1\" ref=\"r1\" alt=\"x\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "        <group name=\"g2\">\n" +
  "            <items>\n" +
  "                <item name=\"i3\" code=\"c3\" kind=\"normal\" b=\"1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_257
let xmlmodel_text_257 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/test/test-constraints.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"i1\" code=\"c1\" kind=\"normal\" a=\"1\"/>\n" +
  "                <item name=\"i2\" code=\"c2\" kind=\"special\" b=\"1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "        <group name=\"g2\">\n" +
  "            <items>\n" +
  "                <item name=\"i3\" code=\"c3\" kind=\"normal\" b=\"1\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_258
let xmlmodel_text_258 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<sibling-test x:schema=\"/test/test-constraints-siblings.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"same\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "        <group name=\"g2\">\n" +
  "            <items>\n" +
  "                <item name=\"same\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</sibling-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_259
let xmlmodel_text_259 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<sibling-test x:schema=\"/test/test-constraints-siblings.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <groups>\n" +
  "        <group name=\"g1\">\n" +
  "            <items>\n" +
  "                <item name=\"dup\"/>\n" +
  "                <item name=\"dup\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</sibling-test>\n" +
  ""

///|
///文本常量 xmlmodel_text_260
let xmlmodel_text_260 : String = "<designer x:schema=\"/nop/schema/designer/graph-designer.xdef\" editorType=\"oa-flow\"\n" +
  "          xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:v=\"v\">\n" +
  "\n" +
  "    <imports>\n" +
  "        <import name=\"NodeTitleShell\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "        <import name=\"NodeContent\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "        <import name=\"ContentPlaceholder\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "        <import name=\"NodeTitle\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "    </imports>\n" +
  "\n" +
  "    <nodes>\n" +
  "        <node name=\"start\" icon=\"start-node\" kind=\"start\" label=\"Start\">\n" +
  "            <template>\n" +
  "                <NodeTitleShell\n" +
  "                        className=\"node-title start-node-title\"\n" +
  "                        v:style=\"{backgroundColor: material.color}\">\n" +
  "                    {{ t(material.label || '')}}\n" +
  "                </NodeTitleShell>\n" +
  "                <NodeContent className=\"content\">\n" +
  "                    <ContentPlaceholder v:text=\"t(material.info)\"/>\n" +
  "                    <i class=\"fas fa-angle-right arrow\"/>\n" +
  "                </NodeContent>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"EndNode\" icon=\"end-node\" label=\"Finish\" kind=\"end\">\n" +
  "            <template>\n" +
  "                <EndNodeContainer>\n" +
  "                    <div class=\"end-node-circle\"/>\n" +
  "                    <div class=\"end-node-text\">@i18n:graph-designer.end-node</div>\n" +
  "                </EndNodeContainer>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"approver\" label=\"Approver\">\n" +
  "            <template>\n" +
  "                <NodeTitle\n" +
  "                        v:node=\"node\"\n" +
  "                        v:material=\"material\"\n" +
  "                        v:closable=\"editable &amp;&amp; material.deletable\"\n" +
  "                        v:editable=\"editable\"\n" +
  "                />\n" +
  "                <NodeContent className=\"content\">\n" +
  "                    <ContentPlaceholder v:text=\"t(material.info)\"/>\n" +
  "                    <i class=\"fas fa-angle-right arrow\"/>\n" +
  "                </NodeContent>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"notifier\" base=\"approver\" label=\"Notifier\"/>\n" +
  "\n" +
  "        <node name=\"condition\" kind=\"condition\" label=\"Condition\">\n" +
  "            <template>\n" +
  "                <ConditionNodeTitle v:node=\"node\" v:parent=\"parent\" v:index=\"index\" v:editable=\"editable\"/>\n" +
  "                <NodeContent className=\"content\">\n" +
  "                    <ContentPlaceholder v:text=\"t('pleaseSetCondition')\" />\n" +
  "                </NodeContent>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "    </nodes>\n" +
  "</designer>"

///|
///文本常量 xmlmodel_text_261
let xmlmodel_text_261 : String = "<root x:schema=\"/test/test-body-type-map.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <resources>\n" +
  "        <resource id=\"test\" url=\"/a.html\"/>\n" +
  "    </resources>\n" +
  "</root>"

///|
///文本常量 xmlmodel_text_262
let xmlmodel_text_262 : String = "<transform x:schema=\"/nop/schema/xt.xdef\"\n" +
  "           xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "           xmlns:xt=\"/nop/schema/xt.xdef\">\n" +
  "    <template id=\"t\">\n" +
  "        <fromImport/>\n" +
  "    </template>\n" +
  "</transform>\n" +
  ""

///|
///文本常量 xmlmodel_text_263
let xmlmodel_text_263 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"template.api.xlsx\" xmlns:c=\"c\" xmlns:xpt=\"xpt\"\n" +
  "     xdef=\"/nop/schema/api.xdef\">\n" +
  "\n" +
  "    <xpt:beforeExpand><![CDATA[\n" +
  "        import io.nop.ooxml.xlsx.output.XlsxGenHelper;\n" +
  "\n" +
  "        let index = 1;\n" +
  "        const mapping = {}\n" +
  "        for(let msg of entity.messages){\n" +
  "            let name = XlsxGenHelper.normalizeSheetName(msg.name, index++, workbook);\n" +
  "            mapping[msg.name] = name\n" +
  "        }\n" +
  "        assign(\"sheetNameMapping\",mapping);\n" +
  "    ]]></xpt:beforeExpand>\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"目录\" ignore=\"true\"/>\n" +
  "        <sheet name=\"配置\">\n" +
  "            <fields>\n" +
  "                <field name=\"ext:appName\" displayName=\"appName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:serviceModuleName\" displayName=\"serviceModuleName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:servicePackageName\" displayName=\"servicePackageName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"package-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"apiPackageName\" displayName=\"apiPackageName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"package-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:apiModuleName\" displayName=\"apiModuleName\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:proxyModuleName\" displayName=\"proxyModuleName\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenGroupId\" displayName=\"maven.groupId\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenArtifactId\" displayName=\"maven.artifactId\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenVersion\" displayName=\"maven.version\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:platformVersion\" displayName=\"platformVersion\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:moduleId\" displayName=\"moduleId\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"域定义\" field=\"domains\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDomain\" displayName=\"标准域\">\n" +
  "                    <schema stdDomain=\"std-domain\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdSqlType\" displayName=\"数据类型\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"std-sql-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDataType\" displayName=\"Java类型\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"precision\" displayName=\"长度\">\n" +
  "                    <schema stdDomain=\"int-size\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"scale\" displayName=\"小数位数\">\n" +
  "                    <schema stdDomain=\"scale\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"字典定义\" field=\"dicts\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"label\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"valueType\" displayName=\"值类型\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:label\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"options\" displayName=\"字典项\" mandatory=\"true\" keyProp=\"value\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"value\" displayName=\"值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"label\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"code\" displayName=\"代码\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:label\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"服务定义\" field=\"services\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"服务名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <!--\n" +
  "                服务对象名对应于后台NopGraphQL的BizModel名称，而服务名则用于生成biz文件，java服务类名等\n" +
  "                -->\n" +
  "                <field name=\"bizObjName\" displayName=\"服务对象名\">\n" +
  "                    <schema stdDomain=\"var-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"methods\" displayName=\"方法列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"方法名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"mutation\" displayName=\"变更\" xpt:formatExpr=\"cell.value ? 'Y': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'Y'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"restPath\" displayName=\"服务链接\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"requestMessage\" displayName=\"请求消息\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"class-name\"/>\n" +
  "                            <xpt:linkExpr>\"ref:\"+cell.value.\u{24}simpleClassName() + '!A1'</xpt:linkExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"responseMessage\" displayName=\"响应消息\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                            <xpt:linkExpr>!cell.value || cell.value?.toString()?.contains('>') ? null:\n" +
  "                                \"ref:\"+cell.value.toString().\u{24}simpleClassName()+'!A1'\n" +
  "                            </xpt:linkExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" displayName=\"扩展配置\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ext:source\" displayName=\"实现代码\">\n" +
  "                            <schema stdDomain=\"xml\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"消息定义\" namePattern=\".*\" field=\"messages\" multiple=\"true\" keyProp=\"name\" sheetNameProp=\"name\">\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"对象名\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        record.className = value.\u{24}fullClassName(rootRecord['apiPackageName'] + '.beans');\n" +
  "                        return value\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"example\" displayName=\"样例\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"fields\" displayName=\"字段列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        <c:script><![CDATA[\n" +
  "                    const beanPackage = rootRecord['apiPackageName']+'.beans';\n" +
  "                    record.schema.type.resolveClassName(typeName=> typeName.\u{24}normalizeClassName(beanPackage,true));\n" +
  "                ]]></c:script>\n" +
  "                    </normalizeFieldsExpr>\n" +
  "\n" +
  "                    <fields>\n" +
  "                        <field name=\"propId\" displayName=\"编号\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'M' || value == 'Y'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"字段名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:show\" displayName=\"显示\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"defaultValue\" displayName=\"缺省值\" />\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"schema.domain\" displayName=\"数据域\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"schema.type\" displayName=\"类型\" mandatory=\"true\" xpt:formatExpr=\"cell.value?.toString()?.\u{24}simplifyJavaType()\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"schema.precision\" displayName=\"长度\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"schema.scale\" displayName=\"小数位数\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"schema.dict\" displayName=\"字典\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"description\" displayName=\"备注\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" displayName=\"扩展配置\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:control\" displayName=\"控件\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>\n" +
  ""

///|
///文本常量 xmlmodel_text_264
let xmlmodel_text_264 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:xpt=\"xpt\"\n" +
  "     templatePath=\"template.orm.xlsx\" xdef=\"/nop/schema/orm/orm.xdef\"\n" +
  "     resultType=\"io.nop.orm.model.OrmModel\" defaultStripText=\"true\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"目录\" ignore=\"true\"/>\n" +
  "        <sheet name=\"配置\" alias=\"Configuration\">\n" +
  "            <fields>\n" +
  "                <field name=\"ext:extends\" displayName=\"extends\" alias=\"Extends\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:registerShortName\" displayName=\"registerShortName\" alias=\"Register Short Name\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:appName\" displayName=\"appName\" alias=\"Application Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:entityPackageName\" displayName=\"entityPackageName\" alias=\"Entity Package Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:basePackageName\" displayName=\"basePackageName\" alias=\"Base Package Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenGroupId\" displayName=\"maven.groupId\" alias=\"Maven Group Id\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenArtifactId\" displayName=\"maven.artifactId\" alias=\"Maven Artifact Id\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:mavenVersion\" displayName=\"maven.version\" alias=\"Maven Version\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:platformVersion\" displayName=\"platformVersion\" alias=\"Platform Version\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:useStdSysFields\" displayName=\"useStdSysFields\" alias=\"Use Standard System Fields\"/>\n" +
  "\n" +
  "                <field name=\"ext:dialect\" displayName=\"dialect\" alias=\"Dialect\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:moduleName\" displayName=\"moduleName\" alias=\"Module Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:deltaDir\" displayName=\"deltaDir\" alias=\"Delta Directory\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:useCoreModule\" displayName=\"useCoreModule\" alias=\"Use Core Module\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:disableWebModule\" displayName=\"disableWebModule\" alias=\"Disable Web Module\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:allowIdAsColName\" displayName=\"allowIdAsColName\" alias=\"Allow Id As Column Name\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"域定义\" field=\"domains\" list=\"true\" alias=\"Domain Definitions\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\" alias=\"Name\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDomain\" displayName=\"标准域\" alias=\"StdDomain\">\n" +
  "                    <schema stdDomain=\"std-domain\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdSqlType\" displayName=\"数据类型\" mandatory=\"true\" alias=\"StdSqlType\">\n" +
  "                    <schema stdDomain=\"std-sql-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDataType\" displayName=\"Java类型\" alias=\"StdDataType\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"precision\" displayName=\"长度\" alias=\"Precision\">\n" +
  "                    <schema stdDomain=\"int-size\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"scale\" displayName=\"小数位数\" alias=\"Scale\">\n" +
  "                    <schema stdDomain=\"scale\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"字典定义\" field=\"dicts\" list=\"true\" alias=\"Dictionary Definitions\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\" alias=\"Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"label\" displayName=\"中文名\" mandatory=\"true\" alias=\"Chinese Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"valueType\" displayName=\"值类型\" alias=\"Value Type\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:label\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\" alias=\"Description\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"options\" displayName=\"字典项\" mandatory=\"true\" keyProp=\"value\" list=\"true\" alias=\"Dictionary Items\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"value\" displayName=\"值\" alias=\"Value\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"label\" displayName=\"名称\" mandatory=\"true\" alias=\"Label\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"code\" displayName=\"代码\" alias=\"Code\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:label\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\" alias=\"Description\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"entity\" namePattern=\".*\" field=\"entities\" multiple=\"true\" keyProp=\"name\" sheetNameProp=\"tableName\" >\n" +
  "            <normalizeFieldsExpr>\n" +
  "                <c:script><![CDATA[\n" +
  "                    if(rootRecord['ext:registerShortName'])\n" +
  "                        record.registerShortName = true;\n" +
  "\n" +
  "                    if(!record.name){\n" +
  "                        record.name = record.tableName.\u{24}camelCase(true).\u{24}fullClassName(rootRecord['ext:entityPackageName']);\n" +
  "                    }\n" +
  "\n" +
  "                    if(record.tagSet?.contains('cache'))\n" +
  "                        record.useGlobalCache = true;\n" +
  "\n" +
  "                    if(record.tagSet?.contains('kv-table'))\n" +
  "                        record.kvTable = true;\n" +
  "\n" +
  "                    if(record.tagSet?.contains('not-gen') || record.tagSet?.contains('del'))\n" +
  "                        record.notGenCode = true;\n" +
  "\n" +
  "                    record.columns.forEach(col=>{\n" +
  "                        if(col.tagSet?.contains('not-gen') || col.tagSet?.contains('del'))\n" +
  "                           col.notGenCode = true;\n" +
  "\n" +
  "                        if(col.name == 'id_' and col.primary and rootRecord['ext:allowIdAsColName'])\n" +
  "                          col.name = 'id'\n" +
  "\n" +
  "                        const domain = col.domain;\n" +
  "                        if(!domain) return;\n" +
  "                        if(domain == 'version'){\n" +
  "                            record.versionProp = col.name;\n" +
  "                        }else if(domain == 'createTime'){\n" +
  "                            record.createTimeProp = col.name;\n" +
  "                        }else if(domain == 'createdBy'){\n" +
  "                            record.createrProp = col.name;\n" +
  "                        }else if(domain == 'updateTime'){\n" +
  "                            record.updateTimeProp = col.name;\n" +
  "                        }else if(domain == 'updatedBy'){\n" +
  "                            record.updaterProp = col.name;\n" +
  "                        }else if(domain == 'delFlag'){\n" +
  "                            record.deleteFlagProp = col.name;\n" +
  "                            record.useLogicalDelete = true;\n" +
  "                        }else if(domain == 'delVersion'){\n" +
  "                            record.deleteVersionProp = col.name;\n" +
  "                            record.useLogicalDelete = true;\n" +
  "                        }else if(domain == 'tenant'){\n" +
  "                            record.tenantProp = col.name;\n" +
  "                            record.useTenant = true;\n" +
  "                        }else if(domain == 'shard'){\n" +
  "                            record.shardProp = col.name;\n" +
  "                            record.useShard = true;\n" +
  "                        }\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "            </normalizeFieldsExpr>\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"tableName\" displayName=\"表名\" mandatory=\"true\" alias=\"Table Name\">\n" +
  "                    <schema stdDomain=\"prop-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"name\" displayName=\"对象名\" alias=\"Object Name\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        value?.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tableView\" displayName=\"是否视图\" alias=\"Is View\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"className\" displayName=\"类名\" alias=\"Class Name\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        value?.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:baseClass\" displayName=\"基类\" alias=\"Base Class\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        value?.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\" alias=\"Chinese Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\" alias=\"Tags\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"biz:moduleId\" displayName=\"所属模块\" alias=\"Module\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"comment\" displayName=\"备注\" alias=\"Comment\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"querySpace\" displayName=\"查询空间\" alias=\"Query Space\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:minPropId\" displayName=\"propId的起始值\" alias=\"Min Prop Id\">\n" +
  "                    <schema stdDomain=\"int\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"columns\" displayName=\"字段列表\" list=\"true\" keyProp=\"name\" alias=\"Column List\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        if(!record.name){\n" +
  "                        // id被保留为系统自动生成的主键名，因此不会作为字段名\n" +
  "                        record.name = record.code.\u{24}colCodeToPropName()\n" +
  "                        }\n" +
  "                    </normalizeFieldsExpr>\n" +
  "                    <fields>\n" +
  "                        <field name=\"propId\" displayName=\"编号\" mandatory=\"true\" alias=\"Prop Id\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"primary\" displayName=\"主键\" xpt:formatExpr=\"cell.value ? 'PK' : ''\" alias=\"Primary Key\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'PK' || value == 'Y' || value == true\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\" alias=\"Mandatory\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'M' || value == 'Y' || value == true\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"code\" displayName=\"字段名\" mandatory=\"true\" alias=\"Code\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"属性名\" alias=\"Name\"\n" +
  "                               xpt:formatExpr=\"cell.value == cell.rp?.ev?.code?.\u{24}colCodeToPropName()?'':cell.value\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:show\" displayName=\"显示\" alias=\"Show\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\" alias=\"Chinese Name\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\" alias=\"English Name\"/>\n" +
  "\n" +
  "                        <field name=\"domain\" displayName=\"数据域\" alias=\"Domain\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"stdDomain\" displayName=\"标准域\" alias=\"StdDomain\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"stdSqlType\" displayName=\"类型\" mandatory=\"true\" alias=\"StdSqlType\">\n" +
  "                            <schema stdDomain=\"std-sql-type\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"precision\" displayName=\"长度\" alias=\"Precision\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"scale\" displayName=\"小数位数\" alias=\"Scale\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"ext:dict\" displayName=\"字典\" alias=\"Dictionary\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\" alias=\"Tags\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"comment\" displayName=\"备注\" alias=\"Comment\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" displayName=\"扩展配置\" virtual=\"true\" alias=\"Ext Config\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"defaultValue\" displayName=\"缺省值\" alias=\"Default Value\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:control\" displayName=\"控件\" alias=\"Control\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:rootLevel\" displayName=\"根节点级别\" alias=\"Root Level\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"relations\" displayName=\"关联列表\" list=\"true\" alias=\"Relation List\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"属性名\" mandatory=\"true\" alias=\"Name\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\" alias=\"Tags\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refEntityName\" displayName=\"关联对象\" mandatory=\"true\" alias=\"Ref Entity Name\">\n" +
  "                            <schema stdDomain=\"class-name\"/>\n" +
  "                            <valueExpr>\n" +
  "                                value.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refPropName\" displayName=\"关联属性名\" alias=\"Ref Property Name\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" alias=\"Chinese Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refDisplayName\" displayName=\"关联中文名\" alias=\"Ref Chinese Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ref-i18n-en:displayName\" displayName=\"关联英文名\" alias=\"Ref English Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"comment\" displayName=\"备注\" alias=\"Comment\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"orm:manyToManyPropName1\" displayName=\"多对多属性名1\" alias=\"Many-to-Many Property Name 1\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"orm:manyToManyPropName2\" displayName=\"多对多属性名2\" alias=\"Many-to-Many Property Name 2\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"orm:manyToManyDisplayName1\" displayName=\"多对多属性显示名1\" alias=\"Many-to-Many Display Name 1\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"orm:manyToManyDisplayName2\" displayName=\"多对多属性显示名2\" alias=\"Many-to-Many Display Name 2\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <!--\n" +
  "                         一般情况下to-one应该是子表指向父表。而在一对一关联时，reverseDepends=true表示是从父表指向子表。\n" +
  "                         -->\n" +
  "                        <field name=\"reverseDepends\" displayName=\"反向依赖\" alias=\"Reverse Depends\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"关联类型\" alias=\"Relation Type\">\n" +
  "                            <schema dict=\"core/entity-relation-type\"/>\n" +
  "                            <valueExpr>\n" +
  "                                value || 'to-one'\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ignoreDepends\" displayName=\"忽略依赖\" alias=\"Ignore Depends\">\n" +
  "                            <schema stdDomain=\"boolFlag\"/>\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev.type == 'to-one' ? cell.rp.ev.ignoreDepends : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:control\" displayName=\"控件\" alias=\"Control\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refSet.sort\" displayName=\"排序条件\" alias=\"Sort Condition\">\n" +
  "                            <valueExpr><![CDATA[\n" +
  "                                import io.nop.core.model.query.OrderBySqlParser;\n" +
  "\n" +
  "                                return OrderBySqlParser.INSTANCE.parseFromText(cell.location,value);\n" +
  "                         ]]></valueExpr>\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev.type == 'to-one' ? cell.rp.ev.refSet?.sort : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refSet.keyProp\" displayName=\"唯一标识\" alias=\"Unique Identifier\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev.type == 'to-one' ? cell.rp.ev.refSet?.keyProp : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"join\" displayName=\"关联条件\" list=\"true\" mandatory=\"true\" alias=\"Join Condition\">\n" +
  "                            <fields>\n" +
  "                                <field name=\"leftProp\" displayName=\"左属性\" alias=\"Left Property\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"rightProp\" displayName=\"右属性\" alias=\"Right Property\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"leftValue\" displayName=\"左值\" alias=\"Left Value\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"rightValue\" displayName=\"右值\" alias=\"Right Value\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "                            </fields>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"uniqueKeys\" displayName=\"唯一键列表\" list=\"true\" alias=\"Unique Key List\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"唯一键名\" mandatory=\"true\" alias=\"Name\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"columns\" displayName=\"字段列表\" mandatory=\"true\" alias=\"Columns\">\n" +
  "                            <schema stdDomain=\"word-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" alias=\"Chinese Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"constraint\" displayName=\"数据库约束名\" alias=\"Database Constraint Name\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"comment\" displayName=\"注释\" alias=\"Comment\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\" alias=\"Tags\">\n" +
  "                            <schema stdDomain=\"tag-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"aliases\" displayName=\"别名列表\" list=\"true\" alias=\"Alias List\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"名称\" mandatory=\"true\" alias=\"Name\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" alias=\"Chinese Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"propPath\" displayName=\"属性路径\" alias=\"Property Path\">\n" +
  "                            <schema stdDomain=\"prop-path\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"数据类型\" alias=\"Data Type\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\" alias=\"Tags\">\n" +
  "                            <schema stdDomain=\"tag-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"notGenCode\" displayName=\"不生成代码\" alias=\"Not Gen Code\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"computes\" displayName=\"计算属性列表\" list=\"true\" alias=\"Computed Property List\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"名称\" mandatory=\"true\" alias=\"Name\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" alias=\"Chinese Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"数据类型\" alias=\"Data Type\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\" alias=\"Tags\">\n" +
  "                            <schema stdDomain=\"tag-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"notGenCode\" displayName=\"不生成代码\" alias=\"Not Gen Code\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"getter\" displayName=\"读函数\" alias=\"Getter\">\n" +
  "                            <schema stdDomain=\"xpl\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"setter\" displayName=\"写函数\" alias=\"Setter\">\n" +
  "                            <schema stdDomain=\"xpl\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"args\" displayName=\"参数\" list=\"true\" alias=\"Arguments\">\n" +
  "                            <fields>\n" +
  "                                <field name=\"name\" displayName=\"名称\" mandatory=\"true\" alias=\"Name\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"displayName\" displayName=\"中文名\" alias=\"Chinese Name\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"i18n-en:displayName\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"type\" displayName=\"数据类型\" alias=\"Data Type\">\n" +
  "                                    <schema stdDomain=\"generic-type\"/>\n" +
  "                                </field>\n" +
  "                            </fields>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"indexes\" displayName=\"索引列表\" list=\"true\" keyProp=\"name\" alias=\"Indexes\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"索引名\" mandatory=\"true\" alias=\"Index Name\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"unique\" displayName=\"唯一索引\" alias=\"Unique Index\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" alias=\"Chinese Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"indexType\" displayName=\"索引类型\" alias=\"Index Type\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\" alias=\"English Name\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"comment\" displayName=\"注释\" alias=\"Comment\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\" alias=\"Tags\">\n" +
  "                            <schema stdDomain=\"tag-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"columns\" displayName=\"索引列\" alias=\"Index Columns\">\n" +
  "                            <fields>\n" +
  "                                <field name=\"name\" displayName=\"列名\" mandatory=\"true\" alias=\"Column Name\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"desc\" displayName=\"是否降序\" alias=\"Is Desc\">\n" +
  "                                    <schema stdDomain=\"boolean\"/>\n" +
  "                                </field>\n" +
  "                            </fields>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_265
let xmlmodel_text_265 : String = "<?xml version=\"1.0\"?>\n" +
  "\n" +
  "<entity name=\"test.entity.Department\" tableName=\"TEST_DEPARTMENT_INFO\">\n" +
  "    <columns>\n" +
  "        <column name=\"sid\" code=\"ID\" stdSqlType=\"VARCHAR\" precision=\"100\" primary=\"true\" propId=\"1\" mandatory=\"true\"/>\n" +
  "        <column name=\"name\" code=\"DEPT_NAME\" precision=\"100\" stdSqlType=\"VARCHAR\" propId=\"2\"/>\n" +
  "        <column name=\"layerCode\" code=\"LAYER_CODE\" stdSqlType=\"VARCHAR\" precision=\"100\" mandatory=\"true\" propId=\"3\"/>\n" +
  "        <column name=\"layerLevel\" code=\"layer_level\" stdSqlType=\"INTEGER\" precision=\"100\" propId=\"4\"/>\n" +
  "        <column name=\"parentId\" code=\"PARENT_ID\" stdSqlType=\"VARCHAR\" precision=\"100\" propId=\"5\"/>\n" +
  "    </columns>\n" +
  "\n" +
  "    <relations>\n" +
  "        <to-one name=\"parent\" refEntityName=\"test.entity.Department\">\n" +
  "            <join>\n" +
  "                <on leftProp=\"parentId\" rightProp=\"sid\"/>\n" +
  "            </join>\n" +
  "        </to-one>\n" +
  "\n" +
  "        <to-many name=\"children\" refEntityName=\"test.entity.Department\" refPropName=\"parent\">\n" +
  "            <join>\n" +
  "                <on leftProp=\"sid\" rightProp=\"parentId\"/>\n" +
  "            </join>\n" +
  "        </to-many>\n" +
  "    </relations>\n" +
  "\n" +
  "    <unique-keys>\n" +
  "        <unique-key name=\"layerCode\" columns=\"layerCode\"/>\n" +
  "    </unique-keys>\n" +
  "\n" +
  "</entity>\n" +
  ""

///|
///文本常量 xmlmodel_text_266
let xmlmodel_text_266 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" defaultStripText=\"true\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"XptWorkbookModel\">\n" +
  "            <fields>\n" +
  "                <field name=\"x:gen-extends\" displayName=\"动态生成继承内容\">\n" +
  "                    <schema stdDomain=\"xpl-node\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"x:extends\" displayName=\"继承文件\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"loopVarName\" displayName=\"循环变量名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beginLoop\" displayName=\"构建循环变量\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"endLoop\" displayName=\"后处理脚本\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beforeExpand\" displayName=\"展开前\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"afterExpand\" displayName=\"展开后\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"removeHiddenCell\" displayName=\"删除隐藏单元\">\n" +
  "                    <schema stdDomain=\"boolean\" />\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"dump\" displayName=\"输出调试文件\">\n" +
  "                    <schema stdDomain=\"boolean\" />\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"dumpDir\" displayName=\"调试文件输出目录\">\n" +
  "                    <schema stdDomain=\"string\" />\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:namedStyles\" list=\"true\" keyProp=\"id\" displayName=\"命名样式\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"id\" displayName=\"样式ID\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"style\" displayName=\"样式\">\n" +
  "                            <valueExpr>\n" +
  "                                return cell.getStyleId();\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"editors\" list=\"true\" keyProp=\"id\" displayName=\"编辑控件\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"id\" displayName=\"控件ID\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"source\" displayName=\"控件内容\">\n" +
  "                            <schema stdDomain=\"xpl-xjson\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"viewers\" list=\"true\" keyProp=\"id\" x:prototype=\"editors\"/>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"XptSheetModel\">\n" +
  "            <fields>\n" +
  "                <field name=\"loopVarName\" displayName=\"循环变量名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"sheetVarName\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"testExpr\" displayName=\"条件表达式\">\n" +
  "                    <schema stdDomain=\"xpl-predicate\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beginLoop\" displayName=\"构建循环变量\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"endLoop\" displayName=\"后处理脚本\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"sheetNameExpr\" displayName=\"表单名称表达式\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beforeExpand\" displayName=\"展开前\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"afterExpand\" displayName=\"展开后\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"conditionalStyles\" list=\"true\" keyProp=\"id\" displayName=\"条件样式\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"range\" displayName=\"单元格区间\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"when\" displayName=\"匹配条件\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"filter\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"style\" displayName=\"样式\">\n" +
  "                            <valueExpr>\n" +
  "                                return workbook.getStyle(cell.getStyleId());\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_267
let xmlmodel_text_267 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:xpt=\"xpt\"\n" +
  "     templatePath=\"test-template.orm.xlsx\"\n" +
  "     resultType=\"io.nop.orm.model.OrmModel\" defaultStripText=\"true\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"域定义\" field=\"domains\" list=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"xml-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDomain\" displayName=\"标准域\">\n" +
  "                    <schema stdDomain=\"std-domain\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdSqlType\" displayName=\"数据类型\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"std-sql-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"stdDataType\" displayName=\"Java类型\">\n" +
  "                    <schema stdDomain=\"std-data-type\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"precision\" displayName=\"长度\">\n" +
  "                    <schema stdDomain=\"int\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"scale\" displayName=\"小数位数\">\n" +
  "                    <schema stdDomain=\"scale\"/>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"entity\" namePattern=\".*\" field=\"entities\" multiple=\"true\" \n" +
  "            keyProp=\"name\" sheetNameProp=\"tableName\">\n" +
  "            <normalizeFieldsExpr>\n" +
  "                <c:script><![CDATA[\n" +
  "                    if(rootRecord['ext:registerShortName'])\n" +
  "                        record.registerShortName = true;\n" +
  "\n" +
  "                    if(!record.name)\n" +
  "                        record.name = record.tableName.\u{24}camelCase(true).\u{24}fullClassName(rootRecord['ext:entityPackageName']);\n" +
  "\n" +
  "                    if(record.tagSet.contains('cache'))\n" +
  "                        record.useGlobalCache = true;\n" +
  "\n" +
  "                    record.columns.forEach(col=>{\n" +
  "                        const domain = col.domain;\n" +
  "                        if(!domain) return;\n" +
  "                        if(domain == 'version'){\n" +
  "                            record.versionProp = col.name;\n" +
  "                        }else if(domain == 'createTime'){\n" +
  "                            record.createTimeProp = col.name;\n" +
  "                        }else if(domain == 'createdBy'){\n" +
  "                            record.createrProp = col.name;\n" +
  "                        }else if(domain == 'updateTime'){\n" +
  "                            record.updateTimeProp = col.name;\n" +
  "                        }else if(domain == 'updatedBy'){\n" +
  "                            record.updaterProp = col.name;\n" +
  "                        }else if(domain == 'delFlag'){\n" +
  "                            record.deleteFlagProp = col.name;\n" +
  "                            record.useLogicalDelete = true;\n" +
  "                        }else if(domain == 'tenant'){\n" +
  "                            record.tenantProp = col.name;\n" +
  "                            record.useTenant = true;\n" +
  "                        }else if(domain == 'shard'){\n" +
  "                            record.shardProp = col.name;\n" +
  "                            record.useShard = true;\n" +
  "                        }\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "            </normalizeFieldsExpr>\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"tableName\" displayName=\"表名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"prop-name\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"name\" displayName=\"对象名\">\n" +
  "                    <schema stdDomain=\"class-name\"/>\n" +
  "                    <valueExpr>\n" +
  "                        value.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                    <schema stdDomain=\"csv-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"comment\" displayName=\"备注\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"columns\" displayName=\"字段列表\" list=\"true\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"propId\" displayName=\"编号\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"primary\" displayName=\"主键\" xpt:formatExpr=\"cell.value ? 'PK' : ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'PK' || value == 'Y'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                <c:script>\n" +
  "                                    value == 'M' || value == 'Y'\n" +
  "                                </c:script>\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"code\" displayName=\"字段名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                            <valueExpr>\n" +
  "                                // id被保留为系统自动生成的主键名，因此不会作为字段名\n" +
  "                                record.name = value.\u{24}colCodeToPropName()\n" +
  "                                return value\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:show\" displayName=\"显示\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"domain\" displayName=\"数据域\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"stdSqlType\" displayName=\"类型\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"std-sql-type\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"precision\" displayName=\"长度\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"scale\" displayName=\"小数位数\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"ext:dict\" displayName=\"字典\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"comment\" displayName=\"备注\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" displayName=\"扩展配置\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"defaultValue\" displayName=\"缺省值\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ext:control\" displayName=\"控件\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"relations\" displayName=\"关联列表\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"属性名\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refEntityName\" displayName=\"关联对象\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"class-name\"/>\n" +
  "                            <valueExpr>\n" +
  "                                value.\u{24}fullClassName(rootRecord['ext:entityPackageName'])\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refPropName\" displayName=\"关联属性名\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"refDisplayName\" displayName=\"关联中文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ref-i18n-en:displayName\" displayName=\"关联英文名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"comment\" displayName=\"备注\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"关联类型\">\n" +
  "                            <schema dict=\"core/entity-relation-type\"/>\n" +
  "                            <valueExpr>\n" +
  "                                value || 'to-one'\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ext:control\" displayName=\"控件\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"join\" displayName=\"关联条件\" list=\"true\" mandatory=\"true\">\n" +
  "                            <fields>\n" +
  "                                <field name=\"leftProp\" displayName=\"左属性\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"rightProp\" displayName=\"右属性\">\n" +
  "                                    <schema stdDomain=\"var-name\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"leftValue\" displayName=\"左值\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"rightValue\" displayName=\"右值\">\n" +
  "                                    <schema stdDomain=\"string\"/>\n" +
  "                                </field>\n" +
  "                            </fields>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_268
let xmlmodel_text_268 : String = "<xml xmlns:o=\"urn:schemas-microsoft-com:office:office\">\n" +
  " <o:MainFile HRef=\"../test-template.orm.htm\"/>\n" +
  " <o:File HRef=\"stylesheet.css\"/>\n" +
  " <o:File HRef=\"tabstrip.htm\"/>\n" +
  " <o:File HRef=\"sheet001.htm\"/>\n" +
  " <o:File HRef=\"sheet002.htm\"/>\n" +
  " <o:File HRef=\"sheet003.htm\"/>\n" +
  " <o:File HRef=\"sheet004.htm\"/>\n" +
  " <o:File HRef=\"filelist.xml\"/>\n" +
  "</xml>"

///|
///文本常量 xmlmodel_text_269
let xmlmodel_text_269 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "\n" +
  "    <normalizeFieldsExpr>\n" +
  "        const list = [];\n" +
  "        rootRecord['data'].forEach((k,v) => {\n" +
  "        list.push({name:k,list:v})\n" +
  "        })\n" +
  "\n" +
  "        record.data = list;\n" +
  "    </normalizeFieldsExpr>\n" +
  "\n" +
  "\n" +
  "    <sheets>\n" +
  "\n" +
  "        <sheet name=\"数据\" field=\"data\" list=\"true\" namePattern=\".*\" multipleAsMap=\"true\" multiple=\"true\"\n" +
  "               noSeqCol=\"true\" headerRowCount=\"2\">\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"品牌\">\n" +
  "\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"单价\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"double\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"产地\" mandatory=\"true\">\n" +
  "\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"dynamicProp\" virtual=\"true\">\n" +
  "                    <valueExpr>\n" +
  "                        let map = record.makeMap('属性')\n" +
  "                        map[fieldLabel] = value;\n" +
  "                    </valueExpr>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "            <!-- 动态列全部映射到dynamicProp字段去处理。\n" +
  "             dynamicProp字段是一个虚拟字段，它执行valueExpr来实现数据结构变换\n" +
  "             -->\n" +
  "            <fieldDecider>\n" +
  "                'dynamicProp'\n" +
  "            </fieldDecider>\n" +
  "        </sheet>\n" +
  "\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_270
let xmlmodel_text_270 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"template-group-header.test.xlsx\"\n" +
  "     xmlns:xpt=\"xpt\">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "    <sheets>\n" +
  "\n" +
  "        <sheet name=\"指标3\"  field=\"projectIndexC\">\n" +
  "            <fields>\n" +
  "                <field name=\"projectName\" displayName=\"项目名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"msrp\" displayName=\"价格\"  list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"derive\" displayName=\"派生\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"unit\" displayName=\"单位\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "\n" +
  "                        <field name=\"indexValue\" displayName=\"X年\" virtual=\"true\" groupField=\"group\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                            <valueExpr>\n" +
  "                                // 如果是第一次访问indexValues属性，则自动创建一个List\n" +
  "                                let list = record.makeList('indexValues')\n" +
  "                                let year = fieldLabel.\u{24}removeTail('年').\u{24}toInt()\n" +
  "                                let group = labelData.groupLabel\n" +
  "                                list.add({ year, value,group})\n" +
  "                            </valueExpr>\n" +
  "\n" +
  "                            <xpt:labelExpandExpr>\n" +
  "                                <!-- 外部传入的年份列表数据。也可以通过cell.cp.ev来访问分组单元格的值 -->\n" +
  "                                indexYears\n" +
  "                            </xpt:labelExpandExpr>\n" +
  "\n" +
  "                            <!-- 根据展开表达式值动态构建字段标题 -->\n" +
  "                            <xpt:labelValueExpr>\n" +
  "                                cell.ev + '年'\n" +
  "                            </xpt:labelValueExpr>\n" +
  "\n" +
  "                            <!-- xpt:valueExpr是导出时执行的，而valueExpr是导入时执行的。因为执行时机不同，它们的上下文环境中\n" +
  "                            可访问的变量也不同。导出时主要是cell和xptRt，也就是NopReport中的变量。而导入时是record, cell, fieldLabel等，\n" +
  "                            此时没有rowParent和colParent等概念。\n" +
  "                            -->\n" +
  "                            <xpt:valueExpr>\n" +
  "                                // cell.cp.cp表示取当前单元格的列父格的列父格。\n" +
  "                                // cp是colParent的缩写。当前单元格的列父格就是动态展开的列的label所在的单元格。label单元格的父格就是分组单元格\n" +
  "                                _.findWhere(cell.rp.ev.indexValues,{ year: cell.cp.ev.\u{24}toInt(), group: cell.cp.cp.value})?.value\n" +
  "                            </xpt:valueExpr>\n" +
  "\n" +
  "                            <xpt:labelStyleIdExpr>\n" +
  "                                cell.ev == 2002 ? 'red' : null\n" +
  "                            </xpt:labelStyleIdExpr>\n" +
  "\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value > 300 ? 'red' : null\n" +
  "                                <!--cell.value == 'A2' ? 'red' : null-->\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <!--\n" +
  "                        indexValue字段的groupField属性指向这个分组字段。这里主要是引入labelExpandExpr配置，也就是导出报表时的一些相关配置\n" +
  "                        -->\n" +
  "                        <field name=\"group\" displayName=\"group\">\n" +
  "                            <schema stdDomain=\"string\" />\n" +
  "                            <xpt:labelExpandExpr>\n" +
  "                                groups\n" +
  "                            </xpt:labelExpandExpr>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                    <fieldDecider>\n" +
  "                        fieldLabel.endsWith(\"年\") ? \"indexValue\" : null\n" +
  "                    </fieldDecider>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_271
let xmlmodel_text_271 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"template4.test.xlsx\"\n" +
  "     xmlns:xpt=\"xpt\">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"指标\"  field=\"projectIndexA\">\n" +
  "            <fields>\n" +
  "                <field name=\"projectName\" displayName=\"项目名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectNo\" displayName=\"项目号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"batchNo\" displayName=\"批次号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"time\" displayName=\"日期\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectIndexValues\" displayName=\"项目指标\" list=\"true\" >\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"指标\" mandatory=\"true\"/>\n" +
  "                        <field name=\"level\" displayName=\"层级\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"name_L0\" displayName=\"L0指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['level'] = 0\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['level'] == 0 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value == 'A2' ? 'red' : null\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L1\" displayName=\"L1指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['level'] = 1\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['level'] == 1 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L2\" displayName=\"L2指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['level'] = 2\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['level'] == 2 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L3\" displayName=\"L3指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['level'] = 3\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['level'] == 3 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"unit\" displayName=\"单位\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <!--\n" +
  "                        virtual=true表示是虚拟字段，只是执行它的valueExpr，并不会自动设置属性到record对象上\n" +
  "                        -->\n" +
  "                        <field name=\"indexValue\" displayName=\"X年指标\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                            <valueExpr>\n" +
  "                                // 如果是第一次访问indexValues属性，则自动创建一个List\n" +
  "                                let list = record.makeList('indexValues')\n" +
  "                                let year = fieldLabel.\u{24}removeTail('指标').\u{24}toInt()\n" +
  "                                list.add({ year, value})\n" +
  "                            </valueExpr>\n" +
  "\n" +
  "                            <xpt:labelExpandExpr>\n" +
  "                                <!-- 外部传入的年份列表数据 -->\n" +
  "                                indexYears\n" +
  "                            </xpt:labelExpandExpr>\n" +
  "\n" +
  "                            <!-- 根据展开表达式值动态构建字段标题 -->\n" +
  "                            <xpt:labelValueExpr>\n" +
  "                                cell.ev + '指标'\n" +
  "                            </xpt:labelValueExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                _.findWhere(cell.rp.ev.indexValues,'year',cell.cp.ev.\u{24}toInt()).value\n" +
  "                            </xpt:valueExpr>\n" +
  "\n" +
  "                            <xpt:labelStyleIdExpr>\n" +
  "                                cell.ev == 2002 ? 'red' : null\n" +
  "                            </xpt:labelStyleIdExpr>\n" +
  "\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value > 300 ? 'red' : null\n" +
  "                                <!--cell.value == 'A2' ? 'red' : null-->\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "\n" +
  "                    <!--\n" +
  "                    动态计算字段名，用于获取解析配置\n" +
  "                    -->\n" +
  "                    <fieldDecider>\n" +
  "                        fieldLabel.endsWith(\"指标\") ? \"indexValue\" : null\n" +
  "                    </fieldDecider>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "\n" +
  "            <normalizeFieldsExpr>\n" +
  "                import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "\n" +
  "                ImportDataHelper.normalizeTree(record.projectIndexValues, \"children\",\"level\",null);\n" +
  "            </normalizeFieldsExpr>\n" +
  "\n" +
  "            <xpt:beforeExpand>\n" +
  "                import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "                entity.projectIndexA.projectIndexValues = ImportDataHelper.flattenTree(entity.projectIndexA.projectIndexValues, \"children\",false);\n" +
  "            </xpt:beforeExpand>\n" +
  "\n" +
  "            <xpt:afterExpand>\n" +
  "                import io.nop.report.core.util.ReportDataHelper;\n" +
  "                ReportDataHelper.mergeTreeWithEmpty(xptRt, \"B8\",\"D8\");\n" +
  "            </xpt:afterExpand>\n" +
  "        </sheet>\n" +
  "        <sheet name=\"指标2\" field=\"projectIndexB\">\n" +
  "            <fields>\n" +
  "                <field name=\"projectName\" displayName=\"项目名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectNo\" displayName=\"项目号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"batchNo\" displayName=\"批次号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"time\" displayName=\"日期\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"devScope\" displayName=\"开发范围\" >\n" +
  "                    <fields>\n" +
  "                        <field name=\"field1\" displayName=\"范围1\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"field2\" displayName=\"范围2\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"field3\" displayName=\"范围3\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"field4\" displayName=\"范围4\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_272
let xmlmodel_text_272 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"tree.test.xlsx\"\n" +
  "     xmlns:imp=\"imp\" xmlns:imp-gen=\"imp-gen\" xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "        <x:post-extends>\n" +
  "            <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>\n" +
  "        </x:post-extends>\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"指标\" field=\"entities\" list=\"true\"\n" +
  "               imp:treeChildrenProp=\"children\" imp:treeLevelProp=\"ext:level\">\n" +
  "\n" +
  "<!--            <afterParse>-->\n" +
  "<!--                import io.nop.excel.imp.util.ImportDataHelper;-->\n" +
  "\n" +
  "<!--                ImportDataHelper.normalizeTree(rootRecord.entities,\"children\",\"ext:level\",null);-->\n" +
  "<!--            </afterParse>-->\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"name\" displayName=\"指标\" mandatory=\"true\" />\n" +
  "                <field name=\"ext:level\" displayName=\"层级\" mandatory=\"true\"/>\n" +
  "\n" +
  "                <field name=\"name_L0\" displayName=\"L0指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        record['ext:level'] = 0\n" +
  "                    </normalizeFieldsExpr>\n" +
  "\n" +
  "                    <xpt:valueExpr>\n" +
  "                        cell.rp.ev['ext:level'] == 0 ? cell.rp.ev.name : null;\n" +
  "                    </xpt:valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"name_L1\" displayName=\"L1指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        record['ext:level'] = 1\n" +
  "                    </normalizeFieldsExpr>\n" +
  "\n" +
  "                    <xpt:valueExpr>\n" +
  "                        cell.rp.ev['ext:level'] == 1 ? cell.rp.ev.name : null;\n" +
  "                    </xpt:valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"name_L2\" displayName=\"L2指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        record['ext:level'] = 2\n" +
  "                    </normalizeFieldsExpr>\n" +
  "\n" +
  "                    <xpt:valueExpr>\n" +
  "                        cell.rp.ev['ext:level'] == 2 ? cell.rp.ev.name : null;\n" +
  "                    </xpt:valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"name_L3\" displayName=\"L3指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                    <normalizeFieldsExpr>\n" +
  "                        record['ext:level'] = 3\n" +
  "                    </normalizeFieldsExpr>\n" +
  "\n" +
  "                    <xpt:valueExpr>\n" +
  "                        cell.rp.ev['ext:level'] == 3 ? cell.rp.ev.name : null;\n" +
  "                    </xpt:valueExpr>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"unit\" displayName=\"单位\" mandatory=\"true\"/>\n" +
  "\n" +
  "                <field name=\"value\" displayName=\"指标值\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"int\"/>\n" +
  "                </field>\n" +
  "\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_273
let xmlmodel_text_273 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"template3.test.xlsx\"\n" +
  "     xmlns:xpt=\"xpt\">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"指标\">\n" +
  "            <fields>\n" +
  "\n" +
  "                <field name=\"projectName\" displayName=\"项目名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectNo\" displayName=\"项目号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"batchNo\" displayName=\"批次号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"time\" displayName=\"日期\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"columns\" displayName=\"项目指标\" list=\"true\" keyProp=\"name\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"指标\" mandatory=\"true\"/>\n" +
  "                        <field name=\"ext:level\" displayName=\"层级\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"name_L0\" displayName=\"L0指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['ext:level'] = 0\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['ext:level'] == 0 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L1\" displayName=\"L1指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['ext:level'] = 1\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['ext:level'] == 1 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L2\" displayName=\"L2指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['ext:level'] = 2\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['ext:level'] == 2 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L3\" displayName=\"L3指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['ext:level'] = 3\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['ext:level'] == 3 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"unit\" displayName=\"单位\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <!--\n" +
  "                        virtual=true表示是虚拟字段，只是执行它的valueExpr，并不会自动设置属性到record对象上\n" +
  "                        -->\n" +
  "                        <field name=\"indexValue\" displayName=\"X年指标\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                            <valueExpr>\n" +
  "                                // 如果是第一次访问indexValues属性，则自动创建一个List\n" +
  "                                let list = record.makeList('indexValues')\n" +
  "                                let year = fieldLabel.\u{24}removeTail('指标').\u{24}toInt()\n" +
  "                                list.add({ year, value})\n" +
  "                            </valueExpr>\n" +
  "\n" +
  "                            <xpt:labelExpandExpr>\n" +
  "                                <!-- 外部传入的年份列表数据 -->\n" +
  "                                indexYears\n" +
  "                            </xpt:labelExpandExpr>\n" +
  "\n" +
  "                            <!-- 根据展开表达式值动态构建字段标题 -->\n" +
  "                            <xpt:labelValueExpr>\n" +
  "                                cell.ev + '指标'\n" +
  "                            </xpt:labelValueExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                _.findWhere(cell.rp.ev.indexValues,'year',cell.cp.ev.\u{24}toInt()).value\n" +
  "                            </xpt:valueExpr>\n" +
  "\n" +
  "                            <xpt:labelStyleIdExpr>\n" +
  "                                cell.ev == 2002 ? 'red' : null\n" +
  "                            </xpt:labelStyleIdExpr>\n" +
  "\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value > 300 ? 'red' : null\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "\n" +
  "                    <!--\n" +
  "                    动态计算字段名，用于获取解析配置\n" +
  "                    -->\n" +
  "                    <fieldDecider>\n" +
  "                        fieldLabel.endsWith(\"指标\") ? \"indexValue\" : null\n" +
  "                    </fieldDecider>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "\n" +
  "            <normalizeFieldsExpr>\n" +
  "                import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "\n" +
  "                ImportDataHelper.normalizeTree(record.columns, \"children\",\"ext:level\",null);\n" +
  "            </normalizeFieldsExpr>\n" +
  "\n" +
  "            <xpt:beforeExpand>\n" +
  "                import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "                entity.columns = ImportDataHelper.flattenTree(entity.columns, \"children\",false);\n" +
  "            </xpt:beforeExpand>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_274
let xmlmodel_text_274 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"template4.test.xlsx\"\n" +
  "     xmlns:xpt=\"xpt\">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"指标\"  field=\"projectIndexA\">\n" +
  "            <fields>\n" +
  "                <field name=\"projectName\" displayName=\"项目名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectNo\" displayName=\"项目号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"batchNo\" displayName=\"批次号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"time\" displayName=\"日期\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectIndexValues\" displayName=\"项目指标\" list=\"true\" >\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"指标\" mandatory=\"true\"/>\n" +
  "                        <field name=\"level\" displayName=\"层级\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"name_L0\" displayName=\"L0指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['level'] = 0\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['level'] == 0 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value == 'A2' ? 'red' : null\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L1\" displayName=\"L1指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['level'] = 1\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['level'] == 1 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L2\" displayName=\"L2指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['level'] = 2\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['level'] == 2 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name_L3\" displayName=\"L3指标\" prop=\"name\" ignoreWhenEmpty=\"true\">\n" +
  "                            <normalizeFieldsExpr>\n" +
  "                                record['level'] = 3\n" +
  "                            </normalizeFieldsExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                cell.rp.ev['level'] == 3 ? cell.rp.ev.name : null;\n" +
  "                            </xpt:valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"unit\" displayName=\"单位\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <!--\n" +
  "                        virtual=true表示是虚拟字段，只是执行它的valueExpr，并不会自动设置属性到record对象上\n" +
  "                        -->\n" +
  "                        <field name=\"indexValue\" displayName=\"X年指标\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                            <valueExpr>\n" +
  "                                // 如果是第一次访问indexValues属性，则自动创建一个List\n" +
  "                                let list = record.makeList('indexValues')\n" +
  "                                let year = fieldLabel.\u{24}removeTail('指标').\u{24}toInt()\n" +
  "                                list.add({ year, value})\n" +
  "                            </valueExpr>\n" +
  "\n" +
  "                            <xpt:labelExpandExpr>\n" +
  "                                <!-- 外部传入的年份列表数据 -->\n" +
  "                                indexYears\n" +
  "                            </xpt:labelExpandExpr>\n" +
  "\n" +
  "                            <!-- 根据展开表达式值动态构建字段标题 -->\n" +
  "                            <xpt:labelValueExpr>\n" +
  "                                cell.ev + '指标'\n" +
  "                            </xpt:labelValueExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                _.findWhere(cell.rp.ev.indexValues,'year',cell.cp.ev.\u{24}toInt()).value\n" +
  "                            </xpt:valueExpr>\n" +
  "\n" +
  "                            <xpt:labelStyleIdExpr>\n" +
  "                                cell.ev == 2002 ? 'red' : null\n" +
  "                            </xpt:labelStyleIdExpr>\n" +
  "\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value > 300 ? 'red' : null\n" +
  "                                <!--cell.value == 'A2' ? 'red' : null-->\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                    </fields>\n" +
  "\n" +
  "                    <!--\n" +
  "                    动态计算字段名，用于获取解析配置\n" +
  "                    -->\n" +
  "                    <fieldDecider>\n" +
  "                        fieldLabel.endsWith(\"指标\") ? \"indexValue\" : null\n" +
  "                    </fieldDecider>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "\n" +
  "            <normalizeFieldsExpr>\n" +
  "                import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "\n" +
  "                ImportDataHelper.normalizeTree(record.projectIndexValues, \"children\",\"level\",null);\n" +
  "            </normalizeFieldsExpr>\n" +
  "\n" +
  "            <xpt:beforeExpand>\n" +
  "                import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "                entity.projectIndexA.projectIndexValues = ImportDataHelper.flattenTree(entity.projectIndexA.projectIndexValues, \"children\",false);\n" +
  "            </xpt:beforeExpand>\n" +
  "        </sheet>\n" +
  "        <sheet name=\"指标2\" field=\"projectIndexB\">\n" +
  "            <fields>\n" +
  "                <field name=\"projectName\" displayName=\"项目名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectNo\" displayName=\"项目号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"batchNo\" displayName=\"批次号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"time\" displayName=\"日期\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"devScope\" displayName=\"开发范围\" >\n" +
  "                    <fields>\n" +
  "                        <field name=\"field1\" displayName=\"范围1\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"field2\" displayName=\"范围2\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"field3\" displayName=\"范围3\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"field4\" displayName=\"范围4\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_275
let xmlmodel_text_275 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     templatePath=\"template5.test.xlsx\"\n" +
  "     xmlns:xpt=\"xpt\">\n" +
  "\n" +
  "    <!--    <x:post-extends>-->\n" +
  "    <!--        <imp-gen:TreeTableSupport xpl:lib=\"/nop/excel/xlib/imp-gen.xlib\"/>-->\n" +
  "    <!--    </x:post-extends>-->\n" +
  "\n" +
  "    <sheets>\n" +
  "\n" +
  "        <sheet name=\"指标3\"  field=\"projectIndexC\">\n" +
  "            <fields>\n" +
  "                <field name=\"projectName\" displayName=\"项目名称\" mandatory=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"projectNo\" displayName=\"项目号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"batchNo\" displayName=\"批次号\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"time\" displayName=\"日期\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "                <field name=\"msrp\" displayName=\"价格\"  list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"derive\" displayName=\"派生\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"indexValue\" displayName=\"X年\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                            <valueExpr>\n" +
  "                                // 如果是第一次访问indexValues属性，则自动创建一个List\n" +
  "                                let list = record.makeList('indexValues')\n" +
  "                                let year = fieldLabel.\u{24}removeTail('年').\u{24}toInt()\n" +
  "                                list.add({ year, value})\n" +
  "                            </valueExpr>\n" +
  "\n" +
  "                            <xpt:labelExpandExpr>\n" +
  "                                <!-- 外部传入的年份列表数据 -->\n" +
  "                                indexYears\n" +
  "                            </xpt:labelExpandExpr>\n" +
  "\n" +
  "                            <!-- 根据展开表达式值动态构建字段标题 -->\n" +
  "                            <xpt:labelValueExpr>\n" +
  "                                cell.ev + '年'\n" +
  "                            </xpt:labelValueExpr>\n" +
  "\n" +
  "                            <xpt:valueExpr>\n" +
  "                                _.findWhere(cell.rp.ev.indexValues,'year',cell.cp.ev.\u{24}toInt()).value\n" +
  "                            </xpt:valueExpr>\n" +
  "\n" +
  "                            <xpt:labelStyleIdExpr>\n" +
  "                                cell.ev == 2002 ? 'red' : null\n" +
  "                            </xpt:labelStyleIdExpr>\n" +
  "\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value > 300 ? 'red' : null\n" +
  "                                <!--cell.value == 'A2' ? 'red' : null-->\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                    <fieldDecider>\n" +
  "                        fieldLabel.endsWith(\"年\") ? \"indexValue\" : null\n" +
  "                    </fieldDecider>\n" +
  "                </field>\n" +
  "                <field name=\"mix\" displayName=\"结构\"  list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"derive\" displayName=\"派生\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"indexValue\" displayName=\"X年\" virtual=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                            <valueExpr>\n" +
  "                                // 如果是第一次访问indexValues属性，则自动创建一个List\n" +
  "                                let list = record.makeList('indexValues')\n" +
  "                                let year = fieldLabel.\u{24}removeTail('年').\u{24}toInt()\n" +
  "                                list.add({ year, value})\n" +
  "                            </valueExpr>\n" +
  "                            <xpt:labelExpandExpr>\n" +
  "                                <!-- 外部传入的年份列表数据 -->\n" +
  "                                jYears\n" +
  "                            </xpt:labelExpandExpr>\n" +
  "                            <!-- 根据展开表达式值动态构建字段标题 -->\n" +
  "                            <xpt:labelValueExpr>\n" +
  "                                cell.ev + '年'\n" +
  "                            </xpt:labelValueExpr>\n" +
  "                            <xpt:valueExpr>\n" +
  "                                _.findWhere(cell.rp.ev.indexValues,'year',cell.cp.ev.\u{24}toInt()).value\n" +
  "                            </xpt:valueExpr>\n" +
  "                            <xpt:labelStyleIdExpr>\n" +
  "                                cell.ev == 2002 ? 'red' : null\n" +
  "                            </xpt:labelStyleIdExpr>\n" +
  "                            <xpt:styleIdExpr>\n" +
  "                                cell.value > 300 ? 'red' : null\n" +
  "                                <!--cell.value == 'A2' ? 'red' : null-->\n" +
  "                            </xpt:styleIdExpr>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                    <fieldDecider>\n" +
  "                        fieldLabel.endsWith(\"年\") ? \"indexValue\" : null\n" +
  "                    </fieldDecider>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_276
let xmlmodel_text_276 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<imp x:schema=\"/nop/schema/excel/imp.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" defaultStripText=\"true\" xmlns:xpt=\"xpt\"\n" +
  "     xdef=\"/nop/schema/rule.xdef\" resultType=\"io.nop.rule.core.model.RuleModel\">\n" +
  "\n" +
  "    <afterParse>\n" +
  "        import io.nop.rule.core.excel.RuleTableModelParser;\n" +
  "\n" +
  "        const sheet = workbook.getSheet('Rule');\n" +
  "        if(sheet != null)\n" +
  "        new RuleTableModelParser().parseRuleTable(rootModel, sheet);\n" +
  "    </afterParse>\n" +
  "\n" +
  "    <sheets>\n" +
  "        <sheet name=\"Config\">\n" +
  "            <fields>\n" +
  "                <field name=\"x:extends\" displayName=\"继承文件\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"x:dump\" displayName=\"输出调试\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"name\" displayName=\"名称\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"displayName\" displayName=\"中文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"i18n-en:displayName\" displayName=\"英文名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                    <schema stdDomain=\"word-set\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"beforeExecute\" displayName=\"执行前\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"afterExecute\" displayName=\"执行后\">\n" +
  "                    <schema stdDomain=\"xpl\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"extConfig\" virtual=\"true\" displayName=\"扩展配置\">\n" +
  "                    <schema stdDomain=\"json\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"decisionTree.multiMatch\" displayName=\"匹配多分支\" ignoreWhenEmpty=\"true\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"decisionMatrix.rowDecider.multiMatch\" displayName=\"匹配多行\" ignoreWhenEmpty=\"true\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"decisionMatrix.colDecider.multiMatch\" displayName=\"匹配多列\" ignoreWhenEmpty=\"true\">\n" +
  "                    <schema stdDomain=\"boolean\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"inputs\" displayName=\"输入变量\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"mandatory\" displayName=\"非空\" xpt:formatExpr=\"cell.value ? 'M': ''\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                value == 'M' || value == 'Y'\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"computed\" displayName=\"计算\">\n" +
  "                            <schema stdDomain=\"boolean\"/>\n" +
  "                            <valueExpr>\n" +
  "                                value == 'Y'\n" +
  "                            </valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"名称\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"var-name\"/>\n" +
  "                            <valueExpr><![CDATA[\n" +
  "                               // 通过*作为前缀表示存在多少个层级\n" +
  "                               const str = value.\u{24}chompStartChars(\"*\");\n" +
  "                               record['ext:level'] = value.length() - str.length();\n" +
  "                               return str.trim()\n" +
  "                         ]]></valueExpr>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ext:level\" displayName=\"树形结构层次\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"ui:show\" displayName=\"显示\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"displayName\" displayName=\"中文名\"/>\n" +
  "\n" +
  "                        <field name=\"i18n-en:displayName\" displayName=\"英文名\"/>\n" +
  "\n" +
  "                        <field name=\"type\" displayName=\"类型\">\n" +
  "                            <schema stdDomain=\"generic-type\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.stdDomain\" displayName=\"标准数据域\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.domain\" displayName=\"数据域\">\n" +
  "                            <schema stdDomain=\"xml-name\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.precision\" displayName=\"长度\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.scale\" displayName=\"小数位数\">\n" +
  "                            <schema stdDomain=\"int-size\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"schema.dict\" displayName=\"字典\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"tagSet\" displayName=\"标签\">\n" +
  "                            <schema stdDomain=\"csv-set\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"description\" displayName=\"描述\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"defaultExpr\" displayName=\"缺省值表达式\">\n" +
  "                            <schema stdDomain=\"xpl\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"extConfig\" virtual=\"true\" displayName=\"扩展配置\">\n" +
  "                            <schema stdDomain=\"json\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"outputs\" displayName=\"输出变量\" x:prototype=\"inputs\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"computed\" x:prototype-override=\"remove\"/>\n" +
  "                        <field name=\"aggregate\" displayName=\"汇总\">\n" +
  "                            <schema dict=\"io.nop.rule.core.model.RuleAggregateMethod\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "            </fields>\n" +
  "\n" +
  "            <normalizeFieldsExpr><![CDATA[\n" +
  "               import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "               ImportDataHelper.normalizeTree(record.inputs, \"schema.props\",\"ext:level\",\"name\");\n" +
  "               record.inputs = _.toKeyedList(record.inputs,'name');\n" +
  "         ]]></normalizeFieldsExpr>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"Rule\" ignore=\"true\">\n" +
  "            <fields>\n" +
  "                <field name=\"input\" displayName=\"输入\"/>\n" +
  "                <field name=\"output\" displayName=\"输出\"/>\n" +
  "                <field name=\"description\" displayName=\"描述\"/>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "\n" +
  "        <sheet name=\"RuleList\" field=\"decisionTree.children\" list=\"true\">\n" +
  "            <normalizeFieldsExpr><![CDATA[\n" +
  "                import io.nop.rule.core.excel.RuleModelHelper;\n" +
  "\n" +
  "                record.predicate = RuleModelHelper.transformToFilter(record.predicate);\n" +
  "                if(record['ext:result'] != null){\n" +
  "                    record.outputs = record.outputs || [];\n" +
  "                    record.outputs.push({ name: 'RESULT', value: record['ext:result'] });\n" +
  "                }\n" +
  "            ]]></normalizeFieldsExpr>\n" +
  "\n" +
  "            <fields>\n" +
  "                <field name=\"id\" displayName=\"ID\" mandatory=\"true\"/>\n" +
  "\n" +
  "                <field name=\"label\" displayName=\"显示名\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"description\" displayName=\"描述\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"ext:result\" displayName=\"返回值\" stripText=\"true\">\n" +
  "                    <schema stdDomain=\"string\"/>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"predicate\" displayName=\"判断条件\" list=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"level\" displayName=\"层级\" mandatory=\"true\">\n" +
  "                            <schema stdDomain=\"int\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"logic\" displayName=\"逻辑关系\">\n" +
  "                            <schema dict=\"core/logic-operator\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"name\" displayName=\"字段\"/>\n" +
  "\n" +
  "                        <field name=\"op\" displayName=\"操作符\">\n" +
  "                            <schema dict=\"core/filter-op\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"value\" displayName=\"值\"/>\n" +
  "\n" +
  "                        <field name=\"valueName\" displayName=\"值字段\"/>\n" +
  "\n" +
  "                        <field name=\"label\" displayName=\"显示名\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"children\" displayName=\"子规则列表\" noSeqCol=\"true\">\n" +
  "                    <normalizeFieldsExpr><![CDATA[\n" +
  "                        import io.nop.rule.core.excel.RuleModelHelper;\n" +
  "                        record.predicate = RuleModelHelper.transformToFilter(record.predicate);\n" +
  "                        if(record['ext:result'] != null){\n" +
  "                            record.outputs = record.outputs || [];\n" +
  "                            record.outputs.push({ name: 'RESULT', value: record['ext:result'] });\n" +
  "                        }\n" +
  "                    ]]></normalizeFieldsExpr>\n" +
  "\n" +
  "                    <fields>\n" +
  "                        <field name=\"id\" displayName=\"ID\" mandatory=\"true\"/>\n" +
  "\n" +
  "                        <field name=\"ext:result\" displayName=\"返回值\" stripText=\"true\">\n" +
  "                            <schema stdDomain=\"string\"/>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"predicate\" displayName=\"判断条件\" list=\"true\" mandatory=\"true\">\n" +
  "                            <fields>\n" +
  "                                <field name=\"level\" displayName=\"层级\" mandatory=\"true\">\n" +
  "                                    <schema stdDomain=\"int\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"logic\" displayName=\"逻辑关系\">\n" +
  "                                    <schema dict=\"core/logic-operator\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"name\" displayName=\"字段\"/>\n" +
  "\n" +
  "                                <field name=\"op\" displayName=\"操作符\">\n" +
  "                                    <schema dict=\"core/filter-op\"/>\n" +
  "                                </field>\n" +
  "\n" +
  "                                <field name=\"value\" displayName=\"值\"/>\n" +
  "\n" +
  "                                <field name=\"valueName\" displayName=\"值字段\"/>\n" +
  "                            </fields>\n" +
  "                        </field>\n" +
  "\n" +
  "                        <field name=\"outputs\" displayName=\"输出\" list=\"true\" noSeqCol=\"true\">\n" +
  "                            <fields>\n" +
  "                                <field name=\"name\" displayName=\"名称\" mandatory=\"true\"/>\n" +
  "                                <field name=\"valueExpr\" displayName=\"值表达式\">\n" +
  "                                    <schema stdDomain=\"xpl\"/>\n" +
  "                                </field>\n" +
  "                                <field name=\"value\" displayName=\"值\"/>\n" +
  "                            </fields>\n" +
  "                        </field>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "\n" +
  "                <field name=\"outputs\" displayName=\"输出\" list=\"true\" noSeqCol=\"true\">\n" +
  "                    <fields>\n" +
  "                        <field name=\"name\" displayName=\"名称\" mandatory=\"true\"/>\n" +
  "                        <field name=\"valueExpr\" displayName=\"值表达式\">\n" +
  "                            <schema stdDomain=\"xpl\"/>\n" +
  "                        </field>\n" +
  "                        <field name=\"value\" displayName=\"值\"/>\n" +
  "                    </fields>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</imp>"

///|
///文本常量 xmlmodel_text_277
let xmlmodel_text_277 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "示例：从 action-auth.xml 加载权限模型，使用 JDBC 直接保存到数据库\n" +
  "\n" +
  "说明：\n" +
  "1. loader 使用 source 函数加载 action-auth.xml 并解析为 ActionAuthModel\n" +
  "2. 将所有 resource（包括嵌套的 children）和 role 元素收集到一个列表中\n" +
  "3. 使用 tagger 为每个 item 标记类型（resource 或 role）\n" +
  "4. 使用两个 consumer 分别通过 forTag 匹配处理\n" +
  "5. 使用 jdbc-writer 直接通过 JDBC 保存到数据库（不使用 ORM）\n" +
  "6. transformer 将模型数据转换为 Map 对象\n" +
  "\n" +
  "语法注意事项：\n" +
  "- import 不支持通配符，必须是具体的类\n" +
  "- 只使用 let 不使用 var\n" +
  "- Map 和 List 直接用 {} 和 [] 创建，类似 JavaScript\n" +
  "- ResourceHelper.resolveRelativeResource(path) 获取 IResource\n" +
  "- DslModelHelper.loadDslModel(resource) 加载 dsl 模型对象\n" +
  "-->\n" +
  "<batch taskName=\"auth.importActionAuthJdbc\" taskVersion=\"1\" batchSize=\"100\"\n" +
  "       x:schema=\"/nop/schema/task/batch.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <param name=\"xdslPath\" mandatory=\"true\"/>\n" +
  "\n" +
  "    <!--\n" +
  "        Loader 配置\n" +
  "        使用 source 函数从指定路径加载 action-auth.xml 文件\n" +
  "    -->\n" +
  "    <loader>\n" +
  "        <!-- source 函数接收 batchSize 和 batchChunkCtx 参数，返回 List -->\n" +
  "        <source><![CDATA[\n" +
  "            import io.nop.core.resource.IResource;\n" +
  "            import io.nop.core.resource.ResourceHelper;\n" +
  "            import io.nop.xlang.xdsl.DslModelHelper;\n" +
  "            import io.nop.batch.dsl.utils.BatchLoaderHelper;\n" +
  "\n" +
  "            function loadAll(taskCtx){\n" +
  "                let resource = ResourceHelper.resolveRelativeResource(xdslPath);\n" +
  "                let authModel = DslModelHelper.loadDslModel(resource);\n" +
  "\n" +
  "                // 打印解析结果\n" +
  "                logInfo(\"authModel.sites={}\", authModel.sites);\n" +
  "                logInfo(\"authModel.roles={}\", authModel.roles);\n" +
  "                logInfo(\"authModel.siteCount={}\", authModel.sites ? authModel.sites.length : 0);\n" +
  "\n" +
  "                let allItems = [];\n" +
  "\n" +
  "                let sites = authModel.sites;\n" +
  "                if (sites) {\n" +
  "                    for (let i = 0; i < sites.length; i++) {\n" +
  "                        let site = sites[i];\n" +
  "                        logInfo(\"site[{}].id={}, displayName={}\", i, site.id, site.displayName);\n" +
  "\n" +
  "                        let siteWrapper = {\n" +
  "                            _type: \"site\",\n" +
  "                            _data: site,\n" +
  "                            _orderNo: i\n" +
  "                        };\n" +
  "                        allItems.push(siteWrapper);\n" +
  "\n" +
  "                        function collectResources(resourceNode, siteId, parentId) {\n" +
  "                            let itemWrapper = {\n" +
  "                                _type: \"resource\",\n" +
  "                                _data: resourceNode,\n" +
  "                                _siteId: siteId,\n" +
  "                                _parentId: parentId\n" +
  "                            };\n" +
  "                            allItems.push(itemWrapper);\n" +
  "\n" +
  "                            let children = resourceNode.children;\n" +
  "                            if (children) {\n" +
  "                                for (let j = 0; j < children.length; j++) {\n" +
  "                                    collectResources(children[j], siteId, resourceNode.id);\n" +
  "                                }\n" +
  "                            }\n" +
  "                        }\n" +
  "\n" +
  "                        for(let rootRes of site.resources)\n" +
  "                          collectResources(rootRes, site.id, null);\n" +
  "                    }\n" +
  "                }\n" +
  "\n" +
  "                // 收集所有的 role 元素\n" +
  "                let roles = authModel.roles;\n" +
  "                if (roles) {\n" +
  "                    for (let i = 0; i < roles.length; i++) {\n" +
  "                        let itemWrapper = {\n" +
  "                            _type: \"role\",\n" +
  "                            _data: roles[i]\n" +
  "                        };\n" +
  "                        allItems.push(itemWrapper);\n" +
  "                    }\n" +
  "                }\n" +
  "\n" +
  "                logInfo(\"allItems.length={}\", allItems.length);\n" +
  "\n" +
  "                return allItems;\n" +
  "           }\n" +
  "\n" +
  "           return BatchLoaderHelper.batchLoadWithFullList(batchSize,batchChunkCtx,loadAll);\n" +
  "        ]]></source>\n" +
  "    </loader>\n" +
  "\n" +
  "    <!--\n" +
  "        Tagger 配置\n" +
  "        为每个 item 返回对应的 consumer 标签\n" +
  "    -->\n" +
  "    <tagger>\n" +
  "        <source><![CDATA[\n" +
  "            return [item._type];\n" +
  "        ]]></source>\n" +
  "    </tagger>\n" +
  "\n" +
  "    <!--\n" +
  "        Consumer 配置：处理 sites\n" +
  "    -->\n" +
  "    <consumer name=\"saveSites\" forTag=\"site\">\n" +
  "        <jdbc-writer tableName=\"nop_auth_site\" allowUpdate=\"true\" allowInsert=\"true\">\n" +
  "            <keyFields>site_id</keyFields>\n" +
  "            <fields>\n" +
  "                <field name=\"site_id\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"display_name\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"order_no\" stdSqlType=\"INTEGER\"/>\n" +
  "\n" +
  "                <field name=\"status\" stdSqlType=\"INTEGER\"/>\n" +
  "                <field name=\"config_version\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"version\" stdSqlType=\"BIGINT\"/>\n" +
  "                <field name=\"created_by\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"create_time\" stdSqlType=\"TIMESTAMP\"/>\n" +
  "                <field name=\"updated_by\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"update_time\" stdSqlType=\"TIMESTAMP\"/>\n" +
  "            </fields>\n" +
  "        </jdbc-writer>\n" +
  "\n" +
  "        <transformer><![CDATA[\n" +
  "            let site = item._data;\n" +
  "\n" +
  "            logInfo(\"transformer: id={}, displayName={}, configVersion={}\", site.id, site.displayName, site.configVersion);\n" +
  "\n" +
  "            let result = {\n" +
  "                site_id: site.id,\n" +
  "                display_name: site.displayName || site.id,\n" +
  "                status: 1,\n" +
  "				order_no: item._orderNo,\n" +
  "				version:1,\n" +
  "                config_version: site.configVersion,\n" +
  "				created_by: 'sys',\n" +
  "				create_time: now(),\n" +
  "				updated_by: 'sys',\n" +
  "				update_time: now()\n" +
  "            };\n" +
  "\n" +
  "            logInfo(\"transformer result: {}\", result);\n" +
  "\n" +
  "            return result;\n" +
  "        ]]></transformer>\n" +
  "    </consumer>\n" +
  "\n" +
  "    <!--\n" +
  "        Consumer 配置：处理 resources\n" +
  "    -->\n" +
  "    <consumer name=\"saveResources\" forTag=\"resource\">\n" +
  "        <jdbc-writer tableName=\"nop_auth_resource\" allowUpdate=\"true\" allowInsert=\"true\">\n" +
  "            <keyFields>resource_id</keyFields>\n" +
  "            <fields>\n" +
  "                <field name=\"resource_id\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"site_id\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"display_name\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"order_no\" stdSqlType=\"INTEGER\"/>\n" +
  "                <field name=\"resource_type\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"parent_id\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"icon\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"route_path\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"url\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"component\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"target\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"hidden\" stdSqlType=\"TINYINT\" stdDataType=\"boolean\"/>\n" +
  "                <field name=\"keep_alive\" from=\"keepAlive\" stdSqlType=\"TINYINT\" stdDataType=\"boolean\"/>\n" +
  "                <field name=\"permissions\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"no_auth\" stdSqlType=\"TINYINT\" stdDataType=\"boolean\"/>\n" +
  "                <field name=\"depends\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"is_leaf\" stdSqlType=\"TINYINT\" stdDataType=\"boolean\"/>\n" +
  "                <field name=\"status\" stdSqlType=\"INTEGER\"/>\n" +
  "                <field name=\"auth_cascade_up\" stdSqlType=\"TINYINT\" stdDataType=\"boolean\"/>\n" +
  "                <field name=\"meta_config\" stdSqlType=\"CLOB\"/>\n" +
  "                <field name=\"props_config\" stdSqlType=\"CLOB\"/>\n" +
  "                <field name=\"version\" stdSqlType=\"BIGINT\"/>\n" +
  "                <field name=\"created_by\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"create_time\" stdSqlType=\"TIMESTAMP\"/>\n" +
  "                <field name=\"updated_by\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <field name=\"update_time\" stdSqlType=\"TIMESTAMP\"/>\n" +
  "                <field name=\"del_flag\" stdSqlType=\"TINYINT\"/>\n" +
  "            </fields>\n" +
  "        </jdbc-writer>\n" +
  "\n" +
  "        <transformer><![CDATA[\n" +
  "            let res = item._data;\n" +
  "            let siteId = item._siteId;\n" +
  "            let parentId = item._parentId;\n" +
  "\n" +
  "            return {\n" +
  "                resource_id: res.id,\n" +
  "                site_id: siteId,\n" +
  "                display_name: res.displayName,\n" +
  "                order_no: res.orderNo || 0,\n" +
  "                resource_type: res.resourceType || \"MENU\",\n" +
  "                parent_id: parentId,\n" +
  "                icon: res.icon,\n" +
  "                route_path: res.routePath,\n" +
  "                url: res.url,\n" +
  "                component: res.component,\n" +
  "                target: res.target,\n" +
  "                hidden: res.hidden ? 1 : 0,\n" +
  "                keepAlive: res.keepAlive,\n" +
  "                permissions: res.permissions?.join(\",\"),\n" +
  "                no_auth: res.noAuth ? 1 : 0,\n" +
  "                depends: res.depends,\n" +
  "                is_leaf: !res.children || res.children.length == 0 ? 1 : 0,\n" +
  "                status: 1,\n" +
  "                auth_cascade_up: res.authCascadeUp ? 1 : 0,\n" +
  "                meta_config: res.meta,\n" +
  "                props_config: res.props,\n" +
  "				version:1,\n" +
  "				created_by: 'sys',\n" +
  "				create_time: now(),\n" +
  "				updated_by: 'sys',\n" +
  "				update_time: now(),\n" +
  "				del_flag: 0\n" +
  "            };\n" +
  "        ]]></transformer>\n" +
  "    </consumer>\n" +
  "\n" +
  "    <!--\n" +
  "        Consumer 配置：处理 roles\n" +
  "        通过 forTag=\"role\" 匹配\n" +
  "        使用 jdbc-writer 直接保存到数据库\n" +
  "    -->\n" +
  "    <consumer name=\"saveRoles\" forTag=\"role\">\n" +
  "        <jdbc-writer tableName=\"nop_auth_role\" allowUpdate=\"true\" allowInsert=\"true\">\n" +
  "            <keyFields>role_id</keyFields>\n" +
  "            <fields>\n" +
  "                <field name=\"role_id\" stdSqlType=\"VARCHAR\" stdDataType=\"string\"/>\n" +
  "                <field name=\"role_name\" stdSqlType=\"VARCHAR\" stdDataType=\"string\"/>\n" +
  "                <field name=\"is_primary\" stdSqlType=\"TINYINT\" stdDataType=\"boolean\"/>\n" +
  "                <field name=\"remark\" stdSqlType=\"VARCHAR\" stdDataType=\"string\"/>\n" +
  "            </fields>\n" +
  "        </jdbc-writer>\n" +
  "\n" +
  "        <!-- transformer 将 role 数据转换为 Map 对象 -->\n" +
  "        <transformer><![CDATA[\n" +
  "            let role = item._data;\n" +
  "\n" +
  "            return {\n" +
  "                role_id: role.name,\n" +
  "                role_name: role.displayName,\n" +
  "                is_primary: role.primary ? 1 : 0,\n" +
  "                remark: role.description\n" +
  "            };\n" +
  "        ]]></transformer>\n" +
  "    </consumer>\n" +
  "\n" +
  "</batch>\n" +
  ""

///|
///文本常量 xmlmodel_text_278
let xmlmodel_text_278 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<gateway x:schema=\"/nop/schema/gateway.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <routes>\n" +
  "        <route id=\"test-simple\">\n" +
  "            <match path=\"/test/simple\"/>\n" +
  "            <invoke serviceName=\"test-service\" serviceMethod=\"simpleMethod\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"test-get-only\">\n" +
  "            <match path=\"/test/get-only\" httpMethod=\"GET\"/>\n" +
  "            <invoke serviceName=\"test-service\" serviceMethod=\"getMethod\"/>\n" +
  "        </route>\n" +
  "\n" +
  "        <route id=\"test-post-only\">\n" +
  "            <match path=\"/test/post-only\" httpMethod=\"POST\"/>\n" +
  "            <invoke serviceName=\"test-service\" serviceMethod=\"postMethod\"/>\n" +
  "        </route>\n" +
  "    </routes>\n" +
  "\n" +
  "</gateway>\n" +
  ""

///|
///文本常量 xmlmodel_text_279
let xmlmodel_text_279 : String = "<task x:schema=\"/nop/schema/task/task.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <steps>\n" +
  "        <xpl name=\"test\">\n" +
  "            <input name=\"a\"/>\n" +
  "            <output name=\"b\">\n" +
  "                <source>a + 1</source>\n" +
  "            </output>\n" +
  "        </xpl>\n" +
  "    </steps>\n" +
  "</task>"

///|
///文本常量 xmlmodel_text_280
let xmlmodel_text_280 : String = "<config>\n" +
  "    <pool>\n" +
  "        <driver>com.mysql.jdbc.Driver</driver>\n" +
  "    </pool>\n" +
  "</config>\n" +
  ""

///|
///文本常量 xmlmodel_text_281
let xmlmodel_text_281 : String = "<config>\n" +
  "    <pool>\n" +
  "        <driver>org.postgresql.Driver</driver>\n" +
  "    </pool>\n" +
  "</config>\n" +
  ""

///|
///文本常量 xmlmodel_text_282
let xmlmodel_text_282 : String = "<orm xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <entities>\n" +
  "        <entity name=\"app.Order\" tableName=\"app_order\">\n" +
  "            <columns>\n" +
  "                <column name=\"ownerId\" mandatory=\"true\" stdSqlType=\"VARCHAR\"/>\n" +
  "            </columns>\n" +
  "        </entity>\n" +
  "    </entities>\n" +
  "</orm>\n" +
  ""

///|
///文本常量 xmlmodel_text_283
let xmlmodel_text_283 : String = "<orm xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <entities>\n" +
  "        <entity name=\"app.Refund\" tableName=\"app_refund\">\n" +
  "            <columns>\n" +
  "                <column name=\"reason\" mandatory=\"true\" domain=\"remark\" stdSqlType=\"VARCHAR\"/>\n" +
  "            </columns>\n" +
  "        </entity>\n" +
  "    </entities>\n" +
  "</orm>\n" +
  ""

///|
///文本常量 xmlmodel_text_284
let xmlmodel_text_284 : String = "<orm xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <entities>\n" +
  "        <entity name=\"app.Order\" tableName=\"app_order\">\n" +
  "            <columns>\n" +
  "                <column name=\"orderId\" mandatory=\"true\" defaultValue=\"auto-uuid\" stdSqlType=\"VARCHAR\"/>\n" +
  "                <column name=\"amount\" stdSqlType=\"INTEGER\"/>\n" +
  "                <column name=\"remark\" precision=\"200\" stdSqlType=\"VARCHAR\"/>\n" +
  "            </columns>\n" +
  "        </entity>\n" +
  "    </entities>\n" +
  "</orm>\n" +
  ""

///|
///文本常量 xmlmodel_text_285
let xmlmodel_text_285 : String = "<xbiz entity=\"app.AuditLog\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <actions>\n" +
  "        <query name=\"findFirst\">\n" +
  "            <arg name=\"query\" type=\"io.nop.api.core.beans.query.QueryBean\"/>\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </query>\n" +
  "    </actions>\n" +
  "</xbiz>\n" +
  ""

///|
///文本常量 xmlmodel_text_286
let xmlmodel_text_286 : String = "<xbiz entity=\"app.ExportTask\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <actions>\n" +
  "        <mutation name=\"purgeFinished\">\n" +
  "            <source>svc.purge()</source>\n" +
  "            <auth roles=\"op\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</xbiz>\n" +
  ""

///|
///文本常量 xmlmodel_text_287
let xmlmodel_text_287 : String = "<xbiz entity=\"app.Order\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <actions>\n" +
  "        <mutation name=\"saveDraft\" auth=\"role:editor\">\n" +
  "            <source>svc.saveDraft(entity)</source>\n" +
  "        </mutation>\n" +
  "        <query name=\"findPage\">\n" +
  "            <arg name=\"query\" type=\"io.nop.api.core.beans.query.QueryBean\"/>\n" +
  "        </query>\n" +
  "    </actions>\n" +
  "</xbiz>\n" +
  ""

///|
///文本常量 xmlmodel_text_288
let xmlmodel_text_288 : String = "<designer x:schema=\"/nop/schema/designer/graph-designer.xdef\" editorType=\"oa-flow\"\n" +
  "          xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:v=\"v\">\n" +
  "\n" +
  "    <imports>\n" +
  "        <import name=\"NodeTitleShell\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "        <import name=\"NodeContent\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "        <import name=\"ContentPlaceholder\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "        <import name=\"NodeTitle\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "        <import name=\"ConditionNodeTitle\" from=\"@nop-chaos/plugin-dingflow\"/>\n" +
  "    </imports>\n" +
  "\n" +
  "    <nodes>\n" +
  "        <node name=\"start\" icon=\"start-node\" kind=\"start\" label=\"Start\" propsForm=\"start\">\n" +
  "            <template>\n" +
  "                <NodeTitleShell\n" +
  "                        className=\"node-title start-node-title\"\n" +
  "                        v:style=\"{backgroundColor: material.color}\">\n" +
  "                    {{ node.name || t(material.label || '')}}\n" +
  "                </NodeTitleShell>\n" +
  "                <NodeContent className=\"content\">\n" +
  "                    <ContentPlaceholder v:text=\"node.label || t(material.info)\"/>\n" +
  "                    <i class=\"fas fa-angle-right arrow\"/>\n" +
  "                </NodeContent>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"end\" icon=\"end-node\" label=\"Finish\" kind=\"end\">\n" +
  "            <template>\n" +
  "                <div class=\"end-node-circle\"/>\n" +
  "                <div class=\"end-node-text\">{{t('finish')}}</div>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"approver\" label=\"Approver\" propsForm=\"approver\">\n" +
  "            <template>\n" +
  "                <NodeTitle\n" +
  "                        v:node=\"node\"\n" +
  "                        v:material=\"material\"\n" +
  "                        v:closable=\"editable &amp;&amp; material.deletable\"\n" +
  "                        v:editable=\"editable\"\n" +
  "                />\n" +
  "                <NodeContent className=\"content\">\n" +
  "                    <ContentPlaceholder v:text=\"t(material.info)\"/>\n" +
  "                    <i class=\"fas fa-angle-right arrow\"/>\n" +
  "                </NodeContent>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"notifier\" base=\"approver\" label=\"Notifier\"/>\n" +
  "\n" +
  "        <node name=\"audit\" base=\"approver\" label=\"Auditer\"/>\n" +
  "\n" +
  "        <node name=\"condition\" kind=\"condition\" label=\"Condition\">\n" +
  "            <template>\n" +
  "                <ConditionNodeTitle v:node=\"node\" v:parent=\"parent\" v:index=\"index\" v:editable=\"editable\"/>\n" +
  "                <NodeContent class=\"content\">\n" +
  "                    <ContentPlaceholder v:text=\"t('pleaseSetCondition')\"/>\n" +
  "                </NodeContent>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "    </nodes>\n" +
  "\n" +
  "    <forms>\n" +
  "        <form id=\"starter\">\n" +
  "            <layout>\n" +
  "                name\n" +
  "                label\n" +
  "            </layout>\n" +
  "\n" +
  "            <cells>\n" +
  "                <cell id=\"name\" stdDomain=\"string\" label=\"名称\">\n" +
  "                </cell>\n" +
  "\n" +
  "                <cell id=\"label\" stdDomain=\"string\" label=\"显示文本\" />\n" +
  "            </cells>\n" +
  "        </form>\n" +
  "\n" +
  "        <form id=\"approver\">\n" +
  "            <layout>\n" +
  "                data\n" +
  "            </layout>\n" +
  "\n" +
  "            <cells>\n" +
  "                <cell id=\"data\" stdDomain=\"string\" label=\"数据\" />\n" +
  "            </cells>\n" +
  "        </form>\n" +
  "    </forms>\n" +
  "</designer>"

///|
///文本常量 xmlmodel_text_289
let xmlmodel_text_289 : String = "<designer x:schema=\"/nop/schema/designer/graph-designer.xdef\" editorType=\"oa-flow\"\n" +
  "          xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ext=\"ext\">\n" +
  "    <actions>\n" +
  "        <action id=\"zoomIn\" label=\"放大\" actionType=\"designer:zoomIn\"/>\n" +
  "        <action id=\"zoomOut\" label=\"缩小\" actionType=\"designer:zoomOut\"/>\n" +
  "        <action id=\"exportPng\" label=\"导出图片\" actionType=\"designer:exportPng\"/>\n" +
  "    </actions>\n" +
  "\n" +
  "    <style><![CDATA[\n" +
  ".start-node, .end-node {\n" +
  "  height: 64px;\n" +
  "  width: 64px;\n" +
  "  border-radius: 50%;\n" +
  "  line-height: 64px;\n" +
  "  color: #fff;\n" +
  "  text-align: center;\n" +
  "}\n" +
  "\n" +
  ".start-node {\n" +
  "  background-color: #338aff;\n" +
  "}\n" +
  "\n" +
  ".end-node {\n" +
  "  background-color: #666;\n" +
  "}\n" +
  "\n" +
  ".other-node, .condition-node {\n" +
  "  width: 224px;\n" +
  "  border-radius: 4px;\n" +
  "  color: #666;\n" +
  "  background: #fff;\n" +
  "  box-shadow: 0 0 8px rgba(0, 0, 0, 0.08);\n" +
  "}\n" +
  "\n" +
  ".other-node {\n" +
  "  height: 118px;\n" +
  "  padding: 16px;\n" +
  "  display: flex;\n" +
  "  flex-direction: column;\n" +
  "}\n" +
  "\n" +
  ".condition-node {\n" +
  "  height: 44px;\n" +
  "  padding: 12px 16px;\n" +
  "}\n" +
  "\n" +
  ".nop-flow-builder{\n" +
  "  width: 100%;\n" +
  "  height: 100%;\n" +
  "}\n" +
  "\n" +
  ".ant-popover-inner-content {\n" +
  "  white-space: nowrap;\n" +
  "}\n" +
  "    ]]></style>\n" +
  "\n" +
  "    <nodes>\n" +
  "        <node name=\"start\" base=\"start\" label=\"起始步骤\">\n" +
  "            <template>\n" +
  "                <div class=\"start-node\">{{node.label}}</div>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"end\" base=\"end\" label=\"结束步骤\">\n" +
  "            <template>\n" +
  "                <div class=\"end-node\">{{node.label}}</div>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"sign-node\" label=\"审批步骤\" propsForm=\"sign-props\">\n" +
  "            <template>\n" +
  "                <div class=\"other-node\">{{node.label}}</div>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"condition-node\" label=\"条件节点\" propsForm=\"condition-props\">\n" +
  "            <template>\n" +
  "                <div class=\"condition-node\">{{node.label}}</div>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"branch-node\" label=\"分支节点\" propsForm=\"branch-props\" ext:conditionNodeType=\"condition-node\">\n" +
  "            <template>\n" +
  "                <div class=\"other-node\">{{node.label}}</div>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"common-node\" base=\"common\" label=\"普通步骤\">\n" +
  "            <template>\n" +
  "                <div class=\"other-node\">{{node.label}}</div>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "\n" +
  "        <node name=\"cc-node\" base=\"common\" label=\"传阅步骤\">\n" +
  "            <template>\n" +
  "                <div class=\"other-node\">{{node.label}}</div>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "    </nodes>\n" +
  "\n" +
  "    <forms>\n" +
  "        <form id=\"sign-props\">\n" +
  "            <layout>\n" +
  "                label\n" +
  "            </layout>\n" +
  "            <cells>\n" +
  "                <cell id=\"label\" stdDomain=\"string\"/>\n" +
  "            </cells>\n" +
  "        </form>\n" +
  "    </forms>\n" +
  "\n" +
  "</designer>"

///|
///文本常量 xmlmodel_text_290
let xmlmodel_text_290 : String = "<designer x:schema=\"/nop/schema/designer/graph-designer.xdef\"\n" +
  "x:extends=\"/nop/wf/designer/dingflow.graph-designer.xml\">\n" +
  "\n" +
  "\n" +
  "    <nodes>\n" +
  "        <node name=\"invalid\" icon=\"start-node\"  label=\"Step\">\n" +
  "            <template>\n" +
  "               <InvalidComponent/>\n" +
  "            </template>\n" +
  "        </node>\n" +
  "    </nodes>\n" +
  "</designer>"

///|
/// `xml-model` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xmlmodel_corpus_items() -> Array[ModelXmlModelCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/read-spill.tool.xml",
      rel_path: "nop/ai/tools/read-spill.tool.xml",
      sha256: "4b863e3f33700d54b8ed1759fcb4712ac6377b1c54267e8e3d6f79de28d288d6",
      text: xmlmodel_text_0,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/set-active-tags.tool.xml",
      rel_path: "nop/ai/tools/set-active-tags.tool.xml",
      sha256: "d91130feb8c97674f5df33f575797098fe53de1e65ec88263611baadeeb0ae67",
      text: xmlmodel_text_1,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/task-output.tool.xml",
      rel_path: "nop/ai/tools/task-output.tool.xml",
      sha256: "075f3013215a79b63304c364ced185d09cd1196d41504de8bf79ee7b0de48dc8",
      text: xmlmodel_text_2,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/task-stop.tool.xml",
      rel_path: "nop/ai/tools/task-stop.tool.xml",
      sha256: "d25319105335603ae588e23ddee795d875cb5715b98dc073b021a8edb2bd49ac",
      text: xmlmodel_text_3,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/team-execute-flow.tool.xml",
      rel_path: "nop/ai/tools/team-execute-flow.tool.xml",
      sha256: "8b261e6b1a6b41f62620a394acc90a047b6eb3658c79e6dfbb8d11afbc265566",
      text: xmlmodel_text_4,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/team-send-message.tool.xml",
      rel_path: "nop/ai/tools/team-send-message.tool.xml",
      sha256: "df5f89e78f9667f2b2e4caa8eb21cdae62ce5490cee431c046ea1c32a9972a4f",
      text: xmlmodel_text_5,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/team-status.tool.xml",
      rel_path: "nop/ai/tools/team-status.tool.xml",
      sha256: "7b2e53e710e21637490f7fa88e84f165208caf766aad574545a1b105c08be7fb",
      text: xmlmodel_text_6,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/team-task-create.tool.xml",
      rel_path: "nop/ai/tools/team-task-create.tool.xml",
      sha256: "12f1a5e167fe26bfbba7ad02d21f4679e7ba4db8be456cacedc97c0d37e1e6b7",
      text: xmlmodel_text_7,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/ai/tools/team-task-update.tool.xml",
      rel_path: "nop/ai/tools/team-task-update.tool.xml",
      sha256: "baf2283d3cca726b68f6d87007da585391b08656bff00010f1b31ab41c9ff3c6",
      text: xmlmodel_text_8,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/_delta/default/test-team-delta-base.agent.xml",
      rel_path: "_delta/default/test-team-delta-base.agent.xml",
      sha256: "014ed9121f7efa406648e36ab794100fd7e2813a13e914376ff1b834135b2bfd",
      text: xmlmodel_text_9,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/nop/ai/llm/test-provider.llm.xml",
      rel_path: "nop/ai/llm/test-provider.llm.xml",
      sha256: "0a46dc3e241ebc774f4ccff79234720b2708981cada1ce9bb58a32a03a1318c4",
      text: xmlmodel_text_10,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-agent.agent.xml",
      rel_path: "test-agent.agent.xml",
      sha256: "7af1b9f07e485b40d7deaae09dbc5c5f0134ef1867de2bea3fcf9a3bce32b2b0",
      text: xmlmodel_text_11,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-background-agent.agent.xml",
      rel_path: "test-background-agent.agent.xml",
      sha256: "6046a311fed7ef9e2c97c713a537229633113d87175b7d8269079890c3216b04",
      text: xmlmodel_text_12,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-filter-chain.agent.xml",
      rel_path: "test-filter-chain.agent.xml",
      sha256: "dfa4afbb4342fec2dd58c283359c8c4c724422bd45252f5109579a9e5c23de00",
      text: xmlmodel_text_13,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-leaf-agent-path.agent.xml",
      rel_path: "test-leaf-agent-path.agent.xml",
      sha256: "bd894044f14545ab734b12da8e3d8aa8288566c2394d3532611c894c3061ea2f",
      text: xmlmodel_text_14,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-leaf-agent.agent.xml",
      rel_path: "test-leaf-agent.agent.xml",
      sha256: "1a80e800006cd46d582f601b851a66d6a83232922e1a4fa077132e2e07c027f9",
      text: xmlmodel_text_15,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-middle-agent-path.agent.xml",
      rel_path: "test-middle-agent-path.agent.xml",
      sha256: "321f44eb754cb2892f88360e2e026cd7c6e76fc6f60f1c1efe3275907d4666f9",
      text: xmlmodel_text_16,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-middle-agent.agent.xml",
      rel_path: "test-middle-agent.agent.xml",
      sha256: "0946c31591b0a88b0ef4139bbc836bf8479a6dcc17060a386f2340c91aa5cabb",
      text: xmlmodel_text_17,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-nested-leaf-rules.agent.xml",
      rel_path: "test-nested-leaf-rules.agent.xml",
      sha256: "4ac005103f9683813baaecbdabfb3011b913d7d7165692addc43543e0a72efec",
      text: xmlmodel_text_18,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-nested-middle-rules.agent.xml",
      rel_path: "test-nested-middle-rules.agent.xml",
      sha256: "322ee67e833db3d1601262122ac266fa7e25249adc965f7d25235307d78d477a",
      text: xmlmodel_text_19,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-nested-parent-rules.agent.xml",
      rel_path: "test-nested-parent-rules.agent.xml",
      sha256: "acadd55090b7b2d6bf6a8c0431ef4a6b45b1f21881cad06a372f7857e39f3c78",
      text: xmlmodel_text_20,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-parent-agent-no-workdir.agent.xml",
      rel_path: "test-parent-agent-no-workdir.agent.xml",
      sha256: "451e19a926db02ec2f45223d66411ad26ef06e1ae8d8ae684c3fb61ab39bc37d",
      text: xmlmodel_text_21,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-parent-agent-path-rules.agent.xml",
      rel_path: "test-parent-agent-path-rules.agent.xml",
      sha256: "7c211626ce32ea85265000b97efc799b0903c87cb662a3e5145978e30c46848e",
      text: xmlmodel_text_22,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-parent-agent-path.agent.xml",
      rel_path: "test-parent-agent-path.agent.xml",
      sha256: "ec0233aa138b748b02013be2caa9694adc4435beb9d16286be5c95bd647e4a63",
      text: xmlmodel_text_23,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-parent-agent.agent.xml",
      rel_path: "test-parent-agent.agent.xml",
      sha256: "f698ab5f51d756f72c9b5a6ac1a7388f97910d76fbe380da903b5b57d081e6a7",
      text: xmlmodel_text_24,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-plan-agent.agent.xml",
      rel_path: "test-plan-agent.agent.xml",
      sha256: "d102eb233b428c9df3e40ce1ed60aa36c9da55ea09cea418bfb9105380654dc2",
      text: xmlmodel_text_25,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-quota-lead.agent.xml",
      rel_path: "test-quota-lead.agent.xml",
      sha256: "5eff1b480aaa8901711a783aa699e29873884f1e3b5282e59ef697c92b6b607b",
      text: xmlmodel_text_26,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-quota-member-a.agent.xml",
      rel_path: "test-quota-member-a.agent.xml",
      sha256: "0536f5159b1609fdf486baf4f4ee47b80fb0bee637d7b6b58f27cc0321cffed4",
      text: xmlmodel_text_27,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-quota-member-b.agent.xml",
      rel_path: "test-quota-member-b.agent.xml",
      sha256: "7a8ef5a95bb3a19d60af20a33e91ad11dee6d65624678f76b0f2e1290255571f",
      text: xmlmodel_text_28,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-react-agent.agent.xml",
      rel_path: "test-react-agent.agent.xml",
      sha256: "ddca11f19b6fa32b9ea2ce220a39b7275fe0200b66a356f11371b065ccf57b94",
      text: xmlmodel_text_29,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-recipe-agent-no-ref.agent.xml",
      rel_path: "test-recipe-agent-no-ref.agent.xml",
      sha256: "e4d3dce9735ba7b5cc1c6356845af942313e45e411fac8d8acb0379f7de7754b",
      text: xmlmodel_text_30,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-recipe-agent.agent.xml",
      rel_path: "test-recipe-agent.agent.xml",
      sha256: "e11194192a88fbbc14683a78d7a402a535a7811afb99f1ccc6523d8934e38241",
      text: xmlmodel_text_31,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-recipe-no-name.recipe.xml",
      rel_path: "test-recipe-no-name.recipe.xml",
      sha256: "2cec0574f080aa26f9a16b3d2231076c48eac0ce97822478837275388c79a2ac",
      text: xmlmodel_text_32,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-recipe-r1.recipe.xml",
      rel_path: "test-recipe-r1.recipe.xml",
      sha256: "354a0bc58cccee998339242862a311d9a127078e3d089e82467e2a5957982ac3",
      text: xmlmodel_text_33,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-recipe-r2.recipe.xml",
      rel_path: "test-recipe-r2.recipe.xml",
      sha256: "42ce50ec05f74c72442d0b56fb8af45d25cb35424cc310e02ab8a1b53ee0c206",
      text: xmlmodel_text_34,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-recursive-a.agent.xml",
      rel_path: "test-recursive-a.agent.xml",
      sha256: "d9cfb6e15719e7968ff9a183c885ea9b0fa12963ce7541dd127db77467bf65cc",
      text: xmlmodel_text_35,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-recursive-b.agent.xml",
      rel_path: "test-recursive-b.agent.xml",
      sha256: "d48018c3047b67ae41f44706cf7f54bef471780752ea425de9db7dddab58cdb9",
      text: xmlmodel_text_36,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-single-turn-agent.agent.xml",
      rel_path: "test-single-turn-agent.agent.xml",
      sha256: "431ec0f932f7985f2020bc20313d5f22c6163997d53fdc8a984b506e04c44082",
      text: xmlmodel_text_37,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-sub-agent-path-rules.agent.xml",
      rel_path: "test-sub-agent-path-rules.agent.xml",
      sha256: "9ce9ac0a00734ef639ba47cfa1911254507e32079e4b62c02c5ffd0a76dd6f31",
      text: xmlmodel_text_38,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-sub-agent-path.agent.xml",
      rel_path: "test-sub-agent-path.agent.xml",
      sha256: "c40c447b4edb0ae3e16633f16c6971e3d21003294f1a5194ada306e7bcfea814",
      text: xmlmodel_text_39,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-sub-agent-wide.agent.xml",
      rel_path: "test-sub-agent-wide.agent.xml",
      sha256: "5f9cb4aa4de8755d53d1c63f57370d27b9702e5f69eb05c69ae51ed655758ddc",
      text: xmlmodel_text_40,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-team-delta-base.agent.xml",
      rel_path: "test-team-delta-base.agent.xml",
      sha256: "8a19c8c8edc15723edf19bce7ece813d1b0beb46a15c6ab8de05810225f9f4f8",
      text: xmlmodel_text_41,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-team-lead.agent.xml",
      rel_path: "test-team-lead.agent.xml",
      sha256: "c2aac5fa77009ac9f3b3c80a7f19f75c25d0dc447e8505cf121da03352f2414f",
      text: xmlmodel_text_42,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-team-member-a.agent.xml",
      rel_path: "test-team-member-a.agent.xml",
      sha256: "d56d6680974bae90d590a55843589d266d62e847f0431f4162993a957bb4a7d5",
      text: xmlmodel_text_43,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-team-member-b.agent.xml",
      rel_path: "test-team-member-b.agent.xml",
      sha256: "18fc86a4926c7fedd504f11a6eb1b72904e7b3f62c023083d55c90ef9c0e20f2",
      text: xmlmodel_text_44,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-team-member-ghost.agent.xml",
      rel_path: "test-team-member-ghost.agent.xml",
      sha256: "0bae45b478da264f20a1bd1bb0b25bc87b5eb7c119729037da50ca8f9f8dfbf1",
      text: xmlmodel_text_45,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test-unknown-mode-agent.agent.xml",
      rel_path: "test-unknown-mode-agent.agent.xml",
      sha256: "5193632e17d720b558371d8d0dbb490cc7fed35d2f2d560588fe7dbeca59aca8",
      text: xmlmodel_text_46,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test/test-agent-plan.agent-plan.xml",
      rel_path: "test/test-agent-plan.agent-plan.xml",
      sha256: "8a481410d905a70c7050cfc7a45aa16f6f78d94412acdf319667ff60f31e3c8f",
      text: xmlmodel_text_47,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test/test-cross-phase-dag-plan.agent-plan.xml",
      rel_path: "test/test-cross-phase-dag-plan.agent-plan.xml",
      sha256: "2e71a7d52838d7a4d9d8d8c86c75de12130d397a41289c346e70bbab7f23ec6b",
      text: xmlmodel_text_48,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test/test-cyclic-plan.agent-plan.xml",
      rel_path: "test/test-cyclic-plan.agent-plan.xml",
      sha256: "f36cd0124ab7746176f47f1ce8c05d64924fd25785d53483e6ea93fd23c1607e",
      text: xmlmodel_text_49,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test/test-dangling-deps-plan.agent-plan.xml",
      rel_path: "test/test-dangling-deps-plan.agent-plan.xml",
      sha256: "2f1ff2442759b63b40a5f02fb9106b4df7efe25d5c94b71fa053a55bee68854c",
      text: xmlmodel_text_50,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/test/test-gate-plan.agent-plan.xml",
      rel_path: "test/test-gate-plan.agent-plan.xml",
      sha256: "d11fae6b9008222cfc30ae3c43cba44e96a64b69f6ac5d536beba369d1d7450b",
      text: xmlmodel_text_51,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/tasks/ai-coder.task-lib.xml",
      rel_path: "nop/ai/tasks/ai-coder.task-lib.xml",
      sha256: "fe11ab8ee0e94cc483280a12ba372938d17f1bc7efbc5f431056e20173347845",
      text: xmlmodel_text_52,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/converter/registry/ai-coder.convert.xml",
      rel_path: "nop/converter/registry/ai-coder.convert.xml",
      sha256: "9cc47d04798ccf30aa39b68c72343ceca65d8314019a8c62f1ab28698be2cb58",
      text: xmlmodel_text_53,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/azure.llm.xml",
      rel_path: "nop/ai/llm/azure.llm.xml",
      sha256: "6f509621ba78314daa07cdf03daed5facd05933414498799d8158b911e265d58",
      text: xmlmodel_text_54,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/bailian.llm.xml",
      rel_path: "nop/ai/llm/bailian.llm.xml",
      sha256: "2f941f7250256b532db2d576bb12b441624342be7cf90176ce15a0fcebc62df7",
      text: xmlmodel_text_55,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/claude.llm.xml",
      rel_path: "nop/ai/llm/claude.llm.xml",
      sha256: "217bbc1bb1eb08b8972f679ecdabb61ba934b7b46dfc9ee4a3b18cf8672601bf",
      text: xmlmodel_text_56,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/deepseek.llm.xml",
      rel_path: "nop/ai/llm/deepseek.llm.xml",
      sha256: "bd2cef184e6e117a166b76b517c236275a4a2f5f0b00e46904b96b63a7cb3263",
      text: xmlmodel_text_57,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/default.llm.xml",
      rel_path: "nop/ai/llm/default.llm.xml",
      sha256: "d357b48e5b1784aababa49de1a6b3f05ef242a3114258206be7a5f6a3cfa1963",
      text: xmlmodel_text_58,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/free.llm.xml",
      rel_path: "nop/ai/llm/free.llm.xml",
      sha256: "3ee5c2d1b2c587e44149f7fa7526b39026df2cce2c731e58afcab09d60820c24",
      text: xmlmodel_text_59,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/gemini.llm.xml",
      rel_path: "nop/ai/llm/gemini.llm.xml",
      sha256: "d7e17a666cf8a1f150fa24b7ac61aff38e5a58bc5c370e74edea74a536503e46",
      text: xmlmodel_text_60,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/lm-studio.llm.xml",
      rel_path: "nop/ai/llm/lm-studio.llm.xml",
      sha256: "1e06563438a1b4c06d71908b406f356ee507d2b8e8aca995b8ad323834cfb656",
      text: xmlmodel_text_61,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/ollama.llm.xml",
      rel_path: "nop/ai/llm/ollama.llm.xml",
      sha256: "c843d83a10442e5fb6bbb900b6509d576020ea0fd28d58676f05222be46a2704",
      text: xmlmodel_text_62,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/llm/volcengine.llm.xml",
      rel_path: "nop/ai/llm/volcengine.llm.xml",
      sha256: "0ff65fed0bc56e37a1394cc692530b4021ddf7f54d58425c5ab2f1cf924cb749",
      text: xmlmodel_text_63,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/_default.llm-failover.xml",
      rel_path: "nop/ai/llm/_default.llm-failover.xml",
      sha256: "fd43354348386e63b758eb3b8bd9de703ad72b2b9874bcba279bfb79ca9ef074",
      text: xmlmodel_text_64,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/_default.model-class.xml",
      rel_path: "nop/ai/llm/_default.model-class.xml",
      sha256: "ec96dcb9d539d90b2025198e09620014fd7569ed7b93c5cdddc9b3f20e595103",
      text: xmlmodel_text_65,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/responses-test.llm.xml",
      rel_path: "nop/ai/llm/responses-test.llm.xml",
      sha256: "54470bd8f9df90e8d247b7f229807c106ee0f797a40805f4047db5682f5e6f3e",
      text: xmlmodel_text_66,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/test-accounts.llm.xml",
      rel_path: "nop/ai/llm/test-accounts.llm.xml",
      sha256: "0dac5c440752b2a263f53241ebe4015a76c254553e867bce03d145efe3bce773",
      text: xmlmodel_text_67,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/test-concurrency-misc.llm.xml",
      rel_path: "nop/ai/llm/test-concurrency-misc.llm.xml",
      sha256: "9a1816c7920065271c91d4fb87e2b9616a45b287e9eab50dd3cf6e6206bd974b",
      text: xmlmodel_text_68,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/test-embed-badstyle.llm.xml",
      rel_path: "nop/ai/llm/test-embed-badstyle.llm.xml",
      sha256: "d593eb93b72937e595b56daee3f270adefec238b91bf6af869239343e3ea8d13",
      text: xmlmodel_text_69,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/test-embed.llm.xml",
      rel_path: "nop/ai/llm/test-embed.llm.xml",
      sha256: "6dce696bcc89822cea40d9cb3883e8d657324aa451946de73d213beeb85e3946",
      text: xmlmodel_text_70,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/test-failover.llm.xml",
      rel_path: "nop/ai/llm/test-failover.llm.xml",
      sha256: "89c23708bb8a0b0613a3fa34b795c4fdbde63de9b9d0ae80ae0c19d82b91b93c",
      text: xmlmodel_text_71,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/test-modelclass.llm.xml",
      rel_path: "nop/ai/llm/test-modelclass.llm.xml",
      sha256: "7715f649aeb2918093b8d3d683352e1e43a69ae5b1c1fb20fa537743acb7c919",
      text: xmlmodel_text_72,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/llm/test-sat.llm.xml",
      rel_path: "nop/ai/llm/test-sat.llm.xml",
      sha256: "fe3ab22197709d1d8b8f8a7b1426affe77557e146cac59478d9d3b34798e7488",
      text: xmlmodel_text_73,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/pricing/_default.pricing.xml",
      rel_path: "nop/ai/pricing/_default.pricing.xml",
      sha256: "de2575958a0980f68f2aaa7870c07bbe94ea1e1feeea16758885ae96a1e77435",
      text: xmlmodel_text_74,
    },
    {
      path: "nop-ai/nop-ai-core/src/test/resources/_vfs/nop/ai/pricing/test-invalid.pricing.xml",
      rel_path: "nop/ai/pricing/test-invalid.pricing.xml",
      sha256: "54f99bf4cd70db135aa01cd346d9ca20c517e046659d6faaa3821de12da92b17",
      text: xmlmodel_text_75,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/_default.llm-failover.xml",
      rel_path: "nop/ai/llm/_default.llm-failover.xml",
      sha256: "36c9165752aa4c45ae0e69762f887f064b457b4039fe9f7a65e76c27aee86b59",
      text: xmlmodel_text_76,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/_default.model-class.xml",
      rel_path: "nop/ai/llm/_default.model-class.xml",
      sha256: "7f37865e36d2be443f422d7c5e4505ff35fc0366c0713ed396ebd221d331416a",
      text: xmlmodel_text_77,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/cost-rule-test/_default.model-class.xml",
      rel_path: "nop/ai/llm/cost-rule-test/_default.model-class.xml",
      sha256: "c572f0f291609de77fa3213982514e02d997cc1f20cad26f2bbb2679726d29db",
      text: xmlmodel_text_78,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/gw-anthropic.llm.xml",
      rel_path: "nop/ai/llm/gw-anthropic.llm.xml",
      sha256: "199541ca2c73ce1729c245bdaa3cea0484b464fae903dadd5a662344e9e2ccd7",
      text: xmlmodel_text_79,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/gw-cache.llm.xml",
      rel_path: "nop/ai/llm/gw-cache.llm.xml",
      sha256: "e6325ae1bda7b84d1e62f9b6dc121058eb015bd584bc591e7c5a77e27f979e02",
      text: xmlmodel_text_80,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/gw-rl.llm.xml",
      rel_path: "nop/ai/llm/gw-rl.llm.xml",
      sha256: "8df05002b01d30edaf05f68b1cf43c07c1baebdce765f7ce90f16998dec84c04",
      text: xmlmodel_text_81,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/gw-sat.llm.xml",
      rel_path: "nop/ai/llm/gw-sat.llm.xml",
      sha256: "f6a033a76002233b26271403d08ace76f3baaee503814e6c604c4cb0957cb516",
      text: xmlmodel_text_82,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/gw-test.llm.xml",
      rel_path: "nop/ai/llm/gw-test.llm.xml",
      sha256: "7015810d9d575f49a0c6cce87f4772f11b9e1df008cee84eb993fe6457699e0d",
      text: xmlmodel_text_83,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/gw-test2.llm.xml",
      rel_path: "nop/ai/llm/gw-test2.llm.xml",
      sha256: "f8bfe5bffcbdeac17c928a727ab5c2bd240c2bb36268b744a69606c6556669b8",
      text: xmlmodel_text_84,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/responses-entry-test.llm.xml",
      rel_path: "nop/ai/llm/responses-entry-test.llm.xml",
      sha256: "5aaac63052defe4f5cfdc54a3375e903e5cd5533332cdf8493e476d6790575cb",
      text: xmlmodel_text_85,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/routing-test/_default.llm-failover.xml",
      rel_path: "nop/ai/llm/routing-test/_default.llm-failover.xml",
      sha256: "fd43354348386e63b758eb3b8bd9de703ad72b2b9874bcba279bfb79ca9ef074",
      text: xmlmodel_text_86,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/routing-test/_default.model-class.xml",
      rel_path: "nop/ai/llm/routing-test/_default.model-class.xml",
      sha256: "ec96dcb9d539d90b2025198e09620014fd7569ed7b93c5cdddc9b3f20e595103",
      text: xmlmodel_text_87,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/test-accounts.llm.xml",
      rel_path: "nop/ai/llm/test-accounts.llm.xml",
      sha256: "0dac5c440752b2a263f53241ebe4015a76c254553e867bce03d145efe3bce773",
      text: xmlmodel_text_88,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/test-failover.llm.xml",
      rel_path: "nop/ai/llm/test-failover.llm.xml",
      sha256: "89c23708bb8a0b0613a3fa34b795c4fdbde63de9b9d0ae80ae0c19d82b91b93c",
      text: xmlmodel_text_89,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/test-modelclass.llm.xml",
      rel_path: "nop/ai/llm/test-modelclass.llm.xml",
      sha256: "7715f649aeb2918093b8d3d683352e1e43a69ae5b1c1fb20fa537743acb7c919",
      text: xmlmodel_text_90,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/llm/test-sat.llm.xml",
      rel_path: "nop/ai/llm/test-sat.llm.xml",
      sha256: "fe3ab22197709d1d8b8f8a7b1426affe77557e146cac59478d9d3b34798e7488",
      text: xmlmodel_text_91,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/pricing/_default.pricing.xml",
      rel_path: "nop/ai/pricing/_default.pricing.xml",
      sha256: "090a9013a9b3c658d274f8ca1ff912a973c9e44cbd2205cb23bcbf7c8dde27bd",
      text: xmlmodel_text_92,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/pricing/c8-stream.pricing.xml",
      rel_path: "nop/ai/pricing/c8-stream.pricing.xml",
      sha256: "c2faaa15a8f6045fb01a183ebd7d5f475c45bf4ee341e94e509112ab8ebad28c",
      text: xmlmodel_text_93,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/ai/pricing/cost-rule-test/_default.pricing.xml",
      rel_path: "nop/ai/pricing/cost-rule-test/_default.pricing.xml",
      sha256: "eb2684fb032fc7de22efc4ce5b60e5990664ebc9261310312d67dad82c8626bc",
      text: xmlmodel_text_94,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/test/responses-entry.gateway.xml",
      rel_path: "nop/test/responses-entry.gateway.xml",
      sha256: "600298476982f75006527bf2a8ea2f23f7cdc18fa220c919a5f3943f2784394c",
      text: xmlmodel_text_95,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/test/responses-entry.model-class.xml",
      rel_path: "nop/test/responses-entry.model-class.xml",
      sha256: "dbc5596d047510d45e5b483a6fdca8532504566eef2a30d29cda77805dbf0d88",
      text: xmlmodel_text_96,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/test/w7-failover.gateway.xml",
      rel_path: "nop/test/w7-failover.gateway.xml",
      sha256: "bc4a9142eadb293a5da73d71a4477c72ccd294ec01a999ce21e00b54e7ecde86",
      text: xmlmodel_text_97,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/test/wi3-models.model-class.xml",
      rel_path: "nop/test/wi3-models.model-class.xml",
      sha256: "c6a0ea9b74fa30cdf074be33199a126ab0c4449754a8482683cb5b3d2a1115e0",
      text: xmlmodel_text_98,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/test/resources/_vfs/nop/test/wi3-openai.gateway.xml",
      rel_path: "nop/test/wi3-openai.gateway.xml",
      sha256: "8b9477d7c6c1d1e04c616854bcf0748191e481ff8266ad2c9639a3e5a28e4955",
      text: xmlmodel_text_99,
    },
    {
      path: "nop-ai/nop-ai-service/src/test/resources/_vfs/nop/ai/pricing/test-invalid-multiplier.pricing.xml",
      rel_path: "nop/ai/pricing/test-invalid-multiplier.pricing.xml",
      sha256: "1803c0988974125b64389bede0cadf94a08bd5430fd027662a7206fee73c1abe",
      text: xmlmodel_text_100,
    },
    {
      path: "nop-ai/nop-ai-service/src/test/resources/_vfs/nop/ai/pricing/test-invalid-overlap.pricing.xml",
      rel_path: "nop/ai/pricing/test-invalid-overlap.pricing.xml",
      sha256: "c8f162df7b38aa4b63aee0f6e6c18b060f3d1856cbd0011e5b199d758d6d125d",
      text: xmlmodel_text_101,
    },
    {
      path: "nop-ai/nop-ai-service/src/test/resources/_vfs/nop/ai/pricing/test-legal.pricing.xml",
      rel_path: "nop/ai/pricing/test-legal.pricing.xml",
      sha256: "0f743c988aacabd14f8aef64ce6b23314b4b53ef232b458b6871e1e0a1e01f77",
      text: xmlmodel_text_102,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/apply-delta.tool.xml",
      rel_path: "nop/ai/tools/apply-delta.tool.xml",
      sha256: "9768b8c27f408f14929c9a262f703ca170a9366de51264f8a2a041d01793a8ad",
      text: xmlmodel_text_103,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/ask-oracle.tool.xml",
      rel_path: "nop/ai/tools/ask-oracle.tool.xml",
      sha256: "38557af3af65f45c9669aa761f0724fc3e862767beed89ca38b6d03d6518ec47",
      text: xmlmodel_text_104,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/bash.tool.xml",
      rel_path: "nop/ai/tools/bash.tool.xml",
      sha256: "eddfdc63efe97f1b21475bd3af0a05c914a1eb61a0a2d6c5a159651681a88f02",
      text: xmlmodel_text_105,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/call-agent.tool.xml",
      rel_path: "nop/ai/tools/call-agent.tool.xml",
      sha256: "f9c203bfbf08ad78fe9b19e95c83fd2f8a812323668d6d36487490837878601a",
      text: xmlmodel_text_106,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/copy-file.tool.xml",
      rel_path: "nop/ai/tools/copy-file.tool.xml",
      sha256: "33cad4d45a0a443c35ffb682f511dbfe16a5f143c7a0755fd93f3403d0aee485",
      text: xmlmodel_text_107,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/create-dir.tool.xml",
      rel_path: "nop/ai/tools/create-dir.tool.xml",
      sha256: "3a7b1cd4e839500031c81754b88aa054010975e77668751fbf0868f65ab8b9d1",
      text: xmlmodel_text_108,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/delete-file.tool.xml",
      rel_path: "nop/ai/tools/delete-file.tool.xml",
      sha256: "a452660aea5bad72411d17ac15b2463387a2343d5c101bf5761dcfffe9e5c5fb",
      text: xmlmodel_text_109,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/glob.tool.xml",
      rel_path: "nop/ai/tools/glob.tool.xml",
      sha256: "a07fcfe0238b91daf77066527e637e5ba53ba23933e3202c3680670c44c21fd4",
      text: xmlmodel_text_110,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/graphql-query.tool.xml",
      rel_path: "nop/ai/tools/graphql-query.tool.xml",
      sha256: "b3e4ee83568165f40dc31a8144c180dc0d3dd640c1c8afde147b7b9e55141c9c",
      text: xmlmodel_text_111,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/grep.tool.xml",
      rel_path: "nop/ai/tools/grep.tool.xml",
      sha256: "97da14a529d7d509767f47fd652e9231ab1e34af70a4495fd8bfdb89e5721d46",
      text: xmlmodel_text_112,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/http-request.tool.xml",
      rel_path: "nop/ai/tools/http-request.tool.xml",
      sha256: "1ad8f4a1b396f4ea9599e7e2ccac78fb0fd50249ecaaca38d89131538d6abac1",
      text: xmlmodel_text_113,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/jq.tool.xml",
      rel_path: "nop/ai/tools/jq.tool.xml",
      sha256: "13676199124caee359234b9e9cf245f5b5dc058d32593ec956addd3933586dd3",
      text: xmlmodel_text_114,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/list-dir.tool.xml",
      rel_path: "nop/ai/tools/list-dir.tool.xml",
      sha256: "1a9d5f3564c9b11a1d97f80536f32425f0977bd7e1cba44c11a7414db55e4d03",
      text: xmlmodel_text_115,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/move-file.tool.xml",
      rel_path: "nop/ai/tools/move-file.tool.xml",
      sha256: "6a1fcb63eb2192be1c3d95e68c4b0216192b0010d15cbfdac66a6a176cfdcb36",
      text: xmlmodel_text_116,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/patch-file.tool.xml",
      rel_path: "nop/ai/tools/patch-file.tool.xml",
      sha256: "dbd2edf0a55b35b366c41656128ff0793d394e7d5bf487320bb2f3551194888e",
      text: xmlmodel_text_117,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/read-file.tool.xml",
      rel_path: "nop/ai/tools/read-file.tool.xml",
      sha256: "b8cd9cb4441dfc718c6aaea02748938ada1018d3a305cb5e4bbe48f4d68a77bf",
      text: xmlmodel_text_118,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/read-memory.tool.xml",
      rel_path: "nop/ai/tools/read-memory.tool.xml",
      sha256: "92f25f3df5b32d9136f495b8663a862a294ed4597ea748190ce439bf64763056",
      text: xmlmodel_text_119,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/read-ref.tool.xml",
      rel_path: "nop/ai/tools/read-ref.tool.xml",
      sha256: "b860a74675f8c2fab97c9d8bd4e3afabfde5b9e42f33dd040ae4b281b778dd99",
      text: xmlmodel_text_120,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/search-engine.tool.xml",
      rel_path: "nop/ai/tools/search-engine.tool.xml",
      sha256: "9a642a739786e1caa26f01726a5bbfbfeebf77d1ef8bce13bfaf1ba496bda2a5",
      text: xmlmodel_text_121,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/search-memory.tool.xml",
      rel_path: "nop/ai/tools/search-memory.tool.xml",
      sha256: "ec078a88b63ba90dca4a8cb69fe77c81891391cd92495a847f3966d69227946e",
      text: xmlmodel_text_122,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/send-message.tool.xml",
      rel_path: "nop/ai/tools/send-message.tool.xml",
      sha256: "5e36d5ddcd0e3498aeb973c7b65c0eeec779bb1c6f9fd49d46e0f2e6ae9ce571",
      text: xmlmodel_text_123,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/skill.tool.xml",
      rel_path: "nop/ai/tools/skill.tool.xml",
      sha256: "0b8b650787135c04a18ab8fd05bbfa965bd9310b21c47b1c034154eff6b233ed",
      text: xmlmodel_text_124,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/update-todos.tool.xml",
      rel_path: "nop/ai/tools/update-todos.tool.xml",
      sha256: "88af3d374f546dea1378db48b88f405f8ce7cef2e047a8d82d1fafd55aeab2c4",
      text: xmlmodel_text_125,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/write-file.tool.xml",
      rel_path: "nop/ai/tools/write-file.tool.xml",
      sha256: "f74675cf326a758375430355c7fa2eb5cf74c186f464fc82f69d588d7dfb1f45",
      text: xmlmodel_text_126,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/ai/tools/write-memory.tool.xml",
      rel_path: "nop/ai/tools/write-memory.tool.xml",
      sha256: "5821cc719cbe6a9b0198fd5211b2805e81a9474533958d728b7dd095b3271b53",
      text: xmlmodel_text_127,
    },
    {
      path: "nop-auth/nop-auth-service/src/test/resources/_vfs/_delta/default/nop/auth/model/NopAuthUser/ItemSchema.schema.xml",
      rel_path: "_delta/default/nop/auth/model/NopAuthUser/ItemSchema.schema.xml",
      sha256: "817fb9d3bd117d090e749585f3574af2fc5217b50dd10382550baf8d258ec4e4",
      text: xmlmodel_text_128,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/test/resources/_vfs/test/batch/cra412-dispatch-metrics.batch.xml",
      rel_path: "test/batch/cra412-dispatch-metrics.batch.xml",
      sha256: "334913ecde7ccd2dc4a29cb063711b9480bc4003332b128f696ca9df1b5fd506",
      text: xmlmodel_text_129,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/test/resources/_vfs/test/batch/processor-order.batch.xml",
      rel_path: "test/batch/processor-order.batch.xml",
      sha256: "02342609908c8d9b17330148b32d4ba13d9fbd55e8655371111aa4a979bc3e74",
      text: xmlmodel_text_130,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/test/resources/_vfs/test/batch/simple.record-file.xml",
      rel_path: "test/batch/simple.record-file.xml",
      sha256: "151f57f1af4e4540c26af94fc481de510ef8ec1915f331f9f41a9626456622b8",
      text: xmlmodel_text_131,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/test/resources/_vfs/test/batch/test-import-excel.batch.xml",
      rel_path: "test/batch/test-import-excel.batch.xml",
      sha256: "76c06a7ab5cbaba4cd7e13992bebceb63ed27ab73f29c9d90dbfa81a242d536d",
      text: xmlmodel_text_132,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/test/resources/_vfs/test/batch/test-runner-simple.batch.xml",
      rel_path: "test/batch/test-runner-simple.batch.xml",
      sha256: "47a13f43119cb361f1fbc21518e0078c5f013480d9bf47ab2a8fda6e34ea38b4",
      text: xmlmodel_text_133,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/test/resources/_vfs/test/batch/test.imp.xml",
      rel_path: "test/batch/test.imp.xml",
      sha256: "45b052d8afff1350092cfb8cacfda0efe110ff174f70fb3df0973eadec164353",
      text: xmlmodel_text_134,
    },
    {
      path: "nop-batch/nop-batch-gen/src/main/resources/_vfs/nop/batch/imp/batch-gen.imp.xml",
      rel_path: "nop/batch/imp/batch-gen.imp.xml",
      sha256: "153faee519e0e6090be09f5f0c6889c064ec235617082d7efc9b33f0a3275860",
      text: xmlmodel_text_135,
    },
    {
      path: "nop-batch/nop-batch-sys/src/main/resources/_vfs/nop/batch-task/sys-event/non-broadcast-consumer.batch.xml",
      rel_path: "nop/batch-task/sys-event/non-broadcast-consumer.batch.xml",
      sha256: "3f87cb70dd3e7e7649cb484b957aaad870f615dc5da4f220b1dadd6f9f8765c6",
      text: xmlmodel_text_136,
    },
    {
      path: "nop-cluster/nop-hazelcast/nop-hazelcast-core/src/test/resources/_vfs/hazelcast.xml",
      rel_path: "hazelcast.xml",
      sha256: "85cb522f9eefa7101d7c9a797ac860bbd9cafe271a8af486fa2de25e58ec114c",
      text: xmlmodel_text_137,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/_delta/default/test/code-semantics/demo/facet.code-semantics.xml",
      rel_path: "_delta/default/test/code-semantics/demo/facet.code-semantics.xml",
      sha256: "0a3307fddfa57cf4613357e1c62d1eb28627135e556602ed6bd28c66d3a1f48d",
      text: xmlmodel_text_138,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/_delta/default/test/code-semantics/demo/usage.code-semantics.xml",
      rel_path: "_delta/default/test/code-semantics/demo/usage.code-semantics.xml",
      sha256: "320d3da78b72d089bdf411d929b3fd6cabaa84ec892322ca0ab0ff03edb63a94",
      text: xmlmodel_text_139,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/broken/missing-id.code-semantics.xml",
      rel_path: "test/code-semantics/broken/missing-id.code-semantics.xml",
      sha256: "9ec47d0c2fa1f210c709304c61e3fa218ec300cb628927d6c2abba21ed12dccd",
      text: xmlmodel_text_140,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/broken/usage-bad-channel.code-semantics.xml",
      rel_path: "test/code-semantics/broken/usage-bad-channel.code-semantics.xml",
      sha256: "b0cea6d02c1fb7ea941bdd0bc71e574c7e6746c264cb6a7d1579670bb11e11da",
      text: xmlmodel_text_141,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/broken/usage-bad-degree.code-semantics.xml",
      rel_path: "test/code-semantics/broken/usage-bad-degree.code-semantics.xml",
      sha256: "015970fe7e3263a65b03321ac91a19c8d11386e1896bd18ca80f7eea8a0a134a",
      text: xmlmodel_text_142,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/broken/usage-bad-role.code-semantics.xml",
      rel_path: "test/code-semantics/broken/usage-bad-role.code-semantics.xml",
      sha256: "e6d458ae5bea7810c9b87edbebb00e07d8e0e9f39891521dc21693025594e307",
      text: xmlmodel_text_143,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/broken/usage-exclude-no-context.code-semantics.xml",
      rel_path: "test/code-semantics/broken/usage-exclude-no-context.code-semantics.xml",
      sha256: "a1d67885c97f387849c2769ae92a760300cd8a3277e8074b5a299cd14e2e5bb2",
      text: xmlmodel_text_144,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/demo/base-only.code-semantics.xml",
      rel_path: "test/code-semantics/demo/base-only.code-semantics.xml",
      sha256: "aa1d0eda3f10b8af58e0c78cd6779bb852264a36659bbe6c177121afd5f58fc2",
      text: xmlmodel_text_145,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/demo/facet.code-semantics.xml",
      rel_path: "test/code-semantics/demo/facet.code-semantics.xml",
      sha256: "aa1d0eda3f10b8af58e0c78cd6779bb852264a36659bbe6c177121afd5f58fc2",
      text: xmlmodel_text_146,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/demo/usage-base.code-semantics.xml",
      rel_path: "test/code-semantics/demo/usage-base.code-semantics.xml",
      sha256: "70c9353e58c4ad65731e5100898a032e439591e60ff72db24b08d8ceb234b490",
      text: xmlmodel_text_147,
    },
    {
      path: "nop-code/nop-code-core/src/test/resources/_vfs/test/code-semantics/demo/usage.code-semantics.xml",
      rel_path: "test/code-semantics/demo/usage.code-semantics.xml",
      sha256: "136f7693a12dc4008b4d13e10a1fad2ce6113042b47d578c497e2dd788788f75",
      text: xmlmodel_text_148,
    },
    {
      path: "nop-code/nop-code-flow/src/main/resources/_vfs/nop/code/frameworks/spring.framework-patterns.xml",
      rel_path: "nop/code/frameworks/spring.framework-patterns.xml",
      sha256: "20efaac7b2f4648591936b03a9583e3ed839bf43595cdd1e12e4fae15b941502",
      text: xmlmodel_text_149,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/nop/code-semantics/nop-baseline.code-semantics.xml",
      rel_path: "nop/code-semantics/nop-baseline.code-semantics.xml",
      sha256: "6873354d905e8e6f76653699078d5ab4340cfe16f2323229224c8ac3dc7244a0",
      text: xmlmodel_text_150,
    },
    {
      path: "nop-code/nop-code-service/src/test/resources/_vfs/nop/code-semantics/wiring-fixture.code-semantics.xml",
      rel_path: "nop/code-semantics/wiring-fixture.code-semantics.xml",
      sha256: "0ba02ef865041a5f52c5a56a76a5f0027889abe2f0a7ff7a2f2cae0d69a7726a",
      text: xmlmodel_text_151,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/activate-fail.plugin.xml",
      rel_path: "nop/plugin/test/activate-fail.plugin.xml",
      sha256: "e2e8de756fa2dbbf1740fead4f45d690d1cf43d7df5840e20fb36a0ab1e2acab",
      text: xmlmodel_text_152,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/agent-instance.plugin.xml",
      rel_path: "nop/plugin/test/agent-instance.plugin.xml",
      sha256: "50c089c1a839366c07e497a222d35b93e081e3c92c4cb64c1bc7637182e2d92d",
      text: xmlmodel_text_153,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/agent-tools.plugin.xml",
      rel_path: "nop/plugin/test/agent-tools.plugin.xml",
      sha256: "e585dc134dec49be3226ae757ff1aa214ae4685cedd8e9c8843a79509ac1a596",
      text: xmlmodel_text_154,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/blocking-gate.plugin.xml",
      rel_path: "nop/plugin/test/blocking-gate.plugin.xml",
      sha256: "93809318453903d979da84807dcbad98b56a2257c4bd7a26ff596aa499c80158",
      text: xmlmodel_text_155,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/child-gated.plugin.xml",
      rel_path: "nop/plugin/test/child-gated.plugin.xml",
      sha256: "a411390355b6ac39c58f22ab484889730cd846bc363194dc18a86a3210373b1f",
      text: xmlmodel_text_156,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/child-tools.plugin.xml",
      rel_path: "nop/plugin/test/child-tools.plugin.xml",
      sha256: "1022f359a774f80a2aac3c0656224644bdf1aecfc80a30be5c6987932c0b6fda",
      text: xmlmodel_text_157,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/cycle-a.plugin.xml",
      rel_path: "nop/plugin/test/cycle-a.plugin.xml",
      sha256: "6d7e587dd6a14c526f181f3132aa2971268dbb9b4e61ea5888f31f25ba67577d",
      text: xmlmodel_text_158,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/cycle-b.plugin.xml",
      rel_path: "nop/plugin/test/cycle-b.plugin.xml",
      sha256: "d5d4739bd9a8117ea21dfd9104346c67a21a7a30bc274402bddb71b6ce790a6e",
      text: xmlmodel_text_159,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/dispose-gate.plugin.xml",
      rel_path: "nop/plugin/test/dispose-gate.plugin.xml",
      sha256: "5f06be1baf34022d18310359b60aaff7336b9c7430f3a2c49cce1f9981e6a4af",
      text: xmlmodel_text_160,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/fail-stop.plugin.xml",
      rel_path: "nop/plugin/test/fail-stop.plugin.xml",
      sha256: "c115ef3a7508b5a849d442e6399e7184a594701bdc72b80003b52858278fa525",
      text: xmlmodel_text_161,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/gate-closed.plugin.xml",
      rel_path: "nop/plugin/test/gate-closed.plugin.xml",
      sha256: "2b6dcf3211f70fbfee66412c9b581915583dcdbc97569acd67343da62de13ded",
      text: xmlmodel_text_162,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/invalid.plugin.xml",
      rel_path: "nop/plugin/test/invalid.plugin.xml",
      sha256: "c9132bff654a09b5a3b1794f0e7279d5cf2c306b6fb4cc8200e390e6cf469b28",
      text: xmlmodel_text_163,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/loose-bool.plugin.xml",
      rel_path: "nop/plugin/test/loose-bool.plugin.xml",
      sha256: "8bb6f0578985c402177d71b9459fb5a7ef151d62b8f024b38bd1f528fcfc9aba",
      text: xmlmodel_text_164,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/loose-number.plugin.xml",
      rel_path: "nop/plugin/test/loose-number.plugin.xml",
      sha256: "ef641ce68830389f7a3dd7a62c34dc0cbca231ae47623b73d53d16dd42c5757a",
      text: xmlmodel_text_165,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/loose-string.plugin.xml",
      rel_path: "nop/plugin/test/loose-string.plugin.xml",
      sha256: "d47f92e15c5ee47e2ede803d979f0dd52aa4c4f390ca1dd5cc09caca37c18e9e",
      text: xmlmodel_text_166,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/model-provider.plugin.xml",
      rel_path: "nop/plugin/test/model-provider.plugin.xml",
      sha256: "c0a1f6e6fc35948c4d974334071e2a1126886597fb85e100c16c80e8f2a34523",
      text: xmlmodel_text_167,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/multi-candidate.plugin.xml",
      rel_path: "nop/plugin/test/multi-candidate.plugin.xml",
      sha256: "2f115e7b57b246a2f6e59c3016ba37c2c6a07dab3cf8836ada951f4c8e119b2d",
      text: xmlmodel_text_168,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/order-consumer.plugin.xml",
      rel_path: "nop/plugin/test/order-consumer.plugin.xml",
      sha256: "56c65aa915774e349e3d4d9bd0a4b5064c84646bbc463b16beb40a3e049edc4a",
      text: xmlmodel_text_169,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/order-flip.plugin.xml",
      rel_path: "nop/plugin/test/order-flip.plugin.xml",
      sha256: "ffae4c6ad22f14303090ff9f61c3aa5fd8b229168f2de9f5d2e7cbd32b8de1c8",
      text: xmlmodel_text_170,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/order-independent.plugin.xml",
      rel_path: "nop/plugin/test/order-independent.plugin.xml",
      sha256: "5416b145cbe2826f35fede481cb1b627ee4d05ebb52c72ecdfea1d826e826efe",
      text: xmlmodel_text_171,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/order-provider.plugin.xml",
      rel_path: "nop/plugin/test/order-provider.plugin.xml",
      sha256: "f958b8adc774358bdbcb8bffaa6c5356a36bdccee7c626326ceb296f5aca65d0",
      text: xmlmodel_text_172,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/order-recover.plugin.xml",
      rel_path: "nop/plugin/test/order-recover.plugin.xml",
      sha256: "c060b288316f8b993163e3480630145716ebb7e33ba93093a839ae93ac239936",
      text: xmlmodel_text_173,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/parent-gated.plugin.xml",
      rel_path: "nop/plugin/test/parent-gated.plugin.xml",
      sha256: "badb0aa3cc1df0ce969e0a4e02b5fe97d12884c46a5a68e6aed0b44864cf9231",
      text: xmlmodel_text_174,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/parent-tools.plugin.xml",
      rel_path: "nop/plugin/test/parent-tools.plugin.xml",
      sha256: "19ec87ea1ca4a33b2cbea85466e9b4cd704e7ae1478ff1cd5a14e0c3dae087a7",
      text: xmlmodel_text_175,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/rollback-fail.plugin.xml",
      rel_path: "nop/plugin/test/rollback-fail.plugin.xml",
      sha256: "68e51df32ef7f52f7750d23602c3d69b9e3a331b4c532e4b722e47d46e58c6aa",
      text: xmlmodel_text_176,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/service-proxy.plugin.xml",
      rel_path: "nop/plugin/test/service-proxy.plugin.xml",
      sha256: "e68a5a88a42f6e90d854df1ece406fc56528446d9eefd7de36a75e881f662a8d",
      text: xmlmodel_text_177,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/test/resources/_vfs/nop/plugin/test/state-probe.plugin.xml",
      rel_path: "nop/plugin/test/state-probe.plugin.xml",
      sha256: "7b4d183b9b5efce0e34e5643cf845e3e4697bccc461e7c79ba00d528cc123cb7",
      text: xmlmodel_text_178,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-support/src/test/resources/_vfs/nop/plugin/test/test-plugin.plugin.xml",
      rel_path: "nop/plugin/test/test-plugin.plugin.xml",
      sha256: "d8b59342c10e50251f108cdccd044123ac01825cd5488a2d5c1604657a15f62f",
      text: xmlmodel_text_179,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/feishu-app.credential-type.xml",
      rel_path: "nop/credential/types/feishu-app.credential-type.xml",
      sha256: "8c39063cf8cd2604f878b1b8e6e073bc270932df265c9fab3f983a9669843f72",
      text: xmlmodel_text_180,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/generic-oauth2.credential-type.xml",
      rel_path: "nop/credential/types/generic-oauth2.credential-type.xml",
      sha256: "e4350be5cb2b960e15d03394273a9f6e19ff2651e421662ea78e1819ac7d947b",
      text: xmlmodel_text_181,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/generic-secret.credential-type.xml",
      rel_path: "nop/credential/types/generic-secret.credential-type.xml",
      sha256: "a7016390177d5a6233464beb3fb424486c79df11945c8771c83b66d20d63e2e5",
      text: xmlmodel_text_182,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/jdbc-datasource.credential-type.xml",
      rel_path: "nop/credential/types/jdbc-datasource.credential-type.xml",
      sha256: "79176acc73d2a0f5baaf47325f97fb182db4778d62398595edb9e4490e419fe2",
      text: xmlmodel_text_183,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/openai-api-key.credential-type.xml",
      rel_path: "nop/credential/types/openai-api-key.credential-type.xml",
      sha256: "e3f4722e4512c41262985f3adb6a99137bba77288de4769b92b35fc3df2bddc6",
      text: xmlmodel_text_184,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/oss-s3.credential-type.xml",
      rel_path: "nop/credential/types/oss-s3.credential-type.xml",
      sha256: "3b7514b264e545a0517fdccc124569d3c954292860b53fba002c86a29c803e8d",
      text: xmlmodel_text_185,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/sftp-ssh.credential-type.xml",
      rel_path: "nop/credential/types/sftp-ssh.credential-type.xml",
      sha256: "ed9065305dd613f61b22487210dff80e167af4cb0367d02a587e9d1dfebb071e",
      text: xmlmodel_text_186,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/smtp-email.credential-type.xml",
      rel_path: "nop/credential/types/smtp-email.credential-type.xml",
      sha256: "ec421c12027c2167317702ce995325ec54a2d0d1f6f0638e7e1345a700b18a7a",
      text: xmlmodel_text_187,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/tencent-email.credential-type.xml",
      rel_path: "nop/credential/types/tencent-email.credential-type.xml",
      sha256: "789d0ff8efd4b3e70f12efe8ec9f73ec03d9bb08d94afa3161d8eadffc3d99bd",
      text: xmlmodel_text_188,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/tencent-sms.credential-type.xml",
      rel_path: "nop/credential/types/tencent-sms.credential-type.xml",
      sha256: "f150e6f0f85506696cee143a812aaff76aaa66df08ed606f8b585e08351f1eae",
      text: xmlmodel_text_189,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/types/yunpian-sms.credential-type.xml",
      rel_path: "nop/credential/types/yunpian-sms.credential-type.xml",
      sha256: "adb8177bd4066c7e017b46e10f58f5ca538113ea7cc6894f53c39c16a6e5d5f1",
      text: xmlmodel_text_190,
    },
    {
      path: "nop-credential/nop-credential-service/src/test/resources/_vfs/test/credential-types-bad-auth/bad-auth-type.credential-type.xml",
      rel_path: "test/credential-types-bad-auth/bad-auth-type.credential-type.xml",
      sha256: "7416b94d93ae2b3c39c82faa47d0ff3d30d935730ea18d1e830ed0ef6fe3b842",
      text: xmlmodel_text_191,
    },
    {
      path: "nop-credential/nop-credential-service/src/test/resources/_vfs/test/credential-types-misplaced/bad-non-oauth2-metadata.credential-type.xml",
      rel_path: "test/credential-types-misplaced/bad-non-oauth2-metadata.credential-type.xml",
      sha256: "049dba64b90f240cc6a5256c3b1766e244eb4398cebd50e41a5da7876f140fe7",
      text: xmlmodel_text_192,
    },
    {
      path: "nop-credential/nop-credential-service/src/test/resources/_vfs/test/credential-types-no-endpoints/bad-oauth2-no-endpoints.credential-type.xml",
      rel_path: "test/credential-types-no-endpoints/bad-oauth2-no-endpoints.credential-type.xml",
      sha256: "5d2286e9d781d67c983ce8cab297fe3018b5dc00beaf25cab01f7b562601ecc0",
      text: xmlmodel_text_193,
    },
    {
      path: "nop-credential/nop-credential-service/src/test/resources/_vfs/test/credential-types-reserved/bad-reserved-field.credential-type.xml",
      rel_path: "test/credential-types-reserved/bad-reserved-field.credential-type.xml",
      sha256: "11f4777e8bf3a5bfade629de45853dd0503636cd06ddcd5b7e7a611ac0328197",
      text: xmlmodel_text_194,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/ai/tools/datav-describe-dataset.tool.xml",
      rel_path: "nop/ai/tools/datav-describe-dataset.tool.xml",
      sha256: "a100ca91577ccbe10738d00b1752b994b2f63672f48971aeaf172862ef070d6d",
      text: xmlmodel_text_195,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/ai/tools/datav-generate-dashboard.tool.xml",
      rel_path: "nop/ai/tools/datav-generate-dashboard.tool.xml",
      sha256: "340aeaa48d362decc3fec0b3a2c8470ec5818590fef4fed7924afb8b9623d30f",
      text: xmlmodel_text_196,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/ai/tools/datav-generate-screen.tool.xml",
      rel_path: "nop/ai/tools/datav-generate-screen.tool.xml",
      sha256: "1626056aae28f2a9251e01ef1d5972cdfb81a2a68ff61b5781ae1cddf39da82d",
      text: xmlmodel_text_197,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/ai/tools/datav-list-component-types.tool.xml",
      rel_path: "nop/ai/tools/datav-list-component-types.tool.xml",
      sha256: "47aa7003cce3ab2b135db7595d3a71b2cb82f8813aa3dc8249b24c4ea51bae44",
      text: xmlmodel_text_198,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/ai/tools/datav-list-datasets.tool.xml",
      rel_path: "nop/ai/tools/datav-list-datasets.tool.xml",
      sha256: "d9eeacf64af9666f5acca22e3b212c69ce2a41a44f0171b024dc2059583186da",
      text: xmlmodel_text_199,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/ai/tools/datav-query-dataset.tool.xml",
      rel_path: "nop/ai/tools/datav-query-dataset.tool.xml",
      sha256: "e29e8604948b1cd2c39faf357e70569a3cd6f8e57780768de8ba5b2d9e29ab50",
      text: xmlmodel_text_200,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/demo/validator/process-card.validator.xml",
      rel_path: "nop/demo/validator/process-card.validator.xml",
      sha256: "6c8a8cf341892e71d8ce05e641a57cc195e9e8569c8fe7f04b94c61cdbdbeaa1",
      text: xmlmodel_text_201,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/main/app.gateway.xml",
      rel_path: "nop/main/app.gateway.xml",
      sha256: "2c4616a468726d9470163b6ebad93534c01275a48634b8ec7ec8aafae745b66e",
      text: xmlmodel_text_202,
    },
    {
      path: "nop-demo/nop-spring-gateway/src/main/resources/_vfs/nop/ai/llm/_default.model-class.xml",
      rel_path: "nop/ai/llm/_default.model-class.xml",
      sha256: "ecc4038f943a6ec04a851eb38c04d1d49bf42622e8fa67d74237faf14df68926",
      text: xmlmodel_text_203,
    },
    {
      path: "nop-demo/nop-spring-gateway/src/main/resources/_vfs/nop/ai/llm/llama-local.llm.xml",
      rel_path: "nop/ai/llm/llama-local.llm.xml",
      sha256: "c64e85749e00a0d791f9a37372ca63734a4d668340e8ca67867ac627f81bcaeb",
      text: xmlmodel_text_204,
    },
    {
      path: "nop-demo/nop-spring-gateway/src/main/resources/_vfs/nop/main/app.gateway.xml",
      rel_path: "nop/main/app.gateway.xml",
      sha256: "76410a3b469791dee55ad6cbf66d8635ea30490fa09f611206639998e6675a5c",
      text: xmlmodel_text_205,
    },
    {
      path: "nop-demo/nop-spring-gateway/src/test/resources/_vfs/nop/test/lm-studio.gateway.xml",
      rel_path: "nop/test/lm-studio.gateway.xml",
      sha256: "0e9e3d4505fd55fb771dd7d3054fc25432091dd14629dde7db6e850c02d64b71",
      text: xmlmodel_text_206,
    },
    {
      path: "nop-demo/nop-spring-report-demo/src/main/resources/_vfs/nop/test/imp/test3.imp.xml",
      rel_path: "nop/test/imp/test3.imp.xml",
      sha256: "70b0c43d7ec011baf113082c01cea36197255b68b5152015e764540fc3aee80a",
      text: xmlmodel_text_207,
    },
    {
      path: "nop-dev-tools/nop-actuator/src/test/resources/_vfs/nop/actuator/test/secret-model.xml",
      rel_path: "nop/actuator/test/secret-model.xml",
      sha256: "06801227b56730b63f27ae026279510539c54bec395133dbafd92c9f002b2bd0",
      text: xmlmodel_text_208,
    },
    {
      path: "nop-format/nop-converter/src/main/resources/_vfs/nop/converter/registry/default.convert.xml",
      rel_path: "nop/converter/registry/default.convert.xml",
      sha256: "f4d498925f9c058251ff7a5d6e7e084697edea1c77db33f8ac456e591992a51b",
      text: xmlmodel_text_209,
    },
    {
      path: "nop-format/nop-excel/src/main/resources/_vfs/nop/excel/imp/dict-support.imp.xml",
      rel_path: "nop/excel/imp/dict-support.imp.xml",
      sha256: "40aec8e5c6d2c3ac6809393c1b865d455e34d98dc029ce37c35c6b62162803ed",
      text: xmlmodel_text_210,
    },
    {
      path: "nop-format/nop-excel/src/main/resources/_vfs/nop/excel/imp/domain-support.imp.xml",
      rel_path: "nop/excel/imp/domain-support.imp.xml",
      sha256: "198350d9907237d72ee9ffd50647354e371b430825b1570ce3cc682cc06624bb",
      text: xmlmodel_text_211,
    },
    {
      path: "nop-format/nop-ooxml/nop-ooxml-xlsx/src/test/resources/_vfs/test/test-api.imp.xml",
      rel_path: "test/test-api.imp.xml",
      sha256: "94037c24f161373fcb1929e0f326fa26aafa8a05662365b7dab06699ffb921f9",
      text: xmlmodel_text_212,
    },
    {
      path: "nop-format/nop-ooxml/nop-ooxml-xlsx/src/test/resources/_vfs/test/test-imp-to-excel.imp.xml",
      rel_path: "test/test-imp-to-excel.imp.xml",
      sha256: "5c19415e01af5d0e99ff6ff7904b9494f2796391bec7bfca256e62c11b3bb60f",
      text: xmlmodel_text_213,
    },
    {
      path: "nop-format/nop-ooxml/nop-ooxml-xlsx/src/test/resources/_vfs/test/test-msg.imp.xml",
      rel_path: "test/test-msg.imp.xml",
      sha256: "8ae2a209b9fa42a976fd2dcf71ccd78c2d4f6865689a4bb9174da0e3311ee2dc",
      text: xmlmodel_text_214,
    },
    {
      path: "nop-format/nop-record-netty/src/test/resources/_vfs/test/test-client.fsm.xml",
      rel_path: "test/test-client.fsm.xml",
      sha256: "467c010fd4b05f16c2fb8ec755ec10068799f52132f9bef49bd4747ea1f3e49e",
      text: xmlmodel_text_215,
    },
    {
      path: "nop-format/nop-record-netty/src/test/resources/_vfs/test/test-rpc.packet-codec.xml",
      rel_path: "test/test-rpc.packet-codec.xml",
      sha256: "48395b236f8b61de6bfffbbc0488e8399816800edcce949c71f95c9b5bb5e71b",
      text: xmlmodel_text_216,
    },
    {
      path: "nop-format/nop-record-netty/src/test/resources/_vfs/test/test-server.fsm.xml",
      rel_path: "test/test-server.fsm.xml",
      sha256: "adfd9f6bb11ba9c6bafaaf8846476c5d31bd8eab652e92885c918aefb52853e8",
      text: xmlmodel_text_217,
    },
    {
      path: "nop-format/nop-record/src/main/resources/_vfs/nop/record/imp/record-file.imp.xml",
      rel_path: "nop/record/imp/record-file.imp.xml",
      sha256: "097adc9742b80fd55cda69642541d9f1a1b209b5d6d0170eeb43f80e5a0165c2",
      text: xmlmodel_text_218,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/demo.record-file.xml",
      rel_path: "test/record/demo.record-file.xml",
      sha256: "bdc2f94b89ee9774c8253521762eeb03e4a8187b8492bc6f0f1752ae687d95e4",
      text: xmlmodel_text_219,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-base-type-streaming.record-file.xml",
      rel_path: "test/record/test-base-type-streaming.record-file.xml",
      sha256: "86e36931fbedf20c1b14a6be1e5b5af2fbb9f2c491906994b2406052028930a9",
      text: xmlmodel_text_220,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-eof-short-data.record-file.xml",
      rel_path: "test/record/test-eof-short-data.record-file.xml",
      sha256: "9f149a103509772ac270611e6c19eeaebf3314b0378419d00a7113744811c63d",
      text: xmlmodel_text_221,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-fail-fast-attrs.record-file.xml",
      rel_path: "test/record/test-fail-fast-attrs.record-file.xml",
      sha256: "4c19bf8eff40916a5484a61b29e2a2d8f7e44855c85e3d3785bb3e78a8e95b90",
      text: xmlmodel_text_222,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-fixed-collection-boundary.record-file.xml",
      rel_path: "test/record/test-fixed-collection-boundary.record-file.xml",
      sha256: "b9659147752da85c6c1c968b051f9c4754379a7b638a9059c1368c1f1c422d7b",
      text: xmlmodel_text_223,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-fixed-collection-streaming.record-file.xml",
      rel_path: "test/record/test-fixed-collection-streaming.record-file.xml",
      sha256: "94d9d081921bb5a1dd1333d198f11850f8f75265d9ee88ed12786559dcd0cbde",
      text: xmlmodel_text_224,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-header-when.record-file.xml",
      rel_path: "test/record/test-header-when.record-file.xml",
      sha256: "1b18b790aa665b33c207cc0548540367c91c2a4547bf807b57508e81975299e7",
      text: xmlmodel_text_225,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-length-expr-bound.record-file.xml",
      rel_path: "test/record/test-length-expr-bound.record-file.xml",
      sha256: "a9a8787b974d3b304dfdbf0f4b24f568130cc1806527cc499c04b9cac884d073",
      text: xmlmodel_text_226,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-length-expr-object-bound.record-file.xml",
      rel_path: "test/record/test-length-expr-object-bound.record-file.xml",
      sha256: "9344dd66e16be783475034f4e9036491544056a0832fd272e5f60591c1fe4a2d",
      text: xmlmodel_text_227,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-length-expr-object-legal.record-file.xml",
      rel_path: "test/record/test-length-expr-object-legal.record-file.xml",
      sha256: "095bf036199bff7a42f480609e45597732f7516db5393b383325977f0cf2a60f",
      text: xmlmodel_text_228,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-nested-region.record-file.xml",
      rel_path: "test/record/test-nested-region.record-file.xml",
      sha256: "24f204cc76b6ccc76e50ac340670439a069704ad01f48bcfc916ea57cf6aa6c7",
      text: xmlmodel_text_229,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-no-body.record-file.xml",
      rel_path: "test/record/test-no-body.record-file.xml",
      sha256: "d0a44236b486b3dc6e633f539dd05d3d59c502fffd53a1549644b45be555101e",
      text: xmlmodel_text_230,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-pagination.record-file.xml",
      rel_path: "test/record/test-pagination.record-file.xml",
      sha256: "874e2d6e5f1f76f523e05d7cf5af6c8d3bb25e1c57f411daeae4d8d03b3c64f4",
      text: xmlmodel_text_231,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-raw-var-name-long.record-file.xml",
      rel_path: "test/record/test-raw-var-name-long.record-file.xml",
      sha256: "f7bc1d4aa9f99b6575cc796c5778c380d2ca373eacc1d1dfa9258a8bc1751c18",
      text: xmlmodel_text_232,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-raw-var-name-short.record-file.xml",
      rel_path: "test/record/test-raw-var-name-short.record-file.xml",
      sha256: "69afd253de2d56f8aa7b16f4140f713246680249880691671f06f433bbddf2c6",
      text: xmlmodel_text_233,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-raw-var-name-text.record-file.xml",
      rel_path: "test/record/test-raw-var-name-text.record-file.xml",
      sha256: "45bc870342f52052bbf16c109bb408203f0920550dd2ced67cdc2dd3a70386fb",
      text: xmlmodel_text_234,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-region-boundary.record-file.xml",
      rel_path: "test/record/test-region-boundary.record-file.xml",
      sha256: "bfbc7f7f99678d6609e3382dfcab892374a9384f4b9349c76d083be486432c57",
      text: xmlmodel_text_235,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-streaming.record-file.xml",
      rel_path: "test/record/test-streaming.record-file.xml",
      sha256: "3bb18ec77f88bd7c24b51bcefbdef71921b1ee7dfd88467ca182b5db42e0397b",
      text: xmlmodel_text_236,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-top-level-when.record-file.xml",
      rel_path: "test/record/test-top-level-when.record-file.xml",
      sha256: "6c67bff1c48acb62283a5ee8fd83f068daadca03d7ea971f73f7566256e7bd86",
      text: xmlmodel_text_237,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test-when-transform.record-file.xml",
      rel_path: "test/record/test-when-transform.record-file.xml",
      sha256: "dacf722f3e1728820c517c35fa0c86904baae47edbb0fbeccb2c1d832a10fa51",
      text: xmlmodel_text_238,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test.packet-codec.xml",
      rel_path: "test/record/test.packet-codec.xml",
      sha256: "870194baf03cbcd4182e42043e49acb946b9e1a5e0217d0c3c00cc3791ada566",
      text: xmlmodel_text_239,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test.record-file.xml",
      rel_path: "test/record/test.record-file.xml",
      sha256: "a047eae730f011d234eaa7c4fe2600932bb98840814447c40d3c659de6034f31",
      text: xmlmodel_text_240,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/tpl/demo.record-template.xml",
      rel_path: "test/record/tpl/demo.record-template.xml",
      sha256: "a3fdd2b8437d94f1640a7d9faa8802961823bcfc664429c5ddc5c2d61f4e170f",
      text: xmlmodel_text_241,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/tpl/generator.record-template.xml",
      rel_path: "test/record/tpl/generator.record-template.xml",
      sha256: "e8003d15fb303b14cf7a803946125a5540c1747c11f560f2be54b7b4bf5be896",
      text: xmlmodel_text_242,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/tpl/mandatory.record-template.xml",
      rel_path: "test/record/tpl/mandatory.record-template.xml",
      sha256: "bb7dc8f1749e5d5ca232322b4a09a95226e99fcaf266f4451c5ae8c67f46b20f",
      text: xmlmodel_text_243,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/tpl/record-generator.record-template.xml",
      rel_path: "test/record/tpl/record-generator.record-template.xml",
      sha256: "a8006bcdd8e5e72f29fb9ffc95154fd145bb6ab18df22e50451b7dcd43e80339",
      text: xmlmodel_text_244,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/pages/test.page.xml",
      rel_path: "nop/test/pages/test.page.xml",
      sha256: "3d4a7d2b18ba1b977546868d8ec6ec956a3e35a9494e78da7a0ac9274794ab51",
      text: xmlmodel_text_245,
    },
    {
      path: "nop-kernel/nop-record-mapping/src/main/resources/_vfs/nop/record/imp/record-mappings.imp.xml",
      rel_path: "nop/record/imp/record-mappings.imp.xml",
      sha256: "cbb33dbb739e285cbbe54053cadffcf56592b05d813e7750a23853922b2d6e80",
      text: xmlmodel_text_246,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/macro/test-macro-gen.xml",
      rel_path: "test/macro/test-macro-gen.xml",
      sha256: "d1b16d71e8f48e642df60f8d848b5ad925b58932a90b67374a4ed7bd2eccd24a",
      text: xmlmodel_text_247,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-chain-ok.xml",
      rel_path: "test/test-constraints-chain-ok.xml",
      sha256: "cff380a9b453fafa10e97f23373ea9c6685678014b4ba16aa50dcfeb7fbdc9b6",
      text: xmlmodel_text_248,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-chain-violation.xml",
      rel_path: "test/test-constraints-chain-violation.xml",
      sha256: "d96f45f61f817c4c316b4f9989c4eb246173cc7918c115debae8a84e92593d66",
      text: xmlmodel_text_249,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-dup-code.xml",
      rel_path: "test/test-constraints-dup-code.xml",
      sha256: "3a14fc716f19d8828e9572bc0add5fc8260835e3da3fbc55fecfb5b88711449b",
      text: xmlmodel_text_250,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-dup-name.xml",
      rel_path: "test/test-constraints-dup-name.xml",
      sha256: "53f7e9d22210d05136ae551bef908ddd8a24e0c63d8a0ed5e4c8a87a6f5825d1",
      text: xmlmodel_text_251,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-mutex-both.xml",
      rel_path: "test/test-constraints-mutex-both.xml",
      sha256: "81aa65b0a36b3fc5d052f34a0dcdd1b432a2ac64b204d7ef3a5670468e498228",
      text: xmlmodel_text_252,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-mutex-none.xml",
      rel_path: "test/test-constraints-mutex-none.xml",
      sha256: "cf293183bd6fe557e9a4eea689e4ab3e99b9a8da9e1f68d1b25bfa50eabc951e",
      text: xmlmodel_text_253,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-ok.xml",
      rel_path: "test/test-constraints-ok.xml",
      sha256: "fc56e5fcfc6705be170ece5e18630592d16b4b113cc98e02ed1fd720a055aa52",
      text: xmlmodel_text_254,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-ref-instance.xml",
      rel_path: "test/test-constraints-ref-instance.xml",
      sha256: "f9fe57bf89da0ca3722630048eeab4d5b6dc64bc580774e829e66bfd2f103c19",
      text: xmlmodel_text_255,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-require-forbidden.xml",
      rel_path: "test/test-constraints-require-forbidden.xml",
      sha256: "d93f14412c4f985deae4c61083f9a50675e4aa922228b04751948067f8741ac9",
      text: xmlmodel_text_256,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-require-missing.xml",
      rel_path: "test/test-constraints-require-missing.xml",
      sha256: "bcc7779232822b48cfc99cbb994260646533f0e121b3d2211d32a0a5ee2c0721",
      text: xmlmodel_text_257,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-siblings-ok.xml",
      rel_path: "test/test-constraints-siblings-ok.xml",
      sha256: "8a89f1138029efe7d12c1ecd21d0ae8af13a646c7c36ee31b6357723ab62a8a9",
      text: xmlmodel_text_258,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-siblings-violation.xml",
      rel_path: "test/test-constraints-siblings-violation.xml",
      sha256: "ba3fc66ccd4700b3cec2bf8ea0e77bf2ecdd7003f2d3ad4f185ab21c4db4df37",
      text: xmlmodel_text_259,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test.graph-designer.xml",
      rel_path: "test/test.graph-designer.xml",
      sha256: "41eeef0719c2a0c49018386311b2237f494bdd35a8a1549d574954e8c638afc4",
      text: xmlmodel_text_260,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test.map.xml",
      rel_path: "test/test.map.xml",
      sha256: "7eeb4050afefbb7161af4023a03ebc05da06fded6ade3aa0c7a969b696b7a034",
      text: xmlmodel_text_261,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/xt/import-b.xt.xml",
      rel_path: "test/xt/import-b.xt.xml",
      sha256: "c87b251100216a1642a1289a3ac1b64720c3168e37fc1890dd43e783630ab135",
      text: xmlmodel_text_262,
    },
    {
      path: "nop-network/nop-rpc/nop-rpc-model/src/main/resources/_vfs/nop/rpc/imp/api.imp.xml",
      rel_path: "nop/rpc/imp/api.imp.xml",
      sha256: "ff5276f4f60e9af6f18aa571c99e1b6c967f4a551fbf649d51b6322cfd4593df",
      text: xmlmodel_text_263,
    },
    {
      path: "nop-persistence/nop-orm-model/src/main/resources/_vfs/nop/orm/imp/orm.imp.xml",
      rel_path: "nop/orm/imp/orm.imp.xml",
      sha256: "a79f7a4dbfe2586edc7fdd32d3aa20a3fd2ca7cd41b0c0eadb9567a906b080a3",
      text: xmlmodel_text_264,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/nop/test/orm/Department.entity.xml",
      rel_path: "nop/test/orm/Department.entity.xml",
      sha256: "78c67ab4bfdf39e4d756e230ded08c81ea712b2d3ade4653af19611c9558171e",
      text: xmlmodel_text_265,
    },
    {
      path: "nop-report/nop-report-core/src/main/resources/_vfs/nop/report/imp/xpt.imp.xml",
      rel_path: "nop/report/imp/xpt.imp.xml",
      sha256: "30b656883bb10d6cfea6e4bc9d9443770383c1b560452bbb5b810d5f524dffc8",
      text: xmlmodel_text_266,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-orm.imp.xml",
      rel_path: "nop/report/orm/test-orm.imp.xml",
      sha256: "8fc1e0a54470ca0961a3d17d29d74899de3a55bbd59ec4bbd59ec2e9c67d5931",
      text: xmlmodel_text_267,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.files/filelist.xml",
      rel_path: "nop/report/orm/test-template.orm.files/filelist.xml",
      sha256: "4dd6f5d8c4f80329cbaf2fc405e16306d79d74edabc0f6fa512958c0cc54ae6d",
      text: xmlmodel_text_268,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/test-dynamic-sheet-and-col.imp.xml",
      rel_path: "nop/test/imp/test-dynamic-sheet-and-col.imp.xml",
      sha256: "45b052d8afff1350092cfb8cacfda0efe110ff174f70fb3df0973eadec164353",
      text: xmlmodel_text_269,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/test-group-header.imp.xml",
      rel_path: "nop/test/imp/test-group-header.imp.xml",
      sha256: "cc3ee7a35a846d8edb0ef10e508cafa90dc1e4474d79059a3f9f93bb0302848a",
      text: xmlmodel_text_270,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/test-tree-merge.imp.xml",
      rel_path: "nop/test/imp/test-tree-merge.imp.xml",
      sha256: "ee2ccbea83c3c48d3fa1082d8e931cb0050f5ddb44e3f8a26b185a2a3e0bd8da",
      text: xmlmodel_text_271,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/test.imp.xml",
      rel_path: "nop/test/imp/test.imp.xml",
      sha256: "5ea54a7f311ac6aca51d8d5431bc69fc55f07ba2c794fb90d6f81f483333b4ae",
      text: xmlmodel_text_272,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/test3.imp.xml",
      rel_path: "nop/test/imp/test3.imp.xml",
      sha256: "1c7dbad27150e17cdd0ab0d838b6fb3b8d0efe623e7d878130c6b46702ce0929",
      text: xmlmodel_text_273,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/test4.imp.xml",
      rel_path: "nop/test/imp/test4.imp.xml",
      sha256: "2a79197ce993018579ab2cb53f760ee4fd463a3a05000a4a7d0e0f557b78e43f",
      text: xmlmodel_text_274,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/test5.imp.xml",
      rel_path: "nop/test/imp/test5.imp.xml",
      sha256: "463c8e1ddbf89eadc442360c94dcd194d6f035841df53d66ab65ca4f7496bf40",
      text: xmlmodel_text_275,
    },
    {
      path: "nop-rule/nop-rule-core/src/main/resources/_vfs/nop/rule/imp/rule.imp.xml",
      rel_path: "nop/rule/imp/rule.imp.xml",
      sha256: "d026691d6c71229d9100173cb44a831a5f47fafbefed7ecccbcfb0769ff490b8",
      text: xmlmodel_text_276,
    },
    {
      path: "nop-runner/nop-cli/demo/_vfs/batch/import-action-auth-jdbc.batch.xml",
      rel_path: "batch/import-action-auth-jdbc.batch.xml",
      sha256: "cf82a98b82966d3500eef50790861720c5f0f323e60389ec63da79efd9114a97",
      text: xmlmodel_text_277,
    },
    {
      path: "nop-service-framework/nop-gateway/src/test/resources/_vfs/nop/test/test.gateway.xml",
      rel_path: "nop/test/test.gateway.xml",
      sha256: "f0712b1cca0416d630d81bf9504f6b9334111641ad1e682bdd3974bc08daa02b",
      text: xmlmodel_text_278,
    },
    {
      path: "nop-task/nop-task-core/src/test/resources/_vfs/nop/task/test/test-lib/v1.task-lib.xml",
      rel_path: "nop/task/test/test-lib/v1.task-lib.xml",
      sha256: "c52a04c796f107a66c2e7c65a1091a50016d4490058eda8856c79b3754f5d9dd",
      text: xmlmodel_text_279,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/xml/demo-xml-driver/invalid/driver.xml",
      rel_path: "test/lint/suites/xml/demo-xml-driver/invalid/driver.xml",
      sha256: "e3da28839dfa512a891ce5ba89205e1e770ef3a3a97d00d8201cd9ac10e6e0df",
      text: xmlmodel_text_280,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/xml/demo-xml-driver/valid/clean.xml",
      rel_path: "test/lint/suites/xml/demo-xml-driver/valid/clean.xml",
      sha256: "f310189dde41d1aa009a60b32162b7113a148512f2a76a8aa4759fddbaf743b6",
      text: xmlmodel_text_281,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/invalid/basic.xml",
      rel_path: "test/lint/suites/nop/nop-orm-mandatory-default/invalid/basic.xml",
      sha256: "dc99ca11a205508e3d9a24bf498371c26f09436de78ae482b8d3022301606504",
      text: xmlmodel_text_282,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/invalid/boundary.xml",
      rel_path: "test/lint/suites/nop/nop-orm-mandatory-default/invalid/boundary.xml",
      sha256: "fbe4f9604d00c1cf43a414accabccfd05fc6a7c15d45b0e8c5d3b0e2ce9dbc7e",
      text: xmlmodel_text_283,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/valid/clean.xml",
      rel_path: "test/lint/suites/nop/nop-orm-mandatory-default/valid/clean.xml",
      sha256: "718fba0af5427cc9ef537df972234b88524a6a59b77ddeb2223a524f273ad05e",
      text: xmlmodel_text_284,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/basic.xml",
      rel_path: "test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/basic.xml",
      sha256: "5424ad71902329856a841ff54a9a63f8a4c1aaac7b6c303b606ffdecf5011f1d",
      text: xmlmodel_text_285,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/boundary.xml",
      rel_path: "test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/boundary.xml",
      sha256: "71314d96d526bff0ff1b77204c74fe8bc74369b4cf847ec7dc2eab34fefb5567",
      text: xmlmodel_text_286,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/valid/clean.xml",
      rel_path: "test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/valid/clean.xml",
      sha256: "b10422da42dd38049257e46a96729618ddba097ce2ab4a5166ae43fa84eae3ff",
      text: xmlmodel_text_287,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/designer/dingflow.graph-designer.xml",
      rel_path: "nop/wf/designer/dingflow.graph-designer.xml",
      sha256: "46929a6b56957d57ca3eff929b7840ffa338704e2f35eda179d47c83b50b4c1d",
      text: xmlmodel_text_288,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/designer/oa-flow.graph-designer.xml",
      rel_path: "nop/wf/designer/oa-flow.graph-designer.xml",
      sha256: "40caddaa27baf196d9dc1e6c9e1fe67e96c125a2fd13f761d32309e7a331d141",
      text: xmlmodel_text_289,
    },
    {
      path: "nop-wf/nop-wf-web/src/test/resources/_vfs/nop/wf/test/dingflow-error.graph-designer.xml",
      rel_path: "nop/wf/test/dingflow-error.graph-designer.xml",
      sha256: "cb5e90622e580976cde94269736225619087973b6e25114cf4231ca951b1e30a",
      text: xmlmodel_text_290,
    },
  ]
}

///|
/// inventory `xml-model` family 全量 item 数（total = src + build）。
pub const EXPECTED_XMLMODEL_COUNT : Int32 = 582

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_XMLMODEL_SRC_COUNT : Int32 = 291

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_XMLMODEL_BUILD_COUNT : Int32 = 291
