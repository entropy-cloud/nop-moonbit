/// inventory `json-config` family 全量语料（108 items = src 54 +
/// 构建副本 54（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct JsonConfigCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 jsonconfig_text_0
let jsonconfig_text_0 : String = "{\n" +
  "  \"type\": \"function\",\n" +
  "  \"function\": {\n" +
  "    \"name\": \"sequential-thinking-sequentialthinking\",\n" +
  "    \"description\": \"A detailed tool for dynamic and reflective problem-solving through thoughts.\\nThis tool helps analyze problems through a flexible thinking process that can adapt and evolve.\\nEach thought can build on, question, or revise previous insights as understanding deepens.\\n\\nWhen to use this tool:\\n- Breaking down complex problems into steps\\n- Planning and design with room for revision\\n- Analysis that might need course correction\\n- Problems where the full scope might not be clear initially - Problems that require a multi-step solution\\n- Tasks that need to maintain context over multiple steps\\n- Situations where irrelevant information needs to be filtered out\\n\\nKey features:\\n- You can adjust total_thoughts up or down as you progress\\n- You can question or revise previous thoughts\\n- You can add more thoughts even after reaching what seemed like the end\\n- You can express uncertainty and explore alternative approaches\\n- Not every thought needs to build linearly - you can branch or backtrack\\n- Generates a solution hypothesis\\n- Verifies the hypothesis based on the Chain of Thought steps\\n- Repeats the process until satisfied\\n- Provides a correct answer\\n\\nParameters explained:\\n- thought: Your current thinking step, which can include:\\n Regular analytical steps\\n Revisions of previous thoughts\\n Questions about previous decisions\\n Realizations about needing more analysis\\n Changes in approach\\n Hypothesis generation\\n* Hypothesis verification\\n- next_thought_needed: True if you need more thinking, even if at what seemed like the end\\n- thought_number: Current number in sequence (can go beyond initial total if needed)\\n- total_thoughts: Current estimate of thoughts needed (can be adjusted up/down)\\n- is_revision: A boolean indicating if this thought revises previous thinking\\n- revises_thought: If is_revision is true, which thought number is being reconsidered\\n- branch_from_thought: If branching, which thought number is the branching point\\n- branch_id: Identifier for the current branch (if any)\\n- needs_more_thoughts: If reaching end but realizing more thoughts needed\\n\\nYou should:\\n1. Start with an initial estimate of needed thoughts, but be ready to adjust\\n2. Feel free to question or revise previous thoughts\\n3. Don't hesitate to add more thoughts if needed, even at the end \\n4. Express uncertainty when present\\n5. Mark thoughts that revise previous thinking or branch into new paths\\n6. Ignore information that is irrelevant to the current step\\n7. Generate a solution hypothesis when appropriate\\n8. Verify the hypothesis based on the Chain of Thought steps\\n9. Repeat the process until satisfied with the solution\\n10. Provide a single, ideally correct answer as the final output\\n11. Only set next_thought_needed to false when truly done and a satisfactory answer is reached\",\n" +
  "    \"parameters\": {\n" +
  "      \"type\": \"object\",\n" +
  "      \"properties\": {\n" +
  "        \"thought\": {\n" +
  "          \"type\": \"string\",\n" +
  "          \"description\": \"Your current thinking step\"\n" +
  "        },\n" +
  "        \"nextThoughtNeeded\": {\n" +
  "          \"type\": \"boolean\",\n" +
  "          \"description\": \"Whether another thought step is needed\"\n" +
  "        },\n" +
  "        \"thoughtNumber\": {\n" +
  "          \"type\": \"integer\",\n" +
  "          \"description\": \"Current thought number\",\n" +
  "          \"minimum\": 1\n" +
  "        },\n" +
  "        \"totalThoughts\": {\n" +
  "          \"type\": \"integer\",\n" +
  "          \"description\": \"Estimated total thoughts needed\",\n" +
  "          \"minimum\": 1\n" +
  "        },\n" +
  "        \"isRevision\": {\n" +
  "          \"type\": \"boolean\",\n" +
  "          \"description\": \"Whether this revises previous thinking\"\n" +
  "        },\n" +
  "        \"revisesThought\": {\n" +
  "          \"type\": \"integer\",\n" +
  "          \"description\": \"Which thought is being reconsidered\",\n" +
  "          \"minimum\": 1\n" +
  "        },\n" +
  "        \"branchFromThought\": {\n" +
  "          \"type\": \"integer\",\n" +
  "          \"description\": \"Branching point thought number\",\n" +
  "          \"minimum\": 1\n" +
  "        },\n" +
  "        \"branchId\": {\n" +
  "          \"type\": \"string\",\n" +
  "          \"description\": \"Branch identifier\"\n" +
  "        },\n" +
  "        \"needsMoreThoughts\": {\n" +
  "          \"type\": \"boolean\",\n" +
  "          \"description\": \"If more thoughts are needed\"\n" +
  "        }\n" +
  "      },\n" +
  "      \"required\": [\n" +
  "        \"thought\",\n" +
  "        \"nextThoughtNeeded\",\n" +
  "        \"thoughtNumber\",\n" +
  "        \"totalThoughts\"\n" +
  "      ]\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  ""

///|
///文本常量 jsonconfig_text_1
let jsonconfig_text_1 : String = "{\n" +
  "  \"name\": \"思考和规划\",\n" +
  "  \"id\":\"think_and_plan\",\n" +
  "  \"description\": \"这是用于系统化思考与规划的工具，支持用户在面对复杂问题或任务时，分阶段梳理思考、规划和行动步骤。工具强调思考（thought）、计划（plan）与实际行动（action）的结合，通过编号（thoughtNumber）追踪过程。该工具不会获取新信息或更改数据库，只会将想法附加到记忆中。当需要复杂推理或某种缓存记忆时，可以使用它。\",\n" +
  "  \"input_schema\": {\n" +
  "    \"type\": \"object\",\n" +
  "    \"properties\": {\n" +
  "      \"thought\": {\n" +
  "        \"type\": \"string\",\n" +
  "        \"description\": \"当前的思考内容，可以是对问题的分析、假设、洞见、反思或对前一步骤的总结。强调深度思考和逻辑推演，是每一步的核心。\"\n" +
  "      },\n" +
  "      \"plan\": {\n" +
  "        \"type\": \"string\",\n" +
  "        \"description\": \"针对当前任务拟定的计划或方案，将复杂问题分解为多个可执行步骤。\"\n" +
  "      },\n" +
  "      \"action\": {\n" +
  "        \"type\": \"string\",\n" +
  "        \"description\": \"基于当前思考和计划，建议下一步采取的行动步骤，要求具体、可执行、可验证，可以是下一步需要调用的一个或多个工具。\"\n" +
  "      },\n" +
  "      \"thoughtNumber\": {\n" +
  "        \"type\": \"string\",\n" +
  "        \"description\": \"当前思考步骤的编号，用于追踪和回溯整个思考与规划过程，便于后续复盘与优化。\"\n" +
  "      }\n" +
  "    },\n" +
  "    \"required\": [\"thought\",\"plan\",\"action\",\"thoughtNumber\"]\n" +
  "  }\n" +
  "}\n" +
  ""

///|
///文本常量 jsonconfig_text_2
let jsonconfig_text_2 : String = "{\n" +
  "  \"moduleId\": \"nop/ai\",\n" +
  "  \"moduleName\": \"nop-ai\",\n" +
  "  \"appName\": \"nop-ai\",\n" +
  "  \"icon\": \"bot\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_3
let jsonconfig_text_3 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_4
let jsonconfig_text_4 : String = "{\n" +
  "  \"moduleId\": \"nop/auth\",\n" +
  "  \"moduleName\": \"nop-auth\",\n" +
  "  \"appName\": \"nop-auth\",\n" +
  "  \"icon\": \"shield\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_5
let jsonconfig_text_5 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_6
let jsonconfig_text_6 : String = "{\n" +
  "  \"moduleId\": \"nop/oauth\",\n" +
  "  \"moduleName\": \"nop-oauth\",\n" +
  "  \"appName\": \"nop-oauth\",\n" +
  "  \"icon\": \"shield-check\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_7
let jsonconfig_text_7 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_8
let jsonconfig_text_8 : String = "{\n" +
  "  \"moduleId\": \"nop/batch\",\n" +
  "  \"moduleName\": \"nop-batch\",\n" +
  "  \"appName\": \"nop-batch\",\n" +
  "  \"icon\": \"workflow\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_9
let jsonconfig_text_9 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_10
let jsonconfig_text_10 : String = "{\n" +
  "  \"moduleId\": \"nop/code\",\n" +
  "  \"moduleName\": \"nop-code\",\n" +
  "  \"appName\": \"nop-code\",\n" +
  "  \"icon\": \"code-2\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_11
let jsonconfig_text_11 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_12
let jsonconfig_text_12 : String = "{\n" +
  "  \"moduleId\": \"nop/credential\",\n" +
  "  \"moduleName\": \"nop-credential\",\n" +
  "  \"appName\": \"nop-credential\",\n" +
  "  \"icon\": \"key\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_13
let jsonconfig_text_13 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_14
let jsonconfig_text_14 : String = "{\n" +
  "  \"moduleId\": \"nop/datav\",\n" +
  "  \"moduleName\": \"nop-datav\",\n" +
  "  \"appName\": \"nop-datav\",\n" +
  "  \"icon\": \"layout-dashboard\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_15
let jsonconfig_text_15 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_16
let jsonconfig_text_16 : String = "{\n" +
  "  \"moduleId\": \"demo/ddd\",\n" +
  "  \"moduleName\": \"demo-ddd\",\n" +
  "  \"appName\": \"demo-ddd\",\n" +
  "  \"icon\": \"ship\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_17
let jsonconfig_text_17 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_18
let jsonconfig_text_18 : String = "{\n" +
  "  f1: \"ss\",\n" +
  "  f2: 123\n" +
  "}"

///|
///文本常量 jsonconfig_text_19
let jsonconfig_text_19 : String = "{\n" +
  "  \"moduleId\": \"nop/dyn\",\n" +
  "  \"moduleName\": \"nop-dyn\",\n" +
  "  \"appName\": \"nop-dyn\",\n" +
  "  \"icon\": \"app-window\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_20
let jsonconfig_text_20 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_21
let jsonconfig_text_21 : String = "{\n" +
  "  \"moduleId\": \"nop/file\",\n" +
  "  \"moduleName\": \"nop-file\",\n" +
  "  \"appName\": \"nop-file\",\n" +
  "  \"icon\": \"paperclip\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_22
let jsonconfig_text_22 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_23
let jsonconfig_text_23 : String = "{\n" +
  "  \"id\": \"another-extension\",\n" +
  "  \"name\": \"Another Extension\",\n" +
  "  \"version\": \"2.0.0\",\n" +
  "  \"entry\": \"./assets/main.js\",\n" +
  "  \"styleAssets\": [\n" +
  "    \"./assets/theme.css\",\n" +
  "    \"./assets/layout.css\"\n" +
  "  ]\n" +
  "}"

///|
///文本常量 jsonconfig_text_24
let jsonconfig_text_24 : String = "{\n" +
  "  \"id\": \"test-extension\",\n" +
  "  \"name\": \"Test Extension\",\n" +
  "  \"version\": \"1.0.0\",\n" +
  "  \"entry\": \"./assets/index.js\",\n" +
  "  \"styleAssets\": [\n" +
  "    \"./assets/style.css\"\n" +
  "  ]\n" +
  "}"

///|
///文本常量 jsonconfig_text_25
let jsonconfig_text_25 : String = "{\n" +
  "  \"moduleId\": \"nop/job\",\n" +
  "  \"moduleName\": \"nop-job\",\n" +
  "  \"appName\": \"nop-job\",\n" +
  "  \"icon\": \"calendar-clock\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_26
let jsonconfig_text_26 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_27
let jsonconfig_text_27 : String = "[\n" +
  "  {\n" +
  "    \"name\": \"java.lang.ClassLoader\",\n" +
  "    \"methods\": [\n" +
  "      {\n" +
  "        \"name\": \"getPlatformClassLoader\",\n" +
  "        \"parameterTypes\": []\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  {\n" +
  "    \"name\": \"java.lang.NoSuchMethodError\"\n" +
  "  },\n" +
  "  {\n" +
  "    \"name\": \"sun.management.VMManagementImpl\",\n" +
  "    \"fields\": [\n" +
  "      {\n" +
  "        \"name\": \"compTimeMonitoringSupport\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"currentThreadCpuTimeSupport\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"objectMonitorUsageSupport\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"otherThreadCpuTimeSupport\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"remoteDiagnosticCommandsSupport\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"synchronizerUsageSupport\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"threadAllocatedMemorySupport\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"threadContentionMonitoringSupport\"\n" +
  "      }\n" +
  "    ]\n" +
  "  }\n" +
  "]\n" +
  ""

///|
///文本常量 jsonconfig_text_28
let jsonconfig_text_28 : String = "{\n" +
  "  \"resources\": [\n" +
  "    {\n" +
  "      \"pattern\": \".*\\\\.xml\u{24}\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \".*\\\\.yaml\u{24}\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \".*\\\\.json5\u{24}\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \".*\\\\.json\u{24}\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \".*\\\\.properties\u{24}\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \".*\\\\.xdef\u{24}\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \".*\\\\.txt\u{24}\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \"META-INF/services/*.*\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \"_vfs/*.*\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"pattern\": \"_conf/*.*\"\n" +
  "    }\n" +
  "  ]\n" +
  "}"

///|
///文本常量 jsonconfig_text_29
let jsonconfig_text_29 : String = "{\n" +
  "  \"moduleId\": \"nop/metadata\",\n" +
  "  \"moduleName\": \"nop-metadata\",\n" +
  "  \"appName\": \"nop-metadata\",\n" +
  "  \"icon\": \"database\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_30
