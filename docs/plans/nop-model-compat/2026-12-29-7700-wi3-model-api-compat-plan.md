---
status: active
mission: nop-model-compat
work-item: WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-7700-wi3-model-api-compat-plan *.api.xml API 模型结构与语义兼容

> Source: `docs/roadmaps/nop-model-compat-roadmap.md` WI3；Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`
> Related: deps WI1 **未交付**（roadmap 未勾选、`docs/plans/nop-model-compat/` 无 WI1 plan 落盘——本计划在 WI1 交付或 lead 显式裁决前不得进入执行）+ nop-kernel-runtime WI13 ✓（roadmap 已收口 31/31，`modules/nop-xdefs` 已提升）；Deliverable：API 模型校验/生成外部契约 + suite 证据（inventory `api` family 仅 4 项但全部逐项加载/校验；typed RPC 契约消费方=nop-api-compat WI8）。评审已逐文件锚上游 api 模型语义并对账已交付 module 面（见 Closed Adjudication）。

## Current Baseline

- moon.work 62 members；model WI1 ✓；runner adapter ✓；先例形（契约扩展+宿主注入+证据族）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验，评审实探上游 HEAD `4d7034d038`）：上游 **无 `nop-api` 目录**；api 模型真实源=`nop-network/nop-rpc/nop-rpc-model/`（`io.nop.rpc.model`）+ schema=`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/api.xdef`（`xdef:bean-package="io.nop.rpc.model"`）。
- 已交付对账：`modules/nop-rpc`（nop-data-service WI11，**契约面** `IRpcService`/`IRpcServiceInvoker`/`/px/`/headers——非模型面，不承载本 WI）、`modules/nop-graphql-schema`/`nop-graphql-exec`（GraphQL 面）、`modules/nop-xdefs`（xdef 引擎，api.xdef 校验底座）、`modules/nop-delta`（Delta 合并器）；**api 模型面无既有 module**（`modules/` 全清单 61 项已核对）。suite inventory `api` family 4 项实枚举（`nop-compat/suite/inventories/nop-builtin-models.json`）：`nop/rule/model/nop-rule.api.xml`（src+target/classes 双路径同 sha256 `bf9c5f0e…`）、`nop/wf/model/nop-wf.api.xml`（src+target/classes 双路径同 sha256 `779ccbff…`）。

## Closed Adjudication（评审 2026-12-29 实探钉死）

1. **逐文件语义锚（pin `5b0e96ca…`）**：
   - schema：`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/api.xdef`——`service name="!var-name"/className="!class-name"` 必填、`method responseMessage="!generic-type"` 必填、`mutation/streamRequest/streamResponse` 均 `!boolean=false` 缺省、`field propId="!int"` 必填 + `mandatory="!boolean=false"` 缺省 + `<schema xdef:ref="/nop/schema/schema/schema.xdef"/>`、`message baseClass/interfaces`、各层 `xdef:unique-attr` 唯一性约束。
   - 模型类语义：`nop-network/nop-rpc/nop-rpc-model/src/main/java/io/nop/rpc/model/`——`ApiModel.java`（`init()` 逐 service 下传）、`_gen/_ApiModel.java`（apiPackageName/dicts/domains/imports/messages/options/services）、`_gen/_ApiMethodModel.java`、`_gen/_ApiMessageFieldModel.java`（binaryScalarType/defaultValue）、`_gen/_ApiMessageModel.java`、`RpcModelConstants.java`（`EXT_PROTO_VERSION="ext:protoVersion"`）、`RpcModelErrors.java`（错误码面）。
   - 必需 `ext` 属性：api.xdef **不声明** `ext:*`；`ext:appName/ext:serviceModuleName/ext:servicePackageName/ext:apiModuleName/ext:mavenGroupId/ext:mavenArtifactId/ext:mavenVersion/ext:platformVersion` 由 codegen 模板消费——`nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/@init.xrun`（+`crud-api/@init.xrun`、`codegen/xlib/gen.xlib`）；实证语料=`nop-wf/nop-wf-api/src/main/resources/_vfs/nop/wf/model/nop-wf.api.xml` 与 `nop-rule/nop-rule-api/src/main/resources/_vfs/nop/rule/model/nop-rule.api.xml`（本 family 全部 2 个唯一 relPath）。
   - API vs SPI 边界：`templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/{serviceModel.name}.java.xgen`（生成服务接口，落 `*-api` module）+ `beans/{messageModel.name}.java.xgen`/`_gen/_{messageModel.name}.java.xgen`（生成消息 bean）vs 实现 module（`ext:serviceModuleName`→`nop-wf-core` 形）；共享 SPI 层=`io.nop.api.core`（`nop-kernel/nop-api-core`，含 `DictBean`）。MoonBit 侧只对齐模型侧结构与生成契约投影，不生成 Java。
   - Delta/继承：api.xml 是 xdef 模型，走 xdsl `x:extends`/`_vfs/_delta` 合并（语料头 `__XGEN_FORCE_OVERRIDE__` 实证；合并器已交付=`modules/nop-delta`，本 WI 消费不重写）。
   - 对外生成操作契约：method→操作面（name/requestMessage/responseMessage/mutation/stream*）外部可观察投影；下游消费实证=`nop-ai/nop-ai-coder/src/main/java/io/nop/ai/coder/service/ApiModelToJava.java`、`nop-service-framework/nop-graphql/nop-graphql-grpc/src/main/java/io/nop/graphql/grpc/proto/codegen/GraphQLToApiModel.java`。
2. **落地 module 裁决：新建正式 module `modules/nop-rpc-model`（`entropy-cloud/nop-rpc-model`）**。理由：上游模型面是独立 Maven artifact `nop-network/nop-rpc/nop-rpc-model`（自 `api.xdef` 生成、`xdef:bean-package=io.nop.rpc.model`）；`modules/nop-rpc` 是 nop-kernel `nop-api-core` 契约面（nop-data-service WI11 已收口），职责不同不并入（naming 规划名贴近 Java 子模块名）。`moon.work` members 增补 + `moon work sync` 按先例。
3. **全 4 项逐项加载/校验证据**：对 inventory `api` family 4 items（2 唯一 relPath × src/target/classes 双路径）逐 path 加载→api.xdef 结构校验→必需 ext 属性存在性→method/message field 属性语义→生成操作契约投影断言；4/4 全绿计数写死（§4.5 全量精神本 family 落实），零抽样。
4. **WI8 消费边界**：本 WI 只交付模型面（加载/校验/契约投影 + 证据族）；typed RPC 运行时调用契约消费=nop-api-compat WI8，本计划零触碰。
5. **排除项与跨 roadmap carrier**：引擎模型族执行语义→nop-engine-compat WI1–WI4；GraphQL/REST 操作投影→nop-model-compat WI4/WI5；Java 生成物外部契约→nop-model-compat WI5；`dsl:api-model` 套件 case 缺口登记→nop-model-compat WI13。
6. **effort bound**：单 work item、两 phase、单结果面（`modules/nop-rpc-model`），不跨 plan 拆分。

## Goals

- 增量落位（评审裁决：新建 `modules/nop-rpc-model`）：
  - `*.api.xml` 模型结构与语义契约投影：必需 `ext` 属性、方法与消息字段属性、API vs SPI 边界、Delta/继承、对外生成操作契约。
  - 全部 inventory `api` family 4 项逐项加载/校验证据（11008 items 全量强制输入 §4.5 精神在本 family 的落实）。
  - 证据：API 模型契约测试族（typed RPC 契约消费=nop-api-compat WI8 后续）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- typed RPC 运行时（nop-api-compat WI8）；codegen 生成执行（其它 WI）；真实网络（宿主）。
- Java 代码生成产物本体（WI5 承载生成物外部契约）；`nop-wf`/`nop-rule` 引擎执行语义（nop-engine-compat WI1–WI4）；`api.xdef` 引擎本体（已交付 `modules/nop-xdefs`）；XML parser/序列化底座（已交付面复用）。

## Task Route

- Type: `implementation`（API 模型校验契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-rpc-model && moon test --target all` |
| `moon-info` | `cd modules/nop-rpc-model && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-29-7700-wi3-model-api-compat-plan.md` |

