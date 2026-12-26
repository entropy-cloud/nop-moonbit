---
status: active
mission: nop-compat-suite
work-item: M3-WI11
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, nop-record-verify, age-docs, plan-check]
---

# 2026-12-27-1400-wi11-model-config-corpus-plan 模型与配置面语料（ORM/API/BizModel 外部契约 + 配置/VFS 解析）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M3-WI11；Owner: `docs/architecture/nop-compat-suite.md` §3–§5；record 通道 = 已固化的 cli 驱动（validate）与 dev/H2 boot http 通道（WI4/WI9/WI10 先例）
> Related: WI10（dsl 语料已落）；WI12（存储/交换格式面，下一项）；MoonBit 侧对 ORM/API/BizModel 模型与 Nop 配置面无能力实现 → 本批 case 在 MoonBit adapter 全部 `not-run(missing-capability)`（cross-cutting 口径）

## Current Baseline

- suite v0.3.0（30 active case、digest 52fc2ccf…）；recorder cli/http 驱动 + 登录绑定 + excludePointers 已交付；`drivers/dsl/xdef.md` 已有（ORM 模型经 xdef 面的加载/校验可复用）。
- Nop 上游真实模型语料：`nop-auth`/`nop-entropy` 各模块 `_vfs` 内置大量 `*.orm.xml`（NopAuthUser 等）与 api/xbiz 模型；配置面 = `bootstrap.yaml`/`application.yaml`/`application-{profile}.yaml` 叠加（%dev 通道已实测）+ 环境变量/启动覆盖。
- 配置通道可行性待实测：boot 时以 `-D`/env 注入覆盖配置（Nop 仓只读——覆盖配置放 Nop 仓 gitignored `_tmp` 或工作目录，或用 quarkus 标准 env 覆盖形态），record 配置解析的可观察结果（生效端点/注入值/拒绝错误）。

## Goals

- **drivers 契约**：`drivers/dsl/orm.md`（ORM 模型 load/validate + 外部投影口径）、`drivers/dsl/api-model.md`（api/xbiz 模型校验 + REST/GraphQL 操作面投影）、`drivers/config/bootstrap.md`（配置叠加解析、覆盖优先级、非法值拒绝）。
- **模型语料 ≥4 case（按 WI10 先例带显式降级分支）**：真实上游 ORM 聚合模型（`nop-auth-dao/.../nop/auth/orm/app.orm.xml` 与 `nop-auth/model/nop-auth.orm.xml`——注意 NopAuthUser 目录只有 .xbiz，ORM 为聚合形态；不使用 _dump 构建产物）load/validate ×2——**kernel-cli pom 无 nop-orm/nop-biz 依赖，orm/api/xbiz 模型类型很可能 `unknown-model-file-type`（WI10 实测先例）**：实测不可达 → 如实登记，并以 server 面投影 case 替代/减配（如经 /graphql introspection 断言 ORM 驱动的操作面存在性，走 http 通道 + dev/H2 boot）；api/xbi z 模型同口径。模型 DSL 校验类（surface=dsl，cli 通道）与模型驱动端点行为类（surface=http，boot 通道）两类断言口径分开，drivers 契约写明各自通道。
- **配置语料 ≥4 case（config surface + config driver，F3 裁决）**：Nop 自有配置栈实测依据（SysPropertyConfigSourceLoader −D / EnvConfigSourceLoader env，优先级高于 application.yaml；`nop.graphql.schema-introspection.enabled` 默认 false、%dev true——可观察拒绝/放行）：覆盖优先级 ×2（−D/env 覆盖 application-{profile} 值 → introspection 关闭后 /graphql __schema 被拒；profile 值覆盖行为对照）、非法/边界 ×1-2（如 max-page-size 非法值行为）。**per-case boot 语义**：不同 override 值互相冲突 → verify 按「相同 override 组」分批 boot（drivers/config/bootstrap.md 定义 boot 步契约：每 override 组一条 boot 命令 + 探活 + 该组 cases 的 verify 批次），nop-record-verify 的全 pass 口径 = 各批各自 pass；recorder config 路由（record.mjs/verify.mjs 增 config surface → config driver：驱动=boot 脚本 + 探活请求，非 http 请求）按需实现并在 README 路由表更新。
- suite.json cases/清单/摘要更新 + version bump（0.3.0→0.4.0）。
- recorder verify 全 case pass（Nop 基线）；MoonBit adapter not-run(missing-capability) 清单固化。
- Nop 仓只读；不可达面如实登记不造假。