let jsonconfig_text_30 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_31
let jsonconfig_text_31 : String = "{\n" +
  "  \"name\": \"test\",\n" +
  "  \"describe\": \"教学管理系统参考案例\",\n" +
  "  \"avatar\": \"\",\n" +
  "  \"version\": \"4.1.0\",\n" +
  "  \"createdTime\": \"2022-5-4 11:37:10\",\n" +
  "  \"updatedTime\": \"2022-5-14 13:21:14\",\n" +
  "  \"dbConns\": [],\n" +
  "  \"profile\": {\n" +
  "    \"default\": {\n" +
  "      \"db\": \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\",\n" +
  "      \"dbConn\": \"\",\n" +
  "      \"entityInitFields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"ADB3AD14-6603-43E2-8261-114E32442B5B\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"92BF430E-01FA-4AEF-944F-25A142632654\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"C8BE2C7A-8251-4ADD-BB4F-411C5754DA62\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"4E471FD6-3E73-4A90-B660-51598A482409\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"0DC24AA9-4CD0-45D8-95CF-FA546BE343AB\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"09F64AC4-4DEE-428F-AF64-4C103884E1AC\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"entityInitProperties\": {\n" +
  "        \"partitioned by\": \"(date string)\",\n" +
  "        \"row format delimited\": \"\",\n" +
  "        \"fields terminated by ','\": \"\",\n" +
  "        \"collection items terminated by '-'\": \"\",\n" +
  "        \"map keys terminated by ':'\": \"\",\n" +
  "        \"store as textfile;\": \"\"\n" +
  "      }\n" +
  "    },\n" +
  "    \"javaHome\": \"\",\n" +
  "    \"sql\": {\n" +
  "      \"delimiter\": \"\"\n" +
  "    },\n" +
  "    \"dataTypeSupports\": [\n" +
  "      {\n" +
  "        \"defKey\": \"MYSQL\",\n" +
  "        \"id\": \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"ORACLE\",\n" +
  "        \"id\": \"A4E23CB7-BB01-4BD1-9F71-F73F3E15A542\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"SQLServer\",\n" +
  "        \"id\": \"BFC87171-C74F-494A-B7C2-76B9C55FACC9\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"PostgreSQL\",\n" +
  "        \"id\": \"DFBEC1DD-AA84-456E-BBF3-C95DD0DB2022\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"DB2\",\n" +
  "        \"id\": \"89504F5D-94BF-4C9E-8B2E-44F37305FED5\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"DM\",\n" +
  "        \"id\": \"0BBCABA5-B8E4-41B0-B8E4-8F5EA6029307\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"GaussDB\",\n" +
  "        \"id\": \"592C7013-143D-4E7B-AF64-0D7BF1E28230\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"Kingbase\",\n" +
  "        \"id\": \"77BD85E5-9D0D-4096-8427-CBA306FC9C6A\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"MaxCompute\",\n" +
  "        \"id\": \"11D1FB71-A587-4217-89BA-611B8A1F83E0\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"SQLite\",\n" +
  "        \"id\": \"B363BE0B-F852-49B8-9B2E-F6D2174DEAC1\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"JAVA\",\n" +
  "        \"id\": \"797A1496-D649-4261-89B4-544132EC3F36\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"JavaMybatis\",\n" +
  "        \"id\": \"895CFD1D-4273-4D32-A2C4-CAC70200AB5B\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"JavaMybatisPlus\",\n" +
  "        \"id\": \"A2EE7B4A-CE62-4290-B00C-B26C1BF18073\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"C#\",\n" +
  "        \"id\": \"F3AC2415-E86B-40C6-9FEB-F4B7937D2C30\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"Hive\",\n" +
  "        \"id\": \"81CCA482-3F4D-4EAC-8CF9-F5E7BC098AD2\"\n" +
  "      }\n" +
  "    ],\n" +
  "    \"codeTemplates\": [\n" +
  "      {\n" +
  "        \"type\": \"appCode\",\n" +
  "        \"applyFor\": \"797A1496-D649-4261-89B4-544132EC3F36\",\n" +
  "        \" JpaBean\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.entity;\\n\u{24}blankline\\nimport io.swagger.annotations.ApiModel;\\nimport io.swagger.annotations.ApiModelProperty;\\nimport javax.persistence.*;\\nimport java.io.Serializable;\\nimport java.util.Date;\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};{{=it.entity.comment}}\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@ApiModel(value = \\\"{{=it.entity.defName}}\\\",description = \\\"{{=it.entity.comment}}\\\")\\n@Table(name=\\\"{{=it.entity.defKey}}\\\")\\npublic class {{=beanClass}} implements Serializable,Cloneable{\\n{{~it.entity.fields:field:index}}\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    {{? field.primaryKey }}\\n    @Id\\n    @GeneratedValue\\n    {{?}}\\n    @ApiModelProperty(name = \\\"{{=field.defName}}\\\",notes = \\\"{{=field.comment}}\\\")\\n    private {{=field.type}} {{=it.func.camel(field.defKey,false)}} ;\\n{{~}}\\n\u{24}blankline\\n\\n{{~it.entity.fields:field:index}}\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    public {{=field.type}} get{{=it.func.camel(field.defKey,true)}}(){\\n        return this.{{=it.func.camel(field.defKey,false)}};\\n    }\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    public void set{{=it.func.camel(field.defKey,true)}}({{=field.type}} {{= it.func.camel(field.defKey,false) }}){\\n        this.{{=it.func.camel(field.defKey,false)}}={{=it.func.camel(field.defKey,false)}};\\n    }\\n{{~}}\\n}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"type\": \"appCode\",\n" +
  "        \"applyFor\": \"F3AC2415-E86B-40C6-9FEB-F4B7937D2C30\",\n" +
  "        \"Default\": \"using System;\\nusing System.Collections.Generic;\\n\\n\u{24}blankline\\n{{\\n    var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n}}\\n/*\\n * @author : http://www.chiner.com.cn\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n * @desc : {{=it.func.join(it.entity.defName,it.entity.comment,'-')}}\\n */\\nnamespace PDManer.Application\\n{\\n    public partial class {{=it.func.camel(it.entity.defKey,true) }}\\n    {\\n    \\n        {{~it.entity.fields:field:index}}\\n        /// <summary>\\n        /// {{=it.func.join(field.defName,field.comment,';')}}\\n        /// </summary>\\n        public {{=field.type}} {{=it.func.camel(field.defKey,true)}} { get; set; }\\n        \u{24}blankline\\n        {{~}}\\n        \\n    }\\n}\",\n" +
  "        \"SqlSugar\": \"using System;\\nusing System.Collections.Generic;\\nusing SqlSugar;\\n\\n\u{24}blankline\\n{{\\n    var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    var sqlSugartable='[SugarTable(\\\"{{=it.entity.defKey}}\\\", TableDescription = \\\"{{=it.func.join(it.entity.defName,it.entity.comment,';')}}\\\")]';\\n}}\\n/*\\n * @author : xkdong@163.com\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n * @desc : {{=it.func.join(it.entity.defName,it.entity.comment,'-')}}\\n */\\nnamespace Model.DBModel\\n{\\n    /// <summary>\\n    /// {{=it.func.join(it.entity.defName,it.entity.comment,';')}}\\n    /// </summary>\\n    {{=sqlSugartable}}\\n    public class {{=it.entity.defKey}}\\n    {\\n        {{~it.entity.fields:field:index}}\\n        /// <summary>\\n        /// {{=it.func.join(field.defName,field.comment,';')}}\\n        /// </summary>\\n        {{? field.primaryKey }}\\n        [SugarColumn(IsIdentity = true, IsPrimaryKey = true)]\\n        {{?}}\\n        public {{=field.type}} {{=it.func.camel(field.defKey,true)}}{ get; set; }\\n        \u{24}blankline\\n        {{~}}\\n    }\\n}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"applyFor\": \"895CFD1D-4273-4D32-A2C4-CAC70200AB5B\",\n" +
  "        \"type\": \"appCode\",\n" +
  "        \"Controller\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.controller;\\n\u{24}blankline\\nimport io.swagger.annotations.Api;\\nimport io.swagger.annotations.ApiOperation;\\nimport org.springframework.beans.factory.annotation.Autowired;\\nimport org.springframework.data.domain.Page;\\nimport org.springframework.data.domain.PageRequest;\\nimport org.springframework.http.ResponseEntity;\\nimport org.springframework.web.bind.annotation.*;\\nimport {{=pkgName}}.entity.{{=beanClass}};\\nimport {{=pkgName}}.service.{{=serviceClass}};\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};({{=it.entity.defKey}})表控制层\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@Api(tags = \\\"{{=it.entity.defName}}对象功能接口\\\")\\n@RestController\\n@RequestMapping(\\\"/{{=it.func.camel(it.entity.defKey,false)}}\\\")\\npublic class {{=beanClass}}Controller{\\n    @Autowired\\n    private {{=serviceClass}} {{=serviceVarName}};\\n    \u{24}blankline\\n    /** \\n     * 通过ID查询单条数据 \\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 实例对象\\n     */\\n    @ApiOperation(\\\"通过ID查询单条数据\\\")\\n    @GetMapping(\\\"{{{=it.func.camel(pkVarName,false)}}}\\\")\\n    public ResponseEntity<{{=beanClass}}> queryById({{=pkDataType}} {{=pkVarName}}){\\n        return ResponseEntity.ok({{=serviceVarName}}.queryById({{=pkVarName}}));\\n    }\\n    \u{24}blankline\\n    /** \\n     * 分页查询\\n     *\\n     * @param {{=beanVarName}} 筛选条件\\n     * @param pageRequest 分页对象\\n     * @return 查询结果\\n     */\\n    @ApiOperation(\\\"分页查询\\\")\\n    @GetMapping\\n    public ResponseEntity<Page<{{=beanClass}}>> paginQuery({{=beanClass}} {{=beanVarName}}, PageRequest pageRequest){\\n        return ResponseEntity.ok({{=serviceVarName}}.paginQuery({{=beanVarName}}, pageRequest));\\n    }\\n    \u{24}blankline\\n    /** \\n     * 新增数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    @ApiOperation(\\\"新增数据\\\")\\n    @PostMapping\\n    public ResponseEntity<{{=beanClass}}> add({{=beanClass}} {{=beanVarName}}){\\n        return ResponseEntity.ok({{=serviceVarName}}.insert({{=beanVarName}}));\\n    }\\n    \u{24}blankline\\n    /** \\n     * 更新数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    @ApiOperation(\\\"更新数据\\\")\\n    @PutMapping\\n    public ResponseEntity<{{=beanClass}}> edit({{=beanClass}} {{=beanVarName}}){\\n        return ResponseEntity.ok({{=serviceVarName}}.update({{=beanVarName}}));\\n    }\\n    \u{24}blankline\\n    /** \\n     * 通过主键删除数据\\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 是否成功\\n     */\\n    @ApiOperation(\\\"通过主键删除数据\\\")\\n    @DeleteMapping\\n    public ResponseEntity<Boolean> deleteById({{=pkDataType}} {{=pkVarName}}){\\n        return ResponseEntity.ok({{=serviceVarName}}.deleteById({{=pkVarName}}));\\n    }\\n}\",\n" +
  "        \"Service\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.service;\\n\u{24}blankline\\nimport org.springframework.data.domain.Page;\\nimport org.springframework.data.domain.PageRequest;\\nimport {{=pkgName}}.entity.{{=beanClass}};\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};({{=it.entity.defKey}})表服务接口\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\npublic interface {{=serviceClass}}{\\n    /** \\n     * 通过ID查询单条数据 \\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 实例对象\\n     */\\n    {{=beanClass}} queryById({{=pkDataType}} {{=pkVarName}});\\n    \\n    /** \\n     * 分页查询\\n     *\\n     * @param {{=beanVarName}} 筛选条件\\n     * @param pageRequest 分页对象\\n     * @return 查询结果\\n     */\\n    Page<{{=beanClass}}> paginQuery({{=beanClass}} {{=beanVarName}}, PageRequest pageRequest);\\n\\n    /** \\n     * 新增数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    {{=beanClass}} insert({{=beanClass}} {{=beanVarName}});\\n\\n    \\n    /** \\n     * 更新数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    {{=beanClass}} update({{=beanClass}} {{=beanVarName}});\\n\\n    /** \\n     * 通过主键删除数据\\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 是否成功\\n     */\\n    boolean deleteById({{=pkDataType}} {{=pkVarName}});\\n}\",\n" +
  "        \"ServiceImpl\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkVarNameU = \\\"UndefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkVarNameU = it.func.camel(field.defKey,true);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    var mapperName = beanVarName+'Mapper';\\n    \\n}}package {{=pkgName}}.service.impl;\\n\u{24}blankline\\nimport org.springframework.beans.factory.annotation.Autowired;\\nimport org.springframework.stereotype.Service;\\nimport org.springframework.data.domain.Page;\\nimport org.springframework.data.domain.PageImpl;\\nimport org.springframework.data.domain.PageRequest;\\nimport {{=pkgName}}.entity.{{=beanClass}};\\nimport {{=pkgName}}.mapper.{{=beanClass}}Mapper;\\nimport {{=pkgName}}.service.{{=serviceClass}};\\n\\n /**\\n * {{=it.entity.defName}};({{=it.entity.defKey}})表服务实现类\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@Service\\npublic class {{=serviceClass}}Impl implements {{=serviceClass}}{\\n    @Autowired\\n    private {{=beanClass}}Mapper {{=mapperName}};\\n    \u{24}blankline\\n    /** \\n     * 通过ID查询单条数据 \\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 实例对象\\n     */\\n    public {{=beanClass}} queryById({{=pkDataType}} {{=pkVarName}}){\\n        return {{=mapperName}}.queryById({{=pkVarName}});\\n    }\\n    \u{24}blankline\\n    /** \\n     * 分页查询\\n     *\\n     * @param {{=beanVarName}} 筛选条件\\n     * @param pageRequest 分页对象\\n     * @return 查询结果\\n     */\\n    public Page<{{=beanClass}}> paginQuery({{=beanClass}} {{=beanVarName}}, PageRequest pageRequest){\\n        long total = {{=mapperName}}.count({{=beanVarName}});\\n        return new PageImpl<>({{=mapperName}}.queryAllByLimit({{=beanVarName}}, pageRequest), pageRequest, total);\\n    }\\n    \u{24}blankline\\n    /** \\n     * 新增数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    public {{=beanClass}} insert({{=beanClass}} {{=beanVarName}}){\\n        {{=mapperName}}.insert({{=beanVarName}});\\n        return {{=beanVarName}};\\n    }\\n    \u{24}blankline\\n    /** \\n     * 更新数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    public {{=beanClass}} update({{=beanClass}} {{=beanVarName}}){\\n        {{=mapperName}}.update({{=beanVarName}});\\n        return queryById({{=beanVarName}}.get{{=pkVarNameU}}());\\n    }\\n    \u{24}blankline\\n    /** \\n     * 通过主键删除数据\\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 是否成功\\n     */\\n    public boolean deleteById({{=pkDataType}} {{=pkVarName}}){\\n        int total = {{=mapperName}}.deleteById({{=pkVarName}});\\n        return total > 0;\\n    }\\n}\",\n" +
  "        \"Mapper\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.mapper;\\n\u{24}blankline\\nimport java.util.List;\\nimport org.apache.ibatis.annotations.Mapper;\\nimport org.apache.ibatis.annotations.Param;\\nimport org.springframework.data.domain.Pageable;\\nimport {{=pkgName}}.entity.{{=beanClass}};\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};({{=it.entity.defKey}})表数据库访问层\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@Mapper\\npublic interface {{=beanClass}}Mapper{\\n    /** \\n     * 通过ID查询单条数据 \\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 实例对象\\n     */\\n    {{=beanClass}} queryById({{=pkDataType}} {{=pkVarName}});\\n    \\n    /** \\n     * 分页查询指定行数据\\n     *\\n     * @param {{=beanVarName}} 查询条件\\n     * @param pageable 分页对象\\n     * @return 对象列表\\n     */\\n    List<{{=beanClass}}> queryAllByLimit({{=beanClass}} {{=beanVarName}}, @Param(\\\"pageable\\\") Pageable pageable);\\n\\n    /** \\n     * 统计总行数\\n     *\\n     * @param {{=beanVarName}} 查询条件\\n     * @return 总行数\\n     */\\n    long count({{=beanClass}} {{=beanVarName}});\\n\\n    /** \\n     * 新增数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 影响行数\\n     */\\n    int insert({{=beanClass}} {{=beanVarName}});\\n\\n    /** \\n     * 批量新增数据\\n     *\\n     * @param entities List<{{=beanClass}}> 实例对象列表\\n     * @return 影响行数\\n     */\\n    int insertBatch(@Param(\\\"entities\\\") List<{{=beanClass}}> entities);\\n    \\n    /** \\n     * 批量新增或按主键更新数据\\n     *\\n     * @param entities List<{{=beanClass}}> 实例对象列表\\n     * @return 影响行数\\n     */\\n    int insertOrUpdateBatch(@Param(\\\"entities\\\") List<{{=beanClass}}> entities);\\n    \\n    /** \\n     * 更新数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 影响行数\\n     */\\n    int update({{=beanClass}} {{=beanVarName}});\\n\\n    /** \\n     * 通过主键删除数据\\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 影响行数\\n     */\\n    int deleteById({{=pkDataType}} {{=pkVarName}});\\n}\",\n" +
  "        \"Mapper.xml\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    var pkField = \\\"UNDEFINED_ID\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkField = field.defKey;\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}<?xml version=\\\"1.0\\\" encoding=\\\"UTF-8\\\"?>\\n<!DOCTYPE mapper PUBLIC \\\"-//mybatis.org//DTD Mapper 3.0//EN\\\" \\\"http://mybatis.org/dtd/mybatis-3-mapper.dtd\\\">\\n<mapper namespace=\\\"{{=pkgName}}.mapper.{{=beanClass}}Mapper\\\">\\n    <resultMap type=\\\"{{=pkgName}}.entity.{{=beanClass}}\\\" id=\\\"{{=beanClass}}Map\\\">\\n    {{~it.entity.fields:field:index}}\\n        <result property=\\\"{{=it.func.camel(field.defKey,false)}}\\\" column=\\\"{{=field.defKey}}\\\" jdbcType=\\\"{{=field.dbType}}\\\"/>\\n    {{~}}\\n    </resultMap>\\n    \u{24}blankline\\n    <!-- 通过ID查询单条数据 -->\\n    <select id=\\\"queryById\\\" resultMap=\\\"{{=beanClass}}Map\\\">\\n        select\\n            {{=it.entity.fields.map(function(e,i){return e.defKey}).join(',')}}\\n        from {{=it.entity.defKey}}\\n        where {{=pkField}} = #{{{=pkVarName}}}\\n    </select>\\n    \u{24}blankline\\n    <!--分页查询指定行数据-->\\n    <select id=\\\"queryAllByLimit\\\" resultMap=\\\"{{=beanClass}}Map\\\">\\n        select\\n            {{=it.entity.fields.map(function(e,i){return e.defKey}).join(',')}}\\n        from {{=it.entity.defKey}}\\n        <where>\\n        {{~it.entity.fields:field:index}}\\n            <if test=\\\"{{=it.func.camel(field.defKey,false)}} != null and {{=it.func.camel(field.defKey,false)}} != ''\\\">\\n                and {{=field.defKey}} = #{{{=it.func.camel(field.defKey,false)}}}\\n            </if>\\n        {{~}}\\n        </where>\\n        limit #{pageable.offset}, #{pageable.pageSize}\\n    </select>\\n    \u{24}blankline\\n    <!--统计总行数-->\\n    <select id=\\\"count\\\" resultType=\\\"java.lang.Long\\\">\\n        select count(1)\\n        from {{=it.entity.defKey}}\\n        <where>\\n        {{~it.entity.fields:field:index}}\\n            <if test=\\\"{{=it.func.camel(field.defKey,false)}} != null and {{=it.func.camel(field.defKey,false)}} != ''\\\">\\n                and {{=field.defKey}} = #{{{=it.func.camel(field.defKey,false)}}}\\n            </if>\\n        {{~}}\\n        </where>\\n    </select>\\n    \u{24}blankline\\n    <!--新增数据-->\\n    <insert id=\\\"insert\\\" keyProperty=\\\"{{=pkField}}\\\" useGeneratedKeys=\\\"true\\\">\\n        insert into {{=it.entity.defKey}}({{=it.entity.fields.map(function(e,i){return e.defKey}).join(',')}})\\n        values ({{=it.entity.fields.map(function(e,i){return '#{'+it.func.camel(e.defKey,false)+'}'}).join(',')}})\\n    </insert>\\n    \u{24}blankline\\n    <!-- 批量新增数据 -->\\n    <insert id=\\\"insertBatch\\\" keyProperty=\\\"{{=pkField}}\\\" useGeneratedKeys=\\\"true\\\">\\n        insert into {{=it.entity.defKey}}({{=it.entity.fields.map(function(e,i){return e.defKey}).join(',')}})\\n        values\\n        <foreach collection=\\\"entities\\\" item=\\\"entity\\\" separator=\\\",\\\">\\n            ({{=it.entity.fields.map(function(e,i){return '#{entity.'+it.func.camel(e.defKey,false)+'}'}).join(',')}})\\n        </foreach>\\n    </insert>\\n    \u{24}blankline\\n    <!-- 批量新增或按主键更新数据 -->\\n    <insert id=\\\"insertOrUpdateBatch\\\" keyProperty=\\\"{{=pkField}}\\\" useGeneratedKeys=\\\"true\\\">\\n        insert into {{=it.entity.defKey}}({{=it.entity.fields.map(function(e,i){return e.defKey}).join(',')}})\\n        values\\n        <foreach collection=\\\"entities\\\" item=\\\"entity\\\" separator=\\\",\\\">\\n            ({{=it.entity.fields.map(function(e,i){return '#{entity.'+it.func.camel(e.defKey,false)+'}'}).join(',')}})\\n        </foreach>\\n        on duplicate key update\\n        {{=it.entity.fields.map(function(e,i){return e.defKey + '=values('+e.defKey+')'}).join(',\\\\n\\\\t\\\\t')}}\\n    </insert>\\n    \u{24}blankline\\n    <!-- 更新数据 -->\\n    <update id=\\\"update\\\">\\n        update {{=it.entity.defKey}}\\n        <set>\\n        {{~it.entity.fields:field:index}}\\n            <if test=\\\"{{=it.func.camel(field.defKey,false)}} != null and {{=it.func.camel(field.defKey,false)}} != ''\\\">\\n                {{=field.defKey}} = #{{{=it.func.camel(field.defKey,false)}}},\\n            </if>\\n        {{~}}\\n        </set>\\n        where {{=pkField}} = #{{{=pkVarName}}}\\n    </update>\\n    \u{24}blankline\\n    <!--通过主键删除-->\\n    <delete id=\\\"deleteById\\\">\\n        delete from {{=it.entity.defKey}} where {{=pkField}} = #{{{=pkVarName}}}\\n    </delete>\\n</mapper>\\n\\n\",\n" +
  "        \"Entity\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.entity;\\n\u{24}blankline\\nimport io.swagger.annotations.ApiModel;\\nimport io.swagger.annotations.ApiModelProperty;\\nimport java.io.Serializable;\\nimport java.util.Date;\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};{{=it.entity.comment}}\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@ApiModel(value = \\\"{{=it.entity.defName}}\\\",description = \\\"{{=it.entity.comment}}\\\")\\npublic class {{=beanClass}} implements Serializable,Cloneable{\\n{{~it.entity.fields:field:index}}\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    @ApiModelProperty(name = \\\"{{=field.defName}}\\\",notes = \\\"{{=field.comment}}\\\")\\n    private {{=field.type}} {{=it.func.camel(field.defKey,false)}} ;\\n{{~}}\\n\u{24}blankline\\n\\n{{~it.entity.fields:field:index}}\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    public {{=field.type}} get{{=it.func.camel(field.defKey,true)}}(){\\n        return this.{{=it.func.camel(field.defKey,false)}};\\n    }\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    public void set{{=it.func.camel(field.defKey,true)}}({{=field.type}} {{= it.func.camel(field.defKey,false) }}){\\n        this.{{=it.func.camel(field.defKey,false)}}={{=it.func.camel(field.defKey,false)}};\\n    }\\n{{~}}\\n}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"applyFor\": \"A2EE7B4A-CE62-4290-B00C-B26C1BF18073\",\n" +
  "        \"type\": \"appCode\",\n" +
  "        \"Controller\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.controller;\\n\u{24}blankline\\nimport java.util.List;\\nimport io.swagger.annotations.Api;\\nimport io.swagger.annotations.ApiOperation;\\nimport org.springframework.beans.factory.annotation.Autowired;\\nimport org.springframework.data.domain.PageImpl;\\nimport org.springframework.data.domain.PageRequest;\\nimport org.springframework.http.ResponseEntity;\\nimport org.springframework.web.bind.annotation.*;\\nimport {{=pkgName}}.entity.{{=beanClass}};\\nimport {{=pkgName}}.service.{{=serviceClass}};\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};({{=it.entity.defKey}})表控制层\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@Api(tags = \\\"{{=it.entity.defName}}对象功能接口\\\")\\n@RestController\\n@RequestMapping(\\\"/{{=it.func.camel(it.entity.defKey,false)}}\\\")\\npublic class {{=beanClass}}Controller{\\n    @Autowired\\n    private {{=serviceClass}} {{=serviceVarName}};\\n    \u{24}blankline\\n    /** \\n     * 通过ID查询单条数据 \\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 实例对象\\n     */\\n    @ApiOperation(\\\"通过ID查询单条数据\\\")\\n    @GetMapping(\\\"{{{=it.func.camel(pkVarName,false)}}}\\\")\\n    public ResponseEntity<{{=beanClass}}> queryById({{=pkDataType}} {{=pkVarName}}){\\n        return ResponseEntity.ok({{=serviceVarName}}.queryById({{=pkVarName}}));\\n    }\\n    \u{24}blankline\\n    /** \\n     * 分页查询\\n     *\\n     * @param {{=beanVarName}} 筛选条件\\n     * @param pageRequest 分页对象\\n     * @return 查询结果\\n     */\\n    @ApiOperation(\\\"分页查询\\\")\\n    @GetMapping\\n    public ResponseEntity<PageImpl<{{=beanClass}}>> paginQuery({{=beanClass}} {{=beanVarName}}, PageRequest pageRequest){\\n        //1.分页参数\\n        long current = pageRequest.getPageNumber();\\n        long size = pageRequest.getPageSize();\\n\\n        //2.分页查询\\n        /*把Mybatis的分页对象做封装转换，MP的分页对象上有一些SQL敏感信息，还是通过spring的分页模型来封装数据吧*/\\n        com.baomidou.mybatisplus.extension.plugins.pagination.Page<{{=beanClass}}> pageResult = {{=serviceVarName}}.paginQuery({{=beanVarName}}, current,size);\\n\\n        //3. 分页结果组装\\n        List<{{=beanClass}}> dataList = pageResult.getRecords();\\n        long total = pageResult.getTotal();\\n        PageImpl<{{=beanClass}}> retPage = new PageImpl<{{=beanClass}}>(dataList,pageRequest,total);\\n        return ResponseEntity.ok(retPage);\\n    }\\n    \u{24}blankline\\n    /** \\n     * 新增数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    @ApiOperation(\\\"新增数据\\\")\\n    @PostMapping\\n    public ResponseEntity<{{=beanClass}}> add({{=beanClass}} {{=beanVarName}}){\\n        return ResponseEntity.ok({{=serviceVarName}}.insert({{=beanVarName}}));\\n    }\\n    \u{24}blankline\\n    /** \\n     * 更新数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    @ApiOperation(\\\"更新数据\\\")\\n    @PutMapping\\n    public ResponseEntity<{{=beanClass}}> edit({{=beanClass}} {{=beanVarName}}){\\n        return ResponseEntity.ok({{=serviceVarName}}.update({{=beanVarName}}));\\n    }\\n    \u{24}blankline\\n    /** \\n     * 通过主键删除数据\\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 是否成功\\n     */\\n    @ApiOperation(\\\"通过主键删除数据\\\")\\n    @DeleteMapping\\n    public ResponseEntity<Boolean> deleteById({{=pkDataType}} {{=pkVarName}}){\\n        return ResponseEntity.ok({{=serviceVarName}}.deleteById({{=pkVarName}}));\\n    }\\n}\",\n" +
  "        \"Service\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.service;\\n\u{24}blankline\\nimport com.baomidou.mybatisplus.extension.plugins.pagination.Page;\\nimport {{=pkgName}}.entity.{{=beanClass}};\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};({{=it.entity.defKey}})表服务接口\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\npublic interface {{=serviceClass}}{\\n    \u{24}blankline\\n    /** \\n     * 通过ID查询单条数据 \\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 实例对象\\n     */\\n    {{=beanClass}} queryById({{=pkDataType}} {{=pkVarName}});\\n    \u{24}blankline\\n    /**\\n     * 分页查询\\n     *\\n     * @param {{=beanVarName}} 筛选条件\\n     * @param current 当前页码\\n     * @param size  每页大小\\n     * @return\\n     */\\n    Page<{{=beanClass}}> paginQuery({{=beanClass}} {{=beanVarName}}, long current, long size);\\n\\n    /** \\n     * 新增数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    {{=beanClass}} insert({{=beanClass}} {{=beanVarName}});\\n\\n    \\n    /** \\n     * 更新数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    {{=beanClass}} update({{=beanClass}} {{=beanVarName}});\\n\\n    /** \\n     * 通过主键删除数据\\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 是否成功\\n     */\\n    boolean deleteById({{=pkDataType}} {{=pkVarName}});\\n}\",\n" +
  "        \"ServiceImpl\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkVarNameU = \\\"UndefinedId\\\";\\n    var pkFieldKey = \\\"UNDEFINED\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkFieldKey = field.defKey;\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkVarNameU = it.func.camel(field.defKey,true);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    var mapperName = beanVarName+'Mapper';\\n    \\n}}package {{=pkgName}}.service.impl;\\n\u{24}blankline\\nimport cn.hutool.core.util.StrUtil;\\nimport org.springframework.beans.factory.annotation.Autowired;\\nimport org.springframework.stereotype.Service;\\nimport com.baomidou.mybatisplus.core.metadata.IPage;\\nimport com.baomidou.mybatisplus.extension.plugins.pagination.Page;\\nimport com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;\\nimport com.baomidou.mybatisplus.extension.conditions.update.LambdaUpdateChainWrapper;\\n\\nimport {{=pkgName}}.entity.{{=beanClass}};\\nimport {{=pkgName}}.mapper.{{=beanClass}}Mapper;\\nimport {{=pkgName}}.service.{{=serviceClass}};\\n\\n /**\\n * {{=it.entity.defName}};({{=it.entity.defKey}})表服务实现类\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@Service\\npublic class {{=serviceClass}}Impl implements {{=serviceClass}}{\\n    @Autowired\\n    private {{=beanClass}}Mapper {{=mapperName}};\\n    \u{24}blankline\\n    /** \\n     * 通过ID查询单条数据 \\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 实例对象\\n     */\\n    public {{=beanClass}} queryById({{=pkDataType}} {{=pkVarName}}){\\n        return {{=mapperName}}.selectById({{=pkVarName}});\\n    }\\n    \u{24}blankline\\n    /**\\n     * 分页查询\\n     *\\n     * @param {{=beanVarName}} 筛选条件\\n     * @param current 当前页码\\n     * @param size  每页大小\\n     * @return\\n     */\\n    public Page<{{=beanClass}}> paginQuery({{=beanClass}} {{=beanVarName}}, long current, long size){\\n        //1. 构建动态查询条件\\n        LambdaQueryWrapper<{{=beanClass}}> queryWrapper = new LambdaQueryWrapper<>();\\n        {{~it.entity.fields.filter(function(e){return e[\\\"type\\\"]===\\\"String\\\"&&e.defKey !== pkFieldKey}):field:index}}\\n        if(StrUtil.isNotBlank({{=beanVarName}}.get{{=it.func.camel(field.defKey,true)}}())){\\n            queryWrapper.eq({{=beanClass}}::get{{=it.func.camel(field.defKey,true)}}, {{=beanVarName}}.get{{=it.func.camel(field.defKey,true)}}());\\n        }\\n        {{~}}\\n\\n        //2. 执行分页查询\\n        Page<{{=beanClass}}> pagin = new Page<>(current , size , true);\\n        IPage<{{=beanClass}}> selectResult = {{=mapperName}}.selectByPage(pagin , queryWrapper);\\n        pagin.setPages(selectResult.getPages());\\n        pagin.setTotal(selectResult.getTotal());\\n        pagin.setRecords(selectResult.getRecords());\\n\\n        //3. 返回结果\\n        return pagin;\\n    }\\n    \u{24}blankline\\n    /** \\n     * 新增数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    public {{=beanClass}} insert({{=beanClass}} {{=beanVarName}}){\\n        {{=mapperName}}.insert({{=beanVarName}});\\n        return {{=beanVarName}};\\n    }\\n    \u{24}blankline\\n    /** \\n     * 更新数据\\n     *\\n     * @param {{=beanVarName}} 实例对象\\n     * @return 实例对象\\n     */\\n    public {{=beanClass}} update({{=beanClass}} {{=beanVarName}}){\\n        //1. 根据条件动态更新\\n        LambdaUpdateChainWrapper<{{=beanClass}}> chainWrapper = new LambdaUpdateChainWrapper<{{=beanClass}}>({{=mapperName}});\\n        {{~it.entity.fields.filter(function(e){return e[\\\"type\\\"]===\\\"String\\\"&&e.defKey !== pkFieldKey}):field:index}}\\n        if(StrUtil.isNotBlank({{=beanVarName}}.get{{=it.func.camel(field.defKey,true)}}())){\\n            chainWrapper.eq({{=beanClass}}::get{{=it.func.camel(field.defKey,true)}}, {{=beanVarName}}.get{{=it.func.camel(field.defKey,true)}}());\\n        }\\n        {{~}}\\n        //2. 设置主键，并更新\\n        chainWrapper.set({{=beanClass}}::get{{=pkVarNameU}}, {{=beanVarName}}.get{{=pkVarNameU}}());\\n        boolean ret = chainWrapper.update();\\n        //3. 更新成功了，查询最最对象返回\\n        if(ret){\\n            return queryById({{=beanVarName}}.get{{=pkVarNameU}}());\\n        }else{\\n            return {{=beanVarName}};\\n        }\\n    }\\n    \u{24}blankline\\n    /** \\n     * 通过主键删除数据\\n     *\\n     * @param {{=pkVarName}} 主键\\n     * @return 是否成功\\n     */\\n    public boolean deleteById({{=pkDataType}} {{=pkVarName}}){\\n        int total = {{=mapperName}}.deleteById({{=pkVarName}});\\n        return total > 0;\\n    }\\n}\",\n" +
  "        \"Mapper\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.mapper;\\n\u{24}blankline\\n\\nimport com.baomidou.mybatisplus.core.conditions.Wrapper;\\nimport com.baomidou.mybatisplus.core.mapper.BaseMapper;\\nimport com.baomidou.mybatisplus.core.metadata.IPage;\\nimport com.baomidou.mybatisplus.core.toolkit.Constants;\\nimport org.apache.ibatis.annotations.Mapper;\\nimport org.apache.ibatis.annotations.Param;\\nimport {{=pkgName}}.entity.{{=beanClass}};\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};({{=it.entity.defKey}})表数据库访问层\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@Mapper\\npublic interface {{=beanClass}}Mapper  extends BaseMapper<{{=beanClass}}>{\\n    /** \\n     * 分页查询指定行数据\\n     *\\n     * @param page 分页参数\\n     * @param wrapper 动态查询条件\\n     * @return 分页对象列表\\n     */\\n    IPage<{{=beanClass}}> selectByPage(IPage<{{=beanClass}}> page , @Param(Constants.WRAPPER) Wrapper<{{=beanClass}}> wrapper);\\n}\",\n" +
  "        \"Mapper.xml\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    var pkField = \\\"UNDEFINED_ID\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkField = field.defKey;\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}<?xml version=\\\"1.0\\\" encoding=\\\"UTF-8\\\"?>\\n<!DOCTYPE mapper PUBLIC \\\"-//mybatis.org//DTD Mapper 3.0//EN\\\" \\\"http://mybatis.org/dtd/mybatis-3-mapper.dtd\\\">\\n\u{24}blankline\\n\\n<mapper namespace=\\\"{{=pkgName}}.mapper.{{=beanClass}}Mapper\\\">\\n     <select id=\\\"selectByPage\\\" resultType=\\\"{{=pkgName}}.entity.{{=beanClass}}\\\">\\n        select * from user \u{24}{ew.customSqlSegment}\\n    </select>\\n</mapper>\\n\\n\",\n" +
  "        \"Entity\": \"{{  var today=new Date();\\n    var fullYear=today.getFullYear();\\n    var month=today.getMonth() + 1;\\n    var days=today.getDate();\\n    \\n    var pkVarName = \\\"undefinedId\\\";\\n    var pkDataType = \\\"String\\\";\\n    it.entity.fields.forEach(function(field){\\n        if(field.primaryKey){\\n            pkVarName = it.func.camel(field.defKey,false);\\n            pkDataType = field[\\\"type\\\"];\\n            return;\\n        }\\n    });\\n    \\n    var pkgName = it.entity.env.base.nameSpace;\\n    var beanClass = it.entity.env.base.codeRoot;\\n    var beanVarName = beanClass.charAt(0).toLowerCase()+beanClass.slice(1);\\n    var serviceClass = beanClass+'Service';\\n    var serviceVarName= beanVarName+'Service';\\n    \\n}}package {{=pkgName}}.entity;\\n\u{24}blankline\\nimport io.swagger.annotations.ApiModel;\\nimport io.swagger.annotations.ApiModelProperty;\\nimport com.baomidou.mybatisplus.annotation.TableName;\\nimport com.baomidou.mybatisplus.annotation.TableId;\\nimport java.io.Serializable;\\nimport java.util.Date;\\n\u{24}blankline\\n\\n /**\\n * {{=it.entity.defName}};{{=it.entity.comment}}\\n * @author : http://www.chiner.pro\\n * @date : {{=fullYear}}-{{=month}}-{{=days}}\\n */\\n@ApiModel(value = \\\"{{=it.entity.defName}}\\\",description = \\\"{{=it.entity.comment}}\\\")\\n@TableName(\\\"{{=it.entity.defKey}}\\\")\\npublic class {{=beanClass}} implements Serializable,Cloneable{\\n{{~it.entity.fields:field:index}}\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    @ApiModelProperty(name = \\\"{{=field.defName}}\\\",notes = \\\"{{=field.comment}}\\\")\\n    {{? field.primaryKey }}\\n    @TableId\\n    {{?}}\\n    private {{=field.type}} {{=it.func.camel(field.defKey,false)}} ;\\n{{~}}\\n\u{24}blankline\\n\\n{{~it.entity.fields:field:index}}\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    public {{=field.type}} get{{=it.func.camel(field.defKey,true)}}(){\\n        return this.{{=it.func.camel(field.defKey,false)}};\\n    }\\n    /** {{=it.func.join(field.defName,field.comment,';')}} */\\n    public void set{{=it.func.camel(field.defKey,true)}}({{=field.type}} {{= it.func.camel(field.defKey,false) }}){\\n        this.{{=it.func.camel(field.defKey,false)}}={{=it.func.camel(field.defKey,false)}};\\n    }\\n{{~}}\\n}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"applyFor\": \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\",\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"createTable\": \"DROP TABLE IF EXISTS {{=it.entity.defKey}};\\nCREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.dbType}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{?}} {{= field.notNull ? 'NOT NULL' : '' }} {{= field.autoIncrement ? 'AUTO_INCREMENT' : '' }} {{= field.defaultValue ? it.func.join('DEFAULT',field.defaultValue,' ') : '' }} COMMENT '{{=it.func.join(field.defName,field.comment,';')}}' {{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n)  COMMENT = '{{=it.func.join(it.entity.defName,it.entity.comment,';') }}';\\n\u{24}blankline\\n\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\",\n" +
  "        \"deleteTable\": \"DROP TABLE IF EXISTS {{=it.entity.defKey}};\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"deleteIndex\": \"{{~ it.entity.indexes:index}}\\nDROP INDEX {{=index.defKey}} ;\\n{{~}}\",\n" +
  "        \"message\": \"{{\\n    let createEntities = it.changes.filter(function(row){return (row.opt==='add'&&row['type']==='entity');});\\n    let dropEntities   = it.changes.filter(function(row){return (row.opt==='delete'&&row['type']==='entity');});\\n    let modifyEntities = it.changes.filter(function(row){return (row.opt==='update'&&row['type']==='entity');});\\n    \\n    function baseChanged(beforeAfter){\\n        if(beforeAfter == null){\\n            return '';\\n        }\\n        let ret = [];\\n        let before = beforeAfter.before || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        let after = beforeAfter.after || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        if(before.defKey !== after.defKey){\\n            ret.push('代码:'+(before.defKey||'NULL')+'->'+(after.defKey||'NULL'));\\n        }\\n        if(before.defName !== after.defName){\\n            ret.push('显示名称:'+(before.defName||'NULL')+'->'+(after.defName||'NULL'));\\n        }\\n        if(before.comment !== after.comment){\\n            ret.push('说明:'+(before.comment||'NULL')+'->'+(after.comment||'NULL'));\\n        }\\n        if(ret.length>0){\\n            return '    基本信息:\\\\n\\\\t'+ret.join('\\\\n\\\\t');\\n        }\\n        return '';\\n    };\\n    \\n    function buildAddedDesc(entity){\\n        let ret = [];\\n        let fieldAdded = entity.data.fieldAdded||[];\\n        \\n        for (let field of fieldAdded) { \\n            let row = [];\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n    \\n    function buildRemovedDesc(entity){\\n        let ret = [];\\n        let fieldRemoved = entity.data.fieldRemoved||[];\\n        \\n        for (let field of fieldRemoved) { \\n            let row = [];\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n    \\n    function buildModifiedDesc(entity){\\n        let ret = [];\\n        let fieldModified = entity.data.fieldModified||[];\\n        \\n        for (let field1 of fieldModified) { \\n            let row = [];\\n            let field = field1.before;\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n}}\\n\\n\\n{{? createEntities && createEntities.length > 0}}\\n/* --------------- 创建表 --------------- */\\n{{~ createEntities:entity}}\\n{{=entity.data.defKey}}[{{=entity.data.defName}}]\\n{{~}}\\n{{?}}\\n\\n\\n{{? dropEntities && dropEntities.length > 0}}\\n/* --------------- 删除表 --------------- */\\n{{~ dropEntities:entity}}\\n{{=entity.data.defKey}}[{{=entity.data.defName}}]\\n{{~}}\\n{{?}}\\n\\n{{? modifyEntities && modifyEntities.length > 0}}\\n/* --------------- 修改表 --------------- */\\n{{~ modifyEntities:entity}}\\n{{=entity.data.baseInfo.defKey}}[{{=entity.data.baseInfo.defName}}]{{let changeText=baseChanged(entity.data.baseChanged);}}\\n{{=baseChanged(entity.data.baseChanged)}}\\n    {{? entity.data.fieldModified && entity.data.fieldModified.length > 0}}\\n    修改字段：\\n    {{='\\\\t'}}{{=buildModifiedDesc(entity).join('\\\\n\\\\t')}}{{?}}{{\\n        /*计算是否调整了属性*/\\n        let propAdded = entity.data.propAdded || [];\\n        let propRemoved = entity.data.propRemoved || [];\\n        let propModified = entity.data.propModified || [];\\n        let changed = propAdded.length>0 || propRemoved.length>0 || propModified.length>0;\\n        /*计算关联是否调整*/\\n        let refEntityAdd = entity.data.refEntityAdd || [];\\n        let refEntityRemoved = entity.data.refEntityRemoved || [];\\n        let relaArray = [];\\n        for (let rela of refEntityAdd) {\\n            relaArray.push('建立关联:'+rela.defKey+'['+rela.defName+']');\\n        }\\n        for (let rela of refEntityRemoved) {\\n            relaArray.push('解除关联:'+rela.defKey+'['+rela.defName+']');\\n        }\\n        /*索引是否修改过*/\\n        let indexChanged = entity.data.indexChanged;\\n    }}{{=indexChanged?'\\\\n\\\\t更改了索引':''}}{{=changed?'\\\\n\\\\t更改了属性':''}}{{=relaArray.length>0?('\\\\n\\\\t'+relaArray.join('\\\\n\\\\t')):''}}\\n{{? entity.data.fieldAdded && entity.data.fieldAdded.length > 0}}\\n    添加字段：\\n{{='\\\\t'}}{{=buildAddedDesc(entity).join('\\\\n\\\\t')}}\\n{{?}}{{? entity.data.fieldRemoved && entity.data.fieldRemoved.length > 0}}\\n    删除字段：\\n{{='\\\\t'}}{{=buildRemovedDesc(entity).join('\\\\n\\\\t')}}\\n{{?}}\\n{{~}}\\n{{?}}\\n\",\n" +
  "        \"update\": \"{{\\n    let createEntities = it.changes.filter(function(row){return (row.opt==='add'&&row['type']==='entity');});\\n    let dropEntities   = it.changes.filter(function(row){return (row.opt==='delete'&&row['type']==='entity');});\\n    let modifyEntities = it.changes.filter(function(row){return (row.opt==='update'&&row['type']==='entity');});\\n    \\n    function baseChangedDDL(beforeAfter){\\n        if(beforeAfter == null){\\n            return '';\\n        }\\n        let ret = [];\\n        let before = beforeAfter.before || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        let after = beforeAfter.after || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        if(before.defKey !== after.defKey){\\n            ret.push('ALTER TABLE '+before.defKey+' RENAME TO '+after.defKey);\\n        }\\n        let commentText = '';\\n        let commentChanged = false;\\n        if(before.defName !== after.defName){\\n            commentText = after.defName;\\n            commentChanged = true;\\n        }\\n        if(before.comment !== after.comment){\\n            commentChanged = true;\\n            if(commentText){\\n                commentText = (commentText+ ';'+after.comment)\\n            }else{\\n                commentText = after.comment\\n            }\\n        }\\n        if(commentChanged){\\n            ret.push('ALTER TABLE '+after.defKey+' COMMENT \\\\''+commentText+'\\\\'');\\n        }\\n        let baseText = '-- 基本信息:\\\\n';\\n        return baseText+ret.join(';\\\\n')+';';\\n    };\\n    \\n    function buildAddedDDL(entity){\\n        let ret = [];\\n        let fieldAdded = entity.data.fieldAdded||[];\\n        if(fieldAdded.length == 0){\\n            return '';\\n        }\\n        \\n        let firstDDL = 'ALTER TABLE '+entity.data.baseInfo.defKey;\\n        for (let field of fieldAdded) { \\n            let ddlItem = 'ADD COLUMN '+field.defKey+' '+field.dbType;\\n            /*处理数据类型长度*/\\n            if(field.len>0){\\n                ddlItem += ('('+field.len);\\n                if(parseInt(field.scale)>0){\\n                    ddlItem += (','+field.scale);\\n                }\\n                ddlItem += ')';\\n            }\\n            if(field.notNull){\\n                ddlItem += ' NOT NULL';\\n            }\\n            if(field.autoIncrement){\\n                ddlItem += ' AUTO_INCREMENT';\\n            }\\n            if(field.defaultValue){\\n                ddlItem += (' DEFAULT' + field.defaultValue);\\n            }\\n            ddlItem += (' COMMENT \\\\''+field.defName+';'+field.comment+'\\\\'');\\n            \\n            if(field.index>0 && field.afterFieldKey){\\n                ddlItem += (' AFTER '+field.afterFieldKey);\\n            }\\n            ret.push(ddlItem);\\n        }\\n        return firstDDL+'\\\\n'+ret.join(',\\\\n');\\n    };\\n    \\n    function buildRemovedDDL(entity){\\n        let ret = [];\\n        let fieldRemoved = entity.data.fieldRemoved||[];\\n        if(fieldRemoved.length == 0){\\n            return '';\\n        }\\n        \\n        let firstDDL = 'ALTER TABLE '+entity.data.baseInfo.defKey;\\n        for (let field of fieldRemoved) { \\n            ret.push('DROP '+field.defKey);\\n        }\\n        return firstDDL+'\\\\n'+ret.join(',\\\\n');\\n    };\\n    \\n    function buildModifiedDDL(entity){\\n        let ret = [];\\n        let fieldModified = entity.data.fieldModified||[];\\n        \\n        let firstDDL = 'ALTER TABLE '+entity.data.baseInfo.defKey;\\n        for (let field of fieldModified) { \\n            let changeDDL = '';\\n            let before = field.before || {};\\n            let after = field.after || {};\\n            if(before.defKey === after.defKey){\\n                changeDDL += (' MODIFY COLUMN '+after.defKey);\\n            }else{\\n                changeDDL += (' CHANGE COLUMN '+before.defKey+' '+after.defKey);\\n            }\\n            changeDDL += (' '+after.dbType);\\n            if(after.len>0){\\n                changeDDL += ('('+after.len);\\n                if(parseInt(field.scale)>0){\\n                    changeDDL += (','+field.scale);\\n                }\\n                changeDDL += ')';\\n            }\\n            if(after.notNull){\\n                changeDDL += ' NOT NULL';\\n            }\\n            let defaultValue = '';\\n            if(after.defaultValue != null && after.defaultValue.length>0){\\n                defaultValue = (after.defaultValue);\\n            }else{\\n                defaultValue = 'NULL';\\n            }\\n            changeDDL += (' DEFAULT ' + defaultValue);\\n            let comment = after.comment||'';\\n            changeDDL += (' COMMENT \\\\''+comment+'\\\\';');\\n            ret.push(firstDDL+' '+changeDDL);\\n        }\\n        return ret;\\n    };\\n}}\\n{{? createEntities && createEntities.length > 0}}\\n/* --------------- 创建表 --------------- */\\n{{~ createEntities:entity}}\\n{{=it.func.createDDL(entity.data,entity['type'])}}\\n{{~}}\\n{{?}}\\n\\n\\n{{? dropEntities && dropEntities.length > 0}}\\n/* --------------- 删除表 --------------- */\\n{{~ dropEntities:entity}}\\n{{=it.func.dropDDL(entity.data,entity['type'])}}\\n{{~}}\\n{{?}}\\n\\n\\n{{? modifyEntities && modifyEntities.length > 0}}\\n{{~ modifyEntities:entity}}\\n/* --------------- 修改表 --------------- */\\n-- 修改表：{{=entity.data.baseInfo.defKey}}[{{=entity.data.baseInfo.defName}}]\\n{{=baseChangedDDL(entity.data.baseChanged)}}\\n{{? entity.data.fieldModified && entity.data.fieldModified.length > 0}}\\n-- 修改字段：\\n{{=buildModifiedDDL(entity).join('\\\\n')}}\\n{{?}}{{\\n/*索引是否修改过*/\\nlet indexChanged = entity.data.indexChanged;\\n}}\\n{{? indexChanged }}\\n{{=it.func.indexRebuildDDL(entity.data.baseInfo,entity.data.newIndexes,entity.data.fullFields,entity['type'])}}\\n{{?}}\\n\\n{{? entity.data.fieldAdded && entity.data.fieldAdded.length > 0}}\\n-- 添加字段：\\n{{=buildAddedDDL(entity)}};\\n{{?}}\\n\\n{{? entity.data.fieldRemoved && entity.data.fieldRemoved.length > 0}}\\n-- 删除字段：\\n{{=buildRemovedDDL(entity)}};\\n{{?}}\\n{{~}}\\n{{?}}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"applyFor\": \"A4E23CB7-BB01-4BD1-9F71-F73F3E15A542\",\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"createTable\": \"CREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{?}}{{= field.defaultValue ? it.func.join(' DEFAULT ',field.defaultValue,' ') : '' }}{{= field.notNull ? ' NOT NULL' : '' }}{{= field.autoIncrement ? '' : '' }}{{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n);\\n\u{24}blankline\\n{{? it.entity.defKey || it.entity.defName}}COMMENT ON TABLE {{=it.entity.defKey}} IS '{{=it.func.join(it.entity.defName,it.entity.comment,';')}}';{{?}}\\n{{~it.entity.fields:field:index}}\\n{{? field.defName || field.comment}}COMMENT ON COLUMN {{=it.entity.defKey}}.{{=field.defKey}} IS '{{=it.func.join(field.defName,field.comment,';')}}';{{?}}\\n{{~}}\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\",\n" +
  "        \"deleteTable\": \"DROP TABLE {{=it.entity.defKey}};\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"deleteIndex\": \"{{~ it.entity.indexes:index}}\\nDROP INDEX {{=index.defKey}} ;\\n{{~}}\",\n" +
  "        \"message\": \"{{\\n    let createEntities = it.changes.filter(function(row){return (row.opt==='add'&&row['type']==='entity');});\\n    let dropEntities   = it.changes.filter(function(row){return (row.opt==='delete'&&row['type']==='entity');});\\n    let modifyEntities = it.changes.filter(function(row){return (row.opt==='update'&&row['type']==='entity');});\\n    \\n    function baseChanged(beforeAfter){\\n        if(beforeAfter == null){\\n            return '';\\n        }\\n        let ret = [];\\n        let before = beforeAfter.before || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        let after = beforeAfter.after || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        if(before.defKey !== after.defKey){\\n            ret.push('代码:'+(before.defKey||'NULL')+'->'+(after.defKey||'NULL'));\\n        }\\n        if(before.defName !== after.defName){\\n            ret.push('显示名称:'+(before.defName||'NULL')+'->'+(after.defName||'NULL'));\\n        }\\n        if(before.comment !== after.comment){\\n            ret.push('说明:'+(before.comment||'NULL')+'->'+(after.comment||'NULL'));\\n        }\\n        if(ret.length>0){\\n            return '    基本信息:\\\\n\\\\t'+ret.join('\\\\n\\\\t');\\n        }\\n        return '';\\n    };\\n    \\n    function buildAddedDesc(entity){\\n        let ret = [];\\n        let fieldAdded = entity.data.fieldAdded||[];\\n        \\n        for (let field of fieldAdded) { \\n            let row = [];\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n    \\n    function buildRemovedDesc(entity){\\n        let ret = [];\\n        let fieldRemoved = entity.data.fieldRemoved||[];\\n        \\n        for (let field of fieldRemoved) { \\n            let row = [];\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n    \\n    function buildModifiedDesc(entity){\\n        let ret = [];\\n        let fieldModified = entity.data.fieldModified||[];\\n        \\n        for (let field1 of fieldModified) { \\n            let row = [];\\n            let field = field1.before;\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n}}\\n{{? createEntities && createEntities.length > 0}}\\n/* -------------------------------------------------- */\\n创建表：\\n{{~ createEntities:entity}}\\n    {{=entity.data.defKey}}[{{=entity.data.defName}}]\\n{{~}}\\n{{?}}\\n\\n\\n{{? dropEntities && dropEntities.length > 0}}\\n/* -------------------------------------------------- */\\n删除表：\\n{{~ dropEntities:entity}}\\n    {{=entity.data.defKey}}[{{=entity.data.defName}}]\\n{{~}}\\n{{?}}\\n\\n\\n{{? modifyEntities && modifyEntities.length > 0}}\\n{{~ modifyEntities:entity}}\\n/* -------------------------------------------------- */\\n修改表：{{=entity.data.baseInfo.defKey}}[{{=entity.data.baseInfo.defName}}]{{let changeText=baseChanged(entity.data.baseChanged);}}\\n{{=baseChanged(entity.data.baseChanged)}}\\n    {{? entity.data.fieldAdded && entity.data.fieldAdded.length > 0}}\\n    添加字段：\\n    {{='\\\\t'}}{{=buildAddedDesc(entity).join('\\\\n\\\\t')}}\\n    {{?}}{{? entity.data.fieldRemoved && entity.data.fieldRemoved.length > 0}}\\n    删除字段：\\n    {{='\\\\t'}}{{=buildRemovedDesc(entity).join('\\\\n\\\\t')}}\\n    {{?}}{{? entity.data.fieldModified && entity.data.fieldModified.length > 0}}\\n    修改字段：\\n    {{='\\\\t'}}{{=buildModifiedDesc(entity).join('\\\\n\\\\t')}}\\n    {{?}}{{\\n        /*计算是否调整了属性*/\\n        let propAdded = entity.data.propAdded || [];\\n        let propRemoved = entity.data.propRemoved || [];\\n        let propModified = entity.data.propModified || [];\\n        let changed = propAdded.length>0 || propRemoved.length>0 || propModified.length>0;\\n        /*计算关联是否调整*/\\n        let refEntityAdd = entity.data.refEntityAdd || [];\\n        let refEntityRemoved = entity.data.refEntityRemoved || [];\\n        let relaArray = [];\\n        for (let rela of refEntityAdd) {\\n            relaArray.push('\\\\n\\\\t建立关联:'+rela.defKey+'['+rela.defName+']');\\n        }\\n        for (let rela of refEntityRemoved) {\\n            relaArray.push('\\\\n\\\\t解除关联:'+rela.defKey+'['+rela.defName+']');\\n        }\\n        /*索引是否修改过*/\\n        let indexChanged = entity.data.indexChanged;\\n    }}\\n{{=indexChanged?'\\\\n\\\\t更改了索引':''}}\\n{{=changed?'\\\\n\\\\t更改了属性':''}}\\n{{=relaArray.length>0?relaArray.join(''):''}}\\n{{~}}\\n{{?}}\",\n" +
  "        \"update\": \"{{\\n    let createEntities = it.changes.filter(function(row){return (row.opt==='add'&&row['type']==='entity');});\\n    let dropEntities   = it.changes.filter(function(row){return (row.opt==='delete'&&row['type']==='entity');});\\n    let modifyEntities = it.changes.filter(function(row){return (row.opt==='update'&&row['type']==='entity');});\\n    \\n    function baseChangedDDL(beforeAfter){\\n        if(beforeAfter == null){\\n            return '';\\n        }\\n        let ret = [];\\n        let before = beforeAfter.before || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        let after = beforeAfter.after || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        if(before.defKey !== after.defKey){\\n            ret.push(`ALTER TABLE \u{24}{before.defKey} RENAME TO \u{24}{after.defKey}`);\\n        }\\n        let commentText = '';\\n        let commentChanged = false;\\n        if(before.defName !== after.defName){\\n            commentText = after.defName;\\n            commentChanged = true;\\n        }\\n        if(before.comment !== after.comment){\\n            commentChanged = true;\\n            if(commentText){\\n                commentText = (commentText+ ';'+after.comment)\\n            }else{\\n                commentText = after.comment\\n            }\\n        }\\n        if(commentChanged){\\n            let myText = `COMMENT ON TABLE \u{24}{after.defKey} IS '\u{24}{commentText}'`;\\n            ret.push(myText);\\n        }\\n        let baseText = '-- 基本信息:\\\\n';\\n        return baseText+ret.join(';\\\\n')+';';\\n    };\\n    \\n    function buildAddedDDL(entity){\\n        let ret = [];\\n        let fieldAdded = entity.data.fieldAdded||[];\\n        if(fieldAdded.length == 0){\\n            return '';\\n        }\\n        \\n        let firstDDL = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey}`;\\n        for (let field of fieldAdded) { \\n            let ddlItem = `ADD (\u{24}{field.defKey} \u{24}{field.dbType}`;\\n            /*处理数据类型长度*/\\n            if(field.len>0){\\n                ddlItem += ('('+field.len);\\n                if(parseInt(field.scale)>0){\\n                    ddlItem += (','+field.scale);\\n                }\\n                ddlItem += ')';\\n            }\\n            let defaultValue = field.defaultValue;\\n            defaultValue = (defaultValue==null)?\\\"\\\":(\\\"\\\"+defaultValue);\\n            if(defaultValue.length>0){\\n                ddlItem += (' DEFAULT ' + defaultValue);\\n            }\\n            if(field.notNull){\\n                ddlItem += ' NOT NULL';\\n            }\\n            ddlItem += ')';\\n            ret.push(`\u{24}{firstDDL} \u{24}{ddlItem}`);\\n            \\n            /*处理字段注释*/\\n            let fieldComments = [];\\n            if(field.defName != null &&field.defName.length>0){\\n                fieldComments.push(field.defName);\\n            }\\n            if(field.comment != null &&field.comment.length>0){\\n                fieldComments.push(field.comment);\\n            }\\n            let commentText = fieldComments.join(';');\\n            if(commentText != null && commentText.length > 0){\\n                let commentDDL = `COMMENT ON COLUMN \u{24}{entity.data.baseInfo.defKey}.\u{24}{field.defKey} IS '\u{24}{commentText}'`;\\n                 ret.push(commentDDL);\\n            }\\n        }\\n        return '\\\\n'+ret.join(';\\\\n');\\n    };\\n    \\n    function buildRemovedDDL(entity){\\n        let ret = [];\\n        let fieldRemoved = entity.data.fieldRemoved||[];\\n        if(fieldRemoved.length == 0){\\n            return '';\\n        }\\n        \\n        let firstDDL = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey}`;\\n        for (let field of fieldRemoved) { \\n            ret.push(`\u{24}{firstDDL} DROP COLUMN \u{24}{field.defKey}`);\\n        }\\n        return '\\\\n'+ret.join(';\\\\n');\\n    };\\n    \\n    function buildModifiedDDL(entity){\\n        let ret = [];\\n        let fieldModified = entity.data.fieldModified||[];\\n        \\n        let firstDDL = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey}`;\\n        for (let field of fieldModified) { \\n            let changeDDL = '';\\n            let before = field.before || {};\\n            let after = field.after || {};\\n            if(before.defKey !== after.defKey){\\n                let renameText = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey} RENAME COLUMN \u{24}{before.defKey} TO \u{24}{after.defKey};`;\\n                ret.push(renameText);\\n            }\\n            /*如果没有变化，则不生成变更语句*/\\n            if(before.dbType === after.dbType \\n            && before['len'] === after['len'] \\n            && before.scale === after.scale\\n            && before.primaryKey === after.primaryKey\\n            && before.notNull === after.notNull\\n            && before.autoIncrement === after.autoIncrement\\n            && before.defaultValue === after.defaultValue){\\n                continue;\\n            }\\n            changeDDL += ('MODIFY ('+after.defKey+'');\\n            changeDDL += (' '+after.dbType);\\n            if(after.len>0){\\n                changeDDL += ('('+after.len);\\n                if(parseInt(field.scale)>0){\\n                    changeDDL += (','+field.scale);\\n                }\\n                changeDDL += ')';\\n            }\\n            let defaultValue = after.defaultValue;\\n            defaultValue = (defaultValue==null)?\\\"\\\":(\\\"\\\"+defaultValue);\\n            if(defaultValue.length>0){\\n                changeDDL += (' DEFAULT ' + defaultValue);\\n            }\\n            \\n            if(after.notNull){\\n                changeDDL += ' NOT NULL';\\n            }\\n            changeDDL += ')';\\n            ret.push(`\u{24}{firstDDL} \u{24}{changeDDL};`);\\n        }\\n        return ret;\\n    };\\n}}\\n{{? createEntities && createEntities.length > 0}}\\n/* --------------- 创建表 --------------- */\\n{{~ createEntities:entity}}\\n{{=it.func.createDDL(entity.data,entity['type'])}}\\n{{~}}\\n{{?}}\\n\\n\\n{{? dropEntities && dropEntities.length > 0}}\\n/* --------------- 删除表 --------------- */\\n{{~ dropEntities:entity}}\\n{{=it.func.dropDDL(entity.data,entity['type'])}}\\n{{~}}\\n{{?}}\\n\\n\\n{{? modifyEntities && modifyEntities.length > 0}}\\n{{~ modifyEntities:entity}}\\n/* --------------- 修改表 --------------- */\\n-- 修改表：{{=entity.data.baseInfo.defKey}}[{{=entity.data.baseInfo.defName}}]\\n{{=baseChangedDDL(entity.data.baseChanged)}}\\n{{? entity.data.fieldModified && entity.data.fieldModified.length > 0}}\\n-- 修改字段：\\n{{=buildModifiedDDL(entity).join('\\\\n')}}\\n{{?}}{{\\n/*索引是否修改过*/\\nlet indexChanged = entity.data.indexChanged;\\n}}\\n{{? indexChanged }}\\n{{=it.func.indexRebuildDDL(entity.data.baseInfo,entity.data.newIndexes,entity.data.fullFields,entity['type'])}}\\n{{?}}\\n\\n{{? entity.data.fieldAdded && entity.data.fieldAdded.length > 0}}\\n-- 添加字段：\\n{{=buildAddedDDL(entity)}};\\n{{?}}\\n\\n{{? entity.data.fieldRemoved && entity.data.fieldRemoved.length > 0}}\\n-- 删除字段：\\n{{=buildRemovedDDL(entity)}};\\n{{?}}\\n{{~}}\\n{{?}}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"applyFor\": \"BFC87171-C74F-494A-B7C2-76B9C55FACC9\",\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"createTable\": \"IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[{{=it.entity.defKey}}]') AND type in (N'U')) DROP TABLE [dbo].[{{=it.entity.defKey}}];\\n\\nCREATE TABLE [dbo].[{{=it.entity.defKey}}](\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{?}}{{= field.notNull ? ' NOT NULL' : '' }}{{= field.autoIncrement ? ' IDENTITY(1,1)' : '' }}{{= field.defaultValue ? it.func.join(' DEFAULT ',field.defaultValue,' ') : '' }}{{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n);\\n\u{24}blankline\\n{{? it.entity.defKey || it.entity.defName}}EXEC sp_addextendedproperty 'MS_Description', '{{=it.func.join(it.entity.defName,it.entity.comment,';')}}', 'SCHEMA', dbo, 'table', {{=it.entity.defKey}}, null, null;{{?}}\\n{{~it.entity.fields:field:index}}\\nEXEC sp_addextendedproperty 'MS_Description', '{{=it.func.join(field.defName,field.comment,';')}}', 'SCHEMA', dbo, 'table', {{=it.entity.defKey}}, 'column', {{=field.defKey}};\\n{{~}}\\n\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\",\n" +
  "        \"deleteTable\": \"IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[{{=it.entity.defKey}}]') AND type in (N'U')) DROP TABLE [dbo].[{{=it.entity.defKey}}];\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"deleteIndex\": \"\",\n" +
  "        \"message\": \"{{\\n    let createEntities = it.changes.filter(function(row){return (row.opt==='add'&&row['type']==='entity');});\\n    let dropEntities   = it.changes.filter(function(row){return (row.opt==='delete'&&row['type']==='entity');});\\n    let modifyEntities = it.changes.filter(function(row){return (row.opt==='update'&&row['type']==='entity');});\\n    \\n    function baseChanged(beforeAfter){\\n        if(beforeAfter == null){\\n            return '';\\n        }\\n        let ret = [];\\n        let before = beforeAfter.before || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        let after = beforeAfter.after || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        if(before.defKey !== after.defKey){\\n            ret.push('代码:'+(before.defKey||'NULL')+'->'+(after.defKey||'NULL'));\\n        }\\n        if(before.defName !== after.defName){\\n            ret.push('显示名称:'+(before.defName||'NULL')+'->'+(after.defName||'NULL'));\\n        }\\n        if(before.comment !== after.comment){\\n            ret.push('说明:'+(before.comment||'NULL')+'->'+(after.comment||'NULL'));\\n        }\\n        if(ret.length>0){\\n            return '    基本信息:\\\\n\\\\t'+ret.join('\\\\n\\\\t');\\n        }\\n        return '';\\n    };\\n    \\n    function buildAddedDesc(entity){\\n        let ret = [];\\n        let fieldAdded = entity.data.fieldAdded||[];\\n        \\n        for (let field of fieldAdded) { \\n            let row = [];\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n    \\n    function buildRemovedDesc(entity){\\n        let ret = [];\\n        let fieldRemoved = entity.data.fieldRemoved||[];\\n        \\n        for (let field of fieldRemoved) { \\n            let row = [];\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n    \\n    function buildModifiedDesc(entity){\\n        let ret = [];\\n        let fieldModified = entity.data.fieldModified||[];\\n        \\n        for (let field1 of fieldModified) { \\n            let row = [];\\n            let field = field1.before;\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n}}\\n\\n\\n{{? createEntities && createEntities.length > 0}}\\n/* --------------- 创建表 --------------- */\\n{{~ createEntities:entity}}\\n{{=entity.data.defKey}}[{{=entity.data.defName}}]\\n{{~}}\\n{{?}}\\n\\n\\n{{? dropEntities && dropEntities.length > 0}}\\n/* --------------- 删除表 --------------- */\\n{{~ dropEntities:entity}}\\n{{=entity.data.defKey}}[{{=entity.data.defName}}]\\n{{~}}\\n{{?}}\\n\\n{{? modifyEntities && modifyEntities.length > 0}}\\n/* --------------- 修改表 --------------- */\\n{{~ modifyEntities:entity}}\\n{{=entity.data.baseInfo.defKey}}[{{=entity.data.baseInfo.defName}}]{{let changeText=baseChanged(entity.data.baseChanged);}}\\n{{=baseChanged(entity.data.baseChanged)}}\\n    {{? entity.data.fieldModified && entity.data.fieldModified.length > 0}}\\n    修改字段：\\n    {{='\\\\t'}}{{=buildModifiedDesc(entity).join('\\\\n\\\\t')}}{{?}}{{\\n        /*计算是否调整了属性*/\\n        let propAdded = entity.data.propAdded || [];\\n        let propRemoved = entity.data.propRemoved || [];\\n        let propModified = entity.data.propModified || [];\\n        let changed = propAdded.length>0 || propRemoved.length>0 || propModified.length>0;\\n        /*计算关联是否调整*/\\n        let refEntityAdd = entity.data.refEntityAdd || [];\\n        let refEntityRemoved = entity.data.refEntityRemoved || [];\\n        let relaArray = [];\\n        for (let rela of refEntityAdd) {\\n            relaArray.push('建立关联:'+rela.defKey+'['+rela.defName+']');\\n        }\\n        for (let rela of refEntityRemoved) {\\n            relaArray.push('解除关联:'+rela.defKey+'['+rela.defName+']');\\n        }\\n        /*索引是否修改过*/\\n        let indexChanged = entity.data.indexChanged;\\n    }}{{=indexChanged?'\\\\n\\\\t更改了索引':''}}{{=changed?'\\\\n\\\\t更改了属性':''}}{{=relaArray.length>0?('\\\\n\\\\t'+relaArray.join('\\\\n\\\\t')):''}}\\n{{? entity.data.fieldAdded && entity.data.fieldAdded.length > 0}}\\n    添加字段：\\n{{='\\\\t'}}{{=buildAddedDesc(entity).join('\\\\n\\\\t')}}\\n{{?}}{{? entity.data.fieldRemoved && entity.data.fieldRemoved.length > 0}}\\n    删除字段：\\n{{='\\\\t'}}{{=buildRemovedDesc(entity).join('\\\\n\\\\t')}}\\n{{?}}\\n{{~}}\\n{{?}}\",\n" +
  "        \"update\": \"{{\\n    let createEntities = it.changes.filter(function(row){return (row.opt==='add'&&row['type']==='entity');});\\n    let dropEntities   = it.changes.filter(function(row){return (row.opt==='delete'&&row['type']==='entity');});\\n    let modifyEntities = it.changes.filter(function(row){return (row.opt==='update'&&row['type']==='entity');});\\n    \\n    function baseChangedDDL(beforeAfter){\\n        if(beforeAfter == null){\\n            return '';\\n        }\\n        let ret = [];\\n        let before = beforeAfter.before || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        let after = beforeAfter.after || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        if(before.defKey !== after.defKey){\\n            ret.push(`EXEC sp_rename '\u{24}{before.defKey}','\u{24}{after.defKey}'`);\\n        }\\n        let commentText = '';\\n        let commentChanged = false;\\n        if(before.defName !== after.defName){\\n            commentText = after.defName;\\n            commentChanged = true;\\n        }\\n        if(before.comment !== after.comment){\\n            commentChanged = true;\\n            if(commentText){\\n                commentText = (commentText+ ';'+after.comment)\\n            }else{\\n                commentText = after.comment\\n            }\\n        }\\n        if(commentChanged){\\n            let myText = `IF ((SELECT COUNT(*) FROM ::fn_listextendedproperty('MS_Description','SCHEMA', 'dbo','TABLE', '\u{24}{after.defKey}', NULL, NULL)) > 0)\\n            \\\\n\\\\tEXEC sp_updateextendedproperty 'MS_Description', '\u{24}{commentText}','SCHEMA', 'dbo','TABLE', '\u{24}{after.defKey}'\\n            \\\\nELSE\\n            \\\\n\\\\tEXEC sp_addextendedproperty 'MS_Description', '\u{24}{commentText}', 'SCHEMA', 'dbo','TABLE', '\u{24}{after.defKey}'\\n            `;\\n            ret.push(myText);\\n            /*ret.push('ALTER TABLE '+after.defKey+' COMMENT \\\\''+commentText+'\\\\'');*/\\n        }\\n        let baseText = '-- 基本信息:\\\\n';\\n        return baseText+ret.join(';\\\\n')+';';\\n    };\\n    \\n    function buildAddedDDL(entity){\\n        let ret = [];\\n        let fieldAdded = entity.data.fieldAdded||[];\\n        if(fieldAdded.length == 0){\\n            return '';\\n        }\\n        \\n        let firstDDL = `ALTER TABLE [dbo].[\u{24}{entity.data.baseInfo.defKey}]`;\\n        for (let field of fieldAdded) { \\n            let ddlItem = `ADD [\u{24}{field.defKey}] \u{24}{field.dbType}`;\\n            /*处理数据类型长度*/\\n            if(field.len>0){\\n                ddlItem += ('('+field.len);\\n                if(parseInt(field.scale)>0){\\n                    ddlItem += (','+field.scale);\\n                }\\n                ddlItem += ')';\\n            }\\n            let defaultValue = field.defaultValue;\\n            defaultValue = (defaultValue==null)?\\\"\\\":(\\\"\\\"+defaultValue);\\n            if(defaultValue.length>0){\\n                ddlItem += (' DEFAULT ' + defaultValue);\\n            }\\n            if(field.notNull){\\n                ddlItem += ' NOT NULL';\\n            }\\n            ret.push(`\u{24}{firstDDL} \u{24}{ddlItem}`);\\n            \\n            /*处理字段注释*/\\n            let fieldComments = [];\\n            if(field.defName != null &&field.defName.length>0){\\n                fieldComments.push(field.defName);\\n            }\\n            if(field.comment != null &&field.comment.length>0){\\n                fieldComments.push(field.comment);\\n            }\\n            let commentText = fieldComments.join(';');\\n            if(commentText != null && commentText.length > 0){\\n                let commentDDL = `EXEC sp_addextendedproperty 'MS_Description', N'\u{24}{commentText}','SCHEMA', N'dbo','TABLE', N'\u{24}{entity.data.baseInfo.defKey}','COLUMN', N'\u{24}{field.defKey}'`;\\n                ret.push(commentDDL);\\n            }\\n        }\\n        return '\\\\n'+ret.join(';\\\\n');\\n    };\\n    \\n    function buildRemovedDDL(entity){\\n        let ret = [];\\n        let fieldRemoved = entity.data.fieldRemoved||[];\\n        if(fieldRemoved.length == 0){\\n            return '';\\n        }\\n        \\n        let firstDDL = `ALTER TABLE [dbo].[\u{24}{entity.data.baseInfo.defKey}]`;\\n        for (let field of fieldRemoved) { \\n            ret.push(`\u{24}{firstDDL} DROP COLUMN [\u{24}{field.defKey}]`);\\n        }\\n        return '\\\\n'+ret.join(';\\\\n');\\n    };\\n    \\n    function buildModifiedDDL(entity){\\n        let ret = [];\\n        let fieldModified = entity.data.fieldModified||[];\\n        \\n        let firstDDL = `ALTER TABLE [dbo].[\u{24}{entity.data.baseInfo.defKey}]`;\\n        for (let field of fieldModified) { \\n            let changeDDL = '';\\n            let before = field.before || {};\\n            let after = field.after || {};\\n            if(before.defKey === after.defKey){\\n                changeDDL += (' ALTER COLUMN ['+after.defKey+']');\\n            }else{\\n                let renameText = `EXEC sp_rename '[dbo].[\u{24}{entity.data.baseInfo.defKey}].[\u{24}{before.defKey}]','\u{24}{after.defKey}','COLUMN';`;\\n                ret.push(renameText);\\n                continue;\\n            }\\n            changeDDL += (' '+after.dbType);\\n            if(after.len>0){\\n                changeDDL += ('('+after.len);\\n                if(parseInt(field.scale)>0){\\n                    changeDDL += (','+field.scale);\\n                }\\n                changeDDL += ')';\\n            }\\n            let defaultValue = after.defaultValue;\\n            defaultValue = (defaultValue==null)?\\\"\\\":(\\\"\\\"+defaultValue);\\n            if(defaultValue.length>0){\\n                changeDDL += (' DEFAULT ' + defaultValue);\\n            }\\n            \\n            if(after.notNull){\\n                changeDDL += ' NOT NULL';\\n            }\\n            ret.push(`\u{24}{firstDDL} \u{24}{changeDDL};`);\\n        }\\n        return ret;\\n    };\\n}}\\n{{? createEntities && createEntities.length > 0}}\\n/* --------------- 创建表 --------------- */\\n{{~ createEntities:entity}}\\n{{=it.func.createDDL(entity.data,entity['type'])}}\\n{{~}}\\n{{?}}\\n\\n\\n{{? dropEntities && dropEntities.length > 0}}\\n/* --------------- 删除表 --------------- */\\n{{~ dropEntities:entity}}\\n{{=it.func.dropDDL(entity.data,entity['type'])}}\\n{{~}}\\n{{?}}\\n\\n\\n{{? modifyEntities && modifyEntities.length > 0}}\\n{{~ modifyEntities:entity}}\\n/* --------------- 修改表 --------------- */\\n-- 修改表：{{=entity.data.baseInfo.defKey}}[{{=entity.data.baseInfo.defName}}]\\n{{=baseChangedDDL(entity.data.baseChanged)}}\\n{{? entity.data.fieldModified && entity.data.fieldModified.length > 0}}\\n-- 修改字段：\\n{{=buildModifiedDDL(entity).join('\\\\n')}}\\n{{?}}{{\\n/*索引是否修改过*/\\nlet indexChanged = entity.data.indexChanged;\\n}}\\n{{? indexChanged }}\\n{{=it.func.indexRebuildDDL(entity.data.baseInfo,entity.data.newIndexes,entity.data.fullFields,entity['type'])}}\\n{{?}}\\n\\n{{? entity.data.fieldAdded && entity.data.fieldAdded.length > 0}}\\n-- 添加字段：\\n{{=buildAddedDDL(entity)}};\\n{{?}}\\n\\n{{? entity.data.fieldRemoved && entity.data.fieldRemoved.length > 0}}\\n-- 删除字段：\\n{{=buildRemovedDDL(entity)}};\\n{{?}}\\n{{~}}\\n{{?}}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"applyFor\": \"DFBEC1DD-AA84-456E-BBF3-C95DD0DB2022\",\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"createTable\": \"DROP TABLE IF EXISTS {{=it.entity.defKey}};\\nCREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{?}}{{= field.notNull ? ' NOT NULL' : '' }}{{= field.autoIncrement ? ' AUTO_INCREMENT' : '' }}{{= field.defaultValue ? it.func.join(' DEFAULT ',field.defaultValue,' ') : '' }}{{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n);\\n\u{24}blankline\\n{{? it.entity.defKey || it.entity.defName}}COMMENT ON TABLE {{=it.entity.defKey}} IS '{{=it.func.join(it.entity.defName,it.entity.comment,';')}}';{{?}}\\n{{~it.entity.fields:field:index}}\\n{{? field.defName || field.comment}}COMMENT ON COLUMN {{=it.entity.defKey}}.{{=field.defKey}} IS '{{=it.func.join(field.defName,field.comment,';')}}';{{?}}\\n{{~}}\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\",\n" +
  "        \"deleteTable\": \"DROP TABLE IF EXISTS {{=it.entity.defKey}};\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"deleteIndex\": \"{{~ it.entity.indexes:index}}\\nDROP INDEX {{=index.defKey}} ;\\n{{~}}\",\n" +
  "        \"message\": \"{{\\n    let createEntities = it.changes.filter(function(row){return (row.opt==='add'&&row['type']==='entity');});\\n    let dropEntities   = it.changes.filter(function(row){return (row.opt==='delete'&&row['type']==='entity');});\\n    let modifyEntities = it.changes.filter(function(row){return (row.opt==='update'&&row['type']==='entity');});\\n    \\n    function baseChanged(beforeAfter){\\n        if(beforeAfter == null){\\n            return '';\\n        }\\n        let ret = [];\\n        let before = beforeAfter.before || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        let after = beforeAfter.after || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        if(before.defKey !== after.defKey){\\n            ret.push('代码:'+(before.defKey||'NULL')+'->'+(after.defKey||'NULL'));\\n        }\\n        if(before.defName !== after.defName){\\n            ret.push('显示名称:'+(before.defName||'NULL')+'->'+(after.defName||'NULL'));\\n        }\\n        if(before.comment !== after.comment){\\n            ret.push('说明:'+(before.comment||'NULL')+'->'+(after.comment||'NULL'));\\n        }\\n        if(ret.length>0){\\n            return '    基本信息:\\\\n\\\\t'+ret.join('\\\\n\\\\t');\\n        }\\n        return '';\\n    };\\n    \\n    function buildAddedDesc(entity){\\n        let ret = [];\\n        let fieldAdded = entity.data.fieldAdded||[];\\n        \\n        for (let field of fieldAdded) { \\n            let row = [];\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n    \\n    function buildRemovedDesc(entity){\\n        let ret = [];\\n        let fieldRemoved = entity.data.fieldRemoved||[];\\n        \\n        for (let field of fieldRemoved) { \\n            let row = [];\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n    \\n    function buildModifiedDesc(entity){\\n        let ret = [];\\n        let fieldModified = entity.data.fieldModified||[];\\n        \\n        for (let field1 of fieldModified) { \\n            let row = [];\\n            let field = field1.before;\\n            row.push(field.defKey+'['+field.defName+']');\\n            ret.push(row.join(\\\"\\\"))\\n        }\\n        return ret;\\n    };\\n}}\\n\\n\\n{{? createEntities && createEntities.length > 0}}\\n/* --------------- 创建表 --------------- */\\n{{~ createEntities:entity}}\\n{{=entity.data.defKey}}[{{=entity.data.defName}}]\\n{{~}}\\n{{?}}\\n\\n\\n{{? dropEntities && dropEntities.length > 0}}\\n/* --------------- 删除表 --------------- */\\n{{~ dropEntities:entity}}\\n{{=entity.data.defKey}}[{{=entity.data.defName}}]\\n{{~}}\\n{{?}}\\n\\n{{? modifyEntities && modifyEntities.length > 0}}\\n/* --------------- 修改表 --------------- */\\n{{~ modifyEntities:entity}}\\n{{=entity.data.baseInfo.defKey}}[{{=entity.data.baseInfo.defName}}]{{let changeText=baseChanged(entity.data.baseChanged);}}\\n{{=baseChanged(entity.data.baseChanged)}}\\n    {{? entity.data.fieldModified && entity.data.fieldModified.length > 0}}\\n    修改字段：\\n    {{='\\\\t'}}{{=buildModifiedDesc(entity).join('\\\\n\\\\t')}}{{?}}{{\\n        /*计算是否调整了属性*/\\n        let propAdded = entity.data.propAdded || [];\\n        let propRemoved = entity.data.propRemoved || [];\\n        let propModified = entity.data.propModified || [];\\n        let changed = propAdded.length>0 || propRemoved.length>0 || propModified.length>0;\\n        /*计算关联是否调整*/\\n        let refEntityAdd = entity.data.refEntityAdd || [];\\n        let refEntityRemoved = entity.data.refEntityRemoved || [];\\n        let relaArray = [];\\n        for (let rela of refEntityAdd) {\\n            relaArray.push('建立关联:'+rela.defKey+'['+rela.defName+']');\\n        }\\n        for (let rela of refEntityRemoved) {\\n            relaArray.push('解除关联:'+rela.defKey+'['+rela.defName+']');\\n        }\\n        /*索引是否修改过*/\\n        let indexChanged = entity.data.indexChanged;\\n    }}{{=indexChanged?'\\\\n\\\\t更改了索引':''}}{{=changed?'\\\\n\\\\t更改了属性':''}}{{=relaArray.length>0?('\\\\n\\\\t'+relaArray.join('\\\\n\\\\t')):''}}\\n{{? entity.data.fieldAdded && entity.data.fieldAdded.length > 0}}\\n    添加字段：\\n{{='\\\\t'}}{{=buildAddedDesc(entity).join('\\\\n\\\\t')}}\\n{{?}}{{? entity.data.fieldRemoved && entity.data.fieldRemoved.length > 0}}\\n    删除字段：\\n{{='\\\\t'}}{{=buildRemovedDesc(entity).join('\\\\n\\\\t')}}\\n{{?}}\\n{{~}}\\n{{?}}\",\n" +
  "        \"update\": \"{{\\n    let createEntities = it.changes.filter(function(row){return (row.opt==='add'&&row['type']==='entity');});\\n    let dropEntities   = it.changes.filter(function(row){return (row.opt==='delete'&&row['type']==='entity');});\\n    let modifyEntities = it.changes.filter(function(row){return (row.opt==='update'&&row['type']==='entity');});\\n    \\n    function baseChangedDDL(beforeAfter){\\n        if(beforeAfter == null){\\n            return '';\\n        }\\n        let ret = [];\\n        let before = beforeAfter.before || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        let after = beforeAfter.after || {\\\"defKey\\\":\\\"\\\",\\\"defName\\\":\\\"\\\",\\\"comment\\\":\\\"\\\"};\\n        if(before.defKey !== after.defKey){\\n            ret.push(`ALTER TABLE \u{24}{before.defKey} RENAME TO \u{24}{after.defKey}`);\\n        }\\n        let commentText = '';\\n        let commentChanged = false;\\n        if(before.defName !== after.defName){\\n            commentText = after.defName;\\n            commentChanged = true;\\n        }\\n        if(before.comment !== after.comment){\\n            commentChanged = true;\\n            if(commentText){\\n                commentText = (commentText+ ';'+after.comment)\\n            }else{\\n                commentText = after.comment\\n            }\\n        }\\n        if(commentChanged){\\n            let myText = `COMMENT ON TABLE \u{24}{after.defKey} IS '\u{24}{commentText}'`;\\n            ret.push(myText);\\n        }\\n        let baseText = '-- 基本信息:\\\\n';\\n        return baseText+ret.join(';\\\\n')+';';\\n    };\\n    \\n    function buildAddedDDL(entity){\\n        let ret = [];\\n        let fieldAdded = entity.data.fieldAdded||[];\\n        if(fieldAdded.length == 0){\\n            return '';\\n        }\\n        \\n        let firstDDL = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey}`;\\n        for (let field of fieldAdded) { \\n            let ddlItem = `ADD COLUMN \u{24}{field.defKey} \u{24}{field.dbType}`;\\n            /*处理数据类型长度*/\\n            if(field.len>0){\\n                ddlItem += ('('+field.len);\\n                if(parseInt(field.scale)>0){\\n                    ddlItem += (','+field.scale);\\n                }\\n                ddlItem += ')';\\n            }\\n            if(field.notNull){\\n                ddlItem += ' NOT NULL';\\n            }            \\n            let defaultValue = field.defaultValue;\\n            defaultValue = (defaultValue==null)?\\\"\\\":(\\\"\\\"+defaultValue);\\n            if(defaultValue.length>0){\\n                ddlItem += (' DEFAULT ' + defaultValue);\\n            }\\n\\n            ret.push(`\u{24}{firstDDL} \u{24}{ddlItem}`);\\n            \\n            /*处理字段注释*/\\n            let fieldComments = [];\\n            if(field.defName != null &&field.defName.length>0){\\n                fieldComments.push(field.defName);\\n            }\\n            if(field.comment != null &&field.comment.length>0){\\n                fieldComments.push(field.comment);\\n            }\\n            let commentText = fieldComments.join(';');\\n            if(commentText != null && commentText.length > 0){\\n                let commentDDL = `COMMENT ON COLUMN \u{24}{entity.data.baseInfo.defKey}.\u{24}{field.defKey} IS '\u{24}{commentText}'`;\\n                 ret.push(commentDDL);\\n            }\\n        }\\n        return '\\\\n'+ret.join(';\\\\n');\\n    };\\n    \\n    function buildRemovedDDL(entity){\\n        let ret = [];\\n        let fieldRemoved = entity.data.fieldRemoved||[];\\n        if(fieldRemoved.length == 0){\\n            return '';\\n        }\\n        \\n        let firstDDL = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey}`;\\n        for (let field of fieldRemoved) { \\n            ret.push(`\u{24}{firstDDL} DROP COLUMN \u{24}{field.defKey}`);\\n        }\\n        return '\\\\n'+ret.join(';\\\\n');\\n    };\\n    \\n    function buildModifiedDDL(entity){\\n        let ret = [];\\n        let fieldModified = entity.data.fieldModified||[];\\n        \\n        let firstDDL = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey}`;\\n        for (let field of fieldModified) { \\n            let before = field.before || {};\\n            let after = field.after || {};\\n            if(before.defKey !== after.defKey){\\n                let renameText = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey} RENAME COLUMN \u{24}{before.defKey} TO \u{24}{after.defKey};`;\\n                ret.push(renameText);\\n            }\\n            /*如果没有变化，则不生成变更语句*/\\n            if(before.dbType === after.dbType \\n            && before['len'] === after['len'] \\n            && before.scale === after.scale\\n            && before.primaryKey === after.primaryKey\\n            && before.notNull === after.notNull\\n            && before.autoIncrement === after.autoIncrement\\n            && before.defaultValue === after.defaultValue){\\n                continue;\\n            }\\n            if(before.dbType !== after.dbType || before.len !== after.len || before.scale !== after.scale){\\n                let dbTypeDDL = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey} ALTER COLUMN \u{24}{after.defKey} TYPE \u{24}{before.dbType}`;\\n                if(after.len>0){\\n                    dbTypeDDL += ('('+after.len);\\n                    if(parseInt(after.scale)>0){\\n                        dbTypeDDL += (','+after.scale);\\n                    }\\n                    dbTypeDDL += ')';\\n                }\\n                ret.push(dbTypeDDL+';');\\n            }\\n            \\n            if(before.defaultValue !== after.defaultValue){\\n                let defaultDDL = '';\\n                let defaultValue = after.defaultValue;\\n                defaultValue = (defaultValue==null)?\\\"NULL\\\":(\\\"\\\"+defaultValue);\\n                if(defaultValue.length>0){\\n                    defaultDDL += ('SET DEFAULT ' + defaultValue);\\n                }\\n                let defaultTpl = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey} ALTER COLUMN \u{24}{defaultDDL};`;\\n                ret.push(defaultTpl);\\n            }\\n            \\n            if(before.notNull !== after.notNull){\\n                let notNullDDL= 'SET NULL';\\n                if(after.notNull){\\n                    let notNullDDL= 'SET NOT NULL';\\n                }\\n                let notNullTpl = `ALTER TABLE \u{24}{entity.data.baseInfo.defKey} ALTER COLUMN \u{24}{notNullDDL};`;\\n                ret.push(notNullTpl);\\n            }\\n        }\\n        return ret;\\n    };\\n}}\\n{{? createEntities && createEntities.length > 0}}\\n/* --------------- 创建表 --------------- */\\n{{~ createEntities:entity}}\\n{{=it.func.createDDL(entity.data,entity['type'])}}\\n{{~}}\\n{{?}}\\n\\n\\n{{? dropEntities && dropEntities.length > 0}}\\n/* --------------- 删除表 --------------- */\\n{{~ dropEntities:entity}}\\n{{=it.func.dropDDL(entity.data,entity['type'])}}\\n{{~}}\\n{{?}}\\n\\n\\n{{? modifyEntities && modifyEntities.length > 0}}\\n{{~ modifyEntities:entity}}\\n/* --------------- 修改表 --------------- */\\n-- 修改表：{{=entity.data.baseInfo.defKey}}[{{=entity.data.baseInfo.defName}}]\\n{{=baseChangedDDL(entity.data.baseChanged)}}\\n{{? entity.data.fieldModified && entity.data.fieldModified.length > 0}}\\n-- 修改字段：\\n{{=buildModifiedDDL(entity).join('\\\\n')}}\\n{{?}}{{\\n/*索引是否修改过*/\\nlet indexChanged = entity.data.indexChanged;\\n}}\\n{{? indexChanged }}\\n-- 索引重建\\n{{=it.func.indexRebuildDDL(entity.data.baseInfo,entity.data.newIndexes,entity.data.fullFields,entity['type'])}}\\n{{?}}\\n\\n{{? entity.data.fieldAdded && entity.data.fieldAdded.length > 0}}\\n-- 添加字段：\\n{{=buildAddedDDL(entity)}};\\n{{?}}\\n\\n{{? entity.data.fieldRemoved && entity.data.fieldRemoved.length > 0}}\\n-- 删除字段：\\n{{=buildRemovedDDL(entity)}};\\n{{?}}\\n{{~}}\\n{{?}}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"applyFor\": \"89504F5D-94BF-4C9E-8B2E-44F37305FED5\",\n" +
  "        \"createTable\": \"CREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{?}}{{= field.notNull ? ' NOT NULL' : '' }}{{= field.autoIncrement ? '' : '' }}{{= field.defaultValue ? it.func.join(' DEFAULT ',field.defaultValue,' ') : '' }}{{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n);\\n\u{24}blankline\\n{{? it.entity.defKey || it.entity.defName}}COMMENT ON TABLE {{=it.entity.defKey}} IS '{{=it.func.join(it.entity.defName,it.entity.comment,';')}}';{{?}}\\n{{~it.entity.fields:field:index}}\\n{{? field.defName || field.comment}}COMMENT ON COLUMN {{=it.entity.defKey}}.{{=field.defKey}} IS '{{=it.func.join(field.defName,field.comment,';')}}';{{?}}\\n{{~}}\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"applyFor\": \"0BBCABA5-B8E4-41B0-B8E4-8F5EA6029307\",\n" +
  "        \"createTable\": \"CREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{?}}{{= field.notNull ? ' NOT NULL' : '' }}{{= field.autoIncrement ? '' : '' }}{{= field.defaultValue ? it.func.join(' DEFAULT ','('+field.defaultValue+')',' ') : '' }}{{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n);\\n\u{24}blankline\\n{{? it.entity.defKey || it.entity.defName}}COMMENT ON TABLE {{=it.entity.defKey}} IS '{{=it.func.join(it.entity.defName,it.entity.comment,';')}}';{{?}}\\n{{~it.entity.fields:field:index}}\\n{{? field.defName || field.comment}}COMMENT ON COLUMN {{=it.entity.defKey}}.{{=field.defKey}} IS '{{=it.func.join(field.defName,field.comment,';')}}';{{?}}\\n{{~}}\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"applyFor\": \"592C7013-143D-4E7B-AF64-0D7BF1E28230\",\n" +
  "        \"createTable\": \"DROP TABLE IF EXISTS {{=it.entity.defKey}};\\nCREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{?}}{{= field.notNull ? ' NOT NULL' : '' }}{{= field.autoIncrement ? ' AUTO_INCREMENT' : '' }}{{= field.defaultValue ? it.func.join(' DEFAULT ',field.defaultValue,' ') : '' }}{{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n);\\n\u{24}blankline\\n{{? it.entity.defKey || it.entity.defName}}COMMENT ON TABLE {{=it.entity.defKey}} IS '{{=it.func.join(it.entity.defName,it.entity.comment,';')}}';{{?}}\\n{{~it.entity.fields:field:index}}\\n{{? field.defName || field.comment}}COMMENT ON COLUMN {{=it.entity.defKey}}.{{=field.defKey}} IS '{{=it.func.join(field.defName,field.comment,';')}}';{{?}}\\n{{~}}\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"applyFor\": \"77BD85E5-9D0D-4096-8427-CBA306FC9C6A\",\n" +
  "        \"createTable\": \"DROP TABLE IF EXISTS {{=it.entity.defKey}};\\nCREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{= field.defaultValue ? it.func.join(' DEFAULT ',field.defaultValue,' ') : '' }}{{?}}{{= field.notNull ? ' NOT NULL' : '' }}{{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n);\\n\u{24}blankline\\n{{? it.entity.defKey || it.entity.defName}}COMMENT ON TABLE {{=it.entity.defKey}} IS '{{=it.func.join(it.entity.defName,it.entity.comment,';')}}';{{?}}\\n{{~it.entity.fields:field:index}}\\n{{? field.defName || field.comment}}COMMENT ON COLUMN {{=it.entity.defKey}}.{{=field.defKey}} IS '{{=it.func.join(field.defName,field.comment,';')}}';{{?}}\\n{{~}}\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"applyFor\": \"11D1FB71-A587-4217-89BA-611B8A1F83E0\",\n" +
  "        \"createTable\": \"DROP TABLE IF EXISTS {{=it.entity.defKey}};\\nCREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}} {{= field.notNull ? 'NOT NULL' : '' }} {{= field.autoIncrement ? 'AUTO_INCREMENT' : '' }} {{= field.defaultValue ? it.func.join('DEFAULT',field.defaultValue,' ') : '' }} COMMENT '{{=it.func.join(field.defName,field.comment,';')}}' {{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n)  COMMENT = '{{=it.func.join(it.entity.defName,it.entity.comment,';') }}';\\n\u{24}blankline\\n\",\n" +
  "        \"createIndex\": \"\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"applyFor\": \"B363BE0B-F852-49B8-9B2E-F6D2174DEAC1\",\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"createTable\": \"DROP TABLE IF EXISTS {{=it.entity.defKey}};\\nCREATE TABLE {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n{{~it.entity.fields:field:index}}\\n    {{? field.primaryKey }}{{ pkList.push(field.defKey) }}{{?}}\\n    {{=field.defKey}} {{=field.type}}{{?field.len>0}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{?}}{{=')'}}{{?}} {{= field.notNull ? 'NOT NULL' : '' }} {{= field.autoIncrement ? 'AUTOINCREMENT' : '' }} {{= field.defaultValue ? it.func.join('DEFAULT',field.defaultValue,' ') : '' }}{{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }} --{{=it.func.join(field.defName,field.comment,';')}}\\n{{~}}\\n{{? pkList.length >0 }}\\n    PRIMARY KEY ({{~pkList:pkName:i}}{{= pkName }}{{= i<pkList.length-1 ? ',' : '' }}{{~}})\\n{{?}}\\n)  ; --{{=it.func.join(it.entity.defName,it.entity.comment,';') }}\\n\u{24}blankline\\n\",\n" +
  "        \"createIndex\": \"{{~ it.entity.indexes:index}}\\nCREATE {{? index.unique}}UNIQUE {{?}}INDEX {{=index.defKey}} ON {{=it.entity.defKey}}({{ fieldsKeys = index.fields.map(function(field){return field.fieldDefKey}) ; }}{{=it.func.join(...fieldsKeys,',')}});\\n{{~}}\",\n" +
  "        \"createView\": \"CREATE VIEW {{=it.view.defKey}} AS\\nSELECT \\n{{~it.view.fields:field:index}}\\n    {{=field.refEntity}}.{{=field.refEntityField}} AS {{=field.defKey}}{{= index < it.view.fields.length-1 ? ',' : ''}}\\n{{~}}\\nFROM {{~it.view.refEntities:refEntity:index}}{{=refEntity}}{{= index < it.view.refEntities.length-1 ? ',' : ''}}{{~}};\\n\u{24}blankline\\n\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"applyFor\": \"dictSQLTemplate\",\n" +
  "        \"content\": \"/* 插入字典总表[{{=it.dict.defKey}}-{{=it.dict.defName}}] */\\nINSERT INTO SYS_DICT(KEY_,LABEL,INTRO,REVISION) VALUES('{{=it.dict.defKey}}','{{=it.dict.defName}}','{{=it.dict.intro}}',1);\\n/* 插入字典明细表 */\\n{{~it.dict.items:item:index}}\\nINSERT INTO SYS_DICT_ITEM(DICT_KEY,KEY_,LABEL,SORT_,INTRO,REVISION) VALUES('{{=it.dict.defKey}}','{{=item.defKey}}','{{=item.defName}}','{{=item.sort}}','{{=item.intro}}',1);\\n{{~}}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"applyFor\": \"81CCA482-3F4D-4EAC-8CF9-F5E7BC098AD2\",\n" +
  "        \"type\": \"dbDDL\",\n" +
  "        \"createTable\": \"/**字段名,关键字等全部用的小写*/\\ndrop table if exists {{=it.entity.defKey}};\\n/**补充上库名,external关键字根据建表规范看是否添加*/\\ncreate [external] table if not exists {{=it.entity.defKey}}(\\n{{ pkList = [] ; }}\\n/**这里把varchar,char,text,date,datetime字段全部映射为string类型.tinyint unsigned,bit,Integer,tinyint,smallint,mediumint映射为int类型,int unsigned映射为bigint.其它自定义映射规则根据自己情况修改*/\\n/**当长度>0只有为decimal类型或double类型时才保留长度和小数的位数*/\\n{{~it.entity.fields:field:index}}\\n    {{=it.func.lowerCase(field.defKey)}} {{=it.func.lowerCase(field.dbType)=='varchar'||it.func.lowerCase(field.dbType)=='char'||it.func.lowerCase(field.dbType)=='text'||it.func.lowerCase(field.dbType)=='date'||it.func.lowerCase(field.dbType)=='datetime' ? 'string':it.func.lowerCase(field.dbType)=='tinyint unsigned'||it.func.lowerCase(field.dbType)=='bit'||it.func.lowerCase(field.dbType)=='integer'||it.func.lowerCase(field.dbType)=='tinyint'||it.func.lowerCase(field.dbType)=='smallint'||it.func.lowerCase(field.dbType)=='mediumint' ? 'int':it.func.lowerCase(field.dbType)=='int unsigned' ? 'bigint':it.func.lowerCase(field.dbType)}}{{?field.len>0&&(it.func.lowerCase(field.dbType)=='decimal'||it.func.lowerCase(field.dbType)=='double')}}{{='('}}{{=field.len}}{{?field.scale>0}}{{=','}}{{=field.scale}}{{=')'}}{{?}}{{?}} comment '{{=it.func.join(field.defName,field.comment,'')}}' {{= index < it.entity.fields.length-1 ? ',' : ( pkList.length>0 ? ',' :'' ) }}\\n{{~}}\\n{{? pkList.length >0 }}\\n{{?}}\\n)\\n{{\\n    let partitionedBy = it.entity.properties['partitioned by'];\\n    partitionedBy = partitionedBy?partitionedBy:'请在扩展属性中配置[partitioned by]属性';\\n}}\\ncomment '{{=it.func.join(it.entity.defName,';') }}'\\n/**是否分区表,分区字段名和字段注释自定义*/\\n[partitioned by {{=partitionedBy}}]\\n/**文件存储格式自定义*/\\n[stored as orc]\\n/**hdfs上的地址自定义*/\\n[location xxx]\\n;\",\n" +
  "        \"createView\": \"\",\n" +
  "        \"deleteTable\": \"\",\n" +
  "        \"createIndex\": \"\",\n" +
  "        \"deleteIndex\": \"\",\n" +
  "        \"message\": \"\",\n" +
  "        \"update\": \"\"\n" +
  "      }\n" +
  "    ],\n" +
  "    \"generatorDoc\": {\n" +
  "      \"docTemplate\": \"\"\n" +
  "    },\n" +
  "    \"relationFieldSize\": \"15\",\n" +
  "    \"uiHint\": [\n" +
  "      {\n" +
  "        \"defKey\": \"Input\",\n" +
  "        \"defName\": \"普通输入框\",\n" +
  "        \"id\": \"642D2E0A-8846-4549-BE56-8C0473F26EDE\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"Select\",\n" +
  "        \"defName\": \"下拉输入框\",\n" +
  "        \"id\": \"FB111359-2B73-4443-926C-08A98E446448\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"CheckBox\",\n" +
  "        \"defName\": \"复选框\",\n" +
  "        \"id\": \"0CB8A6C9-1115-4FC0-B51E-5C028065082F\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"RadioBox\",\n" +
  "        \"defName\": \"单选框\",\n" +
  "        \"id\": \"5C04987A-260F-4B7C-A5D5-22A181AAE9CA\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"Double\",\n" +
  "        \"defName\": \"小数输入\",\n" +
  "        \"id\": \"8D5BAFE4-E15C-4707-A047-8EE59C58E70F\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"Integer\",\n" +
  "        \"defName\": \"整数输入\",\n" +
  "        \"id\": \"9999AF2A-A44E-415C-A2DC-D7C613BD0073\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"Money\",\n" +
  "        \"defName\": \"金额输入\",\n" +
  "        \"id\": \"2B0C3D0C-7BAF-4B36-81AD-9362B5E5DC2E\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"Date\",\n" +
  "        \"defName\": \"日期输入\",\n" +
  "        \"id\": \"E4D94E14-F695-487F-AFC2-4D888009B7DA\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"DataYearMonth\",\n" +
  "        \"defName\": \"年月输入\",\n" +
  "        \"id\": \"936927E3-DD2D-4096-87FD-074CDE278D59\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"Text\",\n" +
  "        \"defName\": \"长文本输入\",\n" +
  "        \"id\": \"D89DD4F1-ADAC-4469-BF8D-B3FF41AE7963\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"RichText\",\n" +
  "        \"defName\": \"富文本输入\",\n" +
  "        \"id\": \"C134EB1F-4CFF-49E0-882F-2C6FB275CB20\"\n" +
  "      }\n" +
  "    ],\n" +
  "    \"headers\": [\n" +
  "      {\n" +
  "        \"refKey\": \"defKey\",\n" +
  "        \"hideInGraph\": false\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"defName\",\n" +
  "        \"hideInGraph\": false\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"primaryKey\",\n" +
  "        \"hideInGraph\": false\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"notNull\",\n" +
  "        \"hideInGraph\": true\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"autoIncrement\",\n" +
  "        \"hideInGraph\": true\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"domain\",\n" +
  "        \"hideInGraph\": true\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"type\",\n" +
  "        \"hideInGraph\": false\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"len\",\n" +
  "        \"hideInGraph\": false\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"scale\",\n" +
  "        \"hideInGraph\": false\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"comment\",\n" +
  "        \"hideInGraph\": true\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"refDict\",\n" +
  "        \"hideInGraph\": true\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"defaultValue\",\n" +
  "        \"hideInGraph\": true\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"isStandard\",\n" +
  "        \"hideInGraph\": false\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"uiHint\",\n" +
  "        \"hideInGraph\": true\n" +
  "      },\n" +
  "      {\n" +
  "        \"refKey\": \"extProps\",\n" +
  "        \"hideInGraph\": true\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  \"entities\": [\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_COLLEGE\",\n" +
  "      \"defName\": \"学院\",\n" +
  "      \"comment\": \"\",\n" +
  "      \"properties\": {\n" +
  "        \"partitionBy\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"COLLEGE_NAME\",\n" +
  "          \"defName\": \"学院名称\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"04BE6748-E056-428D-BFA8-B04F4CE843B3\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"COLLEGE_ID\",\n" +
  "          \"defName\": \"学院ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"9651B83A-2208-4F1E-A870-C3C4E1FAF103\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"SHORT_NAME\",\n" +
  "          \"defName\": \"学院简称\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"41E142D0-1539-4E99-83D7-41672E03BFEE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"INTRO\",\n" +
  "          \"defName\": \"学院介绍\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"900\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"3E948CEC-3070-472C-AF92-F3CA11EC9D15\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"53B857E0-25ED-4666-8437-FD8C68748C85\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"PROFESSION_NUMBER\",\n" +
  "          \"defName\": \"专业个数\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"BDDAC28C-5DF2-4551-9FEA-D956D7C510EA\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_NUMBER\",\n" +
  "          \"defName\": \"学生人数\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"9993DFC9-B6DD-4A15-9DA5-EE7DEE011A4D\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"PRESIDENT\",\n" +
  "          \"defName\": \"院长\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"CC08D659-F79E-4A52-B274-5E07B7533A72\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"8EB6E9A5-6DA4-44DC-8519-E100B189651E\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"913C460B-E48B-4563-886B-C0CC71E5A54B\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3D37BF7C-E283-47DA-870E-002AB6DB6704\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"2B8ED950-CDCE-4323-BD61-CBE0173AE679\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"43FD5A95-5EE1-4316-B708-AC61B32FE9AE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"1868F7F4-8F4D-403D-ABA0-60D89BE37066\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"id\": \"26B8D13E-BE37-4E20-8496-13A586E84581\",\n" +
  "      \"indexes\": [],\n" +
  "      \"env\": {\n" +
  "        \"base\": {\n" +
  "          \"codeRoot\": \"SimsCollege\",\n" +
  "          \"nameSpace\": \"my.test\"\n" +
  "        },\n" +
  "        \"template\": {\n" +
  "          \"JAVA\": {}\n" +
  "        },\n" +
  "        \"custom\": {}\n" +
  "      }\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_MAJOR\",\n" +
  "      \"defName\": \"专业\",\n" +
  "      \"comment\": \"\",\n" +
  "      \"properties\": {\n" +
  "        \"partitionBy\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"code\": \"name\",\n" +
  "          \"value\": \"字段代码\",\n" +
  "          \"newCode\": \"defKey\",\n" +
  "          \"com\": \"Input\",\n" +
  "          \"relationNoShow\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"code\": \"chnname\",\n" +
  "          \"value\": \"显示名称\",\n" +
  "          \"newCode\": \"defName\",\n" +
  "          \"com\": \"Input\",\n" +
  "          \"relationNoShow\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"code\": \"pk\",\n" +
  "          \"value\": \"主键\",\n" +
  "          \"newCode\": \"primaryKey\",\n" +
  "          \"com\": \"Checkbox\",\n" +
  "          \"relationNoShow\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"code\": \"notNull\",\n" +
  "          \"value\": \"不为空\",\n" +
  "          \"newCode\": \"notNull\",\n" +
  "          \"com\": \"Checkbox\",\n" +
  "          \"relationNoShow\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"code\": \"autoIncrement\",\n" +
  "          \"value\": \"自增\",\n" +
  "          \"newCode\": \"autoIncrement\",\n" +
  "          \"com\": \"Checkbox\",\n" +
  "          \"relationNoShow\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"code\": \"type\",\n" +
  "          \"value\": \"数据域\",\n" +
  "          \"newCode\": \"domain\",\n" +
  "          \"com\": \"Select\",\n" +
  "          \"relationNoShow\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"code\": \"dataType\",\n" +
  "          \"value\": \"数据类型\",\n" +
  "          \"newCode\": \"type\",\n" +
  "          \"com\": \"Text\",\n" +
  "          \"relationNoShow\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"code\": \"len\",\n" +
  "          \"value\": \"长度\",\n" +
  "          \"newCode\": \"len\",\n" +
  "          \"com\": \"Input\",\n" +
  "          \"relationNoShow\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"code\": \"scale\",\n" +
  "          \"value\": \"小数位数\",\n" +
  "          \"newCode\": \"scale\",\n" +
  "          \"com\": \"Input\",\n" +
  "          \"relationNoShow\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"code\": \"remark\",\n" +
  "          \"value\": \"说明\",\n" +
  "          \"newCode\": \"remark\",\n" +
  "          \"com\": \"Input\",\n" +
  "          \"relationNoShow\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"code\": \"refDict\",\n" +
  "          \"value\": \"数据字典\",\n" +
  "          \"newCode\": \"refDict\",\n" +
  "          \"com\": \"SearchSelect\",\n" +
  "          \"relationNoShow\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"code\": \"defaultValue\",\n" +
  "          \"value\": \"默认值\",\n" +
  "          \"newCode\": \"defaultValue\",\n" +
  "          \"com\": \"Input\",\n" +
  "          \"relationNoShow\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"MAJOR_ID\",\n" +
  "          \"defName\": \"专业ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"8707AEB9-3EC5-4EEA-9E14-99BAF28B46B4\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MAJOR_NAME\",\n" +
  "          \"defName\": \"专业名称\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3577A78C-D13B-416D-8026-E2CED2929199\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"SHORT_NAME\",\n" +
  "          \"defName\": \"专业简称\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"C2157568-FF44-4BE8-A231-5B98E50DFCEE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ESTAB_DATE\",\n" +
  "          \"defName\": \"开设日期\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"52DCCDBE-1220-4AF6-A7B6-F7CCE61114CB\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"INTRO\",\n" +
  "          \"defName\": \"专业介绍\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"900\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"3E948CEC-3070-472C-AF92-F3CA11EC9D15\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"61C9D879-BD45-408A-BAEC-577E220D67A2\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TUITION_FEE\",\n" +
  "          \"defName\": \"学费\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 24,\n" +
  "          \"scale\": 8,\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"C3B1681B-99F9-4818-9E80-DE1652A51D85\",\n" +
  "          \"type\": \"DECIMAL\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"5B5A5E16-AC5E-4184-B561-AEF2D381C898\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"2618820B-865E-4C80-BFEA-50AD5FB1D5D6\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"E3CDC9C7-9DDD-46C4-A617-D253C745E5C7\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"9BFE70DA-2B5E-4443-A792-CD9F7B200D35\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"660F4ED1-87F4-4C4A-BEA9-E744A2C0CA51\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"96E1502E-EA6D-4D86-8782-92D6AC604CA9\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3B7186B6-989F-4C9F-B8ED-F36D20713363\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"id\": \"C2F51B91-7C24-4CB4-8406-706F4851EB0B\",\n" +
  "      \"indexes\": []\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_CLASS\",\n" +
  "      \"defName\": \"班级\",\n" +
  "      \"comment\": \"\",\n" +
  "      \"properties\": {\n" +
  "        \"partitionBy\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"COLLEGE_ID\",\n" +
  "          \"defName\": \"所在学院\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D793F097-1364-49FD-B02C-D4EBBA5A055A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MAJOR_ID\",\n" +
  "          \"defName\": \"所属专业ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"63130D1B-63C8-491C-B36D-5603A30BFB37\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CLASS_ID\",\n" +
  "          \"defName\": \"班级ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"6D6BC6AA-8114-4B91-8A2C-4B5FEACEB347\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CLASS_NAME\",\n" +
  "          \"defName\": \"班级名称\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"782EC244-02B2-4661-BC21-615F7A468BA8\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_NUMBER\",\n" +
  "          \"defName\": \"班级人数\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"85A3FDFD-6131-42F4-A85E-4509E2F81458\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ADVISER\",\n" +
  "          \"defName\": \"辅导员\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"6BB204C7-1363-4EB4-94B3-555F47C28754\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ESTAB_DATE\",\n" +
  "          \"defName\": \"成立时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"54763240-9F13-4490-99D7-CCC0F86A110E\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"YEAR_NUMBER\",\n" +
  "          \"defName\": \"学习年数\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"118E8C4B-0630-4DCD-96C3-186D0AC6FC66\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"9484FAE7-B93C-451B-859B-F7563E218A92\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"45833E99-76D8-483A-B303-DC4C1699DCAE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"71FAA0D7-FC33-4FE7-A8A2-E9C4BBDB7EDD\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"18F2D7E1-428D-4138-9990-D7FDF7D34D34\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"B6DA6C8A-2FF6-4759-B610-D5374035FEBE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"1DAB3A13-B7D2-46AD-8DE1-89DA5ADDB3DE\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"id\": \"C698249E-307D-4087-9EC4-3BABCFC00660\",\n" +
  "      \"indexes\": []\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_STUDENT\",\n" +
  "      \"defName\": \"学生\",\n" +
  "      \"comment\": \"\",\n" +
  "      \"properties\": {\n" +
  "        \"partitioned by\": \"(pt_d string)\",\n" +
  "        \"row format delimited\": \"\",\n" +
  "        \"fields terminated by\": \"','\",\n" +
  "        \"collection items terminated by\": \"'-'\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"COLLEGE_ID\",\n" +
  "          \"defName\": \"所在学院ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"84ADFE5C-3750-4E38-AC46-7AD11E869B41\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CLASS_ID\",\n" +
  "          \"defName\": \"所在班级ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"1BCE9672-14BA-4B2B-B8C6-222CC6CF0F61\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_ID\",\n" +
  "          \"defName\": \"学生ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"5FAE5CA5-B7A6-40C3-878D-1BB3D4A45B5C\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_NAME\",\n" +
  "          \"defName\": \"学生姓名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"51D4FD5A-9EFB-4318-A5D6-6317D630D043\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ENG_NAME\",\n" +
  "          \"defName\": \"英文名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"6A9A2D74-E294-497E-8A0F-0DF671A7F4EE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ID_CARD_NO\",\n" +
  "          \"defName\": \"身份证号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"47AEF665-86ED-40A2-88DB-79BF561CCE32\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MOBILE_PHONE\",\n" +
  "          \"defName\": \"手机号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"8D412D1B-5BE4-4031-8293-EE7EA4E65BCE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"GENDER\",\n" +
  "          \"defName\": \"性别\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"'M'\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"BF9E20E0-80D3-486D-BD58-5FADCF3E4A1D\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"C1960E6F-08D3-4773-BF97-57AB8D86FD5C\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MONTHLY_SALARY\",\n" +
  "          \"defName\": \"月薪\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 24,\n" +
  "          \"scale\": 6,\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"C3B1681B-99F9-4818-9E80-DE1652A51D85\",\n" +
  "          \"type\": \"DECIMAL\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"7D073DAB-3675-40A5-BDA5-E6D6F0B75CA7\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"BIRTH\",\n" +
  "          \"defName\": \"出生日期\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"F705D168-2A65-4C82-8135-DDC85032F855\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"AVATAR\",\n" +
  "          \"defName\": \"头像\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"F5F7AACF-2046-4879-9095-098FD2020E9A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"HEIGHT\",\n" +
  "          \"defName\": \"身高\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"050036B4-0F46-4E58-9375-805208E87A71\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"WEIGHT\",\n" +
  "          \"defName\": \"体重\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"AB6E2104-5A5C-4B24-8C27-BF9082C87004\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"NATION\",\n" +
  "          \"defName\": \"名族\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"'01'\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"115EDEFC-0323-410E-81AB-CCAB8879837A\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"60841340-4D1A-4366-B8CC-CCE3B009DD87\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"POLITICAL\",\n" +
  "          \"defName\": \"政治面貌\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"06EED564-BBA9-4747-8D73-AF809A330CB8\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"BD431E79-93A8-4FB7-83D4-046DA0A54F76\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MARITAL\",\n" +
  "          \"defName\": \"婚姻状况\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"'UNMARRIED'\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"EA1587B7-3954-437A-BFE0-FCB0453BCABA\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"1BE185DC-216C-4264-A594-9FC766DD8F82\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"DOMICILE_PLACE_PROVINCE\",\n" +
  "          \"defName\": \"籍贯（省）\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"59F27EDC-6256-4778-9F80-17027C3FA2CA\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"DOMICILE_PLACE_CITY\",\n" +
  "          \"defName\": \"籍贯（市）\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"2D97524F-666A-4E6D-89B5-44598FEDE0FF\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"DOMICILE_PLACE_ADDRESS\",\n" +
  "          \"defName\": \"户籍地址\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"AB597B75-9A96-4A23-ACB5-44ACF237AFA0\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"HOBBY\",\n" +
  "          \"defName\": \"爱好\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"8D847450-A7A0-4DA4-AF6D-0890CF77C4A6\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"INTRO\",\n" +
  "          \"defName\": \"简要介绍\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"900\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"3E948CEC-3070-472C-AF92-F3CA11EC9D15\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"1BFC4737-B5E1-4FD2-8388-C027B604EEC7\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"PRESENT_ADDRESS\",\n" +
  "          \"defName\": \"居住地址\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"DDD1F108-23F0-4754-805E-E01F0129DFFF\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"EMAIL\",\n" +
  "          \"defName\": \"电子邮件\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"40AFC519-70CE-4477-A1AD-0A44A3A591C5\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ENTRY_DATE\",\n" +
  "          \"defName\": \"入学日期\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"35AD45EE-6BCF-4D86-8EDB-F49037D746CA\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STATUS\",\n" +
  "          \"defName\": \"状态\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"'Normal'\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"4642BC5F-02EE-4E17-A60C-CF22F86A0282\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"82343970-31F4-4457-A2F8-876B058FED17\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"8BB51B25-9448-4415-B11C-E698B873C8F2\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"7188C7FB-468C-4C26-8368-70425DB901C1\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"44F67AB1-1058-4098-8BA9-709A25F74F69\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"674F8100-E364-40E0-817B-EE3A41BF45C5\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"35782438-EA32-47AA-955C-1B2AD50F8E7A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"41AFEC1A-F0E0-4BD9-8F72-BF3DF29B7B7C\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"indexes\": [\n" +
  "        {\n" +
  "          \"defKey\": \"idx_smis_student_01\",\n" +
  "          \"defName\": null,\n" +
  "          \"unique\": false,\n" +
  "          \"comment\": \"\",\n" +
  "          \"fields\": [\n" +
  "            {\n" +
  "              \"fieldDefKey\": \"51D4FD5A-9EFB-4318-A5D6-6317D630D043\",\n" +
  "              \"ascOrDesc\": \"A\",\n" +
  "              \"id\": \"417852EB-4D7B-4D09-8916-1C4B88B7D3D4\"\n" +
  "            },\n" +
  "            {\n" +
  "              \"fieldDefKey\": \"6A9A2D74-E294-497E-8A0F-0DF671A7F4EE\",\n" +
  "              \"ascOrDesc\": \"A\",\n" +
  "              \"id\": \"933B0DD4-ACE2-4B93-964F-795F3AF35BB7\"\n" +
  "            }\n" +
  "          ],\n" +
  "          \"id\": \"72F8D1D3-4C8E-4FE1-9676-8E56FC1A3652\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"idx_smis_student_cert\",\n" +
  "          \"defName\": null,\n" +
  "          \"unique\": false,\n" +
  "          \"comment\": \"\",\n" +
  "          \"fields\": [\n" +
  "            {\n" +
  "              \"fieldDefKey\": \"47AEF665-86ED-40A2-88DB-79BF561CCE32\",\n" +
  "              \"ascOrDesc\": \"A\",\n" +
  "              \"id\": \"407B309C-7A25-415D-A265-E443EDA5A897\"\n" +
  "            }\n" +
  "          ],\n" +
  "          \"id\": \"3EE040D0-4E06-4834-899B-C6B1FB304019\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"id\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_TEACHER\",\n" +
  "      \"defName\": \"教师\",\n" +
  "      \"comment\": \"\",\n" +
  "      \"properties\": {\n" +
  "        \"partitionBy\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"COLLEGE_ID\",\n" +
  "          \"defName\": \"所在学院ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"EFD22F94-E1D0-4CAD-947D-E856A997D7B5\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TEACHER_ID\",\n" +
  "          \"defName\": \"教师ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"C5916046-F140-4B0C-BF84-EBD7DDB38EAA\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TEACHER_NAME\",\n" +
  "          \"defName\": \"姓名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"EAA04B36-6088-4677-8694-DE53A75DE0AD\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"GENDER\",\n" +
  "          \"defName\": \"性别\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"'M'\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"BF9E20E0-80D3-486D-BD58-5FADCF3E4A1D\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"1F013EA0-19A0-45DB-9801-9F6D8E206B76\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"BIRTH\",\n" +
  "          \"defName\": \"出生日期\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"86F51625-13F1-42F3-9414-CA3108880DAE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"GRADUATE_INSTITUTION\",\n" +
  "          \"defName\": \"毕业院校\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"C10DFCF8-3EC4-4B85-BAA7-ACEC989D842F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"PRACTICE_YEARS\",\n" +
  "          \"defName\": \"从业年限\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D789B585-FFD8-440E-BEE2-46FB298F49A7\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"POLITICAL\",\n" +
  "          \"defName\": \"政治面貌\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"06EED564-BBA9-4747-8D73-AF809A330CB8\",\n" +
  "          \"isStandard\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"569930CE-0BF2-412B-87B1-131FEF19F0E9\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MARITAL\",\n" +
  "          \"defName\": \"婚姻状况\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"'UNMARRIED'\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"EA1587B7-3954-437A-BFE0-FCB0453BCABA\",\n" +
  "          \"isStandard\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"68CDDFDD-3B15-4797-BEF9-519D3D67FEDD\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"AVATAR\",\n" +
  "          \"defName\": \"头像\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"CDB182D2-3DE7-4661-AFEE-FA2ADF2437AF\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"INTRO\",\n" +
  "          \"defName\": \"介绍\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"900\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"3E948CEC-3070-472C-AF92-F3CA11EC9D15\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"69530973-3EC7-4A60-A685-01D4782D3AF4\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"A3D6FC1B-32DE-4D6B-BD54-B21408409AA9\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"938DCFBD-1497-43A4-AFD4-F4C3FACC9227\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"39A27481-D4F9-47DB-961E-0E4483589B72\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"2D819E14-1585-4F45-B7AE-6E67FAF5A927\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"681DBA6D-A86C-44C4-A7B5-8E83FF22F78D\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"7376A655-992A-4C94-BAFC-494DA519737D\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"id\": \"536B8B19-C2B3-45D1-ADA8-402C0083FC31\",\n" +
  "      \"indexes\": []\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_LESSON\",\n" +
  "      \"defName\": \"课程\",\n" +
  "      \"comment\": \"\",\n" +
  "      \"properties\": {\n" +
  "        \"partitionBy\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"LESSON_ID\",\n" +
  "          \"defName\": \"课程ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3D337B5E-182D-45C7-9752-E2DD4D7CF2BD\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"LESSON_NAME\",\n" +
  "          \"defName\": \"课程名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"4ECC9FC7-C811-492C-96E3-47C16AFB500A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"INTRO\",\n" +
  "          \"defName\": \"课程说明\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"900\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"3E948CEC-3070-472C-AF92-F3CA11EC9D15\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"CCCF9A57-4961-4239-9C04-640F56A2B1C1\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"HOURS\",\n" +
  "          \"defName\": \"学时\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"E76DF7AC-75A3-485A-8622-D851D8ACD418\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"SCORE\",\n" +
  "          \"defName\": \"学分\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"4AE396AA-8851-4031-9CA3-272E0823298F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"C86A2449-A8A2-4891-88E0-0E54B799BDD7\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"CFABB61A-ED91-4F0A-AF2F-5292F2F509DA\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D3CF6A33-7127-49B9-92DB-72A36639DFDC\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3BEDED99-A539-485E-BA83-20660B129B3A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"CCDB961E-09C0-49E9-89BE-21B17588DF53\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"DCD8E749-4B83-42DB-A65A-694C927E2824\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"id\": \"9095C2A1-EF4C-4357-AAB2-26F99C1845CA\",\n" +
  "      \"indexes\": []\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_INSTRUCT\",\n" +
  "      \"defName\": \"授课\",\n" +
  "      \"comment\": \"\",\n" +
  "      \"properties\": {\n" +
  "        \"partitionBy\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"INSTRUCT_ID\",\n" +
  "          \"defName\": \"授课号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"EBB91947-AC9D-426E-B38E-5EE460002796\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CLASS_ID\",\n" +
  "          \"defName\": \"班级ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"A23704D2-7128-41A2-988C-D20CB984FA83\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"LESSON_ID\",\n" +
  "          \"defName\": \"课程号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"AE73CBE3-577D-4457-8987-5BEFDECAEED9\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TEACHER_ID\",\n" +
  "          \"defName\": \"教师ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"E50C225A-7597-47DB-9057-878F1B491F21\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D6AFA91F-9A45-44E5-9907-7EBD9253B598\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"5CE25044-60C5-4692-85DE-D6928C7103A1\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D76C1177-91E3-4D45-B61D-F43EDC7D59E8\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D178B020-A55A-4A8A-85E5-611F598031BD\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3251E42F-8A56-40E7-AE16-F88611EC466A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"AAB91339-8543-4432-B27C-2AB5FFD5D38F\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"id\": \"1A50AEEB-F956-4275-AE11-5D6F1F471FBE\",\n" +
  "      \"indexes\": []\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_EXAM\",\n" +
  "      \"defName\": \"考试\",\n" +
  "      \"comment\": \"考试表\",\n" +
  "      \"properties\": {\n" +
  "        \"partitionBy\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"freeze\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"EXAM_ID\",\n" +
  "          \"defName\": \"考试记录ID\",\n" +
  "          \"comment\": \"考试记录的ID\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"C5D96022-B0B0-4F9C-B3E1-6E1F69662E9F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_ID\",\n" +
  "          \"defName\": \"学生ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"0C5A31BB-2855-4BB9-84D1-7E63B37A71E1\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"LESSON_ID\",\n" +
  "          \"defName\": \"课程ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"F7FD7836-4E62-47EF-90FE-6B80674A2DDD\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"EXAM_DATE\",\n" +
  "          \"defName\": \"考试日期\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"C4C00F8D-9255-44B7-8406-401117E97A05\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"EXAM_NAME\",\n" +
  "          \"defName\": \"考试名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"53CAC6C4-CB01-4D8D-8E01-2912EA85EDD6\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"EXAM_SCORE\",\n" +
  "          \"defName\": \"考试分数\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 24,\n" +
  "          \"scale\": \"8\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"FF4459C5-6B45-4DBF-8FC0-E06239BC05B4\",\n" +
  "          \"type\": \"DECIMAL\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"FA59122E-20A1-47EB-9BE9-31F90A029AAD\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"2C59F43F-9649-4789-A44F-7DED0435CAB5\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"25143244-C289-446B-8670-BC8C10DA503E\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"632BFB89-3714-4971-834D-61004D3F0ED7\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"68E8278F-B0B9-4C76-9B80-0B0E0C1993B6\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"898B48FA-AA9F-48FE-92FD-919EB8C619C8\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D2975854-EE5C-471D-8E14-94D7CC3DB514\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"id\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "      \"indexes\": []\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_CLASS_FEE\",\n" +
  "      \"defName\": \"班费\",\n" +
  "      \"comment\": \"班费表\",\n" +
  "      \"properties\": {\n" +
  "        \"partitioned by\": \"(date string)\",\n" +
  "        \"row format delimited\": \"\",\n" +
  "        \"fields terminated by ','\": \"\",\n" +
  "        \"collection items terminated by '-'\": \"\",\n" +
  "        \"map keys terminated by ':'\": \"\",\n" +
  "        \"store as textfile;\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"freeze\": true,\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"extProps\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"freeze\": false\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"7222587D-6678-44EC-991F-4B5ABC2FCE2B\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"977349F1-D737-4E88-B58B-6FD8BEF6F17E\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"983BB0C9-941A-4109-BB63-59E99F467709\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"CF34CD2D-E74C-418F-9FCE-83E419CDE22B\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"8F5AF2F8-092F-46B1-86D7-68C965F73395\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"F3CACD53-C52B-4529-8882-9FC94B55B75E\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"indexes\": [],\n" +
  "      \"id\": \"9EA974A6-DD40-46E3-AC70-60B992352CF7\"\n" +
  "    }\n" +
  "  ],\n" +
  "  \"views\": [\n" +
  "    {\n" +
  "      \"defKey\": \"SIMS_STUDENT_EXAM\",\n" +
  "      \"defName\": \"学生考试\",\n" +
  "      \"comment\": \"学生考试表\",\n" +
  "      \"properties\": {\n" +
  "        \"partitionBy\": \"\"\n" +
  "      },\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refEntity\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"remark\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_ID\",\n" +
  "          \"defName\": \"学生ID\",\n" +
  "          \"comment\": \"学生ID\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"5FAE5CA5-B7A6-40C3-878D-1BB3D4A45B5C\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"2AE46886-6281-428E-BE5F-8583268CB3EA\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_NAME\",\n" +
  "          \"defName\": \"学生姓名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"51D4FD5A-9EFB-4318-A5D6-6317D630D043\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"AD7F1687-E91E-4EC6-973B-99A10AD6520D\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MOBILE_PHONE\",\n" +
  "          \"defName\": \"手机号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"8D412D1B-5BE4-4031-8293-EE7EA4E65BCE\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"99CEDCC6-D947-40DA-909C-23FFBE56900F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"GENDER\",\n" +
  "          \"defName\": \"性别\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"BF9E20E0-80D3-486D-BD58-5FADCF3E4A1D\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"C1960E6F-08D3-4773-BF97-57AB8D86FD5C\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"A9D232D6-8491-4648-9045-5D282E8A1A91\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"LESSON_NAME\",\n" +
  "          \"defName\": \"课程名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"refEntity\": \"9095C2A1-EF4C-4357-AAB2-26F99C1845CA\",\n" +
  "          \"refEntityField\": \"4ECC9FC7-C811-492C-96E3-47C16AFB500A\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"96555C8C-DA61-48E2-807C-47667C7D0469\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"LESSON_ID\",\n" +
  "          \"defName\": \"课程ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"refEntity\": \"9095C2A1-EF4C-4357-AAB2-26F99C1845CA\",\n" +
  "          \"refEntityField\": \"3D337B5E-182D-45C7-9752-E2DD4D7CF2BD\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"7E45A4DA-D3FA-47CB-8D59-F0D1AF72D7C9\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"EXAM_DATE\",\n" +
  "          \"defName\": \"考试日期\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"refEntity\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "          \"refEntityField\": \"C4C00F8D-9255-44B7-8406-401117E97A05\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3E27A0D3-AB5C-47CD-B5FB-2BAA1B2D0312\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"EXAM_SCORE\",\n" +
  "          \"defName\": \"考试分数\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 24,\n" +
  "          \"scale\": \"8\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"FF4459C5-6B45-4DBF-8FC0-E06239BC05B4\",\n" +
  "          \"refEntity\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "          \"refEntityField\": \"FA59122E-20A1-47EB-9BE9-31F90A029AAD\",\n" +
  "          \"type\": \"DECIMAL\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"2AD0455A-A799-4114-B146-E9D0DF195338\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"TENANT_ID\",\n" +
  "          \"defName\": \"租户号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"refEntity\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "          \"refEntityField\": \"2C59F43F-9649-4789-A44F-7DED0435CAB5\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"EF6683DA-F7F1-495D-87CA-D29F5C150237\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"REVISION\",\n" +
  "          \"defName\": \"乐观锁\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refEntity\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "          \"refEntityField\": \"25143244-C289-446B-8670-BC8C10DA503E\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"EE36FB43-C366-46F2-B5B8-711DF756FF3F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_BY\",\n" +
  "          \"defName\": \"创建人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refEntity\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "          \"refEntityField\": \"632BFB89-3714-4971-834D-61004D3F0ED7\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"6B2F5029-590E-47AC-8861-DD195F09580C\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CREATED_TIME\",\n" +
  "          \"defName\": \"创建时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refEntity\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "          \"refEntityField\": \"68E8278F-B0B9-4C76-9B80-0B0E0C1993B6\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"F65EDC3D-6B2E-465F-943A-85336CB75F9F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_BY\",\n" +
  "          \"defName\": \"更新人\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refEntity\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "          \"refEntityField\": \"898B48FA-AA9F-48FE-92FD-919EB8C619C8\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3276F868-CDFB-4B64-82E2-0D71C6C5AE0D\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UPDATED_TIME\",\n" +
  "          \"defName\": \"更新时间\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"refEntity\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "          \"refEntityField\": \"D2975854-EE5C-471D-8E14-94D7CC3DB514\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"B3104ABE-49EA-4FCD-81C2-3C8AFF8156D6\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"refEntities\": [\n" +
  "        \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "        \"9095C2A1-EF4C-4357-AAB2-26F99C1845CA\",\n" +
  "        \"6B1610FB-364F-4514-95D6-9DDA681BFC61\"\n" +
  "      ],\n" +
  "      \"id\": \"DD60F248-86A6-450C-BA20-B4990DCCAF44\",\n" +
  "      \"indexes\": []\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"V_CLASS_STUDENT\",\n" +
  "      \"defName\": \"班级学生\",\n" +
  "      \"comment\": \"\",\n" +
  "      \"properties\": {},\n" +
  "      \"nameTemplate\": \"{defKey}[{defName}]\",\n" +
  "      \"headers\": [\n" +
  "        {\n" +
  "          \"refKey\": \"hideInGraph\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defKey\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refEntity\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defName\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"primaryKey\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"notNull\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"autoIncrement\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"domain\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"type\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"len\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"scale\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"comment\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"refDict\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"defaultValue\",\n" +
  "          \"hideInGraph\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"refKey\": \"isStandard\",\n" +
  "          \"hideInGraph\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"freeze\": false,\n" +
  "          \"refKey\": \"uiHint\",\n" +
  "          \"hideInGraph\": true\n" +
  "        }\n" +
  "      ],\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"CLASS_NAME\",\n" +
  "          \"defName\": \"班级名称\",\n" +
  "          \"comment\": \"班级的名称\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refEntity\": \"C698249E-307D-4087-9EC4-3BABCFC00660\",\n" +
  "          \"refEntityField\": \"782EC244-02B2-4661-BC21-615F7A468BA8\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"3498EA92-4BFC-4FCA-9A0B-36821731881B\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ENG_NAME\",\n" +
  "          \"defName\": \"英文名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"6A9A2D74-E294-497E-8A0F-0DF671A7F4EE\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"46AFA304-8F05-4003-933A-F222A14DAE3B\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_NAME\",\n" +
  "          \"defName\": \"学生姓名\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"51D4FD5A-9EFB-4318-A5D6-6317D630D043\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"FD734B03-A001-42BA-A5E4-1074EF86ABE4\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"STUDENT_ID\",\n" +
  "          \"defName\": \"学生ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"5FAE5CA5-B7A6-40C3-878D-1BB3D4A45B5C\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"13684B95-755D-4A0B-B4F2-2C4BED526108\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"CLASS_ID\",\n" +
  "          \"defName\": \"所在班级ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": true,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"1BCE9672-14BA-4B2B-B8C6-222CC6CF0F61\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D2418A3E-8B2B-471D-8B49-1A1889C996C7\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"COLLEGE_ID\",\n" +
  "          \"defName\": \"所在学院ID\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 32,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": true,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"16120F75-6AA7-4483-868D-F07F511BB081\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"84ADFE5C-3750-4E38-AC46-7AD11E869B41\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"CB009570-D1A4-484F-BA1B-8E3B8DA11190\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ADVISER\",\n" +
  "          \"defName\": \"辅导员\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": 90,\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"refEntity\": \"C698249E-307D-4087-9EC4-3BABCFC00660\",\n" +
  "          \"refEntityField\": \"6BB204C7-1363-4EB4-94B3-555F47C28754\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"36FA87FF-9A78-4CCC-9576-943AD907F66A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"ID_CARD_NO\",\n" +
  "          \"defName\": \"身份证号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"47AEF665-86ED-40A2-88DB-79BF561CCE32\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"704904CA-C612-4CC2-9891-15DF38676B0C\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MOBILE_PHONE\",\n" +
  "          \"defName\": \"手机号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"8D412D1B-5BE4-4031-8293-EE7EA4E65BCE\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"FDAF2E38-0782-48F4-8FBD-A840778E13F8\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"GENDER\",\n" +
  "          \"defName\": \"性别\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"'M'\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"BF9E20E0-80D3-486D-BD58-5FADCF3E4A1D\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"C1960E6F-08D3-4773-BF97-57AB8D86FD5C\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"E39A19BE-19C8-42A7-A599-9F879B756060\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MARITAL\",\n" +
  "          \"defName\": \"婚姻状况\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"'UNMARRIED'\",\n" +
  "          \"hideInGraph\": true,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"EA1587B7-3954-437A-BFE0-FCB0453BCABA\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"1BE185DC-216C-4264-A594-9FC766DD8F82\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"9AFA5CE4-7670-47D3-BCCB-84FB7A44FE90\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"POLITICAL\",\n" +
  "          \"defName\": \"政治面貌\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"06EED564-BBA9-4747-8D73-AF809A330CB8\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"BD431E79-93A8-4FB7-83D4-046DA0A54F76\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"6118A8F8-12FA-4C68-90FF-15CC55754D08\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"BIRTH\",\n" +
  "          \"defName\": \"出生日期\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"type\": \"\",\n" +
  "          \"refEntity\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "          \"refEntityField\": \"F705D168-2A65-4C82-8135-DDC85032F855\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"D2D1BD75-0343-4270-81EE-C9B2E0B6AC96\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"correlations\": [],\n" +
  "      \"indexes\": [],\n" +
  "      \"refEntities\": [\n" +
  "        \"C698249E-307D-4087-9EC4-3BABCFC00660\",\n" +
  "        \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\"\n" +
  "      ],\n" +
  "      \"id\": \"81C7ED2A-2A19-4649-BB0F-B730BDF0D1EC\"\n" +
  "    }\n" +
  "  ],\n" +
  "  \"dicts\": [\n" +
  "    {\n" +
  "      \"defKey\": \"Gender\",\n" +
  "      \"defName\": \"性别\",\n" +
  "      \"intro\": \"\",\n" +
  "      \"items\": [\n" +
  "        {\n" +
  "          \"defKey\": \"M\",\n" +
  "          \"defName\": \"男\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"1\",\n" +
  "          \"id\": \"3622D417-DA1A-408F-BEE1-11D328D534A0\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"F\",\n" +
  "          \"defName\": \"女\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"2\",\n" +
  "          \"id\": \"380A0790-64A7-481E-831C-32F7BEE1502B\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"U\",\n" +
  "          \"defName\": \"未知\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"3\",\n" +
  "          \"id\": \"FA239F4D-1276-40D9-B230-F66BD35C3C27\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"id\": \"BF9E20E0-80D3-486D-BD58-5FADCF3E4A1D\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"Political\",\n" +
  "      \"defName\": \"政治面貌\",\n" +
  "      \"intro\": \"\",\n" +
  "      \"items\": [\n" +
  "        {\n" +
  "          \"defKey\": \"10\",\n" +
  "          \"defName\": \"共青团员\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"61F3145A-7599-4CCB-B298-D5EE788107BE\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"20\",\n" +
  "          \"defName\": \"中共党员\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"ED16D25A-AB2F-4FA0-BB48-2B9031FA28C4\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"30\",\n" +
  "          \"defName\": \"民主党派\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"0FB7974A-AE11-438F-86E0-B163316F9272\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"40\",\n" +
  "          \"defName\": \"群众\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"7D247234-7E97-45B1-8C56-4A17A370854A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"90\",\n" +
  "          \"defName\": \"未知\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"DA65D752-AF04-4A11-81D8-14A38692A64A\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"id\": \"06EED564-BBA9-4747-8D73-AF809A330CB8\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"Marital\",\n" +
  "      \"defName\": \"婚姻状况\",\n" +
  "      \"intro\": \"婚姻状况的码表\",\n" +
  "      \"items\": [\n" +
  "        {\n" +
  "          \"defKey\": \"UNMARRIED\",\n" +
  "          \"defName\": \"未婚\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"1\",\n" +
  "          \"id\": \"20EE81BC-74EE-47DA-A56F-9663B23F44BD\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MARRIED\",\n" +
  "          \"defName\": \"已婚\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"2\",\n" +
  "          \"id\": \"4DCA10A8-417E-4A8D-BDF6-0A278C060ADC\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"WIDOWED\",\n" +
  "          \"defName\": \"丧偶\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"3\",\n" +
  "          \"id\": \"826062A7-057C-4892-B338-06459F5B808D\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"DIVORCE\",\n" +
  "          \"defName\": \"离婚\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"4\",\n" +
  "          \"id\": \"B23200B4-5E59-4F5E-A779-D981A040FA32\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"UNSPECIFIED\",\n" +
  "          \"defName\": \"未说明\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"5\",\n" +
  "          \"id\": \"A7928FE2-349A-4702-9682-2EF7205E077B\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"id\": \"EA1587B7-3954-437A-BFE0-FCB0453BCABA\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"StudentStatus\",\n" +
  "      \"defName\": \"学生状态\",\n" +
  "      \"intro\": \"\",\n" +
  "      \"items\": [\n" +
  "        {\n" +
  "          \"defKey\": \"Normal\",\n" +
  "          \"defName\": \"正常\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"1\",\n" +
  "          \"id\": \"E9CA1CC9-8851-4F6B-86BA-B9CF0E44EB73\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"Graduated\",\n" +
  "          \"defName\": \"毕业\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"2\",\n" +
  "          \"id\": \"DEC51D7C-99DF-430C-817D-0499862D3CCC\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"Studied\",\n" +
  "          \"defName\": \"肄业\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"3\",\n" +
  "          \"id\": \"8853D6B6-75D3-4479-9006-FC731CD85B20\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"Stop\",\n" +
  "          \"defName\": \"休学\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"sort\": \"4\",\n" +
  "          \"id\": \"C74BA8CF-1DC6-4C79-BAAC-F11EB9C6AF01\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"id\": \"4642BC5F-02EE-4E17-A60C-CF22F86A0282\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"GBNation\",\n" +
  "      \"defName\": \"民族\",\n" +
  "      \"intro\": \"\",\n" +
  "      \"items\": [\n" +
  "        {\n" +
  "          \"defKey\": \"01\",\n" +
  "          \"defName\": \"汉族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"9224DF53-F7C0-447D-B8ED-0A39F799EE19\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"02\",\n" +
  "          \"defName\": \"蒙古族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"D57818E3-9206-45BB-AE79-27C64A4AB80F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"03\",\n" +
  "          \"defName\": \"回族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"0A1A3CA9-6D68-4E15-8BD0-9A2FF428D804\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"04\",\n" +
  "          \"defName\": \"藏族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"7CC6B6BE-47EA-460E-ACFA-C377468DEA11\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"05\",\n" +
  "          \"defName\": \"维吾尔族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"A666D51F-D249-4FAC-B1F3-78C371836CB3\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"06\",\n" +
  "          \"defName\": \"苗族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"A0C9E1BA-D87B-4695-ADFA-287FDA32BB5A\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"07\",\n" +
  "          \"defName\": \"彝族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"149B5B9E-C1D1-4790-8CCF-0ED5F4B25172\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"08\",\n" +
  "          \"defName\": \"壮族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"F9A3E65C-BF4D-4C6B-ADB7-8C9CF0487360\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"09\",\n" +
  "          \"defName\": \"布依族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"14F17DE4-E96A-460B-98A6-F84EC8CF9885\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"10\",\n" +
  "          \"defName\": \"朝鲜族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"8A81AB18-B1BF-4797-A6E5-DEDB2C6566B0\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"11\",\n" +
  "          \"defName\": \"满族\",\n" +
  "          \"intro\": \"\",\n" +
  "          \"parentKey\": \"\",\n" +
  "          \"enabled\": true,\n" +
  "          \"attr1\": \"\",\n" +
  "          \"attr2\": \"\",\n" +
  "          \"attr3\": \"\",\n" +
  "          \"id\": \"7D460947-FBD2-4E4D-8366-3B38DCAF09D1\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"id\": \"115EDEFC-0323-410E-81AB-CCAB8879837A\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"GradeLevel\",\n" +
  "      \"defName\": \"受教育程度\",\n" +
  "      \"sort\": \"\",\n" +
  "      \"intro\": \"\",\n" +
  "      \"items\": [],\n" +
  "      \"id\": \"9E7C9788-B805-4C7D-8531-FD1D9DC79B05\"\n" +
  "    }\n" +
  "  ],\n" +
  "  \"viewGroups\": [\n" +
  "    {\n" +
  "      \"defKey\": \"io.nop.app\",\n" +
  "      \"defName\": \"\",\n" +
  "      \"refEntities\": [\n" +
  "        \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "        \"26B8D13E-BE37-4E20-8496-13A586E84581\",\n" +
  "        \"C2F51B91-7C24-4CB4-8406-706F4851EB0B\",\n" +
  "        \"C698249E-307D-4087-9EC4-3BABCFC00660\",\n" +
  "        \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "        \"536B8B19-C2B3-45D1-ADA8-402C0083FC31\",\n" +
  "        \"9095C2A1-EF4C-4357-AAB2-26F99C1845CA\",\n" +
  "        \"9EA974A6-DD40-46E3-AC70-60B992352CF7\",\n" +
  "        \"1A50AEEB-F956-4275-AE11-5D6F1F471FBE\"\n" +
  "      ],\n" +
  "      \"refViews\": [\n" +
  "        \"DD60F248-86A6-450C-BA20-B4990DCCAF44\",\n" +
  "        \"81C7ED2A-2A19-4649-BB0F-B730BDF0D1EC\"\n" +
  "      ],\n" +
  "      \"refDiagrams\": [],\n" +
  "      \"refDicts\": [],\n" +
  "      \"id\": \"7B4688A2-077A-458B-BDBA-03CCB797AC13\"\n" +
  "    }\n" +
  "  ],\n" +
  "  \"dataTypeMapping\": {\n" +
  "    \"referURL\": \"\",\n" +
  "    \"mappings\": [\n" +
  "      {\n" +
  "        \"defKey\": \"string\",\n" +
  "        \"id\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "        \"defName\": \"字串\",\n" +
  "        \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\": \"VARCHAR\",\n" +
  "        \"A4E23CB7-BB01-4BD1-9F71-F73F3E15A542\": \"VARCHAR2\",\n" +
  "        \"BFC87171-C74F-494A-B7C2-76B9C55FACC9\": \"VARCHAR\",\n" +
  "        \"DFBEC1DD-AA84-456E-BBF3-C95DD0DB2022\": \"VARCHAR\",\n" +
  "        \"89504F5D-94BF-4C9E-8B2E-44F37305FED5\": \"VARCHAR\",\n" +
  "        \"0BBCABA5-B8E4-41B0-B8E4-8F5EA6029307\": \"VARCHAR2\",\n" +
  "        \"592C7013-143D-4E7B-AF64-0D7BF1E28230\": \"VARCHAR\",\n" +
  "        \"77BD85E5-9D0D-4096-8427-CBA306FC9C6A\": \"VARCHAR\",\n" +
  "        \"11D1FB71-A587-4217-89BA-611B8A1F83E0\": \"STRING\",\n" +
  "        \"B363BE0B-F852-49B8-9B2E-F6D2174DEAC1\": \"TEXT\",\n" +
  "        \"797A1496-D649-4261-89B4-544132EC3F36\": \"String\",\n" +
  "        \"895CFD1D-4273-4D32-A2C4-CAC70200AB5B\": \"String\",\n" +
  "        \"A2EE7B4A-CE62-4290-B00C-B26C1BF18073\": \"String\",\n" +
  "        \"F3AC2415-E86B-40C6-9FEB-F4B7937D2C30\": \"string\",\n" +
  "        \"81CCA482-3F4D-4EAC-8CF9-F5E7BC098AD2\": \"string\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"double\",\n" +
  "        \"id\": \"1A0BDC09-0792-4174-9E8E-80BE8DF44B8E\",\n" +
  "        \"defName\": \"小数\",\n" +
  "        \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\": \"DECIMAL\",\n" +
  "        \"A4E23CB7-BB01-4BD1-9F71-F73F3E15A542\": \"DECIMAL\",\n" +
  "        \"BFC87171-C74F-494A-B7C2-76B9C55FACC9\": \"DECIMAL\",\n" +
  "        \"DFBEC1DD-AA84-456E-BBF3-C95DD0DB2022\": \"NUMERIC\",\n" +
  "        \"89504F5D-94BF-4C9E-8B2E-44F37305FED5\": \"DECIMAL\",\n" +
  "        \"0BBCABA5-B8E4-41B0-B8E4-8F5EA6029307\": \"DECIMAL\",\n" +
  "        \"592C7013-143D-4E7B-AF64-0D7BF1E28230\": \"NUMERIC\",\n" +
  "        \"77BD85E5-9D0D-4096-8427-CBA306FC9C6A\": \"NUMERIC\",\n" +
  "        \"11D1FB71-A587-4217-89BA-611B8A1F83E0\": \"DOUBLE\",\n" +
  "        \"B363BE0B-F852-49B8-9B2E-F6D2174DEAC1\": \"REAL\",\n" +
  "        \"797A1496-D649-4261-89B4-544132EC3F36\": \"Double\",\n" +
  "        \"895CFD1D-4273-4D32-A2C4-CAC70200AB5B\": \"Double\",\n" +
  "        \"A2EE7B4A-CE62-4290-B00C-B26C1BF18073\": \"Double\",\n" +
  "        \"F3AC2415-E86B-40C6-9FEB-F4B7937D2C30\": \"float\",\n" +
  "        \"81CCA482-3F4D-4EAC-8CF9-F5E7BC098AD2\": \"double\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"int\",\n" +
  "        \"id\": \"1D764C4A-6F9F-421E-B11A-6F3E23B51811\",\n" +
  "        \"defName\": \"整数\",\n" +
  "        \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\": \"INT\",\n" +
  "        \"A4E23CB7-BB01-4BD1-9F71-F73F3E15A542\": \"INT\",\n" +
  "        \"BFC87171-C74F-494A-B7C2-76B9C55FACC9\": \"INT\",\n" +
  "        \"DFBEC1DD-AA84-456E-BBF3-C95DD0DB2022\": \"INTEGER\",\n" +
  "        \"89504F5D-94BF-4C9E-8B2E-44F37305FED5\": \"INT\",\n" +
  "        \"0BBCABA5-B8E4-41B0-B8E4-8F5EA6029307\": \"INTEGER\",\n" +
  "        \"592C7013-143D-4E7B-AF64-0D7BF1E28230\": \"INTEGER\",\n" +
  "        \"77BD85E5-9D0D-4096-8427-CBA306FC9C6A\": \"INT4\",\n" +
  "        \"11D1FB71-A587-4217-89BA-611B8A1F83E0\": \"INT\",\n" +
  "        \"B363BE0B-F852-49B8-9B2E-F6D2174DEAC1\": \"INTEGER\",\n" +
  "        \"797A1496-D649-4261-89B4-544132EC3F36\": \"Integer\",\n" +
  "        \"895CFD1D-4273-4D32-A2C4-CAC70200AB5B\": \"Integer\",\n" +
  "        \"A2EE7B4A-CE62-4290-B00C-B26C1BF18073\": \"Integer\",\n" +
  "        \"F3AC2415-E86B-40C6-9FEB-F4B7937D2C30\": \"float\",\n" +
  "        \"81CCA482-3F4D-4EAC-8CF9-F5E7BC098AD2\": \"int\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"date\",\n" +
  "        \"id\": \"89D69E81-EA34-42EE-9FA2-93B8BD27E098\",\n" +
  "        \"defName\": \"日期\",\n" +
  "        \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\": \"DATETIME\",\n" +
  "        \"A4E23CB7-BB01-4BD1-9F71-F73F3E15A542\": \"DATE\",\n" +
  "        \"BFC87171-C74F-494A-B7C2-76B9C55FACC9\": \"DATETIME\",\n" +
  "        \"DFBEC1DD-AA84-456E-BBF3-C95DD0DB2022\": \"TIMESTAMP\",\n" +
  "        \"89504F5D-94BF-4C9E-8B2E-44F37305FED5\": \"DATE\",\n" +
  "        \"0BBCABA5-B8E4-41B0-B8E4-8F5EA6029307\": \"DATE\",\n" +
  "        \"592C7013-143D-4E7B-AF64-0D7BF1E28230\": \"DATE\",\n" +
  "        \"77BD85E5-9D0D-4096-8427-CBA306FC9C6A\": \"DATE\",\n" +
  "        \"11D1FB71-A587-4217-89BA-611B8A1F83E0\": \"DATETIME\",\n" +
  "        \"B363BE0B-F852-49B8-9B2E-F6D2174DEAC1\": \"NUMERIC\",\n" +
  "        \"797A1496-D649-4261-89B4-544132EC3F36\": \"Date\",\n" +
  "        \"895CFD1D-4273-4D32-A2C4-CAC70200AB5B\": \"Date\",\n" +
  "        \"A2EE7B4A-CE62-4290-B00C-B26C1BF18073\": \"Date\",\n" +
  "        \"F3AC2415-E86B-40C6-9FEB-F4B7937D2C30\": \"date\",\n" +
  "        \"81CCA482-3F4D-4EAC-8CF9-F5E7BC098AD2\": \"timestamp\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"bytes\",\n" +
  "        \"id\": \"D516E75B-90F5-4741-B9B3-A186A263F04C\",\n" +
  "        \"defName\": \"二进制\",\n" +
  "        \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\": \"BLOB\",\n" +
  "        \"A4E23CB7-BB01-4BD1-9F71-F73F3E15A542\": \"BLOB\",\n" +
  "        \"BFC87171-C74F-494A-B7C2-76B9C55FACC9\": \"VARBINARY\",\n" +
  "        \"DFBEC1DD-AA84-456E-BBF3-C95DD0DB2022\": \"BYTEA\",\n" +
  "        \"89504F5D-94BF-4C9E-8B2E-44F37305FED5\": \"BLOB\",\n" +
  "        \"0BBCABA5-B8E4-41B0-B8E4-8F5EA6029307\": \"BLOB\",\n" +
  "        \"592C7013-143D-4E7B-AF64-0D7BF1E28230\": \"BYTEA\",\n" +
  "        \"77BD85E5-9D0D-4096-8427-CBA306FC9C6A\": \"BYTEA\",\n" +
  "        \"11D1FB71-A587-4217-89BA-611B8A1F83E0\": \"BINARY\",\n" +
  "        \"B363BE0B-F852-49B8-9B2E-F6D2174DEAC1\": \"NONE\",\n" +
  "        \"797A1496-D649-4261-89B4-544132EC3F36\": \"byte[]\",\n" +
  "        \"895CFD1D-4273-4D32-A2C4-CAC70200AB5B\": \"byte[]\",\n" +
  "        \"A2EE7B4A-CE62-4290-B00C-B26C1BF18073\": \"byte[]\",\n" +
  "        \"F3AC2415-E86B-40C6-9FEB-F4B7937D2C30\": \"binary\",\n" +
  "        \"81CCA482-3F4D-4EAC-8CF9-F5E7BC098AD2\": \"binary\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"defKey\": \"largeText\",\n" +
  "        \"id\": \"B17BDED3-085F-40E1-9019-3B79CF2BF075\",\n" +
  "        \"defName\": \"大文本\",\n" +
  "        \"29D1CE08-4C35-4D2D-AAA9-23D93305B52E\": \"TEXT\",\n" +
  "        \"A4E23CB7-BB01-4BD1-9F71-F73F3E15A542\": \"CLOB\",\n" +
  "        \"BFC87171-C74F-494A-B7C2-76B9C55FACC9\": \"TEXT\",\n" +
  "        \"DFBEC1DD-AA84-456E-BBF3-C95DD0DB2022\": \"TEXT\",\n" +
  "        \"89504F5D-94BF-4C9E-8B2E-44F37305FED5\": \"CLOB\",\n" +
  "        \"0BBCABA5-B8E4-41B0-B8E4-8F5EA6029307\": \"CLOB\",\n" +
  "        \"592C7013-143D-4E7B-AF64-0D7BF1E28230\": \"TEXT\",\n" +
  "        \"77BD85E5-9D0D-4096-8427-CBA306FC9C6A\": \"TEXT\",\n" +
  "        \"11D1FB71-A587-4217-89BA-611B8A1F83E0\": \"STRING\",\n" +
  "        \"B363BE0B-F852-49B8-9B2E-F6D2174DEAC1\": \"TEXT\",\n" +
  "        \"797A1496-D649-4261-89B4-544132EC3F36\": \"String\",\n" +
  "        \"895CFD1D-4273-4D32-A2C4-CAC70200AB5B\": \"String\",\n" +
  "        \"A2EE7B4A-CE62-4290-B00C-B26C1BF18073\": \"String\",\n" +
  "        \"F3AC2415-E86B-40C6-9FEB-F4B7937D2C30\": \"string\",\n" +
  "        \"81CCA482-3F4D-4EAC-8CF9-F5E7BC098AD2\": \"string\"\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  \"domains\": [\n" +
  "    {\n" +
  "      \"defKey\": \"DefaultString\",\n" +
  "      \"defName\": \"默认字串\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 255,\n" +
  "      \"scale\": \"\",\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"IdOrKey\",\n" +
  "      \"defName\": \"主键标识\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 32,\n" +
  "      \"scale\": \"\",\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"16120F75-6AA7-4483-868D-F07F511BB081\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"Name\",\n" +
  "      \"defName\": \"名称\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 90,\n" +
  "      \"scale\": \"\",\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"54611CCC-CA4B-42E1-9F32-4944C85B85A6\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"Int\",\n" +
  "      \"defName\": \"整数\",\n" +
  "      \"applyFor\": \"1D764C4A-6F9F-421E-B11A-6F3E23B51811\",\n" +
  "      \"len\": \"\",\n" +
  "      \"scale\": \"\",\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"Double\",\n" +
  "      \"defName\": \"小数\",\n" +
  "      \"applyFor\": \"1A0BDC09-0792-4174-9E8E-80BE8DF44B8E\",\n" +
  "      \"len\": 24,\n" +
  "      \"scale\": 6,\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"FF4459C5-6B45-4DBF-8FC0-E06239BC05B4\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"Money\",\n" +
  "      \"defName\": \"金额\",\n" +
  "      \"applyFor\": \"1A0BDC09-0792-4174-9E8E-80BE8DF44B8E\",\n" +
  "      \"len\": 24,\n" +
  "      \"scale\": 6,\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"C3B1681B-99F9-4818-9E80-DE1652A51D85\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"DateTime\",\n" +
  "      \"defName\": \"日期时间\",\n" +
  "      \"applyFor\": \"89D69E81-EA34-42EE-9FA2-93B8BD27E098\",\n" +
  "      \"len\": \"\",\n" +
  "      \"scale\": \"\",\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"YesNo\",\n" +
  "      \"defName\": \"是否\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": \"1\",\n" +
  "      \"scale\": \"\",\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"6F7C1C5C-D159-41E6-BF9D-54DEEFA79AFF\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"Dict\",\n" +
  "      \"defName\": \"数据字典\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": \"32\",\n" +
  "      \"scale\": \"\",\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"DescText\",\n" +
  "      \"defName\": \"描述文本\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": \"900\",\n" +
  "      \"scale\": \"\",\n" +
  "      \"uiHint\": \"\",\n" +
  "      \"id\": \"3E948CEC-3070-472C-AF92-F3CA11EC9D15\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"yesOrNo\",\n" +
  "      \"defName\": \"yesOrNo\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 1,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"roleId\",\n" +
  "      \"defName\": \"roleId\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 50,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"string_long\",\n" +
  "      \"defName\": \"string_long\",\n" +
  "      \"applyFor\": \"1D764C4A-6F9F-421E-B11A-6F3E23B51811\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"userId\",\n" +
  "      \"defName\": \"userId\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 40,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"remark\",\n" +
  "      \"defName\": \"remark\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 500,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"file\",\n" +
  "      \"defName\": \"file\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 200,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"fileList\",\n" +
  "      \"defName\": \"fileList\",\n" +
  "      \"applyFor\": \"1D764C4A-6F9F-421E-B11A-6F3E23B51811\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"long\",\n" +
  "      \"defName\": \"long\",\n" +
  "      \"applyFor\": \"1D764C4A-6F9F-421E-B11A-6F3E23B51811\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"ip\",\n" +
  "      \"defName\": \"ip\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 30,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"email\",\n" +
  "      \"defName\": \"email\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 100,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"phone\",\n" +
  "      \"defName\": \"phone\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 30,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"datetime\",\n" +
  "      \"defName\": \"datetime\",\n" +
  "      \"applyFor\": \"89D69E81-EA34-42EE-9FA2-93B8BD27E098\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"date\",\n" +
  "      \"defName\": \"date\",\n" +
  "      \"applyFor\": \"89D69E81-EA34-42EE-9FA2-93B8BD27E098\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"idCard\",\n" +
  "      \"defName\": \"idCard\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 30,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"tags\",\n" +
  "      \"defName\": \"tags\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 100,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"degree\",\n" +
  "      \"defName\": \"degree\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar50\",\n" +
  "      \"defName\": \"varchar50\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 50,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar30\",\n" +
  "      \"defName\": \"varchar30\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 30,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"uuid\",\n" +
  "      \"defName\": \"uuid\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 40,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"layerCode\",\n" +
  "      \"defName\": \"layerCode\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 100,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"status\",\n" +
  "      \"defName\": \"status\",\n" +
  "      \"applyFor\": \"1D764C4A-6F9F-421E-B11A-6F3E23B51811\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"int\",\n" +
  "      \"defName\": \"int\",\n" +
  "      \"applyFor\": \"1D764C4A-6F9F-421E-B11A-6F3E23B51811\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar100\",\n" +
  "      \"defName\": \"varchar100\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 100,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar200\",\n" +
  "      \"defName\": \"varchar200\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 200,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar500\",\n" +
  "      \"defName\": \"varchar500\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 500,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar1000\",\n" +
  "      \"defName\": \"varchar1000\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 1000,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar2000\",\n" +
  "      \"defName\": \"varchar2000\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 2000,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar4000\",\n" +
  "      \"defName\": \"varchar4000\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 4000,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"deptId\",\n" +
  "      \"defName\": \"deptId\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 50,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"varchar40\",\n" +
  "      \"defName\": \"varchar40\",\n" +
  "      \"applyFor\": \"FC9790A7-36B8-4A48-8F9A-BC1042BCFE64\",\n" +
  "      \"len\": 40,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"clob\",\n" +
  "      \"defName\": \"clob\",\n" +
  "      \"applyFor\": \"B17BDED3-085F-40E1-9019-3B79CF2BF075\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    },\n" +
  "    {\n" +
  "      \"id\": null,\n" +
  "      \"defKey\": \"blob\",\n" +
  "      \"defName\": \"blob\",\n" +
  "      \"applyFor\": \"D516E75B-90F5-4741-B9B3-A186A263F04C\",\n" +
  "      \"len\": null,\n" +
  "      \"scale\": null,\n" +
  "      \"uiHint\": {}\n" +
  "    }\n" +
  "  ],\n" +
  "  \"diagrams\": [\n" +
  "    {\n" +
  "      \"defKey\": \"TableRelations\",\n" +
  "      \"defName\": \"数据表关系图\",\n" +
  "      \"canvasData\": {\n" +
  "        \"cells\": [\n" +
  "          {\n" +
  "            \"id\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\",\n" +
  "            \"shape\": \"group\",\n" +
  "            \"position\": {\n" +
  "              \"x\": -40,\n" +
  "              \"y\": -40\n" +
  "            },\n" +
  "            \"label\": \"学院设置部分\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 910,\n" +
  "              \"height\": 760\n" +
  "            },\n" +
  "            \"children\": [\n" +
  "              \"444bdcfa-cc31-4b36-892b-9caef73cc863\",\n" +
  "              \"4a31fc9b-4f5a-4f2c-880b-409d433ba848\",\n" +
  "              \"9972b579-d4c5-4520-9202-7a57bf539151\",\n" +
  "              \"4bbe78ce-9511-471b-bea0-bcdfa333b636\",\n" +
  "              \"b9e17f34-b032-4b33-b78b-618b7e046614\",\n" +
  "              \"925b71be-5cf6-48d7-aea2-5c49e68a5d8b\",\n" +
  "              \"6210b0eb-8566-4b64-885b-f1b00d6078d7\",\n" +
  "              \"914c8f40-8cff-49ed-86a9-4dcad63ad668\",\n" +
  "              \"56317816-819f-41ea-a6ef-bdcd0027fb68\",\n" +
  "              \"f03ab359-7568-4402-bc56-4593bf5e1420\",\n" +
  "              \"5428380e-8314-4f6f-9048-43eff1b48ee5\",\n" +
  "              \"979dfa9f-475a-4be8-8ddc-1f2500ff212b\"\n" +
  "            ]\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"02b64cef-3ee3-48a5-9867-9dc4e9726bfd\",\n" +
  "            \"shape\": \"group\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 883.9999999999982,\n" +
  "              \"y\": -40\n" +
  "            },\n" +
  "            \"label\": \"学生行为\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 860,\n" +
  "              \"height\": 760\n" +
  "            },\n" +
  "            \"children\": [\n" +
  "              \"9a5658de-7e28-4815-95c2-ccf5ff90e6c1\",\n" +
  "              \"26b28925-27ed-488d-b20d-2abbcafa5057\",\n" +
  "              \"942a65c8-c294-4ea4-98ec-1df43daa3ff5\",\n" +
  "              \"8fad7c2e-d083-4589-b938-071541a6cea1\",\n" +
  "              \"d6502944-49c1-4584-a595-c414134a8773\",\n" +
  "              \"b9d16e42-dfdd-479f-8a39-79d6c3acc6a9\"\n" +
  "            ]\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"4a31fc9b-4f5a-4f2c-880b-409d433ba848\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 20.00000000000165,\n" +
  "              \"y\": 459.999999999998\n" +
  "            },\n" +
  "            \"count\": 0,\n" +
  "            \"originKey\": \"9095C2A1-EF4C-4357-AAB2-26F99C1845CA\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"9972b579-d4c5-4520-9202-7a57bf539151\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 30.50000000000165,\n" +
  "              \"y\": 242.999999999998\n" +
  "            },\n" +
  "            \"count\": 0,\n" +
  "            \"originKey\": \"C2F51B91-7C24-4CB4-8406-706F4851EB0B\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"56317816-819f-41ea-a6ef-bdcd0027fb68\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 34.50000000000165,\n" +
  "              \"y\": 19.99999999999801\n" +
  "            },\n" +
  "            \"count\": 0,\n" +
  "            \"originKey\": \"26B8D13E-BE37-4E20-8496-13A586E84581\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"26b28925-27ed-488d-b20d-2abbcafa5057\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 1351,\n" +
  "              \"y\": 19.99999999999801\n" +
  "            },\n" +
  "            \"count\": 0,\n" +
  "            \"originKey\": \"6B1610FB-364F-4514-95D6-9DDA681BFC61\",\n" +
  "            \"fillColor\": \"#9acc98\",\n" +
  "            \"parent\": \"02b64cef-3ee3-48a5-9867-9dc4e9726bfd\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"9a5658de-7e28-4815-95c2-ccf5ff90e6c1\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 930,\n" +
  "              \"y\": 19.99999999999801\n" +
  "            },\n" +
  "            \"count\": 0,\n" +
  "            \"originKey\": \"0FC9DB49-4FDB-437E-83E9-7EE803F1CC84\",\n" +
  "            \"fontColor\": \"#0d0d0d\",\n" +
  "            \"fillColor\": \"#c00000\",\n" +
  "            \"parent\": \"02b64cef-3ee3-48a5-9867-9dc4e9726bfd\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"942a65c8-c294-4ea4-98ec-1df43daa3ff5\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 1341,\n" +
  "              \"y\": 231.499999999998\n" +
  "            },\n" +
  "            \"count\": 1,\n" +
  "            \"originKey\": \"9095C2A1-EF4C-4357-AAB2-26F99C1845CA\",\n" +
  "            \"parent\": \"02b64cef-3ee3-48a5-9867-9dc4e9726bfd\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"8fad7c2e-d083-4589-b938-071541a6cea1\",\n" +
  "            \"shape\": \"edit-node\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 1122,\n" +
  "              \"y\": 459.999999999998\n" +
  "            },\n" +
  "            \"label\": \"课程信息表为镜像，所以后面的“:1\\\"标识，是指第1个镜像副本，仅关系图需要\",\n" +
  "            \"fontColor\": \"#f62b07\",\n" +
  "            \"fillColor\": \"#fcfcac\",\n" +
  "            \"parent\": \"02b64cef-3ee3-48a5-9867-9dc4e9726bfd\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 460,\n" +
  "              \"height\": 90\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"f03ab359-7568-4402-bc56-4593bf5e1420\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"56317816-819f-41ea-a6ef-bdcd0027fb68\",\n" +
  "              \"port\": \"9651B83A-2208-4F1E-A870-C3C4E1FAF103%out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"6210b0eb-8566-4b64-885b-f1b00d6078d7\",\n" +
  "              \"port\": \"D793F097-1364-49FD-B02C-D4EBBA5A055A%in\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [],\n" +
  "            \"labels\": [\n" +
  "              {\n" +
  "                \"attrs\": {\n" +
  "                  \"text\": {\n" +
  "                    \"text\": \"\"\n" +
  "                  },\n" +
  "                  \"rect\": {}\n" +
  "                }\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"3febdf30-c87b-42b6-b4f0-4e4af1bf70c8\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"6210b0eb-8566-4b64-885b-f1b00d6078d7\",\n" +
  "              \"port\": \"6D6BC6AA-8114-4B91-8A2C-4B5FEACEB347%out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"9a5658de-7e28-4815-95c2-ccf5ff90e6c1\",\n" +
  "              \"port\": \"1BCE9672-14BA-4B2B-B8C6-222CC6CF0F61%in\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 880,\n" +
  "                \"y\": 106\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"979dfa9f-475a-4be8-8ddc-1f2500ff212b\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"9972b579-d4c5-4520-9202-7a57bf539151\",\n" +
  "              \"port\": \"8707AEB9-3EC5-4EEA-9E14-99BAF28B46B4%out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"6210b0eb-8566-4b64-885b-f1b00d6078d7\",\n" +
  "              \"port\": \"63130D1B-63C8-491C-B36D-5603A30BFB37%in\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 450.00000000000165,\n" +
  "                \"y\": 82.99999999999801\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"b9e17f34-b032-4b33-b78b-618b7e046614\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"4a31fc9b-4f5a-4f2c-880b-409d433ba848\",\n" +
  "              \"port\": \"3D337B5E-182D-45C7-9752-E2DD4D7CF2BD%out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"4bbe78ce-9511-471b-bea0-bcdfa333b636\",\n" +
  "              \"port\": \"AE73CBE3-577D-4457-8987-5BEFDECAEED9%in\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 420,\n" +
  "                \"y\": 500\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"925b71be-5cf6-48d7-aea2-5c49e68a5d8b\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"444bdcfa-cc31-4b36-892b-9caef73cc863\",\n" +
  "              \"port\": \"C5916046-F140-4B0C-BF84-EBD7DDB38EAA%out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"4bbe78ce-9511-471b-bea0-bcdfa333b636\",\n" +
  "              \"port\": \"AE73CBE3-577D-4457-8987-5BEFDECAEED9%out\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"fillColor\": \"#ACDAFC\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"b9d16e42-dfdd-479f-8a39-79d6c3acc6a9\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"942a65c8-c294-4ea4-98ec-1df43daa3ff5\",\n" +
  "              \"port\": \"3D337B5E-182D-45C7-9752-E2DD4D7CF2BD%out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"26b28925-27ed-488d-b20d-2abbcafa5057\",\n" +
  "              \"port\": \"F7FD7836-4E62-47EF-90FE-6B80674A2DDD%out\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 1710,\n" +
  "                \"y\": 106\n" +
  "              }\n" +
  "            ],\n" +
  "            \"labels\": [\n" +
  "              {\n" +
  "                \"attrs\": {\n" +
  "                  \"text\": {\n" +
  "                    \"text\": \"考试课程\"\n" +
  "                  },\n" +
  "                  \"rect\": {}\n" +
  "                }\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\",\n" +
  "            \"parent\": \"02b64cef-3ee3-48a5-9867-9dc4e9726bfd\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"5428380e-8314-4f6f-9048-43eff1b48ee5\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"56317816-819f-41ea-a6ef-bdcd0027fb68\",\n" +
  "              \"port\": \"9651B83A-2208-4F1E-A870-C3C4E1FAF103%in\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"444bdcfa-cc31-4b36-892b-9caef73cc863\",\n" +
  "              \"port\": \"EFD22F94-E1D0-4CAD-947D-E856A997D7B5%in\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 1.6484591469634324e-12,\n" +
  "                \"y\": 629.999999999998\n" +
  "              },\n" +
  "              {\n" +
  "                \"x\": 460.00000000000165,\n" +
  "                \"y\": 629.999999999998\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"d6502944-49c1-4584-a595-c414134a8773\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"9a5658de-7e28-4815-95c2-ccf5ff90e6c1\",\n" +
  "              \"port\": \"5FAE5CA5-B7A6-40C3-878D-1BB3D4A45B5C%out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"26b28925-27ed-488d-b20d-2abbcafa5057\",\n" +
  "              \"port\": \"0C5A31BB-2855-4BB9-84D1-7E63B37A71E1%in\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 1320,\n" +
  "                \"y\": 106\n" +
  "              },\n" +
  "              {\n" +
  "                \"x\": 1320,\n" +
  "                \"y\": 83\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\",\n" +
  "            \"parent\": \"02b64cef-3ee3-48a5-9867-9dc4e9726bfd\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"914c8f40-8cff-49ed-86a9-4dcad63ad668\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"6210b0eb-8566-4b64-885b-f1b00d6078d7\",\n" +
  "              \"port\": \"6D6BC6AA-8114-4B91-8A2C-4B5FEACEB347%in\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"4bbe78ce-9511-471b-bea0-bcdfa333b636\",\n" +
  "              \"port\": \"A23704D2-7128-41A2-988C-D20CB984FA83%in\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"fillColor\": \"#ACDAFC\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"4bbe78ce-9511-471b-bea0-bcdfa333b636\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 551.0000000000016,\n" +
  "              \"y\": 242.999999999998\n" +
  "            },\n" +
  "            \"count\": 0,\n" +
  "            \"originKey\": \"1A50AEEB-F956-4275-AE11-5D6F1F471FBE\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"6210b0eb-8566-4b64-885b-f1b00d6078d7\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 521.0000000000016,\n" +
  "              \"y\": 19.99999999999801\n" +
  "            },\n" +
  "            \"count\": 0,\n" +
  "            \"originKey\": \"C698249E-307D-4087-9EC4-3BABCFC00660\",\n" +
  "            \"fontColor\": \"#555555\",\n" +
  "            \"fillColor\": \"#dce775\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"444bdcfa-cc31-4b36-892b-9caef73cc863\",\n" +
  "            \"shape\": \"table\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 475.00000000000165,\n" +
  "              \"y\": 414.999999999998\n" +
  "            },\n" +
  "            \"count\": 0,\n" +
  "            \"originKey\": \"536B8B19-C2B3-45D1-ADA8-402C0083FC31\",\n" +
  "            \"parent\": \"de986735-cd84-4bd5-b50f-6b5a70df984d\"\n" +
  "          }\n" +
  "        ]\n" +
  "      },\n" +
  "      \"id\": \"9427DD89-11C0-431F-9BB0-8353A2725174\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"defKey\": \"KeyEntities\",\n" +
  "      \"defName\": \"关键业务对象\",\n" +
  "      \"canvasData\": {\n" +
  "        \"cells\": [\n" +
  "          {\n" +
  "            \"id\": \"ac8ecb2d-7944-414d-b6ea-e69d064255c1\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"892b4b11-4750-4238-9c86-bb20192eb1bb\",\n" +
  "              \"port\": \"out2\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"563779f2-b18d-4158-b78b-36fa30b4b371\",\n" +
  "              \"port\": \"in2\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [],\n" +
  "            \"labels\": [\n" +
  "              {\n" +
  "                \"attrs\": {\n" +
  "                  \"text\": {\n" +
  "                    \"text\": \"\"\n" +
  "                  },\n" +
  "                  \"rect\": {}\n" +
  "                }\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"ef8fc07c-b10b-4167-9760-1c46e2bb06d9\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"563779f2-b18d-4158-b78b-36fa30b4b371\",\n" +
  "              \"port\": \"out2\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"1fcc5b1b-5a4e-4fc5-af7b-13e1eaff7133\",\n" +
  "              \"port\": \"in\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 480,\n" +
  "                \"y\": 140\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"e726ad52-1294-45c1-9965-e3bccb6134ac\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"02b5b284-86e8-413b-a2ce-d2c052e13c94\",\n" +
  "              \"port\": \"bottom2\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"e63e919b-f925-4dca-8d73-9279ab06d72c\",\n" +
  "              \"port\": \"bottom2\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 749,\n" +
  "                \"y\": 520\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"2e2dc3ab-172a-4dfb-9711-c7be64fd2fcd\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"892b4b11-4750-4238-9c86-bb20192eb1bb\",\n" +
  "              \"port\": \"in2\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"34f587ad-faf7-4fa9-948d-e623648d77b9\",\n" +
  "              \"port\": \"bottom2\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 70,\n" +
  "                \"y\": 540\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"3f42f177-a03f-4024-8470-5fe98923ac20\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"1fcc5b1b-5a4e-4fc5-af7b-13e1eaff7133\",\n" +
  "              \"port\": \"out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"e63e919b-f925-4dca-8d73-9279ab06d72c\",\n" +
  "              \"port\": \"top2\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"d0c269e7-1260-44df-b7df-631dd5d7754f\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"563779f2-b18d-4158-b78b-36fa30b4b371\",\n" +
  "              \"port\": \"bottom2\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"dc34a8bc-62a9-4a97-bc60-7195d1aa66e8\",\n" +
  "              \"port\": \"top2\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"6e18b347-52cb-4e8f-a426-f2274a1e0581\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"1380680e-72b6-42cc-b634-b92b155c38c5\",\n" +
  "              \"port\": \"out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"563779f2-b18d-4158-b78b-36fa30b4b371\",\n" +
  "              \"port\": \"in3\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"a7446b72-6145-4f91-aa0a-59dbd0cdd07e\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"34f587ad-faf7-4fa9-948d-e623648d77b9\",\n" +
  "              \"port\": \"out\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"dc34a8bc-62a9-4a97-bc60-7195d1aa66e8\",\n" +
  "              \"port\": \"in2\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"734f21dd-e215-4a14-90ab-f18b0df70d61\",\n" +
  "            \"shape\": \"erdRelation\",\n" +
  "            \"source\": {\n" +
  "              \"cell\": \"02b5b284-86e8-413b-a2ce-d2c052e13c94\",\n" +
  "              \"port\": \"out2\"\n" +
  "            },\n" +
  "            \"target\": {\n" +
  "              \"cell\": \"dc34a8bc-62a9-4a97-bc60-7195d1aa66e8\",\n" +
  "              \"port\": \"out2\"\n" +
  "            },\n" +
  "            \"relation\": \"1:n\",\n" +
  "            \"vertices\": [\n" +
  "              {\n" +
  "                \"x\": 470,\n" +
  "                \"y\": 360\n" +
  "              }\n" +
  "            ],\n" +
  "            \"fillColor\": \"#ACDAFC\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"34f587ad-faf7-4fa9-948d-e623648d77b9\",\n" +
  "            \"shape\": \"edit-node-circle\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 140,\n" +
  "              \"y\": 394\n" +
  "            },\n" +
  "            \"label\": \"### 教师\\n---\\n<u>教师号</u>\\n教师姓名\\n教师介绍\\n教师性别\",\n" +
  "            \"fillColor\": \"#acdafc\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 120,\n" +
  "              \"height\": 120\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"dc34a8bc-62a9-4a97-bc60-7195d1aa66e8\",\n" +
  "            \"shape\": \"edit-node-circle\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 326,\n" +
  "              \"y\": 248\n" +
  "            },\n" +
  "            \"label\": \"### 授课\\n---\\n授课老师\\n授课专业\\n授课班级\",\n" +
  "            \"fillColor\": \"#acdafc\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 110,\n" +
  "              \"height\": 100\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"02b5b284-86e8-413b-a2ce-d2c052e13c94\",\n" +
  "            \"shape\": \"edit-node-circle\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 316,\n" +
  "              \"y\": 399\n" +
  "            },\n" +
  "            \"label\": \"### 课程\\n---\\n<u>课程号</u>\\n课程名\\n课程介绍\\n学分\",\n" +
  "            \"fillColor\": \"#acdafc\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 130,\n" +
  "              \"height\": 110\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"892b4b11-4750-4238-9c86-bb20192eb1bb\",\n" +
  "            \"shape\": \"edit-node-circle\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 145,\n" +
  "              \"y\": 88\n" +
  "            },\n" +
  "            \"label\": \"### 学院\\n---\\n<u>学院号</u>\\n学院名\\n院长\",\n" +
  "            \"fillColor\": \"#acdafc\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 110,\n" +
  "              \"height\": 100\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"563779f2-b18d-4158-b78b-36fa30b4b371\",\n" +
  "            \"shape\": \"edit-node-circle\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 326,\n" +
  "              \"y\": 85\n" +
  "            },\n" +
  "            \"label\": \"### 班级\\n---\\n班级号\\n班级名\\n班主任\",\n" +
  "            \"fillColor\": \"#37d67a\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 110,\n" +
  "              \"height\": 110\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"e63e919b-f925-4dca-8d73-9279ab06d72c\",\n" +
  "            \"shape\": \"edit-node-circle\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 709,\n" +
  "              \"y\": 188\n" +
  "            },\n" +
  "            \"label\": \"**考试**\",\n" +
  "            \"fillColor\": \"#ff8a65\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 80,\n" +
  "              \"height\": 60\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"1380680e-72b6-42cc-b634-b92b155c38c5\",\n" +
  "            \"shape\": \"edit-node-circle\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 140,\n" +
  "              \"y\": 248\n" +
  "            },\n" +
  "            \"label\": \"### 专业\\n---\\n<u>专业号</u>\\n专业名\\n专业说明\",\n" +
  "            \"fillColor\": \"#acdafc\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 120,\n" +
  "              \"height\": 100\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"1fcc5b1b-5a4e-4fc5-af7b-13e1eaff7133\",\n" +
  "            \"shape\": \"edit-node\",\n" +
  "            \"position\": {\n" +
  "              \"x\": 521,\n" +
  "              \"y\": 85\n" +
  "            },\n" +
  "            \"label\": \"### 学生\\n---\\n学生学号\\n学生姓名\\n学生性别\\n学生年龄\\n入学日期\\n---\\n父母姓名\\n父母手机\",\n" +
  "            \"fillColor\": \"#758ae7\",\n" +
  "            \"size\": {\n" +
  "              \"width\": 140,\n" +
  "              \"height\": 190\n" +
  "            },\n" +
  "            \"ports\": {\n" +
  "              \"groups\": {\n" +
  "                \"in\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"left\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"out\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"right\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"top\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"top\"\n" +
  "                  }\n" +
  "                },\n" +
  "                \"bottom\": {\n" +
  "                  \"attrs\": {\n" +
  "                    \"fo\": {\n" +
  "                      \"width\": 8,\n" +
  "                      \"height\": 8,\n" +
  "                      \"x\": -4,\n" +
  "                      \"y\": -4,\n" +
  "                      \"magnet\": \"true\",\n" +
  "                      \"style\": {\n" +
  "                        \"visibility\": \"hidden\"\n" +
  "                      }\n" +
  "                    }\n" +
  "                  },\n" +
  "                  \"zIndex\": 3,\n" +
  "                  \"position\": {\n" +
  "                    \"name\": \"bottom\"\n" +
  "                  }\n" +
  "                }\n" +
  "              },\n" +
  "              \"items\": [\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"in\",\n" +
  "                  \"id\": \"in3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"out\",\n" +
  "                  \"id\": \"out3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"top\",\n" +
  "                  \"id\": \"top3\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom2\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"group\": \"bottom\",\n" +
  "                  \"id\": \"bottom3\"\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          }\n" +
  "        ]\n" +
  "      },\n" +
  "      \"id\": \"BA37ED6E-4E0A-4D48-A976-60A129309FA5\"\n" +
  "    }\n" +
  "  ],\n" +
  "  \"standardFields\": [\n" +
  "    {\n" +
  "      \"defKey\": \"personInfo\",\n" +
  "      \"defName\": \"个人基本信息要素\",\n" +
  "      \"fields\": [\n" +
  "        {\n" +
  "          \"defKey\": \"ID_CARD_NO\",\n" +
  "          \"defName\": \"身份证号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"A64A91C8-A41F-4113-92FB-7563D7EF054D\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MOBILE_PHONE\",\n" +
  "          \"defName\": \"手机号\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"479DA2AB-1974-411A-A81E-92FB939E75EB\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"GENDER\",\n" +
  "          \"defName\": \"性别\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"BF9E20E0-80D3-486D-BD58-5FADCF3E4A1D\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"48473E29-6594-4912-AADE-C8AB44FCA3E9\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"BIRTH\",\n" +
  "          \"defName\": \"出生日期\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"DATETIME\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"7CFFA0D3-6A93-4DDC-BC10-DF21211064DC\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"2BD3D2EE-2411-49A6-983D-84B81057312F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"AVATAR\",\n" +
  "          \"defName\": \"头像\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"FDD67CEE-4B52-4BD1-A1A3-9C5EBC6037E6\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"HEIGHT\",\n" +
  "          \"defName\": \"身高\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"CAAA0E79-41A1-4758-B481-D171168C4D68\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"WEIGHT\",\n" +
  "          \"defName\": \"体重\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"INT\",\n" +
  "          \"len\": \"\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"6BC8F04B-6CFA-4995-98D3-318F5CDD774E\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"575482CE-64A6-4CB9-99DC-8E126D190AAA\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"NATION\",\n" +
  "          \"defName\": \"名族\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"115EDEFC-0323-410E-81AB-CCAB8879837A\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"15B0D75D-0B97-4985-A816-D0EAFA90446B\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"POLITICAL\",\n" +
  "          \"defName\": \"政治面貌\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"06EED564-BBA9-4747-8D73-AF809A330CB8\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"F458E86D-84D6-45A1-9DD3-51E6C8170D7F\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"MARITAL\",\n" +
  "          \"defName\": \"婚姻状况\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"EA1587B7-3954-437A-BFE0-FCB0453BCABA\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"7275E578-6893-4922-AC69-95B261BFBD61\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"DOMICILE_PLACE_PROVINCE\",\n" +
  "          \"defName\": \"籍贯（省）\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"F04BF130-3EC1-4E02-9DED-3214CA88E352\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"DOMICILE_PLACE_CITY\",\n" +
  "          \"defName\": \"籍贯（市）\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"32\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"73FD2BAD-2358-4336-B96D-45DC897BD792\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"B97F5BC2-33DE-4857-9DB8-ECFD02C9040C\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"defKey\": \"DOMICILE_PLACE_ADDRESS\",\n" +
  "          \"defName\": \"户籍地址\",\n" +
  "          \"comment\": \"\",\n" +
  "          \"type\": \"VARCHAR\",\n" +
  "          \"len\": \"60\",\n" +
  "          \"scale\": \"\",\n" +
  "          \"primaryKey\": false,\n" +
  "          \"notNull\": false,\n" +
  "          \"autoIncrement\": false,\n" +
  "          \"defaultValue\": \"\",\n" +
  "          \"hideInGraph\": false,\n" +
  "          \"domain\": \"9092C4E0-1A54-4859-ABBB-5B62DBC27573\",\n" +
  "          \"refDict\": \"\",\n" +
  "          \"uiHint\": \"\",\n" +
  "          \"id\": \"812ADF1D-8C03-40CA-B030-E539838FB889\"\n" +
  "        }\n" +
  "      ],\n" +
  "      \"id\": \"F30202B9-4B5D-4CE7-87CE-B3890C84D3F2\"\n" +
  "    }\n" +
  "  ],\n" +
  "  \"dbConn\": []\n" +
  "}"

