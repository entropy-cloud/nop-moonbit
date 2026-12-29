---
status: active
mission: nop-engine-compat
work-item: WI6
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-9100-wi6-engine-record-compat-plan record/record-mapping 与通用数据交换兼容

> Source: `docs/roadmaps/nop-engine-compat-roadmap.md` WI6；Owner: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`
> Related: deps nop-engines-formats WI23 ✓ + kernel WI1 ✓ + parity WI1 ✓；Deliverable：record-mapping 兼容证据。评审须对账已交付 engines-formats 面（WI23 record/record-mapping 语义）与既有 record module（module map 定位）并锚上游 RecordMapper 实名文件。

## Current Baseline

- moon.work 64 members；engines-formats WI23 ✓（record/record-mapping 语义契约已交付——评审者对账既有面 vs WI6 DELTA 避免重复交付）；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：RecordMapper/record-mapping 语义（`when`/`mandatory`/`schema`/`optional`/`ignoreWhenEmpty`/`varName`/嵌套 `mapping`/`itemMapping`/`itemFilterExpr`/`flattenFrom`/`flattenTo`/`patternField`/反向映射；JSON/XML/YAML/MessageBean/DTO/Jackson 多态与默认值/未知字段/往返规则）。评审者逐文件实名锚定。

## Goals

- 增量落位（评审对账后定 DELTA——WI23 既有面零重做）：
  - record-mapping 语义面投影缺口（评审实测：when/mandatory/schema/optional/ignoreWhenEmpty/varName/嵌套 mapping/itemMapping/itemFilterExpr/flattenFrom/flattenTo/patternField/反向映射逐项对账）。
  - 数据交换面：JSON/XML/YAML/MessageBean/DTO 多态/默认值/未知字段/往返规则契约。
  - 证据：兼容契约测试族（注入闭包先例形）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- XLang 表达式求值引擎（dsl WI6 载体）；codegen；其它 surface driver。

## Task Route

- Type: `implementation`（record-mapping/数据交换契约扩展）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-record && moon test --target all` |
| `moon-info` | `cd modules/nop-record && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-29-9100-wi6-engine-record-compat-plan.md` |

### Closed Adjudication（评审者亲写，cold-start neng5-plan-reviewer，2026-12-29）