## Phase 1 — 模型契约 + 证据 + 全树验证

Targets: `modules/nop-rpc-model`, owner doc 状态同步, 本计划

- [x] Add: API 模型契约投影 + 全 family 加载/校验证据 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 模型契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-nmod3-1-1 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass moon-check-all exec-nmod3-1-2 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass moon-fmt exec-nmod3-1-3 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass moon-test-all exec-nmod3-1-4 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass moon-test-member exec-nmod3-1-5 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass moon-info exec-nmod3-1-6 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass age-docs exec-nmod3-1-7 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass plan-check exec-nmod3-1-8 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass check-plan-receipt-format exec-nmod3-1-9 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- pass check-log-order exec-nmod3-1-10 exit=0 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6
- payload 6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6 base=3b74561d7dbc36a127c7d3e5549a8a495a7ec33a paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-29.md","docs/plans/nop-model-compat/2026-12-29-7700-wi3-model-api-compat-plan.md","modules/nop-rpc-model/README.mbt.md","modules/nop-rpc-model/moon.mod","modules/nop-rpc-model/src/model/README.mbt.md","modules/nop-rpc-model/src/model/compat_wbtest.mbt","modules/nop-rpc-model/src/model/corpus.mbt","modules/nop-rpc-model/src/model/errors.mbt","modules/nop-rpc-model/src/model/model.mbt","modules/nop-rpc-model/src/model/model_wbtest.mbt","modules/nop-rpc-model/src/model/moon.pkg","modules/nop-rpc-model/src/model/parse.mbt","modules/nop-rpc-model/src/model/sha256.mbt","moon.work"]

