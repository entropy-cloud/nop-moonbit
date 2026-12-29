---
status: active
mission: nop-api-compat
work-item: WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-a100-wi2-api-graphql-request-compat-plan GraphQL 请求解析/校验/执行语义兼容

> Source: `docs/roadmaps/nop-api-compat-roadmap.md` WI2；Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`（de-facto 语义 Owner——roadmap 声明的 network-and-protocols.md 实测零 GraphQL 面，hygiene 偏差登记，见 Closed Adjudication F1）
> Related: deps WI1 ✓ + orm WI3 ✓ + WI7 ✓；Deliverable：请求解析/校验/执行语义兼容 + driver 证据扩展（graphql:Query 8 case → 增量 case 由 suite 侧承载=WI4 载体，本仓 suite 零触碰）。评审须对账已交付 nop-graphql-exec（7 块，querydoc 现状=variable/alias 显式拒——本 WI 翻转为支持）与 nop-graphql-schema/src/schema（WI1 introspection 面 wire-not-rebuild）并锚上游实名文件（评审证据包已钉定，见下）。

## Current Baseline

- moon.work 64 members；api WI1 ✓（schema 构建五 faces+nop-graphql-schema/src/schema 14 向量）；first-batch WI16 ✓（nop-graphql-exec querydoc parser fragment/variable/alias 显式拒 7 块——本 WI 翻转）；service-runtime WI2 ✓（bizsem faces wire）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验；行号已按 pin 逐文件复核——评审修正 parser 两处漂移：alias :748-757（tryMatch ':' :752/setAlias :757）、inline fragment 显式拒 :728-736（on 判定 :732/throw :735））——评审证据包逐文件实名锚：GraphQLEngine.java:264-297 parseOperationFromText（单 operation doc 强制 ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE）/initDocument depth cap/L455 unknown operation；GraphQLDocumentParser.java:748-757 alias/:264-281+:92-95 named fragment/:728-736 inline fragment 显式拒 ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT；GraphQLRequestBean.java:22-24 operationName/query/variables；GraphQLDocument.java:81-101 getOperation 首个 only（:81）+getFragment（:89）；GraphQLSelectionResolver.java:69-84 UNKNOWN_FRAGMENT/VAR/DIRECTIVE/OPERATION+:119-147 doc 级变量并集+cycle 注释+depth（UNKNOWN_FRAGMENT throw :320/UNKNOWN_VAR throw :522）；GraphQLArgumentValidator.java:29-110 非空缺失 FIELD_NULL_ARG/mandatory-empty FIELD_EMPTY_ARG/castValue+SimpleSchemaValidator coercion；GraphQLExecutor.java:385-440 mutation 串行链（:387 serial 判定/:434-438 thenCompose 链——可观察序=顶层 mutation 字段完成序）；GraphQLConstants.java:132-133 include/skip+:80 Exclude+SelectionBeanBuilder.java:121-134 消费；GraphQLResponseBean.java:38 extensions/:58 nop-status+ApiConstants.java:289 nop-status 键+GraphQLErrorBean.java:23 locations。

## Goals

- 增量落位（评审对账后定 DELTA——nop-graphql-exec 既有 7 块零删除，querydoc 拒绝面翻转为 additive 支持+头注更新；nop-graphql-schema/src/schema wire-not-rebuild）：
  - 请求信封解析：query/variables/operationName bean 面；单 op doc 强制（上游 engine 语义）+operationName 未知→ERR_GRAPHQL_UNKNOWN_OPERATION。**Parity stance（评审裁定）**：钉上游语义而非 GraphQL 规范——本仓兼容目标是上游 Nop 外部行为：doc 内多 operation 与 spec 的 operationName 选择模式不兼容，按上游单-op 强制+UNKNOWN_OPERATION 钉死；spec-mode 选择器不实现、不设 defer 载体（若未来需要，另立 carrier，不在本 WI 残留）。
  - querydoc 扩展：variables/变量定义（defaults）/aliases 支持化（翻转现状显式拒）+named fragments+fragment/variable doc 级校验（UNKNOWN_FRAGMENT/VAR/DIRECTIVE/OPERATION）+cycle 防护/深度≤maxDepth。
  - inline fragment 维持显式拒（上游同）。
  - 指令面：@skip/@include/@Exclude 消费投影（SelectionBeanBuilder 语义）。
  - 执行面：mutation 顶层串行链可观察序（serial 判定+thenCompose 链形）；参数 coercion/校验（非空缺失/mandatory-empty/dotted 错误路径）。
  - 响应信封：data/errors/extensions（nop-status/nop-error-code）/locations/非空传播。
  - 证据：契约测试向量（8 case json-pointer 形+扩展向量；suite 零触碰——case 增量=WI4 载体登记）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- auth/tenant/tx 副作用+subscription（api WI3）；ORM selection/filter/order/pagination/dict _label 深层 faces（WI3/WI7 已交付面之上由 driver 形承载，深度注册 defer 载体）；真实网络（宿主）。

## Task Route

- Type: `implementation`（GraphQL 请求语义契约扩展）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-graphql-exec && moon test --target all` |
| `moon-info` | `cd modules/nop-graphql-exec && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-api-compat/2026-12-29-a100-wi2-api-graphql-request-compat-plan.md` |