**(a) 上游逐文件实名锚**（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`；pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 复验 `git merge-base --is-ancestor`=true，HEAD=7ade1ff65caace3cfa9b5977566876bb33766094）：

| 语义族 | 上游实名文件 |
| --- | --- |
| 字段语义（when/mandatory/schema/optional/ignoreWhenEmpty/varName/itemFilterExpr/flattenFrom/flattenTo） | `nop-kernel/nop-record-mapping/src/main/java/io/nop/record_mapping/model/_gen/_RecordFieldMappingConfig.java`（`when`:221 IEvalFunction、`itemFilterExpr`:108、`schema`:172 ISchema、`ignoreWhenEmpty`:101、`varName`:207、`mandatory`:129、`optional`:164、`flattenFrom`:80、`flattenTo`:87） |
| patternField/默认值/itemMapping/嵌套 mapping | `…/model/_gen/_RecordPatternFieldConfig.java`（`fromPattern`:80、`defaultValue`:45、`itemMapping`:121、`mapping`:142、`valueExpr`:193、`computeExpr`:44、`beforeFieldMapping`/`afterFieldMapping`:31/24、`keyProp`:122、`to`:179）；`…/model/RecordFieldMappingConfig.java:81-92`（嵌套 mapping/itemMapping 经 `mappings.getMapping` 解析，缺失=ERR_RECORD_FIELD_MAPPING_NOT_FOUND）；mapping 级 `…/model/_gen/_RecordMappingConfig.java`（`beforeMapping`/`afterMapping`:38/24、`baseMapping`:31、`fields`:59、`fromClass`:66、`toClass`:101、`ignoreUnknownFields`:73、`patternFields`:87） |
| 应用/执行 | `…/impl/ModelBasedRecordMapping.java:83-95`（itemMapping 列表逐项 mapObject）；`…/impl/RecordMappingTool.java:516-560,642-653`（patternField 动态字段展开 + createFieldConfigFromPattern 投影 when/schema/computeExpr/valueExpr）；`…/impl/FlattenListProcessor.java`（flatten 语义）；`…/impl/RecordMappingManagerImpl.java` |
| 反向映射 | `…/md/MarkdownDslResourceLoader.java:22-64`（`StringHelper.reverseMappingName` 反向 mapping 名解析 + to 方向 mapObject；反向映射=同名映射 to 方向 + 命名规则，非独立配置面） |
| JSON/XML/YAML | JSON：`nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/`（`JsonTool.java`、`JObject.java`/`JArray.java`、`DeltaJsonOptions.java`、`serialize/JsonSerializer.java`）；XML：`…/lang/json/xml/JsonToXNodeTransformer.java`；YAML：`…/lang/json/yaml/YamlParser.java` + `CollectYamlJsonHandler.java`、`nop-kernel/nop-commons/src/main/java/io/nop/commons/util/YamlHelper.java` |
| Jackson 多态/默认值/未知字段/往返 | `nop-kernel/nop-api-core/src/main/java/io/nop/api/core/json/JSON.java` + `JsonParseOptions.java`；`nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/serialize/JsonSerializeHelper.java`、`…/reflect/impl/BeanModelBuilder.java`（objectMapper 面） |
| MessageBean（真实词汇对账） | pin 处 **无通用 @MessageBean 数据交换面**——`nop-kernel/nop-api-core` annotations/main 树零命中；仅具体 bean：`nop-rule/nop-rule-api/src/main/java/io/nop/rule/api/beans/RuleLogMessageBean.java`、`nop-network/nop-vertx/nop-vertx-mqtt-server/src/main/java/io/nop/vertx/mqtt/server/message/MqttMessageBean.java`。**禁虚构通用 MessageBean 面**：登记 `not-run(missing-capability)`，不实现 |
| DTO（真实词汇对账） | 上游 **无独立 DtoModel 面**；DTO 载体 = record-mapping `fromClass`/`toClass` + classModel（`_RecordMappingConfig.java:66/101`、`RecordFieldMappingConfig.java:24,105`）——按 fromClass/toClass 类映射面投影 |

**(b) DELIVERED vs DELTA**（实测 `grep -c '^test '`，2026-12-29；nop-serialization 五包测试内联在 `.mbt`）：

| module | 既有 test 块 | 位置 | 已覆盖面（不重做） |
| --- | --- | --- | --- |
| nop-record | 15 | mapping_wbtest 8 + model_wbtest 7 | X1 from/别名/X2/X3 valueExpr+computeExpr 注入求值/X4 when 守卫/X5 ignoreWhenEmpty+mandatory+defaultValue+varName/X6 子映射 ref fail-closed+order/X7 StdDataType 转换矩阵/X8 peek DSL；M1-M7 模型/端口/switchOnRule/error 面 |
| nop-serialization | 35 | json 9 + poly 6 + record 4 + xml 9 + yaml 7 | Value↔JSON/XML/YAML 往返（含 INV-S1 100 样例恒等、Int64/VDec 精度）、poly tag 编解码往返（Jackson 多态语义投影）、record 编解码面 |
| nop-record-codec | 19 | codec_wbtest 19 | 二进制 record 字节编解码（WI24 面） |

**(c) 真实 DELTA（单 work item 界内，最高价值切片）**：

1. itemMapping 列表项映射应用面（上游 `ModelBasedRecordMapping.java:83-95`；既有 X6 仅 fail-closed 子映射 ref，零 itemMapping 应用覆盖）。
2. itemFilterExpr 应用面（field.mbt 已投影字段:76，无应用语义/测试）。
3. flattenFrom/flattenTo 实际 flatten 行为（上游 `FlattenListProcessor.java`；既有仅布尔投影，零语义）。
4. patternField 动态字段展开（上游 `RecordMappingTool.java:516-560,642-653`；既有零覆盖）。
5. 反向映射面（`MarkdownDslResourceLoader.java:22-64` 命名规则 + to 方向应用；既有零覆盖）。
6. mapping 级面：before/afterMapping、baseMapping、ignoreUnknownFields、fromClass/toClass（DTO 载体面；`_RecordMappingConfig.java` 上述行）。
7. schema 字段面按声明投影降级登记（上游 ISchema `:172`——完整 schema 执行器=宿主/nop-validate schema 层，本 WI 仅投影+显式降级声明）。
8. 数据交换面 residue：record-mapping 级未知字段/往返契约接线（nop-serialization record 包 0 处 unknown/ignore 命中；json/xml 包各 2 处已有）；MessageBean = `not-run(missing-capability)` 登记（(a) 对账），不实现。

**(d) 表达式求值边界（lesson-15 分支逐支裁决）**：上游 `when`/`computeExpr`/`valueExpr`/`itemFilterExpr` 均为 IEvalFunction → 求值 = XLang = dsl WI6 载体，本 WI Non-Goal 成立；WI23 先例（module map nop-record 行闭裁决 (c)/(d)）= 求值器注入闭包、条件按一阶闭包注入已交付 nop-xlang 求值器。裁决：语义面按**数据**投影（字段/guard 顺序/mandatory-default 语义）属 WI6；求值器经注入闭包消费（声明面），求值引擎本体归 dsl WI6。

**(e) 证据形**：module wbtest 契约测试族 + 注入闭包先例形（X3 同形）；`nop-compat/suite/suite.json` 不触碰（本 WI 不新增 surface manifest 声明）。

**(f) 排除面**：XLang 求值引擎（dsl WI6）、codegen、通用 MessageBean 宿主面（pin 缺失，登记不实现）、Netty/传输、其它 surface driver、suite manifest 声明、完整 schema 执行器（宿主/nop-validate 层）。

**(g) 工作量裁决**：单一 work item 不拆分——DELTA 集中于 nop-record mapping 包（±model 包 surface）+serialization 接线，八条 residue 与 WI1/WI3 同量级，phases 1-2 两相就序。

## Phase 1 — 契约扩展 + 证据 + 全树验证

Targets: `modules/nop-record/**`（mapping/model 包）, owner doc 状态同步, 本计划

- [x] Add: 按封闭裁决 (c) 八条 residue 落位（itemMapping/itemFilterExpr/flatten/patternField/反向映射/mapping 级面/schema 降级登记/交换接线），不重做 (b) 已交付 15+35+19 块；MessageBean 按 `not-run(missing-capability)` 登记。
  - `mapping_config.mbt`：RecordMapping（name/fromClass/toClass DTO 载体/ignoreUnknownFields/baseMapping 声明 ref/before+afterMapping 钩子/fields/patternFields）+ map_object（executeForObject 序）+ check_unknown_fields（flatten 前缀消费键族；false→EUnknownFields，true→静默收敛）+ reverse_mapping_name（StringHelper.reverseMappingName 逐字）。
  - `pattern.mbt`：PatternField（_RecordPatternFieldConfig 闭集 17 槽）+ create_field_config（RecordMappingTool:642-653 逐槽）+ process_pattern_fields（:516-560：动态生成/ignore 消费/processed 传递）+ glob_match（点段 `*` 子集投影）。
  - `flatten.mbt`：flatten_list_parse/generate（FlattenListProcessor `{prefix}-{index}-{prop}` 线形；非 int index→EFlattenBadFieldName；index 升序；点段下探嵌套 map）。
  - `field.mbt`/`apply.mbt`：FieldMapping 增 schema（ISchema:172 投影声明不执行）/item_mapping（resolved 注入）/flatten_from/flatten_to；apply_field 接线 flattenFrom 读取替代 + itemMapping 分支（Map 按条目/List 先 filter 再逐条 mapObject、标量 EFieldNotCollectionType、null 仅 mandatory 响亮、flattenTo 展平写回 :361-363）；既有八步序零改动（X1-X8 行为 pin）。
  - `errors.mbt`：+EFlattenBadFieldName/EUnknownFields。
  - 表达式边界（裁决 (d)）：when/computeExpr/valueExpr/itemFilterExpr 全注入 EvalFn 闭包声明面，零求值引擎本体（dsl WI6 载体）。MessageBean `not-run(missing-capability)` 登记。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。
  - RAW：wasm 2295/2295 · wasm-gc 2256=2252+4 · js 2258/2258 · native 2300=2298+2（基线 2287/2248=2244+4/2250/2292=2290+2 全树均匀 +8 = mapping X9-X16 八块，零回退零失败）；check-test-counts 2295,2256,2258,2300 exit 0；成员级四后端全绿（mapping 16 + model 7 ×4）；moon info 幂等零 diff；age-docs 三检 exit 0。

Exit Criteria:

- [x] 契约扩展就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。（复审归 neng5-reverifier，本执行者不自签；日志一节已落 docs/logs/2026/12-29.md WI6 节）
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-neng5-1-1 exit=0 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e
- pass moon-check-all exec-neng5-1-2 exit=0 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e
- pass moon-fmt exec-neng5-1-3 exit=0 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e
- pass moon-test-all exec-neng5-1-4 exit=0 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e
- pass moon-test-member exec-neng5-1-5 exit=0 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e
- pass moon-info exec-neng5-1-6 exit=0 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e
- pass age-docs exec-neng5-1-7 exit=0 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e
- pass plan-check exec-neng5-1-8 exit=0 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e

- payload bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e base=d79bcaed87e2933d8f275fd0a19697ac6f345397 paths=["docs/logs/2026/12-29.md","docs/plans/nop-engine-compat/2026-12-29-9100-wi6-engine-record-compat-plan.md","modules/nop-record/README.mbt.md","modules/nop-record/src/mapping/README.mbt.md","modules/nop-record/src/mapping/apply.mbt","modules/nop-record/src/mapping/errors.mbt","modules/nop-record/src/mapping/field.mbt","modules/nop-record/src/mapping/flatten.mbt","modules/nop-record/src/mapping/mapping_config.mbt","modules/nop-record/src/mapping/mapping_wbtest.mbt","modules/nop-record/src/mapping/pattern.mbt","modules/nop-serialization/src/record/README.mbt.md"]

## Independence Record

- Plan author: lead · Plan review: neng5-plan-reviewer · Executor: neng5-executor · 复审: neng5-reverifier · Closure audit: neng5-closure-auditor（互异、冷启动；与 neng4/nsr2/nsr1/ndb4/norm5/nmod4/nmod3/nmod2/nmod1/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-9100-wi6-engine-record-compat-plan-1-9a3c71d2 to neng5-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-9100-wi6-engine-record-compat-plan-1-9a3c71d2
  （冷启动独立评审者亲写封闭裁决 (a)-(g) 入计划并就地修正：(a) 上游逐文件锚钉定于 Closed Adjudication 表（`_RecordFieldMappingConfig.java:80-221` 字段语义九族、`_RecordPatternFieldConfig.java:24-221` patternField/valueExpr/computeExpr/defaultValue/itemMapping、`_RecordMappingConfig.java:24-101` mapping 级含 ignoreUnknownFields:73/fromClass:66/toClass:101、`ModelBasedRecordMapping.java:83-95` itemMapping 应用、`RecordMappingTool.java:516-560,642-653` patternField 展开、`FlattenListProcessor.java` flatten、`MarkdownDslResourceLoader.java:22-64` 反向映射命名、JSON `nop-core lang/json/JsonTool.java`、XML `JsonToXNodeTransformer.java`、YAML `YamlParser.java`+`YamlHelper.java`、Jackson `nop-api-core json/JSON.java`+`JsonSerializeHelper.java`；真实词汇对账：pin 处无通用 MessageBean 面（仅 RuleLogMessageBean/MqttMessageBean 具体 bean）→ `not-run(missing-capability)` 登记禁虚构；无独立 DtoModel 面 → DTO=fromClass/toClass 载体面）；(b) DELIVERED vs DELTA 钉定——nop-record 15 块（mapping 8+model 7，X1-X8/M1-M7）+ nop-serialization 35 块（json 9/poly 6/record 4/xml 9/yaml 7）+ nop-record-codec 19 块零重做，residue 八条列 (c)；(d) 表达式求值边界：when/itemFilterExpr/computeExpr/valueExpr=IEvalFunction → 求值引擎=dsl WI6 Non-Goal，WI6 按 lesson-15 分支裁决只做数据投影+注入闭包声明面（WI23 闭裁决 (c)/(d) 先例）；placeholders 修正：moon-test-member/moon-info/Phase-1 Targets 钉 `modules/nop-record`；member 计数复核 64（moon.work 实测）；(g) 单 work item 不拆分。keys/Non-Goals/Independence（neng5-* 五方互异）/probe pin 复验（`merge-base --is-ancestor`=true，HEAD=7ade1ff65c）/Verification placement note（执行者 pass 行置 `## Verification` 内）均就序。）

## Execution

- Executor: neng5-executor
- 2026-12-29（neng5-executor，冷启动独立执行者）：Phase 1 全量落位——DELTA 八条 residue 就位于 `modules/nop-record/src/mapping/`（新增 mapping_config.mbt/pattern.mbt/flatten.mbt + field/apply/errors 扩展 + mapping_wbtest 增 X9-X16 八块，X1-X8/M1-M7 零重做零触碰 model 包）；nop-serialization record 包源零触碰（仅 README additive 交换面接线三行）；MessageBean 按 `not-run(missing-capability)` 登记（pin 处无通用面，不虚构）；DTO = fromClass/toClass 载体面；表达式四 face 均按注入 EvalFn 闭包声明面消费（求值 = dsl WI6 载体，Non-Goal 成立）。上游锚钉：ModelBasedRecordMapping.java:83-95（itemMapping 分支序）、RecordMappingTool.java:516-560/642-653（patternField 展开+逐槽投影）、FlattenListProcessor.java（flatten 线形/守卫）、MarkdownDslResourceLoader.java:22-64 + StringHelper.reverseMappingName（反向命名）、_RecordMappingConfig.java:24-101（mapping 级闭集）、_RecordFieldMappingConfig.java:80-221（flattenFrom/flattenTo/schema/itemFilterExpr）。门禁全绿：四后端全树 test 均匀 +8（2295/2256=2252+4/2258/2300=2298+2）、check/fmt/counts/info/age-docs/receipt-format/plan-status（pending-reverify 预期形）/check-log-order exit 0；payload = commit-plan --snapshot 固定点（Verification 回执行豁免面）。未 commit（交付归 coordinator）。偏差：Phase 2 复审未自签（归 neng5-reverifier）；无其它偏离裁决面。


- 2026-12-29：复审 pass #reverify-neng5-reverifier-1-617b013e（neng5-reverifier 冷启动独立，零编辑）：裁决 8 条 residue 逐项对账上游 pin 亲验全过（itemMapping application apply.mbt:53-118 对 ModelBasedRecordMapping:83-95——Map per-entry keyed/List filter-then-mapObject/scalar→EFieldNotCollectionType/null→mandatory-or-skip；itemFilterExpr 注入 EvalFn 声明面零求值引擎；flatten `{prefix}-{index}-{prop}` index-ascending ordered_insert+三守卫+1-based 生成+dotted 下降；patternField 17-slot 1:1+Tool:642-653 逐 slot+516-560 process+glob 点段子集声明降级；reverse 映射 StringHelper verbatim 首 `_to_` 交换+包前缀 lastIndexOf+1——对 StringHelper.java:4869+TestStringHelper 向量；mapping-level before→fields processed 累积→patternFields→after 序+check_unknown_fields flatten 前缀键族消费 strict→EUnknownFields/ignore 静默；schema 投影声明无执行器；交换面 wire——nop-serialization 源零触碰 grep 0 命中仅 README+10 行）；X1-X8 序零触碰+M1-M7 未修改；substance 抽查 X9-X16 全过；门禁复跑全 exit 0（2295/2256=2252+4/2258/2300=2298+2 逐位、成员、info 幂等、counts/log-order）；snapshot 零漂移 payload=617b013eb03320a655141f79b1f1e4070f0c3e1d631b49a35a027ade04f55422 base=d79bcae
## Closure
- dispatch audit #audit-neng5-closure-auditor-1-bc8db441 to neng5-closure-auditor
- accepted #audit-neng5-closure-auditor-1-bc8db441: 2026-12-29 WI6 record/record-mapping 与通用数据交换兼容 冷启动独立收口审计 pass（neng5-closure-auditor 冷启动零编辑，五方互异，HEAD d79bcae）：snapshot 12 声明路径逐位复现 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e base=d79bcae（与 coordinator 快照 bit-identical；617b013e 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（itemMapping 四分支 Map keyed/List filter-then-mapObject/scalar EFieldNotCollectionType/null mandatory-or-skip 对 ModelBasedRecordMapping:83-95；flatten 三守卫 pos<0/尾-非 int→EFlattenBadFieldName+ordered_insert 升序+1-based 生成+dotted 下降 set_complex_prop；reverse_mapping_name mapping_config:155-172 verbatim——find_substring 首 `_to_` 非.lastIndexOf+包前缀 to_index 前最后点+pkg/to/from 交换；check_unknown_fields strict→EUnknownFields/ignore 静默+flattenFrom 全 `{prefix}-` 键族消费+patternFields glob 消费；serialization 零触碰 diff 仅 README+10 行；X1-X8 八步序保持——itemMapping 分支 1b 插入+flattenFrom 步 1/flattenTo 步 8 替换，2-7 序原样+field.mbt 4 slot 追加不重排）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-neng5-reverifier-1-617b013e、Draft pair 9a3c71d2 canonical、Executor 行、Independence 五方+27 前缀互异、log WI6 节、roadmap unticked post-commit、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(245 tasks)/scoped fmt(nop-record) exit 0、nop-record js 2258/2258（含 mapping 16）。roadmap WI6 勾选 post-commit（payload 外）。 payload=bc8db4412fd01762e04eea42e5a3dd32ee54f5c01890e30e69fbe92385c0812e ownership=whole-files



## Deferred But Adjudicated

（XLang 求值引擎 → dsl WI6；codegen → 后续；其它 surface driver → 各自 WI）
