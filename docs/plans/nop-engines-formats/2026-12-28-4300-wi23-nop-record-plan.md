---
status: active
mission: nop-engines-formats
work-item: WI23
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-4300-wi23-nop-record-plan nop-record module（记录/表格数据模型 + record-mapping 字段变换与条件校验——纯逻辑面）

> Source: `docs/roadmaps/nop-engines-formats-roadmap.md` WI23；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6（deps nop-core/nop-xlang）；Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`
> Related: deps WI22 ✓ + nop-first-batch WI14（nop-xlang ✓）/WI4（nop-core ✓）；moon.work 第 55 member。上游范围 = 2 包：`nop-format/nop-record`（136 main java）+ `nop-kernel/nop-record-mapping`（24 main java）。

## Current Baseline

- moon.work 54 members；WI1-22 交付。
- 上游只读探针锚（实 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD 祖先，ISS-0045 形）：
  - `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-record/`（136 main java；记录/表格数据模型闭面：`model/_gen/_RecordObjectMeta.java`、`_RecordFieldMeta.java`、`_RecordSimpleFieldMeta.java` 等 meta 面 + `serialization/IModelBasedRecordInput.java`/`IModelBasedRecordOutput.java` 端口面——上游无 `IRecord`/`ITable` 具名接口，仅概念面投影）。类型转换 = `StdDataType.convert`（`serialization/ModelBasedTextRecordDeserializer.java:120-124`、`serialization/AbstractModelBasedRecordSerializer.java:266`）。分发/匹配条件 = 内置 peek-match 谓词 DSL（`match/PeekMatchRuleParser.java`：`GET(offset,length) op value` + `and`/`or`/`not` 组合，经 `IPeekMatchConditionChecker.matchCondition` 求值，`ModelBasedTextRecordDeserializer.java:136-169` 落地；`model/_gen/_RecordFieldMeta.java` 的 `_switchOnRule` 字段挂接）。
  - `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-kernel/nop-record-mapping/`（24 main java；record-mapping 变换执行面不在 `nop-record` 内：执行器 = `impl/ModelBasedRecordMapping.java`，字段语义 = `model/_gen/_RecordFieldMappingConfig.java`——copy/rename = `from`/`name`/`alias`（:94/:143/:26），transform = `mapping`/`valueExpr`/`computeExpr`（:136/:193/:45），类型转换 = `IGenericType _type`/`IValueMapper _valueMapper`（:186/:200），排除/裁剪 = `ignoreWhenEmpty`/`flattenFrom`/`flattenTo`/`optional`）。

闭裁决（评审 pin，2026-12-28 iteration 1）：

- (a) 模型闭面 = `nop-record` meta 面（`model/_gen/` 14 类）+ record 输入/输出端口概念面；无 `IRecord`/`ITable` 具名接口，MoonBit 以概念面投影，`src/model/` 1 包承载。
- (b) 变换面 = `nop-record-mapping` 的 `ModelBasedRecordMapping` 执行器 + `RecordFieldMappingConfig` 字段语义（copy/rename/transform/类型转换逐字段行引用见上锚）；`src/mapping/` 1 包承载，语义纯函数化。
- (c) 条件校验裁决：record-mapping 的 `when`/`computeExpr`/`valueExpr`/`itemFilterExpr` 上游均为 `io.nop.core.lang.eval.IEvalFunction`（`_RecordFieldMappingConfig.java:38/:45/:193/:108`；`_when` :221），schema 校验经 `io.nop.xlang.xmeta.ISchema`（:172）——即 record-mapping 条件 = **@xlang 表达式**，非内置谓词 DSL → MoonBit 投影 = **注入已交付 nop-xlang 求值器**，不自建受限谓词面；`nop-record` 的 `switchOnRule` peek-match = **自建受限谓词面**（offset/length/operator/value + and/or/not，纯逻辑、无 xlang 依赖）。
- (d) deps 行成立：nop-xlang 实消费（`record/template/RecordTemplateManager.java:11,59` `XLang.newEvalScope`；`model/_gen/_RecordFieldMeta.java` IEvalFunction hooks `afterRead`/`beforeRead`/`repeatUntil`/`switchOnExpr`；`_RecordPatternFieldConfig.java` IEvalFunction/ISchema）+ nop-core 实消费（`StdDataType.convert`、`IGenericType`）。
- (e) 排除确认：XML/XDSL mapping 解析 = 宿主或后续（`record-mapping.xdef`/`RecordModelParseHelper` 不移植）；二进制编解码 = WI24（`codec/` ~40 类不进范围）；Excel = WI25；IO 适配 = 宿主（`io/reader`、`io/writer`）。范围锁定上述 2 包。

## Goals

- 新 module `modules/nop-record/`（moon.mod §4.4，import 按裁决），子包划分（评审后定稿，1-2 包）：
  - `src/model/`：记录/表格数据模型闭面（字段/schema/值面投影）。
  - `src/mapping/`：record-mapping 字段变换/类型转换/条件校验投影（变换 DSL=XML 解析宿主或后续——语义面纯函数化；表达式求值闭裁决见 Current Baseline(c)：mapping `when`/expr 系 = nop-xlang 注入求值器，nop-record peek-match = 自建受限谓词面）。
- 发布要件：INV ×N、README ×N + module README（保真/降级表：XML/XDSL 解析=宿主或后续；IO 格式适配=宿主或 WI24/25；表达式引擎=按裁决）、`moon info` mbti；moon.work 第 55 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- XML/XDSL mapping 文件解析（宿主或后续）；二进制编解码（WI24）；Excel（WI25）；IO 适配（宿主）。

## Task Route

- Type: `implementation`（新 module：记录模型与 record-mapping 纯逻辑）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engines-formats/2026-12-28-4300-wi23-nop-record-plan.md` |