///|
///文本常量 jsonconfig_text_32
let jsonconfig_text_32 : String = "{\n" +
  "  cz: [\n" +
  "    {\n" +
  "      ID: '11',\n" +
  "      '金额': 111\n" +
  "    },\n" +
  "    {\n" +
  "      ID: '12',\n" +
  "      '金额': 430\n" +
  "    }\n" +
  "  ],\n" +
  "  entity: {\n" +
  "    dz: [\n" +
  "      {\n" +
  "        ID: '11',\n" +
  "        '金额': 211\n" +
  "      },\n" +
  "      {\n" +
  "        ID: '12',\n" +
  "        '金额': 530\n" +
  "      }\n" +
  "    ],\n" +
  "    qt: [\n" +
  "      {\n" +
  "        ID: '11',\n" +
  "        '金额': 311\n" +
  "      },\n" +
  "      {\n" +
  "        ID: '12',\n" +
  "        '金额': 630\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  zs: [\n" +
  "    {\n" +
  "      ID: '11',\n" +
  "      '数量': 10\n" +
  "    },\n" +
  "    {\n" +
  "      ID: '12',\n" +
  "      '数量': 20\n" +
  "    }\n" +
  "  ],\n" +
  "  project: [\n" +
  "    {\n" +
  "      \"项目名称\": \"社会事业项目\",\n" +
  "      ID: \"11\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"项目名称\": \"交通项目\",\n" +
  "      ID: \"12\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"项目名称\": \"农业水利项目\",\n" +
  "      \"ID\": \"33\"\n" +
  "    }\n" +
  "  ]\n" +
  "}"