## Phase 1 — 请求语义契约 + 证据 + 全树验证

Targets: `modules/nop-graphql-exec/**`, owner doc 状态同步, 本计划

- [x] Add: 请求信封/querydoc 扩展/指令/串行链/参数校验/响应信封投影 + 证据测试族 + README/INV 更新。
- [x] Add: 请求信封/querydoc 扩展/指令/串行链/参数校验/响应信封投影 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs 2372,2315,2317,2377` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 请求语义契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-napi2-1-1 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass moon-check-all exec-napi2-1-2 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass moon-fmt exec-napi2-1-3 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass moon-test-all exec-napi2-1-4 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass moon-test-member exec-napi2-1-5 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass moon-info exec-napi2-1-6 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass age-docs exec-napi2-1-7 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass plan-check exec-napi2-1-8 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass check-plan-receipt-format exec-napi2-1-9 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass check-test-counts exec-napi2-1-10 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135
- pass check-log-order exec-napi2-1-11 exit=0 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135

RAW 尾行（`moon test --target all`，对基线 2354/2315=2311+4/2317/2359=2357+2 +18 = 本执行者 18 契约向量块，零回退零失败；+18 仅落 wasm/native——本 module supported_targets=native+wasm，wasm-gc/js Total 不含本 module 块）：wasm `Total tests: 2372, passed: 2372, failed: 0.` · wasm-gc `Total tests: 2315, passed: 2311, failed: 0, unsupported: 4.` · js `Total tests: 2317, passed: 2317, failed: 0.` · native `Total tests: 2377, passed: 2375, failed: 0, unsupported: 2.`

- payload 2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135 base=c6a2cffcf41f57d31ff32b8edf9bbfc18faaa26c paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/service-framework.md","docs/plans/nop-api-compat/2026-12-29-a100-wi2-api-graphql-request-compat-plan.md","modules/nop-graphql-exec/README.mbt.md","modules/nop-graphql-exec/moon.mod","modules/nop-graphql-exec/src/doclex.mbt","modules/nop-graphql-exec/src/errors.mbt","modules/nop-graphql-exec/src/exec.mbt","modules/nop-graphql-exec/src/gql_exec_wbtest.mbt","modules/nop-graphql-exec/src/moon.pkg","modules/nop-graphql-exec/src/pointer.mbt","modules/nop-graphql-exec/src/querydoc.mbt","modules/nop-graphql-exec/src/request.mbt","modules/nop-graphql-exec/src/request_compat_wbtest.mbt","modules/nop-graphql-exec/src/validate.mbt"]

## Independence Record

- Plan author: lead · Plan review: napi2-plan-reviewer · Executor: napi2-executor · 复审: napi2-reverifier · Closure audit: napi2-closure-auditor（互异、冷启动；与 napi1/nmod5/nmod4/nmod3/nmod2/nmod1/neng6/neng5/neng4/norm7/norm6/norm5/nsr2/nsr1/ndb4/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

### Review 1 — 2026-12-29 · napi2-plan-reviewer（与 author lead 互异，冷启动）

- dispatch review #review-napi2r1-2026-12-29-a100-wi2-api-graphql-request-compat-plan-1-a3f91c04 to napi2-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-napi2r1-2026-12-29-a100-wi2-api-graphql-request-compat-plan-1-a3f91c04

裁定与修正明细（续行，receipt 正文）：

**Verdict: PASS（评审就地修正后可执行；见修正清单与两项裁定）**

1. **Cite table 复核**（对照 pin `5b0e96ca` 逐文件 `git show` 实测行号）：29 处锚中 27 处与 pin 精确一致；2 处漂移系初探以 HEAD（`b735923c`）行号误写——`GraphQLDocumentParser.java` alias `:751-759`→**`:748-757`**、inline fragment 显式拒 `:731-741`→**`:728-736`**，已在 Current Baseline 就地修正；同时补强 SelectionResolver 落地点（UNKNOWN_FRAGMENT throw :320 / UNKNOWN_VAR throw :522）与 GraphQLDocument getFragment（:89）。其余（GraphQLEngine :264/:277/:455、Executor :385/:387/:434-438、Constants :80/:132-133、SelectionBeanBuilder :121-134、ApiConstants :289、ResponseBean :38/:58、ErrorBean :23、RequestBean :22-24、SelectionResolver :69-84/:119-147）pin 下逐行核对通过。
2. **Parity stance 裁定**：钉上游语义（单-op doc 强制+operationName 未知→ERR_GRAPHQL_UNKNOWN_OPERATION），不实现 spec 的多 operation 选择器、不设 defer 载体。理由：nop-compat 的外部契约面是上游 Nop 行为；已写入 Goals 请求信封条目。
3. **Scope/bounds 裁定**：8 语义族收于单 WI 上限内成立——第 1-7 族（信封/querydoc 扩展/inline 拒维持/指令/串行链+coercion/响应信封/证据向量）为本仓纯计算面，边界清晰；ORM selection/filter/order/pagination/dict `_label` 深层 faces 与 suite case 增量已分别以 driver 形+WI4 载体 defer，不撑破单工作项。WI3 边界（auth/tenant/tx 副作用+subscription）划线正确。
4. **Placeholder 修正**：Phase 1 Proof 的 `check-test-counts.mjs <新基线>` 具体化为四后端逗号序实参+填写规则（工具 ISS-0044 形，`wasm,wasm-gc,js,native` 序，比对 Total 含 unsupported）。`moon-test-member`/`moon-info` 键已具名指向 `modules/nop-graphql-exec`（实模块，无需再改）；Verification 节留白属执行者填写位，非占位缺陷。
5. **Independence 五方核验**：author=lead / review=napi2-plan-reviewer / executor=napi2-executor / 复审=napi2-reverifier / closure audit=napi2-closure-auditor——五名互异且与既有 napi1/nmod5/nmod4/nmod3/nmod2/nmod1/neng6..neng1/norm7..norm1/nsr2/nsr1/ndb4..ndb1/ndsl5..ndsl1/npar3..npar1 全部不重名；符合互异冷启动要求。
6. **范围外确认**：F1 owner 偏差已在 Source/Related 行登记（de-facto owner=service-framework.md）；F3 querydoc 翻转+头注更新已在 Goals 首条与 Non-Goals 侧写明，零删除既有 7 块约束成立。

## Execution

- Executor: napi2-executor

2026-12-29（napi2-executor，冷启动执行）：

- **落位**（评审闭裁决逐字执行：扩展 `modules/nop-graphql-exec`、`nop-graphql-schema/src/schema` wire-not-rebuild 零触碰、既有 7 块零删除、querydoc 拒绝面翻转 additively + 头注 explicit change note）：新 4 文件 `src/doclex.mbt`（请求文档 lexer：schema lexer 超集 `$var/@/.../!`；负数/块字符串维持拒绝）+ `src/errors.mbt`（错误码常量面 10 码 + nop-status/nop-error-code 键，cite 表逐锚）+ `src/request.mbt`（`GqlRequest` bean 面 + `parse_request` 单-op 强制→operationName 对账→validate_with_vars 管线 + `line_col` locations 投影）+ `src/pointer.mbt`（RFC 6901 子集 `value_pointer`）；扩展 3 文件 `src/querydoc.mbt`（F3 翻转：变量定义 defaults/别名/操作名/命名 fragment 展开——spread 指令 AND 组合、cycle 防护、链深/嵌套深≤7=CFG_GRAPHQL_QUERY_MAX_DEPTH 缺省、UNKNOWN_FRAGMENT/UNKNOWN_VAR/UNKNOWN_DIRECTIVE doc 级校验；inline fragment :728-736 同路径维持显式拒）+ `src/validate.mbt`（`validate_with_vars` 变量求值三段序、`@skip/@include/@Exclude` SelectionBeanBuilder :121-134 消费投影（`if` 缺省 true）、FIELD_NULL_ARG/FIELD_EMPTY_ARG 参数强制、ValError 增 code/pos、VField 增 alias_name=aliasOrName）+ `src/exec.mbt`（`Fetcher` 函数化会话边界、`eval_fields_serial` mutation 串行链完成序=文档序（:387 判定+:434-438 thenCompose 链形投影）、query 并行发起声明不变、响应信封 extensions/locations/code、`GqlResponse` 增 extensions、`GqlError` 增 code+locations）。
- **证据**：`src/request_compat_wbtest.mbt` 18 契约向量（suite graphql:Query json-pointer case-shape 同构、不发明新断言类型：信封单-op/operationName 未知、变量 defaults+override、fragment+alias、UNKNOWN_FRAGMENT/CYCLE/EXCEED_MAX_DEPTH（链深 8 拒 7 过+嵌套 8 拒）、UNKNOWN_VAR/UNKNOWN_DIRECTIVE、inline 拒、指令包含性投影（include/skip/Exclude 三投影+布尔翻转）、FIELD_NULL_ARG 三形（缺失/null/变量未提供，嵌套点分路径）、FIELD_EMPTY_ARG、locations+line_col、mutation 串行链完成序（start/done 严格交替+order=["a","b","c"]）、query 面无完成序记录、非空传播+extensions 信封、端到端 `/u/0/id`/`/u/1/name` 指针向量）；`gql_exec_wbtest.mbt` F3 翻转块（负例①-④转正例，块数 7 不变）。`moon.pkg` additive `moonbitlang/async for "wbtest"` + `moon.mod` additive 一行 async 依赖（wbtest async test 块所需）。
- **发布要件**：module README 8 文件布局/WI2 八语义族节/保真降级 5 行/测试计数 25 同步；owner doc 同步落 `docs/moonbit-guide/05-nop-platform/service-framework.md` §4（de-facto owner 状态行，F1 口径）；suite 零触碰、case 增量=parity WI4 载体登记；`moon info` 幂等（mbti gitignore 生成物，tracked 零 diff）。
- **门禁 RAW**：`moon check --deny-warn` / `--deny-warn --target all` / `moon fmt --check` exit 0；全树 `moon test --target all` exit 0——wasm **2372** / wasm-gc **2315（2311+4）** / js **2317** / native **2377（2375+2）** 对基线 2354/2315/2317/2359 零回退零失败，+18 = 本执行者 18 块（仅落 wasm/native——本 module supported_targets=native+wasm，wasm-gc/js Total 不含本 module 块）；`check-test-counts(2372,2315,2317,2377)` / 成员级四后端 / `moon info` 幂等 / age-docs 三检 / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 预期）/ `check-log-order` 全 exit 0。payload = `commit-plan --snapshot` 固定点（回执行豁免面）。Nop 侧/suite/nop-graphql-schema/其它 module 零触碰；未 commit（指令约束）。
- **偏差登记**：①fragment `on Type` 类型相容校验不做（schema 不在 parse 期，README 降级①）；②fragment cycle 上游执行期 StackOverflow（resolve 期静默）→ 本仓 parse 期响亮 `ERR_GRAPHQL_FRAGMENT_CYCLE`（增强不弱化，README 降级④）；③mandatory/empty 投影 = 非空声明/空字符串（上游 isEmptyObject 全谱归宿主 schema validator，README 降级⑤）；④operation 级指令不在子集（README 降级③）；⑤Phase 2 复审不自签——归 napi2-reverifier。


- 2026-12-29：复审 pass #reverify-napi2-reverifier-1-ea4957a2（napi2-reverifier 冷启动独立，零编辑）：八族逐项对账 pin 29 锚实测全 pass（①envelope 单 op DOC_OPERATION_SIZE_NOT_ONE querydoc:180-189+UNKNOWN_OPERATION request:57-76 对 GraphQLEngine:264-297/:455 逐行——parity stance 钉上游落实；②querydoc flip 变量 defaults 三段序/别名 parse_field:529-544+resp_key/命名 fragment 展开+UNKNOWN_FRAGMENT:676+cycle 防护:657-669+链深嵌套≤7+inline `... on Type` 仍显式拒:480-490 对上游 :728-736 同路径+头注 change note querydoc:1-15+README；③指令 include(false)→root 仅剩 d 可观察；④mutation 串行链 order=["a","b","c"]+start/done 严格交替=文档序对 :387/:434-438+query 并行声明原文在场；⑤FIELD_NULL_ARG 三形+点分路径/FIELD_EMPTY_ARG；⑥信封 extensions nop-status("500")/nop-error-code ApiConstants:289+locations 1-based+非空传播子违规经父路径冒泡；⑦schema wire 零触碰 git 0 条目+suite 零触碰；⑧DELIVERED 7→7 块首块翻转为正例其余 6 原样+genuinely-unsupported 拒绝意图保留）；supported_targets="native+wasm" 实测在 src/moon.pkg——wasm-gc/js 不含本 module 块声明成立；偏差①-⑤ sound（cycle parse 期响亮=增强非弱化）；substance 抽查全 pass；门禁复跑全 exit 0（2372/2315=2311+4/2317/2377=2375+2 逐位、info 幂等、counts/log-order）；snapshot 零漂移 payload=ea4957a2704e4c11e2fbbc60d4de17f728e3862c6b8327e1884de33fa69cb399 base=c6a2cff
## Closure
- dispatch audit #audit-napi2-closure-auditor-1-2c9e8191 to napi2-closure-auditor
- accepted #audit-napi2-closure-auditor-1-2c9e8191: 2026-12-29 WI2 GraphQL 请求解析/校验/执行语义兼容 冷启动独立收口审计 pass（napi2-closure-auditor 冷启动零编辑，五方互异，HEAD c6a2cff）：snapshot 15 声明路径逐位复现 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135 base=c6a2cff（与 coordinator 快照 bit-identical；ea4957a2 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行续期=本编辑）；实质抽检全 pass（envelope 单 op querydoc:183+UNKNOWN_OPERATION request:56-70；querydoc flip additive 头注 change note+7 块保留首块翻转为正例；fragment cycle guard querydoc:663 ERR_GRAPHQL_FRAGMENT_CYCLE；mutation 串行链 eval_fields_serial exec.mbt:229 序投影；extensions nop-status/nop-error-code exec.mbt:32,59,77；git status 恰 15 声明路径 suite/nop-graphql-schema/Nop 侧零触碰）；回执面 pass（11 pass 行语法/落位、复审回执 #reverify-napi2-reverifier-1-ea4957a2、Draft pair a3f91c04 canonical、Executor 行前导 dash、Independence 五方互异、log WI2 节、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/scoped fmt+moon info(nop-graphql-exec) exit 0、age-docs 三检/check-log-order/counts exit 0、native 2377 passed 2375 failed 0 unsupported 2 逐位合 RAW。roadmap WI2 勾选 post-commit（payload 外）。 payload=2c9e8191f7e120109c8b6de73e88f09b4a31343e1849cbc81692bb8bb9e7d135 ownership=whole-files



## Deferred But Adjudicated

（auth/tenant/tx/subscription → api WI3；ORM 深层 faces → driver 形+defer 载体；suite case 增量 → parity WI4 载体；真实网络 → 宿主）
