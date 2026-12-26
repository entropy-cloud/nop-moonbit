---
status: active
mission: nop-compat-suite
work-item: M2-WI8
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, age-docs, plan-check]
---

# 2026-12-27-1100-wi8-stage1-autofix-plan 按开放式审核报告自动修复（H-1/H-2/H-3/H-4 + P3 顺手）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M2-WI8；报告：`docs/audits/2026/2026-12-27-1000-wi7-stage1-open-audit.md`（冻结）findings H-1（P1 live defect）..H-8；F 系列（WI5）已收口
> Related: WI7（唯一 findings 来源）；M3（WI9 起，下一里程碑）；H-1 为 live defect 最高优先

## Current Baseline

- H-1（P1）：`evalAssertion` 的 http-status/array-length 分支 `Number(a.value)` 对语料读入的 `JsonNumber`（WI6 词面保留解析产物）恒 NaN → 两 active case 断言必然 failed（审计者 node 直调复现）；自测盲区=只喂 plain-object。
- H-2（P2）：driver actual 输出仍 plain `JSON.parse`→`JSON.stringify`（词面塌缩：>2^53 false-pass、1e400→null、-0→0 静默变异）；WI6 修复只覆盖 expected/corpus 侧。
- H-3（P2）：record-meta 缺 `suiteDigest` 与 input 文件 pin（path+SHA-256），staging→active 人工审核无机械防错。
- H-4（P2）：cli oracle pin 仅 git HEAD，jar 无 SHA-256。
- P3：H-5 `safeCaseDirName` ':'/'#'→'_' 非单射；H-6 `record --out` 可写 suite/ 内（digest 事后才抓）；H-7 `parseJsonLexeme` 重复键 last-wins vs validator 拒绝；H-8 mock 驱动绕过 resolveCliJar/work-root/exit-code 真实路径 + `\u` 转义/代理对边界两实现未测。
- digest 基线 628cd713…；门禁基线 wasm 543 / js 506 / wasm-gc 500+4 / native 546+2。

## Goals（本 plan 固定裁决）

- **H-1（最高优先）**：`evalAssertion` 数值型断言（http-status/array-length/error-code 的数值参数）改为**词面感知比较**——JsonNumber 取其 lexeme 与期望整数的十进制词面做精确整数比较（BigInt 或规范化十进制），plain number 仍按 Number 相等；`json-pointer-*`/`unordered-set-equals` 走既有词面精确比较；新增 corpus 读入形态的自测（直接以 parseJsonLexeme 产出的 case.json 驱动 evalAssertion，覆盖两 active case 的断言形态）。
- **H-2**：http/cli 驱动 **actual 输出捕获与请求信封两侧**都改词面保留——actual 捕获改原文文本（fetch `.text()` / CLI stdout）比较时走 parseJsonLexeme（消除 `JSON.parse`→`JSON.stringify` 往返：driver-http.mjs:80/:61、core.mjs:223）；请求信封侧 driver-http.mjs:38 的 plain JSON.parse 同步改 parseJsonLexeme（出站词面漂移同源）；bytes 通道不变。
- **H-3**：record-meta 增加 `suiteDigest`（record 时计算）与 `inputs` 数组（相对路径 + SHA-256）；verify/审核可用机械对照检测 stale 候选。
- **H-4**：cli driver record-meta 增加 `cliJar` path + SHA-256，且 **verify 侧消费该 pin**——verify 时对 record-meta 的 jar pin 与当前 resolve 结果不一致 → 该 case 报 `error`（oracle 不可信），不得静默继续。
- **P3 顺手项**：H-5 `safeCaseDirName` 改单射编码（':'→':c'类转义或 hex 编码，保留可读性，附映射说明）；H-6 `record --out` 拒绝落在 `suite/` 内（前置守卫）；H-7 `parseJsonLexeme` 重复键改为报错（对齐 validator 拒绝口径）；H-8 测试补 `\u` 转义/代理对边界用例（两实现），mock 自测改走真实 driver 模块的可测路径（resolveCliJar 纯函数面）。
- 复跑全部门禁；两 active case 的 recorder verify 语义保持 pass（H-1 修复后断言恢复可判，verified 判定不得回退）。

## Non-Goals

- 不改 MoonBit runner（其词面语义已正确）；不动 suite 语料/两 case 的 expected/assertions（除非 H-1 修复暴露既有 case 断言写法需调整——如需，按 record 语义审核流程注记并 bump 版本）；真实 CI 接入（WI13）；更多语料（M3）。

## Task Route

