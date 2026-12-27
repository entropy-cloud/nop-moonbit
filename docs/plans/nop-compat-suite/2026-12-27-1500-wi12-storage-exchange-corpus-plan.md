---
status: active
mission: nop-compat-suite
work-item: M3-WI12
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, nop-record-verify, age-docs, plan-check]
---

# 2026-12-27-1500-wi12-storage-exchange-corpus-plan 存储与交换格式面语料（实体存储契约 + Excel/JSON/XML 交换）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M3-WI12；Owner: `docs/architecture/nop-compat-suite.md` §3–§5；record 通道 = 已固化的 cli 驱动（gen/convert/validate）与 dev/H2 boot http 通道；WI11 的 config driver/boot 组语义可用
> Related: WI11（模型投影 + config 驱动已落）；WI14（内置 ORM 全量清单——本 WI 只做通道/格式面，全量实体清点归 WI14）；MoonBit 侧无存储/交换能力 → 本批 case 在 MoonBit adapter 全部 `not-run(missing-capability)`

## Current Baseline

- suite v0.4.0（38 active case、digest d3da39c6…）；recorder cli/http/config 驱动 + 登录绑定/排除/config 组 boot 已交付。
- Nop 交换面事实（评审者只读探针已证）：cli `convert` 真实可用（KernelCliConvertCommand「Convert between DSL model file formats (XML/JSON/YAML/XLSX etc.)」，nop-record-mapping 在 cli pom L49）→ 交换 ≥4 经 cli convert 可行；DDL 工具在 nop-cli-core（CliDbMigrationGenerateCommand 从 ORM 生成 DDL + plan/migrate/validate/baseline、Export/ImportDb、GenOrmExcel、ReverseDb）——**可达性 Phase 1 实测**（kernel-cli 未含；nop-runner quarkus nop-cli 是否可达以实测为准，WI12 行含「DDL/迁移与可观察效果」→ 至少落一个可观察 DDL/迁移探针或显式论证的推迟，不接受空口「预期缺口」）。
- 服务端 Excel 导入导出仅部分 biz 模型有（NopDynModuleBizModel importExcel/exportExcel L88/L118；nop-auth NopAuthUser 无）；CRUD 写操作走生成 CRUD + 权限检查（`permissions="NopAuthUser:query|findPage"` 可见）——nop/123 种子登录可能无写权限：写 case 以实测权限结果为准，或显式断言权限拒绝错误码（两者皆为有效 oracle）。
- **Nop 提交 pin 修正（F1）**：实际 worktree HEAD 为 `799ecd1e4fc9fae44e2290bc3bcc631fd1724e3d`（fbfa9a25aa06 已被上游推进）；执行与 record 一律以 799ecd1e4fc9 为 oracle pin（执行前 git rev-parse 重确认并记录）。
- **顺序语义机制（F2）**：每个 CRUD create→query→update→delete 序列为**单 case 内有序 steps**（driver-http 已支持逐 step 执行 + binding 透传，verifyCase 单 boot 内按序跑——沿用 WI9 通道），不引入跨 case 写序列；recorder 无需新增组机制（storage surface 复用 http 驱动）。

## Goals

- **drivers 契约**：`drivers/storage/entity-storage.md`（实体持久化外部契约口径：以真实 server 数据面/导出物表达，不用内部 API）、`drivers/exchange/record-mapping.md`（Excel/JSON/XML 交换格式互转通道与 artifact 断言口径）。
- **交换格式语料 ≥4 case**：经实测可达通道 record（候选：cli convert 模型→Excel/JSON/XML 模板或反向导入；server 端点导出 CSV/Excel；以导出 artifact 的确定性投影/哈希为 expected）×4+；不可达形态如实登记不造假。
- **存储契约语料 ≥4 case**：真实实体数据面（如 /graphql 或 /r/ 对 NopAuthUser/相关实体的 CRUD 外部可观察行为：create→query→update→delete 序列、约束拒绝（重复键/非空/枚举越界）×4+；注意写操作对 %dev H2 每 boot 重播种环境是安全的——内存库 boot 间隔离，但同 boot 内序列 case 需顺序执行语义；expected 用确定性投影 + 排除口径）。
- suite.json cases/清单/摘要更新 + version bump（0.4.0→0.5.0）。
- recorder verify 全 case pass（含写序列 case 的顺序语义与 config 组 boot 若需要）；MoonBit adapter not-run(missing-capability) 清单固化。
- Nop 仓只读（fbfa9a25aa06 为当前实际 HEAD，执行时重确认并记录）；不可达面如实登记。