///|
///文本常量 jsonconfig_text_33
let jsonconfig_text_33 : String = "{\n" +
  "  \"moduleId\": \"nop/report\",\n" +
  "  \"moduleName\": \"nop-report\",\n" +
  "  \"appName\": \"nop-report\",\n" +
  "  \"icon\": \"chart-column\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_34
let jsonconfig_text_34 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_35
let jsonconfig_text_35 : String = "{\n" +
  "  \"moduleId\": \"nop/retry\",\n" +
  "  \"moduleName\": \"nop-retry\",\n" +
  "  \"appName\": \"nop-retry\",\n" +
  "  \"icon\": \"refresh-ccw\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_36
let jsonconfig_text_36 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_37
let jsonconfig_text_37 : String = "{\n" +
  "  \"moduleId\": \"nop/rule\",\n" +
  "  \"moduleName\": \"nop-rule\",\n" +
  "  \"appName\": \"nop-rule\",\n" +
  "  \"icon\": \"scale\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_38
let jsonconfig_text_38 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_39
let jsonconfig_text_39 : String = "{\n" +
  "  \"type\": \"combo\",\n" +
  "  \"multiple\": true,\n" +
  "  \"multiLine\": true,\n" +
  "  \"items\": [\n" +
  "    {\n" +
  "      \"type\": \"group\",\n" +
  "      name: \"varDef\",\n" +
  "      \"body\": [\n" +
  "        {\n" +
  "          \"label\": \"名称\",\n" +
  "          \"name\": \"name\",\n" +
  "          \"type\": \"input-text\",\n" +
  "          \"required\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"label\": \"显示名\",\n" +
  "          \"name\": \"displayName\",\n" +
  "          \"type\": \"input-text\",\n" +
  "          \"required\": true\n" +
  "        },\n" +
  "        {\n" +
  "          \"label\": \"类型\",\n" +
  "          \"name\": \"type\",\n" +
  "          type: \"select\",\n" +
  "          required: true,\n" +
  "          searchable: true,\n" +
  "          clearable: true,\n" +
  "          multiple: false,\n" +
  "          source: '@dict:core/java-type'\n" +
  "        },\n" +
  "        {\n" +
  "          \"label\": \"是否非空\",\n" +
  "          \"name\": \"mandatory\",\n" +
  "          type: \"switch\",\n" +
  "        }\n" +
  "      ]\n" +
  "    },\n" +
  "    {\n" +
  "      \"\u{24}ref\": \"varDefinition\",\n" +
  "      \"label\": \"子对象属性\",\n" +
  "      \"name\": \"schema.props\",\n" +
  "      \"visibleOn\": \"this.hasOwnProperty('type') && (this.type == 'Map' || this.type.startsWith('java.util.Map') || this.type == 'List' || this.type.startsWith('java.util.List') || this.type == 'Object' || this.type.startsWith('java.lang.Object'))\",\n" +
  "      \"addButtonText\": \"增加子对象属性\"\n" +
  "    }\n" +
  "  ]\n" +
  "}"