- Type: `fix-by-audit-report`（recorder/recorder 工具面修复 + 测试强化；live verify 复跑需 boot server，沿 WI4 dev/H2 通道）
- Owner Docs: 无 owner doc 变更（工具实现面）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `nop-record-verify` | `node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --report /tmp/nop-baseline-report.json`（需 boot server；boot 命令沿 WI4 记录 dev/H2 通道） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1100-wi8-stage1-autofix-plan.md` |

## Phase 1 — H-1/H-2 修复 + 自测强化

Targets: `nop-compat/recorder/nop/{compare.mjs, core.mjs, driver-http.mjs, driver-cli.mjs, recorder.test.mjs}`

- [x] Fix: H-1 词面感知断言求值 + corpus 形态自测；H-2 actual 文本通道词面保留。
- [x] Proof: `recorder-selftest` 全绿（新增 corpus 形态/边界用例在案）；H-1 复现探针转负（`Number(JsonNumber)` 缺陷不再可达）。

Exit Criteria:

- [x] 两 active case 断言在 corpus 形态下判定 passed（不再恒 failed）；词面精确语义不回退。

## Phase 2 — H-3/H-4/P3 顺手 + live verify 复跑

Targets: `nop-compat/recorder/nop/{record.mjs, verify.mjs, driver-cli.mjs, safeCase 编码}`, `docs/logs/2026/12-27.md`, 本计划

- [x] Fix: H-3 record-meta pins；H-4 jar SHA-256；H-5/H-6/H-7；H-8 测试补强。
- [x] Proof: boot server（dev/H2）→ `nop-record-verify` 2 case pass；validate-suite digest 628cd713… 不变；四门禁 exit 0；计划回执；日志一节。

Exit Criteria:

- [x] 全门禁 exit 0；record-meta 含三 pin；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi8cs-1-1 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- pass moon-check-all exec-wi8cs-1-2 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- pass moon-fmt exec-wi8cs-1-3 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- pass moon-test-all exec-wi8cs-1-4 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- pass recorder-selftest exec-wi8cs-1-5 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- pass validate-suite exec-wi8cs-1-6 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- pass nop-record-verify exec-wi8cs-1-7 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- pass age-docs exec-wi8cs-1-8 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- pass plan-check exec-wi8cs-1-9 exit=0 payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb
- payload 82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb base=f052e359418526a22a884c0f6c8f1c61493db2f7 paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1100-wi8-stage1-autofix-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/compare.mjs","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/recorder/nop/driver-http.mjs","nop-compat/recorder/nop/record.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/recorder/nop/verify.mjs"]

## Independence Record

- Plan author: lead · Plan review: wi8cs-plan-reviewer · Executor: wi8cs-executor · Closure audit: wi8cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1100-wi8-stage1-autofix-plan-1-94d30a5b to wi8cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1100-wi8-stage1-autofix-plan-1-94d30a5b
  （2 项必需修正后通过：①H-2 范围显式化——请求信封侧（driver-http.mjs:38/:61）与 actual 输出侧（core.mjs:223）同改词面保留（出站漂移同源）；②H-4 pin 增加 verify 侧消费——jar pin 与当前 resolve 不一致 → case 报 error 不静默。复核证实：runner 无同型缺陷（assert.mbt:268 经 int_of_lexeme 读词面——Non-Goal「不改 runner」正确）；H-2 修法与现状形状吻合；H-5/H-6/H-7 可行、H-8 partial-with-live-note 即报告处置原样；boot 前提已显式（Phase 2 + key 行）；keys/阶段/Non-Goals/独立性合规。）

## Execution

- Executor: wi8cs-executor
- Executed: 2026-12-27（冷启动独立执行）

**H-1**：`compare.mjs` 新增 `intOfLexeme`（runner `suite_model.mbt int_of_lexeme` verified-sync 移植：分数/指数仅允许全零位，零裁剪 >9 位拒——Int32 域）；`evalAssertion` http-status/array-length 经 `assertionIntValue` 取断言值：`JsonNumber`（语料读入形态）按词面整数精确比较，plain number 保留 Number 相等，非干净整数/非整数 plain 值 → `not-evaluable`（响亮）；error-code 数值参数形态 → `not-evaluable`（runner 词汇要求字符串）。修复前探针：语料形态 `{"type":"http-status","value":401}` → `evalAssertion = failed`（`Number(JsonNumber)=NaN`，array-length 同断）；修复后两形态均 `passed`（positive/negative 双向在案自测）。

**H-2**：`serializeJsonLexeme`（`JsonNumber` 发射源词面；plain 值与 `JSON.stringify(v,null,2)` 逐字节同形；非有限→null、-0→"0"，normalize 后 -0≡0 同 profile 默认）。feed 侧四处：driver-http 信封读 `parseJsonLexeme`（query/header 标量经 `scalarText`）、出站请求体 `serializeJsonLexeme` 紧凑形、响应体 `parseJsonLexeme`（`.text()` 原文先捕获）、core record/verify actual 文本 `serializeJsonLexeme(output)`；cli stdout 原文捕获与 bytes 通道不变；compare.mjs 头注 feed-site 清单已与实现对齐。

**H-3/H-4**：record-meta 增 `suiteDigest`（record 时，同冻结算法）+ `inputs [{path, sha256}]` + cli `cliJar {path, sha256}`（`driver-cli.mjs cliJarPin`）；verify 侧 `loadRecordMeta`（新增 `--staging` 选项，缺省 `STAGING_DIR_DEFAULT`）+ 纯函数 `cliJarPinMismatch`，pin 失配 → case `error`（oracle 不可信）绝不静默；pre-WI8 无 pin meta 不强制。live 分支证明：篡改 staging pin sha → verify exit 1 + `error`（recorded/current 双哈希 detail）；还原 → exit 0。

**P3**：H-5 `safeCaseDirName` 单射可逆编码 `%`→`%25`/`:`→`%3A`/`#`→`%23`（执行者裁决偏差：plan 建议的 `:c`/`:h` 保留 `:` 字面量，live 实测 Nop VFS 拒绝含 `:` 的 cli work 路径 `nop.err.core.resource.invalid-path`，cli 通道即断——百分号编码兼得单射/可逆/无 `:`；`driver-cli.mjs` work-root 改用 core 同源函数，映射说明在 core.mjs 注释与 recorder README）；H-6 `assertOutOutsideSuite` 前置守卫（任何写前 usage error）；H-7 重复键 `fail('duplicate key')`；H-8 `\u`/代理对/孤立代理项正反例（转义形==字面形、lone surrogate 逐单元保留、text-exact 原文转义不等/normalized 等价——runner 等价期望已注记）、`resolveCliJar`/`cliJarPin` 纯函数面直测。

