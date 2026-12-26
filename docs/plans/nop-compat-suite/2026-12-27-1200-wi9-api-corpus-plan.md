---
status: active
mission: nop-compat-suite
work-item: M3-WI9
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, nop-record-verify, age-docs, plan-check]
---

# 2026-12-27-1200-wi9-api-corpus-plan API 面语料与 driver 契约（http/graphql/rpc）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M3-WI9；Owner: `docs/architecture/nop-compat-suite.md` §3.1（目录/surface）、§4（信封格式）、§5（校验模型）、§7（状态词汇）；record 通道 = WI4 已固化的 dev/H2 boot + recorder http 驱动
> Related: WI8（recorder 修复收口，M2 完成）；WI13（MoonBit adapter 接入消费本批语料）；WI10/WI11/WI12（同里程碑平行面）

## Current Baseline

- recorder record/verify 双模式 + http 驱动已交付（WI4/WI8），但**尚无登录/绑定机制**（driver-http bearer 取 case.json 静态值；core/record/verify 零 bindings 实现；无字段排除算子）——认证面（`/r/*`、`/p/*`、`/graphql*`、`/jsonrpc`、`/px/*` 均需认证，nop-auth.md L113）的正常路径 record 通道缺失，本 WI 显式补齐（见 Goals）。
- 认证事实：唯一匿名数据端点 `/r/LoginApi__login`；login 签发 per-boot JWT（含 exp，不可冻结）；`%dev` H2 每 boot 种子一致（默认用户 nop/123 + 字典），无样例业务数据；`/px/` 为分布式代理需注册远端服务——单服务 boot 下正常形态大概率不可达（`not-run(host-unavailable)` 口径已有）。
- Nop 参考环境：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` HEAD `7154bbd9516ac4a4732376c69363006d8057e3b1`；dev/H2 boot `nop-entropy-e2e/scripts/e2e-server.sh auth start` → nop-auth-app @8080（graphql 端点可达，匿名 401 信封已知）；e2e `_shared.ts` 有 RPC login 助手（凭证 nop/123 + accessToken JWT）。`/r/`（REST 读）、`/p/`（GraphQL 转发 REST 形态）端点存在性待执行者实测确认（owner §3.1 引用 Nop 文档口径）。

## Goals

- **recorder 登录/绑定能力（F1 裁决：选项 a，显式在范围内）**：record/verify 前置执行 `/r/LoginApi__login`（凭证 nop/123，%dev 固定）取 accessToken，运行时注入后续请求 `Authorization: Bearer`（**不做文件模板化**：case.json 保持静态，token 只存在于运行时与 record-meta）；case.json 增可选 `profile.login` 声明（case-1 schema 兼容扩展，schemaVersion 不变 + schema 文档更新注记）。
- **字段排除机制（F2 裁决）**：case.json 增可选 `profile.excludePointers`（JSON Pointer 数组）——比较前双侧剔除（owner §5「契约声明可忽略路径 + 记录理由」的显式实现；预期不稳定字段：accessToken/exp、会话行 ID/时间戳、duration 类）。同步落：case-1.json schema 文档更新、validate-suite 校验、recorder compare 实现、MoonBit runner compare（小改，WI3 包内）；排除理由记 checks/ 或 case.json 注释字段。
- **drivers 契约三份**（WI2 冻结的 §a–§d 格式）：`drivers/http/<feature>.md`（REST /r/、/p/ 的 action 词汇 `http.request`、请求/响应信封、认证面）、`drivers/graphql/<feature>.md`（扩充 WI4 的 Query 契约为通用 mutation/variables/error envelope 面）、`drivers/rpc/<feature>.md`（`/px/`、`/jsonrpc` 的 rpc.request 信封与错误语义）。
- **http 语料 ≥6 case**：覆盖正常（读成功 + 内容响应）、边界（分页/过滤参数形态）、拒绝（未认证 401 / 不存在 404 / 非法参数 400）各面；每 case input 请求信封 + expected 响应信封（确定性字段断言钉住，时间戳/jitter 字段用断言排除而非整包比对——按 owner §5 优先级）。
- **graphql 语料 ≥4 case**：schema introspection 变体、selection/variables 正常查询、错误 envelope（非法 query / 越权）、（可选） mutation 拒绝面。
- **rpc 语料 ≥4 case**：/px/ 与 /jsonrpc 各至少 1 正常 + 1 错误形态（方法不存在/参数错），实际可达面以执行者对固定 Nop 的实测为准（不可达的形态记 `not-run(host-unavailable)` 落报告，不算通过）。
- 全部 expected 经 record → 语义审核（确定性字段审查：无 JWT/时间戳/随机 ID 泄漏；不稳定字段以断言+字段排除口径处理并在 checks/ 说明）→ 落 active + suite.json 清单/摘要更新 + suiteVersion bump（0.1.1→0.2.0：新增多面语料按 §7 记差异）。
- recorder verify 对全部新 case pass（dev/H2 boot 通道；登录绑定 + 排除口径生效）；MoonBit adapter 对新增 case 维持 not-run(missing-capability) 测试口径（runner 测试固化新增清单）。
- 操作全只读 Nop 仓；boot/清理沿 WI4 记录。

## Non-Goals

- MoonBit http/graphql/rpc 能力实现（后续 roadmap）；storage/format/protocol/dsl/config 语料（WI10/WI11/WI12）；CI 接入（WI13）；内置模型全量清单（WI14）。

## Task Route

- Type: `implementation + cross-repo read-only record`（drivers 契约 + 语料 case + suite 版本化）
- Owner Docs: `docs/architecture/nop-compat-suite.md` §3–§7；跨仓只读纪律 nop-git

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `nop-record-verify` | `node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --report /tmp/nop-baseline-report.json`（boot dev/H2 沿 WI4） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1200-wi9-api-corpus-plan.md` |