## Non-Goals

- MoonBit ORM/配置能力实现（后续 roadmap）；存储/交换/协议面（WI12）；内置 ORM 全量清单（WI14）；CI（WI13）。

## Task Route

- Type: `implementation + cross-repo read-only record`（drivers 契约 + 模型/配置语料 + 版本化）
- Owner Docs: `docs/architecture/nop-compat-suite.md` §3–§5

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `nop-record-verify` | `node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --report /tmp/nop-baseline-report.json`（boot dev/H2 沿先例） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1400-wi11-model-config-corpus-plan.md` |

## Phase 1 — 配置覆盖通道实测 + drivers 契约

Targets: `nop-compat/suite/drivers/{dsl/orm.md, dsl/api-model.md, config/bootstrap.md}`, 本计划

- [x] 显式 boot 步 ×N（base boot + 4 个 override 组 boot：sysprop-introspection-off / env-introspection-off / invalid-boolean / invalid-integer；覆盖注入形态实测：−D/env 均覆盖 application.yaml → introspection 拒绝；env 名映射 `__` 形态生效、单下划线形态不生效；非法 Boolean boot 失败、非法 Integer 运行时拒绝）→ 三份 drivers 契约落位（orm/api-model cli validate 不可达如实登记 + server 投影降级 caliber）；ORM/api 模型 cli validate 可达性实测（实测 unknown-model-file-type，WI10 先例复现；Nop HEAD 实测 fbfa9a25aa06）。
- [x] Proof: 契约与实测一致（drivers/dsl/orm.md、drivers/dsl/api-model.md、drivers/config/bootstrap.md 落位，实测证据入 §a/§b 与 docs/logs/2026/12-27.md）。

Exit Criteria:

- [x] 三契约落位；每节有实测证据。

## Phase 2 — 语料 record/审核/落位 + 版本化

Targets: `nop-compat/suite/cases/{dsl,config}/...`, `nop-compat/suite/suite.json`, `docs/logs/2026/12-27.md`, 本计划

- [x] 显式 boot 步 + record 8 case（模型投影 4 + 配置 4）→ 语义审核 → expected 落位；suite.json 清单/digest/version 0.4.0（38 case，digest `d3da39c6b338a838d00f2086c487554d20835788648f04527d5b17abd6c0a870`）。
- [x] Proof: `nop-record-verify` 38 case 全 pass exit 0（per-group 批次各自 pass 后聚合）；validate-suite corpus/清单/摘要 exit 0；MoonBit not-run 清单固化（38 id，suite_version "0.4.0"）；四门禁 + age-docs exit 0；计划回执；日志一节（docs/logs/2026/12-27.md WI11 节）。

Exit Criteria:

- [x] 全部新 case Nop verify pass（8/8；全 suite 38/38）；`plan-check` exit 0；全树门禁不回退（moon test 计数与 0.3.0 基线逐位一致：wasm 547、js 510、wasm-gc 504+4、native 550+2）。

## Verification

（runId exec-wi11cs-1-*，实跑；NOP_PG_LIVE_TESTS 未设，moon 0.1.20261207）

- pass moon-check exec-wi11cs-1-1 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass moon-check-all exec-wi11cs-1-2 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass moon-fmt exec-wi11cs-1-3 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass moon-test-all exec-wi11cs-1-4 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass validate-suite exec-wi11cs-1-5 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass recorder-selftest exec-wi11cs-1-6 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass nop-record-verify exec-wi11cs-1-7 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass age-docs exec-wi11cs-1-8 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass check-plan-receipt-format exec-wi11cs-1-9 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- pass plan-check exec-wi11cs-1-10 exit=0 payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622
- payload 4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622 base=015268139e21f9ee8ab9d857e37d8f9da075f583 paths=["docs/logs/2026/12-27.md", "docs/plans/nop-compat-suite/2026-12-27-1400-wi11-model-config-corpus-plan.md", "docs/roadmaps/nop-compat-suite-roadmap.md", "nop-compat/README.md", "nop-compat/recorder/nop/core.mjs", "nop-compat/recorder/nop/driver-config.mjs", "nop-compat/recorder/nop/README.md", "nop-compat/recorder/nop/record.mjs", "nop-compat/recorder/nop/recorder.test.mjs", "nop-compat/recorder/nop/verify.mjs", "nop-compat/runner/case_model.mbt", "nop-compat/runner/runner_tests.mbt", "nop-compat/suite/cases/config/bootstrap/env-introspection-disabled/case.json", "nop-compat/suite/cases/config/bootstrap/env-introspection-disabled/checks/README.md", "nop-compat/suite/cases/config/bootstrap/env-introspection-disabled/expected/response.json", "nop-compat/suite/cases/config/bootstrap/env-introspection-disabled/input/request.json", "nop-compat/suite/cases/config/bootstrap/error-invalid-boolean-boot-fail/case.json", "nop-compat/suite/cases/config/bootstrap/error-invalid-boolean-boot-fail/checks/README.md", "nop-compat/suite/cases/config/bootstrap/error-invalid-boolean-boot-fail/expected/boot-result.json", "nop-compat/suite/cases/config/bootstrap/error-invalid-boolean-boot-fail/input/boot.json", "nop-compat/suite/cases/config/bootstrap/error-invalid-integer-runtime/case.json", "nop-compat/suite/cases/config/bootstrap/error-invalid-integer-runtime/checks/README.md", "nop-compat/suite/cases/config/bootstrap/error-invalid-integer-runtime/expected/response.json", "nop-compat/suite/cases/config/bootstrap/error-invalid-integer-runtime/input/request.json", "nop-compat/suite/cases/config/bootstrap/sysprop-introspection-disabled/case.json", "nop-compat/suite/cases/config/bootstrap/sysprop-introspection-disabled/checks/README.md", "nop-compat/suite/cases/config/bootstrap/sysprop-introspection-disabled/expected/response.json", "nop-compat/suite/cases/config/bootstrap/sysprop-introspection-disabled/input/request.json", "nop-compat/suite/cases/graphql/Query/orm-user-findpage/case.json", "nop-compat/suite/cases/graphql/Query/orm-user-findpage/checks/README.md", "nop-compat/suite/cases/graphql/Query/orm-user-findpage/expected/response.json", "nop-compat/suite/cases/graphql/Query/orm-user-findpage/input/request.json", "nop-compat/suite/cases/graphql/Query/orm-user-type-introspection/case.json", "nop-compat/suite/cases/graphql/Query/orm-user-type-introspection/checks/README.md", "nop-compat/suite/cases/graphql/Query/orm-user-type-introspection/expected/response.json", "nop-compat/suite/cases/graphql/Query/orm-user-type-introspection/input/request.json", "nop-compat/suite/cases/graphql/Query/xbiz-active-findpage/case.json", "nop-compat/suite/cases/graphql/Query/xbiz-active-findpage/checks/README.md", "nop-compat/suite/cases/graphql/Query/xbiz-active-findpage/expected/response.json", "nop-compat/suite/cases/graphql/Query/xbiz-active-findpage/input/request.json", "nop-compat/suite/cases/http/REST/xbiz-active-findpage/case.json", "nop-compat/suite/cases/http/REST/xbiz-active-findpage/checks/README.md", "nop-compat/suite/cases/http/REST/xbiz-active-findpage/expected/response.json", "nop-compat/suite/cases/http/REST/xbiz-active-findpage/input/request.json", "nop-compat/suite/drivers/config/bootstrap.md", "nop-compat/suite/drivers/dsl/api-model.md", "nop-compat/suite/drivers/dsl/orm.md", "nop-compat/suite/schema/case-1.json", "nop-compat/suite/suite.json", "nop-compat/tools/validate-suite.mjs"]

## Execution

- Executor: wi11cs-executor
- 2026-12-27：冷启动执行 Phase 1–2（证据与偏差全文见 `docs/logs/2026/12-27.md` WI11 节）。Phase 1 实测：①ORM/api-model cli validate 不可达（`nop.err.core.component.unknown-model-file-type`，orm.xml/xbiz 双类型三真实文件）→ 显式降级分支落地（server 投影 case 注册于真实外部界面 surface graphql/http，契约声明两类断言口径分开）；②配置覆盖通道打通（nop-ib launcher 直启绕过 e2e-server.sh 的 JAVA_TOOL_OPTIONS 覆盖；−D/env 双通道均覆盖 application.yaml；env 名映射 `__` 生效边界实测）；③非法值两形态实测（boot 失败签名 vs 运行时拒绝）。Phase 2：driver-config.mjs + core/record/verify config 路由（per-override-group 分批 boot、组内一致性校验、boot-fail 签名提取）、8 新 case record→语义审核→落位、suite 0.4.0 + digest `d3da39c6b338a838d00f2086c487554d20835788648f04527d5b17abd6c0a870`、schema/validator/MoonBit 三面 profile.config 同步、not-run 清单 38 固化、recorder 自测 +4。verify in-vivo 纠偏 3 处：bootGroup 强制清端口（默认 server shadow 实测缺陷）、REST 投影 case excludePointers 扩 4 键（per-boot 易变复测复现）、invalid-integer http-status 200→500（实测口径）。全树门禁：moon test 计数与 0.3.0 基线逐位一致（wasm 547 / js 510 / wasm-gc 504+4 / native 550+2）。全程零触碰 Nop 参考仓写路径（只读 + gitignored `_tmp` 探针，server 用后 stop）。

## Independence Record

- Plan author: lead · Plan review: wi11cs-plan-reviewer · Executor: wi11cs-executor · Closure audit: wi11cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1400-wi11-model-config-corpus-plan-1-be31c76a to wi11cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1400-wi11-model-config-corpus-plan-1-be31c76a
  （4 项必需修正后通过：①ORM/API validate 通道按 WI10 证据校准——kernel-cli pom 无 nop-orm/nop-biz、模型类型大概率 unknown-model-file-type，加显式降级分支（server 面投影替代/减配）；②语料路径纠偏——NopAuthUser 目录仅 .xbiz、ORM 为聚合形态 app.orm.xml/nop-auth.orm.xml、不用 _dump 构建产物，引用链实测确认归 Phase 1；③config surface record/verify 通道定义——recorder 增 config 路由（config driver=boot 脚本+探活），per-case boot 语义按「相同 override 组」分批 boot、全 pass 口径=各批各自 pass，drivers/config/bootstrap.md 定义 boot 步契约；④模型投影 case 与 WI9 http boot 形态绑定 + 两类断言口径分开写明契约。评审者只读探针证实：Nop 自有配置栈（SysProperty/EnvConfigSourceLoader、ConfigStarter 优先级文档）、可观察覆盖目标（schema-introspection.enabled 默认 false/%dev true、max-page-size 等）、DDL 归 WI14 一致、boot 步已显式。）

## Closure

- dispatch audit #audit-20261227-2026-12-27-1400-wi11-model-config-corpus-plan-1-6cb1dddb to wi11cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1400-wi11-model-config-corpus-plan-1-6cb1dddb: 2026-12-27 closure audit PASS by wi11cs-closure-auditor（冷启动独立，异于 wi11cs-executor/wi11cs-plan-reviewer；HEAD 0152681，50 路径）。P0 0 / P1 0 / P2 0 / P3 2（checks/README 上游路径缩写 vs 实际全路径——已核实存在；nop-compat/README rpc/px 契约仅录 WI9 日志属 WI9 一致既有状态）。独立复核：8 新 case 全实证（4 模型投影 case 走降级分支——审计者亲测 cli validate nop-auth.orm.xml → unknown-model-file-type 与契约一致；4 config case profile.config 结构完好 + boot-fail 组无 login 块合理；确定性 grep 干净）；config driver 实现核验（nop-ib 直启 + JAVA_TOOL_OPTIONS/env + bootCommand pin + 端口预清 + 组序 boot）；suite.json v0.4.0 38 case + digest 独立重算 d3da39c6… 精确一致；MoonBit not-run 冻结 38 ID（61/61），四目标计数不变；Nop HEAD 漂移 fbfa9a25aa06 诚实记录（上游后进 2 commits）且只读纪律保持（无新增脏文件）。门禁独立重跑全 exit 0：moon check ×2 / fmt / moon test --target all（wasm 547 / js 510 / wasm-gc 504+4 / native 550+2）/ validate-suite + 18/18 + 7/7 / recorder-selftest 47/47 / age-docs trio / receipt-guard / plan-status --check。live verify 复跑跳过（/tmp 报告 pass=38 替代，注记）。payload=4e89af6d5be9794bf2317d435edc6ed30898114345add126c334300693fda622 base=015268139e21f9ee8ab9d857e37d8f9da075f583 paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1400-wi11-model-config-corpus-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/driver-config.mjs","nop-compat/recorder/nop/record.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/recorder/nop/verify.mjs","nop-compat/runner/case_model.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/suite/cases/config/bootstrap/env-introspection-disabled/case.json","nop-compat/suite/cases/config/bootstrap/env-introspection-disabled/checks/README.md","nop-compat/suite/cases/config/bootstrap/env-introspection-disabled/expected/response.json","nop-compat/suite/cases/config/bootstrap/env-introspection-disabled/input/request.json","nop-compat/suite/cases/config/bootstrap/error-invalid-boolean-boot-fail/case.json","nop-compat/suite/cases/config/bootstrap/error-invalid-boolean-boot-fail/checks/README.md","nop-compat/suite/cases/config/bootstrap/error-invalid-boolean-boot-fail/expected/boot-result.json","nop-compat/suite/cases/config/bootstrap/error-invalid-boolean-boot-fail/input/boot.json","nop-compat/suite/cases/config/bootstrap/error-invalid-integer-runtime/case.json","nop-compat/suite/cases/config/bootstrap/error-invalid-integer-runtime/checks/README.md","nop-compat/suite/cases/config/bootstrap/error-invalid-integer-runtime/expected/response.json","nop-compat/suite/cases/config/bootstrap/error-invalid-integer-runtime/input/request.json","nop-compat/suite/cases/config/bootstrap/sysprop-introspection-disabled/case.json","nop-compat/suite/cases/config/bootstrap/sysprop-introspection-disabled/checks/README.md","nop-compat/suite/cases/config/bootstrap/sysprop-introspection-disabled/expected/response.json","nop-compat/suite/cases/config/bootstrap/sysprop-introspection-disabled/input/request.json","nop-compat/suite/cases/graphql/Query/orm-user-findpage/case.json","nop-compat/suite/cases/graphql/Query/orm-user-findpage/checks/README.md","nop-compat/suite/cases/graphql/Query/orm-user-findpage/expected/response.json","nop-compat/suite/cases/graphql/Query/orm-user-findpage/input/request.json","nop-compat/suite/cases/graphql/Query/orm-user-type-introspection/case.json","nop-compat/suite/cases/graphql/Query/orm-user-type-introspection/checks/README.md","nop-compat/suite/cases/graphql/Query/orm-user-type-introspection/expected/response.json","nop-compat/suite/cases/graphql/Query/orm-user-type-introspection/input/request.json","nop-compat/suite/cases/graphql/Query/xbiz-active-findpage/case.json","nop-compat/suite/cases/graphql/Query/xbiz-active-findpage/checks/README.md","nop-compat/suite/cases/graphql/Query/xbiz-active-findpage/expected/response.json","nop-compat/suite/cases/graphql/Query/xbiz-active-findpage/input/request.json","nop-compat/suite/cases/http/REST/xbiz-active-findpage/case.json","nop-compat/suite/cases/http/REST/xbiz-active-findpage/checks/README.md","nop-compat/suite/cases/http/REST/xbiz-active-findpage/expected/response.json","nop-compat/suite/cases/http/REST/xbiz-active-findpage/input/request.json","nop-compat/suite/drivers/config/bootstrap.md","nop-compat/suite/drivers/dsl/api-model.md","nop-compat/suite/drivers/dsl/orm.md","nop-compat/suite/schema/case-1.json","nop-compat/suite/suite.json","nop-compat/tools/validate-suite.mjs"] ownership=whole-files

（审计 provenance：auditor wi11cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi11cs-executor、wi11cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（MoonBit ORM/配置能力 → 后续 roadmap；存储/交换/协议 → WI12；全量清单 → WI14）
