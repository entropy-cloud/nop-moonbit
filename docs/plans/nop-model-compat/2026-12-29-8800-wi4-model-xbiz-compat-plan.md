---
status: active
mission: nop-model-compat
work-item: WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-8800-wi4-model-xbiz-compat-plan *.xbiz BizModel 模型兼容

> Source: `docs/roadmaps/nop-model-compat-roadmap.md` WI4；Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`（roadmap WI4 行 Owner 实名；投影/codegen 语境辅锚=`docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`）
> Related: deps WI1 ✓ + nop-kernel-runtime WI13 ✓（WI2/WI3 已先行交付，本 WI 不依赖）；Deliverable：BizModel 模型兼容证据 + 元数据投影契约扩展（inventory `xbiz` family 912 项）。评审须锚上游 biz.xdef/XBiz 模型语义实名文件并对账既有 delta/xmeta/xdef 面与 WI3 rpc-model 语料面（WI3 rpc-model corpus=api family 4 项：nop-rule.api.xml+nop-wf.api.xml 双路径——与 xbiz 语料零 item 重叠；nop-rule/nop-wf module 各持 8 项 xbiz 属本 WI 语料，机制级复用 nop-rpc-model 的 sha256/parse/corpus 载体，非 item 级）。

## Current Baseline

- moon.work 63 members；model WI1-WI3 ✓（清单 harness/ORM 闭包/ApiModel 新 module nop-rpc-model）；dsl WI3/WI4/WI5 ✓（xdef 校验/delta 合并/xmeta）；runner driver 契约 dsl:xbiz（处置表 WI1：xbiz=full-load+generate，912 项——generate 半边由 WI5 承载，本 WI 交付 full-load+模型侧投影契约）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验——本评审实测 `git rev-parse HEAD`=`7ade1ff65caace3cfa9b5977566876bb33766094` 且 inventory `pinnedCommit` 逐位同）：biz.xdef schema/XBiz 模型类（`x:extends`/gen-extends/post-extends、`bo:` 内置动作、自定义动作、action/auth 声明、GraphQL/REST 操作面投影）。
- 探针基线（评审者 2026-12-29 实测）：nopDir=../nop-entropy-wt/nop-entropy-master READ-ONLY；inventory `families[34]` xbiz count=912 亲测核符；**912=456 src（445 src/main + 11 src/test）+456 build（target/classes+test-classes），20 个上游 module**；456 个 unique relPath **恰 1:1 成对**（每 relPath 恰 src+target 两个 path item，同 sha——与 orm 76 relPath 跨 module 异文形不同）；src 语料合计 ~194KB（avg 426B，max 8967B=`nop-wf/nop-wf-core/.../approval-support.xbiz`）；src `_` 前缀碎片 220 个、src 携带 `x:extends` 230 项、`_delta` xbiz 10 项；build 侧 456/456 逐项在盘 sha256 与 src 侧及 inventory 三方判等亲测通过。

## Closed Adjudication

1. **912 项实相与配对口径**：912=456 非 build（src/main 445+src/test 11）+456 build 副本，亲测核符；456 relPath 恰 1:1 src↔target 成对（无 orm 形 relPath 冲突），配对仍按 inventory 逐 path 项执行。
2. **build-456 背书机制 = 逐项同 sha 配对背书（endorsement-by-pairing，照录 WI2 裁决②）**：对每个 build 项取 src 侧对应路径（`/target/classes/`↔`/src/main/resources/`、`/target/test-classes/`↔`/src/test/resources/`），以**执行时在盘实测 sha256**（不信任 pin 文本）判等：配对且同 sha → 该项计为 validated（不重算语义结果）；无对应 src 项或 sha 不等 → fail-closed。实测现况 456/456 配对同 sha；912/912 由此闭合，无静默漏项。此机制与 parity WI3 不重算裁决不冲突（哈希配对=新守卫证据）。
3. **src-456 全量加载/校验 = 本 WI 的 bar（§4.5 零采样）**：456 项逐项——严格 XML 解析（根 `<biz>`）→ `x:schema="/nop/schema/biz/xbiz.xdef"` 挂载契约校验 → 必需面 parse 期 fail-closed（action/loader/arg `name` 均 `!string`/`!var-name`）→ 缺省面（`disabled/idempotent/safe/async/bizSequential/publicAccess/bo:triggerStateChange` 等 `!boolean=false` 族，类型面收 true/false）→ `x:extends` 链解析（wire-only：已交付 `modules/nop-delta` 消费不重写；相对 sibling `_X.xbiz` 碎片形，语料 230 项实证；`xdef:default-extends="/nop/core/defaults/default.xbiz"` 该资源**全仓不存在**，上游语义=`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xdef/impl/XDefinition.java:70-75` 缺资源 ignore（`nop.xdef.ignore-unknown-default-extends`），语料零项解析它——钉为可观察事实，不发明文件）。可行性亲测：src 语料 ~194KB/456 项（avg 426B）→ 单工作项承载成立。**深语义面（bo:/auth/txn/tcc/maker-checker/cache/interceptor/observes）=投影级**：属性/子元素存在性与类型面校验，不执行状态机/事务/auth 强制。上游锚：`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/biz/xbiz.xdef`（116 行）——root `<biz>`（L9-13：`xdef:check-ns="graphql,task,bo"`、`graphql:base="csv-set"`、`wfName/metaDir`）、`disabledActions`/`inheritActions` word-set（L16-20）、`actions`（L22-80：`query`=BizActionModel 全形 L30-70、`mutation` L72 `xdef:ref="BizActionModel"`+`bo:triggerStateChange="!boolean=false"`、`subscription` L74、内部 `action` L79 注记 verbatim「内部函数，不对外暴露为graphql操作」→ 不投影）、`auth xdef:ref="../schema/auth.xdef"`（L35）实锚=`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/auth.xdef`（`roles="csv-set" permissions="multi-csv-set" publicAccess="!boolean=false" skipWhenNoAuth="boolean"`）、`loaders`（L82-98 BizLoaderModel）/`interceptors`/`state-machine`/`observes`；`bo:` 深语义仅 `bo:triggerStateChange` 一面（语料稀用：src/main 抽样 80 项仅 1 项 state-machine publish/unpublish mutation 携带 `="true"`）。XBiz 模型类锚=`nop-service-framework/nop-biz/src/main/java/io/nop/biz/model/`（BizModel/BizActionModel/BizLoaderModel/BizActionArgModel/BizReturnModel/BizTxnModel/BizTccModel/BizMakerCheckerModel/BizCacheModel/BizCacheEvictModel/BizInterceptorModel/BizObserveModel/BizSubscribeModel + `_gen/_*` 头注 verbatim「generate from /nop/schema/biz/xbiz.xdef」）。GraphQL/REST 操作投影契约=`ApiOperationFace` 同形（WI3 先例）：query/mutation→graphql 操作、subscription→订阅、内部 action 不投影、arg/return `graphql:type` 面。
4. **落位 module 裁决**：新建 `modules/nop-biz-model`（单包 `src/bizmodel`，`repository=""`、`source="src"`），derive 自上游 artifact `nop-service-framework/nop-biz`（io.nop.biz）的**模型面** `io/nop/biz/model/`——运行时面已由既有 `modules/nop-biz`（service 框架，WI9 域）承载，不混装不触碰；闭包守卫=`nop-compat/tools/check-xbiz-closure.mjs`（WI2 `check-orm-closure.mjs` 同形，nopDir READ-ONLY 实跑）。本 WI 语料面与 WI3 `nop-rpc-model` api 语料零 item 重叠（WI3 corpus=api family 4 项），机制级复用其 sha256/parse/corpus 载体形。module README + moon.work member 增补 + `moon info` mbti 再生。
5. **service-runtime WI2 边界（投影 only）**：本 WI 交付 BizModel 模型加载/校验/操作投影**契约声明面**；运行时执行（invoke/装饰器链/事务包裹/auth 强制/CrudBiz 语义）=nop-service-runtime-compat WI2 与既有 `modules/nop-biz` 运行时面，零触碰。
6. **证据形态 + fail-closed 计数**：456 src 全量五道面（在盘 sha256 守卫→parse→validate 错误集空→必需/缺省面→操作投影断言）+456 build 配对背书+守卫断言 xbiz 闭包计数恰 912（`EXPECTED_XBIZ_COUNT=912`）+篡改探针验证守卫活性；未知引用边/解析失败/配对缺失一律 fail-closed 不降级 skip；pass 行按 `- pass <key> <runId> exit=<code> payload=<hash>` 落 `## Verification`。语料嵌入=执行者从 nopDir 逐文件 verbatim 嵌入（多行转义拼接，本工具链无块字符串），哈希守卫承载保真。
7. **排除**：见 Non-Goals。
8. **effort bound**：单工作项两阶段（Phase 1 实现+Phase 2 复审）单证据面（biz-model 契约+闭包守卫），可行。