///|
///文本常量 jsonconfig_text_40
let jsonconfig_text_40 : String = "{\n" +
  "  \"inputDefinition\": {\n" +
  "    \"x:extends\": \"var-definition.json5\",\n" +
  "    \"items\": [\n" +
  "      {\n" +
  "        \"name\": \"varDef\",\n" +
  "        \"body\": [\n" +
  "          {\n" +
  "            \"label\": \"是否计算值\",\n" +
  "            \"name\": \"computed\",\n" +
  "            type: \"switch\",\n" +
  "          }\n" +
  "        ]\n" +
  "      },\n" +
  "      {\n" +
  "        name: \"defaultExpr\",\n" +
  "        label: \"缺省值表达式\",\n" +
  "        type: \"editor\",\n" +
  "        language: \"xml\",\n" +
  "        size: \"sm\",\n" +
  "        visibleOn: \"\u{24}{computed == true}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"schema.props\",\n" +
  "        \"\u{24}ref\": \"subInputDefinition\"\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  \"viewInputDefinition\": {\n" +
  "    \"x:extends\": \"view-var-definition.json5\",\n" +
  "    \"items\": [\n" +
  "      {\n" +
  "        \"name\": \"varDef\",\n" +
  "        \"body\": [\n" +
  "          {\n" +
  "            \"label\": \"是否计算值\",\n" +
  "            \"name\": \"computed\",\n" +
  "            type: \"switch\",\n" +
  "            readonly: true,\n" +
  "          }\n" +
  "        ]\n" +
  "      },\n" +
  "      {\n" +
  "        name: \"defaultExpr\",\n" +
  "        label: \"缺省值表达式\",\n" +
  "        type: \"code\",\n" +
  "        language: \"xml\",\n" +
  "        visibleOn: \"\u{24}{computed == true}\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"schema.props\",\n" +
  "        \"\u{24}ref\": \"viewSubInputDefinition\"\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  \"subInputDefinition\": {\n" +
  "    \"x:extends\": \"var-definition.json5\",\n" +
  "    \"items\": [\n" +
  "      {\n" +
  "        \"name\": \"schema.props\",\n" +
  "        \"\u{24}ref\": \"subInputDefinition\"\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  \"viewSubInputDefinition\": {\n" +
  "    \"x:extends\": \"view-var-definition.json5\",\n" +
  "    \"items\": [\n" +
  "      {\n" +
  "        \"name\": \"schema.props\",\n" +
  "        \"\u{24}ref\": \"viewSubInputDefinition\"\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  \"outputDefinition\": {\n" +
  "    \"x:extends\": \"var-definition.json5\",\n" +
  "    \"items\": [\n" +
  "      {\n" +
  "        \"name\": \"varDef\",\n" +
  "        \"body\": [\n" +
  "          {\n" +
  "            \"name\": \"aggregate\",\n" +
  "            \"type\": \"select\",\n" +
  "            \"source\": \"@dict:io.nop.rule.core.model.RuleAggregateMethod\",\n" +
  "          }\n" +
  "        ]\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"schema.props\",\n" +
  "        \"\u{24}ref\": \"outputDefinition\"\n" +
  "      }\n" +
  "    ]\n" +
  "  },\n" +
  "  \"viewOutputDefinition\": {\n" +
  "    \"x:extends\": \"view-var-definition.json5\",\n" +
  "    \"items\": [\n" +
  "      {\n" +
  "        \"name\": \"varDef\",\n" +
  "        \"body\": [\n" +
  "          {\n" +
  "            \"name\": \"aggregate\",\n" +
  "            \"type\": \"select\",\n" +
  "            \"options\": \"@dict:io.nop.rule.core.model.RuleAggregateMethod\",\n" +
  "          }\n" +
  "        ]\n" +
  "      },\n" +
  "      {\n" +
  "        \"name\": \"schema.props\",\n" +
  "        \"\u{24}ref\": \"viewOutputDefinition\"\n" +
  "      }\n" +
  "    ]\n" +
  "  }\n" +
  "}"