**自测 19→35 例**；两 active case staging 候选以新 record.mjs 重录（新编码目录名、三 pin 在案；候选与 active expected 逐字节一致——语义审核通过，suite 语料零改动，digest 不变）；pre-WI8 无 pin 的旧 `_` 编码 staging 候选移除。live verify：dev/H2 boot → 探活 401 信封 → 两 case 全 pass → `stop` 干净关闭。

**验证 runId exec-wi8cs-1-1..9（实跑；`NOP_PG_LIVE_TESTS` 未设，moon 0.1.20261207）**：moon check ×2 / fmt / test --target all（wasm 543 / js 506 / wasm-gc 500+4 / native 546+2，与冻结基线逐位一致）全 exit 0；recorder-selftest 35/35；validate-suite digest `628cd713…` 不变 + 16/16 + 7/7；nop-record-verify exit 0（pass=2）；age-docs 三门 exit 0；check-plan-receipt-format exit 0；plan-status --check 本 plan exit 0。偏差两项已在上文注记（H-5 编码形态、staging 重录），无阻塞。

## Closure

- dispatch audit #audit-20261227-2026-12-27-1100-wi8-stage1-autofix-plan-1-c5ee0fb8 to wi8cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1100-wi8-stage1-autofix-plan-1-c5ee0fb8: verdict pass（wi8cs-closure-auditor 冷启动独立，异于 wi8cs-executor/wi8cs-plan-reviewer；HEAD f052e35，11 路径）。P0 0 · P1 0 · P2 1（receipt payload 后缀未录——coordinator 随本 Closure 落入，digest 豁免）· P3 2（driver-cli.mjs 注释仍述被否决的 ':c'/':h' 编码——下次触文件时顺手更正；loadRecordMeta 损坏 meta 静默 null 豁免 pin——WI9+ 加固候选）。独立复核：H-1 intOfLexeme 与 runner verified-sync、corpus 形态 http-status/array-length 通过/负例 failed、error-code 数值参 loud；H-2 四喂入侧词面保留（>2^53/1e400/-0 往返完好）；H-3/H-4 三 pin + verify 消费（mismatch→error，不静默）；H-5 %-encoding 单射/可逆/无冒号独立探针（偏离 ':c' 草图的理由——Nop VFS 拒 ':'——经 Execution 注记核证）；H-6 前置守卫、H-7 重复键 fail、H-8 \u/代理对测试在案。门禁独立重跑 exit 0：moon check ×2 / fmt / moon test --target all（wasm 543 / js 506 / wasm-gc 500+4 / native 546+2 冻结基线逐位）/ recorder-selftest 35/35 / validate-suite + 16/16 + 7/7 + digest 628cd713… 不变 / age-docs trio / receipt-format / plan-status --check。server boot 跳过（以 /tmp/nop-baseline-report.json pass=2 + 自测替代，注记）。payload=82d52e7f160d95fb0f9e6492a79b631941feaebffda8181bd279bf587980c9eb base=f052e359418526a22a884c0f6c8f1c61493db2f7 paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1100-wi8-stage1-autofix-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/compare.mjs","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/recorder/nop/driver-http.mjs","nop-compat/recorder/nop/record.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/recorder/nop/verify.mjs"] ownership=whole-files

（审计 provenance：auditor wi8cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi8cs-executor、wi8cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（H-8 的 server-boot 类真实通道面以可测纯函数+集成测试折中，残余面记 live；其余 P3 优先级低者留报告记录）