## Goals

- 增量落位（裁决④：新建 `modules/nop-biz-model` 包 `src/bizmodel` + `nop-compat/tools/check-xbiz-closure.mjs` 守卫）：
  - BizModel 结构/语义契约投影：`x:extends`/gen-extends/post-extends 链（wire-only 复用已交付 dsl WI4 delta 面 `modules/nop-delta`，default-extends 缺资源忽略面裁决③）、`bo:` 内置动作声明面、自定义 query/mutation/subscription/action 面、action/auth 声明面、GraphQL/REST 操作面投影契约（投影 only——运行时=nop-service-runtime WI2 边界，裁决⑤）。
  - inventory `xbiz` family 912 项全量闭包对账（裁决①②③：src 456 全量 parse+root+schema 校验零采样、build 456 逐项同 sha 配对背书——沿用 WI2 机制；912 的 src/build=456+456 划分实测钉定）。
  - 证据：契约测试向量 + 计数守卫 fail-closed（`EXPECTED_XBIZ_COUNT=912`，裁决⑥）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- BizModel 运行时执行（nop-service-runtime WI2；`modules/nop-biz` 运行时面零触碰）；GraphQL schema 生成（api WI1）；codegen 生成物与 WI1 处置表 generate 半边（WI5 承载）；auth 强制语义（nop-service-runtime WI4 内置权限资源对账）；state-machine 执行语义（engine 族 carrier）与 `state-machine.xdef` 本体（dsl 面）；suite 写入（镜像只读——`dsl:xbiz` 套件 case 缺口按模型面登记 WI13、record/扩容唯一 carrier=parity-wi4，本 WI 不宣称套件侧覆盖）；运行时域（request/response/headers/租户上下文）投影。