## Phase 1 — drivers 契约三份 + 端点实测

Targets: `nop-compat/suite/drivers/{http,graphql,rpc}/`, 本计划

- [x] 显式 boot 步（dev/H2，命令/commit/port 记录）+ 端点实测（匿名/认证、/r/、/p/、/graphql、rpc 形态可达性；/px/ 正常形态按 not-run(host-unavailable) 预期登记）。（`e2e-server.sh auth start` @8080，Nop `7154bbd9516a`；login 契约实测为 `{principalId, principalSecret, loginType:1}`；/r/、/p/、/graphql、/jsonrpc 认证可达，/px/ 404 → host-unavailable；详见 Execution 与 docs/logs/2026/12-27.md）
- [x] Add: recorder 登录/绑定能力 + `profile.excludePointers` 比较机制（schema 文档 + validate-suite + recorder + MoonBit runner 四面同步）+ 自测。（core.mjs loginProfileOf/loginToken + driver-http 运行时注入；compare.mjs/moon compare.mbt 双侧剔除；schema/validate-suite/runner case_model 四面同步；自测 43/43 + runner 4 新测试绿）
- [x] Add: 三份 drivers 契约（§a–§d）落位。（drivers/http/REST.md、drivers/rpc/jsonrpc.md、drivers/rpc/px.md 落位；drivers/graphql/Query.md 扩充；每节附实测样例）
- [x] Proof: 契约与实测行为一致；不可达面如实登记；登录/排除机制自测绿。

Exit Criteria:

- [x] 三契约落位且每节引用实测证据（请求/响应样例）。

## Phase 2 — 语料 record/审核/落位 + 版本化

Targets: `nop-compat/suite/cases/{http,graphql,rpc}/...`, `nop-compat/suite/suite.json`, `docs/logs/2026/12-27.md`, 本计划

- [x] 显式 boot 步（沿 Phase 1 记录）。
- [x] 显式 boot 步（沿 Phase 1 记录）。
- [x] record（≥14 case：http≥6/graphql≥4/rpc≥4；认证 case 经登录绑定通道，排除口径记录）→ 确定性语义审核 → expected 落位 + 断言；suite.json 清单/摘要/version 0.2.0。（实际：http 8 / graphql 4 / rpc 5 = 17 新 case，登录绑定 + excludePointers 口径落 checks/README；suiteVersion 0.2.0、digest `cad010e9…`；/px/ 不可达 → rpc 以 /jsonrpc 第 5 case 补足）
- [x] Proof: boot dev/H2 → `nop-record-verify` 全部 case pass；validate-suite corpus/清单/摘要 exit 0；MoonBit not-run 测试清单固化；四门禁 + age-docs exit 0；计划回执；日志一节。（verify 19/19 pass exit 0；not-run 测试固化 19 ID 清单；见 Verification）

Exit Criteria:

- [x] 全部新 case Nop verify pass；`plan-check` exit 0；全树门禁不回退。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi9cs-1-1 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- pass moon-check-all exec-wi9cs-1-2 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- pass moon-fmt exec-wi9cs-1-3 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- pass moon-test-all exec-wi9cs-1-4 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- pass validate-suite exec-wi9cs-1-5 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- pass recorder-selftest exec-wi9cs-1-6 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- pass nop-record-verify exec-wi9cs-1-7 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- pass age-docs exec-wi9cs-1-8 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- pass plan-check exec-wi9cs-1-9 exit=0 payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173
- payload ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173 base=322c8eb1aaa5f8d02d93f922d4eb15f950f33149 paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1200-wi9-api-corpus-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/compare.mjs","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/driver-http.mjs","nop-compat/recorder/nop/record.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/runner/case_model.mbt","nop-compat/runner/compare.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/suite/cases/README.md","nop-compat/suite/cases/graphql/Query/find-page-selection/case.json","nop-compat/suite/cases/graphql/Query/find-page-selection/checks/README.md","nop-compat/suite/cases/graphql/Query/find-page-selection/expected/response.json","nop-compat/suite/cases/graphql/Query/find-page-selection/input/request.json","nop-compat/suite/cases/graphql/Query/introspection-authed/case.json","nop-compat/suite/cases/graphql/Query/introspection-authed/checks/README.md","nop-compat/suite/cases/graphql/Query/introspection-authed/expected/response.json","nop-compat/suite/cases/graphql/Query/introspection-authed/input/request.json","nop-compat/suite/cases/graphql/Query/undefined-field-arg-error/case.json","nop-compat/suite/cases/graphql/Query/undefined-field-arg-error/expected/response.json","nop-compat/suite/cases/graphql/Query/undefined-field-arg-error/input/request.json","nop-compat/suite/cases/graphql/Query/undefined-field-error/case.json","nop-compat/suite/cases/graphql/Query/undefined-field-error/expected/response.json","nop-compat/suite/cases/graphql/Query/undefined-field-error/input/request.json","nop-compat/suite/cases/http/REST/find-page-anonymous-401/case.json","nop-compat/suite/cases/http/REST/find-page-anonymous-401/expected/response.json","nop-compat/suite/cases/http/REST/find-page-anonymous-401/input/request.json","nop-compat/suite/cases/http/REST/find-page-bad-param-type/case.json","nop-compat/suite/cases/http/REST/find-page-bad-param-type/checks/README.md","nop-compat/suite/cases/http/REST/find-page-bad-param-type/expected/response.json","nop-compat/suite/cases/http/REST/find-page-bad-param-type/input/request.json","nop-compat/suite/cases/http/REST/find-page-default/case.json","nop-compat/suite/cases/http/REST/find-page-default/checks/README.md","nop-compat/suite/cases/http/REST/find-page-default/expected/response.json","nop-compat/suite/cases/http/REST/find-page-default/input/request.json","nop-compat/suite/cases/http/REST/find-page-limit-1/case.json","nop-compat/suite/cases/http/REST/find-page-limit-1/checks/README.md","nop-compat/suite/cases/http/REST/find-page-limit-1/expected/response.json","nop-compat/suite/cases/http/REST/find-page-limit-1/input/request.json","nop-compat/suite/cases/http/REST/find-page-p-face/case.json","nop-compat/suite/cases/http/REST/find-page-p-face/checks/README.md","nop-compat/suite/cases/http/REST/find-page-p-face/expected/response.json","nop-compat/suite/cases/http/REST/find-page-p-face/input/request.json","nop-compat/suite/cases/http/REST/find-page-post-filter/case.json","nop-compat/suite/cases/http/REST/find-page-post-filter/checks/README.md","nop-compat/suite/cases/http/REST/find-page-post-filter/expected/response.json","nop-compat/suite/cases/http/REST/find-page-post-filter/input/request.json","nop-compat/suite/cases/http/REST/get-unknown-id/case.json","nop-compat/suite/cases/http/REST/get-unknown-id/checks/README.md","nop-compat/suite/cases/http/REST/get-unknown-id/expected/response.json","nop-compat/suite/cases/http/REST/get-unknown-id/input/request.json","nop-compat/suite/cases/http/REST/unknown-biz-obj/case.json","nop-compat/suite/cases/http/REST/unknown-biz-obj/checks/README.md","nop-compat/suite/cases/http/REST/unknown-biz-obj/expected/response.json","nop-compat/suite/cases/http/REST/unknown-biz-obj/input/request.json","nop-compat/suite/cases/rpc/jsonrpc/anonymous-401/case.json","nop-compat/suite/cases/rpc/jsonrpc/anonymous-401/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/anonymous-401/input/request.json","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/case.json","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/checks/README.md","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/input/request.json","nop-compat/suite/cases/rpc/jsonrpc/find-page/case.json","nop-compat/suite/cases/rpc/jsonrpc/find-page/checks/README.md","nop-compat/suite/cases/rpc/jsonrpc/find-page/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/find-page/input/request.json","nop-compat/suite/cases/rpc/jsonrpc/unknown-id-error/case.json","nop-compat/suite/cases/rpc/jsonrpc/unknown-id-error/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/unknown-id-error/checks/README.md","nop-compat/suite/cases/rpc/jsonrpc/unknown-id-error/input/request.json","nop-compat/suite/cases/rpc/jsonrpc/unknown-method/case.json","nop-compat/suite/cases/rpc/jsonrpc/unknown-method/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/unknown-method/input/request.json","nop-compat/suite/drivers/graphql/Query.md","nop-compat/suite/drivers/http/REST.md","nop-compat/suite/drivers/rpc/jsonrpc.md","nop-compat/suite/drivers/rpc/px.md","nop-compat/suite/schema/case-1.json","nop-compat/suite/suite.json","nop-compat/tools/embed-suite.test.mjs","nop-compat/tools/validate-suite.mjs","nop-compat/tools/validate-suite.test.mjs"]