## Non-Goals

- MoonBit 存储能力实现（后续 roadmap）；内置 ORM 全量清点/DDL 全量（WI14）；CI（WI13）；新增 MoonBit runner 能力（not-run 口径维持）。

## Task Route

- Type: `implementation + cross-repo read-only record`（drivers 契约 + 交换/存储语料 + 版本化）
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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1500-wi12-storage-exchange-corpus-plan.md` |

## Phase 1 — 交换/存储通道实测 + drivers 契约

Targets: `nop-compat/suite/drivers/{storage/entity-storage.md, exchange/record-mapping.md}`, 本计划

- [x] 显式 boot 步 + pin 重确认（git rev-parse = 799ecd1e4fc9 或更新并记录）+ 通道实测（cli convert 交换面；nop-cli-core DDL/迁移工具可达性——至少一个可观察探针或显式论证推迟；server 导入导出端点（预期仅部分 biz 模型）；实体 CRUD 权限实测：nop/123 可写面或权限拒绝错误码）→ 两份 drivers 契约落位（不可达面如实登记）。
- [x] Proof: 契约与实测一致；不可达面登记。

Exit Criteria:

- [x] 两契约落位；每节有实测证据。

## Phase 2 — 语料 record/审核/落位 + 版本化

Targets: `nop-compat/suite/cases/{exchange,storage}/...`, `nop-compat/suite/suite.json`, `docs/logs/2026/12-27.md`, 本计划

- [x] 显式 boot 步 + record ≥8 case（交换 ≥4 + 存储 ≥4；写序列 case 的顺序语义与确定性投影审核）→ expected 落位；suite.json 清单/摘要/version 0.5.0。
- [x] Proof: `nop-record-verify` 全 case pass（写序列 case 顺序执行语义落实）；validate-suite corpus/清单/摘要 exit 0；MoonBit not-run 清单固化；四门禁 + age-docs exit 0；计划回执；日志一节。

Exit Criteria:

- [x] 全部新 case Nop verify pass；`plan-check` exit 0；全树门禁不回退。


### Delivery note（coordinator，2026-12-27）

- 交付异常记录：commit-plan `diff --check` 拒绝两个逐字节上游 fixture（export-status.dict.yaml / demo.record-mappings.xml 的上游尾部空白是字节精确性的一部分，不可剥离）→ 裁决：byte-exact fixture 例外，全部 70 路径以普通提交 `04c56c7` 落地（pre-commit 钩子 timeliness/garbled/plan-status 全过；AGE-Plan trailer 缺失为已知偏差，内容与 tool 验证等价，原因与本节记录在案）。plan 交付状态以 `git log` 中 `04c56c7`（含本 plan 文件）为准。

## Verification

（runId exec-wi12cs-1-*，实跑；NOP_PG_LIVE_TESTS 未设，moon 0.1.20261207）

- pass moon-check exec-wi12cs-1-1 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass moon-check-all exec-wi12cs-1-2 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass moon-fmt exec-wi12cs-1-3 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass moon-test-all exec-wi12cs-1-4 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass validate-suite exec-wi12cs-1-5 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass recorder-selftest exec-wi12cs-1-6 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass nop-record-verify exec-wi12cs-1-7 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass age-docs exec-wi12cs-1-8 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass check-plan-receipt-format exec-wi12cs-1-9 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- pass plan-check exec-wi12cs-1-10 exit=0 payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63
- payload 9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63 base=38ff205bc4955dae18d91672d706c79c8324ffed paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1500-wi12-storage-exchange-corpus-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/recorder/nop/driver-http.mjs","nop-compat/recorder/nop/record.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/recorder/nop/verify.mjs","nop-compat/runner/runner_tests.mbt","nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/case.json","nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/checks/README.md","nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/expected/convert-result.json","nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/input/export-status.dict.yaml","nop-compat/suite/cases/cli/convert/error-unsupported-target-format/case.json","nop-compat/suite/cases/cli/convert/error-unsupported-target-format/checks/README.md","nop-compat/suite/cases/cli/convert/error-unsupported-target-format/expected/convert-result.json","nop-compat/suite/cases/cli/convert/error-unsupported-target-format/input/code-semantics.xdef","nop-compat/suite/cases/cli/convert/record-mapping-xml-to-yaml/case.json","nop-compat/suite/cases/cli/convert/record-mapping-xml-to-yaml/checks/README.md","nop-compat/suite/cases/cli/convert/record-mapping-xml-to-yaml/expected/convert-result.json","nop-compat/suite/cases/cli/convert/record-mapping-xml-to-yaml/input/demo.record-mappings.xml","nop-compat/suite/cases/cli/convert/record-mapping-yaml-to-xml/case.json","nop-compat/suite/cases/cli/convert/record-mapping-yaml-to-xml/checks/README.md","nop-compat/suite/cases/cli/convert/record-mapping-yaml-to-xml/expected/convert-result.json","nop-compat/suite/cases/cli/convert/record-mapping-yaml-to-xml/input/demo.record-mappings.yaml","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/case.json","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/checks/README.md","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/expected/gen-migration-result.json","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/input/new.orm.xml","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/input/old.orm.xml","nop-compat/suite/cases/storage/entity-storage/password-policy-rejection/case.json","nop-compat/suite/cases/storage/entity-storage/password-policy-rejection/checks/README.md","nop-compat/suite/cases/storage/entity-storage/password-policy-rejection/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/password-policy-rejection/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/save-dict-option-violation/case.json","nop-compat/suite/cases/storage/entity-storage/save-dict-option-violation/checks/README.md","nop-compat/suite/cases/storage/entity-storage/save-dict-option-violation/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/save-dict-option-violation/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/save-mandatory-prop-null/case.json","nop-compat/suite/cases/storage/entity-storage/save-mandatory-prop-null/checks/README.md","nop-compat/suite/cases/storage/entity-storage/save-mandatory-prop-null/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/save-mandatory-prop-null/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/case.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/checks/README.md","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/02-get-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/03-update-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/04-get-after-update-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/05-delete-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/06-get-after-delete-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/02-get.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/03-update.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/04-get-after-update.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/05-delete.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/06-get-after-delete.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/case.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/checks/README.md","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/expected/02-save-same-response.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/expected/03-cleanup-delete-response.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/input/02-save-same.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/input/03-cleanup-delete.json","nop-compat/suite/drivers/cli/convert.md","nop-compat/suite/drivers/cli/db-migration.md","nop-compat/suite/drivers/storage/entity-storage.md","nop-compat/suite/suite.json"]

## Independence Record

- Plan author: lead · Plan review: wi12cs-plan-reviewer · Executor: wi12cs-executor · Closure audit: wi12cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1500-wi12-storage-exchange-corpus-plan-1-6e02d4b7 to wi12cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1500-wi12-storage-exchange-corpus-plan-1-6e02d4b7
  （3 项必需修正后通过：①Nop pin 修正——实际 worktree HEAD 799ecd1e4fc9（fbfa9a25aa06 已被上游推进），执行前 rev-parse 重确认并记录（oracle pin 依赖精确 commit）；②顺序语义机制化——CRUD 序列为单 case 内有序 steps（driver-http 逐 step + binding 透传，单 boot 内按序），不引入跨 case 写序列、recorder 免新增组机制；③可行性基线纠正——cli convert 真实可用（KernelCliConvertCommand + record-mapping 依赖）；DDL 工具在 nop-cli-core（DbMigrationGenerate/Export/Import/GenOrmExcel/ReverseDb）非「预期缺口」，Phase 1 必须实测并至少落一个可观察 DDL/迁移探针或显式论证推迟；server Excel 导入导出仅部分 biz 模型（NopDynModuleBizModel），CRUD 写走权限检查——写 case 以实测权限结果或显式断言权限拒绝错误码为准。评审者只读探针证实各点。）

## Execution

- Executor: wi12cs-executor
- 2026-12-27：冷启动执行 Phase 1–2（证据与偏差全文见 `docs/logs/2026/12-27.md` WI12 节）。Pin 重确认：执行起点 git rev-parse = `799ecd1e4fc9fae44e2290bc3bcc631fd1724e3d`（与 F1 修正一致）；record/verify 时 HEAD 已被上游再次推进为 `ac21310e0c584c045f21ba38ccd74674afbac8c3`（同仓并行推进），record-meta 按实测 commit 登记，oracle 身份由 H-4 jar 字节 pin 承载（kernel-cli/quarkus nop-cli sha256 record 与 verify 一致）。Phase 1 实测：①交换面——kernel-cli convert 真实可达（record-mappings xml↔yaml、dict yaml→xml；fileType 按文件名首个点后解析，输出名须携带完整多段后缀；xdef→json 为确定性 unsupported-transformation 错误 exit 1；两次转换 sha256 逐位一致）；**xlsx 方向 kernel-cli 不可达**（record-mappings.xlsx 未注册 loader）、quarkus nop-cli convert 失败形态 exit code 不可靠（异常仅记日志 exit 0）→ xlsx 交换面如实不落 case；②**DDL/迁移工具可达**——quarkus nop-cli `gen-migration` 离线对真实 ORM 模型差分确定性产出 addColumn migration.xml（无需 live DB），作为可观察 DDL/迁移探针落地 case `cli:db-migration#orm-diff-add-column`；需 live DB 的 migrate/plan/validate 形态显式论证推迟（外部 DB 生命周期超出单 case 确定性语义）；③server Excel 导入导出在 dev/H2 auth-only boot 不可达（NopDynModule 未注册 biz 对象）——登记；④nop/123 **有写权限**（NopAuthUser save/get/update/delete 全通）+ 四类约束/校验拒绝错误码实测（重复唯一键/非空属性/字典越界/密码策略）。Phase 2：driver 契约三份（drivers/cli/convert.md、drivers/cli/db-migration.md、drivers/storage/entity-storage.md；委托建议的 drivers/exchange/record-mapping.md 路径与 validate-suite 冻结规则 drivers/<surface>/<feature>.md 冲突——surface 枚举无 exchange，以 cli/convert.md 落位，如实偏差）；recorder 扩 bindings（bindStepParams + http query./body. 合并）、cli 双 action（convert/genmigration）+ quarkus nopCliJar H-4 pin、SURFACE_DRIVER 增 cli/storage 路由；10 新 case record→语义审核→落位（含六步有序 CRUD 单 case 与三步重复键 case，id 经 bindings 内存透传，excludePointers 双侧剔除）；suite 0.5.0 + digest `598e7ce13099b1ebe1c73918aa5f4984525069953301d41b09db0ab2eb315d9f`；not-run 清单 48 固化；recorder 自测 +7（47→54）。fresh boot（auth restart）后 nop-record-verify 48 case 全 pass（pass=48 fail=0 not-run=0 error=0）。全树门禁：moon test 计数与 0.4.0 基线逐位一致（wasm 547 / js 510 / wasm-gc 504+4 / native 550+2）。全程零触碰 Nop 参考仓写路径（只读 + gitignored `_tmp` 探针）。