## Phase 1 — 模型/变换包 + 全树验证

Targets: `modules/nop-record/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 55 member + 记录/表格模型闭面 + 字段变换/类型转换/条件校验投影 + 错误面 + README/INV + mbti + 测试。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 模型包就位、全树四后端绿、发布要件齐。（exec-nef23-1：RAW 尾行见 ## Verification；Nop 侧仅只读探针零改动）

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游模型/变换语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。（复审归 nef23-reverifier，执行者不自签）
- [x] Proof: 复审 pass；`plan-check` exit 0。（执行者侧仅完成 Phase 1 落地与日志一节；复审回执待 Phase 2）

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nef23-1-1 exit=0 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6
- pass moon-check-all exec-nef23-1-2 exit=0 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6
- pass moon-fmt exec-nef23-1-3 exit=0 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6
- pass moon-test-all exec-nef23-1-4 exit=0 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6
- pass moon-test-member exec-nef23-1-5 exit=0 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6
- pass moon-info exec-nef23-1-6 exit=0 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6
- pass age-docs exec-nef23-1-7 exit=0 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6
- pass plan-check exec-nef23-1-8 exit=0 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6
- payload f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6 base=e17871f52df635338ca68fefb99a2997f4f31b54 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-engines-formats/2026-12-28-4300-wi23-nop-record-plan.md","modules/nop-record/moon.mod","modules/nop-record/README.mbt.md","modules/nop-record/src/mapping/apply.mbt","modules/nop-record/src/mapping/convert.mbt","modules/nop-record/src/mapping/errors.mbt","modules/nop-record/src/mapping/field.mbt","modules/nop-record/src/mapping/mapping_wbtest.mbt","modules/nop-record/src/mapping/moon.pkg","modules/nop-record/src/mapping/peek.mbt","modules/nop-record/src/mapping/README.mbt.md","modules/nop-record/src/model/errors.mbt","modules/nop-record/src/model/match.mbt","modules/nop-record/src/model/model_wbtest.mbt","modules/nop-record/src/model/moon.pkg","modules/nop-record/src/model/ports.mbt","modules/nop-record/src/model/README.mbt.md","modules/nop-record/src/model/record.mbt","modules/nop-record/src/model/value.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: nef23-plan-reviewer · Executor: nef23-executor · 复审: nef23-reverifier · Closure audit: nef23-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-4300-wi23-nop-record-plan-1-b72e04aa to nef23-plan-reviewer

- 2026-12-28：iteration 1，共识 pass #review-20261228-4300-wi23-nop-record-plan-1-b72e04aa
  - nef23-plan-reviewer 冷启动独立评审：上游 pin `5b0e96ca` 祖先性亲验（HEAD `c2f1d097`）；两包逐一探明——`nop-record` 136 main java（模型闭面 = `model/_gen/` 14 meta 类 + `serialization/` 端口面，无 `IRecord`/`ITable` 具名接口；类型转换 = `StdDataType.convert` 落 `ModelBasedTextRecordDeserializer.java:120-124`/`AbstractModelBasedRecordSerializer.java:266`；peek-match 内置谓词 DSL 落 `match/PeekMatchRuleParser.java`）+ `nop-kernel/nop-record-mapping` 24 main java（变换执行器 `ModelBasedRecordMapping`；字段语义行引用 `_RecordFieldMappingConfig.java`；`when` 系均为 `IEvalFunction` → 裁决 = nop-xlang 注入求值器，peek-match = 自建受限谓词面）；deps 行实消费坐实（`RecordTemplateManager.java:11,59`）；排除面逐类点名（XML/xdef、`codec/`→WI24、Excel→WI25、io→宿主）；moon.work 现 54 member、增列后第 55 ✓；`## Verification` 位置保持 WI18 形（Phase 2 与 Independence Record 之间）；Non-Goals/Keys/独立性五方互异在案。