## Task Route

- Type: `implementation`（BizModel 模型契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-biz-model && moon test --target all` |
| `moon-info` | `cd modules/nop-biz-model && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-29-8800-wi4-model-xbiz-compat-plan.md` |

## Phase 1 — 模型契约 + 语料对账 + 全树验证

Targets: `modules/nop-biz-model`, `nop-compat/tools/check-xbiz-closure.mjs`, owner doc 状态同步, 本计划

- [x] Add: BizModel 契约投影 + 912 项闭包对账 harness（src-456 全量加载/校验 + build-456 配对背书 + 计数守卫）+ README/INV 更新 + moon.work member 增补。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`check-xbiz-closure.mjs` 实跑 exit 0（912/912 闭合）；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 模型契约就位、912/912 闭合、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification



- pass moon-check exec-nmod4-1-1 exit=0 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250
- pass moon-check-all exec-nmod4-1-2 exit=0 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250
- pass moon-fmt exec-nmod4-1-3 exit=0 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250
- pass moon-test-all exec-nmod4-1-4 exit=0 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250
- pass moon-test-member exec-nmod4-1-5 exit=0 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250
- pass moon-info exec-nmod4-1-6 exit=0 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250
- pass age-docs exec-nmod4-1-7 exit=0 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250
- pass plan-check exec-nmod4-1-8 exit=0 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250

- payload c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250 base=8bf38dc747d453a17c445baba0ab9c8becd8bd94 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/service-framework.md","docs/plans/nop-model-compat/2026-12-29-8800-wi4-model-xbiz-compat-plan.md","modules/nop-biz-model/README.mbt.md","modules/nop-biz-model/moon.mod","modules/nop-biz-model/src/bizmodel/README.mbt.md","modules/nop-biz-model/src/bizmodel/bizmodel_wbtest.mbt","modules/nop-biz-model/src/bizmodel/corpus.mbt","modules/nop-biz-model/src/bizmodel/errors.mbt","modules/nop-biz-model/src/bizmodel/model.mbt","modules/nop-biz-model/src/bizmodel/moon.pkg","modules/nop-biz-model/src/bizmodel/parse.mbt","modules/nop-biz-model/src/bizmodel/sha256.mbt","moon.work","nop-compat/tools/check-xbiz-closure.mjs","nop-compat/tools/xbiz-closure-guards.test.mjs"]

RAW 尾行（moon test --target all 实跑）：wasm `Total tests: 2262, passed: 2262, failed: 0.` · wasm-gc `Total tests: 2223, passed: 2219, failed: 0, unsupported: 4.` · js `Total tests: 2225, passed: 2225, failed: 0.` · native `Total tests: 2267, passed: 2265, failed: 0, unsupported: 2.`（对本 WI 起点 2255/2216=2212+4/2218/2260=2258+2 均匀 +7，零回退；`node tools/check-test-counts.mjs 2262,2223,2225,2267` exit 0）

## Independence Record

- Plan author: lead · Plan review: nmod4-plan-reviewer · Executor: nmod4-executor · 复审: nmod4-reverifier · Closure audit: nmod4-closure-auditor（互异、冷启动；与 nmod3/nmod2/nmod1/norm4/norm3/ndsl5/ndsl4/neng4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-2026-12-29-8800-wi4-model-xbiz-compat-plan-1-e940d68f to nmod4-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-2026-12-29-8800-wi4-model-xbiz-compat-plan-1-e940d68f
  （冷启动独立评审，实测 nopDir HEAD=`7ade1ff65c` + inventory pin `5b0e96ca…` 亲核：①912=456 src（445 src/main+11 src/test）+456 build 亲测核符，456 relPath 恰 1:1 src↔target 成对（与 orm 76 relPath 冲突形不同），配对按逐 path 项；②build-456 背书=WI2 裁决②机制照录，456/456 在盘 sha256 与 src 及 inventory 三方判等亲测通过；③src-456 全量=bar（§4.5 零采样），src 语料 ~194KB/456 项亲测（avg 426B/max 9KB）→ 单工作项可行；深语义面（bo:/auth/txn/tcc/拦截器）投影级——xbiz.xdef（116 行）逐文件锚定（root L9-13 check-ns/graphql:base、actions L22-80 query/mutation L72 bo:triggerStateChange/subscription/内部 action L79 不投影、auth L35 → schema/schema/auth.xdef roles/permissions/publicAccess 面、loaders L82-98）+ XBiz 模型类锚 nop-service-framework/nop-biz/io/nop/biz/model/ `_gen/_*` 头注 verbatim；default.xbiz `/nop/core/defaults/default.xbiz` 全仓不存在→XDefinition.java:70-75 缺资源 ignore 语义钉定，不发明文件；x:extends 语料 230 项/`_` 碎片 220/`_delta` 10 亲测；④落位裁决=新建 `modules/nop-biz-model`（包 `src/bizmodel`，derive 自上游 artifact nop-biz 模型面；运行时面 `modules/nop-biz` WI9 不触碰）+ `nop-compat/tools/check-xbiz-closure.mjs`（WI2 工具同形），member/key 占位全回填；⑤service-runtime WI2 边界=投影 only 钉死；⑥证据形态=五道面+`EXPECTED_XBIZ_COUNT=912` fail-closed+篡改探针；⑦排除补齐（generate 半边→WI5、auth 强制→service-runtime WI4、dsl:xbiz 套件缺口→WI13+parity-wi4 carrier）；⑧effort bound=单工作项两阶段单证据面成立。评审就地修正：Owner 行改锚 roadmap WI4 实名 `service-framework.md`（model-first-and-codegen.md 降为辅锚——roadmap 为 work-item 元数据唯一事实面）；探针基线/Closed Adjudication ①–⑧/Non-Goals 全补；prereqs `moon-test-member`/`moon-info` 占位回填 `modules/nop-biz-model`；Phase targets 具名；WI3 rpc-model 语料面对账补记（api family 4 项与 xbiz 语料零 item 重叠、机制级复用）；keys `nmod4-*` 与 nmod3/nmod2/nmod1/norm4/norm3/ndsl5/ndsl4/neng4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/nsr1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异已核；`## Verification` 占位注记保留原位。）