///|
///文本常量 jsonconfig_text_41
let jsonconfig_text_41 : String = "{\n" +
  "  \"type\": \"combo\",\n" +
  "  \"multiple\": true,\n" +
  "  \"multiLine\": true,\n" +
  "  addable: false,\n" +
  "  removeable: false,\n" +
  "  \"items\": [\n" +
  "    {\n" +
  "      \"type\": \"group\",\n" +
  "      name: \"varDef\",\n" +
  "      \"body\": [\n" +
  "        {\n" +
  "          \"label\": \"名称\",\n" +
  "          \"name\": \"name\",\n" +
  "          \"type\": \"static\",\n" +
  "        },\n" +
  "        {\n" +
  "          \"label\": \"显示名\",\n" +
  "          \"name\": \"displayName\",\n" +
  "          \"type\": \"static\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"label\": \"类型\",\n" +
  "          \"name\": \"type\",\n" +
  "          type: \"static\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"label\": \"是否非空\",\n" +
  "          \"name\": \"mandatory\",\n" +
  "          type: \"switch\",\n" +
  "          readonly: true\n" +
  "        }\n" +
  "      ]\n" +
  "    },\n" +
  "    {\n" +
  "      \"\u{24}ref\": \"varDefinition\",\n" +
  "      \"label\": \"子对象属性\",\n" +
  "      \"name\": \"schema.props\",\n" +
  "      \"visibleOn\": \"this.hasOwnProperty('type') && (this.type == 'Map' || this.type.startsWith('java.util.Map') || this.type == 'List' || this.type.startsWith('java.util.List') || this.type == 'Object' || this.type.startsWith('java.lang.Object'))\"\n" +
  "    }\n" +
  "  ]\n" +
  "}"