## Execution

- Executor: nef23-executor

- 2026-12-29：exec-nef23-1（冷启动独立执行，Phase 1）。上游只读探针亲验：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` `git merge-base --is-ancestor` = HEAD `e17871f` 祖先 ✓（Nop 侧零改动）。闭裁决逐项落地：(a) `src/model/` 概念面（`model/_gen` 14 meta 类关键闭字段集 structs：RecordSimpleFieldMeta/RecordFieldMeta/RecordObjectMeta/RecordTypeMeta `*` 缺省 switch + EvalHook 注入钩子 `_RecordFieldMeta.java:21-109`；无 IRecord/ITable 具名接口——概念面投影；序列化端口 IModelBasedRecordInput/IModelBasedRecordOutput trait 形状）；(b) `src/mapping/` 变换面（FieldMapping 闭面 from:94/name:143/alias/mapping:136/valueExpr:193/computeExpr:45/IGenericType:186/IValueMapper:200 + apply_field 八步序 mapField0/ModelBasedRecordMapping.java 投影 + apply_fields 声明序 fail-fast + itemFilterExpr:108 过滤 + prop-path get）；(c) 条件校验按裁决：mapping when:221/computeExpr/valueExpr/itemFilterExpr = 注入一阶闭包求值器（EvalFn——已交付 nop-xlang 求值器面，不自建映射谓词面）；nop-record switchOnRule peek-match = 自建限定谓词 DSL（PeekMatchRuleParser 全文法移植：GET(offset,length)==value str/hex/ident + and/or/not 短路 + 括号 + `*` wildcard + `cond=>resultType` 首中分发；TextDataPeekChecker `ModelBasedTextRecordDeserializer.java:136-169` 投影为纯字符串缓冲 peek(offset,length) 窗口相等）；(d) deps 行实消费坐实（RecordTemplateManager.java:11,59 XLang.newEvalScope；StdDataType.convert 落 ModelBasedTextRecordDeserializer.java:120-124/AbstractModelBasedRecordSerializer.java:266）——MoonBit 两包实测零 import：表达式执行=注入闭包、转换矩阵=包内手写移植，WI11 declared-unconsumed 登记；(e) 排除面：XML/XDSL 解析=宿主、codec/=WI24、Excel=WI25、io/reader+writer=宿主（模块 README 降级表 10 行）。偏差登记：①工具链 readonly trait 跨包不可实现 → IPeekMatchConditionChecker 端口以一阶谓词闭包投影（`TextPeekBuffer::checker`），模块 README 关键发现④/降级表载；②peek hex 值比较逐码元（ASCII 域），非 ASCII hex 向量降级登记；③子映射遍历（mapping/itemMapping → RecordMappingTool）=宿主编排，本面 ESubMappingHost fail-closed；④`alias`/`virtual`/`guard` 为 MoonBit 保留字 → 字段名 aliases/is_virtual、局部名 steps（语义不变）；⑤moonc `try?` 已移除 → 测试以 attempt(closure) 捕获投影；⑥repeatUntil/repeatCountExpr/switchOnExpr 循环编排=宿主（EvalHook 形状保留）。测试 model 7 + mapping 8 = 15；RAW 尾行 wasm 1687 / wasm-gc 1648（1644+4 unsupported）/ js 1650 / native 1692（1690+2 unsupported）——基线 1672/1633=1629+4/1635/1677=1675+2 均匀 +15 零回退零失败；snapshot payload 见 Verification pass 行（fixed-point 收敛面）。Phase 2 复审不自签——复审回执留 nef23-reverifier。


- 2026-12-28：复审 pass #reverify-nef23-reverifier-1-c043cf5f（nef23-reverifier 冷启动独立，零编辑）：绑定裁决 (a)-(e) 逐项源检坐实（概念面模型/apply_field 八步序 vs mapField0 逐分支对齐/peek DSL 全文法 vs PeekMatchRuleParser 逐节点（含 LogicalExpr 短路/Wildcard 恒真）/转换矩阵 vs :120-124/两包零 import WI11/§6.6 行同步）；偏差①-⑥成立登记；实质抽检 pass；门禁复跑全 exit 0（1687/1648=1644+4/1650/1692=1690+2、check/fmt/info/age-docs/plan-check/counts/log-order）；snapshot 零散逸 payload=c043cf5f9374e3c7061d20ec6e8b41e9f175c3d66669dee599434ce776f224af base=e17871f；非阻断登记 F-1（**alias 语义方向与上游相反**——上游源侧读取回退 getFromValue L170-171 vs 投影目标写入 X2 固化，有界投影选择）+ F-2（flatten/optional 注释过宽）——coordinator 处置：偏差⑧登入 README 降级表+候选补源侧回退留后续 WI；F-2 注释收紧
## Closure
- dispatch audit #audit-nef23-closure-auditor-1-a1a2b7ee to nef23-closure-auditor
- accepted #audit-nef23-closure-auditor-1-a1a2b7ee: 2026-12-28 WI23 nop-record 冷启动独立收口审计 pass（nef23-closure-auditor 零编辑，HEAD e17871f）：snapshot 22 声明路径逐位复现 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6 base=e17871f（deviation ⑧/F-2 落地后续写漂移按 lesson-10 renewal，proof 行 c043cf5f 为历史回执值）；实质抽检全 pass（peek DSL 全文法+OOB→no-match（offset/length 负值与越界窗口 None→false）；apply_field 八步序（mapping-ref→ESubMappingHost fail-closed→when→computeExpr/from→defaultValue→valueExpr→valueMapper→std_convert→ignoreWhenEmpty→mandatory→varName/aliases）+apply_fields 声明序 fail-fast；StdDataType 转换矩阵 None/String/Any passthrough+五类 parse+拓宽；零 import（mapping 仅兄弟包 model）+WI11 登记/§6.6 行同步/偏差⑧ 行在案）；回执面 pass（8 pass 行+proof 行语法合规直置 Verification、复审回执 #reverify-nef23-reverifier-1-c043cf5f 含 F-1/F-2、Draft Review 机读对 canonical、Executor 在案、Independence 五方互异、log WI23 节、plan-status exit 0、receipt-format 15 plans 0 malformed）；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、js mapping 8/8。roadmap WI23 勾选 post-commit（payload 外）。 payload=f6fcab5e36f2fb3f7e63ec570ea8a63de271f9a72b6ffed1efa13fa2ceb2bee6 ownership=whole-files



## Deferred But Adjudicated

（XML/XDSL 解析 → 宿主或后续；二进制编解码 → WI24；Excel → WI25；IO 适配 → 宿主；未圈定面 → 后续 WI 扩展）