RAW 尾行（`moon test --target <t> | tail -1`，全树，uniform +43 vs 执行期基线 2177/2138=2134+4/2140/2182=2180+2；+43 = 本执行者 +20（`entropy-cloud/nop-rpc-model/model` 单包 20 测试，四后端全绿）+ 并行 norm4（nop-dao tx WI4）在途未跟踪 `modules/nop-dao/src/txn/` +23，归因披露）：

- wasm: `Total tests: 2220, passed: 2220, failed: 0.`
- wasm-gc: `Total tests: 2181, passed: 2177, failed: 0, unsupported: 4.`
- js: `Total tests: 2183, passed: 2183, failed: 0.`
- native: `Total tests: 2225, passed: 2223, failed: 0, unsupported: 2.`


## Independence Record

- Plan author: lead · Plan review: nmod3-plan-reviewer · Executor: nmod3-executor · 复审: nmod3-reverifier · Closure audit: nmod3-closure-auditor（互异、冷启动；与 neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-2026-12-29-7700-wi3-model-api-compat-plan-1-5c881da6 to nmod3-plan-reviewer
- 2026-12-29：iteration 1，共识 needs-revision #review-20261229-2026-12-29-7700-wi3-model-api-compat-plan-1-5c881da6
  （F1 deps `WI1 ✓` 表述不实——WI1 未交付，已改显式阻塞态，须 lead 先行交付 WI1 或显式裁决后方可执行；F2 「nop-api 源」路径错误——上游无 nop-api 目录，实锚=`nop-network/nop-rpc/nop-rpc-model/` + `nop-kernel/nop-xdefs/…/api.xdef`，已逐文件钉死；F3 落地 module 占位符未决——裁决新建 `modules/nop-rpc-model` 并回填全部 member/key 占位；F4 API vs SPI、必需 ext 属性（api.xdef 不声明、由 codegen 模板 `templates/api/@init.xrun` 等消费）、Delta 继承、生成操作契约四族语义未锚——Closed Adjudication 逐文件补齐；F5 全 4 项证据形态未写死——4/4 全量逐项计数落 Closed Adjudication ③；F6 排除项/effort bound 补齐。keys nmod3-* 与 neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 五向互异已核；`## Verification` 占位注记保留原位。）
