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

- [ ] Add: API 模型契约投影 + 全 family 加载/校验证据 + README/INV 更新。
- [ ] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [ ] 模型契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [ ] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [ ] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [ ] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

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

## Closure

## Deferred But Adjudicated

（typed RPC 运行时 → nop-api-compat WI8；codegen 执行 → 其它 WI；真实网络 → 宿主）