（计数明细：moon test --target all wasm 547/547、js 510/510、wasm-gc 504+4 unsupported、native 550+2 unsupported；validate-suite corpus 19 case + digest ok、validate-suite.test 18/18、embed-suite.test 7/7；recorder-selftest 43/43；nop-record-verify pass=19 fail=0 not-run=0 error=0，dev/H2 @8080，Nop 7154bbd9516a，报告 /tmp/nop-baseline-report.json；age-docs references/timeliness/garbled 三检查 exit 0。）

## Independence Record

- Plan author: lead · Plan review: wi9cs-plan-reviewer · Executor: wi9cs-executor · Closure audit: wi9cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1200-wi9-api-corpus-plan-1-9c44e81d to wi9cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1200-wi9-api-corpus-plan-1-9c44e81d
  （3 项必需修正后通过：①F1 blocking——认证面 record 通道缺失显式化：/r/*/p/*/graphql/jsonrpc/px 全需认证、login 签发 per-boot JWT 不可冻结、recorder 零 bindings——裁决选项 a：recorder 运行时登录绑定（登录→token 注入运行时，case.json 静态不模板化）+ 可选 profile.login schema 兼容扩展；②F2——字段排除机制落实为 case.json 可选 profile.excludePointers（owner §5「契约声明可忽略路径+理由」显式实现），四面同步（schema 文档/validate-suite/recorder/MoonBit runner 小改）；③F3——boot 提升为 Phase 1/2 显式清单项（沿 WI4 先例）。评审者只读探针证实：五类端点真实（GraphQLWebService 统一入口）、/px/ 正常形态需远端服务（not-run(host-unavailable) 口径）、%dev H2 种子一致、login 签发 JWT。版本 bump 0.2.0 minor 合 §7；MoonBit not-run 口径合规；keys/阶段/Non-Goals/独立性合规。）

## Execution