///|
///文本常量 jsonconfig_text_42
let jsonconfig_text_42 : String = "{\n" +
  "  \"moduleId\": \"nop/sys\",\n" +
  "  \"moduleName\": \"nop-sys\",\n" +
  "  \"appName\": \"nop-sys\",\n" +
  "  \"icon\": \"settings-2\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_43
let jsonconfig_text_43 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_44
let jsonconfig_text_44 : String = "{\n" +
  "  \"moduleId\": \"nop/task\",\n" +
  "  \"moduleName\": \"nop-task\",\n" +
  "  \"appName\": \"nop-task\",\n" +
  "  \"icon\": \"workflow\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_45
let jsonconfig_text_45 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_46
let jsonconfig_text_46 : String = "{\n" +
  "  \"moduleId\": \"nop/tcc\",\n" +
  "  \"moduleName\": \"nop-tcc\",\n" +
  "  \"appName\": \"nop-tcc\",\n" +
  "  \"icon\": \"scale\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_47
let jsonconfig_text_47 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_48
let jsonconfig_text_48 : String = "{\n" +
  "  \"compilerOptions\": {\n" +
  "    \"target\": \"es2020\",\n" +
  "    \"strict\": true,\n" +
  "    \"noEmit\": true\n" +
  "  },\n" +
  "  \"include\": [\"valid/*.ts\", \"invalid/*.ts\"]\n" +
  "}\n" +
  ""

///|
///文本常量 jsonconfig_text_49
let jsonconfig_text_49 : String = "{\n" +
  "  \"moduleId\": \"nop/wf\",\n" +
  "  \"moduleName\": \"nop-wf\",\n" +
  "  \"appName\": \"nop-wf\",\n" +
  "  \"icon\": \"waypoints\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_50
let jsonconfig_text_50 : String = "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_51
let jsonconfig_text_51 : String = "{\n" +
  "  \"nodeConfig\": {\n" +
  "    \"name\": \"发起人\",\n" +
  "    \"type\": 0,\n" +
  "    \"childNode\": {\n" +
  "      \"name\": \"审核人\",\n" +
  "      \"type\": 1,\n" +
  "      \"assignees\": [\n" +
  "        {\n" +
  "          \"rid\": \"616256279471460352\",\n" +
  "          \"layer\": 0,\n" +
  "          \"layerType\": 0,\n" +
  "          \"assigneeType\": 1\n" +
  "        }\n" +
  "      ],\n" +
  "      \"childNode\": {\n" +
  "        \"name\": \"审核人\",\n" +
  "        \"type\": 1,\n" +
  "        \"assignees\": [\n" +
  "          {\n" +
  "            \"rid\": \"616257855678320640\",\n" +
  "            \"layer\": 0,\n" +
  "            \"layerType\": 0,\n" +
  "            \"assigneeType\": 2\n" +
  "          }\n" +
  "        ],\n" +
  "        \"childNode\": {\n" +
  "          \"ccs\": [\n" +
  "            {\n" +
  "              \"rid\": \"616258163204689920\",\n" +
  "              \"ccType\": 4,\n" +
  "              \"assignees\": [\n" +
  "                \"staffId-wangwu\"\n" +
  "              ]\n" +
  "            }\n" +
  "          ],\n" +
  "          \"name\": \"抄送人\",\n" +
  "          \"type\": 2,\n" +
  "          \"childNode\": {\n" +
  "            \"name\": \"审核人\",\n" +
  "            \"type\": 1,\n" +
  "            \"assignees\": [\n" +
  "              {\n" +
  "                \"rid\": \"616257904571322368\",\n" +
  "                \"assignees\": [\n" +
  "                  \"staffId-renshibuzhang\"\n" +
  "                ],\n" +
  "                \"assigneeType\": 4\n" +
  "              }\n" +
  "            ],\n" +
  "            \"childNode\": null,\n" +
  "            \"approvalType\": 0,\n" +
  "            \"flowNodeNoAuditorType\": 0,\n" +
  "            \"flowNodeSelfAuditorType\": 1,\n" +
  "            \"multiInstanceApprovalType\": 0,\n" +
  "            \"formAuths\": [\n" +
  "              {\n" +
  "                \"name\": \"INPUT_616257020936327168\",\n" +
  "                \"type\": 0,\n" +
  "                \"label\": \"付款事由\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_616257099650830336\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"付款总额\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"SELECT_616257240084516864\",\n" +
  "                \"type\": 5,\n" +
  "                \"label\": \"付款方式\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"DATE_616257444204515328\",\n" +
  "                \"type\": 7,\n" +
  "                \"label\": \"支付日期\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"INPUT_616257514945646592\",\n" +
  "                \"type\": 0,\n" +
  "                \"label\": \"支付对象\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"INPUT_616257561993154560\",\n" +
  "                \"type\": 0,\n" +
  "                \"label\": \"开户行\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"INPUT_616257595476283392\",\n" +
  "                \"type\": 0,\n" +
  "                \"label\": \"银行账户\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"TEXT_616257655337390080\",\n" +
  "                \"type\": 1,\n" +
  "                \"label\": \"备注\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"ATTACH_616257683552473088\",\n" +
  "                \"type\": 11,\n" +
  "                \"label\": \"附件\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              }\n" +
  "            ]\n" +
  "          },\n" +
  "          \"formAuths\": [\n" +
  "            {\n" +
  "              \"name\": \"INPUT_616257020936327168\",\n" +
  "              \"type\": 0,\n" +
  "              \"label\": \"付款事由\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            },\n" +
  "            {\n" +
  "              \"name\": \"MONEY_616257099650830336\",\n" +
  "              \"type\": 4,\n" +
  "              \"label\": \"付款总额\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            },\n" +
  "            {\n" +
  "              \"name\": \"SELECT_616257240084516864\",\n" +
  "              \"type\": 5,\n" +
  "              \"label\": \"付款方式\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            },\n" +
  "            {\n" +
  "              \"name\": \"DATE_616257444204515328\",\n" +
  "              \"type\": 7,\n" +
  "              \"label\": \"支付日期\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            },\n" +
  "            {\n" +
  "              \"name\": \"INPUT_616257514945646592\",\n" +
  "              \"type\": 0,\n" +
  "              \"label\": \"支付对象\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            },\n" +
  "            {\n" +
  "              \"name\": \"INPUT_616257561993154560\",\n" +
  "              \"type\": 0,\n" +
  "              \"label\": \"开户行\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            },\n" +
  "            {\n" +
  "              \"name\": \"INPUT_616257595476283392\",\n" +
  "              \"type\": 0,\n" +
  "              \"label\": \"银行账户\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            },\n" +
  "            {\n" +
  "              \"name\": \"TEXT_616257655337390080\",\n" +
  "              \"type\": 1,\n" +
  "              \"label\": \"备注\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            },\n" +
  "            {\n" +
  "              \"name\": \"ATTACH_616257683552473088\",\n" +
  "              \"type\": 11,\n" +
  "              \"label\": \"附件\",\n" +
  "              \"readable\": true,\n" +
  "              \"editable\": false\n" +
  "            }\n" +
  "          ]\n" +
  "        },\n" +
  "        \"approvalType\": 0,\n" +
  "        \"flowNodeNoAuditorType\": 0,\n" +
  "        \"flowNodeSelfAuditorType\": 1,\n" +
  "        \"multiInstanceApprovalType\": 0,\n" +
  "        \"formAuths\": [\n" +
  "          {\n" +
  "            \"name\": \"INPUT_616257020936327168\",\n" +
  "            \"type\": 0,\n" +
  "            \"label\": \"付款事由\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"MONEY_616257099650830336\",\n" +
  "            \"type\": 4,\n" +
  "            \"label\": \"付款总额\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"SELECT_616257240084516864\",\n" +
  "            \"type\": 5,\n" +
  "            \"label\": \"付款方式\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"DATE_616257444204515328\",\n" +
  "            \"type\": 7,\n" +
  "            \"label\": \"支付日期\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"INPUT_616257514945646592\",\n" +
  "            \"type\": 0,\n" +
  "            \"label\": \"支付对象\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"INPUT_616257561993154560\",\n" +
  "            \"type\": 0,\n" +
  "            \"label\": \"开户行\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"INPUT_616257595476283392\",\n" +
  "            \"type\": 0,\n" +
  "            \"label\": \"银行账户\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"TEXT_616257655337390080\",\n" +
  "            \"type\": 1,\n" +
  "            \"label\": \"备注\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"ATTACH_616257683552473088\",\n" +
  "            \"type\": 11,\n" +
  "            \"label\": \"附件\",\n" +
  "            \"readable\": true,\n" +
  "            \"editable\": false\n" +
  "          }\n" +
  "        ]\n" +
  "      },\n" +
  "      \"approvalType\": 0,\n" +
  "      \"flowNodeNoAuditorType\": 0,\n" +
  "      \"flowNodeSelfAuditorType\": 1,\n" +
  "      \"multiInstanceApprovalType\": 0,\n" +
  "      \"formAuths\": [\n" +
  "        {\n" +
  "          \"name\": \"INPUT_616257020936327168\",\n" +
  "          \"type\": 0,\n" +
  "          \"label\": \"付款事由\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"MONEY_616257099650830336\",\n" +
  "          \"type\": 4,\n" +
  "          \"label\": \"付款总额\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"SELECT_616257240084516864\",\n" +
  "          \"type\": 5,\n" +
  "          \"label\": \"付款方式\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"DATE_616257444204515328\",\n" +
  "          \"type\": 7,\n" +
  "          \"label\": \"支付日期\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"INPUT_616257514945646592\",\n" +
  "          \"type\": 0,\n" +
  "          \"label\": \"支付对象\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"INPUT_616257561993154560\",\n" +
  "          \"type\": 0,\n" +
  "          \"label\": \"开户行\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"INPUT_616257595476283392\",\n" +
  "          \"type\": 0,\n" +
  "          \"label\": \"银行账户\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"TEXT_616257655337390080\",\n" +
  "          \"type\": 1,\n" +
  "          \"label\": \"备注\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"ATTACH_616257683552473088\",\n" +
  "          \"type\": 11,\n" +
  "          \"label\": \"附件\",\n" +
  "          \"readable\": true,\n" +
  "          \"editable\": false\n" +
  "        }\n" +
  "      ]\n" +
  "    }\n" +
  "  },\n" +
  "  \"flowWidgets\": [\n" +
  "    {\n" +
  "      \"name\": \"INPUT_616257020936327168\",\n" +
  "      \"type\": 0,\n" +
  "      \"label\": \"付款事由\",\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请输入\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"MONEY_616257099650830336\",\n" +
  "      \"type\": 4,\n" +
  "      \"comma\": true,\n" +
  "      \"label\": \"付款总额\",\n" +
  "      \"summary\": true,\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请输入金额\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"SELECT_616257240084516864\",\n" +
  "      \"type\": 5,\n" +
  "      \"label\": \"付款方式\",\n" +
  "      \"options\": [\n" +
  "        \"网银汇款\",\n" +
  "        \"电汇\",\n" +
  "        \"现金\",\n" +
  "        \"银行卡\",\n" +
  "        \"支票\",\n" +
  "        \"其他\"\n" +
  "      ],\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请选择\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"DATE_616257444204515328\",\n" +
  "      \"type\": 7,\n" +
  "      \"label\": \"支付日期\",\n" +
  "      \"format\": \"YYYY-MM-DD\",\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请选择日期\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"INPUT_616257514945646592\",\n" +
  "      \"type\": 0,\n" +
  "      \"label\": \"支付对象\",\n" +
  "      \"summary\": true,\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请输入\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"INPUT_616257561993154560\",\n" +
  "      \"type\": 0,\n" +
  "      \"label\": \"开户行\",\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请输入\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"INPUT_616257595476283392\",\n" +
  "      \"type\": 0,\n" +
  "      \"label\": \"银行账户\",\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请输入\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"TEXT_616257655337390080\",\n" +
  "      \"type\": 1,\n" +
  "      \"label\": \"备注\",\n" +
  "      \"placeholder\": \"请输入\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"ATTACH_616257683552473088\",\n" +
  "      \"type\": 11,\n" +
  "      \"label\": \"附件\"\n" +
  "    }\n" +
  "  ],\n" +
  "  \"workFlowDef\": {\n" +
  "    \"id\": \"1692376803982188545\",\n" +
  "    \"icon\": \"cash\",\n" +
  "    \"name\": \"付款申请\",\n" +
  "    \"groupId\": \"1691426200669958145\",\n" +
  "    \"cancelable\": 1,\n" +
  "    \"flowAdmins\": [\n" +
  "      {\n" +
  "        \"id\": \"staffId-renshibuzhang\",\n" +
  "        \"name\": \"红发\",\n" +
  "        \"type\": 2,\n" +
  "        \"adminId\": \"staffId-renshibuzhang\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"id\": \"staffId-jishubuzhang\",\n" +
  "        \"name\": \"路飞\",\n" +
  "        \"type\": 2,\n" +
  "        \"adminId\": \"staffId-jishubuzhang\"\n" +
  "      }\n" +
  "    ],\n" +
  "    \"flowAdminIds\": [\n" +
  "      \"staffId-renshibuzhang\",\n" +
  "      \"staffId-jishubuzhang\"\n" +
  "    ]\n" +
  "  },\n" +
  "  \"flowPermission\": {\n" +
  "    \"type\": 0\n" +
  "  },\n" +
  "  \"flowDefJson\": \"{\\\"nodeConfig\\\":{\\\"name\\\":\\\"发起人\\\",\\\"type\\\":0,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616256279471460352\\\",\\\"layer\\\":0,\\\"layerType\\\":0,\\\"assigneeType\\\":1}],\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616257855678320640\\\",\\\"layer\\\":0,\\\"layerType\\\":0,\\\"assigneeType\\\":2}],\\\"childNode\\\":{\\\"ccs\\\":[{\\\"rid\\\":\\\"616258163204689920\\\",\\\"ccType\\\":4,\\\"assignees\\\":[\\\"staffId-wangwu\\\"]}],\\\"name\\\":\\\"抄送人\\\",\\\"type\\\":2,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616257904571322368\\\",\\\"assignees\\\":[\\\"staffId-renshibuzhang\\\"],\\\"assigneeType\\\":4}],\\\"childNode\\\":null,\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":1,\\\"multiInstanceApprovalType\\\":0,\\\"formAuths\\\":[{\\\"name\\\":\\\"INPUT_616257020936327168\\\",\\\"type\\\":0,\\\"label\\\":\\\"付款事由\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_616257099650830336\\\",\\\"type\\\":4,\\\"label\\\":\\\"付款总额\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"SELECT_616257240084516864\\\",\\\"type\\\":5,\\\"label\\\":\\\"付款方式\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DATE_616257444204515328\\\",\\\"type\\\":7,\\\"label\\\":\\\"支付日期\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257514945646592\\\",\\\"type\\\":0,\\\"label\\\":\\\"支付对象\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257561993154560\\\",\\\"type\\\":0,\\\"label\\\":\\\"开户行\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257595476283392\\\",\\\"type\\\":0,\\\"label\\\":\\\"银行账户\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616257655337390080\\\",\\\"type\\\":1,\\\"label\\\":\\\"备注\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"ATTACH_616257683552473088\\\",\\\"type\\\":11,\\\"label\\\":\\\"附件\\\",\\\"readable\\\":true,\\\"editable\\\":false}]},\\\"formAuths\\\":[{\\\"name\\\":\\\"INPUT_616257020936327168\\\",\\\"type\\\":0,\\\"label\\\":\\\"付款事由\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_616257099650830336\\\",\\\"type\\\":4,\\\"label\\\":\\\"付款总额\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"SELECT_616257240084516864\\\",\\\"type\\\":5,\\\"label\\\":\\\"付款方式\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DATE_616257444204515328\\\",\\\"type\\\":7,\\\"label\\\":\\\"支付日期\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257514945646592\\\",\\\"type\\\":0,\\\"label\\\":\\\"支付对象\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257561993154560\\\",\\\"type\\\":0,\\\"label\\\":\\\"开户行\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257595476283392\\\",\\\"type\\\":0,\\\"label\\\":\\\"银行账户\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616257655337390080\\\",\\\"type\\\":1,\\\"label\\\":\\\"备注\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"ATTACH_616257683552473088\\\",\\\"type\\\":11,\\\"label\\\":\\\"附件\\\",\\\"readable\\\":true,\\\"editable\\\":false}]},\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":1,\\\"multiInstanceApprovalType\\\":0,\\\"formAuths\\\":[{\\\"name\\\":\\\"INPUT_616257020936327168\\\",\\\"type\\\":0,\\\"label\\\":\\\"付款事由\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_616257099650830336\\\",\\\"type\\\":4,\\\"label\\\":\\\"付款总额\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"SELECT_616257240084516864\\\",\\\"type\\\":5,\\\"label\\\":\\\"付款方式\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DATE_616257444204515328\\\",\\\"type\\\":7,\\\"label\\\":\\\"支付日期\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257514945646592\\\",\\\"type\\\":0,\\\"label\\\":\\\"支付对象\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257561993154560\\\",\\\"type\\\":0,\\\"label\\\":\\\"开户行\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257595476283392\\\",\\\"type\\\":0,\\\"label\\\":\\\"银行账户\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616257655337390080\\\",\\\"type\\\":1,\\\"label\\\":\\\"备注\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"ATTACH_616257683552473088\\\",\\\"type\\\":11,\\\"label\\\":\\\"附件\\\",\\\"readable\\\":true,\\\"editable\\\":false}]},\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":1,\\\"multiInstanceApprovalType\\\":0,\\\"formAuths\\\":[{\\\"name\\\":\\\"INPUT_616257020936327168\\\",\\\"type\\\":0,\\\"label\\\":\\\"付款事由\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_616257099650830336\\\",\\\"type\\\":4,\\\"label\\\":\\\"付款总额\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"SELECT_616257240084516864\\\",\\\"type\\\":5,\\\"label\\\":\\\"付款方式\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DATE_616257444204515328\\\",\\\"type\\\":7,\\\"label\\\":\\\"支付日期\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257514945646592\\\",\\\"type\\\":0,\\\"label\\\":\\\"支付对象\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257561993154560\\\",\\\"type\\\":0,\\\"label\\\":\\\"开户行\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616257595476283392\\\",\\\"type\\\":0,\\\"label\\\":\\\"银行账户\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616257655337390080\\\",\\\"type\\\":1,\\\"label\\\":\\\"备注\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"ATTACH_616257683552473088\\\",\\\"type\\\":11,\\\"label\\\":\\\"附件\\\",\\\"readable\\\":true,\\\"editable\\\":false}]}},\\\"flowWidgets\\\":[{\\\"name\\\":\\\"INPUT_616257020936327168\\\",\\\"type\\\":0,\\\"label\\\":\\\"付款事由\\\",\\\"required\\\":true,\\\"placeholder\\\":\\\"请输入\\\"},{\\\"name\\\":\\\"MONEY_616257099650830336\\\",\\\"type\\\":4,\\\"comma\\\":true,\\\"label\\\":\\\"付款总额\\\",\\\"summary\\\":true,\\\"required\\\":true,\\\"placeholder\\\":\\\"请输入金额\\\"},{\\\"name\\\":\\\"SELECT_616257240084516864\\\",\\\"type\\\":5,\\\"label\\\":\\\"付款方式\\\",\\\"options\\\":[\\\"网银汇款\\\",\\\"电汇\\\",\\\"现金\\\",\\\"银行卡\\\",\\\"支票\\\",\\\"其他\\\"],\\\"required\\\":true,\\\"placeholder\\\":\\\"请选择\\\"},{\\\"name\\\":\\\"DATE_616257444204515328\\\",\\\"type\\\":7,\\\"label\\\":\\\"支付日期\\\",\\\"format\\\":\\\"YYYY-MM-DD\\\",\\\"required\\\":true,\\\"placeholder\\\":\\\"请选择日期\\\"},{\\\"name\\\":\\\"INPUT_616257514945646592\\\",\\\"type\\\":0,\\\"label\\\":\\\"支付对象\\\",\\\"summary\\\":true,\\\"required\\\":true,\\\"placeholder\\\":\\\"请输入\\\"},{\\\"name\\\":\\\"INPUT_616257561993154560\\\",\\\"type\\\":0,\\\"label\\\":\\\"开户行\\\",\\\"required\\\":true,\\\"placeholder\\\":\\\"请输入\\\"},{\\\"name\\\":\\\"INPUT_616257595476283392\\\",\\\"type\\\":0,\\\"label\\\":\\\"银行账户\\\",\\\"required\\\":true,\\\"placeholder\\\":\\\"请输入\\\"},{\\\"name\\\":\\\"TEXT_616257655337390080\\\",\\\"type\\\":1,\\\"label\\\":\\\"备注\\\",\\\"placeholder\\\":\\\"请输入\\\"},{\\\"name\\\":\\\"ATTACH_616257683552473088\\\",\\\"type\\\":11,\\\"label\\\":\\\"附件\\\"}],\\\"workFlowDef\\\":{\\\"id\\\":\\\"1692376803982188545\\\",\\\"icon\\\":\\\"cash\\\",\\\"name\\\":\\\"付款申请\\\",\\\"groupId\\\":\\\"1691426200669958145\\\",\\\"cancelable\\\":1,\\\"flowAdmins\\\":[{\\\"id\\\":\\\"staffId-renshibuzhang\\\",\\\"name\\\":\\\"红发\\\",\\\"type\\\":2,\\\"adminId\\\":\\\"staffId-renshibuzhang\\\"},{\\\"id\\\":\\\"staffId-jishubuzhang\\\",\\\"name\\\":\\\"路飞\\\",\\\"type\\\":2,\\\"adminId\\\":\\\"staffId-jishubuzhang\\\"}],\\\"flowAdminIds\\\":[\\\"staffId-renshibuzhang\\\",\\\"staffId-jishubuzhang\\\"]},\\\"flowPermission\\\":{\\\"type\\\":0}}\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_52