## Execution

- Executor: nmod4-executor

- 2026-12-29（Phase 1，冷启动独立执行；上游 READ-ONLY `../nop-entropy-wt/nop-entropy-master` @ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，HEAD `7ade1ff65c` `git merge-base --is-ancestor` 祖先亲验）：
  - **交付① model module**：新建 `modules/nop-biz-model`（entropy-cloud/nop-biz-model，单包 `src/bizmodel`，derive 自上游 artifact `nop-service-framework/nop-biz` 模型面 `io/nop/biz/model/`；运行时面既有 `modules/nop-biz` 零触碰，裁决④）。`model.mbt`：BizModelFace/BizActionModel/BizLoaderModel/BizActionArgModel/BizReturnModel/BizAuthModel/BizTxnModel/BizTccModel/BizMakerCheckerModel/BizCacheModel/BizCacheEvictModel/BizInterceptorModel/BizObserveModel 结构投影（xbiz.xdef `xdef:name` 全族 + `_gen/_*.java` 属性面）+ xdef 根锚面（`xdef:check-ns="graphql,task,bo"` verbatim、`graphql:base` csv-set 解析、`xdef:default-extends="/nop/core/defaults/default.xbiz"` 缺资源 ignore face=XDefinition.java L70-75 可观察事实钉定、资源不发明）+ `BizGraphQLFace` 操作投影（query/mutation/subscription 投影、internal action 注册不投影=L79 注记 verbatim）+ `BizBuiltinActionFace`（bo: 内置动作声明面）。`parse.mbt`：必需面（query/mutation/subscription/action 四形 `name=!string`、loader `name`、arg `name=!var-name`、tcc `cancelMethod=!var-name`、observe `id/from/eventPattern`）、`!boolean=false` 缺省族类型面收 true/false、interceptor `order=!int=100` 缺省 100、arg.name 逐 action/loader 唯一 + actions key-attr 合并键 kind+name（跨 kind 同名语料 39 例实证合法不收紧）、根 `x:schema` 挂载契约 `=/nop/schema/biz/xbiz.xdef`、auth 声明面（auth.xdef：roles csv-set/permissions multi-csv-set/publicAccess/skipWhenNoAuth）、`x:extends` wire-only 解析（逗号多目标/sibling `_X.xbiz` 碎片/绝对路径/`super`→delta 剥离 base；unresolved fail-closed）+ `x:gen-extends`/`x:post-extends` 在场声明面 + bo: 前缀声明元素计数；解析底座=已交付 `nop-serialization/xml` 复用不重写。`sha256.mbt` 守卫 + `errors.mbt` fail-closed 变体集。
  - **交付② corpus 912/912 闭包**（`corpus.mbt` 全量零抽样 verbatim 嵌入 + `bizmodel_wbtest.mbt` 7 测试 ×4 后端）：912 = 456 src（445 src/main + 11 src/test）+ 456 build（target/classes + target/test-classes），456 唯一 relPath 恰 1:1 成对，20 上游 module。src-456 五道面（①sha256 守卫↔inventory 逐位 ②根 `<biz>` 结构解析 ③validate 错误集空 ④schema 挂载+`x:extends` 链解析 fail-closed ⑤GraphQL 投影断言）456/456 全绿；build-456 per-path 1:1 同 sha 配对背书 456/456 全绿（live-disk 三方判等由交付③承载）。912 闭包对账表（guard+测试双面冻结）：

    | 面 | 实测 | 冻结 |
    | --- | --- | --- |
    | inventory xbiz family | 912（src 456=445+11 / build 456） | 912 |
    | 唯一 relPath（1:1 成对） | 456 | 456 |
    | `_delta` items（src 5 + build 5） | 10 | 10 |
    | 根 `x:extends` 模型 / 解析边 | 230 → 228 resolved + 4 super，unresolved 0 | 230 / 228+4 |
    | `_` 前缀碎片 | 220 | 220 |
    | query / mutation / subscription / internal（注册不投影） | 15 / 62 / 0 / 1 | 同 |
    | mutation `bo:triggerStateChange="true"` | 2（nop/wf/model/NopWfDefinition publish/unpublish） | 2 |
    | loader / auth 直接声明（roles 20 + permissions 8 子集） | 2 / 66 | 同 |
    | `x:gen-extends` / `x:post-extends` / bo: 声明元素 / state-machine | 224 / 225 / 4 / 2 | 同 |
  - **交付③ tools guard**：`nop-compat/tools/check-xbiz-closure.mjs`（WI2 check-orm-closure.mjs 同形；live-disk 实跑 exit 0）——`EXPECTED_XBIZ_COUNT=912` 计数守卫、456 唯一 relPath 1:1 断言、build-456 逐项 live on-disk sha256 与 src 侧及 inventory 三方判等配对背书、src-456 全量 parse/根 `<biz>`/schema 挂载/必需+缺省面/唯一面/extends wire-only 解析、语料锚 15 项逐项冻结重算、xbiz.xdef 契约锚（check-ns/graphql:base/default-extends）+ default-extends 资源在场即 fail（ignore-unknown 可观察事实钉定）；`xbiz-closure-guards.test.mjs` 8 测试（锚常量/多目标解析/四形 extends/必需+缺省负例/arg 唯一负例/计数漂移 exit 1/usage exit 2/全仓 live 绿）。
  - **交付④ 发布要件**：moon.work member 增补 `modules/nop-biz-model`；module README（上游锚/契约面表/912 语料证据/投影级边界）+ 包 README + moon.mod description；`docs/architecture/nop-moonbit-module-map.md` `nop-biz-model` 行；owner doc `docs/moonbit-guide/05-nop-platform/service-framework.md` §6 模型面行（裁决 Owner 同步）；`moon info` mbti 再生（`*.mbti` gitignored，tracked 零 diff——与 `nop-rpc-model` 先例形一致）。Nop 侧零触碰；未 commit（交付归 coordinator）。
  - **Phase 2**：独立复审归 nmod4-reverifier（本执行者不自签）；日志一节已落 `docs/logs/2026/12-29.md`（WI4 节，reverse-chron 顶置，check-log-order 绿）。
  - 偏差登记：①全树 gate 与并行执行者 norm5（nop-dao tenant/logical_delete/shard）共窗——本 WI 验证基线取其完成态实跑值 wasm 2255/wasm-gc 2216=2212+4/js 2218/native 2260=2258+2，本 WI 均匀 +7（7 测试块）至 2262/2223=2219+4/2225/2267=2265+2，零回退；共享 docs/logs 双节保留。②`docs/architecture/nop-moonbit-module-map.md` 新行初稿 `XDefinition.java:70-75` 裸行引用触发 check-doc-references [line-ref]——改为 L70-75 文字形（外部 checkout 不带行号锚），age-docs 三检恢复绿。 ③初稿曾增补 `nop-compat/suite/inventories/README.md` xbiz 守卫行，实测 `embed-suite.test.mjs` corpus-digest fail-closed 红（suite=镜像只读，inventories README 亦入 corpus 面）——当轮回退该行，`node --test nop-compat/tools/*.test.mjs` 恢复 68 pass 0 fail；「INV/README 更新」以 module README 语料证据节 + 守卫工具文档锚承载，suite 保持零触碰（WI3 同口径）。