- Executor: wi9cs-executor
- 2026-12-27（wi9cs-executor，冷启动，独立执行）：Phase 1——boot dev/H2（`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-entropy-e2e/scripts/e2e-server.sh auth start`，nop-auth-app @8080，Nop HEAD `7154bbd9516a`，只读）后 curl 探测端点面：登录契约为 `{principalId:"nop", principalSecret:"123", loginType:1}`（缺 loginType → 500 `nop.err.auth.invalid-login-request`，回 `data.accessToken` per-boot JWT）；匿名 `/r/*`、`/p/*`、`/jsonrpc`、`/graphql` 均 401 Nop 信封；认证后 /r/（`data` 包裹）、/p/（平铺）、/graphql（200 + errors/extensions 稳定信封、`__schema` 正常、`__typename` 不支持）、`POST /jsonrpc`（200、数字 id 回显字符串、业务错误结构化 `error.errorCode`、未知方法 500 空 body、GET 405）可达；`GET /px/*` 404 text/html（单服务 boot 无分布式代理）→ `/px/` 正常形态 `not-run(host-unavailable)` 记报告不落 case。实现 F1/F2：core.mjs `loginProfileOf`/`loginToken`（默认 endpoint/字段/tokenPointer，凭证 nop/123 + loginType 1 固定于代码）、recordCase/verifyCase 每 case 登录一次且无 profile.login 即清除 context.authToken（共享 context 隔离，实测防串号）、driver-http 运行时注入 bearer（信封显式头优先）；`excludeJsonPointer(s)`（compare.mjs）与 `exclude_json_pointer`/`json_normalized_excluding`（compare.mbt）双侧剔除 sync，record 模式候选写出前即剔除；schema case-1.json `profile` 定义 + validate-suite 校验 + runner case_model profile 解析（白名单/指针合法/非空）四面同步。三契约落位（http/REST、rpc/jsonrpc、rpc/px + graphql/Query 扩充），每节附实测请求/响应样例。Phase 2——record 17 case（http 8 / graphql 4 / rpc 5）经 staging 语义审核（无 token/JWT/时间戳泄漏；`createTime`/`updateTime` = boot 时钟 → excludePointers 剔除 + checks/README 记理由）后落 active；graphql find-page-selection 的 `/body/errors` 用 `absent` 断言（缺失≠null）；suiteVersion 0.2.0、digest 重算 `cad010e9713e633e9c98e0c5000e07a2ae8d966fa6f2bdb20902fe4d27ab8aed`；runner not-run 测试固化 19 ID 全量清单（suite_version "0.2.0" + 该 digest）。偏差记录：①登录字段名/loginType 必带与 plan 草案 `user/password` 不同（Nop LoginRequest.java + e2e _shared.ts + live 三重实证后按实证落）；②/px/ 不可达 → rpc 以 /jsonrpc 第 5 case 补足 ≥4（正常+limit+错误双面+401）；③「404 missing op」面实测为 HTTP 500 + `nop.err.biz.unknown-biz-obj-name`（Nop 不在 HTTP 层映射 404），case/契约按实测口径；④jsonrpc 未知方法为传输层 500 空 body 而非 JSON-RPC error 信封，如实冻结。server 验证后保持 boot 态由维护者处置（脚本 stop 可关）；全程未写 Nop 仓。
## Closure

- dispatch audit #audit-20261227-2026-12-27-1200-wi9-api-corpus-plan-1-4ea2b0a1 to wi9cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1200-wi9-api-corpus-plan-1-4ea2b0a1: 2026-12-27 closure audit PASS by wi9cs-closure-auditor（冷启动独立，异于 wi9cs-executor/wi9cs-plan-reviewer；HEAD 322c8eb，85 路径）。首审 FAIL P1 一项（payload 行 paths= 84 项漏 `unknown-id-error/checks/README.md`——哈希本身诚实，仅清单欠含；已修正并复验 snapshot 哈希不变）后复核通过。独立复核：digest 独立重算 cad010e9713e633e9c98e0c5000e07a2ae8d966fa6f2bdb20902fe4d27ab8aed 与 suite.json v0.2.0 + /tmp 基线报告（pass=19）一致；17 新 case（http 8/graphql 4/rpc 5）+ 排除理由 checks/README 在案；profile.login 运行时注入（token 零入语料——grep 干净）；excludePointers 两实现语义逐形态一致（compare.mjs vs compare.mbt；全文档指针 "" JS undefined vs MBT null 的未用分歧为 P3 观察）；drivers 四份 §a–§d；MoonBit not-run 测试冻结 19 ID 清单（runner -p 61/61）；deviations 四项（login 契约实测纠偏、/px/ 不可达→not-run 探针、unknown-biz-obj=500 真实行为冻结、jsonrpc unknown-method=500 空体）与单一 oracle 教义一致且已记录。门禁独立重跑全 exit 0：moon check ×2 / fmt / moon test --target all（wasm 547 / js 510 / wasm-gc 504+4 / native 550+2）/ validate-suite + 18/18 + 7/7 / recorder-selftest 43/43 / runner -p 61/61 / age-docs trio / receipt-guard / plan-status --check。live verify 复跑跳过（未 boot；以 /tmp 报告 pass=19 + recorder 自测替代，注记）。payload=ce90d8dd25c6e1ca8c39765063ae8fb717f8bc8850baeb7b86088623d1ac0173 base=322c8eb1aaa5f8d02d93f922d4eb15f950f33149 ownership=whole-files（85 路径与 git status -uall 全等，P1 修正后复核）

（审计 provenance：auditor wi9cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi9cs-executor、wi9cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（MoonBit http/graphql/rpc 能力 → 后续 roadmap（届时 adapter 从 not-run 转 verify）；rpc 不可达形态的 not-run 落报告不落 case（case 须完整可验证）；dsl/config/storage/format/protocol 语料 → WI10-WI12）