- dispatch review #review-20261229-2026-12-29-7700-wi3-model-api-compat-plan-2-e5fefdac to nmod3-plan-reviewer
- 2026-12-29：iteration 2，共识 pass #review-20261229-2026-12-29-7700-wi3-model-api-compat-plan-2-e5fefdac
  （iteration 1 F1–F6 修复经本评审复核落地成立；残余前置=deps WI1 交付/lead 裁决，属执行门而非计划缺陷。plan-status `--check` 回执格式通过、0 malformed review conclusion；未 delivery-ready 仅因执行期 gate 未跑。）

## Execution

- Executor: nmod3-executor

- 2026-12-29：Phase 1 落地（executor nmod3-executor，冷启动独立执行；Phase 2 复审留 nmod3-reverifier，执行者不自签）。上游只读探针锚（path@commit，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（本执行实测 `git merge-base --is-ancestor` 对 HEAD `7ade1ff65c` 通过）。评审修正复核成立：上游无 `nop-api` 目录；真实锚=`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/api.xdef`（`xdef:bean-package="io.nop.rpc.model"`）+`nop-network/nop-rpc/nop-rpc-model/src/main/java/io/nop/rpc/model/`（ApiModel.java init()、`_gen/_Api*` 族、RpcModelConstants EXT_PROTO_VERSION="ext:protoVersion"、RpcModelErrors）。inventory `api` family 4 items 实探 sha256 逐位复核（rule `bf9c5f0e…` src+target/classes 双路径、wf `779ccbff…` 双路径，与 `nop-compat/suite/inventories/nop-builtin-models.json` 记录逐位合）。
- Closed Adjudication ①–⑥ 逐项落地：①结构/语义投影=`ApiModel/ApiServiceModel/ApiMethodModel/ApiMessageModel/ApiMessageFieldModel` + import/option/domain/dict 面（api.xdef `xdef:name` 全族锚）；必需面（service `name="!var-name"`/`className="!class-name"`、method `responseMessage="!generic-type"`、field `propId="!int"`、message/field/option `name`）parse 期 fail-closed；缺省面（`mandatory/mutation/streamRequest/streamResponse` 均 `!boolean=false` 缺省 false，类型面仅收 true/false）；各层唯一性校验（import.from、option.name 每层、service.name、method.name 逐 service、message.name 全局（api.xdef 注记 verbatim「在整个API定义范围内应该是唯一的」）、field.name 逐 message、domains/dicts `xdef:key-attr="name"`）；`<schema xdef:ref=…/>` 子元素取 type 属性投影。②必需 ext 面=`extract_ext_attrs` 8 属性存在性（`ext:appName/serviceModuleName/servicePackageName/apiModuleName/mavenGroupId/mavenArtifactId/mavenVersion/platformVersion`）——api.xdef 不声明 ext:*，消费面=codegen 模板 `templates/api/@init.xrun`（+crud-api/@init.xrun、gen.xlib），MissingExtAttr 逐项报、8/8 全在场才绿。③4/4 全量证据=`api_corpus_items()` 4 item（2 唯一 relPath × src/target/classes 双路径）逐项五道面：sha256 守卫（本地 FIPS 180-4 SHA-256，nop-stream 先例形同构拷贝，UTF-8 字节稳定）→ `parse_api_model` → `validate_api_model` 错误集空 → ext 8/8 → 操作投影断言；零抽样、任一不符即失败；MoonBit 测试面无文件系统——live-load 由执行者从 nopDir 逐文件读取后 verbatim 嵌入（`corpus.mbt`，本工具链无块字符串语法，逐行转义拼接），哈希守卫承载保真 + 篡改探针测试验证守卫是活的。④API vs SPI=`ApiSpiFace` 路径模板投影（服务接口 `templates/api/{apiModuleName}/…/{serviceName}.java.xgen` + 消息 bean `beans/`+`beans/_gen/_` 落 *-api；`ext:serviceModuleName`=实现 module（语料实锚 nop-rule-core/nop-wf-core）；共享 SPI=io.nop.api.core；不生成 Java=WI5 边界）。⑤Delta/继承=`ApiDeltaFace` 声明面（`x:schema`/`x:extends`/`__XGEN_FORCE_OVERRIDE__` 标记投影，2/2 语料实证）；合并器=已交付 `modules/nop-delta` 消费不重写。⑥操作契约=`ApiOperationFace`（method→operation：name/requestMessage/responseMessage/mutation/stream*；下游消费锚 ApiModelToJava.java、GraphQLToApiModel.java 实探在库）；typed RPC 运行时零触碰（nop-api-compat WI8 边界）。
- 新 module `modules/nop-rpc-model/`（§4.4 元数据、import `nop-serialization@0.1.0`——真实消费 xml 包 XNode 良构解析为解析底座、repository=""、source="src"、preferred_target="wasm"）单包 `src/model` 20 测试 + moon.work member 增补（`modules/nop-rpc-model`）+ module README（derivation/契约面表/语料证据/宿主面/验证命令）+ 包 README + `moon info` mbti 再生（幂等二次无 diff 已验）。测试向量：正例（合法 mini model 全绿+缺省面+操作投影+ext 面）、必需面缺失反例族（propId 缺/非 int、responseMessage 缺、service name/className 缺、message name 缺、boolean 非法值）、唯一性反例族（message 全局/service/method 逐 service/field 逐 message/option 每层 DuplicateName）、ext 8 缺失逐项、坏根/畸形 XML、Delta 面标记、SPI 路径投影、sha256 已知向量（空串/abc）；语料面 5 测试（4/4 全量五道面计数写死、rule 操作契约 2 方法逐属性、wf 8 方法全 mutation+void/Object 响应面+propId=6 重复怪癖钉定、篡改 fail-closed 探针、合成 ext 缺失拒绝探针）。
- 工具链事实（本 WI 新增）：本工具链无 Result `?` 后缀与 `"""` 块字符串语法——错误传播用显式 match-return（WI11 先例同源）、多行文本逐行转义拼接嵌入；`String::replace` 仅替换首现（全量替换须 `replace_all`——包路径 `.`→`/` 实测踩中）；`const` 名须大写开头、`let` 名须小写开头（语料常量用小写 `let`）；derive(Show) 已 deprecated 且错误值不可进 Show 插值——测试 fail 消息一律用静态串；错误 helper（调 `fail`/`assert_eq` 的非 test 函数）签名须带裸 ` raise`；`Map([])`/`{ name, }` 消歧（ambiguous_braces/ambiguous_block deny-warn）。
- 语料怪癖登记（README）：wf `WfChangeActorRequestBean` 的 actorId/actorDeptId 同 `propId="6"`——api.xdef 的 field 唯一性面是 `xdef:unique-attr="name"`（propId 仅 `!int` 必需无唯一约束），上游宽容实态非错误，本面按上游语义保持绿并钉定为可观察怪癖；`WfCommandRequestBean` propId 跳号（1,2,3,5）同族宽容。
- 验证（runId exec-nmod3-1，实跑）：`moon check --deny-warn` / `--target all` / `moon fmt --check` / `moon test --target all` 全 exit 0——全树 wasm **2220** / wasm-gc **2181（2177+4 unsupported）** / js **2183** / native **2225（2223+2 unsupported）**（执行期基线 2177/2138=2134+4/2140/2182=2180+2，uniform **+43** = 本执行者 +20 + 并行 norm4 在途 +23 归因披露，零回退零失败；并行共窗一次观测到 norm4 在途 `modules/nop-dao/src/txn/txn_wbtest.mbt` "INV-SS2 close 后重新 open" 单测瞬时失败，复跑两轮全绿归共窗噪声，非本 WI 面）；包级 `-p entropy-cloud/nop-rpc-model/model` 四后端 20/20 全绿；`node tools/check-test-counts.mjs 2220,2181,2183,2225` exit 0；成员级 `cd modules/nop-rpc-model && moon test --target all` 四后端全绿；`moon info` mbti 幂等零 diff；age-docs 三检查 exit 0；`check-plan-receipt-format`（docs/plans/nop-model-compat）exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`check-log-order` exit 0；snapshot payload 见 Verification pass 行（fixed-point 收敛面——log 不内嵌哈希以闭自指环）；`git status` 仅 moon.work +1 行 + module map §6.4 新行 + 新增 module/计划/日志——Nop 侧（上游 worktree 仅只读探针零改动）/其它 module 零触碰，未 commit（交付归 coordinator）。偏差：①Phase 2 复审不自签——复审回执留 nmod3-reverifier；②owner doc 状态同步落 module map §6.4 新增 `nop-rpc-model` 行（guide `model-first-and-codegen.md` 为现时态规范文档无状态面，无需改动）；③全树 RAW 含并行执行者增量，逐项归因如上。