let jsonconfig_text_52 : String = "{\n" +
  "  \"nodeConfig\": {\n" +
  "    \"name\": \"发起人\",\n" +
  "    \"type\": 0,\n" +
  "    \"childNode\": {\n" +
  "      \"name\": \"路由\",\n" +
  "      \"type\": 4,\n" +
  "      \"childNode\": {\n" +
  "        \"name\": \"路由\",\n" +
  "        \"type\": 4,\n" +
  "        \"childNode\": null,\n" +
  "        \"conditionNodes\": [\n" +
  "          {\n" +
  "            \"name\": \"条件1\",\n" +
  "            \"type\": 3,\n" +
  "            \"childNode\": {\n" +
  "              \"name\": \"审核人\",\n" +
  "              \"type\": 1,\n" +
  "              \"assignees\": [\n" +
  "                {\n" +
  "                  \"rid\": \"616505867981819904\",\n" +
  "                  \"assignees\": [\n" +
  "                    \"staffId-wangwu\"\n" +
  "                  ],\n" +
  "                  \"assigneeType\": 4\n" +
  "                }\n" +
  "              ],\n" +
  "              \"childNode\": null,\n" +
  "              \"formAuths\": [\n" +
  "                {\n" +
  "                  \"name\": \"STAFF_619452713050050560\",\n" +
  "                  \"type\": 13,\n" +
  "                  \"label\": \"姓名\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"DEPT_619452724290785280\",\n" +
  "                  \"type\": 12,\n" +
  "                  \"label\": \"所属部门\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"INPUT_616504198044848128\",\n" +
  "                  \"type\": 0,\n" +
  "                  \"label\": \"岗位名称\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"TEXT_616504235097329664\",\n" +
  "                  \"type\": 1,\n" +
  "                  \"label\": \"调薪原因\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"MONEY_619453193822146560\",\n" +
  "                  \"type\": 4,\n" +
  "                  \"label\": \"原基本工资\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"MONEY_619453202672128000\",\n" +
  "                  \"type\": 4,\n" +
  "                  \"label\": \"调整后基本工资\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                }\n" +
  "              ],\n" +
  "              \"approvalType\": 0,\n" +
  "              \"flowNodeNoAuditorType\": 0,\n" +
  "              \"flowNodeSelfAuditorType\": 1,\n" +
  "              \"multiInstanceApprovalType\": 0\n" +
  "            },\n" +
  "            \"priorityLevel\": 1,\n" +
  "            \"conditionGroups\": [\n" +
  "              {\n" +
  "                \"id\": \"619453602963918848\",\n" +
  "                \"conditions\": [\n" +
  "                  {\n" +
  "                    \"id\": \"619453602963918849\",\n" +
  "                    \"val\": 30000,\n" +
  "                    \"varName\": \"MONEY_619453202672128000\",\n" +
  "                    \"operator\": 3,\n" +
  "                    \"operators\": [\n" +
  "                      0,\n" +
  "                      1,\n" +
  "                      2,\n" +
  "                      3,\n" +
  "                      4,\n" +
  "                      5\n" +
  "                    ]\n" +
  "                  }\n" +
  "                ]\n" +
  "              }\n" +
  "            ],\n" +
  "            \"conditionExpression\": \"\u{24}{(MONEY_619453202672128000<=30000)}\"\n" +
  "          },\n" +
  "          {\n" +
  "            \"name\": \"条件2\",\n" +
  "            \"type\": 3,\n" +
  "            \"childNode\": {\n" +
  "              \"name\": \"审核人\",\n" +
  "              \"type\": 1,\n" +
  "              \"assignees\": [\n" +
  "                {\n" +
  "                  \"rid\": \"618280300396417024\",\n" +
  "                  \"roles\": [\n" +
  "                    \"ADMIN\"\n" +
  "                  ],\n" +
  "                  \"assigneeType\": 3\n" +
  "                }\n" +
  "              ],\n" +
  "              \"childNode\": null,\n" +
  "              \"formAuths\": [\n" +
  "                {\n" +
  "                  \"name\": \"STAFF_619452713050050560\",\n" +
  "                  \"type\": 13,\n" +
  "                  \"label\": \"姓名\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"DEPT_619452724290785280\",\n" +
  "                  \"type\": 12,\n" +
  "                  \"label\": \"所属部门\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"INPUT_616504198044848128\",\n" +
  "                  \"type\": 0,\n" +
  "                  \"label\": \"岗位名称\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"TEXT_616504235097329664\",\n" +
  "                  \"type\": 1,\n" +
  "                  \"label\": \"调薪原因\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"MONEY_619453193822146560\",\n" +
  "                  \"type\": 4,\n" +
  "                  \"label\": \"原基本工资\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"MONEY_619453202672128000\",\n" +
  "                  \"type\": 4,\n" +
  "                  \"label\": \"调整后基本工资\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                }\n" +
  "              ],\n" +
  "              \"approvalType\": 0,\n" +
  "              \"flowNodeNoAuditorType\": 0,\n" +
  "              \"flowNodeSelfAuditorType\": 0,\n" +
  "              \"multiInstanceApprovalType\": 0\n" +
  "            },\n" +
  "            \"priorityLevel\": 2,\n" +
  "            \"conditionGroups\": []\n" +
  "          }\n" +
  "        ]\n" +
  "      },\n" +
  "      \"conditionNodes\": [\n" +
  "        {\n" +
  "          \"name\": \"条件1\",\n" +
  "          \"type\": 3,\n" +
  "          \"childNode\": {\n" +
  "            \"name\": \"审核人\",\n" +
  "            \"type\": 1,\n" +
  "            \"assignees\": [\n" +
  "              {\n" +
  "                \"rid\": \"616505717985120256\",\n" +
  "                \"assignees\": [\n" +
  "                  \"staffId-caiwubuzhang\"\n" +
  "                ],\n" +
  "                \"assigneeType\": 4\n" +
  "              }\n" +
  "            ],\n" +
  "            \"childNode\": {\n" +
  "              \"name\": \"路由\",\n" +
  "              \"type\": 4,\n" +
  "              \"childNode\": null,\n" +
  "              \"conditionNodes\": [\n" +
  "                {\n" +
  "                  \"name\": \"条件1\",\n" +
  "                  \"type\": 3,\n" +
  "                  \"childNode\": {\n" +
  "                    \"name\": \"审核人\",\n" +
  "                    \"type\": 1,\n" +
  "                    \"assignees\": [\n" +
  "                      {\n" +
  "                        \"rid\": \"618627046775459840\",\n" +
  "                        \"layerType\": 0,\n" +
  "                        \"assigneeType\": 0\n" +
  "                      }\n" +
  "                    ],\n" +
  "                    \"childNode\": null,\n" +
  "                    \"formAuths\": [\n" +
  "                      {\n" +
  "                        \"name\": \"STAFF_619452713050050560\",\n" +
  "                        \"type\": 13,\n" +
  "                        \"label\": \"姓名\",\n" +
  "                        \"readable\": true,\n" +
  "                        \"editable\": false\n" +
  "                      },\n" +
  "                      {\n" +
  "                        \"name\": \"DEPT_619452724290785280\",\n" +
  "                        \"type\": 12,\n" +
  "                        \"label\": \"所属部门\",\n" +
  "                        \"readable\": true,\n" +
  "                        \"editable\": false\n" +
  "                      },\n" +
  "                      {\n" +
  "                        \"name\": \"INPUT_616504198044848128\",\n" +
  "                        \"type\": 0,\n" +
  "                        \"label\": \"岗位名称\",\n" +
  "                        \"readable\": true,\n" +
  "                        \"editable\": false\n" +
  "                      },\n" +
  "                      {\n" +
  "                        \"name\": \"TEXT_616504235097329664\",\n" +
  "                        \"type\": 1,\n" +
  "                        \"label\": \"调薪原因\",\n" +
  "                        \"readable\": true,\n" +
  "                        \"editable\": false\n" +
  "                      },\n" +
  "                      {\n" +
  "                        \"name\": \"MONEY_619453193822146560\",\n" +
  "                        \"type\": 4,\n" +
  "                        \"label\": \"原基本工资\",\n" +
  "                        \"readable\": true,\n" +
  "                        \"editable\": false\n" +
  "                      },\n" +
  "                      {\n" +
  "                        \"name\": \"MONEY_619453202672128000\",\n" +
  "                        \"type\": 4,\n" +
  "                        \"label\": \"调整后基本工资\",\n" +
  "                        \"readable\": true,\n" +
  "                        \"editable\": false\n" +
  "                      }\n" +
  "                    ],\n" +
  "                    \"approvalType\": 2,\n" +
  "                    \"flowNodeNoAuditorType\": 0,\n" +
  "                    \"flowNodeSelfAuditorType\": 0,\n" +
  "                    \"multiInstanceApprovalType\": 0\n" +
  "                  },\n" +
  "                  \"priorityLevel\": 1,\n" +
  "                  \"conditionGroups\": [\n" +
  "                    {\n" +
  "                      \"id\": \"619453526912798720\",\n" +
  "                      \"conditions\": [\n" +
  "                        {\n" +
  "                          \"id\": \"619453526916993024\",\n" +
  "                          \"val\": 50000,\n" +
  "                          \"varName\": \"MONEY_619453202672128000\",\n" +
  "                          \"operator\": 4,\n" +
  "                          \"operators\": [\n" +
  "                            0,\n" +
  "                            1,\n" +
  "                            2,\n" +
  "                            3,\n" +
  "                            4,\n" +
  "                            5\n" +
  "                          ]\n" +
  "                        }\n" +
  "                      ]\n" +
  "                    }\n" +
  "                  ],\n" +
  "                  \"conditionExpression\": \"\u{24}{(MONEY_619453202672128000>50000)}\"\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"条件2\",\n" +
  "                  \"type\": 3,\n" +
  "                  \"childNode\": null,\n" +
  "                  \"priorityLevel\": 2,\n" +
  "                  \"conditionGroups\": []\n" +
  "                }\n" +
  "              ]\n" +
  "            },\n" +
  "            \"formAuths\": [\n" +
  "              {\n" +
  "                \"name\": \"STAFF_619452713050050560\",\n" +
  "                \"type\": 13,\n" +
  "                \"label\": \"姓名\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"DEPT_619452724290785280\",\n" +
  "                \"type\": 12,\n" +
  "                \"label\": \"所属部门\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"INPUT_616504198044848128\",\n" +
  "                \"type\": 0,\n" +
  "                \"label\": \"岗位名称\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"TEXT_616504235097329664\",\n" +
  "                \"type\": 1,\n" +
  "                \"label\": \"调薪原因\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_619453193822146560\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"原基本工资\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_619453202672128000\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"调整后基本工资\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              }\n" +
  "            ],\n" +
  "            \"approvalType\": 0,\n" +
  "            \"flowNodeNoAuditorType\": 0,\n" +
  "            \"flowNodeSelfAuditorType\": 1,\n" +
  "            \"multiInstanceApprovalType\": 0\n" +
  "          },\n" +
  "          \"priorityLevel\": 1,\n" +
  "          \"conditionGroups\": [\n" +
  "            {\n" +
  "              \"id\": \"616504643421212672\",\n" +
  "              \"conditions\": [\n" +
  "                {\n" +
  "                  \"id\": \"616504643421212673\",\n" +
  "                  \"val\": [\n" +
  "                    \"depId-caiwu\"\n" +
  "                  ],\n" +
  "                  \"varName\": \"DEPT_619452724290785280\",\n" +
  "                  \"operator\": 20,\n" +
  "                  \"operators\": [\n" +
  "                    20,\n" +
  "                    21\n" +
  "                  ]\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          ],\n" +
  "          \"conditionExpression\": \"\u{24}{(fx.has0(DEPT_619452724290785280,\\\"depId-caiwu\\\"))}\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"条件2\",\n" +
  "          \"type\": 3,\n" +
  "          \"childNode\": {\n" +
  "            \"name\": \"审核人\",\n" +
  "            \"type\": 1,\n" +
  "            \"assignees\": [\n" +
  "              {\n" +
  "                \"rid\": \"616506023829573632\",\n" +
  "                \"layer\": 0,\n" +
  "                \"layerType\": 0,\n" +
  "                \"assigneeType\": 2\n" +
  "              }\n" +
  "            ],\n" +
  "            \"childNode\": {\n" +
  "              \"name\": \"审核人\",\n" +
  "              \"type\": 1,\n" +
  "              \"assignees\": [\n" +
  "                {\n" +
  "                  \"rid\": \"616505970100539392\",\n" +
  "                  \"assignees\": [\n" +
  "                    \"staffId-jishubuzhang\"\n" +
  "                  ],\n" +
  "                  \"assigneeType\": 4\n" +
  "                }\n" +
  "              ],\n" +
  "              \"childNode\": null,\n" +
  "              \"formAuths\": [\n" +
  "                {\n" +
  "                  \"name\": \"STAFF_619452713050050560\",\n" +
  "                  \"type\": 13,\n" +
  "                  \"label\": \"姓名\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"DEPT_619452724290785280\",\n" +
  "                  \"type\": 12,\n" +
  "                  \"label\": \"所属部门\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"INPUT_616504198044848128\",\n" +
  "                  \"type\": 0,\n" +
  "                  \"label\": \"岗位名称\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"TEXT_616504235097329664\",\n" +
  "                  \"type\": 1,\n" +
  "                  \"label\": \"调薪原因\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"MONEY_619453193822146560\",\n" +
  "                  \"type\": 4,\n" +
  "                  \"label\": \"原基本工资\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                },\n" +
  "                {\n" +
  "                  \"name\": \"MONEY_619453202672128000\",\n" +
  "                  \"type\": 4,\n" +
  "                  \"label\": \"调整后基本工资\",\n" +
  "                  \"readable\": true,\n" +
  "                  \"editable\": false\n" +
  "                }\n" +
  "              ],\n" +
  "              \"approvalType\": 0,\n" +
  "              \"flowNodeNoAuditorType\": 0,\n" +
  "              \"flowNodeSelfAuditorType\": 1,\n" +
  "              \"multiInstanceApprovalType\": 0\n" +
  "            },\n" +
  "            \"formAuths\": [\n" +
  "              {\n" +
  "                \"name\": \"STAFF_619452713050050560\",\n" +
  "                \"type\": 13,\n" +
  "                \"label\": \"姓名\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"DEPT_619452724290785280\",\n" +
  "                \"type\": 12,\n" +
  "                \"label\": \"所属部门\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"INPUT_616504198044848128\",\n" +
  "                \"type\": 0,\n" +
  "                \"label\": \"岗位名称\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"TEXT_616504235097329664\",\n" +
  "                \"type\": 1,\n" +
  "                \"label\": \"调薪原因\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_619453193822146560\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"原基本工资\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_619453202672128000\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"调整后基本工资\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              }\n" +
  "            ],\n" +
  "            \"approvalType\": 0,\n" +
  "            \"flowNodeNoAuditorType\": 0,\n" +
  "            \"flowNodeSelfAuditorType\": 1,\n" +
  "            \"multiInstanceApprovalType\": 1\n" +
  "          },\n" +
  "          \"priorityLevel\": 2,\n" +
  "          \"conditionGroups\": [\n" +
  "            {\n" +
  "              \"id\": \"616504758127038464\",\n" +
  "              \"conditions\": [\n" +
  "                {\n" +
  "                  \"id\": \"616504758127038465\",\n" +
  "                  \"val\": [\n" +
  "                    \"depId-jishu\"\n" +
  "                  ],\n" +
  "                  \"varName\": \"DEPT_619452724290785280\",\n" +
  "                  \"operator\": 20,\n" +
  "                  \"operators\": [\n" +
  "                    20,\n" +
  "                    21\n" +
  "                  ]\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          ],\n" +
  "          \"conditionExpression\": \"\u{24}{(fx.has0(DEPT_619452724290785280,\\\"depId-jishu\\\"))}\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"条件3\",\n" +
  "          \"type\": 3,\n" +
  "          \"childNode\": {\n" +
  "            \"name\": \"审核人\",\n" +
  "            \"type\": 1,\n" +
  "            \"assignees\": [\n" +
  "              {\n" +
  "                \"rid\": \"616506213076570112\",\n" +
  "                \"assignees\": [\n" +
  "                  \"staffId-caiwubuzhang\",\n" +
  "                  \"staffId-jishubuzhang\"\n" +
  "                ],\n" +
  "                \"assigneeType\": 4\n" +
  "              }\n" +
  "            ],\n" +
  "            \"childNode\": null,\n" +
  "            \"formAuths\": [\n" +
  "              {\n" +
  "                \"name\": \"STAFF_619452713050050560\",\n" +
  "                \"type\": 13,\n" +
  "                \"label\": \"姓名\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"DEPT_619452724290785280\",\n" +
  "                \"type\": 12,\n" +
  "                \"label\": \"所属部门\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"INPUT_616504198044848128\",\n" +
  "                \"type\": 0,\n" +
  "                \"label\": \"岗位名称\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"TEXT_616504235097329664\",\n" +
  "                \"type\": 1,\n" +
  "                \"label\": \"调薪原因\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_619453193822146560\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"原基本工资\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_619453202672128000\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"调整后基本工资\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              }\n" +
  "            ],\n" +
  "            \"approvalType\": 0,\n" +
  "            \"flowNodeNoAuditorType\": 0,\n" +
  "            \"flowNodeSelfAuditorType\": 1,\n" +
  "            \"multiInstanceApprovalType\": 0\n" +
  "          },\n" +
  "          \"conditionList\": [],\n" +
  "          \"priorityLevel\": 3,\n" +
  "          \"conditionGroups\": [\n" +
  "            {\n" +
  "              \"id\": \"616505628319289344\",\n" +
  "              \"conditions\": [\n" +
  "                {\n" +
  "                  \"id\": \"616505628323483648\",\n" +
  "                  \"val\": [\n" +
  "                    \"depId-renshi\"\n" +
  "                  ],\n" +
  "                  \"varName\": \"DEPT_619452724290785280\",\n" +
  "                  \"operator\": 20,\n" +
  "                  \"operators\": [\n" +
  "                    20,\n" +
  "                    21\n" +
  "                  ]\n" +
  "                }\n" +
  "              ]\n" +
  "            }\n" +
  "          ],\n" +
  "          \"conditionExpression\": \"\u{24}{(fx.has0(DEPT_619452724290785280,\\\"depId-renshi\\\"))}\"\n" +
  "        },\n" +
  "        {\n" +
  "          \"name\": \"条件4\",\n" +
  "          \"type\": 3,\n" +
  "          \"childNode\": {\n" +
  "            \"name\": \"审核人\",\n" +
  "            \"type\": 1,\n" +
  "            \"assignees\": [\n" +
  "              {\n" +
  "                \"rid\": \"616506316512301056\",\n" +
  "                \"assigneeType\": 7\n" +
  "              }\n" +
  "            ],\n" +
  "            \"childNode\": null,\n" +
  "            \"formAuths\": [\n" +
  "              {\n" +
  "                \"name\": \"STAFF_619452713050050560\",\n" +
  "                \"type\": 13,\n" +
  "                \"label\": \"姓名\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"DEPT_619452724290785280\",\n" +
  "                \"type\": 12,\n" +
  "                \"label\": \"所属部门\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"INPUT_616504198044848128\",\n" +
  "                \"type\": 0,\n" +
  "                \"label\": \"岗位名称\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"TEXT_616504235097329664\",\n" +
  "                \"type\": 1,\n" +
  "                \"label\": \"调薪原因\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_619453193822146560\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"原基本工资\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"name\": \"MONEY_619453202672128000\",\n" +
  "                \"type\": 4,\n" +
  "                \"label\": \"调整后基本工资\",\n" +
  "                \"readable\": true,\n" +
  "                \"editable\": false\n" +
  "              }\n" +
  "            ],\n" +
  "            \"approvalType\": 0,\n" +
  "            \"flowNodeNoAuditorType\": 0,\n" +
  "            \"flowNodeSelfAuditorType\": 3,\n" +
  "            \"multiInstanceApprovalType\": 1\n" +
  "          },\n" +
  "          \"conditionList\": [],\n" +
  "          \"priorityLevel\": 4\n" +
  "        }\n" +
  "      ]\n" +
  "    }\n" +
  "  },\n" +
  "  \"flowWidgets\": [\n" +
  "    {\n" +
  "      \"name\": \"STAFF_619452713050050560\",\n" +
  "      \"type\": 13,\n" +
  "      \"label\": \"姓名\",\n" +
  "      \"summary\": true,\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请选择\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"DEPT_619452724290785280\",\n" +
  "      \"type\": 12,\n" +
  "      \"label\": \"所属部门\",\n" +
  "      \"summary\": true,\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请选择\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"INPUT_616504198044848128\",\n" +
  "      \"type\": 0,\n" +
  "      \"label\": \"岗位名称\",\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请输入\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"TEXT_616504235097329664\",\n" +
  "      \"type\": 1,\n" +
  "      \"label\": \"调薪原因\",\n" +
  "      \"required\": false,\n" +
  "      \"placeholder\": \"请输入\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"MONEY_619453193822146560\",\n" +
  "      \"type\": 4,\n" +
  "      \"label\": \"原基本工资\",\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请输入金额\"\n" +
  "    },\n" +
  "    {\n" +
  "      \"name\": \"MONEY_619453202672128000\",\n" +
  "      \"type\": 4,\n" +
  "      \"comma\": true,\n" +
  "      \"label\": \"调整后基本工资\",\n" +
  "      \"locale\": true,\n" +
  "      \"summary\": true,\n" +
  "      \"required\": true,\n" +
  "      \"placeholder\": \"请输入金额\"\n" +
  "    }\n" +
  "  ],\n" +
  "  \"workFlowDef\": {\n" +
  "    \"id\": \"1729120512984080385\",\n" +
  "    \"icon\": \"cash\",\n" +
  "    \"name\": \"调薪\",\n" +
  "    \"groupId\": \"1691356141171798018\",\n" +
  "    \"cancelable\": 1,\n" +
  "    \"flowAdmins\": [\n" +
  "      {\n" +
  "        \"id\": \"staffId-renshibuzhang\",\n" +
  "        \"name\": \"红发\",\n" +
  "        \"type\": 2,\n" +
  "        \"adminId\": \"staffId-renshibuzhang\"\n" +
  "      },\n" +
  "      {\n" +
  "        \"id\": \"staffId-jishubuzhang\",\n" +
  "        \"name\": \"路飞\",\n" +
  "        \"type\": 2,\n" +
  "        \"adminId\": \"staffId-jishubuzhang\"\n" +
  "      }\n" +
  "    ],\n" +
  "    \"flowAdminIds\": [\n" +
  "      \"staffId-renshibuzhang\",\n" +
  "      \"staffId-jishubuzhang\"\n" +
  "    ]\n" +
  "  },\n" +
  "  \"flowPermission\": {\n" +
  "    \"type\": 0\n" +
  "  },\n" +
  "  \"flowDefJson\": \"{\\\"nodeConfig\\\":{\\\"name\\\":\\\"发起人\\\",\\\"type\\\":0,\\\"childNode\\\":{\\\"name\\\":\\\"路由\\\",\\\"type\\\":4,\\\"childNode\\\":{\\\"name\\\":\\\"路由\\\",\\\"type\\\":4,\\\"childNode\\\":null,\\\"conditionNodes\\\":[{\\\"name\\\":\\\"条件1\\\",\\\"type\\\":3,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616505867981819904\\\",\\\"assignees\\\":[\\\"staffId-wangwu\\\"],\\\"assigneeType\\\":4}],\\\"childNode\\\":null,\\\"formAuths\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"label\\\":\\\"调整后基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false}],\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":1,\\\"multiInstanceApprovalType\\\":0},\\\"priorityLevel\\\":1,\\\"conditionGroups\\\":[{\\\"id\\\":\\\"619453602963918848\\\",\\\"conditions\\\":[{\\\"id\\\":\\\"619453602963918849\\\",\\\"val\\\":30000,\\\"varName\\\":\\\"MONEY_619453202672128000\\\",\\\"operator\\\":3,\\\"operators\\\":[0,1,2,3,4,5]}]}],\\\"conditionExpression\\\":\\\"\u{24}{(MONEY_619453202672128000<=30000)}\\\"},{\\\"name\\\":\\\"条件2\\\",\\\"type\\\":3,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"618280300396417024\\\",\\\"roles\\\":[\\\"ADMIN\\\"],\\\"assigneeType\\\":3}],\\\"childNode\\\":null,\\\"formAuths\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"label\\\":\\\"调整后基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false}],\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":0,\\\"multiInstanceApprovalType\\\":0},\\\"priorityLevel\\\":2,\\\"conditionGroups\\\":[]}]},\\\"conditionNodes\\\":[{\\\"name\\\":\\\"条件1\\\",\\\"type\\\":3,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616505717985120256\\\",\\\"assignees\\\":[\\\"staffId-caiwubuzhang\\\"],\\\"assigneeType\\\":4}],\\\"childNode\\\":{\\\"name\\\":\\\"路由\\\",\\\"type\\\":4,\\\"childNode\\\":null,\\\"conditionNodes\\\":[{\\\"name\\\":\\\"条件1\\\",\\\"type\\\":3,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"618627046775459840\\\",\\\"layerType\\\":0,\\\"assigneeType\\\":0}],\\\"childNode\\\":null,\\\"formAuths\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"label\\\":\\\"调整后基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false}],\\\"approvalType\\\":2,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":0,\\\"multiInstanceApprovalType\\\":0},\\\"priorityLevel\\\":1,\\\"conditionGroups\\\":[{\\\"id\\\":\\\"619453526912798720\\\",\\\"conditions\\\":[{\\\"id\\\":\\\"619453526916993024\\\",\\\"val\\\":50000,\\\"varName\\\":\\\"MONEY_619453202672128000\\\",\\\"operator\\\":4,\\\"operators\\\":[0,1,2,3,4,5]}]}],\\\"conditionExpression\\\":\\\"\u{24}{(MONEY_619453202672128000>50000)}\\\"},{\\\"name\\\":\\\"条件2\\\",\\\"type\\\":3,\\\"childNode\\\":null,\\\"priorityLevel\\\":2,\\\"conditionGroups\\\":[]}]},\\\"formAuths\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"label\\\":\\\"调整后基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false}],\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":1,\\\"multiInstanceApprovalType\\\":0},\\\"priorityLevel\\\":1,\\\"conditionGroups\\\":[{\\\"id\\\":\\\"616504643421212672\\\",\\\"conditions\\\":[{\\\"id\\\":\\\"616504643421212673\\\",\\\"val\\\":[\\\"depId-caiwu\\\"],\\\"varName\\\":\\\"DEPT_619452724290785280\\\",\\\"operator\\\":20,\\\"operators\\\":[20,21]}]}],\\\"conditionExpression\\\":\\\"\u{24}{(fx.has0(DEPT_619452724290785280,\\\\\\\"depId-caiwu\\\\\\\"))}\\\"},{\\\"name\\\":\\\"条件2\\\",\\\"type\\\":3,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616506023829573632\\\",\\\"layer\\\":0,\\\"layerType\\\":0,\\\"assigneeType\\\":2}],\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616505970100539392\\\",\\\"assignees\\\":[\\\"staffId-jishubuzhang\\\"],\\\"assigneeType\\\":4}],\\\"childNode\\\":null,\\\"formAuths\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"label\\\":\\\"调整后基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false}],\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":1,\\\"multiInstanceApprovalType\\\":0},\\\"formAuths\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"label\\\":\\\"调整后基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false}],\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":1,\\\"multiInstanceApprovalType\\\":1},\\\"priorityLevel\\\":2,\\\"conditionGroups\\\":[{\\\"id\\\":\\\"616504758127038464\\\",\\\"conditions\\\":[{\\\"id\\\":\\\"616504758127038465\\\",\\\"val\\\":[\\\"depId-jishu\\\"],\\\"varName\\\":\\\"DEPT_619452724290785280\\\",\\\"operator\\\":20,\\\"operators\\\":[20,21]}]}],\\\"conditionExpression\\\":\\\"\u{24}{(fx.has0(DEPT_619452724290785280,\\\\\\\"depId-jishu\\\\\\\"))}\\\"},{\\\"name\\\":\\\"条件3\\\",\\\"type\\\":3,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616506213076570112\\\",\\\"assignees\\\":[\\\"staffId-caiwubuzhang\\\",\\\"staffId-jishubuzhang\\\"],\\\"assigneeType\\\":4}],\\\"childNode\\\":null,\\\"formAuths\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"label\\\":\\\"调整后基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false}],\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":1,\\\"multiInstanceApprovalType\\\":0},\\\"conditionList\\\":[],\\\"priorityLevel\\\":3,\\\"conditionGroups\\\":[{\\\"id\\\":\\\"616505628319289344\\\",\\\"conditions\\\":[{\\\"id\\\":\\\"616505628323483648\\\",\\\"val\\\":[\\\"depId-renshi\\\"],\\\"varName\\\":\\\"DEPT_619452724290785280\\\",\\\"operator\\\":20,\\\"operators\\\":[20,21]}]}],\\\"conditionExpression\\\":\\\"\u{24}{(fx.has0(DEPT_619452724290785280,\\\\\\\"depId-renshi\\\\\\\"))}\\\"},{\\\"name\\\":\\\"条件4\\\",\\\"type\\\":3,\\\"childNode\\\":{\\\"name\\\":\\\"审核人\\\",\\\"type\\\":1,\\\"assignees\\\":[{\\\"rid\\\":\\\"616506316512301056\\\",\\\"assigneeType\\\":7}],\\\"childNode\\\":null,\\\"formAuths\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"label\\\":\\\"调整后基本工资\\\",\\\"readable\\\":true,\\\"editable\\\":false}],\\\"approvalType\\\":0,\\\"flowNodeNoAuditorType\\\":0,\\\"flowNodeSelfAuditorType\\\":3,\\\"multiInstanceApprovalType\\\":1},\\\"conditionList\\\":[],\\\"priorityLevel\\\":4}]}},\\\"flowWidgets\\\":[{\\\"name\\\":\\\"STAFF_619452713050050560\\\",\\\"type\\\":13,\\\"label\\\":\\\"姓名\\\",\\\"summary\\\":true,\\\"required\\\":true,\\\"placeholder\\\":\\\"请选择\\\"},{\\\"name\\\":\\\"DEPT_619452724290785280\\\",\\\"type\\\":12,\\\"label\\\":\\\"所属部门\\\",\\\"summary\\\":true,\\\"required\\\":true,\\\"placeholder\\\":\\\"请选择\\\"},{\\\"name\\\":\\\"INPUT_616504198044848128\\\",\\\"type\\\":0,\\\"label\\\":\\\"岗位名称\\\",\\\"required\\\":true,\\\"placeholder\\\":\\\"请输入\\\"},{\\\"name\\\":\\\"TEXT_616504235097329664\\\",\\\"type\\\":1,\\\"label\\\":\\\"调薪原因\\\",\\\"required\\\":false,\\\"placeholder\\\":\\\"请输入\\\"},{\\\"name\\\":\\\"MONEY_619453193822146560\\\",\\\"type\\\":4,\\\"label\\\":\\\"原基本工资\\\",\\\"required\\\":true,\\\"placeholder\\\":\\\"请输入金额\\\"},{\\\"name\\\":\\\"MONEY_619453202672128000\\\",\\\"type\\\":4,\\\"comma\\\":true,\\\"label\\\":\\\"调整后基本工资\\\",\\\"locale\\\":true,\\\"summary\\\":true,\\\"required\\\":true,\\\"placeholder\\\":\\\"请输入金额\\\"}],\\\"workFlowDef\\\":{\\\"id\\\":\\\"1729120512984080385\\\",\\\"icon\\\":\\\"cash\\\",\\\"name\\\":\\\"调薪\\\",\\\"groupId\\\":\\\"1691356141171798018\\\",\\\"cancelable\\\":1,\\\"flowAdmins\\\":[{\\\"id\\\":\\\"staffId-renshibuzhang\\\",\\\"name\\\":\\\"红发\\\",\\\"type\\\":2,\\\"adminId\\\":\\\"staffId-renshibuzhang\\\"},{\\\"id\\\":\\\"staffId-jishubuzhang\\\",\\\"name\\\":\\\"路飞\\\",\\\"type\\\":2,\\\"adminId\\\":\\\"staffId-jishubuzhang\\\"}],\\\"flowAdminIds\\\":[\\\"staffId-renshibuzhang\\\",\\\"staffId-jishubuzhang\\\"]},\\\"flowPermission\\\":{\\\"type\\\":0}}\"\n" +
  "}"

///|
///文本常量 jsonconfig_text_53
let jsonconfig_text_53 : String = "{\n" +
  "  \"startNode\": {\n" +
  "    \"id\": \"start\",\n" +
  "    \"name\": \"启动人\",\n" +
  "    \"nodeType\": \"start\",\n" +
  "    \"label\": \"Starter\",\n" +
  "    \"childNode\": {\n" +
  "      \"nodeType\": \"approver\",\n" +
  "      \"id\": \"2324fb89-394f-4fa0-a5a5-10dc7306cc94\",\n" +
  "      \"name\": \"审批人\",\n" +
  "      \"childNode\": {\n" +
  "        \"id\": \"bc96c847-9dbf-4d01-876c-94cb5c234379\",\n" +
  "        \"nodeType\": \"route\",\n" +
  "        \"nodeKind\": \"route\",\n" +
  "        \"conditionNodeList\": [\n" +
  "          {\n" +
  "            \"id\": \"f65e1ddf-220d-496d-8de3-16fdd56d2219\",\n" +
  "            \"nodeType\": \"condition\",\n" +
  "            \"name\": \"条件1\",\n" +
  "            \"childNode\": {\n" +
  "              \"nodeType\": \"audit\",\n" +
  "              \"id\": \"c943d0bf-3543-410a-9a75-1b006b99f654\",\n" +
  "              \"name\": \"办理人\"\n" +
  "            }\n" +
  "          },\n" +
  "          {\n" +
  "            \"id\": \"88a6610f-2ed2-48d4-bcf4-53e8f61b164b\",\n" +
  "            \"nodeType\": \"condition\",\n" +
  "            \"name\": \"条件2\",\n" +
  "            \"childNode\": {\n" +
  "              \"nodeType\": \"notifier\",\n" +
  "              \"id\": \"68187b5e-55d8-4f08-8b16-3702090e1eaf\",\n" +
  "              \"name\": \"抄送人\"\n" +
  "            }\n" +
  "          }\n" +
  "        ],\n" +
  "        \"name\": \"条件分支\",\n" +
  "        \"childNode\": {\n" +
  "          \"nodeType\": \"notifier\",\n" +
  "          \"id\": \"3f1d31e5-6f12-4e05-8518-bebfeeede702\",\n" +
  "          \"name\": \"抄送人\"\n" +
  "        }\n" +
  "      }\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  ""

///|
/// `json-config` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn jsonconfig_corpus_items() -> Array[JsonConfigCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/mcp/sequential-thinking.json",
      rel_path: "nop/ai/mcp/sequential-thinking.json",
      sha256: "c00a3defea744a6469307ba64239c857bcfc8ce66e6e35e7f5f3282d371e20a9",
      text: jsonconfig_text_0,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/mcp/think_and_plan.json",
      rel_path: "nop/ai/mcp/think_and_plan.json",
      sha256: "4e38f49f0d92e03a79eae7f7dda5a86507adb55a927a711c0dc75140303520da",
      text: jsonconfig_text_1,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/nop/ai/model/_module-meta.json",
      rel_path: "nop/ai/model/_module-meta.json",
      sha256: "96f363d373c8313d0f5fbd8ac6821a8476ea29b3816feaa9315ef63c1476fbe7",
      text: jsonconfig_text_2,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/nop/ai/model/module-meta.json",
      rel_path: "nop/ai/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_3,
    },
    {
      path: "nop-auth/nop-auth-meta/src/main/resources/_vfs/nop/auth/model/_module-meta.json",
      rel_path: "nop/auth/model/_module-meta.json",
      sha256: "67161dd555a87d1225eb02cad1d01e045e49f44f850cbc58c59dbed72512ef76",
      text: jsonconfig_text_4,
    },
    {
      path: "nop-auth/nop-auth-meta/src/main/resources/_vfs/nop/auth/model/module-meta.json",
      rel_path: "nop/auth/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_5,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-meta/src/main/resources/_vfs/nop/oauth/model/_module-meta.json",
      rel_path: "nop/oauth/model/_module-meta.json",
      sha256: "9f0108102419ad00af65800674c80d4e84a4bbc1059338d70035ad673b23ee99",
      text: jsonconfig_text_6,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-meta/src/main/resources/_vfs/nop/oauth/model/module-meta.json",
      rel_path: "nop/oauth/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_7,
    },
    {
      path: "nop-batch/nop-batch-meta/src/main/resources/_vfs/nop/batch/model/_module-meta.json",
      rel_path: "nop/batch/model/_module-meta.json",
      sha256: "c139a9254e1d6df4a9e391568d28204f684a02b89ffa2c8a1c92ed1ca4ff7f1f",
      text: jsonconfig_text_8,
    },
    {
      path: "nop-batch/nop-batch-meta/src/main/resources/_vfs/nop/batch/model/module-meta.json",
      rel_path: "nop/batch/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_9,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/nop/code/model/_module-meta.json",
      rel_path: "nop/code/model/_module-meta.json",
      sha256: "3ceccef8ede2fc88df27f7d4e60f3a8206accda72b22e5aabd5bf5a225429c2d",
      text: jsonconfig_text_10,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/nop/code/model/module-meta.json",
      rel_path: "nop/code/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_11,
    },
    {
      path: "nop-credential/nop-credential-meta/src/main/resources/_vfs/nop/credential/model/_module-meta.json",
      rel_path: "nop/credential/model/_module-meta.json",
      sha256: "9947f46de0abc26d1d1528ca62bfbebcb8191f4af31adc44f82f88f2d9e6e036",
      text: jsonconfig_text_12,
    },
    {
      path: "nop-credential/nop-credential-meta/src/main/resources/_vfs/nop/credential/model/module-meta.json",
      rel_path: "nop/credential/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_13,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/nop/datav/model/_module-meta.json",
      rel_path: "nop/datav/model/_module-meta.json",
      sha256: "d64bb3d6888f88e3585cb7209349caa28644737b58fda7fa00a8098bd7e6dea2",
      text: jsonconfig_text_14,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/nop/datav/model/module-meta.json",
      rel_path: "nop/datav/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_15,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/demo/ddd/model/_module-meta.json",
      rel_path: "demo/ddd/model/_module-meta.json",
      sha256: "1d19cbdb52b3229a538bde604812d9c4e15b65dd62012da236fec3b1634a106e",
      text: jsonconfig_text_16,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/demo/ddd/model/module-meta.json",
      rel_path: "demo/ddd/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_17,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/demo/data/test.json5",
      rel_path: "nop/demo/data/test.json5",
      sha256: "481c5a7a1507413d326e14c706bbc4c3e144fce1892a99918fb0ebd60af60971",
      text: jsonconfig_text_18,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/nop/dyn/model/_module-meta.json",
      rel_path: "nop/dyn/model/_module-meta.json",
      sha256: "33f4c5216c80dcd4e661df72b4f08d6c6f55093c0ae7da5f80a8ebd3368caad8",
      text: jsonconfig_text_19,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/nop/dyn/model/module-meta.json",
      rel_path: "nop/dyn/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_20,
    },
    {
      path: "nop-file/nop-file-meta/src/main/resources/_vfs/nop/file/model/_module-meta.json",
      rel_path: "nop/file/model/_module-meta.json",
      sha256: "12bc542963a9eb12440d0d035b25ba7b02900a7ecf4b49b8455cd25800532940",
      text: jsonconfig_text_21,
    },
    {
      path: "nop-file/nop-file-meta/src/main/resources/_vfs/nop/file/model/module-meta.json",
      rel_path: "nop/file/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_22,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/extensions/another-extension/extension.json",
      rel_path: "nop/test/extensions/another-extension/extension.json",
      sha256: "a2c96bd98e36925f2c70904ff8875cff0b468b45b25f9cfef87740135125681d",
      text: jsonconfig_text_23,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/extensions/test-extension/extension.json",
      rel_path: "nop/test/extensions/test-extension/extension.json",
      sha256: "9361ea37526d955d259a056da80473a7fd34858b1ecaa74475df468f83895e3f",
      text: jsonconfig_text_24,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/nop/job/model/_module-meta.json",
      rel_path: "nop/job/model/_module-meta.json",
      sha256: "6b818d5aa83b35ab1c40ccc438b67f595c8388fe8c1d5bd88af32650e527736f",
      text: jsonconfig_text_25,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/nop/job/model/module-meta.json",
      rel_path: "nop/job/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_26,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/resources/META-INF/native-image/{mavenGroupId}/{mavenArtifactId}-app/jni-config.json",
      rel_path: "nop/templates/orm/{appName}-app/src/main/resources/META-INF/native-image/{mavenGroupId}/{mavenArtifactId}-app/jni-config.json",
      sha256: "8b5240702da374e77fd33eb656107c4f0b5ac65f2f4349a6da95d357788310ef",
      text: jsonconfig_text_27,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/resources/META-INF/native-image/{mavenGroupId}/{mavenArtifactId}-app/resource-config.json",
      rel_path: "nop/templates/orm/{appName}-app/src/main/resources/META-INF/native-image/{mavenGroupId}/{mavenArtifactId}-app/resource-config.json",
      sha256: "78fcdc5bfde6bc5fc9decd8b560153c6870d0e7c9b31a8b674851e5ef7de7415",
      text: jsonconfig_text_28,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/nop/metadata/model/_module-meta.json",
      rel_path: "nop/metadata/model/_module-meta.json",
      sha256: "5f72a12708f77ae985d452e579c49d6c1624685b27b0715511ac61f740be3a81",
      text: jsonconfig_text_29,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/nop/metadata/model/module-meta.json",
      rel_path: "nop/metadata/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_30,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/nop/test/orm/test.pdma.json",
      rel_path: "nop/test/orm/test.pdma.json",
      sha256: "511ce5e2fdac599d65618533ecbc54417da64078cb82f403de1c8e84d301d8e4",
      text: jsonconfig_text_31,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/report/data.json5",
      rel_path: "report/data.json5",
      sha256: "1184b2e0a16efa967e7d27c1ca4367872d63b517e316729a940b1dd3948621a2",
      text: jsonconfig_text_32,
    },
    {
      path: "nop-report/nop-report-meta/src/main/resources/_vfs/nop/report/model/_module-meta.json",
      rel_path: "nop/report/model/_module-meta.json",
      sha256: "9e163db993debf4e70103aadaf9e12d199af324333909f450d9104ec4aa6c0cc",
      text: jsonconfig_text_33,
    },
    {
      path: "nop-report/nop-report-meta/src/main/resources/_vfs/nop/report/model/module-meta.json",
      rel_path: "nop/report/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_34,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/nop/retry/model/_module-meta.json",
      rel_path: "nop/retry/model/_module-meta.json",
      sha256: "a6c341cea0548ec6bebcfa8f4798c93b6dfabed29bb2bc9bda9e7b027f9c4d78",
      text: jsonconfig_text_35,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/nop/retry/model/module-meta.json",
      rel_path: "nop/retry/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_36,
    },
    {
      path: "nop-rule/nop-rule-meta/src/main/resources/_vfs/nop/rule/model/_module-meta.json",
      rel_path: "nop/rule/model/_module-meta.json",
      sha256: "e386a8527873ce9bec01a2476140530a55212b4043eebb1e9f3163dc4b0efa62",
      text: jsonconfig_text_37,
    },
    {
      path: "nop-rule/nop-rule-meta/src/main/resources/_vfs/nop/rule/model/module-meta.json",
      rel_path: "nop/rule/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_38,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/pages/NopRuleDefinition/var-definition.json5",
      rel_path: "nop/rule/pages/NopRuleDefinition/var-definition.json5",
      sha256: "faa09177aee231b51d33e12c89095e3f5bd9130a0c743e8772a0f193e781da45",
      text: jsonconfig_text_39,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/pages/NopRuleDefinition/var-definitions.json5",
      rel_path: "nop/rule/pages/NopRuleDefinition/var-definitions.json5",
      sha256: "5d14a2731111c580a17d96232493182e55315d6617172bbb711a94f40e15445a",
      text: jsonconfig_text_40,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/pages/NopRuleDefinition/view-var-definition.json5",
      rel_path: "nop/rule/pages/NopRuleDefinition/view-var-definition.json5",
      sha256: "9d1119b6379b1516d42e9bb1cc70c44c48266b673740f8af1d13cba8ec4fd76f",
      text: jsonconfig_text_41,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/nop/sys/model/_module-meta.json",
      rel_path: "nop/sys/model/_module-meta.json",
      sha256: "45578c29889b5e3ac65674eefb00d4f49bc133ef464e55d85f7e34a4fbc2309e",
      text: jsonconfig_text_42,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/nop/sys/model/module-meta.json",
      rel_path: "nop/sys/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_43,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/nop/task/model/_module-meta.json",
      rel_path: "nop/task/model/_module-meta.json",
      sha256: "1ca68ec149e7bdf9da46f43f0e722934e414dad21ccfd13f82bc6f19cb976322",
      text: jsonconfig_text_44,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/nop/task/model/module-meta.json",
      rel_path: "nop/task/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_45,
    },
    {
      path: "nop-tcc/nop-tcc-meta/src/main/resources/_vfs/nop/tcc/model/_module-meta.json",
      rel_path: "nop/tcc/model/_module-meta.json",
      sha256: "897ba751c52e8c4471b2972668f08c3e6b57dd4a5363f7837731846799a8277e",
      text: jsonconfig_text_46,
    },
    {
      path: "nop-tcc/nop-tcc-meta/src/main/resources/_vfs/nop/tcc/model/module-meta.json",
      rel_path: "nop/tcc/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_47,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/l2-suites/no-string-throw/tsconfig.json",
      rel_path: "test/lint/l2-suites/no-string-throw/tsconfig.json",
      sha256: "18386d55b2647f4bff5b49ca7ceeefd79a75a25ca3473a6c6ac0e2a327cb2e6a",
      text: jsonconfig_text_48,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/nop/wf/model/_module-meta.json",
      rel_path: "nop/wf/model/_module-meta.json",
      sha256: "0f4dc7967a3f26e2183103d16e7c8456ab6ac8a83624cdc5eabc549b0e626c19",
      text: jsonconfig_text_49,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/nop/wf/model/module-meta.json",
      rel_path: "nop/wf/model/module-meta.json",
      sha256: "43e692fd19fd76fe3dc47d51c7e26265fcff4febeac2b05d7ed65d08211cb6c2",
      text: jsonconfig_text_50,
    },
    {
      path: "nop-wf/nop-wf-service/src/test/resources/_vfs/nop/wf/beeflow/payment-application.json",
      rel_path: "nop/wf/beeflow/payment-application.json",
      sha256: "1a7d09c9c18d1c597094e151d9ade1fa47d007c2be14240beb550617e6deccd2",
      text: jsonconfig_text_51,
    },
    {
      path: "nop-wf/nop-wf-service/src/test/resources/_vfs/nop/wf/beeflow/salary-adjustment.json",
      rel_path: "nop/wf/beeflow/salary-adjustment.json",
      sha256: "c501a0cf0f0e415c4c72b6ef7bd3fbe30519700efaf47878d6256443311805da",
      text: jsonconfig_text_52,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/designer/demo-data.page.json",
      rel_path: "nop/wf/designer/demo-data.page.json",
      sha256: "773ec2bdbf6288896404832f8530dcf9af3705db5dc51b83235f540772497558",
      text: jsonconfig_text_53,
    },
  ]
}

///|
/// inventory `json-config` family 全量 item 数（total = src + build）。
pub const EXPECTED_JSONCONFIG_COUNT : Int32 = 108

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_JSONCONFIG_SRC_COUNT : Int32 = 54

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_JSONCONFIG_BUILD_COUNT : Int32 = 54