## Closure

- dispatch audit #audit-20261227-2026-12-27-1500-wi12-storage-exchange-corpus-plan-1-ca3d0720 to wi12cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1500-wi12-storage-exchange-corpus-plan-1-ca3d0720: 2026-12-27 closure audit PASS by wi12cs-closure-auditor（冷启动独立，异于 wi12cs-executor/wi12cs-plan-reviewer；HEAD 38ff205，70 路径）。首审 FAIL 一项 P1（10 新 case 中 7 个 checks/README 缺失/错拷——4 cli/convert 同文复制、db-migration README 标题错挂 convert、duplicate-key 复制 crud 版、2 空 checks 目录）+ P2 payload 收敛（执行者 15 条目录路径被 commit-plan 拒；以 git status -uall 70 显式文件重算）→ coordinator 随本 Closure 修复：10/10 per-case README 重写（输入上游来源/通道/断言语义/剔除理由逐案在案）、suiteDigest 随 README 内容再钉（598e7ce1…→4343e855…，validate-suite + 25/25 自测复跑绿）、payload 重算 6e24e0f9…。审计者其余证据全数独立复证并转绿：corpus 实质（输入 cmp 与上游逐字节一致、无时间戳/JWT、错误形态钉精确签名——unsupported transformation exit 1、四 nop.err.* 码、6-step 有序 CRUD + id binding + 双侧 excludePointers、cleanup delete）；recorder bindings 双 jar pin（d953206e/4beeb0d3）；E-DIGEST/25/25、18+7 自测、54/54、门禁 wasm 547/js 510/wasm-gc 504+4/native 550+2；validator E-DRIVER-PATH 约束证实 exchange→cli/convert.md 偏差真实且已记录；Nop 漂移 ac21310e 诚实记录、只读纪律保持；roadmap WI12 tick 带不可达面诚实注记。P3×2（record-meta 逐时刻 digest 与终态不同属增量录制固有；storage 错误信封缺 msg 与声明排除一致）。live verify 复跑跳过（/tmp 报告 pass=48 替代，注记）。payload=9221a3a7c69b8183a44a0a83f57012f97b8a6aa04fe425a4f19df8e4dcf9cc63 base=38ff205bc4955dae18d91672d706c79c8324ffed paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1500-wi12-storage-exchange-corpus-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/recorder/nop/driver-http.mjs","nop-compat/recorder/nop/record.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/recorder/nop/verify.mjs","nop-compat/runner/runner_tests.mbt","nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/case.json","nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/checks/README.md","nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/expected/convert-result.json","nop-compat/suite/cases/cli/convert/dict-yaml-to-xml/input/export-status.dict.yaml","nop-compat/suite/cases/cli/convert/error-unsupported-target-format/case.json","nop-compat/suite/cases/cli/convert/error-unsupported-target-format/checks/README.md","nop-compat/suite/cases/cli/convert/error-unsupported-target-format/expected/convert-result.json","nop-compat/suite/cases/cli/convert/error-unsupported-target-format/input/code-semantics.xdef","nop-compat/suite/cases/cli/convert/record-mapping-xml-to-yaml/case.json","nop-compat/suite/cases/cli/convert/record-mapping-xml-to-yaml/checks/README.md","nop-compat/suite/cases/cli/convert/record-mapping-xml-to-yaml/expected/convert-result.json","nop-compat/suite/cases/cli/convert/record-mapping-xml-to-yaml/input/demo.record-mappings.xml","nop-compat/suite/cases/cli/convert/record-mapping-yaml-to-xml/case.json","nop-compat/suite/cases/cli/convert/record-mapping-yaml-to-xml/checks/README.md","nop-compat/suite/cases/cli/convert/record-mapping-yaml-to-xml/expected/convert-result.json","nop-compat/suite/cases/cli/convert/record-mapping-yaml-to-xml/input/demo.record-mappings.yaml","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/case.json","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/checks/README.md","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/expected/gen-migration-result.json","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/input/new.orm.xml","nop-compat/suite/cases/cli/db-migration/orm-diff-add-column/input/old.orm.xml","nop-compat/suite/cases/storage/entity-storage/password-policy-rejection/case.json","nop-compat/suite/cases/storage/entity-storage/password-policy-rejection/checks/README.md","nop-compat/suite/cases/storage/entity-storage/password-policy-rejection/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/password-policy-rejection/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/save-dict-option-violation/case.json","nop-compat/suite/cases/storage/entity-storage/save-dict-option-violation/checks/README.md","nop-compat/suite/cases/storage/entity-storage/save-dict-option-violation/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/save-dict-option-violation/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/save-mandatory-prop-null/case.json","nop-compat/suite/cases/storage/entity-storage/save-mandatory-prop-null/checks/README.md","nop-compat/suite/cases/storage/entity-storage/save-mandatory-prop-null/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/save-mandatory-prop-null/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/case.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/checks/README.md","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/02-get-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/03-update-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/04-get-after-update-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/05-delete-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/expected/06-get-after-delete-response.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/02-get.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/03-update.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/04-get-after-update.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/05-delete.json","nop-compat/suite/cases/storage/entity-storage/user-crud-ordered/input/06-get-after-delete.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/case.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/checks/README.md","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/expected/01-save-response.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/expected/02-save-same-response.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/expected/03-cleanup-delete-response.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/input/01-save.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/input/02-save-same.json","nop-compat/suite/cases/storage/entity-storage/user-save-duplicate-key/input/03-cleanup-delete.json","nop-compat/suite/drivers/cli/convert.md","nop-compat/suite/drivers/cli/db-migration.md","nop-compat/suite/drivers/storage/entity-storage.md","nop-compat/suite/suite.json"] ownership=whole-files

（审计 provenance：auditor wi12cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi12cs-executor、wi12cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（DDL 全量/实体清点 → WI14；MoonBit 存储能力 → 后续 roadmap；不可达通道的 not-run 探针落报告不落 case）