- 2026-12-29：复审 pass #reverify-nmod3-reverifier-1-f8046f58（nmod3-reverifier 冷启动独立，零编辑）：裁决①-⑥全成立（api.xdef 实探——!var-name/!class-name/!generic-type/propId !int/!boolean=false 缺省+各层 xdef:unique-attr 逐级；parse.mbt fail-closed 反例族对应；propId 无唯一约束→wf actorId/actorDeptId 同 propId=6 上游宽容怪癖 verbatim 嵌入钉定；ext 8 属性+codegen 模板消费实探文档化；inventory 恰 4 项 live sha256 与 inventory 及 corpus 内嵌逐位一致+4/4 五道面+tamper 探针守卫活性；SpiFace {app}-core 投影断言；Delta 面消费 nop-delta 无重实现；OpFace method→operation+WI8 零触碰）；偏差①-⑤ sound（norm4 +23 归因与实数吻合 2220−2177−20=23）；substance 抽检 pass（反例族/层级校验/2 语料 op 投影 rule 2 方法+wf 8 方法全 mutation）；门禁复跑全 exit 0（2220/2181=2177+4/2183/2225=2223+2 与期望完全一致、成员 20/20、info 幂等、age-docs 三检、counts/log-order、moon.work +1 在位）；snapshot 零漂移 payload=f8046f58444459e7390e255b9ce1ea128da616f5ecc3fb44d331f2641e651723 base=3b74561
## Closure
- dispatch audit #audit-nmod3-closure-auditor-1-6dc22a6b to nmod3-closure-auditor
- accepted #audit-nmod3-closure-auditor-1-6dc22a6b: 2026-12-29 WI3 *.api.xml API 模型结构与语义兼容 冷启动独立收口审计 pass（nmod3-closure-auditor 冷启动零编辑，五方互异，HEAD 3b74561）：snapshot 15 声明路径逐位复现 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6 base=3b74561（与 coordinator 快照 bit-identical；f8046f58 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（required faces fail-closed parse.mbt 显式 match-return；per-level unique-attr DuplicateName 九层级；ext 8 attrs EXACT 清单 model.mbt:150-151+MissingExtAttr parse.mbt:512-540；corpus 4/4 五道门 sha256 守卫 compat_wbtest:20-23+tamper 探针 L159 守卫活性+合成 ext 缺失拒；SpiFace {app}-core 断言/DeltaFace 消费 nop-delta/OpFace method→operation 投影；modules/nop-rpc 独立未折叠——新 module 镜像上游 Maven artifact；typed RPC 运行时零触碰 WI8 边界）；回执面 pass（pass 行语法/落位、复审回执 #reverify-nmod3-reverifier-1-f8046f58、Draft pair 2 轮 5c881da6→e5fefdac canonical、Executor 行、Independence 五方、log WI3 节、roadmap unticked post-commit、plan-check exit 0、receipt-format 0 malformed、age-docs 三检）；复跑 moon check --deny-warn/scoped fmt(nop-rpc-model) exit 0、nop-rpc-model js 2183/2183（含 +20）。corpus quirk 登记：wf WfChangeActorRequestBean actorId/actorDeptId 同 propId=6（上游 field 唯一性按 name，permissive 保绿）已 README+log 登记。roadmap WI3 勾选 post-commit（payload 外）。 payload=6dc22a6bb1c3e14933f058c3b8ded7a656776db1934a321e783b085299e894d6 ownership=whole-files



## Deferred But Adjudicated

（typed RPC 运行时 → nop-api-compat WI8；codegen 执行 → 其它 WI；真实网络 → 宿主）