- 2026-12-29：复审 pass #reverify-nmod4-reverifier-1-9bdcd243（nmod4-reverifier 冷启动独立，零编辑）：912=456+456 闭包独立复算（456 唯一 relPath 恰 1:1 成对 0 unpaired；_delta 10；x:extends 230；`_` 碎片全 912 侧 440=220×2 与 src-only 口径一致；8 个等距抽样 sha256 磁盘↔inventory OK；corpus.mbt 独立解码验算 912 项/455 文本常量 dedup 1 例 sha 判等无害/912 text→sha256 逐位 match 0 mismatch）；default.xbiz 全仓递归确认不存在→ignore face 钉定成立；xbiz.xdef 116 行锚亲核（root check-ns/graphql:base csv-set/default-extends/disabledActions word-set/mutation bo:triggerStateChange/subscription/内部 action 注记 verbatim）；闭包工具实跑 exit 0（912/912+投影面计数全一致）+守卫 8/8；WI3 机制复用零 item 重叠亲测（api 4 项 ∩ xbiz=0）；build-456 配对背书三路判等实跑；偏差①-⑤ sound（suite 零改动 git 0 行+embed-suite 7/7）；substance reject 向量亲核（required-missing/unique-attr/bad boolean/非 biz 根/unresolved extends/valid accept）+投影 only 边界成立；门禁复跑（moon clean 后）全绿（check 697 tasks/check-all 1402/fmt/test-all RAW 2262/2223=2219+4/2225/2267=2265+2——native 首跑 2 例端口占用 flake（examples server）隔离复跑 2265 pass 0 fail 非 WI4 面/closure 守卫/counts/log-order）；snapshot 零漂移 payload=9bdcd243605d21183e3a1aa6296ae46eb77366ef18f9c6392e1723603187b0d4 base=8bf38dc
## Closure
- dispatch audit #audit-nmod4-closure-auditor-1-c4cded39 to nmod4-closure-auditor
- accepted #audit-nmod4-closure-auditor-1-c4cded39: 2026-12-29 WI4 *.xbiz BizModel 模型兼容 冷启动独立收口审计 pass（nmod4-closure-auditor 冷启动零编辑，五方互异，HEAD 8bf38dc）：snapshot 17 声明路径逐位复现 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250 base=8bf38dc（与 coordinator 快照 bit-identical；9bdcd243 为执行/复审时点历史值——lesson-10 renewal 链在案，pass/payload 豁免行续期=本编辑 hash 中性）；实质抽检全 pass（closure 工具实跑 912/912 closed src456 全量 xdef 校验 extends230→228+4super/碎片220/delta src5/unresolved0 + build456/456 同 sha 配对背书；投影面计数 q15/m62/ts2/sub0/internal1/loader2/auth66/gen224/post225/bo4/sm2 与冻结表逐位；default-extends 资源缺省 ignore face model.mbt L207-218 守卫 fail-closed；reject 向量 wbtest 七测试全在——required-missing/DuplicateName action.q.arg/BadAttrType/BadRoot/x:schema 面/unresolved extends/39-case 跨类同名接受规则；投影 only 边界 git 实证 modules/nop-biz 零触碰+suite 零触碰）；回执面 pass（8 pass 行语法/落位、复审回执 #reverify-nmod4-reverifier-1-9bdcd243 含 native 端口 flake 披露、Draft pair e940d68f canonical、Executor 行、Independence 五方、log WI4 节、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(243 tasks)/scoped fmt/age-docs 三检/closure 守卫 8/8 exit 0、nop-biz-model js 2225/2225（含 +7）。roadmap WI4 勾选 post-commit（payload 外）。 payload=c4cded391ba0d0cedd68743f0ab77a381c6d9253c4f04322571e666c56501250 ownership=whole-files



## Deferred But Adjudicated

（BizModel 运行时 → service-runtime WI2；GraphQL 生成 → api WI1；codegen 执行与处置表 generate 半边 → WI5；auth 强制语义 → service-runtime WI4）
